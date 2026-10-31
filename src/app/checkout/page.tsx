import type { Metadata } from "next";
import { createAuthClient } from "@/lib/supabase/server";
import { CheckoutClient } from "./checkout-client";

export const metadata: Metadata = {
  title: "Checkout — UnSaid",
  description: "Secure checkout. Shipping per supplier, payment by Stripe.",
};
export const dynamic = "force-dynamic";

// Guest checkout: a person may check out without an account. Email +
// phone + address are collected at checkout; the Stripe webhook captures
// a crm_customers row keyed by email so the order is never orphaned.
// Signed-in customers get their saved address prefilled and their
// customer_id linked on the order row.
export default async function CheckoutPage() {
  const supabase = await createAuthClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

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
            {user
              ? `Signed in as ${user.email}.`
              : "Checking out as a guest — your email links the order."}{" "}
            Shipping is quoted per supplier from live rates; payment is handled
            securely by Stripe.
          </p>
        </div>
      </div>
      <CheckoutClient
        customerId={user?.id ?? null}
        email={user?.email ?? ""}
      />
    </main>
  );
}
