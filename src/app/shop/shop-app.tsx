"use client";

import { useState, useMemo } from "react";
import Link from "next/link";
import type { Category, SupplierProduct } from "@/lib/supabase";

const PER_PAGE = 24;

export interface ShopData {
  categoryName: string;
  categorySlug: string;
  breadcrumb: { name: string; slug: string }[];
  children: Category[];
  topDepartments: Category[];
  products: SupplierProduct[];
  totalProducts: number;
  brands: { brand_name: string; count: number }[];
}

export default function ShopApp({ data }: { data: ShopData }) {
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState("");
  const [cart, setCart] = useState<number[]>([]);
  const [saved, setSaved] = useState<Set<string>>(new Set());
  const [quickAdd, setQuickAdd] = useState<SupplierProduct | null>(null);
  const [qty, setQty] = useState(1);

  const filtered = useMemo(() => {
    if (!search.trim()) return data.products;
    const q = search.toLowerCase();
    return data.products.filter(p =>
      p.name?.toLowerCase().includes(q) ||
      p.brand_name?.toLowerCase().includes(q)
    );
  }, [data.products, search]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / PER_PAGE));
  const currentProducts = filtered.slice((page - 1) * PER_PAGE, page * PER_PAGE);
  const hasChildren = data.children.length > 0;
  const breadcrumbText = ["SHOP", ...data.breadcrumb.map(b => b.name.toUpperCase())].join(" / ");

  return (
    <div className="shell">
      {/* SIDEBAR */}
      <aside className="sidebar">
        <Link href="/shop" className="wordmark">UnSaid Memories</Link>
        <div className="brand-note">THE THINGS WE FEEL. THE THINGS WE KEEP.</div>
        <nav className="nav primary-nav">
          <Link href="/shop" className={data.categoryName === "All Products" ? "active" : ""}>
            <span className="nav-ico"><svg viewBox="0 0 24 24"><rect x="4" y="4" width="6" height="6" rx="1"/><rect x="14" y="4" width="6" height="6" rx="1"/><rect x="4" y="14" width="6" height="6" rx="1"/><rect x="14" y="14" width="6" height="6" rx="1"/></svg></span>
            <span>Shop all</span><span className="nav-count">↗</span>
          </Link>
        </nav>

        {/* Show children of current category, or top departments if on landing */}
        <div className="workspace-label">
          {hasChildren ? data.categoryName.toUpperCase() : "SHOP DEPARTMENTS"}
        </div>
        <nav className="nav taxonomy-nav">
          {(hasChildren ? data.children : data.topDepartments).map((cat: Category) => (
            <div className="tree-node" key={cat.id}>
              <Link
                className={`tree-toggle ${data.categorySlug === cat.slug ? "active" : ""}`}
                href={`/shop/${[...data.breadcrumb.map(b => b.slug), cat.slug].join("/")}`}
              >
                <span className="nav-ico"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="M12 8v8M8 12h8"/></svg></span>
                <span>{cat.name}</span>
              </Link>
            </div>
          ))}
        </nav>

        {/* If no children, show brands */}
        {!hasChildren && data.brands.length > 0 && (
          <>
            <div className="workspace-label">BRANDS</div>
            <nav className="nav">
              {data.brands.slice(0, 15).map(b => (
                <button key={b.brand_name} className="">
                  <span className="nav-ico"><svg viewBox="0 0 24 24"><path d="M12 2v20M2 12h20"/></svg></span>
                  <span>{b.brand_name}</span>
                  <span className="nav-count">{b.count}</span>
                </button>
              ))}
            </nav>
          </>
        )}

        <div className="sidebar-footer">
          <div className="help-card">
            <div className="tiny">NEED HELP?</div>
            <p>Find the right words.</p>
            <Link href="/help">Contact support ↗</Link>
          </div>
        </div>
      </aside>

      {/* MAIN */}
      <main>
        <header className="topbar">
          <label className="searchbox">
            <span>⌕</span>
            <input type="search" placeholder="Search products…" value={search} onChange={e => setSearch(e.target.value)} />
          </label>
          <div className="top-actions">
            <button className="icon-button" aria-label="Saved items">♡</button>
            <button className="icon-button" aria-label="Shopping bag">♧<span className="count">{cart.length}</span></button>
            <div className="avatar">u.</div>
          </div>
        </header>

        <div className="content">
          <div className="crumb">{breadcrumbText}</div>

          <div className="listing-toolbar">
            <div>
              <h2 className="serif">{data.categoryName}</h2>
              <div className="listing-meta">{data.totalProducts > 0 ? `${data.totalProducts} products` : "0 products"}</div>
            </div>
            <div className="toolbar-right">
              <button className="filter-button">☷ &nbsp; Filters</button>
              <select className="sort-select" aria-label="Sort">
                <option value="featured">Sort by: Featured</option>
                <option value="low">Price: Low to high</option>
                <option value="high">Price: High to low</option>
                <option value="name">Name: A to Z</option>
              </select>
            </div>
          </div>

          {/* PRODUCT GRID */}
          <div className="grid">
            {currentProducts.length === 0 ? (
              <div style={{ gridColumn: "1/-1", padding: "70px", textAlign: "center" }}>
                <h3 className="serif">No products found</h3>
                <p style={{ color: "var(--muted)" }}>Try a different category or search.</p>
              </div>
            ) : (
              currentProducts.map(p => (
                <article className="card" key={p.id}>
                  <div className="media">
                    <span className="badge">{p.brand_name || "UNSAID EDIT"}</span>
                    <button className={`save ${saved.has(p.id) ? "saved" : ""}`} onClick={() => {
                      const ns = new Set(saved); ns.has(p.id) ? ns.delete(p.id) : ns.add(p.id); setSaved(ns);
                    }} aria-label="Save" dangerouslySetInnerHTML={{ __html: saved.has(p.id) ? "♥" : "♡" }} />
                    {p.image_url ? (
                      <img src={p.image_url} alt={p.name} loading="lazy" />
                    ) : (
                      <div style={{ width: "100%", height: "100%", background: "linear-gradient(135deg,#eeeaff,#f6dfe9)" }} />
                    )}
                    <button className="quick" onClick={() => { setQuickAdd(p); setQty(1); }}>＋ &nbsp; QUICK ADD</button>
                  </div>
                  <div className="details">
                    <div className="product-category">{p.brand_name || "SUPPLIER"}</div>
                    <div className="name-price">
                      <h3 className="product-name">{p.name}</h3>
                      <span className="price">{p.variant_count ? `${p.variant_count} variants` : ""}</span>
                    </div>
                    <div className="color-row">
                      <span className="swatch" style={{ background: "#e5dfd5" }}></span>
                      Multiple options
                    </div>
                    <div className="rating">★★★★★ <span>· Product preview</span></div>
                  </div>
                </article>
              ))
            )}
          </div>

          {/* PAGINATION */}
          {totalPages > 1 && (
            <div className="pagination">
              <button className="page" disabled={page === 1} onClick={() => setPage(page - 1)}>←</button>
              {Array.from({ length: totalPages }, (_, i) => (
                <button key={i} className={`page ${page === i + 1 ? "active" : ""}`} onClick={() => setPage(i + 1)}>{i + 1}</button>
              ))}
              <button className="page" disabled={page === totalPages} onClick={() => setPage(page + 1)}>NEXT →</button>
            </div>
          )}

          <footer className="footer">
            <span>© 2026 UNSAID</span>
            <span>PRODUCTS · COLLECTIONS · MEANING</span>
            <span>SUPPORT &nbsp; / &nbsp; SHIPPING &nbsp; / &nbsp; RETURNS</span>
          </footer>
        </div>
      </main>

      {/* QUICK ADD MODAL */}
      {quickAdd && (
        <div className="overlay open" role="dialog" aria-modal="true" onClick={e => { if (e.target === e.currentTarget) setQuickAdd(null); }}>
          <div className="modal">
            <button className="close" onClick={() => setQuickAdd(null)} aria-label="Close">×</button>
            {quickAdd.image_url ? (
              <img className="modal-image" src={quickAdd.image_url} alt={quickAdd.name} />
            ) : (
              <div className="modal-image" style={{ background: "linear-gradient(135deg,#eeeaff,#f6dfe9)" }} />
            )}
            <div className="modal-body">
              <div className="eyebrow">{quickAdd.brand_name || "SUPPLIER"}</div>
              <h2 className="serif">{quickAdd.name}</h2>
              <div className="modal-price">{quickAdd.variant_count ? `${quickAdd.variant_count} variants available` : "Contact for pricing"}</div>
              <p className="modal-desc">{quickAdd.name}</p>
              <span className="label">SELECT OPTION</span>
              <div className="option-row">
                <button className="option selected">Standard</button>
                <button className="option">Gift-ready</button>
                <button className="option">Personalized</button>
              </div>
              <div className="qtyrow">
                <span style={{ fontSize: "10px", color: "var(--muted)" }}>Quantity</span>
                <div className="qty">
                  <button onClick={() => setQty(Math.max(1, qty - 1))}>−</button>
                  <span>{qty}</span>
                  <button onClick={() => setQty(qty + 1)}>+</button>
                </div>
              </div>
              <button className="add-btn" onClick={() => { setCart(c => [...c, ...Array(qty).fill(1)]); setQuickAdd(null); }}>ADD TO BAG</button>
              <div className="modal-note">Checkout not connected</div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
