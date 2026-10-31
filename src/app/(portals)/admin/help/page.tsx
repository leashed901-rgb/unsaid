import { HELP_ARTICLES } from "@/lib/help/articles";
import HelpSearch from "./help-search";
import "./help.css";

export const dynamic = "force-dynamic";

/**
 * Help Center index — searchable, plain-language guides for every part of
 * the admin. Articles live in src/lib/help/articles.ts (one source of truth,
 * shared with /admin/help/[slug]).
 */
export default function HelpIndexPage() {
  return (
    <div className="help-page">
      <h1>Help Center</h1>
      <p className="help-lede">
        Everything in this admin, explained in plain words. Pick a topic below, or
        search for what you're trying to do. And remember: every button in the admin
        explains itself too — rest your mouse on it and a note pops up.
      </p>
      <HelpSearch articles={HELP_ARTICLES} />
    </div>
  );
}
