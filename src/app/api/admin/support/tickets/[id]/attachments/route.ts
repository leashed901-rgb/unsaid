import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";
const BLOCKED = /\.(exe|msi|bat|cmd|sh|ps1|scr|jar|com|dll)$/i;
const PER_FILE = 10 * 1024 * 1024;
const PER_TICKET = 50 * 1024 * 1024;

export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  if (!body.filename || !body.storage_key) return NextResponse.json({ error: "filename and storage_key are required" }, { status: 400 });
  const size = Number(body.size_bytes ?? 0);
  if (size > PER_FILE) return NextResponse.json({ error: "file exceeds the 10 MB per-file limit" }, { status: 413 });
  const sb = db();
  const { data: existing } = await sb.from("support_attachments").select("size_bytes").eq("ticket_id", id);
  const total = (existing ?? []).reduce((s: number, a: any) => s + (a.size_bytes ?? 0), 0) + size;
  if (total > PER_TICKET) return NextResponse.json({ error: "ticket exceeds the 50 MB attachment limit" }, { status: 413 });
  const blocked = BLOCKED.test(body.filename);
  const { data, error } = await sb.from("support_attachments").insert({
    tenant_id: T(), ticket_id: id, storage_key: body.storage_key, filename: body.filename,
    mime_declared: body.mime_declared ?? null, size_bytes: size, sha256: body.sha256 ?? null,
    visibility: body.visibility === "public" ? "public" : "internal",
    scan_status: blocked ? "blocked" : "pending_scan",
    uploaded_by_staff_id: gate.portalUserId,
  }).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  await logEvent(id, blocked ? "attachment_blocked" : "attachment_added",
    { summary: blocked ? `Attachment blocked by policy (executable/script): ${body.filename}` : `Attachment added: ${body.filename} — downloads after its security scan`, attachment_id: data.id },
    { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ attachment: data }, { status: 201 });
}
