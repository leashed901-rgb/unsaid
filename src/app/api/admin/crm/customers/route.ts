import { NextResponse } from "next/server";
import { requireCrmAdmin } from "@/lib/admin/gate";
import { getDb, getTenantId, listCustomers } from "@/lib/crm/data";

export const dynamic = "force-dynamic";

export async function GET(req: Request) {
  const gate = await requireCrmAdmin(req);
  if ("response" in gate) return gate.response;
  const db = getDb();
  const tenantId = await getTenantId(db);
  const url = new URL(req.url);
  try {
    const result = await listCustomers(db, tenantId, {
      view: url.searchParams.get("view") || "all",
      type: url.searchParams.get("type") || undefined,
      stage: url.searchParams.get("stage") || undefined,
      q: url.searchParams.get("q") || undefined,
      page: Number(url.searchParams.get("page") || 1),
      perPage: Number(url.searchParams.get("perPage") || 25),
      sort: url.searchParams.get("sort") || undefined,
    });
    return NextResponse.json(result);
  } catch (e) {
    return NextResponse.json({ error: (e as Error).message }, { status: 500 });
  }
}

export async function POST(req: Request) {
  const gate = await requireCrmAdmin(req);
  if ("response" in gate) return gate.response;
  const db = getDb();
  const tenantId = await getTenantId(db);
  const body = await req.json().catch(() => null);
  if (!body?.email && !body?.phone && !body?.first_name) {
    return NextResponse.json({ error: "A name, email, or phone is required." }, { status: 400 });
  }
  const { data, error } = await db
    .from("crm_customers")
    .insert({
      tenant_id: tenantId,
      first_name: body.first_name || null,
      last_name: body.last_name || null,
      preferred_name: body.preferred_name || null,
      company_name: body.company_name || null,
      email: body.email || null,
      phone: body.phone || null,
      mobile_phone: body.mobile_phone || null,
      customer_type: body.customer_type || "individual",
      lifecycle_stage: body.lifecycle_stage || "new_customer",
      lifecycle_status: body.lifecycle_status || "healthy",
      city: body.city || null,
      state: body.state || null,
      address_line1: body.address_line1 || null,
      address_line2: body.address_line2 || null,
      postal_code: body.postal_code || null,
      country: body.country || "US",
      preferred_contact_method: body.preferred_contact_method || "email",
      customer_since: new Date().toISOString().slice(0, 10),
      first_contact_at: new Date().toISOString(),
      last_activity_at: new Date().toISOString(),
      marketing_email_opt_in: body.marketing_email_opt_in !== false,
      marketing_sms_opt_in: Boolean(body.marketing_sms_opt_in),
      transactional_email_opt_in: true,
      transactional_sms_opt_in: Boolean(body.transactional_sms_opt_in),
      is_active: true,
    })
    .select("id")
    .single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ id: data.id }, { status: 201 });
}
