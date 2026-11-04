import { redirect } from "next/navigation";
import { helpArticles } from "@/lib/catalog";

// /help/[slug] → /help/faq#{slug} — every help article now lives on the
// FAQ page as an expandable section with id={slug}. Old links deep-link
// to the right section.
export default async function HelpArticleRedirect({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  // Legal lives on its own dedicated routes now (/legal) — the old
  // help slugs for terms and privacy land on the real documents.
  if (slug === "terms") {
    redirect("/legal/terms-of-service");
  }
  if (slug === "privacy") {
    redirect("/legal/privacy-policy");
  }
  // Keep contact-us as its own page (it has a form); redirect everything else.
  if (slug === "contact-us") {
    redirect("/help/contact-us");
  }
  // If it's a known help article, deep-link to its section on the FAQ page.
  if (helpArticles.some((a) => a.slug === slug)) {
    redirect(`/help/faq#${slug}`);
  }
  // Unknown slug — send to the FAQ page.
  redirect("/help/faq");
}
