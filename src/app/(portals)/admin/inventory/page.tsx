import type { Metadata } from "next";
import Link from "next/link";
import { createServerClient } from "@/lib/supabase";
import {
  fetchJoinedCatalogPage,
  fetchStockByCatalogRows,
} from "@/lib/admin/joined-catalog";
import type { CatalogSort } from "@/lib/supabase";

export const metadata: Metadata = { title: "Inventory — Admin" };
export const dynamic = "force-dynamic";

// Inventory IS the product catalog (owner's ruling, 2026-10-30): the
// imported ERP stock page read erp_products / erp_stock_levels — tables
// with no rows — and its API reached for seller tables that don't exist,
// so the page served "Database unavailable" over a full catalog. This
// page reads the SAME joined catalog as /admin/products and the shop
// (supplier_catalog_products, is_hidden=false — all 20,084 rows), with
// tracked stock joined in from erp_inventory_balances wherever a balance
// actually exists (through the published product's variants). Rows with
// no tracked stock show "—" — print-on-demand blanks are made to order,
// and no number is ever invented for them.

type Params = {
  q?: string;
  supplier?: string;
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

export default async function InventoryPage({
  searchParams,
}: {
  searchParams: Promise<Params>;
}) {
  const params = await searchParams;
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const sort = toCatalogSort(params.sort, params.dir);

  const sb = createServerClient();
  const [result, { data: supplierRows }] = await Promise.all([
    fetchJoinedCatalogPage({
      search: params.q,
      supplierId: params.supplier || undefined,
      sort,
      page,
      perPage: 48,
    }),
    sb.from("suppliers").select("id, name").order("name"),
  ]);
  const stock = await fetchStockByCatalogRows(result.rows);
  const totalPages = Math.ceil(result.total / result.perPage);

  const href = (over: Partial<Omit<Params, "page">> & { page?: number }) => {
    const merged: Record<string, string> = {};
    const put = (k: string, v?: string | number) => {
      if (v !== undefined && v !== "" && v !== null) merged[k] = String(v);
    };
    put("q", over.q !== undefined ? over.q : params.q);
    put("supplier", over.supplier !== undefined ? over.supplier : params.supplier);
    put("sort", over.sort !== undefined ? over.sort : params.sort);
    put("dir", over.dir !== undefined ? over.dir : params.dir);
    put("page", over.page !== undefined ? over.page : undefined);
    const qs = new URLSearchParams(merged).toString();
    return qs ? `/admin/inventory?${qs}` : "/admin/inventory";
  };

  const sortHeader = (label: string, key: string, tip: string) => {
    const active = params.sort === key;
    const nextDir = active && params.dir !== "desc" ? "desc" : "asc";
    return (
      <Link
        href={href({ sort: key, dir: key === "newest" ? undefined : nextDir, page: 1 })}
        data-tip={tip}
        className={`hover:text-foreground ${active ? "font-bold text-foreground" : ""}`}
      >
        {label}
        {active ? (key === "newest" ? " ↓" : params.dir === "desc" ? " ↓" : " ↑") : ""}
      </Link>
    );
  };

  return (
    <div className="flex flex-col w-full bg-background text-foreground min-h-full">
      <div className="border-b border-border bg-card px-4 sm:px-6 pt-4 pb-4">
        <h1 className="text-2xl font-semibold tracking-tight text-foreground">Inventory</h1>
        <p className="text-[13px] text-muted-foreground mt-1">
          {result.total.toLocaleString()} products — your catalog is your inventory. Every row is a
          blank you can design on; stock shows only where it is actually tracked.
        </p>
      </div>

      <div className="flex-1 overflow-y-auto p-4 sm:p-6 space-y-4">
        <form method="get" className="flex flex-wrap items-center gap-2">
          <input
            name="q"
            defaultValue={params.q || ""}
            placeholder="Search products…"
            className="w-64 rounded border border-border bg-background p-1.5 text-xs"
            data-tip="Type part of a product's name — yours or the supplier's — then press Search."
          />
          <select
            name="supplier"
            defaultValue={params.supplier || ""}
            className="rounded border border-border bg-background p-1.5 text-xs"
            data-tip="Show only one printing supplier's products."
            aria-label="Supplier"
          >
            <option value="">All suppliers</option>
            {(supplierRows ?? []).map((s: any) => (
              <option key={s.id} value={s.id}>
                {s.name}
              </option>
            ))}
          </select>
          <select
            name="sort"
            defaultValue={params.sort || ""}
            className="rounded border border-border bg-background p-1.5 text-xs"
            data-tip="Change the order of the list."
            aria-label="Sort"
          >
            <option value="">Shop order</option>
            <option value="name">Name</option>
            <option value="variants">Most variants</option>
            <option value="newest">Newest</option>
          </select>
          <button
            type="submit"
            className="rounded border border-border px-3 py-1.5 text-xs font-semibold hover:bg-muted"
            data-tip="Show the list with these choices."
          >
            Search
          </button>
          {(params.q || params.supplier || params.sort) && (
            <Link href="/admin/inventory" className="text-xs text-muted-foreground underline">
              Clear
            </Link>
          )}
        </form>

        <div className="border border-border rounded-lg overflow-hidden bg-card">
          <table className="w-full text-sm">
            <thead className="bg-muted">
              <tr>
                <th className="p-3 text-left">{sortHeader("Product", "name", "Put the list in name order.")}</th>
                <th className="p-3 text-left">Category</th>
                <th className="p-3 text-left">Supplier</th>
                <th className="p-3 text-left">Price</th>
                <th className="p-3 text-left">Design status</th>
                <th className="p-3 text-left">Stock</th>
                <th className="p-3 text-left">{sortHeader("Variants", "variants", "Put the list in order of how many sizes and colors each product has.")}</th>
                <th className="p-3 text-left">Actions</th>
              </tr>
            </thead>
            <tbody>
              {result.rows.map((p) => {
                const s = stock.get(p.id);
                return (
                  <tr key={p.id} className="border-t border-border hover:bg-muted/50">
                    <td className="p-3">
                      <div className="flex items-center gap-3">
                        {p.image_url ? (
                          <img
                            src={p.image_url}
                            alt=""
                            width={40}
                            height={40}
                            className="rounded-lg object-cover"
                          />
                        ) : (
                          <span className="text-muted-foreground">—</span>
                        )}
                        <div>
                          <div className="font-medium">{p.name}</div>
                          {p.brand_name && (
                            <div className="text-xs text-muted-foreground">{p.brand_name}</div>
                          )}
                          {p.is_hidden && (
                            <span className="px-2 py-0.5 rounded text-[11px] font-semibold bg-muted text-muted-foreground">
                              Hidden from shop
                            </span>
                          )}
                        </div>
                      </div>
                    </td>
                    <td className="p-3 text-xs">
                      {p.category_path.length ? p.category_path.join(" › ") : "—"}
                    </td>
                    <td className="p-3 text-xs">{p.supplier_name || "—"}</td>
                    <td className="p-3 whitespace-nowrap">
                      {p.listing_price != null ? (
                        <>
                          <div className="font-semibold">${p.listing_price.toFixed(2)}</div>
                          <div className="text-xs text-muted-foreground">your price</div>
                        </>
                      ) : p.min_price != null ? (
                        <div>from ${p.min_price.toFixed(2)}</div>
                      ) : (
                        "—"
                      )}
                    </td>
                    <td className="p-3">
                      {p.design_status === "published" ? (
                        <span className="px-2 py-1 rounded text-xs font-semibold bg-green-100 text-green-700">
                          Published
                        </span>
                      ) : p.design_status === "designed" ? (
                        <span className="px-2 py-1 rounded text-xs font-semibold bg-amber-100 text-amber-700">
                          Designed
                        </span>
                      ) : (
                        <span className="px-2 py-1 rounded text-xs font-semibold bg-muted text-muted-foreground">
                          Not designed
                        </span>
                      )}
                    </td>
                    <td className="p-3 whitespace-nowrap">
                      {s ? (
                        <>
                          <div className="font-semibold">{s.onHand} on hand</div>
                          {s.reserved > 0 && (
                            <div className="text-xs text-muted-foreground">{s.reserved} reserved</div>
                          )}
                        </>
                      ) : (
                        "—"
                      )}
                    </td>
                    <td className="p-3">{p.variant_count}</td>
                    <td className="p-3">
                      <Link
                        href={`/admin/studio?catalogProduct=${p.id}`}
                        className="inline-block rounded border border-border px-3 py-1.5 text-xs font-semibold hover:bg-muted"
                        data-tip="Open this product in the Design Studio with it already picked, ready to design on."
                      >
                        Design now
                      </Link>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
          {result.rows.length === 0 && (
            <div className="p-6 text-sm text-muted-foreground">No products found.</div>
          )}

          {totalPages > 1 && (
            <div className="flex items-center justify-center gap-2 border-t border-border p-4">
              {page > 1 && (
                <Link
                  href={href({ page: page - 1 })}
                  className="rounded border border-border px-3 py-1.5 text-xs font-semibold hover:bg-muted"
                  data-tip="Go back one page in the list."
                >
                  ← Prev
                </Link>
              )}
              <span className="px-3 text-xs text-muted-foreground">
                Page {page} of {totalPages}
              </span>
              {page < totalPages && (
                <Link
                  href={href({ page: page + 1 })}
                  className="rounded border border-border px-3 py-1.5 text-xs font-semibold hover:bg-muted"
                  data-tip="Go forward one page in the list."
                >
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
