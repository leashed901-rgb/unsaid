"use client";

/**
 * AdminLayout — the ONE chrome for the UnSaid admin OS.
 *
 * Owner spec (dropship e-commerce, two-portal model: admin + customer):
 *   • Topbar with a hamburger button (NO brand logo, NO Learn / POS /
 *     Marketplace pills — those were retired AAPAWZ vocabulary).
 *   • Hamburger opens a mega-menu FLYOUT: one card per module, each
 *     card routes directly to that module's page. Design Studio
 *     (Konva) is a first-class card.
 *   • Workspace TABS strip: browser-style tabs that open as you
 *     navigate. The active tab is highlighted; clicking a tab
 *     routes back to it. The Dashboard tab is always present.
 *   • Single content frame — no double sidebar. Module pages
 *     render their own on-page navigation; this layout is the
 *     one and only shell.
 *
 * Lean by design: no FabricShell / module-shell / nav-tree imports
 * (those were the heavy modules that OOM'd the 4GB sandbox). This
 * file is self-contained — the module list is a static array wired
 * to the real routes that exist under /admin/*.
 */

import { useEffect, useState, useCallback, useRef } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  Menu,
  X,
  LayoutDashboard,
  Package,
  ShoppingCart,
  Users,
  Layers,
  Palette,
  FolderTree,
  ArrowLeft,
} from "lucide-react";
import "./admin.css";

// ── Module registry ────────────────────────────────────────────────
// Every entry routes to a REAL page that exists under src/app/admin/*.
// No Learn, no POS, no Marketplace — those portals don't exist in the
// two-portal dropship model. Design Studio (Konva) is included.
type AdminModule = {
  href: string;
  label: string;
  blurb: string;
  icon: typeof LayoutDashboard;
};

const MODULES: AdminModule[] = [
  {
    href: "/admin",
    label: "Dashboard",
    blurb: "KPIs, revenue, recent orders — the admin home.",
    icon: LayoutDashboard,
  },
  {
    href: "/admin/products",
    label: "Products",
    blurb: "The catalog — every product you sell.",
    icon: Package,
  },
  {
    href: "/admin/orders",
    label: "Orders",
    blurb: "Order flow, fulfillment, status.",
    icon: ShoppingCart,
  },
  {
    href: "/admin/customers",
    label: "Customers",
    blurb: "The customer directory and their history.",
    icon: Users,
  },
  {
    href: "/admin/collections",
    label: "Collections",
    blurb: "Group products into shoppable collections.",
    icon: Layers,
  },
  {
    href: "/admin/studio",
    label: "Design Studio",
    blurb: "Place artwork on products — the Konva canvas.",
    icon: Palette,
  },
  {
    href: "/admin/studio/collection-builder",
    label: "Collection Builder",
    blurb: "Assemble designs into a publishable collection.",
    icon: FolderTree,
  },
];

// Quick lookup: href → module label (for tab titles + active states).
const MODULE_BY_HREF = new Map(MODULES.map((m) => [m.href, m]));

// Resolve a pathname to its module label. Falls back to the raw path
// segment so deep routes (e.g. /admin/orders/123) still show a sane
// tab title tied to their parent module.
function labelForPath(pathname: string): string {
  const exact = MODULE_BY_HREF.get(pathname);
  if (exact) return exact.label;
  // Walk the modules longest-first so /admin/studio/collection-builder
  // matches the Collection Builder module, not Design Studio.
  const sorted = [...MODULES].sort((a, b) => b.href.length - a.href.length);
  for (const m of sorted) {
    if (pathname === m.href || pathname.startsWith(m.href + "/")) {
      // For deep routes under a module, show "Module / segment".
      const rest = pathname.slice(m.href.length + 1);
      if (rest) {
        return `${m.label} / ${rest.split("/")[0]}`;
      }
      return m.label;
    }
  }
  return pathname;
}

// ── Workspace tab ──────────────────────────────────────────────────
type Tab = { id: string; href: string; label: string };

const DASHBOARD_TAB: Tab = {
  id: "tab-dashboard",
  href: "/admin",
  label: "Dashboard",
};

export default function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const pathname = usePathname();
  const router = useRouter();
  const [flyoutOpen, setFlyoutOpen] = useState(false);
  const [tabs, setTabs] = useState<Tab[]>([DASHBOARD_TAB]);
  const [activeTabId, setActiveTabId] = useState<string>(DASHBOARD_TAB.id);
  const [overflowOpen, setOverflowOpen] = useState(false);
  const MAX_TABS = 12;
  const flyoutRef = useRef<HTMLDivElement | null>(null);
  const overflowRef = useRef<HTMLDivElement | null>(null);

  // ── Sync tabs + active state with the current route ──────────────
  // Whenever the pathname changes, ensure a tab exists for it and mark
  // it active. This is the "navigation opens a tab" behavior. The
  // Dashboard tab is permanent (cannot be closed).
  useEffect(() => {
    const label = labelForPath(pathname);
    const existing = tabs.find((t) => t.href === pathname);
    if (existing) {
      // Update the label in case a deep route resolved differently.
      if (existing.label !== label) {
        setTabs((prev) =>
          prev.map((t) => (t.id === existing.id ? { ...t, label } : t)),
        );
      }
      setActiveTabId(existing.id);
      return;
    }
    // New route — open a tab (respecting the max cap).
    const newTab: Tab = {
      id: `tab-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
      href: pathname,
      label,
    };
    setTabs((prev) => {
      const next = [...prev, newTab];
      // Cap: drop the oldest NON-dashboard, non-active tab when over cap.
      if (next.length > MAX_TABS) {
        const idx = next.findIndex(
          (t) => t.id !== DASHBOARD_TAB.id && t.href !== pathname,
        );
        if (idx >= 0) next.splice(idx, 1);
      }
      return next;
    });
    setActiveTabId(newTab.id);
  }, [pathname]);

  // ── Close flyout on Escape + outside-click ───────────────────────
  useEffect(() => {
    if (!flyoutOpen) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") setFlyoutOpen(false);
    };
    const onClick = (e: MouseEvent) => {
      const target = e.target as Node;
      if (
        flyoutRef.current &&
        !flyoutRef.current.contains(target) &&
        !(e.target as HTMLElement).closest("[data-flyout-trigger]")
      ) {
        setFlyoutOpen(false);
      }
    };
    document.addEventListener("keydown", onKey);
    document.addEventListener("mousedown", onClick);
    return () => {
      document.removeEventListener("keydown", onKey);
      document.removeEventListener("mousedown", onClick);
    };
  }, [flyoutOpen]);

  // ── Close overflow menu on outside click ─────────────────────────
  useEffect(() => {
    if (!overflowOpen) return;
    const onClick = (e: MouseEvent) => {
      if (
        overflowRef.current &&
        !overflowRef.current.contains(e.target as Node)
      ) {
        setOverflowOpen(false);
      }
    };
    document.addEventListener("mousedown", onClick);
    return () => document.removeEventListener("mousedown", onClick);
  }, [overflowOpen]);

  // ── Navigate to a module (from the flyout) ───────────────────────
  const go = useCallback(
    (href: string) => {
      setFlyoutOpen(false);
      router.push(href);
    },
    [router],
  );

  // ── Close a tab (unless it's the Dashboard or the active route) ──
  const closeTab = useCallback(
    (tab: Tab) => {
      if (tab.id === DASHBOARD_TAB.id) return; // Dashboard is permanent
      if (tab.href === pathname) return; // can't close the tab you're on
      setTabs((prev) => prev.filter((t) => t.id !== tab.id));
    },
    [pathname],
  );

  // Split tabs into visible (first 8) + overflow when many are open.
  const VISIBLE_CAP = 8;
  const visibleTabs = tabs.slice(0, VISIBLE_CAP);
  const overflowTabs = tabs.slice(VISIBLE_CAP);

  return (
    <div className="fabric-admin">
      {/* ── Topbar ───────────────────────────────────────────────── */}
      <header className="fabric-topnav">
        {/* Hamburger — opens the mega-menu flyout. NO brand logo. */}
        <button
          type="button"
          className="fabric-hamburger"
          data-flyout-trigger
          aria-label="Open admin menu"
          aria-expanded={flyoutOpen}
          onClick={() => setFlyoutOpen((v) => !v)}
        >
          {flyoutOpen ? <X size={20} /> : <Menu size={20} />}
        </button>

        {/* Breadcrumb — the active module name, no logo. */}
        <div className="fabric-crumb">
          <span className="fabric-crumb-label">
            {labelForPath(pathname)}
          </span>
        </div>

        <div className="fabric-topnav-spacer" />

        {/* Back to storefront */}
        <Link href="/" className="fabric-topnav-link" title="Storefront">
          <ArrowLeft size={15} />
          <span>Storefront</span>
        </Link>
      </header>

      {/* ── Mega-menu flyout ─────────────────────────────────────── */}
      {flyoutOpen && (
        <div className="fabric-flyout" ref={flyoutRef} role="dialog" aria-label="Admin navigation">
          <div className="fabric-flyout-head">
            <span className="fabric-flyout-title">Modules</span>
            <button
              type="button"
              className="fabric-flyout-close"
              aria-label="Close menu"
              onClick={() => setFlyoutOpen(false)}
            >
              <X size={18} />
            </button>
          </div>
          <div className="fabric-flyout-grid">
            {MODULES.map((m) => {
              const Icon = m.icon;
              const isActive =
                pathname === m.href || pathname.startsWith(m.href + "/");
              return (
                <button
                  key={m.href}
                  type="button"
                  className={`fabric-module-card${isActive ? " is-active" : ""}`}
                  onClick={() => go(m.href)}
                >
                  <span className="fabric-module-icon">
                    <Icon size={18} />
                  </span>
                  <span className="fabric-module-name">{m.label}</span>
                  <span className="fabric-module-blurb">{m.blurb}</span>
                </button>
              );
            })}
          </div>
        </div>
      )}

      {/* ── Workspace tabs ───────────────────────────────────────── */}
      <nav className="fabric-tabs" aria-label="Workspace tabs">
        <div className="fabric-tabs-scroll">
          {visibleTabs.map((tab) => {
            const isActive = tab.id === activeTabId;
            const isDashboard = tab.id === DASHBOARD_TAB.id;
            return (
              <div
                key={tab.id}
                className={`fabric-tab${isActive ? " is-active" : ""}`}
              >
                <button
                  type="button"
                  className="fabric-tab-btn"
                  onClick={() => router.push(tab.href)}
                  title={tab.href}
                >
                  {tab.label}
                </button>
                {!isDashboard && (
                  <button
                    type="button"
                    className="fabric-tab-close"
                    aria-label={`Close ${tab.label} tab`}
                    onClick={(e) => {
                      e.stopPropagation();
                      closeTab(tab);
                    }}
                  >
                    <X size={12} />
                  </button>
                )}
              </div>
            );
          })}
        </div>
        {overflowTabs.length > 0 && (
          <div className="fabric-tabs-overflow" ref={overflowRef}>
            <button
              type="button"
              className="fabric-tabs-overflow-btn"
              aria-label="More tabs"
              onClick={() => setOverflowOpen((v) => !v)}
            >
              <Menu size={14} />
              <span>{overflowTabs.length} more</span>
            </button>
            {overflowOpen && (
              <div className="fabric-tabs-overflow-menu">
                {overflowTabs.map((tab) => (
                  <button
                    key={tab.id}
                    type="button"
                    className="fabric-tabs-overflow-item"
                    onClick={() => {
                      setOverflowOpen(false);
                      router.push(tab.href);
                    }}
                  >
                    {tab.label}
                  </button>
                ))}
              </div>
            )}
          </div>
        )}
      </nav>

      {/* ── Content — the ONE frame, no double sidebar ──────────── */}
      <main className="fabric-main">{children}</main>
    </div>
  );
}
