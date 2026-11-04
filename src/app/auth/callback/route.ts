import { NextResponse } from "next/server";
import type { User } from "@supabase/supabase-js";
import { createAuthClient } from "@/lib/supabase/server";
import { createServerClient } from "@/lib/supabase";
import { activateAdvertiser } from "@/lib/ads/advertiser";
import { gatePathFor } from "@/lib/twilio-verify";

/**
 * Handles the redirect back from Supabase email confirmation links.
 * Exchanges the `code` for a session, then sends the user to `next`.
 * If the user chose Advertiser at signup, this first arrival is where
 * their advertising privilege activates (signup stores the choice in
 * the auth user's metadata).
 */
export async function GET(request: Request) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get("code");
  const next = searchParams.get("next") ?? "/admin";
  const confirmAppEmail = searchParams.get("confirm_app_email") === "1";

  if (code) {
    const supabase = await createAuthClient();
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (!error) {
      let arrivedUser: User | null = null;
      try {
        const {
          data: { user },
        } = await supabase.auth.getUser();
        arrivedUser = user;
        if (user && user.user_metadata?.audience === "advertiser") {
          await activateAdvertiser(user);
        }
        // The tap on the store's own confirmation email lands here
        // with confirm_app_email=1: stamp the account confirmed.
        if (user && confirmAppEmail && !user.user_metadata?.email_app_confirmed_at) {
          const stamp = new Date().toISOString();
          const admin = createServerClient();
          await admin.auth.admin.updateUserById(user.id, {
            user_metadata: { ...(user.user_metadata ?? {}), email_app_confirmed_at: stamp },
          });
          arrivedUser = {
            ...user,
            user_metadata: { ...(user.user_metadata ?? {}), email_app_confirmed_at: stamp },
          } as User;
        }
      } catch {
        // non-fatal — activation can still happen from /account
      }
      // The chain, in order: app email confirmation, then Twilio
      // Verify — each diversion keeps the destination.
      if (arrivedUser) {
        const dest = gatePathFor(arrivedUser, next);
        if (dest !== next) {
          return NextResponse.redirect(`${origin}${dest}`);
        }
      }
      return NextResponse.redirect(`${origin}${next}`);
    }
  }

  // Something went wrong — send them to login with a hint.
  return NextResponse.redirect(`${origin}/login?error=confirm`);
}
