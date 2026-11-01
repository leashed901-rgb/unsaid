import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { createAuthClient } from "@/lib/supabase/server";
import { AuthShell } from "@/app/(auth)/auth-shell";
import { AdvertiseForm } from "./advertise-form";

export const metadata: Metadata = {
  title: "Advertise with us — UnSaid",
  description:
    "Sign in to the UnSaid Ad Center — the place where advertisers run ads on the UnSaid store.",
};

/**
 * The advertiser door (owner order 2026-10-30): NOT a public marketing
 * page. Signed-out visitors get the Ad Center sign-in, in the same
 * AuthShell pattern as /login; a signed-in user continues straight
 * into the advertising portal at /ads. The portal interior itself
 * lands with the Ad Center transplant checkpoint — this route is
 * the door and the wiring.
 */
export default async function AdvertisePage() {
  const supabase = await createAuthClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (user) {
    redirect("/ads");
  }

  return (
    <AuthShell
      eyebrow="The Ad Center"
      heading={
        <>
          Your message, <em>felt</em> by the right people.
        </>
      }
      sub="The Ad Center is where businesses run ads across the UnSaid store — this is the door in."
    >
      <AdvertiseForm />
    </AuthShell>
  );
}
