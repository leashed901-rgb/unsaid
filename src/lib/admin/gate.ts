import { NextResponse } from "next/server";
import { createAuthClient } from "@/lib/supabase/server";
import { createServerClient } from "@/lib/supabase";

/**
 * Admin API gate — adapted from AAPAWZ src/lib/admin/gate.ts (requireAdminApi)
 * with the session verifier swapped for Unsaid's Supabase Auth session.
 *
 * A caller passes only when ALL of these hold:
 *   1. A valid Supabase Auth session (cookie or Authorization: Bearer token).
 *   2. The user has an active portal_users row for the admin portal, OR a
 *      platform_admins grant.
 * Anything else is a 401/403 — no fake success, no service-key passthrough.
 */

export const PLATFORM_TENANT_ID =
  process.env.UNSAID_TENANT_ID || "652fd2be-d19a-4778-835d-db38094d7718";

export type AdminActor = {
  userId: string;
  email: string | null;
  role: string;
  isPlatformAdmin: boolean;
};

export async function requireAdminApi(): Promise<
  { actor: AdminActor } | { error: NextResponse }
> {
  const supabase = await createAuthClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    return {
      error: NextResponse.json({ error: "Not signed in." }, { status: 401 }),
    };
  }

  const db = createServerClient();
  const { data: portalUser } = await db
    .from("portal_users")
    .select("id, role_type, is_active")
    .eq("user_id", user.id)
    .eq("tenant_id", PLATFORM_TENANT_ID)
    .eq("portal", "admin")
    .eq("is_active", true)
    .maybeSingle();
  // platform_admins.user_id references portal_users.id in this schema.
  const { data: platformAdmin } = portalUser
    ? await db
        .from("platform_admins")
        .select("user_id")
        .eq("user_id", portalUser.id)
        .eq("tenant_id", PLATFORM_TENANT_ID)
        .maybeSingle()
    : { data: null };

  if (!portalUser && !platformAdmin) {
    return {
      error: NextResponse.json(
        { error: "Signed in, but this account has no admin access." },
        { status: 403 },
      ),
    };
  }

  return {
    actor: {
      userId: user.id,
      email: user.email ?? null,
      role: portalUser?.role_type || "platform_admin",
      isPlatformAdmin: Boolean(platformAdmin),
    },
  };
}
