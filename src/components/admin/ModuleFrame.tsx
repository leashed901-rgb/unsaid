"use client";

/**
 * ModuleFrame — the SINGLE per-module framer (unified rebuild,
 * 2026-10-31). The ten per-module shell components this used to route
 * between are retired: ONE data-driven frame now reads the static nav
 * tree (lib/admin/nav-tree.ts) directly.
 *
 * What it does — the owner's on-page sidebar navigation spec: landing
 * on a module page shows that module's name and ONLY that module's
 * children as its on-page navigation (the owner's two reference
 * screenshots: the ORDERS page shows only the orders children, the
 * ACCOUNTING page shows only the accounting children). Routes outside
 * any module (the dashboard, the studio) render bare — the 14-panel
 * flyout is their navigation.
 *
 * Exceptions, on purpose:
 *   • /admin/accounting/* self-frames via its own directory layout
 *     (accounting/layout.tsx renders .acct-shell with the accounting
 *     nav) — no frame here, or accounting would show two sidebars.
 *   • /admin/studio/* is excluded — the studio owns the whole viewport
 *     with its own chrome (and AdminShell already renders it bare).
 */

import Link from "next/link";
import { createElement } from "react";
import { usePathname } from "next/navigation";
import { ADMIN_NAV_TREE, type AdminNavSection } from "@/lib/admin/nav-tree";
import { navChildIcon, sectionIcon } from "./nav-icons";
import type { ModuleCode } from "@/lib/admin/modules";
import "./module-frame.css";

const SKIP_SECTION_IDS = new Set(["studio", "accounting"]);

interface Match {
  section: AdminNavSection;
  activeHref: string;
}

function resolve(pathname: string, allowedModules: ModuleCode[] | null): Match | null {
  let best: { section: AdminNavSection; activeHref: string; len: number } | null = null;
  for (const section of ADMIN_NAV_TREE) {
    if (SKIP_SECTION_IDS.has(section.id)) continue;
    if (section.module && allowedModules !== null && !new Set(allowedModules).has(section.module))
      continue;
    if (!section.children) continue;
    for (const child of section.children) {
      const hit = pathname === child.href || pathname.startsWith(child.href + "/");
      if (hit && (!best || child.href.length > best.len)) {
        best = { section, activeHref: child.href, len: child.href.length };
      }
    }
  }
  return best ? { section: best.section, activeHref: best.activeHref } : null;
}

export function ModuleFrame({
  children,
  allowedModules = null,
}: {
  children: React.ReactNode;
  allowedModules?: ModuleCode[] | null;
}) {
  const pathname = usePathname() ?? "";
  const match = resolve(pathname, allowedModules);

  if (!match) return <>{children}</>;

  const { section, activeHref } = match;

  return (
    <div className="mframe">
      <aside className="mframe-side" aria-label={`${section.label} pages`}>
        <div className="mframe-title">
          {createElement(sectionIcon(section.icon), { size: 14, strokeWidth: 1.9, "aria-hidden": true })}
          {section.label}
        </div>
        <nav className="mframe-nav">
          {section.children?.map((child) => {
            const active =
              pathname === child.href || pathname.startsWith(child.href + "/");
            return (
              <Link
                key={child.href + child.label}
                href={child.href}
                className={`mframe-item${active ? " active" : ""}`}
                aria-current={active ? "page" : undefined}
              >
                {createElement(navChildIcon(child.label), { size: 15, strokeWidth: 1.8, "aria-hidden": true })}
                {child.label}
              </Link>
            );
          })}
        </nav>
      </aside>
      <div className="mframe-body">{children}</div>
    </div>
  );
}
