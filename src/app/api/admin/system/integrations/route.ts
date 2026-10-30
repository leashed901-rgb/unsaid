/**
 * /api/admin/system/integrations — Integrations settings data.
 * GET   — provider configuration status: for each integration, which
 *         env keys are present (names + booleans only — values are
 *         never returned), the matching suppliers-table row when one
 *         exists, and integration_secrets rows (metadata only).
 * PATCH — update a supplier row: { id, ordering_status?, api_base_url? }.
 */
import { NextRequest, NextResponse } from "next/server";
import { requireAdminApi, requireModuleApi } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export const PROVIDERS: Array<{
  key: string;
  name: string;
  kind: string;
  env: string[];
  supplierSlug?: string;
  note: string;
}> = [
  { key: "stripe", name: "Stripe", kind: "Payments", env: ["STRIPE_SECRET_KEY", "STRIPE_PUBLISHABLE_KEY", "STRIPE_WEBHOOK_SECRET"], note: "Checkout, payments, refunds. Webhook secret must be set or signature verification falls back to unauthenticated parsing." },
  { key: "resend", name: "Resend", kind: "Email", env: ["RESEND_API_KEY"], note: "Transactional email (order confirmations, invites, support)." },
  { key: "printful", name: "Printful", kind: "Print on demand", env: ["PRINTFUL_API_KEY"], supplierSlug: "printful", note: "Catalog, mockups, order fulfillment." },
  { key: "gelato", name: "Gelato", kind: "Print on demand", env: ["GELATO_API_KEY"], supplierSlug: "gelato", note: "Catalog and order fulfillment." },
  { key: "prodigi", name: "Prodigi", kind: "Print on demand", env: ["PRODIGI_API_KEY"], supplierSlug: "prodigi", note: "Wall art and print fulfillment." },
  { key: "gooten", name: "Gooten", kind: "Print on demand", env: ["GOOTEN_RECIPE_ID", "GOOTEN_PARTNER_BILLING_KEY"], supplierSlug: "gooten", note: "Catalog and order fulfillment." },
  { key: "teemill", name: "Teemill", kind: "Print on demand", env: ["TEEMILL_PUBLIC_SAFE_KEY"], supplierSlug: "teemill", note: "Apparel fulfillment." },
  { key: "spreadconnect", name: "SpreadConnect", kind: "Print on demand", env: ["SPREADCONNECT_API_KEY"], supplierSlug: "spreadconnect", note: "Apparel and merchandise fulfillment." },
  { key: "algolia", name: "Algolia", kind: "Search", env: ["ALGOLIA_APP_ID", "ALGOLIA_SEARCH_API_KEY", "ALGOLIA_WRITE_API_KEY"], note: "Catalog search index." },
  { key: "pollinations", name: "Pollinations", kind: "AI imagery", env: ["POLLINATIONS_API_KEY"], note: "Design-studio inspiration imagery. Server-side key only — never exposed to the browser." },
];

export async function GET() {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const mod = await requireModuleApi("administration", "read");
  if (mod) return mod;
  try {
    const db = createServerClient();
    const { data: suppliers } = await db
      .from("suppliers")
      .select("id, name, slug, kind, catalog_source, api_base_url, ordering_status, created_at")
      .order("name");
    const bySlug = new Map((suppliers ?? []).map((s) => [String(s.slug ?? "").toLowerCase(), s]));

    let secrets: Array<Record<string, unknown>> = [];
    try {
      const { data } = await db.from("integration_secrets").select("*").limit(50);
      secrets = (data ?? []).map((row) => {
        const safe: Record<string, unknown> = {};
        for (const [k, v] of Object.entries(row as Record<string, unknown>)) {
          if (/secret|key|token|value/i.test(k) && typeof v === "string" && v.length > 0) safe[k] = "••••••••";
          else safe[k] = v;
        }
        return safe;
      });
    } catch { /* table optional */ }

    return NextResponse.json({
      providers: PROVIDERS.map((p) => ({
        ...p,
        envStatus: p.env.map((name) => ({ name, present: Boolean(process.env[name]?.trim()) })),
        configured: p.env.every((name) => Boolean(process.env[name]?.trim())),
        supplier: p.supplierSlug ? bySlug.get(p.supplierSlug) ?? null : null,
      })),
      suppliers: suppliers ?? [],
      secrets,
    });
  } catch (e) {
    return NextResponse.json({ error: e instanceof Error ? e.message : "Read failed" }, { status: 500 });
  }
}

export async function PATCH(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const mod = await requireModuleApi("administration", "write");
  if (mod) return mod;
  try {
    const body = await req.json();
    const id = String(body.id || "");
    if (!id) return NextResponse.json({ error: "Supplier id is required." }, { status: 400 });
    const patch: Record<string, unknown> = {};
    if (typeof body.ordering_status === "string") patch.ordering_status = body.ordering_status;
    if (typeof body.api_base_url === "string") patch.api_base_url = body.api_base_url.trim() || null;
    if (Object.keys(patch).length === 0) return NextResponse.json({ error: "Nothing to update." }, { status: 400 });
    const db = createServerClient();
    const { error } = await db.from("suppliers").update(patch).eq("id", id);
    if (error) return NextResponse.json({ error: error.message }, { status: 500 });
    return NextResponse.json({ ok: true, tenant: getTenantId() });
  } catch (e) {
    return NextResponse.json({ error: e instanceof Error ? e.message : "Update failed" }, { status: 500 });
  }
}
