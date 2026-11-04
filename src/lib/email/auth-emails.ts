import type { SupabaseClient, User } from "@supabase/supabase-js";
import { sendEmail } from "@/lib/email";
import { renderHostedEmail } from "@/lib/email/hosted-render";
import { toResendVariables } from "@/lib/email/resend-templates";
import { SITE_URL } from "@/lib/site-url";

/**
 * The store's own signup confirmation email (owner order, 2026-11-04).
 *
 * A Google sign-up creates the account with the address already
 * confirmed at Supabase's level (Google proved it), but the house
 * chain has its own step: the signup_confirmation design goes out with
 * a real magic confirm link, and the account is not fully through the
 * chain until the tap lands. The link is a Supabase magic link whose
 * redirect brings the user back through /auth/callback — which stamps
 * email_app_confirmed_at — and on to their destination (the phone step
 * is next in the chain). Fire-and-forget by contract: a mail failure
 * never breaks the sign-in that triggered it.
 */
export async function sendSignupConfirmationEmail(
  admin: SupabaseClient,
  user: User,
  next: string
): Promise<boolean> {
  try {
    const email = user.email;
    if (!email) return false;
    const redirectTo =
      `${SITE_URL}/auth/callback?next=${encodeURIComponent(next)}&confirm_app_email=1`;
    const { data: link, error } = await admin.auth.admin.generateLink({
      type: "magiclink",
      email,
      options: { redirectTo },
    });
    const confirmUrl = (link as { properties?: { action_link?: string } } | null)
      ?.properties?.action_link;
    if (error || !confirmUrl) {
      console.error("[auth-emails] generateLink failed", error?.message ?? "no action link");
      return false;
    }
    const meta = (user.user_metadata ?? {}) as Record<string, unknown>;
    const displayName =
      (typeof meta.display_name === "string" && meta.display_name) ||
      (typeof meta.full_name === "string" && meta.full_name) ||
      "";
    const firstName = displayName.split(/\s+/)[0] || email.split("@")[0];
    const vars = toResendVariables({ firstName, confirmUrl });
    await sendEmail({
      to: email,
      template: "signup_confirmation",
      subject: "Confirm your UnSaid Memories account",
      html: renderHostedEmail("signup_confirmation", vars) || "",
      variables: vars,
    });
    await admin.auth.admin.updateUserById(user.id, {
      user_metadata: {
        ...meta,
        app_email_confirmation_sent_at: new Date().toISOString(),
      },
    });
    return true;
  } catch (e) {
    console.error("[auth-emails] signup confirmation send failed", e);
    return false;
  }
}
