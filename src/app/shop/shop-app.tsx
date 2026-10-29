"use client";

import { useState, useMemo, useCallback, useEffect } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  Shirt, Coffee, Home, Image, Printer, Heart, Gift, Briefcase,
  BookOpen, Calendar, Gamepad2, Smartphone, Sparkles, Folder,
  PartyPopper, HeartHandshake, Package, Boxes, ShoppingBag, Search,
  Plus, Minus, X, ChevronDown, Star
} from "lucide-react";
import { taxonomy, findCategoryByPath, getTopDepartments } from "@/lib/taxonomy";

const PER_PAGE = 8;

const DEPT_ICONS: Record<string, React.ComponentType<{ size?: number; className?: string }>> = {
  "Apparel": Shirt,
  "Accessories": ShoppingBag,
  "Drinkware": Coffee,
  "Home & Living": Home,
  "Wall Art": Image,
  "Prints & posters": Printer,
  "Keepsakes": Heart,
  "Office & Desk": Briefcase,
  "Wellness": Sparkles,
  "Celebrations": PartyPopper,
  "Games & Puzzles": Gamepad2,
  "Technology": Smartphone,
  "Books & magazines": BookOpen,
  "Cards & stationery": Gift,
  "Business & commercial": Briefcase,
  "Digital & Memory": Sparkles,
  "Furniture & Storage": Folder,
  "UnSaid Holidays": Calendar,
  "Relationships": HeartHandshake,
  "Office & Desk ": Briefcase,
};

function DeptIcon({ name }: { name: string }) {
  const Icon = DEPT_ICONS[name] || Package;
  return <Icon size={16} className="dept-ico" />;
}

export default function ShopApp({ slugs }: { slugs: string[] }) {
  const router = useRouter();
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState("");
  const [cart, setCart] = useState<number[]>([]);
  const [saved, setSaved] = useState<Set<number>>(new Set());
  const [quickAdd, setQuickAdd] = useState<number | null>(null);
  const [qty, setQty] = useState(1);
  const [toast, setToast] = useState("");

  function showToast(msg: string) {
    setToast(msg);
    setTimeout(() => setToast(""), 2300);
  }

  // Determine category from slugs using the real taxonomy
  const { currentCategory, currentChildren, breadcrumb } = useMemo(() => {
    if (!slugs.length) {
      return {
        currentCategory: "All Products",
        currentChildren: getTopDepartments(),
        breadcrumb: [] as { name: string; slug: string }[],
      };
    }
    const result = findCategoryByPath(slugs);
    if (!result) {
      return { currentCategory: "All Products", currentChildren: getTopDepartments(), breadcrumb: [] as { name: string; slug: string }[] };
    }
    const { node, ancestors } = result;
    const breadcrumb = [...ancestors, node].map(n => ({ name: n.name, slug: n.slug }));
    return {
      currentCategory: node.name,
      currentChildren: node.children,
      breadcrumb,
    };
  }, [slugs]);

  const filtered = useMemo(() => {
    // Products will be hooked in later — return empty for now
    // The sidebar + navigation structure is the priority
    let list: any[] = [];
    if (search.trim()) {
      const q = search.toLowerCase();
      list = list.filter(p =>
        p.name?.toLowerCase().includes(q) || p.category?.toLowerCase().includes(q) ||
        p.type?.toLowerCase().includes(q) || p.desc?.toLowerCase().includes(q)
      );
    }
    return list;
  }, [currentCategory, search]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / PER_PAGE));
  const currentProducts = filtered.slice((page - 1) * PER_PAGE, page * PER_PAGE);
  const hasChildren = currentChildren.length > 0;
  const productCount = (() => {
    if (!slugs.length) return 19846; // total from Supabase snapshot
    const result = findCategoryByPath(slugs);
    return result ? result.node.count : 0;
  })();

  useEffect(() => { setPage(1); }, [currentCategory]); // eslint-disable-line react-hooks/set-state-in-effect -- reset page on category change

  const navigate = useCallback((name: string) => {
    function findPath(nodes: any[], target: string, path: string[] = []): string[] | null {
      for (const n of nodes) {
        if (n.name === target) return [...path, n.slug];
        if (n.children) { const f = findPath(n.children, target, [...path, n.slug]); if (f) return f; }
      }
      return null;
    }
    if (name === "All Products") router.push("/shop");
    else { const path = findPath(taxonomy, name); if (path) router.push(`/shop/${path.join("/")}`); }
  }, [router]);

  const breadcrumbText = ["SHOP", ...breadcrumb.map(b => b.name.toUpperCase())].join(" / ");

  // Build sidebar path from current slugs for child links
  const sidebarBasePath = slugs.join("/");

  return (
    <div className="shop-shell">
      <div className="shop-layout">
        {/* SIDEBAR */}
        <aside className="shop-sidebar">
          <nav className="shop-nav">
            <Link href="/shop" className={`shop-nav-item ${currentCategory === "All Products" ? "active" : ""}`}>
              <Boxes size={16} /><span>Shop all</span>
            </Link>
          </nav>

          <div className="shop-nav-label">
            {hasChildren ? currentCategory.toUpperCase() : "SHOP DEPARTMENTS"}
          </div>
          <nav className="shop-nav">
            {(hasChildren ? currentChildren : getTopDepartments()).map((cat: any, i: number) => {
              const childPath = hasChildren
                ? `/shop/${sidebarBasePath}/${cat.slug}`
                : `/shop/${cat.slug}`;
              return (
                <Link key={i} href={childPath} className={`shop-nav-item ${currentCategory === cat.name ? "active" : ""}`}>
                  <DeptIcon name={cat.name} />
                  <span>{cat.name}</span>
                  {cat.count > 0 && <span className="nav-count">{cat.count}</span>}
                </Link>
              );
            })}
          </nav>

          {!hasChildren && (
            <>
              <div className="shop-nav-label">SHOP BY EDIT</div>
              <nav className="shop-nav">
                <Link href="/shop" className="shop-nav-item"><Star size={16} /><span>Best sellers</span></Link>
                <Link href="/shop" className="shop-nav-item"><Sparkles size={16} /><span>New arrivals</span></Link>
                <Link href="/shop" className="shop-nav-item"><Gift size={16} /><span>Bundles & gifts</span></Link>
                <Link href="/shop" className="shop-nav-item"><Heart size={16} /><span>Personalized</span></Link>
              </nav>
            </>
          )}
        </aside>

        {/* MAIN CONTENT */}
        <div className="shop-content">
          {/* Breadcrumb */}
          <div className="shop-crumb">{breadcrumbText}</div>

          {/* Toolbar */}
          <div className="shop-toolbar">
            <div>
              <h2 className="shop-title">{currentCategory === "All Products" ? "All products" : currentCategory}</h2>
              <div className="shop-meta">{productCount} products</div>
            </div>
            <div className="shop-toolbar-right">
              <button className="shop-filter-btn">Filters</button>
              <select className="shop-sort">
                <option>Featured</option>
                <option>Price: Low to high</option>
                <option>Price: High to low</option>
                <option>Name: A to Z</option>
              </select>
            </div>
          </div>

          {/* Product Grid */}
          <div className="shop-grid">
            {currentProducts.length === 0 ? (
              <div className="shop-empty">
                <h3>No products found</h3>
                <p>Try a different category or search.</p>
                <button onClick={() => { setSearch(""); navigate("All Products"); }}>Show all products</button>
              </div>
            ) : (
              currentProducts.map(p => (
                <article className="shop-card" key={p.id}>
                  <div className="shop-card-media">
                    <span className="shop-badge">{p.badge || "UNSAID"}</span>
                    <button className={`shop-save ${saved.has(p.id) ? "saved" : ""}`} onClick={() => {
                      const ns = new Set(saved); ns.has(p.id) ? ns.delete(p.id) : ns.add(p.id); setSaved(ns);
                      showToast(ns.has(p.id) ? "Saved to your list" : "Removed from your list");
                    }}>{saved.has(p.id) ? "♥" : "♡"}</button>
                    <img src={p.images[0]} alt={p.name} loading="lazy" />
                    <button className="shop-quick" onClick={() => { setQuickAdd(p.id); setQty(1); }}>
                      <Plus size={14} /> QUICK ADD
                    </button>
                  </div>
                  <div className="shop-card-info">
                    <div className="shop-card-cat">{p.type}</div>
                    <div className="shop-card-row">
                      <h3>{p.name}</h3>
                      <span className="shop-price">${p.price.toFixed(2)}</span>
                    </div>
                    <div className="shop-card-colors">
                      <span className="shop-swatch" style={{ background: p.colors[0] }} />
                      {p.color} · Multiple options
                    </div>
                  </div>
                </article>
              ))
            )}
          </div>

          {/* Pagination */}
          {totalPages > 1 && (
            <div className="shop-pagination">
              <button disabled={page === 1} onClick={() => setPage(page - 1)}>←</button>
              {Array.from({ length: totalPages }, (_, i) => (
                <button key={i} className={page === i + 1 ? "active" : ""} onClick={() => setPage(i + 1)}>{i + 1}</button>
              ))}
              <button disabled={page === totalPages} onClick={() => setPage(page + 1)}>→</button>
            </div>
          )}
        </div>
      </div>

      {/* Quick Add Modal */}
      {quickAdd !== null && (() => {
        const p = products.find(x => x.id === quickAdd);
        if (!p) return null;
        return (
          <div className="shop-modal-overlay" onClick={e => { if (e.target === e.currentTarget) setQuickAdd(null); }}>
            <div className="shop-modal">
              <button className="shop-modal-close" onClick={() => setQuickAdd(null)}><X size={20} /></button>
              <img className="shop-modal-img" src={p.images[0]} alt={p.name} />
              <div className="shop-modal-body">
                <div className="shop-modal-cat">{p.type}</div>
                <h2 className="shop-modal-name">{p.name}</h2>
                <div className="shop-modal-price">${p.price.toFixed(2)}</div>
                <p>{p.desc}</p>
                <div className="shop-modal-opts">
                  <button className="active">Standard</button>
                  <button>Gift-ready</button>
                  <button>Personalized</button>
                </div>
                <div className="shop-modal-qty">
                  <span>Quantity</span>
                  <div className="shop-qty">
                    <button onClick={() => setQty(Math.max(1, qty - 1))}><Minus size={14} /></button>
                    <span>{qty}</span>
                    <button onClick={() => setQty(qty + 1)}><Plus size={14} /></button>
                  </div>
                </div>
                <button className="shop-modal-add" onClick={() => { setCart(c => [...c, ...Array(qty).fill(p.id)]); setQuickAdd(null); showToast(`${qty} × ${p.name} added to bag`); }}>
                  ADD TO BAG
                </button>
              </div>
            </div>
          </div>
        );
      })()}

      {/* Toast notification bar */}
      {toast && <div className="shop-toast show">{toast}</div>}
    </div>
  );
}
