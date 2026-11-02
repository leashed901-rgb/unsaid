import { redirect } from "next/navigation";

// /help → /help/faq — all help content lives on the FAQ page now.
export default function HelpRedirect() {
  redirect("/help/faq");
}
