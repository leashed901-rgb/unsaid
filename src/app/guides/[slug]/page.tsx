import { promises as fs } from "fs";
import path from "path";
import Link from "next/link";
import { ArrowRight, ArrowLeft } from "lucide-react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { CITY_GUIDE_SLUGS } from "@/lib/city-guide-slugs";

// /guides/[slug] — the 4,955 SEO city-guide pages, wrapped in the site's
// navigation and footer (via the root layout's SiteShell). The static HTML
// files in public/guides/ have their own standalone nav/footer — this route
// strips those and renders just the content. The guide's own CSS is
// scoped by prefixing every selector with .city-guide-content so it can't
// conflict with the site's CSS (.hero, .section, etc.).

const GUIDES_DIR = path.join(process.cwd(), "public", "guides");

export function generateStaticParams() {
  return CITY_GUIDE_SLUGS.map((slug) => ({ slug }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ slug: string }>;
}): Promise<Metadata> {
  const { slug } = await params;
  const file = path.join(GUIDES_DIR, `${slug}.html`);
  try {
    const html = await fs.readFile(file, "utf-8");
    const titleMatch = html.match(/<title>([^<]+)<\/title>/);
    const descMatch = html.match(/<meta name="description" content="([^"]+)"/);
    return {
      title: titleMatch ? titleMatch[1] : "UnSaid City Guide",
      description: descMatch ? descMatch[1] : undefined,
    };
  } catch {
    return { title: "UnSaid City Guide" };
  }
}

// Allow on-demand rendering for any slug not pre-rendered at build time
// (4,955 pages is a lot — some may not finish during the build window).
export const dynamicParams = true;

// Scope the guide's CSS: prefix every selector with .city-guide-content
// so it can't conflict with the site's CSS. :root variables become
// .city-guide-content variables.
function scopeCss(css: string): string {
  return css
    // :root → .city-guide-content (scope variables to the container)
    .replace(/:root/g, ".city-guide-content")
    // Split into rules, prefix each selector
    .replace(/([^{}]+)\{/g, (match, selectors: string) => {
      // Don't prefix if already prefixed or is @media/@keyframes
      if (selectors.trim().startsWith("@") || selectors.includes(".city-guide-content")) {
        return match;
      }
      // Prefix each comma-separated selector
      const prefixed = selectors
        .split(",")
        .map((s: string) => `.city-guide-content ${s.trim()}`)
        .join(", ");
      return `${prefixed} {`;
    });
}

export default async function CityGuidePage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const file = path.join(GUIDES_DIR, `${slug}.html`);

  let html: string;
  try {
    html = await fs.readFile(file, "utf-8");
  } catch {
    notFound();
  }

  // Extract the <style> block from the head (the guide's own CSS).
  const styleMatch = html.match(/<style>([\s\S]*?)<\/style>/);
  const guideStyle = styleMatch ? scopeCss(styleMatch[1]) : "";

  // Extract the body content.
  const bodyMatch = html.match(/<body>([\s\S]*?)<\/body>/);
  let body = bodyMatch ? bodyMatch[1] : "";

  // Strip the standalone nav/footer/announcement — the site's SiteShell
  // provides these. Only strip the header (nav), footer, and announcement
  // bar — NOT the hero or any content sections.
  body = body
    .replace(/<div class="announcement">[\s\S]*?<\/div>/, "")
    .replace(/<header[\s\S]*?<\/header>/, "")
    .replace(/<footer[\s\S]*?<\/footer>/, "")
    .replace(/<nav class="nav">[\s\S]*?<\/nav>/, "");

  // Rewrite Wikimedia image URLs to local files when they exist.
  // The guide HTML hotlinks upload.wikimedia.org which rate-limits (429).
  // 400 cities have local copies in /guides/images/{slug}-hero.jpg.
  const heroLocal = path.join(GUIDES_DIR, "images", `${slug}-hero.jpg`);
  const spotLocal = path.join(GUIDES_DIR, "images", `${slug}-spot.jpg`);
  try {
    await fs.access(heroLocal);
    body = body.replace(
      /src="https:\/\/upload\.wikimedia\.org\/[^"]*"/,
      `src="/guides/images/${slug}-hero.jpg"`,
    );
  } catch {}
  try {
    await fs.access(spotLocal);
    body = body.replace(
      /src="https:\/\/upload\.wikimedia\.org\/[^"]*"/,
      `src="/guides/images/${slug}-spot.jpg"`,
    );
  } catch {}

  return (
    <main className="city-guide-wrap">
      <div className="city-guide-back">
        <Link href="/guides-stories">
          <ArrowLeft size={14} /> All city guides
        </Link>
      </div>

      {/* The guide's own CSS, scoped to .city-guide-content */}
      <style dangerouslySetInnerHTML={{ __html: guideStyle }} />

      <div
        className="city-guide-content"
        dangerouslySetInnerHTML={{ __html: body }}
      />

      <div className="city-guide-footer-link">
        <Link href="/guides-stories" className="text-link">
          Browse all city guides <ArrowRight size={15} />
        </Link>
      </div>
    </main>
  );
}
