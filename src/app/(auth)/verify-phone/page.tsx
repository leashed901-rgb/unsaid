import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { AuthShell } from "../auth-shell";
import { createAuthClient } from "@/lib/supabase/server";
import { isPhoneVerified } from "@/lib/twilio-verify";
import { VerifyPhoneForm } from "./verify-form";

export const metadata: Metadata = {
  title: "Verify your phone — UnSaid",
  description: "One quick text-message check so we know this account is really yours.",
};
export const dynamic = "force-dynamic";

/**
 * Step 2 of sign-in (owner order, 2026-11-03 — Twilio Verify).
 * Every account verifies a real mobile once: after any sign-up or
 * sign-in the completion handlers divert unverified users here with
 * their destination in `next`; approval stamps the account and the
 * form sends the user on to that destination. Signed-out visitors
 * have nothing to stamp — they go sign in first, same chain.
 */
export default async function VerifyPhonePage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string }>;
}) {
  const params = await searchParams;
  const raw = params.next || "/account";
  const next = raw.startsWith("/") && !raw.startsWith("//") ? raw : "/account";

  const supabase = await createAuthClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) {
    redirect(`/login?next=${encodeURIComponent(next)}`);
  }
  if (isPhoneVerified(user)) {
    redirect(next);
  }

  return (
    <AuthShell
      eyebrow="One quick check"
      heading={
        <>
          Prove it&apos;s <em>really you.</em>
        </>
      }
      sub="A text message with a short code — it keeps bots and fake accounts out, and it protects your orders."
    >
      <VerifyPhoneForm next={next} />
    </AuthShell>
  );
}
