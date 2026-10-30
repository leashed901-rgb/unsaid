// Admin gate — NOTE for merge (System agent owns this file's canonical version):
// Trust+Support created this functional version so its API routes compile and
// enforce auth today. It verifies the Supabase session (cookie or Bearer),
// then requires an active portal_users row for the tenant. Replace with the
// System agent's gate at merge if signatures differ; the exported names used
// by trust/support routes are `requireAdmin` and `getAdminIdentity`.
import { NextResponse } from "next/server";
import { createClient } from "@supabase/supabase-js";
import { createAuthClient } from "@/lib/supabase/server";
import { tenantId } from "@/lib/trust/constants";

export interface AdminIdentity {
  userId: string;
  email: string | null;
  portalUserId: string | null;
  displayName: string | null;
  roleType: string | null;
  isOwner: boolean;
}

function service() {
  return createClient(process.env.SUPABASE_URL!, process.env.SUPABASE_SERVICE_ROLE_KEY!, {
    auth: { persistSession: false },
  });
}

async function identityFor(userId: string, email: string | null): Promise<AdminIdentity> {
  const db = service();
  const { data } = await db
    .from("portal_users")
    .select("id, display_name, role_type, is_owner, is_active")
    .eq("tenant_id", tenantId())
    .eq("user_id", userId)
    .eq("is_active", true)
    .limit(1);
  const row = data?.[0];
  return {
    userId,
    email,
    portalUserId: row?.id ?? null,
    displayName: row?.display_name ?? null,
    roleType: row?.role_type ?? null,
    isOwner: !!row?.is_owner,
  };
}

/** Identity for server components; null when signed out or not a portal user. */
export async function getAdminIdentity(): Promise<AdminIdentity | null> {
  try {
    const auth = await createAuthClient();
    const { data } = await auth.auth.getUser();
    if (!data.user) return null;
    const id = await identityFor(data.user.id, data.user.email ?? null);
    return id.portalUserId ? id : null;
  } catch {
    return null;
  }
}

/** Route-handler gate. Returns the identity, or a NextResponse error to return directly. */
export async function requireAdmin(req: Request): Promise<AdminIdentity | NextResponse> {
  const authHeader = req.headers.get("authorization") || "";
  let userId: string | null = null;
  let email: string | null = null;
  if (authHeader.toLowerCase().startsWith("bearer ")) {
    const token = authHeader.slice(7).trim();
    const db = service();
    const { data } = await db.auth.getUser(token);
    if (data.user) {
      userId = data.user.id;
      email = data.user.email ?? null;
    }
  }
  if (!userId) {
    try {
      const auth = await createAuthClient();
      const { data } = await auth.auth.getUser();
      if (data.user) {
        userId = data.user.id;
        email = data.user.email ?? null;
      }
    } catch {
      /* fall through to 401 */
    }
  }
  if (!userId) {
    return NextResponse.json({ error: "unauthorized" }, { status: 401 });
  }
  const id = await identityFor(userId, email);
  if (!id.portalUserId) {
    return NextResponse.json({ error: "forbidden — no active portal user" }, { status: 403 });
  }
  return id;
}

export function isError(x: AdminIdentity | NextResponse): x is NextResponse {
  return x instanceof NextResponse;
}
