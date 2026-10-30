import { NextRequest, NextResponse } from "next/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export const maxDuration = 60;

/**
 * POST /api/admin/ensure-indexes — idempotent provisioning of the catalog's
 * hot-path indexes over the Supabase pooler (the same DDL-via-pooler
 * technique as /api/product-questions' table self-provision).
 *
 * WHY THIS EXISTS: a single `.eq('supplier_catalog_product_id', id)` count on
 * the 177k-row supplier_catalog_variants table measured 8.9s — a full table
 * scan on every PDP render, repeated per leg (variants → fallback batch →
 * recommendations enrichment → picks enrichment), which is what turned the
 * product page into a multi-minute load. One btree on the FK column makes
 * every one of those queries an index probe.
 *
 * CONNECTION DISCOVERY: the configured DATABASE_URL uses a stale pooler
 * hostname format (`aws-0-useast-1.pooler.supabase.com` — unresolvable from
 * Vercel; Supabase's current naming is `us-east-1` with dashes). Rather
 * than guessing once, the endpoint walks a candidate list in order and uses
 * the FIRST one that completes a `SELECT 1`:
 *   1. DATABASE_URL as configured
 *   2-4. the pooler with corrected region naming (aws-0 / aws-1 shards,
 *      session port 5432)
 *   5. the corrected pooler on the transaction port 6543
 *   6. DIRECT_URL (db.<ref>.supabase.co — IPv6-only, so it is expected to
 *      fail from Vercel's IPv4-only egress; it is the last resort)
 *
 * Guarded: the caller must present the Supabase service-role key as a Bearer
 * token. Unknown callers get 401 — the statements are idempotent, but DDL is
 * not a public surface.
 *
 * Every statement is CREATE INDEX IF NOT EXISTS — calling this on an already
 * indexed database is a no-op (best case: a few catalog lookups per statement).
 */
const INDEX_STATEMENTS: { name: string; sql: string; why: string }[] = [
  {
    name: "idx_sc_variants_product_id",
    sql: "CREATE INDEX IF NOT EXISTS idx_sc_variants_product_id ON public.supplier_catalog_variants (supplier_catalog_product_id)",
    why: "PDP variants + grid pricing batch (.in) + rail enrichment — the 8.9s full-scan offender",
  },
  {
    name: "idx_sc_products_category_id",
    sql: "CREATE INDEX IF NOT EXISTS idx_sc_products_category_id ON public.supplier_catalog_products (category_id)",
    why: "department/category pages and PDP same-category recommendations",
  },
  {
    name: "idx_sc_products_image_url",
    sql: "CREATE INDEX IF NOT EXISTS idx_sc_products_image_url ON public.supplier_catalog_products (image_url DESC NULLS LAST)",
    why: "shop grid ORDER BY image_url — index scan instead of scan+sort",
  },
  {
    name: "idx_product_reviews_product_id",
    sql: "CREATE INDEX IF NOT EXISTS idx_product_reviews_product_id ON public.product_reviews (product_id)",
    why: "PDP published-reviews query",
  },
];

/** Redact the password before reporting which connection string won. */
function redact(urlStr: string): string {
  try {
    const u = new URL(urlStr);
    u.password = "***";
    return u.toString();
  } catch {
    return "<unparseable>";
  }
}

/** The candidate connection strings, most-trusted first. */
function connectionCandidates(): { label: string; url: string }[] {
  const out: { label: string; url: string }[] = [];
  const dbUrl = process.env.DATABASE_URL;
  const directUrl = process.env.DIRECT_URL;

  if (dbUrl) {
    out.push({ label: "DATABASE_URL (as configured)", url: dbUrl });

    // Corrected pooler naming: `useast-1` → `us-east-1` (Supabase's current
    // format), on both account shards, session port 5432.
    try {
      const u = new URL(dbUrl);
      const region = u.hostname.replace(/^aws-\d+-/, "").replace("useast-1", "us-east-1");
      if (region && region !== u.hostname) {
        for (const shard of ["aws-0", "aws-1"]) {
          const v = new URL(dbUrl);
          v.hostname = `${shard}-${region}.pooler.supabase.com`;
          v.port = "5432";
          out.push({ label: `pooler ${shard}-${region}:5432 (session)`, url: v.toString() });
        }
        // Transaction-mode port on the primary shard as a later fallback.
        const t = new URL(dbUrl);
        t.hostname = `aws-0-${region}.pooler.supabase.com`;
        t.port = "6543";
        out.push({ label: `pooler aws-0-${region}:6543 (transaction)`, url: t.toString() });
      }
    } catch {
      // DATABASE_URL unparseable — skip the derived variants.
    }
  }

  if (directUrl) out.push({ label: "DIRECT_URL (db host)", url: directUrl });
  return out;
}

type PgPool = import("pg").Pool;

async function tryConnect(
  pgModule: typeof import("pg"),
  url: string,
): Promise<PgPool | null> {
  const pool = new pgModule.default.Pool({
    connectionString: url,
    ssl: { rejectUnauthorized: false },
    max: 1,
    connectionTimeoutMillis: 5000,
  });
  try {
    const client = await pool.connect();
    client.release();
    return pool;
  } catch {
    await pool.end().catch(() => {});
    return null;
  }
}

export async function POST(req: NextRequest) {
  const auth = req.headers.get("authorization") ?? "";
  const expected = `Bearer ${process.env.SUPABASE_SERVICE_ROLE_KEY ?? ""}`;
  if (!process.env.SUPABASE_SERVICE_ROLE_KEY || auth !== expected) {
    return NextResponse.json({ error: "Unauthorized." }, { status: 401 });
  }

  const candidates = connectionCandidates();
  if (!candidates.length) {
    return NextResponse.json(
      { error: "No database connection strings are configured in this environment." },
      { status: 503 },
    );
  }

  const attempts: { label: string; ok: boolean }[] = [];
  let pool: PgPool | null = null;
  let usedLabel = "";
  try {
    const { default: pg } = await import("pg");
    for (const c of candidates) {
      const p = await tryConnect(pg, c.url);
      attempts.push({ label: c.label, ok: !!p });
      if (p) {
        pool = p;
        usedLabel = c.label;
        break;
      }
    }
  } catch (err) {
    const detail = err instanceof Error ? err.message : String(err);
    console.error("[ensure-indexes] pg import failed:", detail);
    return NextResponse.json(
      { error: "pg driver unavailable.", pgError: detail, attempts },
      { status: 500 },
    );
  }

  if (!pool) {
    return NextResponse.json(
      { error: "No candidate database connection was reachable.", attempts },
      { status: 503 },
    );
  }

  const results: { name: string; ok: boolean; detail: string }[] = [];
  try {
    for (const item of INDEX_STATEMENTS) {
      try {
        await pool.query(item.sql);
        results.push({ name: item.name, ok: true, detail: "present" });
      } catch (err) {
        const detail = err instanceof Error ? err.message : String(err);
        console.error(`[ensure-indexes] ${item.name} failed:`, detail);
        results.push({ name: item.name, ok: false, detail });
      }
    }
  } finally {
    await pool.end().catch(() => {});
  }

  const allOk = results.every((r) => r.ok);
  return NextResponse.json(
    { ok: allOk, connection: usedLabel, attempts, results },
    { status: allOk ? 200 : 500 },
  );
}

/** GET — a harmless status probe so the endpoint is introspectable. */
export async function GET() {
  return NextResponse.json({
    endpoint: "ensure-indexes",
    method: "POST (service-role bearer required)",
    indexes: INDEX_STATEMENTS.map((i) => ({ name: i.name, why: i.why })),
  });
}
