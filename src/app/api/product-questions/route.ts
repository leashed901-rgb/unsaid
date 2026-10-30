import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { getReachablePgPool } from "@/lib/pg-ctor";

export const runtime = "nodejs";

/**
 * POST /api/product-questions — a question or comment from the product
 * page's "Questions & conversation" composer.
 *
 * Storage: the `product_questions` table (author, body, moderation flag).
 * If the table hasn't been provisioned yet, the route attempts a one-time
 * best-effort CREATE TABLE over the pooled DATABASE_URL (works wherever the
 * Supabase pooler is reachable — production). If storage is unavailable
 * outright (e.g. sandbox egress), it returns an honest 503 — never a fake
 * success.
 */
const CREATE_TABLE_SQL = `
  CREATE TABLE IF NOT EXISTS public.product_questions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id uuid NOT NULL,
    product_name text,
    author_name text NOT NULL DEFAULT 'Guest',
    body text NOT NULL,
    answer text,
    answered_at timestamptz,
    visible boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now()
  );
`;

async function ensureTable(): Promise<boolean> {
  // Connection discovery (lib/pg-ctor): the configured DATABASE_URL host is
  // stale, so the corrected pooler candidates are tried in order.
  let reachable;
  try {
    reachable = await getReachablePgPool();
  } catch {
    return false;
  }
  if (!reachable.pool) return false;
  try {
    await reachable.pool.query(CREATE_TABLE_SQL);
    return true;
  } catch {
    return false;
  } finally {
    await reachable.pool.end().catch(() => {});
  }
}

export async function POST(req: NextRequest) {
  const body = await req.json().catch(() => ({}));
  const { productId, productName, author, body: text } = body as {
    productId?: unknown;
    productName?: unknown;
    author?: unknown;
    body?: unknown;
  };

  if (typeof productId !== "string" || !productId) {
    return NextResponse.json({ error: "Missing product." }, { status: 400 });
  }
  if (typeof text !== "string" || text.trim().length < 3) {
    return NextResponse.json(
      { error: "Write a question or comment first." },
      { status: 400 },
    );
  }

  const supabase = createServerClient();
  const row = {
    product_id: productId,
    product_name:
      typeof productName === "string" ? productName.slice(0, 200) : null,
    author_name:
      typeof author === "string" && author.trim()
        ? author.trim().slice(0, 80)
        : "Guest",
    body: text.trim().slice(0, 500),
  };

  let { error } = await supabase.from("product_questions").insert(row);

  // First-ever question on a fresh database: provision the table once and
  // retry the insert.
  if (error && (error as any).code === "42P01") {
    const created = await ensureTable();
    if (created) {
      const retry = await supabase.from("product_questions").insert(row);
      error = retry.error;
    }
  }

  if (error) {
    console.error("[POST /api/product-questions]", error);
    return NextResponse.json(
      {
        error:
          "Question delivery is being switched on — please try again in a moment.",
      },
      { status: 503 },
    );
  }

  return NextResponse.json({
    ok: true,
    message: "Sent — we'll reply by email, and answers appear here once published.",
  });
}
