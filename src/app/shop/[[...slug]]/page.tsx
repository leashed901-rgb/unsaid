import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { ArrowRight } from "lucide-react";

import { PageHero } from "@/components/page-hero";
import { ShopBreadcrumb } from "@/components/shop-breadcrumb";
import { CategoryCard } from "@/components/category-card";
import { MarketplaceProductCard } from "@/components/marketplace-product-card";
import {
  fetchAllCategoryPaths,
  fetchCategoryByPath,
  fetchChildren,
  fetchFeaturedProducts,
  fetchProductCountsByCategory,
  fetchProductsByCategoryWithPricing,
  fetchTopCategories,
  type Category,
} from "@/lib/supabase";

// ───────────────────────────────────────────────────────────────────────────
// Static generation: pre-render every category path in Supabase.
//
// `[[...slug]]` is an OPTIONAL catch-all, so `/shop` (no slug) is also
// handled by this page. `generateStaticParams` returns one entry per
// category, plus an explicit `{ slug: [] }` for the landing.
// ───────────────────────────────────────────────────────────────────────────

type ShopParams = { slug?: string[] };

export const dynamicParams = true;

export async function generateStaticParams(): Promise<ShopParams[]> {
  const paths = await fetchAllCategoryPaths();
  // One entry per category — Next will pre-render `/shop/apparel`,
  // `/shop/apparel/tops`, `/shop/apparel/tops/t-shirts`, etc.
  const entries: ShopParams[] = paths.map((slugs) => ({ slug: slugs }));
  // The `/shop` landing (no slug). Optional catch-all: empty array.
  entries.unshift({ slug: [] });
  return entries;
}

export async function generateMetadata({
  params,
}: {
  params: Promise<ShopParams>;
}): Promise<Metadata> {
  const { slug } = await params;
  if (!slug || slug.length === 0) {
    return {
      title: "Shop — UnSaid",
      description:
        "Shop the full UnSaid marketplace — apparel, accessories, drinkware, keepsakes and more, organized by every department and subcategory.",
    };
  }
  const found = await fetchCategoryByPath(slug);
  if (!found) return { title: "Shop — UnSaid" };
  const { category } = found;
  return {
    title: `${category.name} — UnSaid Shop`,
    description: category.description ?? undefined,
  };
}

// ───────────────────────────────────────────────────────────────────────────
// Page
// ───────────────────────────────────────────────────────────────────────────

export default async function ShopCatchAllPage({
  params,
}: {
  params: Promise<ShopParams>;
}) {
  const { slug } = await params;

  // ── /shop — landing ──────────────────────────────────────────────────────
  if (!slug || slug.length === 0) {
    return <ShopLanding />;
  }

  // ── /shop/[...slugs] — category, subcategory or leaf ────────────────────
  const found = await fetchCategoryByPath(slug);
  if (!found) notFound();

  const { category, ancestors } = found;
  const [children, products] = await Promise.all([
    fetchChildren(category.id),
    fetchProductsByCategoryWithPricing(category.id),
  ]);

  // Fetch product counts for each child category (so cards can show "N
  // products" without an extra round-trip per card).
  const childCounts = await fetchProductCountsByCategory(
    children.map((c) => c.id),
  );

  // The breadcrumb trail is ancestors + current.
  const trail: Category[] = [...ancestors, category];
  // The slugs of all ancestors — used to build the right href on each child card.
  const parentSlugs = slug;

  return (
    <main className="marketplace">
      <ShopBreadcrumb trail={trail} />

      <PageHero
        eyebrow={trail.length > 1 ? ancestors[0]?.name : "Shop"}
        title={category.name}
        subtitle={category.description ?? undefined}
        ctaLabel="Back to all departments"
        ctaHref="/shop"
      />

      <section className="section shop-section marketplace-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">
              {children.length > 0
                ? `Browse / ${children.length} ${children.length === 1 ? "subcategory" : "subcategories"}`
                : "Leaf category"}
            </span>
            <h2>
              {children.length > 0 ? (
                <>
                  Explore <em>{category.name}</em>
                </>
              ) : (
                <>
                  Every <em>{category.name}</em> piece
                </>
              )}
            </h2>
          </div>
          <Link href="/shop" className="text-link">
            Back to marketplace <ArrowRight size={15} />
          </Link>
        </div>

        {children.length > 0 ? (
          <div className="marketplace-cat-grid">
            {children.map((child, i) => (
              <CategoryCard
                key={child.id}
                category={child}
                parentSlugs={parentSlugs}
                productCount={childCounts.get(child.id)}
                index={i}
              />
            ))}
          </div>
        ) : null}

        {products.length > 0 ? (
          <>
            <div className="product-toolbar">
              <div className="product-count">
                {category.name}{" "}
                <span>
                  {String(products.length).padStart(2, "0")} products
                </span>
              </div>
              <Link href="/collections" className="filter-link">
                Shop by collection <ArrowRight size={15} />
              </Link>
            </div>
            <div className="product-grid">
              {products.map((p, i) => (
                <MarketplaceProductCard key={p.id} product={p} index={i} />
              ))}
            </div>
          </>
        ) : null}

        {children.length === 0 && products.length === 0 ? (
          <div className="marketplace-empty">
            <span className="eyebrow">Coming soon</span>
            <h2>
              We&apos;re working on <em>this category.</em>
            </h2>
            <p>
              Nothing here yet — but it&apos;s on the way. Browse the wider
              marketplace in the meantime, or jump to a sibling department.
            </p>
            <div className="marketplace-empty-ctas">
              <Link className="button button-dark" href="/shop">
                Shop the marketplace <ArrowRight size={16} />
              </Link>
              <Link className="text-link" href="/collections">
                Shop by collection <ArrowRight size={15} />
              </Link>
            </div>
          </div>
        ) : null}
      </section>
    </main>
  );
}

// ───────────────────────────────────────────────────────────────────────────
// /shop landing — shown when slug is empty.
// Lists every top-level department + a featured product strip.
// ───────────────────────────────────────────────────────────────────────────

async function ShopLanding() {
  const [topCategories, featured] = await Promise.all([
    fetchTopCategories(),
    fetchFeaturedProducts(8),
  ]);
  const topCounts = await fetchProductCountsByCategory(
    topCategories.map((c) => c.id),
  );

  return (
    <main className="marketplace">
      <nav className="shop-breadcrumb" aria-label="Breadcrumb">
        <ol>
          <li><Link href="/">Home</Link></li>
          <li aria-current="page"><span>Shop</span></li>
        </ol>
      </nav>

      <PageHero
        eyebrow="The marketplace"
        title="Shop all"
        titleEm="products."
        subtitle="Browse every department, subcategory and leaf — from apparel and accessories to drinkware, keepsakes, home, wellness and more."
        ctaLabel="Browse by relationship"
        ctaHref="/relationships"
      />

      <section className="section shop-section marketplace-section">
        <div className="section-heading">
          <div>
            <span className="eyebrow">
              {topCategories.length} departments
            </span>
            <h2>
              Shop the <em>full marketplace.</em>
            </h2>
          </div>
          <div className="heading-aside">
            <p>
              Every UnSaid product lives in a real category tree. Pick a
              department to drill down into subcategories and individual
              pieces.
            </p>
            <Link href="/departments" className="text-link">
              Shop by department <ArrowRight size={15} />
            </Link>
          </div>
        </div>

        <div className="marketplace-cat-grid">
          {topCategories.map((cat, i) => (
            <CategoryCard
              key={cat.id}
              category={cat}
              parentSlugs={[]}
              productCount={topCounts.get(cat.id)}
              index={i}
            />
          ))}
        </div>
      </section>

      {featured.length > 0 ? (
        <section className="section shop-section marketplace-section">
          <div className="section-heading compact">
            <div>
              <span className="eyebrow">Featured / new arrivals</span>
              <h2>
                Pieces <em>made to mean more.</em>
              </h2>
            </div>
            <Link href="/relationships" className="text-link">
              Shop by feeling <ArrowRight size={15} />
            </Link>
          </div>
          <div className="product-toolbar">
            <div className="product-count">
              Featured edit{" "}
              <span>{String(featured.length).padStart(2, "0")} products</span>
            </div>
            <Link href="/collections" className="filter-link">
              Shop by collection <ArrowRight size={15} />
            </Link>
          </div>
          <div className="product-grid">
            {featured.map((p, i) => (
              <MarketplaceProductCard key={p.id} product={p} index={i} />
            ))}
          </div>
        </section>
      ) : null}
    </main>
  );
}
