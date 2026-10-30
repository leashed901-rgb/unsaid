import type { SupabaseClient } from "@supabase/supabase-js";

/**
 * Resolve the print-file snapshot for a design publication.
 * Chain: design_publications.design_id → design_files (newest version,
 * front placement preferred) → file_url. Falls back to the publication's
 * mockup_url so an order item always carries the best file reference the
 * system has. Returns null only when the publication has no file at all.
 */
export async function resolveDesignSnapshot(
  sb: SupabaseClient,
  designPublicationId: string
): Promise<string | null> {
  const { data: pub } = await sb
    .from("design_publications")
    .select("design_id, mockup_url")
    .eq("id", designPublicationId)
    .maybeSingle();
  if (!pub) return null;

  if (pub.design_id) {
    const { data: files } = await sb
      .from("design_files")
      .select("file_url, placement, version")
      .eq("design_id", pub.design_id)
      .order("version", { ascending: false });
    if (files?.length) {
      const front = files.find((f) => f.placement === "front") ?? files[0];
      if (front?.file_url) return front.file_url;
    }
  }
  return pub.mockup_url ?? null;
}
