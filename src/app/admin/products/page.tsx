import type { Metadata } from "next";
import Link from "next/link";
import {
  fetchAdminCategories,
  fetchJoinedCatalogPage,
} from "@/lib/admin/joined-catalog";
import { CatalogStatusToggle } from "@/components/admin/erp-actions";
import { ListingEditor, type CategoryOption } from "@/components/admin/listing-editor";
import type { CatalogSort } from "@/lib/supabase";

export const metadata: Metadata = { title: "Products — Admin" };
export const dynamic = "force-dynamic";

// Products runs on the SAME joined catalog as the shop and /admin/catalog
// (the storefront feed — supplier_catalog_products under the categories
// tree). Its rows are the front-end items with their publish state: what
// you have designed and published sells; the rest are blanks one click
// from the studio. The old 36-row `products` list is gone from this page —
// those products are still here, as the published rows of the one catalog.

type Params = {
  q?: string;
  design?: string;
  sort?: string;
  dir?: string;
  page?: string;
};

function toCatalogSort(sort?: string, dir?: string): CatalogSort | undefined {
  if (sort === "name") return dir === "desc" ? "name-desc" : "name";
  if (sort === "variants") return dir === "asc" ? "variants-asc" : "variants";
  if (sort === "newest") return "newest";
  return undefined;
}

function pathLabels(
  nodes: { id: string; parent_id: string | null; name: string }[],
): CategoryOption[] {
  const byId = new Map(nodes.map((n) => [n.id, n]));
  const labelFor = (id: string): string => {
    const parts: string[] = [];
    let cur = byId.get(id);
    const seen = new Set<string>();
    while (cur && !seen.has(cur.id)) {
      seen.add(cur.id);
      parts.unshift(cur.name);
      cur = cur.parent_id ? byId.get(cur.parent_id) : undefined;
    }
    return parts.join(" › ");
  };
  return nodes.map((n) => ({ id: n.id, label: labelFor(n.id) }));
}

export default async function AdminProductsPage({
  searchParams,
}: {
  searchParams: Promise<Params>;
}) {
  const params = await searchParams;
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const design =
    params.design === "designed" || params.design === "not-designed" ? params.design : undefined;
  const sort = toCatalogSort(params.sort, params.dir);

  const [result, catNodes] = await Promise.all([
    fetchJoinedCatalogPage({ search: params.q, design, sort, page }),
    fetchAdminCategories(),
  ]);
  const categoryOptions = pathLabels(catNodes);
  const totalPages = Math.ceil(result.total / result.perPage);

  const href = (over: Partial<Omit<Params, "page">> & { page?: number }) => {
    const merged: Record<string, string> = {};
    const put = (k: string, v?: string | number) => {
      if (v !== undefined && v !== "" && v !== null) merged[k] = String(v);
    };
    put("q", over.q !== undefined ? over.q : params.q);
    put("design", over.design !== undefined ? over.design : design);
    put("sort", over.sort !== undefined ? over.sort : params.sort);
    put("dir", over.dir !== undefined ? over.dir : params.dir);
    put("page", over.page !== undefined ? over.page : undefined);
    const qs = new URLSearchParams(merged).toString();
    return qs ? `/admin/products?${qs}` : "/admin/products";
  };

  const sortHeader = (label: string, key: string, tip: string) => {
    const active = params.sort === key;
    const nextDir = active && params.dir !== "desc" ? "desc" : "asc";
    return (
      <Link
        href={href({ sort: key, dir: key === "newest" ? undefined : nextDir, page: 1 })}
        data-tip={tip}
        style={{ color: "#202126", textDecoration: "none", fontWeight: active ? 700 : undefined }}
      >
        {label}
        {active ? (key === "newest" ? " ↓" : params.dir === "desc" ? " ↓" : " ↑") : ""}
      </Link>
    );
  };

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Products</h1>
        <p>
          {result.total.toLocaleString()} products — everything on your shop. The ones you have
          designed and published are the ones selling; every other row is a blank one click from
          the studio.
        </p>
      </div>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <form method="get" className="fabric-toolbar" style={{ flexWrap: "wrap", borderBottom: "1px solid #e6e6ee", margin: 0 }}>
          <input
            name="q"
            defaultValue={params.q || ""}
            placeholder="Search products…"
            className="fabric-input fabric-search"
            data-tip="Type part of a product's name — yours or the supplier's — then press Search."
          />
          <select
            className="fabric-select"
            name="design"
            defaultValue={design || ""}
            data-tip="Designed means you have made a design on the blank. Published means it is live in the shop, selling."
            aria-label="Design status"
          >
            <option value="">Designed &amp; not designed</option>
            <option value="designed">Designed</option>
            <option value="not-designed">Not designed</option>
          </select>
          <select
            className="fabric-select"
            name="sort"
            defaultValue={params.sort || ""}
            data-tip="Change the order of the list."
            aria-label="Sort"
          >
            <option value="">Shop order</option>
            <option value="name">Name</option>
            <option value="variants">Most variants</option>
            <option value="newest">Newest</option>
          </select>
          <button type="submit" className="fabric-btn fabric-btn-sm" data-tip="Show the list with these choices.">
            Search
          </button>
          {(params.q || design || params.sort) && (
            <Link href="/admin/products" className="fabric-btn fabric-btn-sm" data-tip="Clear the search and filters and show everything again.">
              Clear
            </Link>
          )}
          <Link
            href="/admin/studio/new-design"
            className="fabric-btn fabric-btn-primary fabric-btn-sm"
            data-tip="Start a brand-new design the guided way — pick a category, then a subcategory, then the product, one step at a time."
          >
            + New Design
          </Link>
        </form>

        <table className="fabric-table">
          <thead>
            <tr>
              <th></th>
              <th>{sortHeader("Product", "name", "Put the list in name order.")}</th>
              <th>Publish state</th>
              <th>Price</th>
              <th>{sortHeader("Variants", "variants", "Put the list in order of how many sizes and colors each product has.")}</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {result.rows.map((p) => (
              <tr key={p.id}>
                <td>
                  {p.image_url ? (
                    <img src={p.image_url} alt="" width={40} height={40} style={{ objectFit: "cover", borderRadius: 8 }} />
                  ) : (
                    "—"
                  )}
                </td>
                <td>
                  <div style={{ fontWeight: 600 }}>{p.name}</div>
                  <div style={{ fontSize: 12, color: "#55565e" }}>
                    {p.category_path.join(" › ") || "No shelf yet"}
                    {p.supplier_name ? ` · ${p.supplier_name}` : ""}
                  </div>
                  {p.edited && <span className="fabric-pill purple">Edited by you</span>}
                  {p.is_hidden && <span className="fabric-pill gray">Hidden from shop</span>}
                </td>
                <td>
                  {p.design_status === "published" ? (
                    <span className="fabric-pill green">Published</span>
                  ) : p.design_status === "designed" ? (
                    <span className="fabric-pill amber">Designed</span>
                  ) : (
                    <span className="fabric-pill gray">Not designed</span>
                  )}
                  {p.published_product && p.published_product.status !== "published" && (
                    <div style={{ fontSize: 12, marginTop: 4 }}>
                      Product is {p.published_product.status}
                    </div>
                  )}
                </td>
                <td style={{ whiteSpace: "nowrap" }}>
                  {p.listing_price != null ? (
                    <>
                      <div style={{ fontWeight: 600 }}>${p.listing_price.toFixed(2)}</div>
                      <div style={{ fontSize: 12, color: "#55565e" }}>your price</div>
                    </>
                  ) : p.min_price != null ? (
                    <div>from ${p.min_price.toFixed(2)}</div>
                  ) : (
                    "—"
                  )}
                </td>
                <td>{p.variant_count} variants</td>
                <td>
                  <div className="fabric-actions">
                    <Link
                      href={`/admin/studio?catalogProduct=${p.id}&name=${encodeURIComponent(p.name)}`}
                      className="fabric-btn fabric-btn-sm fabric-btn-primary"
                      data-tip="Open this product in the Design Studio with it already picked, ready to design on."
                    >
                      Design now
                    </Link>
                    <ListingEditor
                      productId={p.id}
                      name={p.name}
                      supplierName={p.originalName}
                      description={p.description}
                      price={p.listing_price}
                      categoryId={p.category_id}
                      categories={categoryOptions}
                      edited={p.edited}
                    />
                    {p.published_product && (
                      <>
                        <Link
                          href={`/product/${p.published_product.id}`}
                          className="fabric-btn fabric-btn-sm"
                          data-tip="See the product page shoppers buy from."
                        >
                          View live
                        </Link>
                        <CatalogStatusToggle
                          productId={p.published_product.id}
                          status={p.published_product.status}
                        />
                      </>
                    )}
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {result.rows.length === 0 && <div className="fabric-empty">No products found.</div>}

        {totalPages > 1 && (
          <div style={{ display: "flex", gap: 8, justifyContent: "center", padding: 16 }}>
            {page > 1 && (
              <Link href={href({ page: page - 1 })} className="fabric-btn fabric-btn-sm" data-tip="Go back one page in the product list.">
                ← Prev
              </Link>
            )}
            <span style={{ padding: "7px 12px", fontSize: 13, color: "#55565e" }}>
              Page {page} of {totalPages}
            </span>
            {page < totalPages && (
              <Link href={href({ page: page + 1 })} className="fabric-btn fabric-btn-sm" data-tip="Go forward one page in the product list.">
                Next →
              </Link>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
