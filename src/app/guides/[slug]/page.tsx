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
// strips those and renders just the content + the guide's own <style> block
// inside a scoped container so the guide's design is preserved without
// conflicting with the site's CSS.
//
// The external /guides/{slug} URLs are preserved (these are the authority
// pages indexed by Google). The next.config.ts rewrites must be removed
// in favor of this route so the guides render inside the app shell.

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

export const dynamicParams = false;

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
  const guideStyle = styleMatch ? styleMatch[1] : "";

  // Extract the body content.
  const bodyMatch = html.match(/<body>([\s\S]*?)<\/body>/);
  let body = bodyMatch ? bodyMatch[1] : "";

  // Strip the standalone nav/footer/announcement — the site's SiteShell
  // provides these. Remove the announcement bar, the <header> (nav), and
  // the <footer> and everything after it.
  body = body
    .replace(/<div class="announcement">[\s\S]*?<\/div>/, "")
    .replace(/<header[\s\S]*?<\/header>/, "")
    .replace(/<footer[\s\S]*?<\/footer>/, "")
    .replace(/<nav class="nav">[\s\S]*?<\/nav>/, "");

  return (
    <main className="city-guide-wrap">
      <div className="city-guide-back">
        <Link href="/guides-stories">
          <ArrowLeft size={14} /> All city guides
        </Link>
      </div>

      {/* The guide's own CSS, scoped inside .city-guide-content */}
      <style dangerouslySetInnerHTML={{ __html: `.city-guide-content{${guideStyle}}` }} />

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
