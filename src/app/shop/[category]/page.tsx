import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { ArrowRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { ProductCard } from "@/components/product-card";
import {
  categories,
  departments,
  findCategory,
  findDepartment,
  products,
  productsByCategoryName,
} from "@/lib/catalog";

// Pre-render every category slug AND every department slug at build time, so
// `/shop/apparel` (a department) and `/shop/everyday-essentials` (a category)
// both resolve without a 404.
export function generateStaticParams() {
  return [
    ...categories.map((c) => ({ category: c.slug })),
    ...departments.map((d) => ({ category: d.slug })),
  ];
}

// Friendly display name for department slugs (the departments data stores the
// styled title like "Clothing, " + em "considered." — for a category page we
// want a plain noun for the hero title).
const departmentNames: Record<string, string> = {
  apparel: "Apparel",
  "home-living": "Home & living",
  "gifts-objects": "Gifts & objects",
};

type Props = { params: Promise<{ category: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { category: slug } = await params;
  const category = findCategory(slug);
  const department = findDepartment(slug);
  const name = category?.name ?? (department ? departmentNames[department.slug] : null);
  if (!name) return { title: "Shop — UnSaid" };
  return { title: `${name} — UnSaid Shop` };
}

export default async function ShopCategoryPage({ params }: Props) {
  const { category: slug } = await params;
  const category = findCategory(slug);
  const department = findDepartment(slug);

  if (!category && !department) notFound();

  // Resolve display values + product list.
  // - For a category slug: filter products to that exact category name.
  // - For a department slug: the department is broader than any single
  //   category, so we show the full edit (all 8 products) under the
  //   department's editorial framing.
  const name = category?.name ?? (department ? departmentNames[department.slug] ?? department.slug : "");
  const description = category?.description ?? (department?.description ?? "");
  const filtered = category ? productsByCategoryName(category.name) : products;

  return (
    <main>
      <PageHero
        eyebrow={name}
        title={name}
        subtitle={description}
        ctaLabel="Shop all products"
        ctaHref="/shop"
      />

      <section className="section shop-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">A closer look / {name}</span>
            <h2>Made for <em>real life.</em></h2>
          </div>
          <Link href="/shop" className="text-link">Back to all products <ArrowRight size={15} /></Link>
        </div>
        <div className="product-toolbar">
          <div className="product-count">{name} <span>{String(filtered.length).padStart(2, "0")} products</span></div>
          <Link href="/departments" className="filter-link">Other departments <ArrowRight size={15} /></Link>
        </div>

        {filtered.length > 0 ? (
          <div className="product-grid">
            {filtered.map((p, i) => (
              <ProductCard key={p.id} p={p} index={i} />
            ))}
          </div>
        ) : (
          <div className="coming-soon" style={{ padding: "60px 0", textAlign: "center" }}>
            <span className="eyebrow">Coming soon</span>
            <h2 style={{ fontFamily: "var(--serif)", fontSize: "clamp(34px,4vw,52px)", fontWeight: 400, letterSpacing: "-0.04em", margin: "14px 0 8px" }}>We&apos;re working on it.</h2>
            <p style={{ color: "#77727e", fontSize: "13px", lineHeight: 1.7 }}>Nothing here yet — but it&apos;s on the way. Browse the full edit in the meantime.</p>
            <div style={{ marginTop: "26px" }}>
              <Link className="button button-dark" href="/shop">Shop the full edit <ArrowRight size={16} /></Link>
            </div>
          </div>
        )}
      </section>
    </main>
  );
}
