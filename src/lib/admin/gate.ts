import { NextResponse } from "next/server";
import { createAuthClient } from "@/lib/supabase/server";
import { createServerClient } from "@/lib/supabase";
import {
  normalizeLevel,
  levelAtLeast,
  type AccessLevel,
  type ModuleCode,
} from "./modules";

/**
 * Gate for the admin surface (/admin pages' data + every /api/admin/*
 * route). Adapted from AAPAWZ src/lib/admin/gate.ts (branch 10-28-2026):
 * same contract — returns null when the caller may proceed, or a
 * ready-to-return NextResponse denial — with the session verifier
 * swapped from pawz-auth to Unsaid's Supabase Auth (SSR cookies via
 * @supabase/ssr, see src/lib/supabase/server.ts).
 *
 * Access model:
 *   1. The caller must carry a valid Supabase Auth session.
 *   2. The caller must be staff: a row in public.platform_admins
 *      (platform administrators — full access to everything) OR an
 *      active row in public.portal_users (staff identity; role 'owner'
 *      is full access, any other role is limited to its grants in
 *      public.portal_module_permissions).
 *   A signed-in customer has an auth account but no staff row, so they
 *   are refused — that is the fix for the previously unauthenticated
 *   /api/admin/* surface.
 *
 * CONTRACT for other modules' route handlers:
 *   import { requireAdminApi } from "@/lib/admin/gate";
 *   export async function GET(req) {
 *     const gate = await requireAdminApi();
 *     if (gate) return gate;
 *     // …handler… (module-level check, when needed:)
 *     const mod = await requireModuleApi("orders", "write");
 *     if (mod) return mod;
 *   }
 */

export interface AdminContext {
  userId: string;
  email: string | null;
  isPlatformAdmin: boolean;
  isOwner: boolean;
  portalUserId: string | null;
  role: string | null;
  /** module_key → highest granted level (normalized). */
  grants: Partial<Record<ModuleCode, AccessLevel>>;
}

async function loadAdminContext(): Promise<AdminContext | null> {
  const auth = await createAuthClient();
  const {
    data: { user },
  } = await auth.auth.getUser();
  if (!user) return null;

  const db = createServerClient();
  const email = user.email?.toLowerCase() ?? null;

  // Platform administrators: full access. The table is keyed by user_id
  // and/or email depending on how the row was provisioned — check both,
  // and never let a shape mismatch 500 the gate (fall through to the
  // portal_users check instead).
  let isPlatformAdmin = false;
  try {
    const byId = await db.from("platform_admins").select("id").eq("user_id", user.id).limit(1);
    if (byId.data && byId.data.length > 0) isPlatformAdmin = true;
    if (!isPlatformAdmin && email) {
      const byEmail = await db.from("platform_admins").select("id").eq("email", email).limit(1);
      if (byEmail.data && byEmail.data.length > 0) isPlatformAdmin = true;
    }
  } catch {
    isPlatformAdmin = false;
  }

  // Staff identity.
  let portalUserId: string | null = null;
  let role: string | null = null;
  try {
    const { data } = await db
      .from("portal_users")
      .select("id, role, is_active")
      .eq("user_id", user.id)
      .order("is_active", { ascending: false })
      .limit(1);
    const row = data?.[0];
    if (row && row.is_active !== false) {
      portalUserId = row.id as string;
      role = (row.role as string | null) ?? null;
    }
  } catch {
    portalUserId = null;
  }

  if (!isPlatformAdmin && !portalUserId) return null;

  const grants: Partial<Record<ModuleCode, AccessLevel>> = {};
  if (portalUserId) {
    try {
      const { data } = await db
        .from("portal_module_permissions")
        .select("module_key, permission_level")
        .eq("portal_user_id", portalUserId);
      const RANK: Record<AccessLevel, number> = { read: 1, write: 2, full: 3 };
      for (const g of data ?? []) {
        const lvl = normalizeLevel(g.permission_level as string);
        if (lvl === "none") continue;
        const key = g.module_key as ModuleCode;
        const prev = grants[key];
        if (!prev || RANK[lvl] > RANK[prev]) grants[key] = lvl;
      }
    } catch {
      // grants stay empty — owner/platform-admin paths above still pass.
    }
  }

  return {
    userId: user.id,
    email,
    isPlatformAdmin,
    isOwner: role === "owner",
    portalUserId,
    role,
    grants,
  };
}

let ctxCache: { at: number; ctx: AdminContext | null } | null = null;

/** The signed-in staff context, or null when the caller is not staff.
 *  Cached for a few seconds per process to keep the gate cheap on
 *  pages that call it repeatedly during one render. */
export async function getAdminContext(): Promise<AdminContext | null> {
  const now = Date.now();
  if (ctxCache && now - ctxCache.at < 3000) return ctxCache.ctx;
  const ctx = await loadAdminContext();
  ctxCache = { at: now, ctx };
  return ctx;
}

export async function requireAdminApi(): Promise<NextResponse | null> {
  try {
    const ctx = await getAdminContext();
    if (ctx) return null;
    return NextResponse.json({ error: "Admin sign-in required." }, { status: 401 });
  } catch (e) {
    return NextResponse.json(
      { error: `Auth check failed: ${e instanceof Error ? e.message : "unknown"}` },
      { status: 500 },
    );
  }
}

/** Admin + a grant at or above `level` on `module`. Platform admins and
 *  portal owners always pass (AAPAWZ semantics). */
export async function requireModuleApi(
  module: ModuleCode,
  level: AccessLevel,
): Promise<NextResponse | null> {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const ctx = await getAdminContext();
  if (!ctx) return NextResponse.json({ error: "Admin sign-in required." }, { status: 401 });
  if (ctx.isPlatformAdmin || ctx.isOwner) return null;
  const have = ctx.grants[module];
  if (have && levelAtLeast(have, level)) return null;
  return NextResponse.json(
    { error: `Missing ${level} access to the ${module} module.` },
    { status: 403 },
  );
}

/** Page-level helper for server components: the modules this user may
 *  see in the sidebar. null = everything (platform admin / owner), an
 *  empty set = nothing beyond module-less sections. FAIL OPEN on error
 *  (AAPAWZ portal-nav doctrine): returns null when the context can't be
 *  loaded, so a fetch error never locks an admin out of the shell. */
export async function allowedModulesForShell(): Promise<Set<ModuleCode> | null> {
  try {
    const ctx = await getAdminContext();
    if (!ctx) return new Set();
    if (ctx.isPlatformAdmin || ctx.isOwner) return null;
    return new Set(Object.keys(ctx.grants) as ModuleCode[]);
  } catch {
    return null;
  }
}
