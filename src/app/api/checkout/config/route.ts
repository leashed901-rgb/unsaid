import { NextResponse } from "next/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// GET /api/checkout/config — public Stripe publishable key for Stripe.js.
// Publishable keys are designed to be public; the secret key never leaves
// the server. The key lives in env as STRIPE_PUBLISHABLE_KEY (not
// NEXT_PUBLIC_-prefixed in this project), so the client fetches it here.
export async function GET() {
  const key =
    process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY ||
    process.env.STRIPE_PUBLISHABLE_KEY;
  if (!key) {
    return NextResponse.json({ error: "Stripe publishable key not configured" }, { status: 500 });
  }
  return NextResponse.json({ publishable_key: key });
}
