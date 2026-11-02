'use client';

// ============================================================================
// ViewHeader — the page header every Dashboard-domain view carries in the
// owner's DASHBOARD_VIEW.html: tenant breadcrumb (ManageKube LLC — Unsaid
// / Dashboard / <group> / <view, last segment green>), the 28px title,
// the optional subtitle, and the view's action buttons on the right.
// Shared by the seven dashboard views so the chrome is identical across
// them; content below the header is each view's own.
// ============================================================================

import type { ReactNode } from "react";

export function ViewHeader({
  group,
  view,
  title,
  sub,
  children,
}: {
  group: string;
  view: string;
  title: ReactNode;
  sub?: string;
  children?: ReactNode;
}) {
  return (
    <div className="flex flex-col gap-1">
      <div className="flex items-center gap-2 text-muted-foreground text-[11px] font-semibold">
        <span>ManageKube LLC — Unsaid</span>
        <span className="opacity-60">/</span>
        <span>Dashboard</span>
        <span className="opacity-60">/</span>
        <span>{group}</span>
        <span className="opacity-60">/</span>
        <span style={{ color: "#0a6400" }}>{view}</span>
      </div>
      <div className="flex items-center justify-between mt-1 flex-wrap gap-3">
        <div>
          <h1 className="text-[28px] leading-8 font-semibold tracking-tight text-foreground">{title}</h1>
          {sub ? <p className="text-muted-foreground text-sm mt-0.5">{sub}</p> : null}
        </div>
        {children ? <div className="flex items-center gap-2 flex-wrap">{children}</div> : null}
      </div>
    </div>
  );
}

export const money = (v: unknown) =>
  `$${Number(v ?? 0).toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

export function timeAgo(iso: string | null): string {
  if (!iso) return "";
  const then = new Date(iso).getTime();
  if (Number.isNaN(then)) return "";
  const mins = Math.max(1, Math.round((Date.now() - then) / 60000));
  if (mins < 60) return `${mins}m ago`;
  const hrs = Math.round(mins / 60);
  if (hrs < 24) return `${hrs}h ago`;
  const days = Math.round(hrs / 24);
  return `${days}d ago`;
}

export function initialsOf(text: string): string {
  const words = text.replace(/[^a-zA-Z ]/g, " ").split(/\s+/).filter(Boolean);
  return ((words[0]?.[0] ?? "?") + (words[1]?.[0] ?? "")).toUpperCase();
}
