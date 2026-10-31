import { getIntegrationKey } from "@/lib/integrations/keys";

/**
 * The order-confirmation email. Until now a paid order produced
 * no message to the buyer at all. Plain text, sent through Resend
 * exactly the way the CRM customer-messages route sends (same API,
 * same from-address convention), with the key resolved
 * Connections-vault-first via getIntegrationKey.
 *
 * Discipline: this NEVER throws. A mail failure must not fail the
 * Stripe webhook — the payment is real whether or not the receipt
 * email leaves. The caller logs the outcome.
 */
export interface ConfirmationResult {
  sent: boolean;
  id?: string;
  reason?: string;
}

interface EmailableOrder {
  id: string;
  total: number | string;
  shipping_address: Record<string, any> | null;
}

export async function sendOrderConfirmationEmail(
  order: EmailableOrder,
  orderNumber: string | null,
): Promise<ConfirmationResult> {
  try {
    const to = order.shipping_address?.email;
    if (!to || typeof to !== "string" || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(to)) {
      return { sent: false, reason: "order carries no buyer email" };
    }
    const apiKey = await getIntegrationKey("RESEND_API_KEY");
    if (!apiKey) return { sent: false, reason: "RESEND_API_KEY is not connected" };

    const ref = orderNumber ?? order.id;
    const total = Number(order.total ?? 0).toFixed(2);
    const name = [order.shipping_address?.first_name, order.shipping_address?.last_name]
      .filter(Boolean)
      .join(" ");
    const text = [
      name ? `Hi ${name},` : "Hi,",
      "",
      "Thank you — your order is confirmed and paid.",
      "",
      `Order: ${ref}`,
      `Total: $${total}`,
      "",
      "What happens next: your piece is made to order by our print partner, " +
        "which usually takes a few business days. The moment it ships, we'll " +
        "email you again with the tracking number. You can also see your " +
        "order and its tracking any time under Account → Orders on our site.",
      "",
      "Questions? Just reply to this email, or use the contact form on our " +
        "Help & care page and quote your order reference.",
      "",
      "— Unsaid Memories",
    ].join("\n");

    // Bounded: this runs inside the Stripe webhook, whose response
    // must stay fast — a stalled mail API may cost seconds, never
    // minutes (Stripe retries slow webhooks).
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      signal: AbortSignal.timeout(10_000),
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        from: process.env.RESEND_FROM_EMAIL || "Unsaid Memories <hello@unsaidmemories.com>",
        to: [to],
        subject: `Your Unsaid Memories order is confirmed (${ref})`,
        text,
      }),
    });
    const json = (await res.json().catch(() => ({}))) as { id?: string; message?: string };
    if (res.ok && json.id) return { sent: true, id: json.id };
    return { sent: false, reason: json.message || `Resend returned ${res.status}` };
  } catch (e: any) {
    return { sent: false, reason: e?.message || "send failed" };
  }
}
