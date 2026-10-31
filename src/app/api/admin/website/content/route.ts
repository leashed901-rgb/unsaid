import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin/gate";
import { createPayloadClient } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/**
 * GET /api/admin/website/content — the Payload-owned website content,
 * read live from the `payload` schema (the unsaid-cms project's tables):
 * pages, header/footer nav items, redirects, forms (+ submissions
 * counts) and media. Each section is fetched independently so one
 * failing section never blanks the rest. Page and form EDITING stays
 * in the Payload admin (it owns their block/version tables); this
 * endpoint is the read side the Website admin pages show, and
 * redirects / nav / media have their own write routes.
 */
export async function GET() {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const db = createPayloadClient();
  const out: Record<string, unknown> = {};
  const sections: [string, () => Promise<unknown>][] = [
    ["pages", async () => (await db.from("pages").select("id, title, slug, _status, published_at, updated_at").order("updated_at", { ascending: false }).limit(200)).data],
    ["header_nav", async () => (await db.from("header_nav_items").select("id, _parent_id, _order, link_label, link_url, link_new_tab").order("_order").limit(200)).data],
    ["footer_nav", async () => (await db.from("footer_nav_items").select("id, _parent_id, _order, link_label, link_url, link_new_tab").order("_order").limit(200)).data],
    ["redirects", async () => (await db.from("redirects").select("id, from, to_type, to_url, updated_at").order("updated_at", { ascending: false }).limit(200)).data],
    ["forms", async () => (await db.from("forms").select("id, title, submit_button_label, confirmation_type, redirect_url, updated_at").order("updated_at", { ascending: false }).limit(200)).data],
    ["form_submissions", async () => (await db.from("form_submissions").select("id, form_id, created_at").order("created_at", { ascending: false }).limit(200)).data],
    ["media", async () => (await db.from("media").select("id, filename, url, alt, mime_type, width, height, created_at").order("created_at", { ascending: false }).limit(200)).data],
  ];
  for (const [key, run] of sections) {
    try {
      out[key] = (await run()) ?? [];
    } catch (e) {
      out[key] = { error: e instanceof Error ? e.message : "read failed" };
    }
  }
  return NextResponse.json(out);
}
