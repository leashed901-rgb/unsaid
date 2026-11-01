"use client";

/**
 * AdminShell — the ONE admin chrome, rebuilt on the admin's OWN teal
 * design system (.portal-theme / .adm-* in admin.css), 2026-10-31.
 *
 * The earlier purple .fabric-admin / .uns-* / .mframe-* chrome was a
 * second system laid over the teal one the pages already use — it is
 * retired. This chrome now carries the SAME teal #007c7d tokens the
 * module pages style against, so the topbar, the flyout cards, and the
 * ModuleFrame sidebar all read as one system with the tables.
 *
 *   • Topbar (.adm-topbar, 56px, teal accent): the HAMBURGER is the
 *     first element — it sits where the UnSaid image/icon sat (both
 *     deleted) and opens the 14-panel flyout (NavFlyout). Breadcrumb
 *     Module › Page, search slot, date, user chip, sign out.
 *   • Workspace tabs (.f-tabstrip): browser-style, persisted, max 8.
 *   • ModuleFrame renders the 240px teal .adm-sidebar (the module's
 *     children) + .adm-main content. Studio keeps the full viewport.
 */

import { useCallback, useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { LogOut, Menu, Search } from "lucide-react";
import { ADMIN_NAV_TREE, type AdminNavSection } from "@/lib/admin/nav-tree";
import { ModuleFrame } from "@/components/admin/ModuleFrame";
import NavFlyout from "@/components/admin/NavFlyout";
import AdminSearchPalette from "@/components/admin/AdminSearchPalette";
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
  const [searchOpen, setSearchOpen] = useState(false);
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

  // Workspace tabs — persisted, max 8.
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

  // Date chip renders client-side only (avoids hydration mismatch).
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

  // ⌘K / Ctrl-K opens the global search palette.
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        setSearchOpen((v) => !v);
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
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
    <div className="portal-theme uns-root">
      <header className="adm-topbar uns-topbar">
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

        <button
          type="button"
          className="uns-searchslot"
          aria-label="Search the admin (⌘K)"
          onClick={() => setSearchOpen(true)}
          data-tip="Search customers, orders, products, sellers — opens with ⌘K too."
        >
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

      {/* ModuleFrame renders the teal sidebar + content; studio is bare. */}
      {studioBare ? (
        <>{children}</>
      ) : (
        <ModuleFrame allowedModules={allowedModules}>{children}</ModuleFrame>
      )}

      <NavFlyout open={flyoutOpen} onClose={() => setFlyoutOpen(false)} allowedModules={allowedModules} />
      <AdminSearchPalette open={searchOpen} onClose={() => setSearchOpen(false)} />
      <TooltipHost />
    </div>
  );
}
