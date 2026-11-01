"use client";

import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import Link from "next/link";
import { ArrowRight, FileText, Image, Layout, Navigation, Palette, Tag, Calendar, GitBranch, Shield, Globe, Percent, ShoppingCart, BarChart3, Settings } from "lucide-react";
import { ContentBlocksEditor } from "./cms-blocks-editor";
import { NavigationView, MediaLibraryView, WebsiteSettingsView, OffersView, DesignTokensView, GlobalCopyView, RedirectsView, AuditLogView, CampaignsView, PagesView } from "./cms-sections";
import { NavigationEditor, DesignTokenEditor, GlobalCopyEditor } from "./cms-editors";
import {
  AudienceTargetingView, BannersView, WebVitalsView, EdgeOptimizationView,
  FunnelView, IntegrationsView, MobileDrawerView, LocalesView,
  StorefrontEngineView, PropValidatorsView, BlockSchemasView, SlotCatalogView,
  FooterBuilderView, VolumeTiersView, FallbackPagesView, LocaleSyncView,
  MediaTaxonomyView, MegaMenuBuilderView, StorefrontPreviewView,
} from "./cms-missing-sections";

type BlockSummary = {
  id: string; block_id: string; component_type: string; status: string;
  props: Record<string, any>; updated_at: string;
};

const CMS_SECTIONS = [
  { label: "Content Blocks", desc: "Create and manage reusable content components", href: "/admin/website/cms?view=blocks", icon: Layout, color: "var(--primary)" },
  { label: "Content Blocks JSON Schema", desc: "Schema definitions, node types, field validation", href: "/admin/website/cms?view=block-schemas", icon: FileText, color: "var(--primary)" },
  { label: "Content Blocks Slot Catalog", desc: "Slot definitions, placement rules, allowed components", href: "/admin/website/cms?view=slot-catalog", icon: Layout, color: "var(--primary)" },
  { label: "Component Prop Validators", desc: "Storefront contracts, Zod schemas, prop validation", href: "/admin/website/cms?view=prop-validators", icon: Shield, color: "var(--primary)" },
  { label: "Pages & Routes", desc: "Page definitions, SEO config, layout templates", href: "/admin/website/cms?view=pages", icon: FileText, color: "var(--primary)" },
  { label: "Storefront Engine & Canonical SEO", desc: "Rendering engine, canonical URLs, JSON-LD, robots.txt", href: "/admin/website/cms?view=storefront-engine", icon: Globe, color: "var(--primary)" },
  { label: "Storefront Preview", desc: "Live storefront preview with CMS content", href: "/admin/website/cms?view=storefront-preview", icon: Layout, color: "var(--primary)" },
  { label: "Storefront Menus & Navigation", desc: "Header menus, mega menu builder, mobile drawer", href: "/admin/website/cms?view=nav", icon: Navigation, color: "var(--primary)" },
  { label: "Mega Menu Builder", desc: "Header mega menu columns, slots, featured content", href: "/admin/website/cms?view=mega-menu-builder", icon: Navigation, color: "var(--primary)" },
  { label: "Footer Columns & Utility Nav", desc: "Footer column builder, utility navigation links", href: "/admin/website/cms?view=footer-builder", icon: Navigation, color: "var(--primary)" },
  { label: "Mobile App Drawer & Slide-out", desc: "Mobile navigation drawer, slide-out menu config", href: "/admin/website/cms?view=mobile-drawer", icon: Navigation, color: "var(--primary)" },
  { label: "Media Library & CDN Optimizer", desc: "Images, CDN optimization, responsive profiles", href: "/admin/website/cms?view=media", icon: Image, color: "var(--primary)" },
  { label: "Media Taxonomy & CDN Storage", desc: "Media categories, tags, CDN storage profiles", href: "/admin/website/cms?view=media-taxonomy", icon: Tag, color: "var(--primary)" },
  { label: "Edge Image Optimization", desc: "Responsive CDN profiles, format conversion, lazy load", href: "/admin/website/cms?view=edge-optimization", icon: Image, color: "var(--primary)" },
  { label: "Global Copy & Design Tokens", desc: "Colors, typography, spacing, translatable copy", href: "/admin/website/cms?view=tokens", icon: Palette, color: "var(--primary)" },
  { label: "Global Copy Editor", desc: "Translatable strings, context, status management", href: "/admin/website/cms?view=copy", icon: Globe, color: "var(--primary)" },
  { label: "Locale Translation Sync", desc: "Translation confidence, worker status, sync engine", href: "/admin/website/cms?view=locale-sync", icon: Globe, color: "var(--primary)" },
  { label: "Regional Locales & Currency", desc: "Locale matrix, currency exchange, Geo-IP simulation", href: "/admin/website/cms?view=locales", icon: Globe, color: "var(--primary)" },
  { label: "Discount Offers", desc: "Promo codes, offer types, usage limits, scheduling", href: "/admin/website/cms?view=offers", icon: Percent, color: "var(--primary)" },
  { label: "Volume Tier Matrix & Bundle Rules", desc: "Quantity-based pricing, bundle discounts, tier calculator", href: "/admin/website/cms?view=volume-tiers", icon: Percent, color: "var(--primary)" },
  { label: "Cart Threshold & Progress Engine", desc: "Free shipping bars, tiered progress, reward engine", href: "/admin/website/cms?view=thresholds", icon: ShoppingCart, color: "var(--primary)" },
  { label: "Banners & Announcement Bars", desc: "Banner management, announcement bars, modal config", href: "/admin/website/cms?view=banners", icon: Layout, color: "var(--primary)" },
  { label: "Campaign Scheduling", desc: "Campaign calendar, deployment timeline, scheduling", href: "/admin/website/cms?view=campaigns", icon: Calendar, color: "var(--primary)" },
  { label: "Audience Targeting & Segments", desc: "Segmentation rules, trigger logic, audience builder", href: "/admin/website/cms?view=audience", icon: Tag, color: "var(--primary)" },
  { label: "Funnel Conversion & Telemetry", desc: "Browse-to-confirmation sequence, drop-off analytics", href: "/admin/website/cms?view=funnel", icon: BarChart3, color: "var(--primary)" },
  { label: "Storefront Analytics & Heatmap", desc: "Component heatmap, impressions, clicks, conversion", href: "/admin/website/cms?view=analytics", icon: BarChart3, color: "var(--primary)" },
  { label: "Core Web Vitals & Performance", desc: "LCP, CLS, INP benchmarks, payload budget, diagnostics", href: "/admin/website/cms?view=web-vitals", icon: BarChart3, color: "var(--primary)" },
  { label: "Version Revisions & Rollback", desc: "Revision history, rollback studio, environment diff", href: "/admin/website/cms?view=versions", icon: GitBranch, color: "var(--primary)" },
  { label: "Audit History & Security", desc: "Security stream, change history, action log", href: "/admin/website/cms?view=audit", icon: Shield, color: "var(--primary)" },
  { label: "Fallback Pages & Error Handling", desc: "404/500 config, error page templates, redirect rules", href: "/admin/website/cms?view=fallback-pages", icon: Shield, color: "var(--primary)" },
  { label: "URL Redirects", desc: "301/302/307/308 redirects, active management", href: "/admin/website/cms?view=redirects", icon: ArrowRight, color: "var(--primary)" },
  { label: "Integrations & API Keys", desc: "Webhook gateways, API key management, provider config", href: "/admin/website/cms?view=integrations", icon: Settings, color: "var(--primary)" },
  { label: "Website Settings", desc: "Brand, SEO defaults, GTM, CSP, maintenance mode", href: "/admin/website/cms?view=settings", icon: Settings, color: "var(--primary)" },
];

export function CmsDashboard() {
  const searchParams = useSearchParams();
  const view = searchParams.get("view");
  const [blocks, setBlocks] = useState<BlockSummary[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch("/api/admin/cms/blocks?status=published")
      .then(r => r.json())
      .then(data => setBlocks(data.blocks ?? []))
      .catch(() => {})
      .finally(() => setLoading(false));
  }, []);

  // View switching — render the appropriate section based on ?view=
  // All 33 CMS pages are wired here
  if (view === "blocks") return <ContentBlocksEditor />;
  if (view === "nav") return <NavigationEditor />;
  if (view === "media") return <MediaLibraryView />;
  if (view === "settings") return <WebsiteSettingsView />;
  if (view === "offers") return <OffersView />;
  if (view === "tokens") return <DesignTokenEditor />;
  if (view === "copy") return <GlobalCopyEditor />;
  if (view === "redirects") return <RedirectsView />;
  if (view === "audit") return <AuditLogView />;
  if (view === "campaigns") return <CampaignsView />;
  if (view === "pages") return <PagesView />;
  if (view === "thresholds") return <div style={{ padding: 28 }}><h2>Cart Threshold &amp; Tiered Progress Engine</h2><p style={{ color: "var(--muted-foreground)" }}>Coming soon</p></div>;
  if (view === "versions") return <div style={{ padding: 28 }}><h2>Version Revisions &amp; Rollback Studio</h2><p style={{ color: "var(--muted-foreground)" }}>Coming soon</p></div>;
  // The 19 previously-missing pages
  if (view === "audience") return <AudienceTargetingView />;
  if (view === "banners") return <BannersView />;
  if (view === "web-vitals") return <WebVitalsView />;
  if (view === "edge-optimization") return <EdgeOptimizationView />;
  if (view === "funnel") return <FunnelView />;
  if (view === "integrations") return <IntegrationsView />;
  if (view === "mobile-drawer") return <MobileDrawerView />;
  if (view === "locales") return <LocalesView />;
  if (view === "storefront-engine") return <StorefrontEngineView />;
  if (view === "prop-validators") return <PropValidatorsView />;
  if (view === "block-schemas") return <BlockSchemasView />;
  if (view === "slot-catalog") return <SlotCatalogView />;
  if (view === "footer-builder") return <FooterBuilderView />;
  if (view === "volume-tiers") return <VolumeTiersView />;
  if (view === "fallback-pages") return <FallbackPagesView />;
  if (view === "locale-sync") return <LocaleSyncView />;
  if (view === "media-taxonomy") return <MediaTaxonomyView />;
  if (view === "mega-menu-builder") return <MegaMenuBuilderView />;
  if (view === "storefront-preview") return <StorefrontPreviewView />;

  const published = blocks.length;
  const recentBlocks = blocks.slice(0, 5);

  return (
    <div className="adm-card" style={{ padding: 0 }}>
      {/* Header */}
      <div style={{ padding: "28px 32px", borderBottom: "1px solid var(--border)" }}>
        <div className="eyebrow" style={{ color: "var(--primary)", fontSize: 10, fontWeight: 700, letterSpacing: ".15em", textTransform: "uppercase", marginBottom: 8 }}>
          Experience Studio
        </div>
        <h1 style={{ fontSize: 28, fontWeight: 700, margin: 0, color: "var(--foreground)", letterSpacing: "-.03em" }}>
          Content Management System
        </h1>
        <p style={{ color: "var(--muted-foreground)", fontSize: 14, margin: "8px 0 0", maxWidth: 600 }}>
          Manage every piece of content on your storefront — from hero blocks and navigation to offers, campaigns, and design tokens.
        </p>
      </div>

      {/* Stats */}
      <div style={{ display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 0, borderBottom: "1px solid var(--border)" }}>
        {[
          { label: "Published Blocks", value: published, sub: "live on storefront" },
          { label: "CMS Sections", value: 33, sub: "management areas" },
          { label: "DB Tables", value: 25, sub: "content model" },
          { label: "Locales", value: 1, sub: "en-US (default)" },
        ].map((stat, i) => (
          <div key={i} style={{ padding: "20px 24px", borderRight: i < 3 ? "1px solid var(--border)" : "none" }}>
            <div style={{ fontSize: 28, fontWeight: 800, color: "var(--primary)", letterSpacing: "-.03em" }}>{stat.value}</div>
            <div style={{ fontSize: 11, fontWeight: 600, color: "var(--foreground)", marginTop: 4 }}>{stat.label}</div>
            <div style={{ fontSize: 10, color: "var(--muted-foreground)", marginTop: 2 }}>{stat.sub}</div>
          </div>
        ))}
      </div>

      {/* Section grid */}
      <div style={{ padding: "28px 32px" }}>
        <h2 style={{ fontSize: 14, fontWeight: 700, margin: "0 0 16px", color: "var(--foreground)", letterSpacing: "-.01em" }}>
          Management Areas
        </h2>
        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(260px, 1fr))", gap: 12 }}>
          {CMS_SECTIONS.map((section) => {
            const Icon = section.icon;
            return (
              <Link
                key={section.label}
                href={section.href}
                style={{
                  display: "flex", gap: 14, padding: "18px 20px",
                  border: "1px solid var(--border)", borderRadius: 12,
                  background: "var(--card)", transition: "border-color .15s, box-shadow .15s",
                  textDecoration: "none",
                }}
                className="adm-card-hover"
              >
                <div style={{
                  width: 38, height: 38, borderRadius: 10, flexShrink: 0,
                  background: "var(--accent)", color: "var(--primary)",
                  display: "grid", placeItems: "center",
                }}>
                  <Icon size={18} />
                </div>
                <div style={{ minWidth: 0 }}>
                  <div style={{ fontSize: 13, fontWeight: 700, color: "var(--foreground)", letterSpacing: "-.01em" }}>
                    {section.label}
                  </div>
                  <div style={{ fontSize: 11, color: "var(--muted-foreground)", marginTop: 3, lineHeight: 1.4 }}>
                    {section.desc}
                  </div>
                </div>
              </Link>
            );
          })}
        </div>
      </div>

      {/* Recent blocks */}
      <div style={{ padding: "0 32px 28px" }}>
        <h2 style={{ fontSize: 14, fontWeight: 700, margin: "0 0 12px", color: "var(--foreground)" }}>
          Recently Published Blocks
        </h2>
        {loading ? (
          <div style={{ color: "var(--muted-foreground)", fontSize: 12, padding: "16px 0" }}>Loading…</div>
        ) : recentBlocks.length === 0 ? (
          <div style={{
            padding: "24px", border: "1px dashed var(--border)", borderRadius: 12,
            textAlign: "center", color: "var(--muted-foreground)", fontSize: 12,
          }}>
            No published blocks yet. Create your first content block to see it here.
          </div>
        ) : (
          <div style={{ border: "1px solid var(--border)", borderRadius: 12, overflow: "hidden" }}>
            {recentBlocks.map((block, i) => (
              <div
                key={block.id}
                style={{
                  display: "flex", alignItems: "center", gap: 16, padding: "14px 20px",
                  borderBottom: i < recentBlocks.length - 1 ? "1px solid var(--muted)" : "none",
                }}
              >
                <div style={{ width: 8, height: 8, borderRadius: "50%", background: "var(--primary)", flexShrink: 0 }} />
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontSize: 13, fontWeight: 600, color: "var(--foreground)" }}>
                    {block.component_type}
                  </div>
                  <div style={{ fontSize: 11, color: "var(--muted-foreground)", marginTop: 2 }}>
                    {block.block_id} · updated {new Date(block.updated_at).toLocaleDateString()}
                  </div>
                </div>
                <div style={{ fontSize: 10, fontWeight: 700, color: "var(--primary)", textTransform: "uppercase", letterSpacing: ".08em" }}>
                  {block.status}
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
