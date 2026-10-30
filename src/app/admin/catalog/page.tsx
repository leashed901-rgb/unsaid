import type { Metadata } from "next";
import Link from "next/link";
import { createServerClient } from "@/lib/supabase";
import { categoryTree, listCatalogProducts, listSupplierCatalog } from "@/lib/orders/erp";
import { CatalogStatusToggle, CatalogNameEditor, CatalogCollectionAssign, CreateCategoryForm } from "@/components/admin/erp-actions";

export const metadata: Metadata = { title: "Product Catalog — Admin" };
export const dynamic = "force-dynamic";

// The catalog admin renders the SAME category tree structure as the public
// shop sidebar (one `categories` tree, two surfaces). Quick-add does not
// open a modal — it sends the catalog product into the Design Studio.
function TreeNodes({ nodes, activeId, depth }: { nodes: any[]; activeId?: string; depth: number }) {
  return (
    <ul>
      {nodes.map((n) => (
        <li key={n.id}>
          <Link href={`/admin/catalog?categoryId=${n.id}`} className={activeId === n.id ? "active" : ""} data-tip={`Show only the products filed under “${n.name}” — the same shelf shoppers see in the shop.`}>
            {n.name}
          </Link>
          {n.children?.length > 0 && <TreeNodes nodes={n.children} activeId={activeId} depth={depth + 1} />}
        </li>
      ))}
    </ul>
  );
}

function flatten(nodes: any[], prefix = ""): { id: string; label: string }[] {
  const out: { id: string; label: string }[] = [];
  for (const n of nodes) {
    out.push({ id: n.id, label: prefix + n.name });
    out.push(...flatten(n.children || [], prefix + n.name + " › "));
  }
  return out;
}

export default async function CatalogAdminPage({
  searchParams,
}: {
  searchParams: Promise<{ categoryId?: string; source?: string; q?: string; page?: string; supplierId?: string }>;
}) {
  const params = await searchParams;
  const source = params.source || "storefront";
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const tree = await categoryTree();
  const sb = createServerClient();
  const { data: suppliers } = await sb.from("suppliers").select("id, slug, name").order("name");

  const result = source === "supplier"
    ? await listSupplierCatalog({ search: params.q, supplierId: params.supplierId, page })
    : await listCatalogProducts({ categoryId: params.categoryId, search: params.q, page });

  // Collections + current memberships for the supplier rows
  // (product_collections shares the products/catalog id space).
  let collections: { id: string; name: string }[] = [];
  const memberships = new Map<string, string[]>();
  if (source === "supplier") {
    const { data: cols } = await sb.from("collections").select("id, name").order("name");
    collections = (cols ?? []) as any;
    const ids = (result.products as any[]).map((p) => p.id);
    if (ids.length) {
      const { data: links } = await sb.from("product_collections").select("product_id, collection_id").in("product_id", ids);
      for (const l of links ?? []) {
        const arr = memberships.get(l.product_id as string) || [];
        arr.push(l.collection_id as string);
        memberships.set(l.product_id as string, arr);
      }
    }
  }
  const totalPages = Math.ceil(result.total / result.perPage);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Product Catalog</h1>
        <p>{result.total.toLocaleString()} {source === "supplier" ? "supplier catalog products" : "storefront products"} · same category tree as the public shop</p>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "240px 1fr", gap: 16, alignItems: "start" }}>
        <div className="fabric-card fabric-sidebar-tree">
          <div style={{ fontWeight: 700, marginBottom: 6 }}>Categories</div>
          <ul>
            <li><Link href="/admin/catalog" className={!params.categoryId ? "active" : ""} data-tip="Show every product, whatever shelf it sits on.">All products</Link></li>
          </ul>
          <TreeNodes nodes={tree} activeId={params.categoryId} depth={0} />
          <div style={{ marginTop: 14 }}>
            <div style={{ fontWeight: 700, marginBottom: 6 }}>Create category</div>
            <CreateCategoryForm parents={flatten(tree)} />
          </div>
        </div>

        <div>
          <div className="fabric-toolbar" style={{ flexWrap: "wrap" }}>
            <Link href="/admin/catalog" className={`fabric-btn fabric-btn-sm ${source === "storefront" ? "fabric-btn-primary" : ""}`} data-tip="Your own shop’s products — the ones already set up to sell.">Storefront products</Link>
            <Link href="/admin/catalog?source=supplier" className={`fabric-btn fabric-btn-sm ${source === "supplier" ? "fabric-btn-primary" : ""}`} data-tip="The printing suppliers’ full catalogs — thousands of blank products you can design on and add to your shop.">Supplier catalog</Link>
            {source === "supplier" && (suppliers || []).map((s: any) => (
              <Link key={s.id} href={`/admin/catalog?source=supplier&supplierId=${s.id}`}
                data-tip={`Show only ${s.name}’s catalog — the products this printer can make and ship for you.`}
                className={`fabric-btn fabric-btn-sm ${params.supplierId === s.id ? "fabric-btn-primary" : ""}`}>
                {s.name}
              </Link>
            ))}
          </div>

          <form method="get" className="fabric-toolbar">
            <input type="hidden" name="source" value={source} />
            {params.categoryId && <input type="hidden" name="categoryId" value={params.categoryId} />}
            {params.supplierId && <input type="hidden" name="supplierId" value={params.supplierId} />}
            <input className="fabric-input fabric-search" name="q" defaultValue={params.q || ""} placeholder="Search products…" data-tip="Type part of a product’s name, then press Search." />
            <button className="fabric-btn fabric-btn-sm" type="submit" data-tip="Look for the words you typed in this catalog.">Search</button>
          </form>

          <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
            <table className="fabric-table">
              <thead>
                <tr><th></th><th>Product</th><th>{source === "supplier" ? "Variants" : "Status"}</th><th>Actions</th></tr>
              </thead>
              <tbody>
                {result.products.map((p: any) => (
                  <tr key={p.id}>
                    <td>{p.image_url ? <img src={p.image_url} alt="" width={40} height={40} style={{ objectFit: "cover", borderRadius: 8 }} /> : "—"}</td>
                    <td>
                      <div style={{ fontWeight: 600 }}>{p.name}</div>
                      <div className="font-mono text-xs">{p.slug || p.external_id || ""}</div>
                    </td>
                    <td>
                      {source === "supplier"
                        ? <span style={{ display: "inline-flex", gap: 6 }}>
                            <span className="fabric-pill gray">{p.variant_count ?? 0} variants</span>
                            <span className={`fabric-pill ${p.is_hidden ? "gray" : "green"}`}>{p.is_hidden ? "Hidden" : "Live"}</span>
                          </span>
                        : <span className={`fabric-pill ${p.status === "published" ? "green" : "gray"}`}>{p.status}</span>}
                    </td>
                    <td>
                      <span style={{ display: "inline-flex", gap: 6, flexWrap: "wrap" }}>
                        <Link className="fabric-btn fabric-btn-sm fabric-btn-primary"
                          data-tip="Send this product straight into the Design Studio and start designing on it."
                          href={`/admin/studio?catalogProduct=${p.id}&source=${source}&name=${encodeURIComponent(p.name)}`}>
                          Quick add → Design Studio
                        </Link>
                        {source === "storefront" && <CatalogStatusToggle productId={p.id} status={p.status} />}
                        {source === "supplier" && <CatalogStatusToggle productId={p.id} status={p.is_hidden ? "draft" : "published"} />}
                        {source === "supplier" && <CatalogNameEditor productId={p.id} name={p.name} brand={p.brand_name} />}
                        {source === "supplier" && <CatalogCollectionAssign productId={p.id} collections={collections} assigned={memberships.get(p.id) ?? []} />}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
            {result.products.length === 0 && <div className="fabric-empty">No products in this view.</div>}
          </div>

          {totalPages > 1 && (
            <div style={{ display: "flex", gap: 8, justifyContent: "center", marginTop: 16 }}>
              {page > 1 && <Link href={`/admin/catalog?source=${source}&page=${page - 1}`} className="fabric-btn fabric-btn-sm" data-tip="Go back one page in the catalog.">← Prev</Link>}
              <span style={{ padding: "7px 12px", fontSize: 13, color: "#7c7e89" }}>Page {page} of {totalPages}</span>
              {page < totalPages && <Link href={`/admin/catalog?source=${source}&page=${page + 1}`} className="fabric-btn fabric-btn-sm" data-tip="Go forward one page in the catalog.">Next →</Link>}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
