"use client";

import { useState, useMemo } from "react";
import Link from "next/link";
import { Search } from "lucide-react";
import { taxonomy, type TaxonomyNode } from "@/lib/taxonomy";

// Sitemap explorer — 3-column card grid (Pawz-style), UnSaid palette.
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
            {child.children.length > 0 && <SubTree node={child} pathPrefix={childPath} depth={depth + 1} />}
          </div>
        );
      })}
    </>
  );
}

export function SitemapExplorer() {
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
        <p>Every department, collection, and category on UnSaid — {totalCount} pages in total.</p>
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
                <SubTree node={dept} pathPrefix={dept.slug} depth={0} />
              </div>
            </div>
          ))}
        </div>
      )}
    </main>
  );
}
