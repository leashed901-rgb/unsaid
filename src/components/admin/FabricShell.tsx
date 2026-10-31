"use client";

/**
 * FabricShell — the admin shell from Sunny's fabric workspace design
 * (fabric_business_workspace.html): NO sidebar. A 68px topbar (menu
 * trigger, breadcrumb, save status, user, sign out) over the workspace
 * tabs, with the active module's pages on a slim sub-strip. The full
 * system navigation lives in a slide-out mega menu off the topbar —
 * the owner removed the permanent 48px horizontal global nav because
 * it truncated the workspace, and the "fabric" brand block with it
 * (2026-10-30): the topbar carries no brand wordmark now. The studio
 * route gets the full viewport.
 *
 * Workspace tabs (Sunny's State-Memoized Virtual Window system):
 * navigation opens browser-style tabs inside the shell instead of
 * replacing the page. The entry page stays mounted as the "live"
 * tab; other tabs are frames (embed mode) that stay mounted while
 * hidden, so switching tabs never loses a half-filled form or a
 * scroll position. The tab set (not form contents) syncs to the
 * cloud per user and restores on any device. Max 15 tabs.
 * A BroadcastChannel relay refreshes background frames when data
 * changes in another tab (products published, orders pushed).
 *
 * Navigation data is the same STATIC tree the old sidebar rendered
 * (lib/admin/nav-tree.ts), filtered by the same module grants.
 * AdminSidebar/AdminTopbar remain in the tree, unrendered — nothing
 * is deleted.
 */

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { usePathname, useRouter } from "next/navigation";
import { LogOut, ArrowLeft, LifeBuoy, Menu, X } from "lucide-react";
import { ADMIN_NAV_TREE, type AdminNavSection } from "@/lib/admin/nav-tree";
import type { ModuleCode } from "@/lib/admin/modules";
import { onWorkspaceEvent } from "@/lib/workspace-bus";
import TooltipHost from "@/components/admin/Tooltip";

/** His global-nav order: business row, divider, studio + settings group. */
const GNAV_ORDER = [
  "dashboard",
  "crm",
  "orders",
  "inventory",
  "ecommerce",
  "accounting",
  "marketplace",
  "ads",
  "support",
  "analytics",
  "|",
  "studio",
  "trust-safety",
  "integrations",
  "website",
  "admin-users",
  "system",
  "help",
];

/** Plain-language explanations for the global nav (data-tip). One
 *  calm sentence each — what lives there, in the owner's words. */
const SECTION_TIPS: Record<string, string> = {
  dashboard: "Your shop at a glance — orders, money, and what needs your attention.",
  crm: "Your customers — their details, orders, notes, and follow-ups.",
  orders: "Orders, and everything after a sale: packing, inventory, products, purchasing, and shipping.",
  inventory: "Every product in your catalog with the stock tracked for it — and one click from any blank into the Design Studio.",
  ecommerce: "How your online shop itself is set up — collections, publishing, shipping, taxes, returns.",
  accounting: "The money books — invoices, bills, payments, refunds, taxes, and reports.",
  marketplace: "Your storefront's listings, orders, payments, and settings, gathered in one place.",
  ads: "The Ad Center — where advertisers sign in to run ads on your store.",
  support: "Help requests from customers and partners — read, answer, and resolve them here.",
  analytics: "Charts and reports — what's selling, and where your visitors come from.",
  studio: "Design Studio — place your artwork on products, then publish them to the shop.",
  "trust-safety": "Safety and fairness — identity checks, fraud review, disputes, and policies.",
  integrations: "Connections to outside services — your printing suppliers, social accounts, and secret keys.",
  website: "Your shop's website — its pages, words, and pictures (the CMS).",
  "admin-users": "Who can sign in to this admin, and what each person is allowed to do.",
  system: "Settings for the whole business — organization, brand, security, and system health.",
  help: "Help Center — plain-language guides for every part of this admin.",
};

/** Plain-language explanations for the module page strip, by href.
 *  Anything not listed falls back to a simple "opens this page" tip. */
const HREF_TIPS: Record<string, string> = {
  "/admin/orders": "Every order, newest first. Click an order to open it.",
  "/admin/fulfillment": "The packing queue — orders waiting to be picked, packed, and shipped.",
  "/admin/inventory": "How many of each item you have, and where it sits. Fix counts here.",
  "/admin/products": "Your product list — publish, hide, and edit products.",
  "/admin/shipping": "Shipping labels and tracking numbers for parcels.",
  "/admin/returns": "Items customers sent back, and what to do with each one.",
  "/admin/purchasing": "Buying stock and supplies from vendors — purchase orders live here.",
  "/admin/studio": "Open the Design Studio — artwork placed on products.",
  "/admin/collections": "Collections — groups of products shown together in the shop.",
  "/admin/crm": "Your full customer list, with the totals on top.",
  "/admin/crm/segments": "Groups of customers, like “VIPs” or “hasn't ordered in a while”.",
  "/admin/crm/leads": "People who showed interest but haven't bought yet.",
  "/admin/crm/automations": "Messages and tasks that run by themselves — like a thank-you email after an order.",
  "/admin/crm/dedupe": "Tidy-up tools — find and merge customers who appear twice.",
  "/admin/accounting/invoices": "Bills you send customers — create, send, and mark them paid.",
  "/admin/accounting/refunds": "Money given back to customers, and card disputes to answer.",
  "/admin/accounting/payments": "Money in and out — every payment recorded.",
  "/admin/accounting/taxes": "Sales tax collected and owed.",
  "/admin/accounting/reports/trial-balance": "Financial reports — profit & loss, balance sheet, and more.",
  "/admin/support": "Customer help requests waiting for an answer.",
  "/admin/support/reporting": "How the support desk is doing — answer times and solved tickets.",
  "/admin/support/config": "How the support desk is set up — departments, teams, and rules.",
  "/admin/integrations": "Connection health — suppliers, social accounts, partner portals.",
  "/admin/integrations/connections": "Add or replace the secret keys that connect Stripe, your suppliers, and your trackers.",
  "/admin/integrations/social": "Connect your social accounts so posts can go out for you.",
  "/admin/integrations/calendar": "Scheduled social posts, on a calendar.",
  "/admin/users": "People who can sign in to this admin.",
  "/admin/users/roles": "Roles decide what each person can see and change.",
  "/admin/users/invitations": "Invitations sent to people who haven't joined yet.",
  "/admin/system": "An overview of the whole system's settings and health.",
  "/admin/system/organization": "Your business's legal name, address, and contact details.",
  "/admin/system/brand": "Your logo, colors, and the name customers see.",
  "/admin/system/security": "Passwords and two-step sign-in (2FA) for the admin.",
  "/admin/website/cms": "Edit the words and pictures on your shop's pages.",
  "/admin/help": "Plain-language guides for everything in this admin.",
};

const MAX_TABS = 15;
const LIVE_ID = "tab_live";

interface WsTab {
  id: string;
  title: string;
  path: string;
  live?: boolean;
}

const frameSrc = (path: string) => `${path}${path.includes("?") ? "&" : "?"}embed=1`;

export default function FabricShell({
  embed,
  allowedModules,
  email,
  role,
  children,
}: {
  embed?: boolean;
  allowedModules: ModuleCode[] | null;
  email: string | null;
  role: string | null;
  children: React.ReactNode;
}) {
  const pathname = usePathname();
  const router = useRouter();
  const allowed = allowedModules === null ? null : new Set(allowedModules);

  const sections = ADMIN_NAV_TREE.filter(
    (s) => !s.module || allowed === null || allowed.has(s.module),
  );
  const byId = new Map(sections.map((s) => [s.id, s]));
  const ordered: (AdminNavSection | "|")[] = [];
  for (const id of GNAV_ORDER) {
    if (id === "|") {
      ordered.push("|");
    } else {
      const s = byId.get(id);
      if (s) {
        ordered.push(s);
        byId.delete(id);
      }
    }
  }
  for (const s of byId.values()) ordered.push(s);

  const titleForPath = (path: string): string => {
    let best: string | null = null;
    let bestLen = -1;
    for (const s of sections) {
      if (s.href && (path === s.href || path.startsWith(s.href + "/")) && s.href.length > bestLen) {
        best = s.label;
        bestLen = s.href.length;
      }
      for (const c of s.children ?? []) {
        if ((path === c.href || path.startsWith(c.href + "/")) && c.href.length > bestLen) {
          best = c.label;
          bestLen = c.href.length;
        }
      }
    }
    if (best) return best;
    if (path === "/admin") return "Dashboard";
    const seg = path.split("/").filter(Boolean).pop() ?? "Admin";
    return seg.charAt(0).toUpperCase() + seg.slice(1).replace(/-/g, " ");
  };

  /* ── Workspace tab state ─────────────────────────────────────── */
  const [tabs, setTabs] = useState<WsTab[]>([]);
  const [activeId, setActiveId] = useState<string | null>(null);
  const [restored, setRestored] = useState(false);
  const [notice, setNotice] = useState<string | null>(null);
  const [menuOpen, setMenuOpen] = useState(false);
  const iframeRefs = useRef<Map<string, HTMLIFrameElement>>(new Map());
  const saveTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const activeIdRef = useRef<string | null>(null);
  activeIdRef.current = activeId;

  // Client-side embed detection — the deterministic path for tab
  // frames (the middleware header is the server-render fast path).
  const [clientEmbed, setClientEmbed] = useState(false);
  useEffect(() => {
    if (new URLSearchParams(window.location.search).get("embed") === "1") setClientEmbed(true);
  }, []);

  // Mega menu: Esc closes it.
  useEffect(() => {
    if (!menuOpen) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") setMenuOpen(false);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [menuOpen]);

  const activeTab = tabs.find((t) => t.id === activeId) ?? tabs.find((t) => t.live) ?? null;
  const activePath = activeTab?.path ?? pathname;

  const flashNotice = (msg: string) => {
    setNotice(msg);
    setTimeout(() => setNotice((n) => (n === msg ? null : n)), 6000);
  };

  // Boot: the entry page becomes the live tab; cloud tabs restore.
  useEffect(() => {
    (async () => {
      const live: WsTab = { id: LIVE_ID, title: titleForPath(pathname), path: pathname, live: true };
      let initial: WsTab[] = [live];
      let initialActive = LIVE_ID;
      try {
        const res = await fetch("/api/admin/workspace-tabs");
        if (res.ok) {
          const d = await res.json();
          const cloud: WsTab[] = (d.tabs ?? [])
            .filter((t: any) => t.path && t.path !== pathname && t.id !== LIVE_ID)
            .map((t: any) => ({ id: String(t.id), title: String(t.title ?? "Tab"), path: String(t.path) }));
          initial = [live, ...cloud].slice(0, MAX_TABS);
          if (d.activeTabId && initial.some((t) => t.id === d.activeTabId)) initialActive = d.activeTabId;
        }
      } catch {
        /* offline — local tabs only */
      }
      setTabs(initial);
      setActiveId(initialActive);
      setRestored(true);
    })();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // The live tab follows real navigation inside its own page.
  useEffect(() => {
    setTabs((prev) =>
      prev.map((t) => (t.live ? { ...t, path: pathname, title: titleForPath(pathname) } : t)),
    );
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [pathname]);

  // Cloud sync (debounced) once restored.
  useEffect(() => {
    if (!restored) return;
    if (saveTimer.current) clearTimeout(saveTimer.current);
    saveTimer.current = setTimeout(() => {
      fetch("/api/admin/workspace-tabs", {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          activeTabId: activeId,
          tabs: tabs.map((t) => ({ id: t.id, title: t.title, path: t.path })),
        }),
      }).catch(() => undefined);
    }, 700);
  }, [tabs, activeId, restored]);

  // Cross-tab relay: refresh background frames when data changes.
  useEffect(
    () =>
      onWorkspaceEvent((e) => {
        const rules: Record<string, string[]> = {
          "products:changed": ["/admin/products", "/admin/collections", "/admin/ecommerce", "/admin/catalog"],
          "orders:changed": ["/admin/orders", "/admin/shipping"],
          "content:changed": ["/admin"],
        };
        const prefixes = rules[e.type];
        if (!prefixes) return;
        let refreshed = false;
        setTabs((cur) => {
          for (const t of cur) {
            if (!t.live && t.id !== activeIdRef.current && prefixes.some((p) => t.path.startsWith(p))) {
              const f = iframeRefs.current.get(t.id);
              if (f) {
                f.src = frameSrc(t.path);
                refreshed = true;
              }
            }
          }
          return cur;
        });
        if (refreshed) flashNotice("↻ A change in another tab refreshed an open view.");
      }),
    [],
  );

  const openTab = (path: string, title?: string) => {
    const existing = tabs.find((t) => t.path === path);
    if (existing) {
      setActiveId(existing.id);
      return;
    }
    if (tabs.length >= MAX_TABS) {
      flashNotice(`You have ${MAX_TABS} tabs open — close one to open another.`);
      return;
    }
    const tab: WsTab = {
      id: `tab_${Date.now().toString(36)}${Math.floor(Math.random() * 1e4)}`,
      title: title ?? titleForPath(path),
      path,
    };
    setTabs((prev) => [...prev, tab]);
    setActiveId(tab.id);
  };

  const closeTab = (id: string) => {
    setTabs((prev) => {
      const next = prev.filter((t) => t.id !== id);
      if (activeIdRef.current === id) {
        const fallback = next[next.length - 1];
        setActiveId(fallback ? fallback.id : LIVE_ID);
      }
      return next;
    });
    iframeRefs.current.delete(id);
  };

  const syncFrame = (id: string) => {
    const f = iframeRefs.current.get(id);
    if (!f) return;
    try {
      const loc = f.contentWindow?.location;
      if (!loc) return;
      const clean = loc.pathname + (loc.search || "").replace(/[?&]embed=1/, "").replace(/\?$/, "");
      const docTitle = f.contentDocument?.title?.split("—")[0]?.trim();
      setTabs((prev) =>
        prev.map((t) =>
          t.id === id
            ? { ...t, path: clean || t.path, title: docTitle && docTitle.length > 1 ? docTitle : t.title }
            : t,
        ),
      );
    } catch {
      /* cross-origin guard — same-origin by construction */
    }
  };

  /* ── Early returns (after all hooks) ─────────────────────────── */
  // The Design Studio is a self-contained fabric workspace with its
  // own topbar + nav; the shell steps aside so the canvas gets every
  // pixel — in tab frames too.
  if (pathname === "/admin/studio") {
    return (
      <>
        <TooltipHost />
        <div className="f-studio-bare">{children}</div>
      </>
    );
  }
  // Tab frames render bare content — no second shell inside a frame.
  if (embed || clientEmbed) {
    return (
      <>
        <TooltipHost />
        <div className="f-embed">{children}</div>
      </>
    );
  }

  const isActiveHref = (href: string) =>
    href === "/admin"
      ? activePath === "/admin"
      : activePath === href || activePath.startsWith(href + "/");

  const sectionActive = (s: AdminNavSection) =>
    (s.href ? isActiveHref(s.href) : false) ||
    (s.children ?? []).some((c) => isActiveHref(c.href));

  const activeSection = sections.find((s) => sectionActive(s)) ?? null;

  // Breadcrumb: longest matching leaf in the static tree.
  let crumbLeaf: string | null = null;
  let bestLen = -1;
  for (const s of sections) {
    for (const c of s.children ?? []) {
      if (isActiveHref(c.href) && c.href.length > bestLen) {
        bestLen = c.href.length;
        crumbLeaf = c.label;
      }
    }
  }

  const sectionHref = (s: AdminNavSection) => s.href ?? s.children?.[0]?.href ?? "/admin";
  const displayLabel = (item: AdminNavSection) =>
    item.id === "support"
      ? "Support Desk"
      : item.id === "analytics"
        ? "Analytics"
        : item.id === "studio"
          ? "Design Studio"
          : item.id === "system"
            ? "Settings"
            : item.label;

  async function signOut() {
    try {
      await fetch("/api/auth/logout", { method: "POST" });
    } catch {
      // session cookie may already be gone — leave anyway
    }
    router.push("/login");
    router.refresh();
  }

  return (
    <div className="fabric-admin">
      <TooltipHost />
      <header className="f-topbar">
        <button
          type="button"
          className="f-menu-btn"
          onClick={() => setMenuOpen(true)}
          aria-haspopup="dialog"
          aria-expanded={menuOpen}
          data-tip="Open the full menu — every part of your admin."
        >
          <Menu size={17} /> Menu
        </button>
        <div className="f-crumb" data-tip="Where you are: the section, then the page inside it.">
          {activeSection ? (
            <>
              {activeSection.label}
              {crumbLeaf && activeSection.label !== crumbLeaf ? (
                <>
                  {"  /  "}
                  <b>{crumbLeaf}</b>
                </>
              ) : null}
            </>
          ) : (
            <b>Admin</b>
          )}
        </div>
        <div className="f-topspacer" />
        <span className="f-status" data-tip="Good news: most of this admin saves by itself as you work. You rarely need to hunt for a Save button.">
          <span className="f-dot" /> All changes saved
        </span>
        <Link
          href="/kinnectai"
          className="f-btn f-btn-ghost f-btn-sm"
          data-tip="KinnectAI — the family UnSaid Memories belongs to. This K is the same mark your customers see in the shop's header."
        >
          <img src="/kinnect-logo.png" alt="Kinnect AI" width={18} height={18} style={{ borderRadius: 4 }} /> KinnectAI
        </Link>
        <Link
          href="/admin/help"
          className="f-btn f-btn-ghost f-btn-sm"
          data-tip="Open the Help Center — plain-language guides for every part of this admin."
          onClick={(e) => {
            e.preventDefault();
            openTab("/admin/help", "Help Center");
          }}
        >
          <LifeBuoy size={13} /> Help
        </Link>
        <Link href="/" className="f-btn f-btn-ghost f-btn-sm" data-tip="Open your shop's public website — the pages your customers see.">
          <ArrowLeft size={13} /> Storefront
        </Link>
        {role && <span className="f-rolepill" data-tip="Your role decides which parts of the admin you can open. The owner can change roles under Admin Users.">{role}</span>}
        {email && <span className="f-email" data-tip="You are signed in with this email address.">{email}</span>}
        <button type="button" className="f-btn f-btn-ghost f-btn-sm" onClick={signOut} data-tip="Sign out of the admin. Your open tabs and saved work will be right here when you sign back in.">
          <LogOut size={13} /> Sign out
        </button>
      </header>

      <div className="f-tabstrip" role="tablist" aria-label="Open workspace tabs">
        {tabs.map((t) => (
          <div
            key={t.id}
            role="tab"
            aria-selected={activeTab?.id === t.id}
            className={`f-tab ${activeTab?.id === t.id ? "active" : ""}`}
            onClick={() => setActiveId(t.id)}
            data-tip={`Switch to “${t.title}”. Anything you typed there is still there — tabs never throw your work away.`}
          >
            <span className="f-tab-title">{t.title}</span>
            {!t.live && (
              <button
                type="button"
                className="f-tab-x"
                aria-label={`Close ${t.title}`}
                data-tip="Close this tab. This only closes the view — anything you saved on that page stays saved."
                onClick={(e) => {
                  e.stopPropagation();
                  closeTab(t.id);
                }}
              >
                ✕
              </button>
            )}
          </div>
        ))}
        {notice && <span className="f-tab-note">{notice}</span>}
      </div>

      {/* The Design Studio page (/admin/studio) carries its section links on
          its own consolidated bar (owner order 2026-10-30: one bar, not
          three), so the strip is suppressed for that page only. Every other
          studio-section page (Collection Builder, Collections) does not
          render the studio bar and keeps the strip. The Orders module
          likewise carries its section links in its fixed module sidebar
          (components/admin/OrdersShell, on the Accounting pattern), so the
          strip is suppressed whenever the Orders section is the active
          one — every path that activates it renders inside that sidebar's
          layouts, with the same items, labels and tips. The CRM module
          carries its section links the same way (components/admin/
          CrmShell, rendered by src/app/admin/crm/layout.tsx), so the
          strip is likewise suppressed whenever the CRM section is the
          active one. The Accounting module carries its section links
          in its own fixed module sidebar — the original pattern the
          Orders and CRM frames were modeled on, rendered by
          src/app/admin/accounting/layout.tsx with the module's own
          grouped nav (every Accounting tree href is among its items,
          and the items carry the strip's tips for the pages the strip
          explained) — so the strip is likewise suppressed whenever
          the Accounting section is the active one. The Support Desk
          module carries its section links the same way as Orders and
          CRM (components/admin/SupportShell, rendered by
          src/app/admin/support/layout.tsx), so the strip is likewise
          suppressed whenever the Support Desk section is the active
          one. The Ecommerce module carries its section links the
          same way (components/admin/EcommerceShell, rendered by
          src/app/admin/ecommerce/layout.tsx), so the strip is
          likewise suppressed on every Ecommerce page. Note the
          guard is path-based as well as section-based: the
          Marketplace section's "Marketplace Settings" child points
          at /admin/ecommerce and precedes the Ecommerce section in
          tree order, so on Ecommerce paths the active section
          resolves to Marketplace — the section check alone would
          leave the Marketplace strip sitting above the Ecommerce
          sidebar. The Website module carries its section links the
          same way (components/admin/WebsiteShell, rendered by
          src/app/admin/website/layout.tsx), so the strip is likewise
          suppressed whenever the Website section is the active one.
          Unlike Ecommerce, no path guard is needed here: no other
          section's children point at /admin/website paths (the
          tree's only website hrefs are the Website section's own),
          so the active section resolves to Website itself on every
          Website path — and the breadcrumb names Website correctly
          too. The Analytics & Reports module carries its section
          links the same way (components/admin/AnalyticsShell,
          rendered by src/app/admin/analytics/layout.tsx), so the
          strip is likewise suppressed on every Analytics page. Note
          the guard is path-based as well as section-based, exactly
          as for Ecommerce: the Marketplace section's "Marketplace
          Analytics" child points at /admin/analytics and precedes
          the Analytics section in tree order, so on Analytics paths
          the active section resolves to Marketplace — the section
          check alone would leave the Marketplace strip sitting
          above the Analytics sidebar. (The breadcrumb likewise
          resolves through Marketplace on these paths today —
          "Marketplace / Marketplace Analytics" and "Marketplace /
          Reports Explorer" — pre-existing shell behavior, unchanged
          here.) The System module carries its section links the
          same way (components/admin/SystemShell, rendered by
          src/app/admin/system/layout.tsx), so the strip is likewise
          suppressed whenever the System section is the active one.
          Unlike Ecommerce and Analytics, no path guard is needed
          here: no other section's children point at /admin/system
          paths (the tree's only system hrefs are the System
          section's own), so the active section resolves to System
          itself on every System path — and the breadcrumb names
          System correctly too. The section's one outward child,
          "Users & Access" (/admin/users), is claimed by the Admin
          Users section, which precedes System in tree order; those
          paths belong to the Admin Users module (whose own frame is
          described next), and the System sidebar's item simply
          links across to them. The Admin Users module carries its
          section links the same way (components/admin/
          AdminUsersShell, rendered by src/app/admin/users/
          layout.tsx), so the strip is likewise suppressed whenever
          the Admin Users section is the active one. No path guard
          is needed here either: Admin Users precedes System in tree
          order and the shell resolves the first matching section,
          so on every /admin/users path the active section is Admin
          Users itself — System's outward child never wins the
          section. The breadcrumb names Admin Users correctly too:
          the longest matching leaf on /admin/users is the section's
          own "Users" (System's same-href "Users & Access" leaf ties
          on length and loses on tree order). The Trust & Safety
          module carries its section links the same way
          (components/admin/TrustShell, rendered by
          src/app/admin/trust/layout.tsx), so the strip is likewise
          suppressed whenever the Trust & Safety section is the
          active one — without it the strip would sit above the
          sidebar, the double nav the other modules removed. The
          Integrations module frame (components/admin/
          IntegrationsShell) is added and follows the same pattern;
          its strip suppression here activates when its routes live
          under the admin tree — until the user authorizes that
          move, its pages stay under the portals tree and never
          render this shell. No other module's
          strip is affected; the workspace tabs above are
          untouched. */}
      {activeSection?.children && activeSection.children.length > 1 && activePath !== "/admin/studio" && activeSection.id !== "orders" && activeSection.id !== "crm" && activeSection.id !== "accounting" && activeSection.id !== "support" && activeSection.id !== "ecommerce" && activeSection.id !== "website" && activeSection.id !== "analytics" && activeSection.id !== "system" && activeSection.id !== "admin-users" && activeSection.id !== "trust-safety" && activeSection.id !== "integrations" && !isActiveHref("/admin/ecommerce") && !isActiveHref("/admin/analytics") && (
        <nav className="f-strip" aria-label={`${activeSection.label} pages`}>
          {activeSection.children.map((c) => (
            <Link
              key={c.href + c.label}
              href={c.href}
              className={isActiveHref(c.href) ? "active" : undefined}
              data-tip={HREF_TIPS[c.href] ?? `Open the ${c.label} page. It opens in a tab, so this page stays right where you left it.`}
              onClick={(e) => {
                e.preventDefault();
                openTab(c.href, c.label);
              }}
            >
              {c.label}
            </Link>
          ))}
        </nav>
      )}

      <main className="f-view f-view-tabs">
        {/* The live tab: the real route tree, always mounted. */}
        <div className="f-pane" style={{ display: activeTab?.live || !activeTab ? undefined : "none" }}>
          <div className="f-wrap">{children}</div>
        </div>
        {tabs
          .filter((t) => !t.live)
          .map((t) => (
            <iframe
              key={t.id}
              ref={(el) => {
                if (el) iframeRefs.current.set(t.id, el);
                else iframeRefs.current.delete(t.id);
              }}
              className="f-frame"
              style={{ display: activeTab?.id === t.id ? undefined : "none" }}
              src={frameSrc(t.path)}
              onLoad={() => syncFrame(t.id)}
              title={t.title}
            />
          ))}
      </main>

      {/* ── Mega menu — the system's top level in one slide-out panel
          (owner orders 2026-10-30). It succeeds the permanent 48px
          module-nav strip, which truncated the workspace: the
          navigation now visits, overlaid from the left, instead of
          living on the chrome — the workspace never resizes for it.
          The panel holds ONE CARD PER MODULE and nothing else: the
          owner ruled the full child-link columns "a bit much" to
          scroll, so each module's own pages live in that module's
          sidebar (separate workstream), not here. Same static tree,
          same grants filter, same labels, tips and openTab behavior.
          Closes on ✕, backdrop, Esc, or choosing a destination. ── */}
      <div className={`f-mega-wrap${menuOpen ? " open" : ""}`} aria-hidden={!menuOpen}>
        <div className="f-mega-backdrop" onClick={() => setMenuOpen(false)} />
        <aside className="f-mega" role="dialog" aria-modal="true" aria-label="Full admin menu">
          <div className="f-mega-head">
            <div>
              <div className="f-mega-title">UnSaid</div>
              <p className="f-mega-sub">Every part of your shop's control room.</p>
            </div>
            <button
              type="button"
              className="f-mega-x"
              onClick={() => setMenuOpen(false)}
              aria-label="Close the menu"
              data-tip="Close the menu and go back to the page you were on."
            >
              <X size={16} />
            </button>
          </div>
          <div className="f-mega-grid">
            {ordered
              .filter((item): item is AdminNavSection => item !== "|")
              .map((s) => (
                <Link
                  key={s.id}
                  href={sectionHref(s)}
                  className={`f-mega-card${activeSection?.id === s.id ? " active" : ""}`}
                  aria-current={activeSection?.id === s.id ? "page" : undefined}
                  onClick={(e) => {
                    e.preventDefault();
                    setMenuOpen(false);
                    openTab(sectionHref(s), displayLabel(s));
                  }}
                >
                  <span className="f-mega-card-title">{displayLabel(s)}</span>
                  <span className="f-mega-card-desc">
                    {SECTION_TIPS[s.id] ??
                      `Open ${displayLabel(s)}. It opens in a tab, so the page you're on stays untouched.`}
                  </span>
                </Link>
              ))}
          </div>
        </aside>
      </div>
    </div>
  );
}
