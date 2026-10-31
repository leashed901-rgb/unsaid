import type { Metadata } from "next";
import Link from "next/link";
import { createServerClient } from "@/lib/supabase";
import { TENANT_ID } from "@/lib/admin/gate";
import { listAccounts, listPortals, supplierHealth } from "@/lib/integrations/service";
import { SOCIAL_PROVIDERS, providerConfigured } from "@/lib/integrations/providers";
import Subnav from "./subnav";

export const metadata: Metadata = { title: "Integrations — Admin" };
export const dynamic = "force-dynamic";

const HEALTH_LABEL: Record<string, string> = {
  connected: "Connected",
  credentials_no_catalog: "Key set — no catalog synced",
  sync_failed: "Last sync failed",
  no_credentials: "No credentials",
};

export default async function IntegrationsOverviewPage() {
  const db = createServerClient();
  const [suppliers, accounts, portals] = await Promise.all([
    supplierHealth(db),
    listAccounts(db),
    listPortals(db),
  ]);
  const { count: upcoming } = await db
    .from("social_posts")
    .select("id", { count: "exact", head: true })
    .eq("tenant_id", TENANT_ID)
    .eq("status", "scheduled");
  const { count: publishedPosts } = await db
    .from("social_posts")
    .select("id", { count: "exact", head: true })
    .eq("tenant_id", TENANT_ID)
    .eq("status", "published");
  const configuredFlags = await Promise.all(SOCIAL_PROVIDERS.map((p) => providerConfigured(p)));
  const configuredCount = configuredFlags.filter(Boolean).length;
  const connectedCount = accounts.filter((a) => a.status === "connected").length;

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Integrations</h1>
        <p>Suppliers, social accounts, and partner portals — connection health in one place.</p>
      </div>
      <Subnav />

      <div className="fabric-kpi-grid">
        <div className="fabric-kpi" data-tip="Your printing suppliers (like Printful and Gelato). “Connected” means their key is saved and their product catalog has been copied in.">
          <div className="fabric-kpi-label">Suppliers connected</div>
          <div className="fabric-kpi-value">
            {suppliers.filter((s) => s.health === "connected").length}/{suppliers.length}
          </div>
          <div className="fabric-kpi-foot">with credentials and a synced catalog</div>
        </div>
        <div className="fabric-kpi" data-tip="How many social networks have their app keys registered — the behind-the-scenes setup that lets you connect accounts. This is done once, in Connections & Keys.">
          <div className="fabric-kpi-label">Social networks configured</div>
          <div className="fabric-kpi-value">{configuredCount}/{SOCIAL_PROVIDERS.length}</div>
          <div className="fabric-kpi-foot">OAuth apps registered</div>
        </div>
        <div className="fabric-kpi" data-tip="Social accounts you've actually signed in and linked — these are the ones posts can go out from.">
          <div className="fabric-kpi-label">Social accounts connected</div>
          <div className="fabric-kpi-value">{connectedCount}</div>
          <div className="fabric-kpi-foot">across all networks</div>
        </div>
        <div className="fabric-kpi" data-tip="Social posts you've written and scheduled for later. They go out by themselves at the time you picked.">
          <div className="fabric-kpi-label">Scheduled posts</div>
          <div className="fabric-kpi-value">{upcoming ?? 0}</div>
          <div className="fabric-kpi-foot">{publishedPosts ?? 0} already published</div>
        </div>
      </div>

      <h2 style={{ margin: "26px 0 12px" }}>Supplier integrations</h2>
      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr>
              <th>Supplier</th>
              <th>Status</th>
              <th>Catalog products</th>
              <th>Last sync</th>
              <th>Ordering</th>
            </tr>
          </thead>
          <tbody>
            {suppliers.map((s) => (
              <tr key={s.id}>
                <td><b>{s.name}</b><div className="int-muted">{s.api_base_url ?? s.slug}</div></td>
                <td>
                  <span className={`fabric-pill ${s.health === "connected" ? "green" : s.health === "no_credentials" ? "gray" : ""}`}
                    data-tip={s.health === "connected" ? "Working — the key is saved and this supplier's products are copied in." : s.health === "credentials_no_catalog" ? "The key is saved, but no products have been copied in yet." : s.health === "sync_failed" ? "The last copy-in (a “sync”) failed. The Last sync column says what went wrong." : "No key saved yet — add it under Connections & Keys."}>
                    {HEALTH_LABEL[s.health] ?? s.health}
                  </span>
                  {!s.credentialsSet && s.credentialKeys.length > 0 && (
                    <div className="int-muted">needs {s.credentialKeys.join(", ")}</div>
                  )}
                </td>
                <td>{s.catalogProducts.toLocaleString()}</td>
                <td>
                  {s.lastSync
                    ? `${new Date(s.lastSync.at).toLocaleString()} — ${s.lastSync.status}${s.lastSync.error ? ` (${s.lastSync.error})` : ""}`
                    : "Never synced"}
                </td>
                <td>{s.ordering_status ?? "—"}</td>
              </tr>
            ))}
            {suppliers.length === 0 && (
              <tr><td colSpan={5}><div className="fabric-empty">No suppliers in the directory yet.</div></td></tr>
            )}
          </tbody>
        </table>
      </div>

      <div className="int-split" style={{ marginTop: 26 }}>
        <div>
          <h2 style={{ margin: "0 0 12px" }}>Social accounts</h2>
          <div className="int-grid" style={{ gridTemplateColumns: "1fr" }}>
            {SOCIAL_PROVIDERS.map((p) => {
              const mine = accounts.filter((a) => a.network === p.id && a.status === "connected");
              return (
                <div className="int-card" key={p.id}>
                  <div className="int-row">
                    <span className="int-dot" style={{ background: p.color }} />
                    <div className="int-grow">
                      <b>{p.label}</b>
                      <div className="int-muted">
                        {mine.length
                          ? mine.map((a) => a.handle).join(", ")
                          : configuredFlags[SOCIAL_PROVIDERS.indexOf(p)]
                            ? "Ready to connect"
                            : "OAuth app not configured"}
                      </div>
                    </div>
                    <Link href="/admin/integrations/social" className="fabric-btn fabric-btn-sm"
                      data-tip={mine.length ? "See and manage the account connected here." : "Connect your account. You'll sign in on the network's own website — your password never touches this admin."}>
                      {mine.length ? "Manage" : "Connect"}
                    </Link>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
        <div>
          <h2 style={{ margin: "0 0 12px" }}>Partner portals</h2>
          <div className="int-card">
            {portals.length === 0 && <p className="int-muted">No partner portals registered yet.</p>}
            {portals.map((portal) => (
              <div className="int-row" key={portal.id} style={{ marginBottom: 10 }}>
                <div className="int-grow">
                  <b>{portal.name}</b>
                  <div className="int-muted">
                    {portal.kind} · {portal.ingest_url ? "ingest endpoint set" : "no ingest endpoint"}
                  </div>
                </div>
                <span className="fabric-pill gray">{portal.status}</span>
              </div>
            ))}
            <div className="int-actions">
              <Link href="/admin/integrations/partners" className="fabric-btn fabric-btn-primary fabric-btn-sm" data-tip="Register and manage partner portals — other sites that can receive your product shares.">
                Manage portals
              </Link>
              <Link href="/admin/integrations/calendar" className="fabric-btn fabric-btn-sm" data-tip="See your scheduled social posts on a calendar.">
                Open calendar
              </Link>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
