"use client";

/**
 * AdminShell — the ONE admin chrome (built new to the owner's spec,
 * 2026-10-31). There is NO sidebar and NO brand logo anywhere in this
 * chrome — the old left rail and the "UnSaid / Admin OS" image+icon
 * block are deleted, not restyled.
 *
 *   • The HAMBURGER is the first element of the topbar — it sits
 *     EXACTLY where the UnSaid image and icon sat (top-left corner).
 *     It opens the 14-panel flyout (NavFlyout), and the routes the
 *     deleted sidebar carried are the flyout's buttons now.
 *   • Workspace tabs: every module you open gets a browser-style tab
 *     (persisted to localStorage, max 8). No Marketplace / POS / Learn
 *     pills — tabs are derived ONLY from the static nav tree.
 *   • Module pages frame themselves (ModuleFrame): a module page shows
 *     that module's name and ONLY that module's children on its
 *     on-page navigation — "only orders", "only account".
 *   • The studio route keeps the full viewport (its own chrome).
 *
 * Everything else you see (search slot, date, user chip, sign out)
 * lives in the topbar; the content wrapper classes (.f-view/.f-wrap)
 * are what the module pages already style against.
 */

import { useCallback, useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { LogOut, Menu, Search } from "lucide-react";
import { ADMIN_NAV_TREE, type AdminNavSection } from "@/lib/admin/nav-tree";
import { ModuleFrame } from "@/components/admin/ModuleFrame";
import NavFlyout from "@/components/admin/NavFlyout";
import TooltipHost from "@/components/admin/Tooltip";
import type { ModuleCode } from "@/lib/admin/modules";
import "./admin-chrome.css";

const TABS_KEY = "uns.admin.tabs.v1";
const MAX_TABS = 8;

/** Which nav section owns this URL? Longest matching href wins. */
function resolveSection(pathname: string, sections: AdminNavSection[]): AdminNavSection | null {
  let best: { section: AdminNavSection; len: number } | null = null;
  for (const s of sections) {
    const hrefs = s.children?.map((c) => c.href) ?? (s.href ? [s.href] : []);
    for (const href of hrefs) {
      const hit = pathname === href || pathname.startsWith(href + "/");
      if (hit && (!best || href.length > best.len)) best = { section: s, len: href.length };
    }
  }
  return best?.section ?? null;
}

/** The page label inside the section (longest matching child), if any. */
function resolvePageLabel(pathname: string, section: AdminNavSection | null): string | null {
  if (!section?.children) return null;
  let best: { label: string; len: number } | null = null;
  for (const c of section.children) {
    const hit = pathname === c.href || pathname.startsWith(c.href + "/");
    if (hit && (!best || c.href.length > best.len)) best = { label: c.label, len: c.href.length };
  }
  return best?.label ?? null;
}

export default function AdminShell({
  allowedModules,
  email,
  role,
  children,
}: {
  allowedModules: ModuleCode[] | null;
  email: string | null;
  role: string | null;
  children: React.ReactNode;
}) {
  const pathname = usePathname() ?? "/admin";
  const router = useRouter();
  const [flyoutOpen, setFlyoutOpen] = useState(false);
  const [tabIds, setTabIds] = useState<string[]>([]);
  const [today, setToday] = useState<string | null>(null);

  const sections = useMemo(
    () =>
      ADMIN_NAV_TREE.filter((s) => {
        if (!s.module) return true;
        if (allowedModules === null) return true;
        return new Set(allowedModules).has(s.module);
      }),
    [allowedModules],
  );

  const activeSection = useMemo(() => resolveSection(pathname, sections), [pathname, sections]);
  const activePageLabel = useMemo(
    () => resolvePageLabel(pathname, activeSection),
    [pathname, activeSection],
  );

  // Workspace tabs — persisted, max 8. The module you're in is always
  // a tab; opening a new module appends it (dropping the oldest
  // non-active tab when full).
  useEffect(() => {
    try {
      const raw = window.localStorage.getItem(TABS_KEY);
      if (raw) setTabIds(JSON.parse(raw) as string[]);
    } catch { /* fresh tab set */ }
  }, []);

  useEffect(() => {
    if (!activeSection) return;
    setTabIds((prev) => {
      const next = prev.includes(activeSection.id)
        ? prev
        : [...prev, activeSection.id].slice(-MAX_TABS);
      if (next.join("|") !== prev.join("|")) {
        try { window.localStorage.setItem(TABS_KEY, JSON.stringify(next)); } catch { /* ignore */ }
      }
      return next;
    });
  }, [activeSection]);

  // The date chip renders client-side only (locale strings differ
  // between server and client — avoid a hydration mismatch).
  useEffect(() => {
    setToday(
      new Date().toLocaleDateString("en-US", {
        weekday: "long",
        year: "numeric",
        month: "long",
        day: "numeric",
      }),
    );
  }, []);

  const closeTab = useCallback(
    (id: string) => {
      setTabIds((prev) => {
        const next = prev.filter((t) => t !== id);
        try { window.localStorage.setItem(TABS_KEY, JSON.stringify(next)); } catch { /* ignore */ }
        return next;
      });
      if (activeSection?.id === id) {
        const remaining = tabIds.filter((t) => t !== id);
        const fallback = sections.find((s) => s.id === remaining[remaining.length - 1]);
        router.push(fallback?.children?.[0]?.href ?? fallback?.href ?? "/admin");
      }
    },
    [activeSection, tabIds, sections, router],
  );

  const signOut = useCallback(async () => {
    try { await fetch("/api/auth/logout", { method: "POST" }); } catch { /* best effort */ }
    router.replace("/login");
  }, [router]);

  // Studio owns the full viewport (its own chrome) — no shell padding.
  const studioBare = pathname === "/admin/studio" || pathname.startsWith("/admin/studio/");

  return (
    <div className="fabric-admin">
      <header className="uns-topbar">
        {/* The hamburger — EXACTLY where the UnSaid image/icon sat. */}
        <button
          type="button"
          className="uns-burger"
          data-admin-burger
          onClick={() => setFlyoutOpen(true)}
          aria-haspopup="dialog"
          aria-expanded={flyoutOpen}
          aria-label="Open navigation — all modules"
          data-tip="Every module of the admin, one flyout. Your current module is highlighted."
        >
          <Menu size={18} strokeWidth={2.2} />
        </button>

        {/* Breadcrumb — Module › Page */}
        <nav className="uns-crumb" aria-label="Breadcrumb">
          {activeSection ? (
            <>
              <Link
                href={activeSection.children?.[0]?.href ?? activeSection.href ?? "/admin"}
                className="uns-crumb-mod"
              >
                {activeSection.label}
              </Link>
              {activePageLabel ? (
                <span className="uns-crumb-sep" aria-hidden="true">›</span>
              ) : null}
              {activePageLabel ? <b>{activePageLabel}</b> : null}
            </>
          ) : (
            <b>Admin</b>
          )}
        </nav>

        <div className="uns-topspacer" />

        <button type="button" className="uns-searchslot" aria-label="Search the admin (coming soon)">
          <Search size={14} />
          <span>Search</span>
          <kbd>⌘K</kbd>
        </button>

        {today ? (
          <div className="uns-date" title="Today">
            {today}
          </div>
        ) : null}

        <div className="uns-user" data-tip="Your admin identity and role.">
          <span className="uns-avatar" aria-hidden="true">
            {(email ?? "A").slice(0, 1).toUpperCase()}
          </span>
          <span className="uns-user-meta">
            <span className="uns-user-name">Sunny</span>
            {role ? <span className="uns-user-role">{role}</span> : null}
          </span>
        </div>

        <button
          type="button"
          className="uns-signout"
          onClick={signOut}
          data-tip="Sign out of the admin. Your open tabs will be right here when you sign back in."
        >
          <LogOut size={14} />
          <span className="uns-signout-label">Sign out</span>
        </button>
      </header>

      {/* Workspace tabs */}
      <div className="f-tabstrip" role="tablist" aria-label="Open modules">
        {tabIds.map((id) => {
          const section = sections.find((s) => s.id === id);
          if (!section) return null;
          const active = activeSection?.id === id;
          return (
            <Link
              key={id}
              role="tab"
              aria-selected={active}
              href={section.children?.[0]?.href ?? section.href ?? "/admin"}
              className={`f-tab${active ? " active" : ""}`}
            >
              <span className="f-tab-title">{section.label}</span>
              <button
                type="button"
                className="f-tab-x"
                aria-label={`Close ${section.label} tab`}
                onClick={(e) => {
                  e.preventDefault();
                  e.stopPropagation();
                  closeTab(id);
                }}
              >
                ×
              </button>
            </Link>
          );
        })}
      </div>

      {/* Content — module pages frame themselves inside ModuleFrame */}
      <main className={`f-view${studioBare ? " f-studio-bare" : ""}`}>
        {studioBare ? (
          children
        ) : (
          <div className="f-wrap">
            <ModuleFrame allowedModules={allowedModules}>{children}</ModuleFrame>
          </div>
        )}
      </main>

      <NavFlyout open={flyoutOpen} onClose={() => setFlyoutOpen(false)} allowedModules={allowedModules} />
      <TooltipHost />
    </div>
  );
}
