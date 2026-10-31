"use client";

import { useState } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  LayoutGrid, Palette, Users, Package, Landmark, Store, ShieldCheck, LifeBuoy,
  BarChart3, ShoppingBag, Globe, UserCog, Settings, ChevronDown, ArrowLeft,
  Megaphone,
  type LucideIcon,
} from "lucide-react";
import { ADMIN_NAV_TREE } from "@/lib/admin/nav-tree";
import type { ModuleCode } from "@/lib/admin/modules";

const ICONS: Record<string, LucideIcon> = {
  LayoutGrid, Palette, Users, Package, Landmark, Store, ShieldCheck, LifeBuoy,
  BarChart3, ShoppingBag, Globe, UserCog, Settings, Megaphone,
};

/**
 * Admin sidebar — renders the STATIC tree from lib/admin/nav-tree.ts
 * (never database-rendered). `allowedModules === null` means the user
 * sees everything (platform admin / owner, or the shell failed open);
 * otherwise sections whose module is not in the set are hidden.
 */
export default function AdminSidebar({
  allowedModules,
}: {
  allowedModules: ModuleCode[] | null;
}) {
  const pathname = usePathname();
  const allowed = allowedModules === null ? null : new Set(allowedModules);
  const [open, setOpen] = useState<Record<string, boolean>>({});

  const isActive = (href: string) =>
    href === "/admin" ? pathname === "/admin" : pathname === href || pathname.startsWith(href + "/");

  const sections = ADMIN_NAV_TREE.filter(
    (s) => !s.module || allowed === null || allowed.has(s.module),
  );

  return (
    <aside className="adm-sidebar">
      <div className="adm-brand">
        <div className="adm-brandmark">U</div>
        <div>
          <div className="adm-brand-name">UnSaid</div>
          <div className="adm-brand-sub">Admin</div>
        </div>
      </div>
      <nav className="adm-nav">
        {sections.map((s) => {
          const Icon = ICONS[s.icon] ?? LayoutGrid;
          if (!s.children) {
            return (
              <div className="adm-nav-section" key={s.id}>
                <Link href={s.href!} className={`adm-nav-leaf${isActive(s.href!) ? " active" : ""}`}>
                  <Icon size={17} strokeWidth={1.8} />
                  {s.label}
                </Link>
              </div>
            );
          }
          const sectionActive = s.children.some((c) => isActive(c.href));
          const expanded = open[s.id] ?? sectionActive;
          return (
            <div className="adm-nav-section" key={s.id}>
              <button
                type="button"
                className={`adm-nav-section-btn${sectionActive ? " active" : ""}`}
                onClick={() => setOpen((o) => ({ ...o, [s.id]: !expanded }))}
                aria-expanded={expanded}
              >
                <Icon size={17} strokeWidth={1.8} />
                {s.label}
                <ChevronDown size={14} className={`adm-nav-chev${expanded ? " open" : ""}`} />
              </button>
              {expanded && (
                <div className="adm-nav-children">
                  {s.children.map((c) => (
                    <Link
                      key={c.href + c.label}
                      href={c.href}
                      className={`adm-nav-item${isActive(c.href) ? " active" : ""}`}
                    >
                      {c.label}
                    </Link>
                  ))}
                </div>
              )}
            </div>
          );
        })}
      </nav>
      <div className="adm-side-foot">
        <Link href="/" style={{ display: "inline-flex", alignItems: "center", gap: 6 }}>
          <ArrowLeft size={13} /> View storefront
        </Link>
      </div>
    </aside>
  );
}
