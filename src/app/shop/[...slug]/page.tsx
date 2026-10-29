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
 */

import ShopApp from "../shop-app";
import { taxonomy, findCategoryByPath } from "@/lib/taxonomy";
import { fetchCategoryByPath } from "@/lib/supabase";
import { getCachedCategoryProducts } from "@/lib/catalog-cache";
import { notFound } from "next/navigation";

const PER_PAGE = 32;

export default async function ShopCategoryPage({
  params,
}: {
  params: Promise<{ slug: string[] }>;
}) {
  const { slug } = await params;
  const path = slug.join("/");

  // 1. Resolve the category: DB first (new categories render immediately),
  //    static taxonomy as fallback.
  let valid = false;
  if (!slug.length) {
    valid = true; // shop root
  } else {
    const dbResult = await fetchCategoryByPath(slug);
    if (dbResult) {
      valid = true;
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

  // 2. Server-fetch the first page (cached 5 min) and pass as props.
  //    The client seeds useState from these — no loading state on first paint.
  const { products, total } = await getCachedCategoryProducts(path, PER_PAGE, 0);

  return (
    <ShopApp
      slugs={slug}
      initialProducts={products}
      initialTotal={total}
      perPage={PER_PAGE}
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
