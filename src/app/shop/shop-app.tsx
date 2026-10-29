"use client";

import { useState, useMemo, useCallback, useEffect } from "react";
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
  Gem,
} from "lucide-react";
import { taxonomy, findCategoryByPath, getTopDepartments, type TaxonomyNode } from "@/lib/taxonomy";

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

// Collapsible tree node
function TreeItem({ node, path, currentSlugs, depth }: { 
  node: TaxonomyNode; 
  path: string; 
  currentSlugs: string[]; 
  depth: number;
}) {
  const [open, setOpen] = useState(false);
  const hasChildren = node.children.length > 0;
  const isActive = currentSlugs[currentSlugs.length - 1] === node.slug;
  const href = `/shop/${path}`;
  const isExpanded = currentSlugs.includes(node.slug);
  
  // Auto-expand if this node is in the current path
  useEffect(() => { if (isExpanded) setOpen(true); }, [isExpanded]);
  
  return (
    <div className="tree-node">
      <div className={`tree-row ${isActive ? "active" : ""}`} style={{ paddingLeft: depth > 0 ? `${depth * 12 + 8}px` : "8px" }}>
        <Link href={href} className="tree-link">
          {catIcon(node.name)}
          <span>{node.name}</span>
        </Link>
        {hasChildren && (
          <button className="tree-chev" onClick={(e) => { e.preventDefault(); setOpen(!open); }}>
            {open ? <Minus size={12} /> : <Plus size={12} />}
          </button>
        )}
      </div>
      {hasChildren && open && (
        <div className="tree-children">
          {node.children.map((child, i) => (
            <TreeItem key={i} node={child} path={`${path}/${child.slug}`} currentSlugs={currentSlugs} depth={depth + 1} />
          ))}
        </div>
      )}
    </div>
  );
}

export default function ShopApp({ slugs }: { slugs: string[] }) {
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

  const { currentCategory, currentChildren, breadcrumb, productCount } = useMemo(() => {
    if (!slugs.length) {
      return { currentCategory: "All products", currentChildren: getTopDepartments(), breadcrumb: [], productCount: 19846 };
    }
    const result = findCategoryByPath(slugs);
    if (!result) return { currentCategory: "All products", currentChildren: getTopDepartments(), breadcrumb: [], productCount: 0 };
    const { node, ancestors } = result;
    const bc = [...ancestors, node].map(n => ({ name: n.name, slug: n.slug }));
    return { currentCategory: node.name, currentChildren: node.children, breadcrumb: bc, productCount: node.count };
  }, [slugs]);

  useEffect(() => { setPage(1); }, [currentCategory]);

  const breadcrumbText = ["SHOP", ...breadcrumb.map(b => b.name.toUpperCase())].join(" / ");
  const currentPath = slugs.join("/");

  return (
    <div className="shop-shell">
      <div className="shop-layout">
        {/* SIDEBAR — collapsible tree */}
        <aside className="shop-sidebar">
          <nav className="shop-nav">
            <Link href="/shop" className={`shop-nav-item ${!slugs.length ? "active" : ""}`}>
              <Boxes size={16} /><span>Shop all</span>
            </Link>
          </nav>

          <div className="shop-nav-label">SHOP DEPARTMENTS</div>
          <nav className="shop-nav shop-tree">
            {getTopDepartments().map((dept, i) => (
              <TreeItem key={i} node={dept} path={dept.slug} currentSlugs={slugs} depth={0} />
            ))}
          </nav>

          <div className="shop-nav-label">COLLECTIONS</div>
          <nav className="shop-nav">
            <Link href="/relationships" className="shop-nav-item"><HeartHandshake size={15} /><span>Relationships</span></Link>
            <Link href="/collections" className="shop-nav-item"><Gift size={15} /><span>Collections</span></Link>
            <Link href="/signature" className="shop-nav-item"><Star size={15} /><span>UnSaid Signature</span></Link>
          </nav>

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

          {/* Products will be hooked in later */}
          <div className="shop-grid">
            <div className="shop-empty" style={{ gridColumn: "1/-1" }}>
              <h3>Products loading</h3>
              <p>The catalog is being connected. The navigation structure is fully operational.</p>
              <p style={{ fontSize: "10px", color: "var(--muted)" }}>Browse using the sidebar to explore all 19 departments and 250 categories.</p>
            </div>
          </div>
        </div>
      </div>

      {toast && <div className="shop-toast show">{toast}</div>}
    </div>
  );
}
