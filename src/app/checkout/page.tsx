import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { createAuthClient } from "@/lib/supabase/server";
import { CheckoutClient } from "./checkout-client";

export const metadata: Metadata = {
  title: "Checkout — UnSaid",
  description: "Secure checkout. Shipping per supplier, payment by Stripe.",
};
export const dynamic = "force-dynamic";

// Checkout requires a signed-in customer (Sunny's rule: a person must
// authenticate in the checkout flow). Guests are sent to sign in and
// returned here afterwards.
export default async function CheckoutPage() {
  const supabase = await createAuthClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) {
    redirect("/login?next=/checkout");
  }

  return (
    <main className="section" style={{ paddingTop: 48, paddingBottom: 80 }}>
      <div className="section-heading compact">
        <div>
          <span className="eyebrow">Checkout</span>
          <h2>
            Where should it <em>go?</em>
          </h2>
        </div>
        <div className="heading-aside">
          <p>
            Signed in as {user.email}. Shipping is quoted per supplier from
            live rates; payment is handled securely by Stripe.
          </p>
        </div>
      </div>
      <CheckoutClient customerId={user.id} email={user.email ?? ""} />
    </main>
  );
}
