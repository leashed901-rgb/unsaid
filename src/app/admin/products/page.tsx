import type { Metadata } from "next";
import { tryCreateServerClient } from "@/lib/supabase";
import Link from "next/link";

export const metadata: Metadata = { title: "Products — Admin" };
export const dynamic = "force-dynamic";

export default async function AdminProductsPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; page?: string }>;
}) {
  const params = await searchParams;
  const q = params.q || "";
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const perPage = 48;

  const db = tryCreateServerClient();
  let products: any[] = [];
  let count = 0;
  let dbError: string | null = null;
  if (db) {
    try {
      let query = db
        .from("products")
        .select("id, name, slug, status, created_at", { count: "exact" })
        .order("created_at", { ascending: false })
        .range((page - 1) * perPage, page * perPage - 1);
      if (q) query = query.ilike("name", `%${q}%`);
      const res = await query;
      products = res.data || [];
      count = res.count || 0;
    } catch (err) {
      dbError = err instanceof Error ? err.message : String(err);
    }
  }
  const totalPages = Math.ceil(count / perPage);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Products</h1>
        <p>
          {db ? `${count.toLocaleString()} products — click Design to open in the studio` : "Admin OS — connect your database to load products"}
        </p>
      </div>

      {!db && (
        <div className="fabric-card" style={{ borderColor: "#f0b429" }}>
          <h2>Database not connected</h2>
          <p style={{ color: "var(--muted)", fontSize: 13, margin: "0 0 12px" }}>
            Set <code>SUPABASE_URL</code> and <code>SUPABASE_SERVICE_ROLE_KEY</code> in <code>.env</code> to load the product catalog.
          </p>
          <Link href="/admin/studio" className="fabric-btn fabric-btn-sm">Open Design Studio →</Link>
        </div>
      )}

      {db && dbError && (
        <div className="fabric-card" style={{ borderColor: "#f0b429" }}>
          <h2>Couldn’t load products</h2>
          <p style={{ color: "var(--muted)", fontSize: 13 }}><code>{dbError}</code></p>
        </div>
      )}

      {db && !dbError && (
        <>
      <div className="fabric-toolbar">
        <form method="GET" style={{ display: "flex", gap: 8 }}>
          <input
            name="q"
            defaultValue={q}
            placeholder="Search products…"
            className="fabric-search"
          />
          <button type="submit" className="fabric-btn fabric-btn-sm">Search</button>
        </form>
        <Link href="/admin/studio" className="fabric-btn fabric-btn-primary fabric-btn-sm">
          + New Design
        </Link>
      </div>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr>
              <th>Product</th>
              <th>Status</th>
              <th>Created</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {(products || []).map((p: any) => (
              <tr key={p.id}>
                <td>
                  <div style={{ fontWeight: 600 }}>{p.name}</div>
                  <div style={{ fontSize: 11, color: "#7c7e89" }} className="font-mono">
                    {p.slug || p.id.slice(0, 8)}
                  </div>
                </td>
                <td>
                  <span
                    className={`fabric-pill ${
                      p.status === "published" ? "green" : p.status === "draft" ? "amber" : "gray"
                    }`}
                  >
                    {p.status || "draft"}
                  </span>
                </td>
                <td>{new Date(p.created_at).toLocaleDateString()}</td>
                <td>
                  <div className="fabric-actions">
                    <Link
                      href={`/admin/studio?product=${p.id}`}
                      className="fabric-btn fabric-btn-sm fabric-btn-primary"
                    >
                      Design
                    </Link>
                    {p.slug && (
                      <Link href={`/product/${p.slug}`} className="fabric-btn fabric-btn-sm">
                        View
                      </Link>
                    )}
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {(!products || products.length === 0) && (
          <div className="fabric-empty">No products found.</div>
        )}
      </div>

      {totalPages > 1 && (
        <div style={{ display: "flex", gap: 8, justifyContent: "center", marginTop: 16 }}>
          {page > 1 && (
            <Link href={`/admin/products?q=${encodeURIComponent(q)}&page=${page - 1}`} className="fabric-btn fabric-btn-sm">
              ← Prev
            </Link>
          )}
          <span style={{ padding: "7px 12px", fontSize: 13, color: "#7c7e89" }}>
            Page {page} of {totalPages}
          </span>
          {page < totalPages && (
            <Link href={`/admin/products?q=${encodeURIComponent(q)}&page=${page + 1}`} className="fabric-btn fabric-btn-sm">
              Next →
            </Link>
          )}
        </div>
      )}
        </>
      )}
    </div>
  );
}
