import type { Metadata } from "next";
import { AuthShell } from "@/app/(auth)/auth-shell";
import { OnboardingForm } from "./onboarding-form";

export const metadata: Metadata = {
  title: "Get started — Unsaid Ad Center",
  description:
    "Set up your Ad Center account and brand profile in a few steps.",
};

/**
 * /advertise/get-started — the 6-step progressive onboarding flow.
 *
 * The advertiser door: a multi-step wizard that collects brand profile,
 * objectives, audience, creative, budget, and compliance before creating
 * the account. Renders in the AuthShell (same design as /login and
 * /signup). On completion, the account is created and the user continues
 * into /ads.
 */
export default async function GetStartedPage() {
  return (
    <AuthShell
      eyebrow="Ad Center onboarding"
      heading={
        <>
          Make your brand part of <em>what matters.</em>
        </>
      }
      sub="A few steps to set up your brand profile, campaign objectives, and creative direction. You can save and come back anytime."
    >
      <OnboardingForm />
    </AuthShell>
  );
}
