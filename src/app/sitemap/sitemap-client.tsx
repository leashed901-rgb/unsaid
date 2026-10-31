"use client";

import { useState, useMemo } from "react";
import Link from "next/link";
import { Search } from "lucide-react";
import { findNodePathByName, taxonomy, type TaxonomyNode } from "@/lib/taxonomy";
import { productSlug } from "@/lib/product-slug";
import { helpArticles, ourWorldArticles, relationships } from "@/lib/catalog";

// Only relationships that exist in the taxonomy get a sitemap link —
// the lib/catalog list still describes "Ride or Die", but no such
// category exists in the taxonomy or the DB, so its page 404'd.
const relationshipChain = findNodePathByName("Relationships");
const relationshipSlugs = new Set(
  (relationshipChain?.[relationshipChain.length - 1]?.children ?? []).map((c) => c.slug),
);

// The non-shop pages of the store, from the app's own route data.
const PAGE_LINKS: { label: string; href: string }[] = [
  { label: "Home", href: "/" },
  { label: "Shop all products", href: "/shop" },
  { label: "Departments", href: "/departments" },
  { label: "UnSaid signature", href: "/signature" },
  { label: "Your bag", href: "/cart" },
  { label: "Your account", href: "/account" },
  { label: "How it works", href: "/how-it-works" },
  { label: "Gift finder", href: "/gift-finder" },
  { label: "Guides & stories", href: "/guides-stories" },
  { label: "KinnectAI", href: "/kinnectai" },
  { label: "Our story", href: "/our-story" },
  { label: "Corporate gifting", href: "/corporate-gifting" },
  { label: "Funeral homes", href: "/funeral-homes" },
  { label: "Senior living", href: "/senior-living" },
  { label: "Schools & hospitals", href: "/schools-hospitals" },
  { label: "Wedding planners", href: "/wedding-planners" },
  { label: "Shipping & returns", href: "/shipping-returns" },
  { label: "Size guide", href: "/size-guide" },
  { label: "Track your order", href: "/track-order" },
  { label: "Contact us", href: "/contact" },
  { label: "Help & care", href: "/help" },
  ...helpArticles.map((a) => ({ label: `Help — ${a.title}`, href: `/help/${a.slug}` })),
  { label: "Relationships", href: "/relationships" },
  ...relationships
    .filter((r) => relationshipSlugs.has(r.slug))
    .map((r) => ({ label: r.name, href: `/relationships/${r.slug}` })),
  { label: "Our world", href: "/our-world" },
  ...ourWorldArticles.map((a) => ({ label: a.eyebrow, href: `/our-world/${a.slug}` })),
];

// Sitemap explorer — 3-column card grid (Portal-style), UnSaid palette.
// Each card = a department with its sub-tree of links. A search filter
// prunes the tree across all levels.

function countNodes(node: TaxonomyNode): number {
  let n = 1;
  for (const c of node.children) n += countNodes(c);
  return n;
}

function matchesQuery(node: TaxonomyNode, q: string): boolean {
  if (!q) return true;
  if (node.name.toLowerCase().includes(q)) return true;
  return node.children.some((c) => matchesQuery(c, q));
}

function filterTree(node: TaxonomyNode, q: string): TaxonomyNode | null {
  if (!q) return node;
  const nameMatch = node.name.toLowerCase().includes(q);
  const kids = node.children
    .map((c) => filterTree(c, q))
    .filter((c): c is TaxonomyNode => c !== null);
  if (nameMatch || kids.length > 0) {
    return { ...node, children: nameMatch ? node.children : kids };
  }
  return null;
}

// Products nested under their own category — the hierarchy is
// department, then category, then product, never a flat product list.
// Products load on demand from the same /api/products endpoint the
// shop grid uses (same static-to-DB mapping), 32 at a time, with a
// "view all" link to the category page when there are more.
function CategoryProducts({ path }: { path: string }) {
  const [open, setOpen] = useState(false);
  const [products, setProducts] = useState<{ id: string; name: string }[]>([]);
  const [total, setTotal] = useState<number | null>(null);
  const [page, setPage] = useState(1);
  const [loading, setLoading] = useState(false);
  const [failed, setFailed] = useState(false);

  const load = async (nextPage: number) => {
    setLoading(true);
    setFailed(false);
    try {
      const res = await fetch(`/api/products?path=${encodeURIComponent(path)}&page=${nextPage}&perPage=32`);
      const data = await res.json();
      setProducts((prev) => (nextPage === 1 ? data.products ?? [] : [...prev, ...(data.products ?? [])]));
      setTotal(typeof data.total === "number" ? data.total : null);
      setPage(nextPage);
    } catch {
      setFailed(true);
    } finally {
      setLoading(false);
    }
  };

  const toggle = () => {
    if (!open && products.length === 0 && total === null) void load(1);
    setOpen(!open);
  };

  return (
    <div style={{ marginLeft: 14 }}>
      <button
        type="button"
        onClick={toggle}
        style={{
          background: "none",
          border: "none",
          cursor: "pointer",
          color: "var(--accent)",
          font: "inherit",
          fontSize: 13,
          padding: "2px 0",
          textAlign: "left",
        }}
      >
        {open ? "▾" : "▸"} Products{total !== null ? ` (${total})` : ""}
      </button>
      {open && (
        <div style={{ marginLeft: 14 }}>
          {loading && products.length === 0 && <div style={{ fontSize: 13, color: "#79727f" }}>Loading…</div>}
          {failed && <div style={{ fontSize: 13, color: "#79727f" }}>Products could not be loaded.</div>}
          {products.map((p) => (
            <div key={p.id}>
              <Link href={`/product/${productSlug(p.name, p.id)}`} className="sub">
                {p.name}
              </Link>
            </div>
          ))}
          {total !== null && total > products.length && (
            <div>
              <button
                type="button"
                onClick={() => void load(page + 1)}
                disabled={loading}
                style={{
                  background: "none",
                  border: "none",
                  cursor: "pointer",
                  color: "var(--accent)",
                  font: "inherit",
                  fontSize: 13,
                  padding: "2px 0",
                  textAlign: "left",
                }}
              >
                {loading ? "Loading…" : `Load more products (${products.length} of ${total})`}
              </button>
              {" · "}
              <Link href={`/shop/${path}`} className="sub">
                View all {total} in this category
              </Link>
            </div>
          )}
          {total === 0 && !loading && (
            <div style={{ fontSize: 13, color: "#79727f" }}>
              No products here yet — <Link href={`/shop/${path}`}>open the category page</Link>.
            </div>
          )}
        </div>
      )}
    </div>
  );
}

function SubTree({ node, pathPrefix, depth }: { node: TaxonomyNode; pathPrefix: string; depth: number }) {
  return (
    <>
      {node.children.map((child) => {
        const childPath = pathPrefix ? `${pathPrefix}/${child.slug}` : child.slug;
        return (
          <div key={child.slug + child.name}>
            <Link href={`/shop/${childPath}`} className={depth > 0 ? "sub" : ""}>
              {child.name}
              {child.count > 0 && <span style={{ color: "#bbb7c3", marginLeft: 6 }}>({child.count})</span>}
            </Link>
            <CategoryProducts path={childPath} />
            {child.children.length > 0 && <SubTree node={child} pathPrefix={childPath} depth={depth + 1} />}
          </div>
        );
      })}
    </>
  );
}

export function SitemapExplorer({
  collections = [],
}: {
  collections?: { name: string; slug: string }[];
}) {
  const [query, setQuery] = useState("");
  const q = query.trim().toLowerCase();

  const filtered = useMemo(() => {
    if (!q) return taxonomy;
    return taxonomy
      .map((dept) => filterTree(dept, q))
      .filter((d): d is TaxonomyNode => d !== null);
  }, [q]);

  const totalCount = useMemo(() => taxonomy.reduce((s, d) => s + countNodes(d), 0), []);

  return (
    <main className="sitemap-main">
      <div className="sitemap-head">
        <h1>Sitemap</h1>
        <p>Every department, category, and product on UnSaid — {totalCount} category pages in total. Open a category&apos;s Products list to see its products nested under it.</p>
      </div>

      <div className="sitemap-search">
        <Search size={20} style={{ color: "var(--accent)", flexShrink: 0 }} />
        <input
          type="text"
          placeholder="Search the sitemap…"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
        />
        <span className="count">{filtered.length} / {taxonomy.length} DEPTS</span>
      </div>

      {!q && (
        <div className="sitemap-grid" style={{ marginBottom: 22 }}>
          <div className="sitemap-card">
            <div className="sitemap-card-head">
              <h2>Pages</h2>
              <span className="badge">{PAGE_LINKS.length} PAGES</span>
            </div>
            <div className="sitemap-card-body">
              {PAGE_LINKS.map((l) => (
                <div key={l.href + l.label}>
                  <Link href={l.href}>{l.label}</Link>
                </div>
              ))}
            </div>
          </div>
          {collections.length > 0 && (
            <div className="sitemap-card">
              <div className="sitemap-card-head">
                <h2>Collections</h2>
                <span className="badge">{collections.length} COLLECTIONS</span>
              </div>
              <div className="sitemap-card-body">
                {collections.map((c) => (
                  <div key={c.slug}>
                    <Link href={`/collections/${c.slug}`}>{c.name}</Link>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}

      {filtered.length === 0 ? (
        <div className="sitemap-empty">
          No pages match “{query}”.
        </div>
      ) : (
        <div className="sitemap-grid">
          {filtered.map((dept) => (
            <div key={dept.slug + dept.name} className="sitemap-card">
              <div className="sitemap-card-head">
                <Link href={`/shop/${dept.slug}`}><h2>{dept.name}</h2></Link>
                <span className="badge">{countNodes(dept)} PAGES</span>
              </div>
              <div className="sitemap-card-body">
                <CategoryProducts path={dept.slug} />
                <SubTree node={dept} pathPrefix={dept.slug} depth={0} />
              </div>
            </div>
          ))}
        </div>
      )}
    </main>
  );
}
