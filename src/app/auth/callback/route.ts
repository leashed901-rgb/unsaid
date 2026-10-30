import { NextResponse } from "next/server";
import { createAuthClient } from "@/lib/supabase/server";

/**
 * Handles the redirect back from Supabase email confirmation links.
 * Exchanges the `code` for a session, then sends the user to `next`.
 */
export async function GET(request: Request) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get("code");
  const next = searchParams.get("next") ?? "/admin";

  if (code) {
    const supabase = await createAuthClient();
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (!error) {
      return NextResponse.redirect(`${origin}${next}`);
    }
  }

  // Something went wrong — send them to login with a hint.
  return NextResponse.redirect(`${origin}/login?error=confirm`);
}
