import { NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { createAuthClient } from "@/lib/supabase/server";

/**
 * Admin API gate — adapted from AAPAWZ src/lib/admin/gate.ts (requireAdminApi).
 *
 * Verifies a real Supabase session (cookie via @supabase/ssr, or a Bearer
 * access token), then confirms the user holds an admin seat: a row in
 * `platform_admins` or an active row in `portal_users`. Returns either the
 * authenticated admin context or a ready-to-return NextResponse (401/403).
 * No session, no seat, no access — there is no fallback path.
 */
export type AdminContext = {
  userId: string;
  email: string | null;
  role: string;
};

export async function requireAdminApi(
  req?: Request
): Promise<{ admin: AdminContext } | { response: NextResponse }> {
  let user: { id: string; email?: string | null } | null = null;

  // 1) Bearer token (scripts, seeded-user verification, API clients).
  const authHeader = req?.headers.get("authorization") || "";
  const bearer = authHeader.toLowerCase().startsWith("bearer ")
    ? authHeader.slice(7).trim()
    : null;

  const db = createServerClient();

  if (bearer) {
    const { data, error } = await db.auth.getUser(bearer);
    if (!error && data?.user) user = data.user;
  }

  // 2) Cookie session (browser).
  if (!user) {
    try {
      const auth = await createAuthClient();
      const { data } = await auth.auth.getUser();
      if (data?.user) user = data.user;
    } catch {
      // no cookie session — falls through to 401 below
    }
  }

  if (!user) {
    return {
      response: NextResponse.json(
        { error: "unauthorized", message: "Admin sign-in required." },
        { status: 401 }
      ),
    };
  }

  // 3) Admin seat check against Unsaid's real seat tables:
  // platform_admins(user_id, granted_by, granted_at, expires_at, reason) and
  // portal_users(id, tenant_id, user_id, role_type, portal, is_active, email).
  const email = (user.email || "").toLowerCase();
  const [{ data: platformAdmins }, { data: portalUsers }] = await Promise.all([
    db.from("platform_admins").select("*").limit(50),
    db.from("portal_users").select("*").limit(100),
  ]);
  type SeatRow = {
    id?: string; user_id?: string; email?: string | null;
    role?: string; role_type?: string; is_active?: boolean; expires_at?: string | null;
  };
  const matches = (r: SeatRow) =>
    r.user_id === user.id || r.id === user.id || (r.email || "").toLowerCase() === email;
  const portalUser = ((portalUsers || []) as SeatRow[]).find((r) => matches(r) && r.is_active !== false);
  // platform_admins.user_id FK-references portal_users.id in this schema, so
  // a platform seat may be keyed by the user's portal row id instead of the
  // auth user id — resolve through the portal row as well.
  const platformAdmin = ((platformAdmins || []) as SeatRow[]).find(
    (r) =>
      (matches(r) || (portalUser && r.user_id === portalUser.id)) &&
      (!r.expires_at || new Date(r.expires_at).getTime() > Date.now())
  );

  if (platformAdmin) {
    return {
      admin: {
        userId: user.id,
        email: user.email ?? null,
        role: platformAdmin.role || "platform_admin",
      },
    };
  }
  if (portalUser) {
    return {
      admin: {
        userId: user.id,
        email: user.email ?? null,
        role: portalUser.role_type || portalUser.role || "staff",
      },
    };
  }

  return {
    response: NextResponse.json(
      { error: "forbidden", message: "This account has no admin seat." },
      { status: 403 }
    ),
  };
}
