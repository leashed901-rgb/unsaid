/**
 * /shop/[...slug] — category pages, STATIC taxonomy only.
 *
 * The render source is the static client-side taxonomy
 * (src/lib/taxonomy.ts — Sunny's re-parented spec: 13 departments, 251
 * nodes, no nodes dropped). A path that is not in the static tree 404s;
 * the DB `categories` table is used ONLY to map the static node to the
 * DB categories holding its products (src/lib/static-catalog.ts —
 * name-path walk, same-name-in-department union for the re-parented
 * merges, children union for grouping nodes). Because resolution is by
 * the static tree, every node — all four levels, including the
 * restored Apparel breakouts /shop/apparel/men and
 * /shop/apparel/apparel-for-babies — is a real page.
 *
 * Products are server-fetched (unstable_cache, 5-min revalidate) and
 * passed as props; the client grid seeds useState from them — no
 * fetch, no "Loading…" state on first paint. fetch() is only used for
 * "Load More", which hits the same static mapping via /api/products.
 *
 * The sidebar renders the FULL static tree (ShopApp) — never a
 * DB-rendered sidebar.
 */

import ShopApp from "../shop-app";
import { LicenseeAdSlot } from "@/components/ads/licensee-ad-slot";
import { findCategoryByPath, flattenTaxonomy } from "@/lib/taxonomy";
import { fetchProductsForStaticPath } from "@/lib/static-catalog";
import { notFound } from "next/navigation";

export const dynamic = "force-dynamic";

const PER_PAGE = 32;

export default async function ShopCategoryPage({
  params,
}: {
  params: Promise<{ slug: string[] }>;
}) {
  const { slug: rawSlug } = await params;
  // Route params arrive percent-encoded in this Next build (proven by
  // probe: "décor" arrives as "d%C3%A9cor", "tee-+-mug-+-cap" as
  // "tee-%2B-mug-%2B-cap"), which silently 404'd the two taxonomy
  // slugs that aren't plain ASCII. Decode before resolving.
  const slug = rawSlug.map((s) => {
    try {
      return decodeURIComponent(s);
    } catch {
      return s;
    }
  });
  const path = slug.join("/");

  // Static resolution ONLY — the tree is the routing source of truth.
  const found = slug.length ? findCategoryByPath(slug) : null;
  if (slug.length && !found) notFound();

  const { products, total } = slug.length
    ? await fetchProductsForStaticPath(path, PER_PAGE, 0)
    : { products: [], total: 0 };

  return (
    <>
      {/* Licensee ad slots (W5): render nothing when no ad serves. */}
      <LicenseeAdSlot placement="plp_in_grid" />
      <ShopApp
        key={path}
        slugs={slug}
        initialProducts={products}
        initialTotal={total}
        perPage={PER_PAGE}
      />
      <LicenseeAdSlot placement="plp_below_grid" />
    </>
  );
}

export async function generateStaticParams() {
  // Every static tree node gets a path (duplicate sibling slugs collapse
  // to one path — the same-named DB branches behind them are unioned by
  // the static→DB product mapping, so no products are lost).
  const seen = new Set<string>();
  const paths: { slug: string[] }[] = [];
  for (const f of flattenTaxonomy()) {
    const key = f.path.join("/");
    if (seen.has(key)) continue;
    seen.add(key);
    paths.push({ slug: f.path });
  }
  return paths;
}
