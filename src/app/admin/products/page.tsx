import type { Metadata } from "next";
import { createServerClient } from "@/lib/supabase";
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

  const db = createServerClient();
  let query = db
    .from("products")
    .select("id, name, slug, status, created_at", { count: "exact" })
    .order("created_at", { ascending: false })
    .range((page - 1) * perPage, page * perPage - 1);

  if (q) query = query.ilike("name", `%${q}%`);
  const { data: products, count } = await query;
  const totalPages = Math.ceil((count || 0) / perPage);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Products</h1>
        <p>{(count || 0).toLocaleString()} products — click Design to open in the studio</p>
      </div>

      <div className="fabric-toolbar">
        <form method="GET" style={{ display: "flex", gap: 8 }}>
          <input
            name="q"
            defaultValue={q}
            placeholder="Search products…"
            className="fabric-search"
            data-tip="Type part of a product’s name, then press Search to find it in your list."
          />
          <button type="submit" className="fabric-btn fabric-btn-sm" data-tip="Look through your products for the words you typed.">Search</button>
        </form>
        <Link href="/admin/studio/new-design" className="fabric-btn fabric-btn-primary fabric-btn-sm" data-tip="Start a brand-new design the guided way — pick a category, then a subcategory, then the product, one step at a time.">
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
                      href="/admin/studio/new-design"
                      className="fabric-btn fabric-btn-sm fabric-btn-primary"
                      data-tip="Start a new design the guided way — pick a category, then a subcategory, then the product, one step at a time."
                    >
                      Design
                    </Link>
                    {p.slug && (
                      <Link href={`/product/${p.slug}`} className="fabric-btn fabric-btn-sm" data-tip="See this product’s page exactly as shoppers see it.">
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
            <Link href={`/admin/products?q=${encodeURIComponent(q)}&page=${page - 1}`} className="fabric-btn fabric-btn-sm" data-tip="Go back one page in the product list.">
              ← Prev
            </Link>
          )}
          <span style={{ padding: "7px 12px", fontSize: 13, color: "#7c7e89" }}>
            Page {page} of {totalPages}
          </span>
          {page < totalPages && (
            <Link href={`/admin/products?q=${encodeURIComponent(q)}&page=${page + 1}`} className="fabric-btn fabric-btn-sm" data-tip="Go forward one page in the product list.">
              Next →
            </Link>
          )}
        </div>
      )}
    </div>
  );
}
