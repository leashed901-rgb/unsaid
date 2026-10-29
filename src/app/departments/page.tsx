import Link from "next/link";
import { ArrowRight, ArrowUpRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { departments } from "@/lib/catalog";

export const metadata = { title: "Departments — UnSaid" };

// /departments — three editorial department cards. Each card links to its
// /shop/[department-slug] route (the dynamic /shop/[category] route handles
// both category slugs and department slugs).
export default function DepartmentsPage() {
  return (
    <main>
      <PageHero
        eyebrow="Find your kind of something"
        title="Shop by"
        titleEm="department."
        subtitle="Three ways in. Pick the one that feels closest to the person you have in mind."
        ctaLabel="Shop the full edit"
        ctaHref="/shop"
      />

      <section className="section department-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">Three departments / made to mean more</span>
            <h2>Find your <em>kind of something.</em></h2>
          </div>
          <Link href="/shop" className="text-link">Shop all products <ArrowRight size={15} /></Link>
        </div>
        <div className="department-grid">
          {departments.map((d, i) => (
            <Link
              key={d.slug}
              className={`department-card dept-${i === 0 ? "men" : i === 1 ? "home" : "gifts"}`}
              href={`/shop/${d.slug}`}
            >
              <div className="dept-photo" />
              <span className="dept-number">{d.number}</span>
              <div className="dept-bottom">
                <h3>{d.title}{d.em && <em>{d.em}</em>}</h3>
                <span className="round-arrow"><ArrowUpRight size={18} /></span>
              </div>
              <p>{d.description}</p>
            </Link>
          ))}
        </div>
      </section>
    </main>
  );
}
