import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { productSlug } from "@/lib/product-slug";

// GET /api/search?q=...
// Searches products by name, brand, and SKU (external_id).
// Tries Algolia first (if the index is populated), falls back to a Supabase
// ILIKE search so search works immediately even before the Algolia sync.
// Returns hits with a ready-to-use product slug for /product/[slug] links.

const ALGOLIA_APP_ID = process.env.ALGOLIA_APP_ID;
// Prefer the write key for server-side search — the search key in .env is
// invalid (403). This is safe: the route is server-side only, the key never
// reaches the browser. Falls back to the search key if that's all that's set.
const ALGOLIA_SEARCH_KEY = process.env.ALGOLIA_WRITE_API_KEY || process.env.ALGOLIA_SEARCH_API_KEY;
const INDEX = process.env.ALGOLIA_PRODUCTS_INDEX || "unsaid_products";

type SearchHit = {
  id: string;
  name: string;
  brand: string | null;
  image: string | null;
  sku: string | null;
  slug: string;
};

export async function GET(req: NextRequest) {
  const q = (req.nextUrl.searchParams.get("q") || "").trim();
  if (!q || q.length < 2) {
    return NextResponse.json({ hits: [], source: "short-query" });
  }

  // ── Algolia fast path ──────────────────────────────────────
  if (ALGOLIA_APP_ID && ALGOLIA_SEARCH_KEY) {
    try {
      const res = await fetch(
        `https://${ALGOLIA_APP_ID}-dsn.algolia.net/1/indexes/${INDEX}/query`,
        {
          method: "POST",
          headers: {
            "X-Algolia-Application-Id": ALGOLIA_APP_ID,
            "X-Algolia-API-Key": ALGOLIA_SEARCH_KEY,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            params: `query=${encodeURIComponent(q)}&hitsPerPage=24`,
          }),
          signal: AbortSignal.timeout(3500),
        },
      );
      if (res.ok) {
        const data = await res.json();
        const hits: SearchHit[] = (data.hits || []).map((h: any) => ({
          id: String(h.objectID || h.id),
          name: String(h.name || ""),
          brand: h.brand_name || null,
          image: h.image_url || null,
          sku: h.sku || h.external_id || null,
          slug: productSlug(String(h.name || h.objectID), String(h.objectID || h.id)),
        }));
        return NextResponse.json({ hits, source: "algolia" });
      }
    } catch {
      // fall through to Supabase
    }
  }

  // ── Supabase fallback (works immediately, no index needed) ──
  try {
    const supabase = createServerClient();
    const { data, error } = await supabase
      .from("supplier_catalog_products")
      .select("id, name, brand_name, image_url, external_id")
      .eq("is_hidden", false)
      .or(
        `name.ilike.%${q}%,brand_name.ilike.%${q}%,external_id.ilike.%${q}%`,
      )
      .order("name", { ascending: true })
      .limit(24);

    if (error || !data) {
      return NextResponse.json({ hits: [], source: "supabase-error" });
    }
    const hits: SearchHit[] = data.map((p) => ({
      id: String(p.id),
      name: String(p.name),
      brand: p.brand_name || null,
      image: p.image_url || null,
      sku: p.external_id || null,
      slug: productSlug(String(p.name), String(p.id)),
    }));
    return NextResponse.json({ hits, source: "supabase" });
  } catch {
    return NextResponse.json({ hits: [], source: "error" });
  }
}
