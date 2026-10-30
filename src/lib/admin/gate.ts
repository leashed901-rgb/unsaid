import { NextResponse } from "next/server";
import { createAuthClient } from "@/lib/supabase/server";

/**
 * Admin gate for /api/admin/* route handlers.
 *
 * Fabric-agent implementation on the app's existing Supabase SSR session
 * pattern (same shape as `requireCustomer` in src/lib/customer-auth.ts):
 * a request passes when it carries a valid signed-in session — the same
 * bar the middleware already applies to /admin pages. The System agent's
 * role-based gate (platform_admins / portal_users roles) should replace
 * the body of this function at merge; the call sites stay identical.
 *
 * Usage:
 *   const gate = await requireAdmin();
 *   if (gate.error) return gate.error;
 *   const { user } = gate;
 */
export async function requireAdmin() {
  const supabase = await createAuthClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    return {
      error: NextResponse.json(
        { error: "Admin sign-in required." },
        { status: 401 },
      ),
    };
  }
  return { supabase, user };
}
