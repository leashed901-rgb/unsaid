import { NextRequest, NextResponse } from "next/server";
import { createClient } from "@supabase/supabase-js";

// ─────────────────────────────────────────────────────────────
// Catalog Sync Route — fetches product images from supplier APIs
// (Printful, Gelato, Prodigi, Gooten) and updates Supabase.
//
// Usage:
//   GET  /api/admin/sync-catalog              → status report
//   POST /api/admin/sync-catalog?supplier=printful   → sync Printful
//   POST /api/admin/sync-catalog?supplier=gelato     → sync Gelato
//   POST /api/admin/sync-catalog?supplier=all        → sync all
// ─────────────────────────────────────────────────────────────

const SUPABASE_URL = process.env.SUPABASE_URL!;
const SUPABASE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY!;

const SUPPLIER_IDS: Record<string, string> = {
  printful: "52c95a9d-f383-4c5b-bb64-03437c57ce36",
  gelato: "abf6eac3-782e-4f24-96fe-a39b4d04abec",
  prodigi: "84f205e1-ddb4-4dea-9929-6603d49a26e6",
  gooten: "6d4f701e-d122-4687-aa65-c374766ef45c",
};

function getSupabase() {
  return createClient(SUPABASE_URL, SUPABASE_KEY, { auth: { persistSession: false } });
}

async function syncPrintful(): Promise<{ synced: number; failed: number }> {
  const supabase = getSupabase();
  const printfulKey = process.env.PRINTFUL_API_KEY;
  if (!printfulKey) return { synced: 0, failed: 0 };
  const { data: products } = await supabase
    .from("supplier_catalog_products")
    .select("id,external_id,name")
    .eq("supplier_id", SUPPLIER_IDS.printful)
    .is("image_url", null)
    .limit(100);
  if (!products?.length) return { synced: 0, failed: 0 };
  let synced = 0, failed = 0;
  for (const product of products) {
    try {
      const res = await fetch(`https://api.printful.com/v2/products/${product.external_id}`, {
        headers: { Authorization: `Bearer ${printfulKey}` },
        signal: AbortSignal.timeout(15000),
      });
      if (!res.ok) { failed++; continue; }
      const json = await res.json();
      const p = json.data || json;
      const imageUrl = p.image_url || p.thumbnail || p.images?.[0] || null;
      await supabase.from("supplier_catalog_products")
        .update({ image_url: imageUrl, images: p.images || (imageUrl ? [imageUrl] : []), variant_count: p.variants?.length || null })
        .eq("id", product.id);
      synced++;
    } catch { failed++; }
  }
  return { synced, failed };
}

async function syncGelato(): Promise<{ synced: number; failed: number }> {
  const supabase = getSupabase();
  const gelatoKey = process.env.GELATO_API_KEY;
  if (!gelatoKey) return { synced: 0, failed: 0 };
  const { data: products } = await supabase
    .from("supplier_catalog_products")
    .select("id,external_id,name")
    .eq("supplier_id", SUPPLIER_IDS.gelato)
    .is("image_url", null)
    .limit(100);
  if (!products?.length) return { synced: 0, failed: 0 };
  let synced = 0, failed = 0;
  for (const product of products) {
    try {
      const productRef = product.external_id.replace(/^gelato:/, "");
      const res = await fetch(`https://api.gelato.com/v2/products/${encodeURIComponent(productRef)}`, {
        headers: { apikey: gelatoKey },
        signal: AbortSignal.timeout(15000),
      });
      if (!res.ok) { failed++; continue; }
      const json = await res.json();
      const p = json.data || json;
      const imageUrl = p.image_url || p.imageUrl || p.images?.[0]?.url || null;
      const images = p.images?.map((img: any) => img.url || img).filter(Boolean) || [];
      await supabase.from("supplier_catalog_products")
        .update({ image_url: imageUrl, images })
        .eq("id", product.id);
      synced++;
    } catch { failed++; }
  }
  return { synced, failed };
}

async function syncProdigi(): Promise<{ synced: number; failed: number }> {
  const supabase = getSupabase();
  const prodigiKey = process.env.PRODIGI_API_KEY;
  if (!prodigiKey) return { synced: 0, failed: 0 };
  const { data: products } = await supabase
    .from("supplier_catalog_products")
    .select("id,external_id,name")
    .eq("supplier_id", SUPPLIER_IDS.prodigi)
    .is("image_url", null)
    .limit(100);
  if (!products?.length) return { synced: 0, failed: 0 };
  let synced = 0, failed = 0;
  for (const product of products) {
    try {
      const res = await fetch(`https://api.prodigi.com/v4.0/Products/${encodeURIComponent(product.external_id)}`, {
        headers: { "X-API-Key": prodigiKey },
        signal: AbortSignal.timeout(15000),
      });
      if (!res.ok) { failed++; continue; }
      const json = await res.json();
      const p = json.data || json;
      const imageUrl = p.imageUrl || p.image_url || p.images?.[0]?.url || null;
      await supabase.from("supplier_catalog_products")
        .update({ image_url: imageUrl })
        .eq("id", product.id);
      synced++;
    } catch { failed++; }
  }
  return { synced, failed };
}

async function syncGooten(): Promise<{ synced: number; failed: number }> {
  const supabase = getSupabase();
  const recipeId = process.env.GOOTEN_RECIPE_ID;
  if (!recipeId) return { synced: 0, failed: 0 };
  const { data: products } = await supabase
    .from("supplier_catalog_products")
    .select("id,external_id,name")
    .eq("supplier_id", SUPPLIER_IDS.gooten)
    .is("image_url", null)
    .limit(100);
  if (!products?.length) return { synced: 0, failed: 0 };
  let synced = 0, failed = 0;
  for (const product of products) {
    try {
      const res = await fetch(`https://api.gooten.com/v1/products/${encodeURIComponent(product.external_id)}?recipeId=${recipeId}`, {
        signal: AbortSignal.timeout(15000),
      });
      if (!res.ok) { failed++; continue; }
      const json = await res.json();
      const p = json.data || json.Product || json;
      const imageUrl = p.imageUrl || p.ImageUrl || p.Images?.[0] || null;
      await supabase.from("supplier_catalog_products")
        .update({ image_url: imageUrl })
        .eq("id", product.id);
      synced++;
    } catch { failed++; }
  }
  return { synced, failed };
}

export async function GET() {
  const supabase = getSupabase();
  const { count: withImages } = await supabase.from("supplier_catalog_products").select("*", { count: "exact", head: true }).not("image_url", "is", null);
  const { count: withoutImages } = await supabase.from("supplier_catalog_products").select("*", { count: "exact", head: true }).is("image_url", null);
  return NextResponse.json({
    products: { withImages: withImages || 0, withoutImages: withoutImages || 0, total: (withImages || 0) + (withoutImages || 0) },
    keys: { printful: !!process.env.PRINTFUL_API_KEY, gelato: !!process.env.GELATO_API_KEY, prodigi: !!process.env.PRODIGI_API_KEY, gooten: !!process.env.GOOTEN_RECIPE_ID },
    usage: "POST /api/admin/sync-catalog?supplier=printful|gelato|prodigi|gooten|all",
  });
}

export async function POST(request: NextRequest) {
  const supplier = request.nextUrl.searchParams.get("supplier") || "all";
  const results: Record<string, { synced: number; failed: number }> = {};
  if (supplier === "all" || supplier === "printful") results.printful = await syncPrintful();
  if (supplier === "all" || supplier === "gelato") results.gelato = await syncGelato();
  if (supplier === "all" || supplier === "prodigi") results.prodigi = await syncProdigi();
  if (supplier === "all" || supplier === "gooten") results.gooten = await syncGooten();
  const totalSynced = Object.values(results).reduce((s, r) => s + r.synced, 0);
  const totalFailed = Object.values(results).reduce((s, r) => s + r.failed, 0);
  return NextResponse.json({ supplier, results, totalSynced, totalFailed, message: `Synced ${totalSynced} (${totalFailed} failed). Run again for next batch.` });
}
