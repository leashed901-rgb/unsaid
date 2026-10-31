import type { Metadata } from "next";
import Link from "next/link";
import { createServerClient } from "@/lib/supabase";
import {
  fetchAdminCategoryTree,
  fetchJoinedCatalogPage,
  type AdminCategoryNode,
} from "@/lib/admin/joined-catalog";
import { CatalogStatusToggle, CatalogCollectionAssign, CreateCategoryForm } from "@/components/admin/erp-actions";
import { CategoryEditor, ListingEditor, type CategoryOption } from "@/components/admin/listing-editor";
import type { CatalogSort } from "@/lib/supabase";

export const metadata: Metadata = { title: "Product Catalog — Admin" };
export const dynamic = "force-dynamic";

// THE catalog admin: one joined catalog — the storefront feed itself
// (supplier_catalog_products under the same categories tree the shop
// groups by, the studio picker's own contract). There is no second
// product list: every item on the front end is here, and her edits
// (catalog_listing_overrides) are the values shown.

type Params = {
  categoryId?: string;
  source?: string; // legacy: old storefront/supplier links land here, on the one joined view
  supplierId?: string;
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

function flattenOptions(nodes: AdminCategoryNode[], prefix = ""): CategoryOption[] {
  const out: CategoryOption[] = [];
  for (const n of nodes) {
    out.push({ id: n.id, label: prefix + n.name });
    out.push(...flattenOptions(n.children, prefix + n.name + " › "));
  }
  return out;
}

export default async function CatalogAdminPage({
  searchParams,
}: {
  searchParams: Promise<Params>;
}) {
  const params = await searchParams;
  const page = Math.max(1, parseInt(params.page || "1", 10));
  // Legacy links: ?source=supplier&supplierId=X lands on the joined view
  // with that supplier as a filter; ?source=storefront is just the view.
  const supplierId = params.supplierId || undefined;
  const design =
    params.design === "designed" || params.design === "not-designed" ? params.design : undefined;
  const sort = toCatalogSort(params.sort, params.dir);

  const [tree, result] = await Promise.all([
    fetchAdminCategoryTree(),
    fetchJoinedCatalogPage({
      categoryId: params.categoryId,
      search: params.q,
      supplierId,
      design,
      sort,
      page,
    }),
  ]);
  const sb = createServerClient();
  const { data: suppliers } = await sb.from("suppliers").select("id, slug, name").order("name");
  const categoryOptions = flattenOptions(tree.nodes);

  // Collections + current memberships for this page's rows
  // (product_collections shares the catalog id space).
  const { data: cols } = await sb.from("collections").select("id, name").order("name");
  const collections = (cols ?? []) as { id: string; name: string }[];
  const memberships = new Map<string, string[]>();
  const rowIds = result.rows.map((r) => r.id);
  if (rowIds.length) {
    const { data: links } = await sb
      .from("product_collections")
      .select("product_id, collection_id")
      .in("product_id", rowIds);
    for (const l of links ?? []) {
      const arr = memberships.get(l.product_id as string) || [];
      arr.push(l.collection_id as string);
      memberships.set(l.product_id as string, arr);
    }
  }

  const totalPages = Math.ceil(result.total / result.perPage);
  const activeCategory = params.categoryId
    ? tree.flat.find((n) => n.id === params.categoryId)
    : undefined;

  const href = (over: Partial<Omit<Params, "page">> & { page?: number }) => {
    const merged: Record<string, string> = {};
    const put = (k: string, v?: string | number) => {
      if (v !== undefined && v !== "" && v !== null) merged[k] = String(v);
    };
    put("categoryId", over.categoryId !== undefined ? over.categoryId : params.categoryId);
    put("supplierId", over.supplierId !== undefined ? over.supplierId : supplierId);
    put("q", over.q !== undefined ? over.q : params.q);
    put("design", over.design !== undefined ? over.design : design);
    put("sort", over.sort !== undefined ? over.sort : params.sort);
    put("dir", over.dir !== undefined ? over.dir : params.dir);
    put("page", over.page !== undefined ? over.page : undefined);
    const qs = new URLSearchParams(merged).toString();
    return qs ? `/admin/catalog?${qs}` : "/admin/catalog";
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

  const TreeNodes = ({ nodes, depth }: { nodes: AdminCategoryNode[]; depth: number }) => (
    <ul>
      {nodes.map((n) => (
        <li key={n.id}>
          <span style={{ display: "inline-flex", gap: 6, alignItems: "baseline", flexWrap: "wrap" }}>
            <Link
              href={href({ categoryId: n.id, page: 1 })}
              className={params.categoryId === n.id ? "active" : ""}
              data-tip={`Show the products on “${n.name}” and every shelf under it — the same shelves shoppers see.`}
              style={n.is_active ? undefined : { opacity: 0.65 }}
            >
              {n.name}
            </Link>
            <span style={{ fontSize: 12, color: "#55565e" }}>{n.subtree_count.toLocaleString()}</span>
            {!n.is_active && <span className="fabric-pill gray">Off</span>}
          </span>
          <CategoryEditor
            category={{
              id: n.id,
              name: n.name,
              description: n.description,
              parent_id: n.parent_id,
              sort_order: n.sort_order,
              is_active: n.is_active,
            }}
            categories={categoryOptions}
          />
          {n.children.length > 0 && <TreeNodes nodes={n.children} depth={depth + 1} />}
        </li>
      ))}
    </ul>
  );

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Product Catalog</h1>
        <p>
          {result.total.toLocaleString()} products — every item on your shop, on the same shelves
          shoppers see{activeCategory ? <> · shelf: <strong>{activeCategory.name}</strong></> : ""}
        </p>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "260px 1fr", gap: 16, alignItems: "start" }}>
        <div className="fabric-card fabric-sidebar-tree">
          <div style={{ fontWeight: 700, marginBottom: 6 }}>Categories</div>
          <ul>
            <li>
              <Link href={href({ categoryId: "", page: 1 })} className={!params.categoryId ? "active" : ""} data-tip="Show every product, whatever shelf it sits on.">
                All products
              </Link>
            </li>
          </ul>
          <TreeNodes nodes={tree.nodes} depth={0} />
          <div style={{ marginTop: 14 }}>
            <div style={{ fontWeight: 700, marginBottom: 6 }}>Create category</div>
            <CreateCategoryForm parents={categoryOptions} />
          </div>
        </div>

        <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
          <form method="get" className="fabric-toolbar" style={{ flexWrap: "wrap", borderBottom: "1px solid #e6e6ee", margin: 0 }}>
            {params.categoryId && <input type="hidden" name="categoryId" value={params.categoryId} />}
            <input
              className="fabric-input fabric-search"
              name="q"
              defaultValue={params.q || ""}
              placeholder="Search products…"
              data-tip="Type part of a product's name — yours or the supplier's — then press Search."
            />
            <select
              className="fabric-select"
              name="supplierId"
              defaultValue={supplierId || ""}
              data-tip="Show only one printing supplier's products — the company that makes and ships them."
              aria-label="Supplier"
            >
              <option value="">All suppliers</option>
              {(suppliers || []).map((s: any) => (
                <option key={s.id} value={s.id}>{s.name}</option>
              ))}
            </select>
            <select
              className="fabric-select"
              name="design"
              defaultValue={design || ""}
              data-tip="Designed means you have made a design on the blank. Not designed means it is still a plain blank waiting for one."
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
            <button className="fabric-btn fabric-btn-sm" type="submit" data-tip="Show the list with these choices.">
              Search
            </button>
            {(params.q || supplierId || design || params.sort) && (
              <Link href={href({ q: "", supplierId: "", design: "", sort: "", dir: "", page: 1 })} className="fabric-btn fabric-btn-sm" data-tip="Clear the search and filters and show the whole shelf again.">
                Clear
              </Link>
            )}
          </form>

          <table className="fabric-table">
            <thead>
              <tr>
                <th></th>
                <th>{sortHeader("Product", "name", "Put the list in name order.")}</th>
                <th>Category</th>
                <th>Supplier</th>
                <th>Price</th>
                <th>{sortHeader("Variants", "variants", "Put the list in order of how many sizes and colors each product has.")}</th>
                <th>Design status</th>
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
                    {p.originalName && (
                      <div style={{ fontSize: 12, color: "#55565e" }}>Supplier calls it: {p.originalName}</div>
                    )}
                    {p.edited && <span className="fabric-pill purple">Edited by you</span>}
                    {p.is_hidden && <span className="fabric-pill gray">Hidden from shop</span>}
                    {p.description && (
                      <div style={{ fontSize: 12, color: "#55565e", maxWidth: 340 }}>{p.description.slice(0, 140)}</div>
                    )}
                  </td>
                  <td style={{ fontSize: 13 }}>{p.category_path.join(" › ") || "—"}</td>
                  <td style={{ fontSize: 13 }}>{p.supplier_name || "—"}</td>
                  <td style={{ whiteSpace: "nowrap" }}>
                    {p.listing_price != null ? (
                      <>
                        <div style={{ fontWeight: 600 }}>${p.listing_price.toFixed(2)}</div>
                        <div style={{ fontSize: 12, color: "#55565e" }}>
                          your price{p.min_price != null ? ` · supplier from $${p.min_price.toFixed(2)}` : ""}
                        </div>
                      </>
                    ) : p.min_price != null ? (
                      <div>from ${p.min_price.toFixed(2)}</div>
                    ) : (
                      "—"
                    )}
                  </td>
                  <td>{p.variant_count} variants</td>
                  <td>
                    {p.design_status === "published" ? (
                      <span className="fabric-pill green">Designed · Published</span>
                    ) : p.design_status === "designed" ? (
                      <span className="fabric-pill amber">Designed</span>
                    ) : (
                      <span className="fabric-pill gray">Not designed</span>
                    )}
                    {p.published_product && (
                      <div style={{ fontSize: 12, marginTop: 4 }}>
                        Sells as{" "}
                        <Link href={`/product/${p.published_product.id}`} data-tip="See the product page shoppers buy from.">
                          {p.published_product.name}
                        </Link>
                      </div>
                    )}
                  </td>
                  <td>
                    <span style={{ display: "inline-flex", gap: 6, flexWrap: "wrap" }}>
                      <Link
                        className="fabric-btn fabric-btn-sm fabric-btn-primary"
                        data-tip="Open this product in the Design Studio with it already picked, ready to design on."
                        href={`/admin/studio?catalogProduct=${p.id}&name=${encodeURIComponent(p.name)}`}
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
                      <Link className="fabric-btn fabric-btn-sm" href={`/product/${p.id}`} data-tip="See this product's page the way shoppers see it.">
                        View
                      </Link>
                      <CatalogStatusToggle productId={p.id} status={p.is_hidden ? "draft" : "published"} />
                      <CatalogCollectionAssign productId={p.id} collections={collections} assigned={memberships.get(p.id) ?? []} />
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          {result.rows.length === 0 && <div className="fabric-empty">No products in this view.</div>}

          {totalPages > 1 && (
            <div style={{ display: "flex", gap: 8, justifyContent: "center", padding: 16 }}>
              {page > 1 && (
                <Link href={href({ page: page - 1 })} className="fabric-btn fabric-btn-sm" data-tip="Go back one page in the catalog.">
                  ← Prev
                </Link>
              )}
              <span style={{ padding: "7px 12px", fontSize: 13, color: "#55565e" }}>
                Page {page} of {totalPages}
              </span>
              {page < totalPages && (
                <Link href={href({ page: page + 1 })} className="fabric-btn fabric-btn-sm" data-tip="Go forward one page in the catalog.">
                  Next →
                </Link>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
