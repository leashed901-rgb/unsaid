import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { normalizeLevel, type AccessLevel, type ModuleCode } from "./modules";

/**
 * Server-side data helpers for the System / Admin Users / Analytics /
 * Ecommerce / Website admin surfaces. All reads go through the service
 * client after the caller has passed the gate (pages call
 * getAdminContext, APIs call requireAdminApi/requireModuleApi).
 */

export interface TenantRow {
  id: string;
  name: string | null;
  slug: string | null;
  domain: string | null;
  status: string | null;
  contact_email: string | null;
  timezone: string | null;
  currency: string | null;
  settings: Record<string, any>;
  branding: Record<string, any>;
  created_at: string;
  updated_at: string;
}

export async function getTenantRow(): Promise<TenantRow | null> {
  const db = createServerClient();
  const { data } = await db
    .from("tenants")
    .select("id, name, slug, domain, status, contact_email, timezone, currency, settings, branding, created_at, updated_at")
    .eq("id", getTenantId())
    .limit(1);
  const row = data?.[0];
  if (!row) return null;
  return {
    ...row,
    settings: (row.settings as Record<string, any>) ?? {},
    branding: (row.branding as Record<string, any>) ?? {},
  } as TenantRow;
}

/** Merge a section into tenants.settings (jsonb) and return the new settings. */
export async function updateTenantSettingsSection(
  section: string,
  values: Record<string, unknown>,
): Promise<Record<string, any>> {
  const db = createServerClient();
  const tenant = await getTenantRow();
  const settings = { ...(tenant?.settings ?? {}), [section]: { ...((tenant?.settings ?? {})[section] ?? {}), ...values } };
  const { error } = await db.from("tenants").update({ settings }).eq("id", getTenantId());
  if (error) throw new Error(error.message);
  return settings;
}

export async function updateTenantBranding(values: Record<string, unknown>): Promise<Record<string, any>> {
  const db = createServerClient();
  const tenant = await getTenantRow();
  const branding = { ...(tenant?.branding ?? {}), ...values };
  const { error } = await db.from("tenants").update({ branding }).eq("id", getTenantId());
  if (error) throw new Error(error.message);
  return branding;
}

export interface StaffRow {
  id: string;
  user_id: string;
  email: string | null;
  display_name: string | null;
  phone: string | null;
  role_type: string | null;
  portal: string | null;
  is_owner: boolean;
  is_active: boolean;
  invited_at: string | null;
  accepted_at: string | null;
  created_at: string;
  grants: Partial<Record<ModuleCode, AccessLevel>>;
  isPlatformAdmin: boolean;
}

const RANK: Record<AccessLevel, number> = { read: 1, write: 2, full: 3 };

/** All staff (portal_users for this tenant) with merged effective grants
 *  (platform_module_permissions view ∪ portal_module_permissions table —
 *  the same union the gate enforces). */
export async function listStaffWithGrants(): Promise<StaffRow[]> {
  const db = createServerClient();
  const tenantId = getTenantId();
  const { data: users } = await db
    .from("portal_users")
    .select("id, user_id, email, display_name, phone, role_type, portal, is_owner, is_active, invited_at, accepted_at, created_at")
    .eq("tenant_id", tenantId)
    .order("created_at", { ascending: true });
  const rows = (users ?? []) as Array<Omit<StaffRow, "grants" | "isPlatformAdmin">>;
  if (!rows.length) return [];

  const ids = rows.map((r) => r.id);
  const grantsByUser = new Map<string, Partial<Record<ModuleCode, AccessLevel>>>();
  const absorb = (uid: string, key: unknown, raw: unknown) => {
    const lvl = normalizeLevel(raw as string);
    if (lvl === "none" || typeof key !== "string") return;
    const map = grantsByUser.get(uid) ?? {};
    const prev = map[key as ModuleCode];
    if (!prev || RANK[lvl] > RANK[prev]) map[key as ModuleCode] = lvl;
    grantsByUser.set(uid, map);
  };
  try {
    const { data } = await db
      .from("platform_module_permissions")
      .select("staff_id, module_code, access_level")
      .in("staff_id", ids);
    for (const g of data ?? []) absorb(g.staff_id as string, g.module_code, g.access_level);
  } catch { /* view optional */ }
  try {
    const { data } = await db
      .from("portal_module_permissions")
      .select("portal_user_id, module_key, permission_level")
      .in("portal_user_id", ids);
    for (const g of data ?? []) absorb(g.portal_user_id as string, g.module_key, g.permission_level);
  } catch { /* table optional */ }

  let platformAdmins = new Set<string>();
  try {
    const { data } = await db.from("platform_admins").select("user_id, expires_at").in("user_id", ids);
    platformAdmins = new Set(
      (data ?? [])
        .filter((r) => !r.expires_at || new Date(r.expires_at as string) > new Date())
        .map((r) => r.user_id as string),
    );
  } catch { /* optional */ }

  return rows.map((r) => ({
    ...r,
    grants: grantsByUser.get(r.id) ?? {},
    isPlatformAdmin: platformAdmins.has(r.id),
  }));
}

export interface AuthUserInfo {
  id: string;
  email: string | null;
  created_at: string;
  last_sign_in_at: string | null;
  email_confirmed_at: string | null;
  banned_until: string | null;
  mfaEnabled: boolean;
  name: string | null;
}

/** All Supabase Auth users (paginated through the admin API). */
export async function listAuthUsers(): Promise<AuthUserInfo[]> {
  const db = createServerClient();
  const out: AuthUserInfo[] = [];
  let page = 1;
  for (;;) {
    const { data, error } = await db.auth.admin.listUsers({ page, perPage: 200 });
    if (error || !data) break;
    for (const u of data.users) {
      out.push({
        id: u.id,
        email: u.email ?? null,
        created_at: u.created_at,
        last_sign_in_at: (u as any).last_sign_in_at ?? null,
        email_confirmed_at: (u as any).email_confirmed_at ?? null,
        banned_until: (u as any).banned_until ?? null,
        mfaEnabled: Array.isArray((u as any).factors) && (u as any).factors.length > 0,
        name: (u.user_metadata?.full_name as string) || (u.user_metadata?.display_name as string) || null,
      });
    }
    if (data.users.length < 200) break;
    page += 1;
    if (page > 10) break;
  }
  return out;
}

/** Write a permission-change audit row (best effort — never blocks). */
export async function writePermissionAudit(entry: {
  portalUserId: string;
  changedBy: string | null;
  changeType: string;
  key: string;
  oldValue: string;
  newValue: string;
}): Promise<void> {
  try {
    const db = createServerClient();
    await db.from("portal_permission_audit_log").insert({
      tenant_id: getTenantId(),
      portal_user_id: entry.portalUserId,
      changed_by: entry.changedBy,
      change_type: entry.changeType,
      key: entry.key,
      old_value: entry.oldValue,
      new_value: entry.newValue,
    });
  } catch {
    // audit is best-effort; the grant write itself is the source of truth
  }
}
