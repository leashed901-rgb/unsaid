import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";

/**
 * POST /api/reviews — submit a product review.
 *
 * Reviews land in `public.product_reviews` with visible=false (pending
 * moderation). If the table hasn't been provisioned yet this returns an
 * honest 503 — never a fake success.
 */
export async function POST(req: NextRequest) {
  const body = await req.json().catch(() => ({}));
  const { productId, author, rating, title } = body as {
    productId?: unknown;
    author?: unknown;
    rating?: unknown;
    title?: unknown;
    body?: unknown;
  };
  const reviewBody = (body as { body?: unknown }).body;

  if (typeof productId !== "string" || !productId) {
    return NextResponse.json({ error: "Missing product." }, { status: 400 });
  }
  if (typeof author !== "string" || author.trim().length < 2) {
    return NextResponse.json(
      { error: "Please add your name (at least 2 characters)." },
      { status: 400 },
    );
  }
  if (typeof rating !== "number" || rating < 1 || rating > 5) {
    return NextResponse.json({ error: "Please choose a rating." }, { status: 400 });
  }
  if (typeof reviewBody !== "string" || reviewBody.trim().length < 10) {
    return NextResponse.json(
      { error: "Please write a few words (at least 10 characters)." },
      { status: 400 },
    );
  }

  const supabase = createServerClient();
  const { error } = await supabase.from("product_reviews").insert({
    product_id: productId,
    author_name: author.trim().slice(0, 80),
    rating,
    title: typeof title === "string" ? title.trim().slice(0, 100) : null,
    body: reviewBody.trim().slice(0, 1500),
    visible: false,
  });

  if (error) {
    return NextResponse.json(
      { error: "Reviews are not enabled yet. Please try again later." },
      { status: 503 },
    );
  }

  return NextResponse.json({ ok: true });
}
