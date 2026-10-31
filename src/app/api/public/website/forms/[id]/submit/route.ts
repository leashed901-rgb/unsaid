import { NextRequest, NextResponse } from "next/server";
import { createPayloadClient } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/**
 * POST /api/public/website/forms/[id]/submit — a shopper submits a
 * Payload form (contact, newsletter-style forms). Public on purpose:
 * this is the shopper-facing write. Body: { data: { fieldName: value,
 * ... } }. One form_submissions row + one submission_data row per
 * field. Spam-shaped payloads (over 50 fields, values over 5k chars)
 * are refused rather than stored.
 */
export async function POST(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const formId = Number(id);
  if (!Number.isInteger(formId) || formId <= 0) {
    return NextResponse.json({ error: "form id must be a number" }, { status: 400 });
  }
  const body = await req.json().catch(() => null);
  const data = body?.data;
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    return NextResponse.json({ error: "data must be an object of field values" }, { status: 400 });
  }
  const entries = Object.entries(data as Record<string, unknown>);
  if (entries.length === 0 || entries.length > 50) {
    return NextResponse.json({ error: "submit at least one field and no more than 50" }, { status: 400 });
  }
  for (const [k, v] of entries) {
    if (typeof v !== "string" || v.length > 5000 || k.length > 100) {
      return NextResponse.json({ error: "field values must be text under 5000 characters" }, { status: 400 });
    }
  }
  const db = createPayloadClient();
  const { data: form, error: formError } = await db.from("forms").select("id").eq("id", formId).single();
  if (formError || !form) return NextResponse.json({ error: "Form not found" }, { status: 404 });
  const { data: sub, error } = await db.from("form_submissions").insert({ form_id: formId }).select("id").single();
  if (error || !sub) return NextResponse.json({ error: error?.message ?? "Could not save submission" }, { status: 500 });
  const rows = entries.map(([field, value], i) => ({
    _parent_id: sub.id,
    _order: i + 1,
    id: `${sub.id}-${i + 1}`,
    field,
    value: value as string,
  }));
  const { error: dataError } = await db.from("form_submissions_submission_data").insert(rows);
  if (dataError) return NextResponse.json({ error: dataError.message }, { status: 500 });
  return NextResponse.json({ submitted: true, submission_id: sub.id }, { status: 201 });
}
