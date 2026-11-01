import { NextRequest, NextResponse } from "next/server";
import { createAuthClient } from "@/lib/supabase/server";
import { createServerClient } from "@/lib/supabase";
import { pgQuery } from "@/lib/pg";
import { getTenantId } from "@/lib/tenant";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// POST /api/advertise/onboard
// Creates the Supabase auth account + saves the advertiser profile from
// the 6-step onboarding flow. The session cookie is set on success so
// the client can redirect straight into /ads.
//
// Body: the full OnboardingData shape (email, password, brandName, website,
// businessType, billingCountry, objectives[], contextualCategories[],
// readerMindset, geography, brandSafetyExclusions, headline, storyHook,
// destinationUrl, brandMessage, budgetTier, flightType, paymentMethod)

type OnboardingPayload = {
  email: string;
  password: string;
  brandName: string;
  website: string;
  businessType: string;
  billingCountry: string;
  objectives: string[];
  contextualCategories: string[];
  readerMindset: string;
  geography: string;
  brandSafetyExclusions: string;
  headline: string;
  storyHook: string;
  destinationUrl: string;
  brandMessage: string;
  budgetTier: string;
  flightType: string;
  paymentMethod: string;
};

export async function POST(req: NextRequest) {
  let body: OnboardingPayload;
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }

  const email = String(body.email || "").trim();
  const password = String(body.password || "");

  if (!email || !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
    return NextResponse.json({ error: "A valid work email is required." }, { status: 400 });
  }
  if (password.length < 8) {
    return NextResponse.json({ error: "Password must be at least 8 characters." }, { status: 400 });
  }
  if (!String(body.brandName || "").trim()) {
    return NextResponse.json({ error: "Brand name is required." }, { status: 400 });
  }

  // 1. Create the Supabase auth account via the auth client (sets session cookie)
  const authClient = await createAuthClient();
  const { data: authData, error: authError } = await authClient.auth.signUp({
    email,
    password,
    options: {
      emailRedirectTo: `${process.env.NEXT_PUBLIC_SITE_URL || "https://unsaid-theta.vercel.app"}/auth/callback?next=${encodeURIComponent("/ads")}`,
      data: {
        brand_name: body.brandName,
        business_type: body.businessType,
        account_type: "advertiser",
      },
    },
  });

  if (authError) {
    return NextResponse.json({ error: authError.message }, { status: 400 });
  }

  const userId = authData.user?.id;
  if (!userId) {
    return NextResponse.json({ error: "Account creation failed — no user returned." }, { status: 500 });
  }

  // 2. Upsert the profiles row (display_name = brand name)
  try {
    const sb = createServerClient();
    await sb.from("profiles").upsert(
      {
        id: userId,
        email,
        display_name: body.brandName,
      },
      { onConflict: "id" },
    );
  } catch (err) {
    console.error("[onboard] profiles upsert failed:", err instanceof Error ? err.message : String(err));
  }

  // 3. Save the full advertiser onboarding profile (best-effort)
  try {
    const tenantId = getTenantId();
    await pgQuery(
      `INSERT INTO public.advertiser_profiles
         (user_id, tenant_id, email, brand_name, website, business_type, billing_country,
          objectives, contextual_categories, reader_mindset, geography,
          brand_safety_exclusions, headline, story_hook, destination_url, brand_message,
          budget_tier, flight_type, payment_method, status, created_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, 'pending_review', NOW())
       ON CONFLICT (user_id) DO UPDATE SET
         brand_name = EXCLUDED.brand_name,
         website = EXCLUDED.website,
         objectives = EXCLUDED.objectives,
         contextual_categories = EXCLUDED.contextual_categories,
         budget_tier = EXCLUDED.budget_tier,
         updated_at = NOW()`,
      [
        userId,
        tenantId,
        email,
        body.brandName,
        body.website,
        body.businessType,
        body.billingCountry,
        JSON.stringify(body.objectives),
        JSON.stringify(body.contextualCategories),
        body.readerMindset,
        body.geography,
        body.brandSafetyExclusions,
        body.headline,
        body.storyHook,
        body.destinationUrl,
        body.brandMessage,
        body.budgetTier,
        body.flightType,
        body.paymentMethod,
      ],
    );
  } catch (err) {
    // The advertiser_profiles table may not exist yet — the account is still
    // created and the user can enter the Ad Center. The profile data can be
    // backfilled from auth metadata.
    console.error("[onboard] advertiser_profiles insert failed:", err instanceof Error ? err.message : String(err));
  }

  // 4. If email confirmation is enabled, the session won't be set yet.
  //    Tell the client to show the "check your inbox" state.
  if (!authData.session) {
    return NextResponse.json({
      ok: true,
      requiresEmailConfirmation: true,
      message: "We sent a confirmation link to your email. Click it to activate your Ad Center account.",
    });
  }

  return NextResponse.json({ ok: true, redirect: "/ads" });
}
