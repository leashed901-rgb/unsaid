import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import CrmNav from "@/components/crm/CrmNav";
import CustomerActions, { CustomerLite } from "@/components/crm/CustomerActions";
import { NotesPanel, ComposerPanel, DocumentsPanel, DocumentStatusSelect, OptInsPanel, TagsPanel, AddToCampaignControl } from "@/components/crm/ProfilePanels";
import { TemplateForm, DeleteTemplateButton } from "@/components/crm/TemplateTools";
import {
  getDb, getTenantId, getCustomerDetail, buildActivity, customerName, fmtMoney, fmtDate, fmtDateTime,
} from "@/lib/crm/data";

export const metadata: Metadata = { title: "Customer Profile — CRM" };
export const dynamic = "force-dynamic";

/**
 * Tree 1.3 Customer Profile — lives under the CRM (it used to sit in the
 * Customers module; /admin/customers/[id] redirects here). Sections:
 * Overview + Print History · Financial Activity split into Payments /
 * Invoices / Deposits / Refunds / Gift Cards & Store Credit from the acct_*
 * books · Documents · Notes and Activity with the tree's split (All /
 * Internal Notes / Customer Notes / System Activity / Audit History) ·
 * Communication with message history, Templates, Campaigns, and
 * opt-in/opt-out settings.
 */

const TABS = [
  { key: "overview", label: "Overview" },
  { key: "financial", label: "Financial Activity" },
  { key: "documents", label: "Documents" },
  { key: "notes", label: "Notes & Activity" },
  { key: "communication", label: "Communication" },
] as const;

type Order = { id: string; order_number: string; status: string; total: number; order_date: string | null; created_at: string; fulfillment_method: string | null; balance_due: number | null };
type Invoice = { id: string; invoice_number: string; invoice_date: string; due_date: string | null; total: number; amount_paid: number; status: string; deposit_paid: number | null };
type Receipt = { id: string; receipt_number: string; receipt_date: string; amount: number; payment_method: string | null; status: string; reference: string | null };
type Doc = { id: string; name: string; status: string; mime_type: string | null; uploaded_at: string | null; expires_at: string | null; metadata: { kind?: string } | null; order_id: string | null };
type Note = { id: string; note_type: string; body: string; is_pinned: boolean; created_at: string };
type Message = { id: string; channel: string; direction: string; status: string; subject: string | null; body: string | null; created_at: string };
type Conversation = { id: string; channel: string; status: string; subject: string | null; last_message_at: string | null };
type Task = { id: string; title: string; task_type: string; priority: string; status: string; due_at: string | null };
type GiftCard = { id: string; code: string; kind: string; status: string; initial_amount: number; balance: number; currency: string; issued_to_email: string | null; expires_at: string | null; created_at: string };
type Membership = { campaign_id: string; status: string; enrolled_at: string; sent_at: string | null; converted_at: string | null; campaign_name: string; campaign_type: string; campaign_status: string; campaign_channel: string };
type CampaignLite = { id: string; name: string; campaign_type: string; status: string; channel: string };
type Template = { id: string; name: string; channel: string; segment_definition: { subject?: string; body?: string } | null; created_at: string };

export default async function CustomerProfilePage({
  params,
  searchParams,
}: {
  params: Promise<{ id: string }>;
  searchParams: Promise<{ tab?: string; note_filter?: string; channel?: string; type_filter?: string }>;
}) {
  const { id } = await params;
  const sp = await searchParams;
  const tab = TABS.some((t) => t.key === sp.tab) ? sp.tab! : "overview";
  const db = getDb();
  const tenantId = await getTenantId(db);
  const detail = await getCustomerDetail(db, tenantId, id);
  if (!detail) notFound();
  const c = detail.customer;
  const name = customerName(c);

  const orders = detail.orders as unknown as Order[];
  const invoices = detail.invoices as unknown as Invoice[];
  const receipts = detail.receipts as unknown as Receipt[];
  const documents = detail.documents as unknown as Doc[];
  const notes = detail.notes as unknown as Note[];
  const messages = detail.messages as unknown as Message[];
  const conversations = detail.conversations as unknown as Conversation[];
  const tasks = detail.tasks as unknown as Task[];
  const giftCards = detail.giftCards as unknown as GiftCard[];
  const memberships = detail.campaignMemberships as unknown as Membership[];
  const campaigns = detail.campaigns as unknown as CampaignLite[];
  const templates = detail.templates as unknown as Template[];

  const payments = receipts.filter((r) => Number(r.amount) > 0 && r.status !== "refund");
  const deposits = receipts.filter((r) => (r.reference || "").toLowerCase().includes("deposit"));
  const refunds = receipts.filter((r) => r.status === "refund" || Number(r.amount) < 0);
  const storeCredit = receipts.filter((r) => r.payment_method === "store_credit" || r.payment_method === "gift_card");
  const activity = buildActivity(detail);
  const memberCampaignIds = new Set(memberships.map((m) => m.campaign_id));
  const addableCampaigns = campaigns.filter((cp) => !memberCampaignIds.has(cp.id));

  const tabHref = (t: string, extra?: Record<string, string>) =>
    `/admin/crm/customers/${id}?${new URLSearchParams({ tab: t, ...(extra || {}) }).toString()}`;

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>{name}</h1>
          <p>
            {c.email || "no email"} · {c.mobile_phone || c.phone || "no phone"} · customer since {fmtDate(c.customer_since || c.created_at)}
            {c.merged_into_customer_id ? " · merged record" : ""}
          </p>
        </div>
        <CustomerActions customer={c as unknown as CustomerLite} />
      </div>
      <CrmNav current="/admin/crm" />

      <div className="crm-stats">
        <div className="crm-stat"><div className="crm-stat-label">Lifetime value</div><div className="crm-stat-value">{fmtMoney(c.lifetime_value)}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Orders</div><div className="crm-stat-value">{orders.length}</div><div className="crm-stat-sub">last {fmtDate(orders[0]?.order_date || orders[0]?.created_at)}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Average order</div><div className="crm-stat-value">{fmtMoney(c.average_ticket)}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Balance due</div><div className="crm-stat-value">{fmtMoney(c.outstanding_balance)}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Stage</div><div className="crm-stat-value" style={{ fontSize: 18 }}>{(c.lifecycle_stage || "—").replace(/_/g, " ")}</div><div className="crm-stat-sub">health: {(c.lifecycle_status || "—").replace(/_/g, " ")}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Next follow-up</div><div className="crm-stat-value" style={{ fontSize: 18 }}>{fmtDate(c.next_follow_up_at)}</div></div>
      </div>

      <div className="crm-subnav" role="tablist" aria-label="Customer profile sections">
        {TABS.map((t) => (
          <Link key={t.key} href={tabHref(t.key)} className={tab === t.key ? "crm-on" : undefined}>{t.label}</Link>
        ))}
      </div>

      {tab === "overview" && (
        <div>
          <div className="crm-grid2">
            <div className="crm-card">
              <h2>Details</h2>
              <dl className="crm-dl">
                <dt>Customer type</dt><dd>{(c.customer_type || "—").replace(/_/g, " ")}</dd>
                <dt>Company</dt><dd>{c.company_name || "—"}</dd>
                <dt>Email</dt><dd>{c.email || "—"}</dd>
                <dt>Phone</dt><dd>{c.phone || "—"}</dd>
                <dt>Mobile</dt><dd>{c.mobile_phone || "—"}</dd>
                <dt>Address</dt>
                <dd>{[c.address_line1, c.address_line2, c.city, c.state, c.postal_code, c.country].filter(Boolean).join(", ") || "—"}</dd>
                <dt>Date of birth</dt><dd>{fmtDate(c.date_of_birth)}</dd>
                <dt>Preferred contact</dt><dd>{c.preferred_contact_method || "—"}</dd>
                <dt>Language</dt><dd>{c.preferred_language || "—"}</dd>
                <dt>First contact</dt><dd>{fmtDateTime(c.first_contact_at)}</dd>
                <dt>Last activity</dt><dd>{fmtDateTime(c.last_activity_at)}</dd>
                <dt>Spend (30d / 365d)</dt><dd>{fmtMoney(c.total_spend_30d)} / {fmtMoney(c.total_spend_365d)}</dd>
              </dl>
            </div>
            <div>
              <TagsPanel customerId={c.id} assigned={detail.customerTags} allTags={detail.allTags as { id: string; name: string }[]} />
              <div className="crm-card">
                <h3>Segments</h3>
                {detail.segments.length === 0 && <p className="crm-muted">Not a member of any segment right now. Segments refresh from their rules.</p>}
                <div className="crm-chips">
                  {detail.segments.map((s) => (
                    <Link key={s.id} className="crm-chip" href={`/admin/crm/segments/${s.id}`}>{s.name}</Link>
                  ))}
                </div>
                <h3 style={{ marginTop: 18 }}>Open tasks</h3>
                {tasks.filter((t) => t.status === "open").length === 0 && <p className="crm-muted">No open tasks.</p>}
                <div className="crm-timeline">
                  {tasks.filter((t) => t.status === "open").map((t) => (
                    <div className="crm-tl-item" key={t.id}>
                      <span className="crm-tl-dot" />
                      <div>
                        <div style={{ fontWeight: 600 }}>{t.title}</div>
                        <div className="crm-muted crm-small">{t.task_type.replace(/_/g, " ")} · {t.priority} · due {fmtDate(t.due_at)}</div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
          <div className="crm-card">
            <h2>Print &amp; order history</h2>
            <div className="crm-tablewrap">
              <table className="crm-table">
                <thead><tr><th>Order</th><th>Date</th><th>Fulfillment</th><th>Status</th><th>Total</th><th>Balance due</th></tr></thead>
                <tbody>
                  {orders.map((o) => (
                    <tr key={o.id}>
                      <td style={{ fontWeight: 600 }}>{o.order_number}</td>
                      <td>{fmtDate(o.order_date || o.created_at)}</td>
                      <td>{(o.fulfillment_method || "—").replace(/_/g, " ")}</td>
                      <td><span className="crm-pill">{o.status}</span></td>
                      <td>{fmtMoney(o.total)}</td>
                      <td>{fmtMoney(o.balance_due)}</td>
                    </tr>
                  ))}
                  {orders.length === 0 && <tr><td colSpan={6} className="crm-empty">No orders yet for this customer.</td></tr>}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      )}

      {tab === "financial" && (
        <div>
          <div className="crm-card">
            <h2>Invoices</h2>
            <div className="crm-tablewrap">
              <table className="crm-table">
                <thead><tr><th>Invoice</th><th>Issued</th><th>Due</th><th>Total</th><th>Paid</th><th>Deposit</th><th>Status</th></tr></thead>
                <tbody>
                  {invoices.map((inv) => (
                    <tr key={inv.id}>
                      <td style={{ fontWeight: 600 }}>{inv.invoice_number}</td>
                      <td>{fmtDate(inv.invoice_date)}</td>
                      <td>{fmtDate(inv.due_date)}</td>
                      <td>{fmtMoney(inv.total)}</td>
                      <td>{fmtMoney(inv.amount_paid)}</td>
                      <td>{fmtMoney(inv.deposit_paid)}</td>
                      <td><span className="crm-pill">{inv.status.replace(/_/g, " ")}</span></td>
                    </tr>
                  ))}
                  {invoices.length === 0 && <tr><td colSpan={7} className="crm-empty">No invoices for this customer.</td></tr>}
                </tbody>
              </table>
            </div>
          </div>
          <div className="crm-card">
            <h2>Payments</h2>
            <div className="crm-tablewrap">
              <table className="crm-table">
                <thead><tr><th>Receipt</th><th>Date</th><th>Method</th><th>Amount</th><th>Status</th></tr></thead>
                <tbody>
                  {payments.map((r) => (
                    <tr key={r.id}><td style={{ fontWeight: 600 }}>{r.receipt_number}</td><td>{fmtDate(r.receipt_date)}</td><td>{(r.payment_method || "—").replace(/_/g, " ")}</td><td>{fmtMoney(r.amount)}</td><td><span className="crm-pill">{r.status}</span></td></tr>
                  ))}
                  {payments.length === 0 && <tr><td colSpan={5} className="crm-empty">No payments recorded.</td></tr>}
                </tbody>
              </table>
            </div>
          </div>
          <div className="crm-grid2">
            <div className="crm-card">
              <h2>Deposits</h2>
              {deposits.length === 0 && <p className="crm-muted">No deposits taken.</p>}
              {deposits.map((r) => (
                <div key={r.id} className="crm-small" style={{ padding: "4px 0" }}>{r.receipt_number} · {fmtDate(r.receipt_date)} · {fmtMoney(r.amount)} · {r.reference}</div>
              ))}
            </div>
            <div className="crm-card">
              <h2>Refunds</h2>
              {refunds.length === 0 && <p className="crm-muted">No refunds issued.</p>}
              {refunds.map((r) => (
                <div key={r.id} className="crm-small" style={{ padding: "4px 0" }}>
                  {r.receipt_number} · {fmtDate(r.receipt_date)} · <span style={{ color: "#c62f3b" }}>{fmtMoney(r.amount)}</span> · {r.reference || ""}
                </div>
              ))}
            </div>
          </div>
          <div className="crm-card">
            <h2>Gift cards &amp; store credit</h2>
            <h3>Cards &amp; credit on file</h3>
            {giftCards.length === 0 && <p className="crm-muted">No gift cards or store credit issued to this customer.</p>}
            {giftCards.map((g) => (
              <div key={g.id} className="crm-small" style={{ padding: "4px 0" }}>
                <span style={{ fontWeight: 600 }}>{g.code}</span> · {g.kind.replace(/_/g, " ")} · balance {fmtMoney(g.balance)} of {fmtMoney(g.initial_amount)} · <span className="crm-pill">{g.status}</span>
                {g.expires_at ? ` · expires ${fmtDate(g.expires_at)}` : ""} · issued {fmtDate(g.created_at)}
              </div>
            ))}
            <h3 style={{ marginTop: 16 }}>Gift card &amp; store credit history</h3>
            {storeCredit.length === 0 && <p className="crm-muted">No gift card or store credit activity.</p>}
            {storeCredit.map((r) => (
              <div key={r.id} className="crm-small" style={{ padding: "4px 0" }}>
                {r.receipt_number} · {fmtDate(r.receipt_date)} · {(r.payment_method || "").replace(/_/g, " ")} · {fmtMoney(r.amount)}
              </div>
            ))}
          </div>
        </div>
      )}

      {tab === "documents" && (
        <div>
          <DocumentsPanel customerId={c.id} />
          <div className="crm-card">
            <h2>Documents</h2>
            <div className="crm-tablewrap">
              <table className="crm-table">
                <thead><tr><th>Document name</th><th>Type</th><th>Linked order</th><th>Uploaded</th><th>Expires</th><th>Status</th><th>Actions</th></tr></thead>
                <tbody>
                  {documents.map((d) => (
                    <tr key={d.id}>
                      <td style={{ fontWeight: 600 }}>{d.name}</td>
                      <td>{d.metadata?.kind || "—"}</td>
                      <td>{d.order_id ? d.order_id.slice(0, 8) : "—"}</td>
                      <td>{fmtDate(d.uploaded_at)}</td>
                      <td>{d.expires_at ? fmtDate(d.expires_at) : "—"}</td>
                      <td><span className="crm-pill">{d.status.replace(/_/g, " ")}</span></td>
                      <td><DocumentStatusSelect customerId={c.id} documentId={d.id} status={d.status} /></td>
                    </tr>
                  ))}
                  {documents.length === 0 && <tr><td colSpan={7} className="crm-empty">No documents on file.</td></tr>}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      )}

      {tab === "notes" && (
        <div>
          <div className="crm-toolbar">
            {[
              { k: "", label: "All" },
              { k: "internal", label: "Internal notes" },
              { k: "customer", label: "Customer notes" },
              { k: "system", label: "System activity" },
              { k: "audit", label: "Audit history" },
            ].map((f) => (
              <Link key={f.k} className={`crm-chip${(sp.note_filter || "") === f.k ? " crm-on" : ""}`} href={tabHref("notes", f.k ? { note_filter: f.k } : {})}>
                {f.label}
              </Link>
            ))}
          </div>
          <NotesPanel customerId={c.id} />
          <div className="crm-card">
            <h2>Activity</h2>
            <div className="crm-timeline">
              {activity
                .filter((a) => {
                  const f = sp.note_filter || "";
                  if (!f) return true;
                  return a.cat === f;
                })
                .map((a, i) => (
                  <div className="crm-tl-item" key={i}>
                    <span className="crm-tl-dot" />
                    <div>
                      <div style={{ fontWeight: 600 }}>{a.title}</div>
                      {a.body && <div className="crm-small">{a.body}</div>}
                      <div className="crm-muted crm-small">{fmtDateTime(a.at)}</div>
                    </div>
                  </div>
                ))}
              {activity.filter((a) => { const f = sp.note_filter || ""; return !f || a.cat === f; }).length === 0 && (
                <p className="crm-muted">Nothing in this part of the history yet.</p>
              )}
            </div>
          </div>
          <div className="crm-card">
            <h2>Notes</h2>
            {notes
              .filter((n) => {
                const f = sp.note_filter || "";
                if (!f) return true;
                if (f === "internal") return n.note_type === "internal";
                if (f === "customer") return n.note_type === "customer";
                if (f === "system") return n.note_type === "system";
                if (f === "audit") return n.note_type === "audit";
                return true;
              })
              .map((n) => (
                <div key={n.id} style={{ padding: "6px 0", borderBottom: "1px solid #f0f0f2" }}>
                  {n.is_pinned
                    ? <span className="crm-pill crm-violet">Pinned · {n.note_type}</span>
                    : <span className="crm-pill">{n.note_type}</span>}{" "}
                  <span>{n.body}</span>
                  <div className="crm-muted crm-small">{fmtDateTime(n.created_at)}</div>
                </div>
              ))}
            {notes.length === 0 && <p className="crm-muted">No notes yet.</p>}
            {notes.length > 0 && (sp.note_filter || "") !== "" && notes.filter((n) => n.note_type === (sp.note_filter || "")).length === 0 && (
              <p className="crm-muted">No notes of this kind yet.</p>
            )}
          </div>
        </div>
      )}

      {tab === "communication" && (
        <div>
          <div className="crm-toolbar">
            <span className="crm-muted">Filter:</span>
            {[
              { k: "", label: "All channels" },
              { k: "email", label: "Email" },
              { k: "sms", label: "SMS" },
            ].map((f) => (
              <Link key={f.k} className={`crm-chip${(sp.channel || "") === f.k ? " crm-on" : ""}`} href={tabHref("communication", f.k ? { channel: f.k } : {})}>{f.label}</Link>
            ))}
            {[
              { k: "", label: "All types" },
              { k: "inbound", label: "Received" },
              { k: "outbound", label: "Sent" },
            ].map((f) => (
              <Link key={`t-${f.k}`} className={`crm-chip${(sp.type_filter || "") === f.k ? " crm-on" : ""}`} href={tabHref("communication", { ...(sp.channel ? { channel: sp.channel } : {}), ...(f.k ? { type_filter: f.k } : {}) })}>{f.label}</Link>
            ))}
          </div>
          <ComposerPanel customerId={c.id} email={c.email} phone={c.mobile_phone || c.phone} />
          <div className="crm-grid2">
            <div className="crm-card">
              <h2>Conversations</h2>
              {conversations.length === 0 && <p className="crm-muted">No conversations yet. Sending the first message opens one.</p>}
              <div className="crm-timeline">
                {conversations.map((cv) => (
                  <div className="crm-tl-item" key={cv.id}>
                    <span className="crm-tl-dot" />
                    <div>
                      <div style={{ fontWeight: 600 }}>{cv.subject || `${cv.channel} conversation`}</div>
                      <div className="crm-muted crm-small">{cv.channel} · {cv.status} · last message {fmtDateTime(cv.last_message_at)}</div>
                    </div>
                  </div>
                ))}
              </div>
              <h3 style={{ marginTop: 16 }}>Message history</h3>
              <div className="crm-timeline">
                {messages
                  .filter((m) => (!sp.channel || m.channel === sp.channel) && (!sp.type_filter || m.direction === sp.type_filter))
                  .map((m) => (
                    <div className="crm-tl-item" key={m.id}>
                      <span className="crm-tl-dot" />
                      <div>
                        <div style={{ fontWeight: 600 }}>
                          {m.direction === "outbound" ? "Sent" : "Received"} · {m.channel} · <span className="crm-pill">{m.status}</span>
                          {m.subject ? ` · ${m.subject}` : ""}
                        </div>
                        <div className="crm-small">{m.body}</div>
                        <div className="crm-muted crm-small">{fmtDateTime(m.created_at)}</div>
                      </div>
                    </div>
                  ))}
                {messages.length === 0 && <p className="crm-muted">No messages yet.</p>}
              </div>
            </div>
            <OptInsPanel
              customerId={c.id}
              initial={{
                marketing_email_opt_in: Boolean(c.marketing_email_opt_in),
                marketing_sms_opt_in: Boolean(c.marketing_sms_opt_in),
                transactional_email_opt_in: Boolean(c.transactional_email_opt_in),
                transactional_sms_opt_in: Boolean(c.transactional_sms_opt_in),
                do_not_call: Boolean(c.do_not_call),
                do_not_contact: Boolean(c.do_not_contact),
                preferred_payment_method: (detail.preferences as { preferred_payment_method?: string } | null)?.preferred_payment_method || "",
                communication_notes: (detail.preferences as { communication_notes?: string } | null)?.communication_notes || "",
                notification_frequency: (detail.preferences as { notification_frequency?: string } | null)?.notification_frequency || "",
              }}
            />
          </div>
          <div className="crm-grid2">
            <div className="crm-card">
              <h2>Campaigns</h2>
              {memberships.length === 0 && <p className="crm-muted">Not a member of any campaign yet.</p>}
              <div className="crm-timeline">
                {memberships.map((m) => (
                  <div className="crm-tl-item" key={m.campaign_id}>
                    <span className="crm-tl-dot" />
                    <div>
                      <div style={{ fontWeight: 600 }}>{m.campaign_name} <span className="crm-pill">{m.status}</span></div>
                      <div className="crm-muted crm-small">
                        {m.campaign_type.replace(/_/g, " ")} · {m.campaign_channel} · campaign {m.campaign_status} · enrolled {fmtDate(m.enrolled_at)}
                        {m.sent_at ? ` · sent ${fmtDate(m.sent_at)}` : ""}{m.converted_at ? ` · converted ${fmtDate(m.converted_at)}` : ""}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
              <AddToCampaignControl customerId={c.id} campaigns={addableCampaigns.map((cp) => ({ id: cp.id, name: cp.name }))} />
            </div>
            <div className="crm-card">
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: 10 }}>
                <h2 style={{ margin: 0 }}>Templates</h2>
                <TemplateForm />
              </div>
              <p className="crm-muted crm-small">Reusable email and SMS copy — pick one in the composer above and it fills the message in. (Tree 1.3: templates live here, in Communication.)</p>
              {templates.map((t) => (
                <div key={t.id} style={{ padding: "8px 0", borderBottom: "1px solid #f0f0f2" }}>
                  <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 10 }}>
                    <span style={{ fontWeight: 600 }}>{t.name}</span>
                    <span style={{ display: "inline-flex", gap: 6, alignItems: "center" }}>
                      <span className="crm-pill">{t.channel}</span>
                      <DeleteTemplateButton id={t.id} />
                    </span>
                  </div>
                  {t.segment_definition?.subject && <div style={{ fontWeight: 600, marginTop: 4 }}>{t.segment_definition.subject}</div>}
                  <div className="crm-small" style={{ whiteSpace: "pre-wrap" }}>{t.segment_definition?.body || ""}</div>
                  <div className="crm-muted crm-small">Created {fmtDate(t.created_at)}</div>
                </div>
              ))}
              {templates.length === 0 && <p className="crm-muted">No templates yet — create the first one.</p>}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
