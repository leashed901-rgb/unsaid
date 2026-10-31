import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { createAuthClient } from "@/lib/supabase/server";
import { signOut } from "../(auth)/actions";
import { AccountClient } from "./account-client";

export const metadata: Metadata = {
  title: "Your account — UnSaid",
  description: "Your profile, addresses, and order history.",
};
export const dynamic = "force-dynamic";

export default async function AccountPage() {
  const supabase = await createAuthClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) {
    redirect("/login?next=/account");
  }

  return (
    <main className="section" style={{ paddingTop: 48, paddingBottom: 80 }}>
      <div className="section-heading compact">
        <div>
          <span className="eyebrow">Your account</span>
          <h2>
            Everything, <em>in one place.</em>
          </h2>
        </div>
        <div className="heading-aside">
          <p>Signed in as {user.email}.</p>
          <form action={signOut}>
            <button type="submit" className="text-link">
              Sign out
            </button>
          </form>
        </div>
      </div>
      <AccountClient />
    </main>
  );
}
