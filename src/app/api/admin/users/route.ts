/**
 * /api/admin/users — Admin Users module.
 * GET  — staff list (portal_users) with merged module grants, platform
 *        admin flags, and auth facts (last sign-in, MFA, banned).
 * POST — invite a staff member: creates the Supabase Auth account
 *        (invite email; falls back to a generated temporary password
 *        returned once to the inviting admin) + the portal_users row.
 */
import { NextRequest, NextResponse } from "next/server";
import { randomBytes } from "node:crypto";
import { requireAdminApi, requireModuleApi, getAdminContext } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { listStaffWithGrants, listAuthUsers, writePermissionAudit } from "@/lib/admin/data";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const mod = await requireModuleApi("administration", "read");
  if (mod) return mod;
  try {
    const [staff, authUsers] = await Promise.all([listStaffWithGrants(), listAuthUsers()]);
    const authById = new Map(authUsers.map((u) => [u.id, u]));
    return NextResponse.json({
      users: staff.map((s) => ({
        ...s,
        lastSignInAt: authById.get(s.user_id)?.last_sign_in_at ?? null,
        mfaEnabled: authById.get(s.user_id)?.mfaEnabled ?? false,
        banned: Boolean(authById.get(s.user_id)?.banned_until),
      })),
    });
  } catch (e) {
    return NextResponse.json({ error: e instanceof Error ? e.message : "List failed" }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const mod = await requireModuleApi("administration", "write");
  if (mod) return mod;
  try {
    const body = await req.json();
    const email = String(body.email || "").trim().toLowerCase();
    const displayName = String(body.display_name || "").trim();
    const roleType = String(body.role_type || "Staff").trim();
    if (!email || !email.includes("@")) {
      return NextResponse.json({ error: "A valid email is required." }, { status: 400 });
    }
    const db = createServerClient();
    const ctx = await getAdminContext();

    // Already staff?
    const { data: existing } = await db
      .from("portal_users")
      .select("id")
      .eq("tenant_id", getTenantId())
      .eq("email", email)
      .limit(1);
    if (existing && existing.length > 0) {
      return NextResponse.json({ error: "That email is already a staff account." }, { status: 409 });
    }

    let authUserId: string | null = null;
    let tempPassword: string | null = null;
    const invite = await db.auth.admin.inviteUserByEmail(email, {
      data: { full_name: displayName || undefined },
    });
    if (!invite.error && invite.data?.user) {
      authUserId = invite.data.user.id;
    } else {
      // Invite delivery unavailable (e.g. SMTP not configured yet) —
      // create the account directly with a one-time password the
      // inviting admin hands over; never stored anywhere else.
      tempPassword = randomBytes(9).toString("base64").replace(/[^a-zA-Z0-9]/g, "") + "9!";
      const created = await db.auth.admin.createUser({
        email,
        password: tempPassword,
        email_confirm: true,
        user_metadata: { full_name: displayName || undefined },
      });
      if (created.error || !created.data?.user) {
        return NextResponse.json(
          { error: created.error?.message || "Could not create the auth account." },
          { status: 502 },
        );
      }
      authUserId = created.data.user.id;
    }

    const { data: row, error } = await db
      .from("portal_users")
      .insert({
        tenant_id: getTenantId(),
        user_id: authUserId,
        email,
        display_name: displayName || null,
        role_type: roleType,
        portal: "admin",
        is_owner: false,
        is_active: true,
        invited_by: ctx?.portalUserId ?? null,
        invited_at: new Date().toISOString(),
        accepted_at: null,
      })
      .select("id")
      .single();
    if (error || !row) {
      return NextResponse.json({ error: error?.message || "Staff row creation failed." }, { status: 500 });
    }
    await writePermissionAudit({
      portalUserId: row.id as string,
      changedBy: ctx?.portalUserId ?? null,
      changeType: "invite",
      key: "portal_user",
      oldValue: "none",
      newValue: roleType,
    });
    return NextResponse.json({ id: row.id, email, tempPassword }, { status: 201 });
  } catch (e) {
    return NextResponse.json({ error: e instanceof Error ? e.message : "Invite failed" }, { status: 500 });
  }
}
