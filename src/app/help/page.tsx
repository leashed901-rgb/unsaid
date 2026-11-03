import { redirect } from "next/navigation";

// /help → /help/faq — all help content lives on the FAQ page now.
// A ?ticket= ref (support email links, the account page's Support card)
// rides along so the FAQ page's "Your conversations" section can open
// that thread; dropping it stranded customers on a bare FAQ.
export default async function HelpRedirect({
  searchParams,
}: {
  searchParams: Promise<{ ticket?: string }>;
}) {
  const params = await searchParams;
  const ticket = params.ticket;
  redirect(
    ticket ? `/help/faq?ticket=${encodeURIComponent(ticket)}` : "/help/faq"
  );
}
