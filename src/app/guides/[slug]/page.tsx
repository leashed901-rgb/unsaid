import { promises as fs } from "fs";
import path from "path";
import Link from "next/link";
import { ArrowRight, ArrowLeft } from "lucide-react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { CITY_GUIDE_SLUGS } from "@/lib/city-guide-slugs";

// /guides/[slug] — the 4,955 SEO city-guide pages, wrapped in the site's
// navigation and footer (via the root layout's SiteShell). The guide HTML
// is loaded in an iframe for complete CSS isolation — the guide's own
// styles can't conflict with the site's styles, and vice versa. This
// preserves the hand-built design exactly as authored.
//
// The external /guides/{slug} URLs are preserved for SEO authority.

const GUIDES_DIR = path.join(process.cwd(), "public", "guides");

export function generateStaticParams() {
  return CITY_GUIDE_SLUGS.map((slug) => ({ slug }));
}

// Allow on-demand rendering for any slug not pre-rendered at build time.
export const dynamicParams = true;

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

export default async function CityGuidePage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const file = path.join(GUIDES_DIR, `${slug}.html`);

  // Verify the file exists (for on-demand renders)
  try {
    await fs.access(file);
  } catch {
    notFound();
  }

  const city = slug.replace(/-/g, " ").replace(/\b\w/g, (c) => c.toUpperCase());

  return (
    <main className="city-guide-wrap">
      <div className="city-guide-back">
        <Link href="/guides-stories">
          <ArrowLeft size={14} /> All city guides
        </Link>
      </div>

      {/* The guide HTML loaded in an iframe for complete CSS isolation.
          The guide's own nav/footer/announcement render inside the iframe
          as designed — the site's SiteShell provides the outer nav/footer. */}
      <iframe
        src={`/guides/${slug}.html`}
        className="city-guide-iframe"
        title={`City guide: ${city}`}
        loading="lazy"
      />

      <div className="city-guide-footer-link">
        <Link href="/guides-stories" className="text-link">
          Browse all city guides <ArrowRight size={15} />
        </Link>
      </div>
    </main>
  );
}
