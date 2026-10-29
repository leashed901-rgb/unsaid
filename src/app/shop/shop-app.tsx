"use client";

import { useState, useMemo, useCallback, useEffect, Fragment } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  Shirt, Coffee, Home, Image, Printer, Heart, Gift, Briefcase,
  BookOpen, Calendar, Gamepad2, Smartphone, Sparkles, Folder,
  PartyPopper, HeartHandshake, Package, Boxes, ShoppingBag,
  Plus, Minus, X, Star, Watch,
  Headphones, Laptop, Mouse, Phone, Footprints,
  Baby, PersonStanding, Waves, ArrowUpDown,
  Layers, Grid3x3, Bookmark, Tag, Box, Container,
  Sparkles as SparklesIcon, KeyRound, PenTool,
  Armchair, Bed, ChefHat, Utensils,
  Bath, Sticker,
  Camera, Frame,
  Gem, ArrowLeft,
} from "lucide-react";
import { taxonomy, findCategoryByPath, getTopDepartments, type TaxonomyNode } from "@/lib/taxonomy";
import { CatalogCard, type CatalogProduct } from "@/components/catalog-card";
import { PromoBand } from "@/components/promo-band";

const PER_PAGE = 8;

// Unique icon for every department and common subcategory
function catIcon(name: string, parentName: string = ""): React.ReactNode {
  const n = name.toLowerCase();
  const p = parentName.toLowerCase();
  
  // Departments (top-level)
  if (n.includes("apparel")) return <Shirt size={15} className="dept-ico" />;
  if (n.includes("accessories") && !p) return <ShoppingBag size={15} className="dept-ico" />;
  if (n.includes("drinkware")) return <Coffee size={15} className="dept-ico" />;
  if (n.includes("home") && n.includes("living")) return <Home size={15} className="dept-ico" />;
  if (n.includes("wall art")) return <Image size={15} className="dept-ico" />;
  if (n.includes("prints") && n.includes("posters")) return <Printer size={15} className="dept-ico" />;
  if (n.includes("keepsake")) return <Heart size={15} className="dept-ico" />;
  if (n.includes("office") || n.includes("desk")) return <Briefcase size={15} className="dept-ico" />;
  if (n.includes("wellness")) return <Sparkles size={15} className="dept-ico" />;
  if (n.includes("celebration")) return <PartyPopper size={15} className="dept-ico" />;
  if (n.includes("games") || n.includes("puzzle")) return <Gamepad2 size={15} className="dept-ico" />;
  if (n.includes("technology")) return <Smartphone size={15} className="dept-ico" />;
  if (n.includes("books") || n.includes("magazine")) return <BookOpen size={15} className="dept-ico" />;
  if (n.includes("cards") || n.includes("stationery")) return <PenTool size={15} className="dept-ico" />;
  if (n.includes("business")) return <Briefcase size={15} className="dept-ico" />;
  if (n.includes("digital") || n.includes("memory")) return <Sparkles size={15} className="dept-ico" />;
  if (n.includes("furniture") || n.includes("storage")) return <Folder size={15} className="dept-ico" />;
  if (n.includes("unsaid") && n.includes("holidays")) return <Calendar size={15} className="dept-ico" />;
  if (n.includes("relationship")) return <HeartHandshake size={15} className="dept-ico" />;
  
  // Subcategories — Bags
  if (n.includes("backpack")) return <Package size={14} className="dept-ico" />;
  if (n.includes("drawstring")) return <Container size={14} className="dept-ico" />;
  if (n.includes("duffle")) return <Box size={14} className="dept-ico" />;
  if (n.includes("fanny")) return <ShoppingBag size={14} className="dept-ico" />;
  if (n.includes("handbag")) return <ShoppingBag size={14} className="dept-ico" />;
  if (n.includes("tote")) return <ShoppingBag size={14} className="dept-ico" />;
  if (n.includes("bags") || n.includes("bag")) return <ShoppingBag size={14} className="dept-ico" />;
  
  // Footwear
  if (n.includes("flip flop")) return <Footprints size={14} className="dept-ico" />;
  if (n.includes("shoe")) return <Footprints size={14} className="dept-ico" />;
  if (n.includes("sock")) return <Footprints size={14} className="dept-ico" />;
  
  // Headwear
  if (n.includes("beanie")) return <Tag size={14} className="dept-ico" />;
  if (n.includes("cap")) return <Tag size={14} className="dept-ico" />;
  if (n.includes("hat")) return <Tag size={14} className="dept-ico" />;
  if (n.includes("headwear")) return <Tag size={14} className="dept-ico" />;
  
  // Tech
  if (n.includes("earphone")) return <Headphones size={14} className="dept-ico" />;
  if (n.includes("laptop")) return <Laptop size={14} className="dept-ico" />;
  if (n.includes("mouse")) return <Mouse size={14} className="dept-ico" />;
  if (n.includes("phone")) return <Phone size={14} className="dept-ico" />;
  if (n.includes("tech")) return <Smartphone size={14} className="dept-ico" />;
  if (n.includes("gaming")) return <Gamepad2 size={14} className="dept-ico" />;
  if (n.includes("watch")) return <Watch size={14} className="dept-ico" />;
  if (n.includes("tablet")) return <Smartphone size={14} className="dept-ico" />;
  
  // Apparel subcategories
  if (n.includes("men")) return <PersonStanding size={14} className="dept-ico" />;
  if (n.includes("women")) return <PersonStanding size={14} className="dept-ico" />;
  if (n.includes("kids")) return <Baby size={14} className="dept-ico" />;
  if (n.includes("babies") || n.includes("baby")) return <Baby size={14} className="dept-ico" />;
  if (n.includes("dress")) return <Shirt size={14} className="dept-ico" />;
  if (n.includes("hoodie") || n.includes("sweatshirt")) return <Shirt size={14} className="dept-ico" />;
  if (n.includes("t-shirt") || n.includes("tee")) return <Shirt size={14} className="dept-ico" />;
  if (n.includes("swim")) return <Waves size={14} className="dept-ico" />;
  if (n.includes("outerwear") || n.includes("jacket")) return <Layers size={14} className="dept-ico" />;
  if (n.includes("bottom") || n.includes("pant")) return <ArrowUpDown size={14} className="dept-ico" />;
  if (n.includes("top")) return <Shirt size={14} className="dept-ico" />;
  
  // Home subcategories
  if (n.includes("apron")) return <ChefHat size={14} className="dept-ico" />;
  if (n.includes("bed")) return <Bed size={14} className="dept-ico" />;
  if (n.includes("bath")) return <Bath size={14} className="dept-ico" />;
  if (n.includes("candle")) return <Sparkles size={14} className="dept-ico" />;
  if (n.includes("pillow") || n.includes("cushion")) return <Home size={14} className="dept-ico" />;
  if (n.includes("blanket") || n.includes("throw") || n.includes("rug")) return <Home size={14} className="dept-ico" />;
  if (n.includes("mug") || n.includes("tumbler") || n.includes("bottle")) return <Coffee size={14} className="dept-ico" />;
  if (n.includes("coaster")) return <Grid3x3 size={14} className="dept-ico" />;
  if (n.includes("sticker") || n.includes("magnet")) return <Sticker size={14} className="dept-ico" />;
  if (n.includes("kitchen") || n.includes("dining") || n.includes("utensil")) return <Utensils size={14} className="dept-ico" />;
  if (n.includes("frame") || n.includes("canvas")) return <Frame size={14} className="dept-ico" />;
  if (n.includes("poster")) return <Printer size={14} className="dept-ico" />;
  if (n.includes("pet")) return <Heart size={14} className="dept-ico" />;
  
  // Keepsakes
  if (n.includes("journal") || n.includes("notebook")) return <BookOpen size={14} className="dept-ico" />;
  if (n.includes("keychain") || n.includes("key")) return <KeyRound size={14} className="dept-ico" />;
  if (n.includes("locket") || n.includes("charm") || n.includes("necklace")) return <Gem size={14} className="dept-ico" />;
  if (n.includes("bracelet")) return <Gem size={14} className="dept-ico" />;
  if (n.includes("memory box") || n.includes("photo")) return <Box size={14} className="dept-ico" />;
  
  // Relationships
  if (n.includes("kin keeper")) return <Heart size={14} className="dept-ico" />;
  if (n.includes("work bestie")) return <Star size={14} className="dept-ico" />;
  if (n.includes("chosen family")) return <HeartHandshake size={14} className="dept-ico" />;
  if (n.includes("caregiver")) return <Heart size={14} className="dept-ico" />;
  if (n.includes("mentor")) return <Sparkles size={14} className="dept-ico" />;
  if (n.includes("godparent")) return <Gem size={14} className="dept-ico" />;
  if (n.includes("sister")) return <Heart size={14} className="dept-ico" />;
  if (n.includes("ride or die")) return <Star size={14} className="dept-ico" />;
  
  // Collections / Holidays
  if (n.includes("kin keeper month")) return <Calendar size={14} className="dept-ico" />;
  if (n.includes("family by choice")) return <HeartHandshake size={14} className="dept-ico" />;
  if (n.includes("just because")) return <Gift size={14} className="dept-ico" />;
  if (n.includes("day ones")) return <Star size={14} className="dept-ico" />;
  if (n.includes("holiday") || n.includes("christmas")) return <Calendar size={14} className="dept-ico" />;
  if (n.includes("halloween")) return <Sparkles size={14} className="dept-ico" />;
  
  // Drinkware
  if (n.includes("glass") || n.includes("pint")) return <Coffee size={14} className="dept-ico" />;
  if (n.includes("ceramic") || n.includes("travel mug")) return <Coffee size={14} className="dept-ico" />;
  if (n.includes("insulated") || n.includes("water")) return <Coffee size={14} className="dept-ico" />;
  
  // Default fallback — different from generic Package
  return <Tag size={14} className="dept-ico" />;
}

export interface DbSidebarData {
  currentCategory: string;
  sidebarLabel: string;
  sidebarChildren: { name: string; slug: string }[];
  childBasePath: string;
  activeChildSlug: string | null;
  parentHref: string | null;
  parentLabel: string | null;
  breadcrumb: { name: string; slug: string }[];
}

interface ShopAppProps {
  slugs: string[];
  /** First page, server-fetched (unstable_cache, 5-min revalidate). */
  initialProducts: CatalogProduct[];
  initialTotal: number;
  perPage: number;
  /**
   * DB-driven sidebar (preferred). When present, the sidebar renders from
   * live DB categories — never the static taxonomy. Null = fall back to
   * the static taxonomy (legacy paths only).
   */
  dbSidebar?: DbSidebarData | null;
}

export default function ShopApp({ slugs, initialProducts, initialTotal, perPage, dbSidebar }: ShopAppProps) {
  const router = useRouter();
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState("");
  const [cart, setCart] = useState<number[]>([]);
  const [quickAdd, setQuickAdd] = useState<number | null>(null);
  const [qty, setQty] = useState(1);
  const [toast, setToast] = useState("");

  function showToast(msg: string) {
    setToast(msg);
    setTimeout(() => setToast(""), 2300);
  }

  // Kim's pattern: seed useState from server props — no useEffect, no fetch,
  // no "Loading…" state on first paint. fetch() is ONLY for "Load More".
  const [products, setProducts] = useState<CatalogProduct[]>(initialProducts);
  const [total, setTotal] = useState<number>(initialTotal);
  const [loadingMore, setLoadingMore] = useState(false);

  // "Load More" — the ONLY place fetch() is used. Appends the next page.
  const loadMore = useCallback(() => {
    if (loadingMore) return;
    const nextPage = page + 1;
    setLoadingMore(true);
    fetch(`/api/products?path=${slugs.join("/")}&page=${nextPage}&perPage=${perPage}`)
      .then((r) => r.json())
      .then((data) => {
        const more: CatalogProduct[] = data.products || [];
        setProducts((prev) => {
          const seen = new Set(prev.map((p) => p.id));
          return [...prev, ...more.filter((p) => !seen.has(p.id))];
        });
        if (typeof data.total === "number") setTotal(data.total);
        setPage(nextPage);
        setLoadingMore(false);
      })
      .catch(() => {
        setLoadingMore(false);
      });
  }, [slugs, page, perPage, loadingMore]);

  const hasMore = products.length < total;

  // Sidebar is scope-driven (Amazon-style): it shows the children of the
  // current category only — never the full tree. At a leaf (no children),
  // it shows the parent's children (siblings) with the current node marked
  // active. The up-link goes to the current URL's parent.
  //
  // DB is the source of truth: when `dbSidebar` is provided (always, for
  // DB-resolved paths), the sidebar renders live DB categories with live
  // DB slugs. The static taxonomy is a legacy fallback only.
  const {
    currentCategory, sidebarChildren, sidebarLabel,
    childBasePath, activeChildSlug, parentHref, parentLabel, breadcrumb,
  } = useMemo(() => {
    // DB-driven sidebar (preferred) — slugs always match the DB, so every
    // sidebar link resolves to a real category page with real products.
    if (dbSidebar) {
      return {
        currentCategory: dbSidebar.currentCategory,
        sidebarChildren: dbSidebar.sidebarChildren,
        sidebarLabel: dbSidebar.sidebarLabel,
        childBasePath: dbSidebar.childBasePath,
        activeChildSlug: dbSidebar.activeChildSlug,
        parentHref: dbSidebar.parentHref,
        parentLabel: dbSidebar.parentLabel,
        breadcrumb: dbSidebar.breadcrumb,
      };
    }
    // Legacy static-taxonomy fallback (DB lookup failed but static validated).
    const root = {
      currentCategory: "All products",
      sidebarChildren: getTopDepartments(),
      sidebarLabel: "Shop all departments",
      childBasePath: "",
      activeChildSlug: null as string | null,
      parentHref: null as string | null,
      parentLabel: null as string | null,
      breadcrumb: [] as { name: string; slug: string }[],
    };
    if (!slugs.length) return root;
    const result = findCategoryByPath(slugs);
    if (!result) return root;
    const { node, ancestors } = result;
    const bc = [...ancestors, node].map(n => ({ name: n.name, slug: n.slug }));
    const upHref = `/shop/${slugs.slice(0, -1).join("/")}`;
    const upLabel = ancestors.length > 0 ? ancestors[ancestors.length - 1].name : "Shop all";
    if (node.children.length > 0) {
      return {
        currentCategory: node.name,
        sidebarChildren: node.children,
        sidebarLabel: node.name,
        childBasePath: slugs.join("/"),
        activeChildSlug: null,
        parentHref: upHref,
        parentLabel: upLabel,
        breadcrumb: bc,
      };
    }
    // Leaf — show the parent's children (siblings), current node active
    const parent = ancestors[ancestors.length - 1];
    if (parent) {
      return {
        currentCategory: node.name,
        sidebarChildren: parent.children,
        sidebarLabel: parent.name,
        childBasePath: slugs.slice(0, -1).join("/"),
        activeChildSlug: node.slug,
        parentHref: upHref,
        parentLabel: upLabel,
        breadcrumb: bc,
      };
    }
    return {
      ...root,
      currentCategory: node.name,
      activeChildSlug: node.slug,
      parentHref: upHref,
      parentLabel: upLabel,
      breadcrumb: bc,
    };
  }, [slugs, dbSidebar]);

  useEffect(() => { setPage(1); }, [currentCategory]);

  const breadcrumbText = ["SHOP", ...breadcrumb.map(b => b.name.toUpperCase())].join(" / ");

  return (
    <div className="shop-shell">
      <div className="shop-layout">
        {/* SIDEBAR — scoped to the current category's children (Amazon-style).
            Shows ONLY the children of where you are. Never the full tree.
            Up-link goes to the current URL's parent. */}
        <aside className="shop-sidebar">
          {parentHref ? (
            <nav className="shop-nav">
              <Link href={parentHref} className="shop-nav-item shop-back">
                <ArrowLeft size={15} /><span>{parentLabel}</span>
              </Link>
            </nav>
          ) : (
            <nav className="shop-nav">
              <Link href="/shop" className="shop-nav-item active">
                <Boxes size={16} /><span>Shop all</span>
              </Link>
            </nav>
          )}

          <div className="shop-nav-label">{sidebarLabel.toUpperCase()}</div>
          <nav className="shop-nav">
            {sidebarChildren.map((child, i) => {
              const href = childBasePath ? `/shop/${childBasePath}/${child.slug}` : `/shop/${child.slug}`;
              const isActive = activeChildSlug === child.slug;
              return (
                <Link key={i} href={href} className={`shop-nav-item ${isActive ? "active" : ""}`}>
                  {catIcon(child.name, sidebarLabel)}
                  <span>{child.name}</span>
                </Link>
              );
            })}
          </nav>

          {!slugs.length && (
            <>
              <div className="shop-nav-label">COLLECTIONS</div>
              <nav className="shop-nav">
                <Link href="/relationships" className="shop-nav-item"><HeartHandshake size={15} /><span>Relationships</span></Link>
                <Link href="/collections" className="shop-nav-item"><Gift size={15} /><span>Collections</span></Link>
                <Link href="/signature" className="shop-nav-item"><Star size={15} /><span>UnSaid Signature</span></Link>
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
        <div className="shop-content">
          <div className="shop-crumb">{breadcrumbText}</div>

          <div className="shop-toolbar">
            <div>
              <h2 className="shop-title">{currentCategory}</h2>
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

          {/* Product grid — server-seeded on first paint (no loading state).
              "Load More" fetches subsequent pages via /api/products. */}
          <div className="shop-grid">
            {products.length === 0 ? (
              <div className="shop-empty" style={{ gridColumn: "1/-1" }}>
                <h3>No products here yet</h3>
                <p>This category’s catalog is still being populated.</p>
              </div>
            ) : (
              products.map((p, i) => (
                <Fragment key={p.id}>
                  <CatalogCard p={p} index={i} />
                  {(i + 1) % 8 === 0 && i < products.length - 1 && (
                    <div style={{ gridColumn: "1/-1" }}>
                      <PromoBand />
                    </div>
                  )}
                </Fragment>
              ))
            )}
          </div>

          {/* Load More — the only client-side fetch on this page. */}
          {hasMore && (
            <div className="shop-load-more" style={{ gridColumn: "1/-1", textAlign: "center", marginTop: 24 }}>
              <button
                type="button"
                className="button"
                onClick={loadMore}
                disabled={loadingMore}
              >
                {loadingMore ? "Loading…" : `Load more (${total - products.length} remaining)`}
              </button>
            </div>
          )}
        </div>
      </div>

      {toast && <div className="shop-toast show">{toast}</div>}
    </div>
  );
}
