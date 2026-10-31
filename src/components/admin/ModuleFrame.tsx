"use client";

/**
 * ModuleFrame — the on-page module sidebar, rebuilt on the admin's OWN
 * teal design system (.adm-* in admin.css), 2026-10-31.
 *
 * The owner's standard (reference images): every admin page carries a
 * 240px WHITE interior sidebar fixed to the left rail, with the module's
 * name as an uppercase section header and ONLY that module's children
 * as nav leaves. The active leaf is the teal-tinted .adm-nav-leaf.active
 * (#007c7d system) — NOT the purple .mframe-* rail this used to be.
 *
 * Content sits in .adm-main > .adm-content beside the rail and runs the
 * full width of that column (no 1400px cap) so module tables keep their
 * real dimensions. Routes outside any module (dashboard, studio,
 * accounting) render bare — the flyout is their navigation; accounting
 * self-frames via its own directory layout.
 */

import Link from "next/link";
import { createElement } from "react";
import { usePathname } from "next/navigation";
import { ADMIN_NAV_TREE, type AdminNavSection } from "@/lib/admin/nav-tree";
import { navChildIcon } from "./nav-icons";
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

  if (!match) {
    // No owning section (dashboard root, ad center, help) — bare content.
    return (
      <main className="adm-main">
        <div className="adm-content adm-content-flush">{children}</div>
      </main>
    );
  }

  const { section } = match;

  return (
    <div className="adm-shell mframe-shell">
      <aside className="adm-sidebar mframe-side" aria-label={`${section.label} pages`}>
        <div className="mframe-section-head">{section.label}</div>
        <nav className="adm-nav mframe-nav">
          <div className="adm-nav-section">
            {section.children?.map((child) => {
              const active =
                pathname === child.href || pathname.startsWith(child.href + "/");
              return (
                <Link
                  key={child.href + child.label}
                  href={child.href}
                  className={`adm-nav-leaf${active ? " active" : ""}`}
                  aria-current={active ? "page" : undefined}
                >
                  {createElement(navChildIcon(child.label), { size: 16, strokeWidth: 1.8, "aria-hidden": true })}
                  <span>{child.label}</span>
                </Link>
              );
            })}
          </div>
        </nav>
      </aside>
      <main className="adm-main mframe-main">
        <div className="adm-content adm-content-flush">{children}</div>
      </main>
    </div>
  );
}
