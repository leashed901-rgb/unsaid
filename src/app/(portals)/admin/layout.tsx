'use client';

import { useEffect, useState } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import { useAppStore } from '@/lib/pawz-store';
import { QuickActionModals } from '@/components/pawz/Modals/QuickActionModals';
import { PortalShellSkeleton } from '@/components/pawz/_shared/PortalShellSkeleton';
import { useSessionQuery } from '@/lib/hooks/useSessionQuery';
import { useTenantLocations } from '@/lib/useTenantLocations';
import { QuickActionProvider } from '@/providers/QuickActionProvider';
import TenantSubscriptionGate from '@/components/portal/TenantSubscriptionGate';
import FabricShell from '@/components/admin/FabricShell';
import CrmShell from '@/components/admin/CrmShell';
import OrdersShell from '@/components/admin/OrdersShell';
import ProductsShell from '@/components/admin/ProductsShell';
import SupportShell from '@/components/admin/SupportShell';
import IntegrationsShell from '@/components/admin/IntegrationsShell';
import EcommerceShell from '@/components/admin/EcommerceShell';
import WebsiteShell from '@/components/admin/WebsiteShell';
import AnalyticsShell from '@/components/admin/AnalyticsShell';
import SystemShell from '@/components/admin/SystemShell';
import AdminUsersShell from '@/components/admin/AdminUsersShell';
import TrustShell from '@/components/admin/TrustShell';
import { ADMIN_NAV_TREE } from '@/lib/admin/nav-tree';
import type { ModuleCode } from '@/lib/admin/modules';
import './admin.css';
import './fabric-shell.css';

// ── Shell unification (owner order 2026-10-31) ─────────────────────
// The imported AAPawZ shell (pawz Sidebar + Header) is RETIRED here:
// every page under (portals)/admin now renders inside the owner's
// FabricShell — his topbar with the Menu button and mega-menu flyout,
// the workspace tabs, and the section strip — exactly as the native
// admin tree does. Inside it, each module's pages render inside that
// module's OWN frame (the same shell components the native layouts
// use), so the sidebar shows ONLY the active module's children —
// never a dump of every module. The frame is chosen by path, the way
// the native tree chooses it by directory layout. Modules whose route
// collapse is still queued (the flat Accounting paths, Marketplace,
// the studio) render under the topbar with no module frame for now.

const FRAME_RULES: { prefixes: string[]; Shell: React.ComponentType<{ children: React.ReactNode }> }[] = [
  { prefixes: ['/admin/crm', '/admin/customers', '/admin/leads', '/admin/automation'], Shell: CrmShell },
  { prefixes: ['/admin/orders', '/admin/fulfillment', '/admin/returns', '/admin/inventory', '/admin/purchasing', '/admin/shipping'], Shell: OrdersShell },
  { prefixes: ['/admin/products', '/admin/catalog', '/admin/categories', '/admin/listings', '/admin/brands'], Shell: ProductsShell },
  { prefixes: ['/admin/messages', '/admin/support'], Shell: SupportShell },
  { prefixes: ['/admin/integrations'], Shell: IntegrationsShell },
  { prefixes: ['/admin/ecommerce'], Shell: EcommerceShell },
  { prefixes: ['/admin/website'], Shell: WebsiteShell },
  { prefixes: ['/admin/analytics', '/admin/reports'], Shell: AnalyticsShell },
  { prefixes: ['/admin/trust', '/admin/trust-safety'], Shell: TrustShell },
  { prefixes: ['/admin/users', '/admin/staff', '/admin/identity-grants', '/admin/impersonation', '/admin/onboarding', '/admin/profile'], Shell: AdminUsersShell },
  { prefixes: ['/admin/system', '/admin/settings', '/admin/feature-flags', '/admin/audit', '/admin/financial-settings', '/admin/policies'], Shell: SystemShell },
];

function ModuleFrame({ pathname, children }: { pathname: string; children: React.ReactNode }) {
  for (const rule of FRAME_RULES) {
    if (rule.prefixes.some((p) => pathname === p || pathname.startsWith(p + '/'))) {
      const Shell = rule.Shell;
      return <Shell>{children}</Shell>;
    }
  }
  return <>{children}</>;
}

// The FabricShell filters its menu by the nav tree's section module
// codes. The portal grants use the same registry at a finer grain;
// keep only the codes the tree's sections actually carry, and fail
// open (null = show everything) when no section code survives the
// mapping, so a grants-vocabulary gap can never hide the admin from
// a staff member. Owners bypass filtering entirely (handled below).
const SECTION_MODULE_CODES = new Set(
  ADMIN_NAV_TREE.map((s) => s.module).filter((m): m is ModuleCode => !!m),
);

export default function AdminLayout({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const pathname = usePathname() ?? '';
// eslint-disable-next-line react-hooks/set-state-in-effect
  const [hasHydrated, setHasHydrated] = useState(false);
  const {
    currentUser,
    setActiveSection,
    activeModal,
    setActiveModal,
  } = useAppStore();

  // Shell locations = the ACTIVE tenant's real tenant_locations.
  // (Kept from the imported layout: portal pages read locations from
  // the store even though the imported header that displayed them is
  // retired.)
  useTenantLocations('admin');

  // Navigate to a section — updates state AND routes to the URL
  const navigate = (section: DawgNavSection) => {
    setActiveSection(section);
    router.push(`/admin/${section}`);
  };

  // Wait for Zustand persist to hydrate from localStorage
  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
// eslint-disable-next-line react-hooks/set-state-in-effect
    const unsub = useAppStore.persist.onFinishHydration(() => setHasHydrated(true));
// eslint-disable-next-line react-hooks/set-state-in-effect
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (useAppStore.persist.hasHydrated()) setHasHydrated(true);
    return unsub;
  }, []);

  // Auth gate — STALE-WHILE-REVALIDATE. The persisted user (localStorage)
  // paints the shell INSTANTLY; the server session (/api/auth/portal-session,
  // pawz_session cookie) is the single source of truth and reconciles in the
  // background: a stale cached user is replaced by the server's answer, and
  // no server session at all sends the visitor to the Admin door — never the
  // public site. The shell NEVER waits on the network: only a first visit
  // with no cached user shows the static skeleton frame while the one check
  // runs.
  const session = useSessionQuery((serverUser) => {
    if (serverUser) {
      useAppStore.getState().setUser(serverUser);
    } else {
      useAppStore.getState().setUser(null);
      router.replace('/admin-login');
    }
  });

  // Scope enforcement — only after the server session has spoken.
  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (!session.isResolved) return;
    const user = session.user;
    if (!user) {
      router.replace('/admin-login');
      return;
    }
    if (user.role === 'groomer') {
      router.replace('/employee/dashboard');
      return;
    }
    if (user.role === 'customer') {
      router.replace('/customer/dashboard');
      return;
    }
    // Seller employees resolve role='admin' with a seller membership —
    // they are NOT real admins and belong in THEIR portal, never the admin OS.
    if (
      user.role === 'admin' &&
      ['seller', 'seller', 'reception'].includes(String(user.membershipRole || '').toLowerCase())
    ) {
      router.replace('/seller/dashboard');
      return;
    }
  }, [session.isResolved, session.user, router]);

  // Module permissions — real grants from public.portal_module_permissions,
  // fetched in the same pattern as the switchable tenants above. The roster
  // lookup finds the portal_users row for the current user (auth user id,
  // falling back to email), then the detail fetch returns their
  // modulePermissions map plus is_owner.
  //
  // FAIL OPEN: allowedModules stays null when the fetch can't complete
  // (network, table missing, no portal row) — the shell then shows
  // everything instead of locking an admin out. A successful fetch with an
  // empty grant set is real data and IS applied (deny). Owner bypasses.
  const [allowedModules, setAllowedModules] = useState<string[] | null>(null);
  const [isOwner, setIsOwner] = useState(false);
  useEffect(() => {
    let cancelled = false;
    const user = session.user || currentUser;
    if (!user?.id) return;
    (async () => {
      try {
        const listRes = await fetch('/api/admin/users/permissions?list=1', { cache: 'no-store' });
        if (!listRes.ok) return;
        const listJson = await listRes.json().catch(() => ({}));
        const roster: any[] = listJson.roster || [];
        const row =
          roster.find((r: any) => r.user_id === user.id) ||
          roster.find((r: any) => (r.email || '').toLowerCase() === (user.email || '').toLowerCase());
        if (!row) return; // no portal_users row for this user → fail open
        const dRes = await fetch(
          `/api/admin/users/permissions?portalUserId=${encodeURIComponent(row.id)}`,
          { cache: 'no-store' },
        );
        if (!dRes.ok) return;
        const dJson = await dRes.json().catch(() => ({}));
        const detail = dJson.detail;
        if (!detail || cancelled) return;
        if (detail.is_owner || detail.role_type === 'owner') {
          setIsOwner(true);
          return; // owner bypass — null grants mean "everything"
        }
        const perms: Record<string, string> = detail.modulePermissions || {};
        setAllowedModules(
          Object.entries(perms)
            .filter(([, level]) => level && level !== 'none')
            .map(([key]) => key),
        );
      } catch { /* fail open — shell shows everything */ }
    })();
    return () => { cancelled = true; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session.user?.id, currentUser?.id]);

  if (!hasHydrated || !currentUser || currentUser.role !== 'admin') {
    return <PortalShellSkeleton />;
  }

  // Appointment creation is a REAL write inside QuickActionModals
  // itself (it resolves the customer/service/groomer against the
  // live lists, then POSTs to /api/admin/crm/appointments, which inserts
  // the crm_appointments row plus its service join rows). Every
  // surface that paints appointments re-fetches that API — AppointmentsView
  // and the admin Calendar both load via fetchEnrichedAppointments — so
  // there is no local echo to update here; this seam only satisfies the
  // modal's callback contract. (The old handler fabricated a local row
  // with invented defaults — 'Coco', 'Sarah M.', '(214) 555-0000' — into
  // a store slice no surface paints; that fabrication is gone.)
  const handleAddAppointment = (_newAppt: Partial<AppointmentItem>) => {};

  // Customer creation is likewise a REAL write inside QuickActionModals
  // itself (action 'crm_add_customer' to /api/admin/crm/actions inserts
  // the crm_customers row). CustomersView self-fetches the directory
  // endpoint and never paints the store's customers slice, so there is
  // no local echo to update here; this seam only satisfies the modal's
  // callback contract.
  const handleAddCustomer = (_newCust: Partial<Customer>) => {};

  // FabricShell menu filter: owner and fail-open states pass null
  // (show everything); otherwise the section-level codes the user's
  // grants carry. If none of the grants map to a section code, fail
  // open rather than render an empty menu.
  const shellAllowedModules: ModuleCode[] | null = (() => {
    if (isOwner || allowedModules === null) return null;
    const mapped = allowedModules.filter((k): k is ModuleCode =>
      SECTION_MODULE_CODES.has(k as ModuleCode),
    );
    return mapped.length > 0 ? mapped : null;
  })();

  return (
    <QuickActionProvider>
    <TenantSubscriptionGate />
    <FabricShell
      allowedModules={shellAllowedModules}
      email={currentUser.email ?? null}
      role={isOwner ? 'Platform Admin' : currentUser.role ?? null}
    >
      <ModuleFrame pathname={pathname}>{children}</ModuleFrame>
    </FabricShell>

      <QuickActionModals
        activeModal={activeModal}
        onClose={() => setActiveModal(null)}
        onSaveAppointment={handleAddAppointment}
        onSaveCustomer={handleAddCustomer}
        onNavigateSection={navigate}
      />

      {/* The imported pawz Sidebar + Header + PortalChildrenNav were
          retired by the shell unification above (owner order
          2026-10-31): the pages now render under the owner's
          FabricShell with per-module frames. The components stay on
          disk (preservation) — other portals still mount them. */}
    </QuickActionProvider>
  );
}

// Type imports for handlers
import type { AppointmentItem, Customer, DawgNavSection } from '@/lib/types';
