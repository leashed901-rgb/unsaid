import { NextResponse } from "next/server";
import { getIntegrationKey } from "@/lib/integrations/keys";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// GET /api/checkout/config — public Stripe publishable key for Stripe.js.
// Publishable keys are designed to be public; the secret key never leaves
// the server. Resolution is Connections & Keys first (a key saved there
// wins) with the environment as fallback, so the Connections page tells
// the truth for the key the storefront actually renders with.
export async function GET() {
  const key =
    (await getIntegrationKey("STRIPE_PUBLISHABLE_KEY")) ||
    process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY;
  if (!key) {
    return NextResponse.json({ error: "Stripe publishable key not configured" }, { status: 500 });
  }
  return NextResponse.json({ publishable_key: key });
}
