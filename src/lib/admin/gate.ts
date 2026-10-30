import { NextResponse } from "next/server";
import { createAuthClient } from "@/lib/supabase/server";
import { createServerClient } from "@/lib/supabase";

/**
 * Admin gate for /api/admin/* routes (build/integrations copy).
 *
 * The System build owns the final version of this module (roles matrix,
 * module permissions). This implementation enforces the same contract
 * every admin route relies on:
 *
 *   const denied = await requireAdmin();
 *   if (denied) return denied;
 *
 * A request passes when the caller has a Supabase session AND that user
 * is a platform admin or a portal user of this tenant. Everything else
 * gets a 401/403 JSON response. Service-role data access stays inside
 * the route handlers, never in the browser.
 */
export const TENANT_ID =
  process.env.UNSAID_TENANT_ID ?? "652fd2be-d19a-4778-835d-db38094d7718";

export async function requireAdmin(): Promise<NextResponse | null> {
  try {
    const auth = await createAuthClient();
    const {
      data: { user },
    } = await auth.auth.getUser();
    if (!user) {
      return NextResponse.json({ error: "Not signed in." }, { status: 401 });
    }
    const db = createServerClient();
    const { data: platformAdmin } = await db
      .from("platform_admins")
      .select("user_id")
      .eq("user_id", user.id)
      .maybeSingle();
    if (platformAdmin) return null;
    const { data: portalUser } = await db
      .from("portal_users")
      .select("user_id")
      .eq("user_id", user.id)
      .eq("tenant_id", TENANT_ID)
      .maybeSingle();
    if (portalUser) return null;
    return NextResponse.json(
      { error: "This account does not have admin access." },
      { status: 403 }
    );
  } catch (err) {
    console.error("[requireAdmin]", err);
    return NextResponse.json(
      { error: "Admin authorization check failed." },
      { status: 500 }
    );
  }
}
