/**
 * /shop/[...slug] — category pages.
 *
 * Kim's pattern: the server component fetches the products (via
 * unstable_cache, 5-min revalidate) and passes them as props to the
 * client grid. The client grid seeds useState from those props — no
 * useEffect, no fetch, no "Loading…" state on first paint. fetch() is
 * only used for "Load More" (subsequent pages).
 *
 * Category resolution: DB categories are the source of truth (so
 * categories created via POST /api/admin/categories render immediately).
 * The static taxonomy is the fallback for legacy paths.
 *
 * Sidebar: DB-driven (Amazon-style scoped). Shows the current category's
 * children; at a leaf, shows siblings with the current node active.
 * The `key={path}` on ShopApp forces a remount on navigation, which
 * resets all filter/search/sort state — filters never carry over
 * between categories (Kim's requirement).
 */

import ShopApp from "../shop-app";
import { taxonomy, findCategoryByPath } from "@/lib/taxonomy";
import { fetchChildren } from "@/lib/supabase";
import { getCachedCategoryProducts, resolveCategoryBySlugOrName } from "@/lib/catalog-cache";
import { notFound } from "next/navigation";

const PER_PAGE = 32;

export interface SidebarItem {
  name: string;
  slug: string;
}

export default async function ShopCategoryPage({
  params,
}: {
  params: Promise<{ slug: string[] }>;
}) {
  const { slug } = await params;
  const path = slug.join("/");

  // 1. Resolve the category: DB first (new categories render immediately),
  //    static taxonomy as fallback.
  let dbCategory: { id: string; name: string; slug: string } | null = null;
  let dbAncestors: { id: string; name: string; slug: string }[] = [];
  let valid = false;

  if (!slug.length) {
    valid = true; // shop root
  } else {
    // Slug walk first; falls back to NAME resolution (slug mismatches:
    // wall-art vs wall-art-2, cards-and-stationery vs cards-stationery…).
    const dbResult = await resolveCategoryBySlugOrName(slug);
    if (dbResult) {
      valid = true;
      dbCategory = dbResult.category;
      dbAncestors = dbResult.ancestors;
    } else {
      // Static taxonomy fallback.
      let nodes: typeof taxonomy = taxonomy;
      let found = true;
      for (const s of slug) {
        const node = nodes.find((n) => n.slug === s);
        if (!node) {
          found = false;
          break;
        }
        nodes = node.children || [];
      }
      valid = found;
      // Also try the taxonomy helper (handles edge cases).
      if (!valid && findCategoryByPath(slug)) valid = true;
    }
  }
  if (!valid) notFound();

  // 2. Build DB-driven sidebar data (Amazon-style scoped).
  //    - Category with children → sidebar shows children
  //    - Leaf (no children) → sidebar shows siblings (parent's children), current active
  //    - Shop root → top-level departments
  let sidebarLabel = "Shop all departments";
  let sidebarChildren: SidebarItem[] = [];
  let childBasePath = "";
  let activeChildSlug: string | null = null;
  let parentHref: string | null = null;
  let parentLabel: string | null = null;
  let currentCategoryName = "All products";
  let breadcrumb: { name: string; slug: string }[] = [];

  if (!slug.length) {
    // Shop root: top-level departments from DB.
    const topLevel = await fetchChildren(null);
    sidebarChildren = topLevel.map((c) => ({ name: c.name, slug: c.slug }));
  } else if (dbCategory) {
    // DB-resolved: build sidebar from DB.
    const chain = [...dbAncestors, dbCategory];
    breadcrumb = chain.map((c) => ({ name: c.name, slug: c.slug }));
    currentCategoryName = dbCategory.name;

    const children = await fetchChildren(dbCategory.id);
    const upHref = `/shop/${slug.slice(0, -1).join("/")}`;
    const upLabel =
      dbAncestors.length > 0
        ? dbAncestors[dbAncestors.length - 1].name
        : "Shop all";

    if (children.length > 0) {
      // Has children → show them.
      sidebarLabel = dbCategory.name;
      sidebarChildren = children.map((c) => ({ name: c.name, slug: c.slug }));
      childBasePath = slug.join("/");
      parentHref = upHref;
      parentLabel = upLabel;
    } else {
      // Leaf → show siblings (parent's children), current marked active.
      const parent = dbAncestors[dbAncestors.length - 1];
      if (parent) {
        const siblings = await fetchChildren(parent.id);
        sidebarLabel = parent.name;
        sidebarChildren = siblings.map((c) => ({ name: c.name, slug: c.slug }));
        childBasePath = slug.slice(0, -1).join("/");
        activeChildSlug = dbCategory.slug;
        parentHref = upHref;
        parentLabel = upLabel;
      } else {
        // L1 leaf (no parent): show top-level departments, current active.
        const topLevel = await fetchChildren(null);
        sidebarChildren = topLevel.map((c) => ({ name: c.name, slug: c.slug }));
        activeChildSlug = dbCategory.slug;
        parentHref = "/shop";
        parentLabel = "Shop all";
      }
    }
  }
  // else: static fallback path — ShopApp will use its static sidebar.

  // 3. Server-fetch the first page (cached 5 min) and pass as props.
  //    The client seeds useState from these — no loading state on first paint.
  const { products, total } = await getCachedCategoryProducts(path, PER_PAGE, 0);

  return (
    <ShopApp
      key={path}
      slugs={slug}
      initialProducts={products}
      initialTotal={total}
      perPage={PER_PAGE}
      dbSidebar={
        dbCategory || !slug.length
          ? {
              currentCategory: currentCategoryName,
              sidebarLabel,
              sidebarChildren,
              childBasePath,
              activeChildSlug,
              parentHref,
              parentLabel,
              breadcrumb,
            }
          : null
      }
    />
  );
}

export async function generateStaticParams() {
  const paths: { slug: string[] }[] = [];

  // Static taxonomy paths (existing behavior).
  function walk(nodes: typeof taxonomy, path: string[] = []) {
    for (const n of nodes) {
      const full = [...path, n.slug];
      paths.push({ slug: full });
      if (n.children?.length) walk(n.children, full);
    }
  }
  walk(taxonomy);

  // DB category paths (so published categories pre-render).
  // Best-effort: if the DB is unreachable at build time, static paths still work.
  try {
    const { createServerClient } = await import("@/lib/supabase");
    const supabase = createServerClient();
    const { data } = await supabase
      .from("categories")
      .select("id, slug, parent_id")
      .eq("is_active", true);
    if (data?.length) {
      const byId = new Map(data.map((c) => [c.id, c]));
      for (const c of data) {
        const chain: string[] = [c.slug];
        let parentId = c.parent_id as string | null;
        let guard = 0;
        while (parentId && byId.has(parentId) && guard++ < 6) {
          const p = byId.get(parentId)!;
          chain.unshift(p.slug);
          parentId = p.parent_id as string | null;
        }
        paths.push({ slug: chain });
      }
    }
  } catch {
    // Build-time DB unreachable — static taxonomy paths still pre-render.
  }

  // Dedupe by joined path.
  const seen = new Set<string>();
  return paths.filter((p) => {
    const key = p.slug.join("/");
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}
