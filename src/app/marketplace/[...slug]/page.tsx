import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import {
  fetchAllCategoryPaths,
  fetchCategoryByPath,
  fetchChildren,
  fetchDescendantCategoryIds,
  fetchSupplierProducts,
  fetchMarketplacePricing,
  type Category,
} from "@/lib/supabase";
import { toCardData, PER_PAGE } from "@/lib/marketplace-mapping";
import { MarketplaceListing } from "@/components/marketplace-listing";

export const dynamicParams = true;

/**
 * Required catch-all params — slug is always present (the landing /
 * marketplace is handled by the sibling page.tsx, so this route only handles
 * /marketplace/<...> category paths).
 */
type CatchParams = { slug: string[] };

/**
 * Pre-render every Supabase category path (250 of them).
 */
export async function generateStaticParams(): Promise<CatchParams[]> {
  const paths = await fetchAllCategoryPaths();
  return paths.map((slugs) => ({ slug: slugs }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<CatchParams>;
}): Promise<Metadata> {
  const { slug } = await params;
  const found = await fetchCategoryByPath(slug);
  if (!found) return { title: "Marketplace — UnSaid" };
  return {
    title: `${found.category.name} — UnSaid Marketplace`,
    description: found.category.description ?? undefined,
  };
}

/**
 * /marketplace/[...slug] — a category page (department, subcategory or leaf).
 * Resolves the slug path against the Supabase category tree, then lists the
 * real supplier products that have images in that category, with live pricing
 * from the variants table.
 */
export default async function MarketplaceCategoryPage({
  params,
  searchParams,
}: {
  params: Promise<CatchParams>;
  searchParams: Promise<{ page?: string }>;
}) {
  const { slug } = await params;

  const found = await fetchCategoryByPath(slug);
  if (!found) notFound();

  const { category, ancestors } = found;
  const { page: pageStr } = await searchParams;
  const page = Math.max(1, Number(pageStr) || 1);
  const offset = (page - 1) * PER_PAGE;

  // Children (subcategory drill-down strip) + every descendant category ID
  // (so a department page lists products from all its subcategories — supplier
  // catalog products are tagged with leaf category_ids, not top-level ones).
  const [children, descendantIds] = await Promise.all([
    fetchChildren(category.id),
    fetchDescendantCategoryIds(category.id),
  ]);

  const { products, total } = await fetchSupplierProducts({
    categoryIds: descendantIds,
    hasImagesOnly: true,
    limit: PER_PAGE,
    offset,
  });

  const pricing = await fetchMarketplacePricing(products.map((p) => p.id));
  const cards = products.map((p) => toCardData(p, pricing.get(p.id)));

  const shown = cards.length;
  const startN = shown === 0 ? 0 : offset + 1;
  const endN = offset + shown;
  const resultMeta = shown
    ? `Showing ${startN}–${endN} of ${total} products`
    : "0 products";

  // Breadcrumb trail: MARKETPLACE / <ancestor names> / <category name>
  const trail: Category[] = [...ancestors, category];
  const crumbText =
    "MARKETPLACE  /  " +
    trail.map((c) => c.name.toUpperCase()).join("  /  ");

  // The base href for pagination links (preserves the category path).
  const baseHref = `/marketplace/${slug.join("/")}`;
  const topSlug = slug[0];
  const chipHref = topSlug ? `/marketplace/${topSlug}` : "/marketplace";

  return (
    <div className="content">
      <div className="crumb">{crumbText}</div>

      {(ancestors.length > 0 || category.description) && (
        <div className="section-head">
          <div>
            <h2 className="serif">{category.name}</h2>
            <p>
              {category.description ??
                `${total} real products with live supplier pricing in this category.`}
            </p>
          </div>
          <Link href="/marketplace" className="plain-link">
            ALL PRODUCTS ↗
          </Link>
        </div>
      )}

      {children.length > 0 && (
        <div
          className="category-strip"
          style={{ marginBottom: 22, flexWrap: "wrap" as const }}
        >
          {children.map((c) => (
            <Link
              key={c.id}
              className="chip"
              href={`/marketplace/${[...slug, c.slug].join("/")}`}
            >
              {c.name}
            </Link>
          ))}
        </div>
      )}

      <MarketplaceListing
        title={category.name}
        resultMeta={resultMeta}
        cards={cards}
        page={page}
        perPage={PER_PAGE}
        total={total}
        baseHref={baseHref}
        activeChipHref={chipHref}
      />
    </div>
  );
}
