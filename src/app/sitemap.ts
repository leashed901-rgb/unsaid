import type { MetadataRoute } from "next";
import { taxonomy, type TaxonomyNode } from "@/lib/taxonomy";
import { helpArticles, ourWorldArticles, relationships } from "@/lib/catalog";
import { createServerClient } from "@/lib/supabase";
import { productSlug } from "@/lib/product-slug";

// /sitemap.xml — the machine-readable map of the store, regenerated
// hourly. Static pages come from the app's own route data, shop pages
// from the real taxonomy, collections and products from the database
// (the same rows shoppers see). The human-readable version is /sitemap.

const BASE = (process.env.NEXT_PUBLIC_SITE_URL || "https://unsaidmemories.com").replace(/\/$/, "");

export const revalidate = 3600;

function taxonomyUrls(): MetadataRoute.Sitemap {
  const urls: MetadataRoute.Sitemap = [];
  const walk = (node: TaxonomyNode, prefix: string) => {
    const path = prefix ? `${prefix}/${node.slug}` : node.slug;
    urls.push({ url: `${BASE}/shop/${path}`, changeFrequency: "weekly", priority: 0.7 });
    for (const child of node.children) walk(child, path);
  };
  for (const dept of taxonomy) walk(dept, "");
  return urls;
}

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const now = new Date();
  const urls: MetadataRoute.Sitemap = [
    { url: `${BASE}/`, lastModified: now, changeFrequency: "daily", priority: 1 },
    { url: `${BASE}/shop`, lastModified: now, changeFrequency: "daily", priority: 0.9 },
    { url: `${BASE}/departments`, lastModified: now, changeFrequency: "weekly", priority: 0.6 },
    { url: `${BASE}/signature`, lastModified: now, changeFrequency: "weekly", priority: 0.6 },
    { url: `${BASE}/relationships`, lastModified: now, changeFrequency: "weekly", priority: 0.6 },
    { url: `${BASE}/our-world`, lastModified: now, changeFrequency: "weekly", priority: 0.5 },
    { url: `${BASE}/help`, lastModified: now, changeFrequency: "monthly", priority: 0.5 },
    { url: `${BASE}/sitemap`, lastModified: now, changeFrequency: "monthly", priority: 0.3 },
    { url: `${BASE}/cart`, lastModified: now, changeFrequency: "monthly", priority: 0.3 },
    { url: `${BASE}/account`, lastModified: now, changeFrequency: "monthly", priority: 0.3 },
    // The owner's footer pages (top-level routes).
    ...[
      "how-it-works", "gift-finder", "guides-stories", "kinnectai", "our-story",
      "corporate-gifting", "funeral-homes", "senior-living", "schools-hospitals",
      "wedding-planners", "shipping-returns", "size-guide", "track-order", "contact",
    ].map((slug) => ({
      url: `${BASE}/${slug}`,
      lastModified: now,
      changeFrequency: "monthly" as const,
      priority: 0.5,
    })),
  ];

  for (const r of relationships) {
    urls.push({ url: `${BASE}/relationships/${r.slug}`, changeFrequency: "weekly", priority: 0.6 });
  }
  for (const a of ourWorldArticles) {
    urls.push({ url: `${BASE}/our-world/${a.slug}`, changeFrequency: "monthly", priority: 0.5 });
  }
  for (const a of helpArticles) {
    urls.push({ url: `${BASE}/help/${a.slug}`, changeFrequency: "monthly", priority: 0.4 });
  }

  urls.push(...taxonomyUrls());

  const sb = createServerClient();

  const { data: collections } = await sb
    .from("collections")
    .select("slug")
    .order("name")
    .limit(200);
  for (const c of collections ?? []) {
    if (c.slug) urls.push({ url: `${BASE}/collections/${c.slug}`, changeFrequency: "weekly", priority: 0.7 });
  }

  // Every catalog product (the PDP table). Paged by 1,000 so the
  // whole catalog lands in the sitemap without one giant query.
  const PAGE = 1000;
  for (let from = 0; ; from += PAGE) {
    const { data: products, error } = await sb
      .from("supplier_catalog_products")
      .select("id, name, created_at")
      .order("id", { ascending: true })
      .range(from, from + PAGE - 1);
    if (error || !products?.length) break;
    for (const p of products) {
      urls.push({
        url: `${BASE}/product/${productSlug(String(p.name), String(p.id))}`,
        lastModified: p.created_at ? new Date(p.created_at) : now,
        changeFrequency: "weekly",
        priority: 0.5,
      });
    }
    if (products.length < PAGE) break;
  }

  return urls;
}
