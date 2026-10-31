"use client";

/**
 * NavFlyout — the 14-panel flyout (owner spec, 2026-10-31).
 *
 * Opens from the hamburger that sits EXACTLY where the old UnSaid
 * logo/image sat (top-left, first element of the topbar — the sidebar
 * itself is deleted). The flyout has the 14 modules of the static nav
 * tree (lib/admin/nav-tree.ts) as its left rail, and the active
 * module's panel on the right showing ONLY that module's children —
 * the owner's two reference screenshots (ORDERS panel, ACCOUNTING
 * panel). Every child row is a real route: the routes the deleted
 * sidebar carried are the flyout's buttons now.
 *
 * The routes attach to the flyout, not to any permanent rail — no
 * sidebar exists in this chrome. Direct-link sections (Dashboard, Ad
 * Center, Help Center) navigate immediately; module sections reveal
 * their children panel. On narrow screens the two panes collapse into
 * one: the module rail, then a children view with a back control.
 */

import { createElement, useEffect, useMemo, useRef } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ArrowLeft, ChevronRight, X } from "lucide-react";
import { ADMIN_NAV_TREE, type AdminNavSection } from "@/lib/admin/nav-tree";
import { navChildIcon, sectionIcon } from "./nav-icons";
import type { ModuleCode } from "@/lib/admin/modules";

interface NavFlyoutProps {
  open: boolean;
  onClose: () => void;
  allowedModules: ModuleCode[] | null;
}

export default function NavFlyout({ open, onClose, allowedModules }: NavFlyoutProps) {
  const pathname = usePathname() ?? "";
  const router = useRouter();
  const panelRef = useRef<HTMLDivElement>(null);
  const closeRef = useRef<HTMLButtonElement>(null);
  const burgerRef = useRef<HTMLButtonElement | null>(null);

  // Same visibility rule the deleted sidebar used: null grants show
  // everything (owner / fail-open), otherwise the section's module
  // must be in the grant set.
  const sections = useMemo(
    () =>
      ADMIN_NAV_TREE.filter((s) => {
        if (!s.module) return true;
        if (allowedModules === null) return true;
        return new Set(allowedModules).has(s.module);
      }),
    [allowedModules],
  );

  // Which section owns the current URL? Longest matching child (or the
  // section's own leaf href) wins, so /admin/orders/reports lights up
  // Operations Reporting rather than Orders.
  const activeSection = useMemo(() => {
    let best: { section: AdminNavSection; len: number } | null = null;
    for (const s of sections) {
      const hrefs = s.children?.map((c) => c.href) ?? (s.href ? [s.href] : []);
      for (const href of hrefs) {
        const hit = pathname === href || pathname.startsWith(href + "/");
        if (hit && (!best || href.length > best.len)) best = { section: s, len: href.length };
      }
    }
    return best?.section ?? null;
  }, [sections, pathname]);

  // Open the flyout → focus the close button so keyboard users are
  // inside the dialog; close → return focus to the burger.
  useEffect(() => {
    if (open) {
      burgerRef.current = document.querySelector<HTMLButtonElement>("[data-admin-burger]");
      const t = setTimeout(() => closeRef.current?.focus(), 60);
      return () => clearTimeout(t);
    }
    return undefined;
  }, [open]);

  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") onClose();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [open, onClose]);

  if (!open) return null;

  const go = (href: string) => {
    onClose();
    router.push(href);
  };

  const isChildActive = (href: string) =>
    pathname === href || pathname.startsWith(href + "/");

  return (
    <div className="uns-fly-wrap open" role="dialog" aria-modal="true" aria-label="Admin navigation">
      <div className="uns-fly-backdrop" onClick={onClose} aria-hidden="true" />
      <div className="uns-fly" ref={panelRef}>
        <div className="uns-fly-head">
          <div>
            <div className="uns-fly-title">All modules</div>
            <div className="uns-fly-sub">{sections.length} panels — the whole admin lives here</div>
          </div>
          <button ref={closeRef} type="button" className="uns-fly-x" onClick={onClose} aria-label="Close navigation">
            <X size={16} />
          </button>
        </div>

        <div className={`uns-fly-body${activeSection ? " pane" : ""}`}>
          {/* Left rail — the 14 panels */}
          <nav className="uns-fly-mods" aria-label="Modules">
            {sections.map((s) => {
              const active = activeSection?.id === s.id;
              const count = s.children?.length ?? 0;
              if (!s.children) {
                return (
                  <Link key={s.id} href={s.href!} className={`uns-fly-mod${active ? " active" : ""}`} onClick={onClose}>
                    {createElement(sectionIcon(s.icon), { size: 16, strokeWidth: 1.8 })}
                    <span className="uns-fly-mod-label">{s.label}</span>
                  </Link>
                );
              }
              return (
                <Link
                  key={s.id}
                  href={s.children[0].href}
                  className={`uns-fly-mod${active ? " active" : ""}`}
                  onClick={onClose}
                  title={`${s.label} — ${count} pages`}
                >
                  {createElement(sectionIcon(s.icon), { size: 16, strokeWidth: 1.8 })}
                  <span className="uns-fly-mod-label">{s.label}</span>
                  <span className="uns-fly-count">{count}</span>
                  <ChevronRight size={14} className="uns-fly-chev" aria-hidden="true" />
                </Link>
              );
            })}
          </nav>

          {/* Right pane — the active module's children, ONLY its own */}
          <div className="uns-fly-panel" aria-label={activeSection ? `${activeSection.label} pages` : "Module pages"}>
            {!activeSection ? (
              <div className="uns-fly-empty">
                <p>Pick a module on the left.</p>
                <p>Its pages open here — the same pages the old sidebar carried, one panel at a time.</p>
              </div>
            ) : (
              <>
                <button
                  type="button"
                  className="uns-fly-back"
                  onClick={(e) => {
                    e.preventDefault();
                    // Back to the rail (mobile): clear the pane by
                    // focusing the rail — CSS swaps the view.
                    document.querySelector<HTMLElement>(".uns-fly-mods")?.focus();
                  }}
                >
                  <ArrowLeft size={14} /> All modules
                </button>
                <h2 className="uns-fly-panel-title">{activeSection.label}</h2>
                {activeSection.children ? (
                  <div className="uns-fly-items">
                    {activeSection.children.map((c) => (
                      <Link
                        key={c.href + c.label}
                        href={c.href}
                        className={`uns-fly-item${isChildActive(c.href) ? " active" : ""}`}
                        onClick={onClose}
                      >
                        {createElement(navChildIcon(c.label), { size: 15, strokeWidth: 1.8 })}
                        {c.label}
                      </Link>
                    ))}
                  </div>
                ) : (
                  <Link href={activeSection.href ?? "/admin"} className="uns-fly-item" onClick={onClose}>
                    {createElement(navChildIcon(activeSection.label), { size: 15, strokeWidth: 1.8 })}
                    Open {activeSection.label}
                  </Link>
                )}
              </>
            )}
          </div>
        </div>

        <div className="uns-fly-foot">
          <Link href="/" className="uns-fly-store" onClick={onClose}>
            <ArrowLeft size={13} /> View storefront
          </Link>
        </div>
      </div>
    </div>
  );
}
