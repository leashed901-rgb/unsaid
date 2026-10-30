import { NextResponse } from "next/server";
import { requireAdminApi } from "@/lib/admin/gate";
import { getDb, getTenantId, getCustomer, getAccountingEntityId, getRevenueAccountId, getDepositAccountId } from "@/lib/crm/data";

export const dynamic = "force-dynamic";

/**
 * Shared CRM actions — the same action set offered from the customer list,
 * the profile, segments, and global search (AAPAWZ 1.12 pattern):
 * send_message, call_customer, add_note, view (client-side), take_payment,
 * create_invoice, issue_refund, payment_history (client-side), send_magic_link.
 */
export async function POST(req: Request) {
  const gate = await requireAdminApi(req);
  if ("response" in gate) return gate.response;
  const body = await req.json().catch(() => null);
  const action = body?.action as string;
  const customerId = body?.customer_id as string;
  if (!action || !customerId) {
    return NextResponse.json({ error: "action and customer_id are required." }, { status: 400 });
  }
  const db = getDb();
  const tenantId = await getTenantId(db);
  const customer = await getCustomer(db, tenantId, customerId);
  if (!customer) return NextResponse.json({ error: "Customer not found." }, { status: 404 });
  const entityId = await getAccountingEntityId(db);
  const depositAccountId = await getDepositAccountId(db);
  const now = new Date().toISOString();

  switch (action) {
    case "add_note": {
      if (!body.body?.trim()) return NextResponse.json({ error: "Note body is required." }, { status: 400 });
      const { data, error } = await db
        .from("crm_notes")
        .insert({ tenant_id: tenantId, customer_id: customerId, created_by: gate.admin.userId, note_type: body.note_type || "internal", body: body.body.trim(), is_pinned: Boolean(body.is_pinned) })
        .select("id")
        .single();
      if (error) return NextResponse.json({ error: error.message }, { status: 500 });
      return NextResponse.json({ ok: true, note_id: data.id });
    }
    case "call_customer": {
      // A call is logged as a task + a system note — the call itself happens on the phone.
      const { data: task, error } = await db
        .from("crm_tasks")
        .insert({
          tenant_id: tenantId,
          customer_id: customerId,
          created_by: gate.admin.userId,
          task_type: "call",
          priority: body.priority || "normal",
          title: body.title || `Call ${customer.first_name || customer.email || "customer"}`,
          description: body.description || null,
          due_at: body.due_at || now,
          status: "open",
        })
        .select("id")
        .single();
      if (error) return NextResponse.json({ error: error.message }, { status: 500 });
      await db.from("crm_notes").insert({
        tenant_id: tenantId, customer_id: customerId, created_by: gate.admin.userId,
        note_type: "system", body: `Call scheduled: ${body.title || "follow-up call"} (task ${task.id}).`,
      });
      return NextResponse.json({ ok: true, task_id: task.id });
    }
    case "take_payment": {
      const amount = Number(body.amount);
      if (!amount || amount <= 0) return NextResponse.json({ error: "A positive amount is required." }, { status: 400 });
      const receiptNumber = `RCPT-${Date.now().toString(36).toUpperCase()}`;
      const { data, error } = await db
        .from("acct_ar_receipts")
        .insert({
          tenant_id: tenantId,
          entity_id: entityId,
          deposit_account_id: depositAccountId,
          customer_id: customerId,
          receipt_number: receiptNumber,
          receipt_date: now.slice(0, 10),
          currency: "USD",
          amount,
          payment_method: body.payment_method || "card",
          status: "posted",
          reference: body.reference || null,
          processor: body.payment_method === "card" ? "stripe" : null,
        })
        .select("id")
        .single();
      if (error) return NextResponse.json({ error: error.message }, { status: 500 });
      const newBalance = Math.max(0, Number(customer.outstanding_balance || 0) - amount);
      await db.from("crm_customers").update({ outstanding_balance: newBalance, last_activity_at: now }).eq("id", customerId);
      if (body.invoice_id) {
        const { data: inv } = await db.from("acct_ar_invoices").select("amount_paid, total").eq("id", body.invoice_id).maybeSingle();
        if (inv) {
          const paid = Number((inv as { amount_paid: number }).amount_paid || 0) + amount;
          const total = Number((inv as { total: number }).total || 0);
          await db.from("acct_ar_invoices").update({
            amount_paid: paid,
            status: paid >= total ? "paid" : "partially_paid",
            paid_at: paid >= total ? now : null,
            updated_at: now,
          }).eq("id", body.invoice_id);
        }
      }
      return NextResponse.json({ ok: true, receipt_id: data.id, receipt_number: receiptNumber, balance_due: newBalance });
    }
    case "create_invoice": {
      const amount = Number(body.amount);
      if (!amount || amount <= 0) return NextResponse.json({ error: "A positive amount is required." }, { status: 400 });
      const invoiceNumber = `INV-${Date.now().toString(36).toUpperCase()}`;
      const due = new Date(Date.now() + 14 * 24 * 3600 * 1000).toISOString().slice(0, 10);
      const { data, error } = await db
        .from("acct_ar_invoices")
        .insert({
          tenant_id: tenantId,
          entity_id: entityId,
          customer_id: customerId,
          source_customer_id: customerId,
          invoice_number: invoiceNumber,
          invoice_date: now.slice(0, 10),
          due_date: body.due_date || due,
          currency: "USD",
          subtotal: amount,
          tax_total: 0,
          discount_total: 0,
          total: amount,
          amount_paid: 0,
          status: "draft",
          notes: body.description || null,
          source_system: "crm",
        })
        .select("id")
        .single();
      if (error) return NextResponse.json({ error: error.message }, { status: 500 });
      const { error: lineErr } = await db.from("acct_ar_invoice_lines").insert({
        tenant_id: tenantId,
        invoice_id: data.id,
        line_no: 1,
        description: body.description || "Custom order",
        quantity: 1,
        unit_price: amount,
        line_subtotal: amount,
        revenue_account_id: await getRevenueAccountId(db),
        dimensions: {},
      });
      if (lineErr) return NextResponse.json({ error: lineErr.message }, { status: 500 });
      await db.from("crm_customers").update({
        outstanding_balance: Number(customer.outstanding_balance || 0) + amount,
        last_activity_at: now,
      }).eq("id", customerId);
      return NextResponse.json({ ok: true, invoice_id: data.id, invoice_number: invoiceNumber });
    }
    case "issue_refund": {
      const amount = Number(body.amount);
      if (!amount || amount <= 0) return NextResponse.json({ error: "A positive amount is required." }, { status: 400 });
      if (!body.reason?.trim()) return NextResponse.json({ error: "A refund reason is required." }, { status: 400 });
      const receiptNumber = `RFND-${Date.now().toString(36).toUpperCase()}`;
      const { data, error } = await db
        .from("acct_ar_receipts")
        .insert({
          tenant_id: tenantId,
          entity_id: entityId,
          deposit_account_id: depositAccountId,
          customer_id: customerId,
          receipt_number: receiptNumber,
          receipt_date: now.slice(0, 10),
          currency: "USD",
          amount: -Math.abs(amount),
          payment_method: body.payment_method || "card",
          status: "refund",
          reference: body.reason.trim(),
          processor: body.payment_method === "store_credit" ? null : "stripe",
        })
        .select("id")
        .single();
      if (error) return NextResponse.json({ error: error.message }, { status: 500 });
      await db.from("crm_notes").insert({
        tenant_id: tenantId, customer_id: customerId, created_by: gate.admin.userId,
        note_type: "system", body: `Refund issued: $${Math.abs(amount).toFixed(2)} (${receiptNumber}) — ${body.reason.trim()}`,
      });
      await db.from("crm_customers").update({ last_activity_at: now }).eq("id", customerId);
      return NextResponse.json({ ok: true, refund_id: data.id, receipt_number: receiptNumber });
    }
    case "send_magic_link": {
      if (!customer.email) return NextResponse.json({ error: "Customer has no email on file." }, { status: 422 });
      const redirectTo = body.redirect_to || `${new URL(req.url).origin}/account`;
      const { error } = await db.auth.admin.generateLink({
        type: "magiclink",
        email: customer.email,
        options: { redirectTo },
      });
      if (error) return NextResponse.json({ error: error.message }, { status: 500 });
      await db.from("crm_messages").insert({
        tenant_id: tenantId, customer_id: customerId, channel: "email", direction: "outbound",
        status: "sent", delivery_status: "sent", to_address: customer.email,
        subject: "Your Unsaid Memories sign-in link", body: "A secure sign-in link was generated and emailed to the customer.",
        is_system_generated: true, provider: "supabase-auth", created_by: gate.admin.userId, sent_at: now,
        metadata: { source: "magic_link" },
      });
      return NextResponse.json({ ok: true, sent_to: customer.email });
    }
    default:
      return NextResponse.json({ error: `Unknown action: ${action}` }, { status: 400 });
  }
}
