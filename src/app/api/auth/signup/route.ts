import { NextRequest, NextResponse } from "next/server";
import { createAuthClient } from "@/lib/supabase/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// POST /api/auth/signup — create a customer account with email + password.
// Body: { email, password, name? }
// Uses Supabase Auth natively (no Prisma). On success a profiles row is
// created for the new user so /api/customers/me has something to read.
export async function POST(req: NextRequest) {
  try {
    const body = await req.json().catch(() => null);
    const email = String(body?.email || "").trim().toLowerCase();
    const password = String(body?.password || "");
    const name = String(body?.name || "").trim();

    if (!email || !password) {
      return NextResponse.json(
        { error: "Email and password are required." },
        { status: 400 }
      );
    }
    if (password.length < 8) {
      return NextResponse.json(
        { error: "Password must be at least 8 characters." },
        { status: 400 }
      );
    }

    const supabase = await createAuthClient();
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: name ? { full_name: name, display_name: name } : {},
      },
    });

    if (error) {
      return NextResponse.json({ error: error.message }, { status: 400 });
    }

    const user = data.user;
    if (user) {
      // Ensure a profiles row exists for the customer portal.
      await supabase.from("profiles").upsert(
        {
          id: user.id,
          display_name: name || email.split("@")[0],
        },
        { onConflict: "id" }
      );
    }

    return NextResponse.json({
      success: true,
      user: user
        ? { id: user.id, email: user.email, confirmed: !!user.email_confirmed_at }
        : null,
      // If email confirmation is on, the user must confirm before signing in.
      needsConfirmation: !data.session,
    });
  } catch (err: any) {
    console.error("[POST /api/auth/signup]", err);
    return NextResponse.json(
      { error: err?.message || "Signup failed." },
      { status: 500 }
    );
  }
}
