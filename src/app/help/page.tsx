import Link from "next/link";
import { ArrowRight, Mail, MessageCircle } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { helpArticles } from "@/lib/catalog";

export const metadata = { title: "Help & care — UnSaid" };

// /help — list every help article as an accordion row. Each title links to
// /help/[slug]. Plus a small contact-info band at the bottom.
export default function HelpPage() {
  return (
    <main>
      <PageHero
        eyebrow="Help & care"
        title="We're here,"
        titleEm="if you need us."
        subtitle="Questions, returns, order tracking, sizing — find the answers below, or just reach out. We reply within one business day."
        ctaLabel="Shop the edit"
        ctaHref="/shop"
      />

      <section className="section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">Help & care / Common questions</span>
            <h2>Answers, <em>close at hand.</em></h2>
          </div>
        </div>

        <div style={{ borderTop: "1px solid var(--line)", marginTop: 8 }}>
          {helpArticles.map((article) => (
            <details
              key={article.slug}
              className="mobile-menu-group"
              style={{ borderBottom: "1px solid var(--line)" }}
            >
              <summary style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "24px 4px", cursor: "pointer", fontWeight: 600, fontSize: "14px" }}>
                <span>
                  <span style={{ display: "block", fontSize: "9px", letterSpacing: "0.13em", color: "#928b98", textTransform: "uppercase", fontWeight: 700, marginBottom: "4px" }}>{article.title}</span>
                  <span style={{ fontFamily: "var(--serif)", fontSize: "22px", fontWeight: 400, letterSpacing: "-0.03em", color: "#191821" }}>{article.question}</span>
                </span>
                <Link
                  href={`/help/${article.slug}`}
                  className="text-link"
                  style={{ flexShrink: 0 }}
                >
                  Read <ArrowRight size={15} />
                </Link>
              </summary>
              <div style={{ padding: "4px 4px 28px", maxWidth: 620 }}>
                {article.answer.map((a, i) => (
                  <p key={i} style={{ fontSize: "13px", lineHeight: 1.85, color: "#77727e", margin: "0 0 10px" }}>{a}</p>
                ))}
              </div>
            </details>
          ))}
        </div>

        <div className="trust-strip" style={{ marginTop: 60, padding: "30px 7%", borderBottom: "none", borderTop: "1px solid var(--line)", display: "flex", flexWrap: "wrap", gap: "30px", gridTemplateColumns: "repeat(auto-fit, minmax(220px, 1fr))" }}>
          <div style={{ display: "flex", alignItems: "center", gap: "12px" }}>
            <span className="trust-icon"><Mail size={19} /></span>
            <p style={{ display: "grid", gap: "4px" }}><b style={{ fontSize: "10px", fontWeight: 700 }}>Email us</b><small style={{ fontSize: "9px", color: "var(--muted)" }}>hello@unsaid.example</small></p>
          </div>
          <div style={{ display: "flex", alignItems: "center", gap: "12px" }}>
            <span className="trust-icon"><MessageCircle size={19} /></span>
            <p style={{ display: "grid", gap: "4px" }}><b style={{ fontSize: "10px", fontWeight: 700 }}>We reply fast</b><small style={{ fontSize: "9px", color: "var(--muted)" }}>Within one business day</small></p>
          </div>
        </div>
      </section>
    </main>
  );
}
