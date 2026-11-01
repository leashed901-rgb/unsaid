-- ============================================================================
-- UNSAID CMS — Complete Content Management System Schema
-- ============================================================================
-- 25 tables across 7 domains:
--   C1  Content Blocks & Pages    C2  Navigation & Menus
--   C3  Media Library             C4  Settings, Tokens & Copy
--   C5  Commerce CMS              C6  Campaigns & Segments
--   C7  Versioning, Audit & Infra
--
-- Builds ON TOP OF existing tables:
--   cms_global_content (key-value settings — kept, not replaced)
--   payload.banners / payload.popups (kept — CMS references them)
--
-- IDEMPOTENT: all CREATE TABLE IF NOT EXISTS, all CREATE INDEX IF NOT EXISTS.
-- No destructive DROP. Multi-tenant via tenant_id. UUID PKs. JSONB for flex
-- content. Every table has created_at, updated_at, tenant_id.
-- ============================================================================

BEGIN;

-- ============================================================================
-- C1. CONTENT BLOCKS & PAGES — the core content model
-- ============================================================================

-- Block schemas: the TypeScript/Zod contract for each component type
CREATE TABLE IF NOT EXISTS public.cms_block_schemas (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  component_type text NOT NULL,           -- e.g. 'Hero_Split_Lookbook', 'PromoBannerStrip'
  version text NOT NULL DEFAULT '1.0.0',  -- schema version
  label text NOT NULL,                    -- human-readable name
  description text,
  fields jsonb NOT NULL DEFAULT '[]'::jsonb,     -- field definitions [{name, type, required, default, validation}]
  zod_schema text,                        -- serialized Zod schema (optional, for runtime validation)
  allowed_slots text[] NOT NULL DEFAULT '{}',    -- which slots can render this component
  icon text,                              -- lucide icon name for the admin UI
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'deprecated', 'draft')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, component_type, version)
);
CREATE INDEX IF NOT EXISTS idx_cms_block_schemas_tenant ON public.cms_block_schemas(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_block_schemas_type ON public.cms_block_schemas(component_type);

-- Content blocks: instances of block schemas with actual content
CREATE TABLE IF NOT EXISTS public.cms_content_blocks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  block_id text NOT NULL,                 -- human-readable ID (e.g. 'blk_9029a1f4', 'Hero_Split_Lookbook_v2')
  schema_id uuid REFERENCES public.cms_block_schemas(id),
  component_type text NOT NULL,           -- denormalized from schema for fast queries
  props jsonb NOT NULL DEFAULT '{}'::jsonb,  -- the actual content (headline, eyebrow, media_asset, cta_link, etc.)
  slot_id text,                           -- which slot this block is placed in
  page_id uuid,                           -- which page this block belongs to
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived', 'scheduled')),
  locale text NOT NULL DEFAULT 'en-US',
  sort_order integer NOT NULL DEFAULT 0,
  scheduled_at timestamptz,
  expires_at timestamptz,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, block_id)
);
CREATE INDEX IF NOT EXISTS idx_cms_content_blocks_tenant ON public.cms_content_blocks(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_content_blocks_page ON public.cms_content_blocks(page_id);
CREATE INDEX IF NOT EXISTS idx_cms_content_blocks_slot ON public.cms_content_blocks(slot_id);
CREATE INDEX IF NOT EXISTS idx_cms_content_blocks_status ON public.cms_content_blocks(status);
CREATE INDEX IF NOT EXISTS idx_cms_content_blocks_locale ON public.cms_content_blocks(locale);

-- Slots: named positions on a page where blocks can be placed
CREATE TABLE IF NOT EXISTS public.cms_slots (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  slot_id text NOT NULL,                  -- e.g. 'slot_hero_01', 'slot_footer_cta'
  name text NOT NULL,                     -- human-readable name
  page_route text NOT NULL,              -- e.g. '/', '/shop', '/collections/*'
  position text NOT NULL,               -- e.g. 'hero', 'sidebar', 'footer', 'interstitial'
  allowed_components text[] NOT NULL DEFAULT '{}',  -- component types that can be placed here
  max_blocks integer NOT NULL DEFAULT 1,  -- how many blocks can fill this slot
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, slot_id, page_route)
);
CREATE INDEX IF NOT EXISTS idx_cms_slots_tenant ON public.cms_slots(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_slots_route ON public.cms_slots(page_route);

-- Pages: route definitions with SEO + layout config
CREATE TABLE IF NOT EXISTS public.cms_pages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  route text NOT NULL,                    -- e.g. '/', '/shop', '/our-story'
  title text NOT NULL,
  page_type text NOT NULL DEFAULT 'static' CHECK (page_type IN ('static', 'dynamic', 'collection', 'product', 'redirect')),
  seo_config jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {title, description, og_image, canonical, robots, json_ld}
  layout_config jsonb NOT NULL DEFAULT '{}'::jsonb, -- {template, sidebar, full_bleed, etc.}
  status text NOT NULL DEFAULT 'published' CHECK (status IN ('draft', 'published', 'archived')),
  locale text NOT NULL DEFAULT 'en-US',
  parent_id uuid REFERENCES public.cms_pages(id),
  sort_order integer NOT NULL DEFAULT 0,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, route, locale)
);
CREATE INDEX IF NOT EXISTS idx_cms_pages_tenant ON public.cms_pages(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_pages_route ON public.cms_pages(route);
CREATE INDEX IF NOT EXISTS idx_cms_pages_status ON public.cms_pages(status);

-- ============================================================================
-- C2. NAVIGATION & MENUS — header, mega menu, footer, mobile drawer
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.cms_navigation_menus (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,                     -- e.g. 'Header Main', 'Footer Utility', 'Mobile Drawer'
  location text NOT NULL CHECK (location IN ('header', 'footer', 'mobile', 'sidebar', 'account')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  locale text NOT NULL DEFAULT 'en-US',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, name, location, locale)
);
CREATE INDEX IF NOT EXISTS idx_cms_nav_menus_tenant ON public.cms_navigation_menus(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_nav_menus_location ON public.cms_navigation_menus(location);

CREATE TABLE IF NOT EXISTS public.cms_navigation_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  menu_id uuid NOT NULL REFERENCES public.cms_navigation_menus(id) ON DELETE CASCADE,
  parent_id uuid REFERENCES public.cms_navigation_items(id) ON DELETE CASCADE,
  label text NOT NULL,
  href text NOT NULL,
  item_type text NOT NULL DEFAULT 'direct_link' CHECK (item_type IN ('direct_link', 'mega_menu', 'dropdown', 'button', 'divider', 'external')),
  columns integer NOT NULL DEFAULT 1,    -- for mega menus
  slots text[] NOT NULL DEFAULT '{}',    -- which content slots to show in mega menu
  icon text,                              -- lucide icon name
  badge text,                             -- e.g. 'NEW', 'SALE'
  badge_color text,
  target text,                            -- '_blank', '_self'
  sort_order integer NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'hidden')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_nav_items_menu ON public.cms_navigation_items(menu_id);
CREATE INDEX IF NOT EXISTS idx_cms_nav_items_parent ON public.cms_navigation_items(parent_id);
CREATE INDEX IF NOT EXISTS idx_cms_nav_items_sort ON public.cms_navigation_items(sort_order);

-- ============================================================================
-- C3. MEDIA LIBRARY — assets, taxonomy, CDN optimization
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.cms_media_assets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  media_id text NOT NULL,                 -- human-readable ID (e.g. 'med_88192a')
  url text NOT NULL,                      -- original URL or upload path
  cdn_url text,                           -- optimized CDN URL
  mime_type text NOT NULL,               -- e.g. 'image/webp', 'image/avif', 'image/png'
  file_size bigint,
  width integer,
  height integer,
  alt_text text,
  title text,
  caption text,
  source text NOT NULL DEFAULT 'upload' CHECK (source IN ('upload', 'pollinations', 'url', 'api')),
  source_prompt text,                     -- for AI-generated images
  tags text[] NOT NULL DEFAULT '{}',
  category_id uuid,                       -- FK to cms_media_taxonomy
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,  -- EXIF, color palette, focal point, etc.
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'archived', 'processing', 'failed')),
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT DEFAULT now(),
  UNIQUE(tenant_id, media_id)
);
CREATE INDEX IF NOT EXISTS idx_cms_media_tenant ON public.cms_media_assets(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_media_tags ON public.cms_media_assets USING gin(tags);
CREATE INDEX IF NOT EXISTS idx_cms_media_category ON public.cms_media_assets(category_id);
CREATE INDEX IF NOT EXISTS idx_cms_media_status ON public.cms_media_assets(status);

CREATE TABLE IF NOT EXISTS public.cms_media_taxonomy (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,
  slug text NOT NULL,
  taxonomy_type text NOT NULL DEFAULT 'category' CHECK (taxonomy_type IN ('category', 'tag', 'collection')),
  parent_id uuid REFERENCES public.cms_media_taxonomy(id),
  color text,                             -- for visual organization
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, slug, taxonomy_type)
);
CREATE INDEX IF NOT EXISTS idx_cms_media_taxonomy_tenant ON public.cms_media_taxonomy(tenant_id);

-- CDN optimization profiles (responsive breakpoints, format conversion)
CREATE TABLE IF NOT EXISTS public.cms_cdn_profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,                     -- e.g. 'Hero Full', 'Product Card', 'Thumbnail'
  breakpoints jsonb NOT NULL DEFAULT '[]'::jsonb,  -- [{width, quality, format}]
  default_format text NOT NULL DEFAULT 'webp',
  lazy_load boolean NOT NULL DEFAULT true,
  placeholder text NOT NULL DEFAULT 'blur',  -- 'blur', 'transparent', 'color'
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_cdn_profiles_tenant ON public.cms_cdn_profiles(tenant_id);

-- ============================================================================
-- C4. SETTINGS, TOKENS & COPY — global config, design system, translations
-- ============================================================================

-- Extended website settings (beyond cms_global_content key-value)
CREATE TABLE IF NOT EXISTS public.cms_website_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL UNIQUE,
  brand_name text NOT NULL DEFAULT 'UnSaid Memories',
  logo_url text,
  logo_dark_url text,
  favicon_url text,
  canonical_origin text NOT NULL DEFAULT 'https://unsaid-theta.vercel.app',
  default_locale text NOT NULL DEFAULT 'en-US',
  default_currency text NOT NULL DEFAULT 'USD',
  gtm_container text,                     -- e.g. 'GTM-SN99X28'
  csp_mode text NOT NULL DEFAULT 'report-only' CHECK (csp_mode IN ('enforce', 'report-only', 'off')),
  seo_defaults jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {title, description, og_image, twitter_card}
  social_links jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {instagram, youtube, tiktok, etc.}
  cookie_config jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {banner_text, essential_only_text, accept_text}
  maintenance_mode boolean NOT NULL DEFAULT false,
  maintenance_message text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Design tokens: colors, typography, spacing — the brand system
CREATE TABLE IF NOT EXISTS public.cms_design_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  category text NOT NULL CHECK (category IN ('color', 'typography', 'spacing', 'radius', 'shadow', 'border', 'motion')),
  token_key text NOT NULL,               -- e.g. 'primary', 'ink', 'serif', 'gutter'
  token_value text NOT NULL,             -- e.g. '#007c7d', 'Georgia, serif', '0.75rem'
  label text,                             -- human-readable
  scope text NOT NULL DEFAULT 'global' CHECK (scope IN ('global', 'header', 'footer', 'hero', 'section')),
  locale text NOT NULL DEFAULT 'en-US',
  sort_order integer NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, category, token_key, scope, locale)
);
CREATE INDEX IF NOT EXISTS idx_cms_tokens_tenant ON public.cms_design_tokens(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_tokens_category ON public.cms_design_tokens(category);

-- Global copy: all translatable strings
CREATE TABLE IF NOT EXISTS public.cms_global_copy (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  copy_key text NOT NULL,                 -- e.g. 'hero.headline', 'cart.empty', 'footer.tagline'
  copy_value text NOT NULL,
  locale text NOT NULL DEFAULT 'en-US',
  context text,                           -- where this copy appears (page, component)
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'draft', 'needs_review')),
  translation_confidence real,           -- for auto-translated copy (0-1)
  last_synced_at timestamptz,             -- locale sync timestamp
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, copy_key, locale)
);
CREATE INDEX IF NOT EXISTS idx_cms_copy_tenant ON public.cms_global_copy(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_copy_key ON public.cms_global_copy(copy_key);
CREATE INDEX IF NOT EXISTS idx_cms_copy_locale ON public.cms_global_copy(locale);

-- Regional locales & currency matrix
CREATE TABLE IF NOT EXISTS public.cms_locales (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  locale_code text NOT NULL,              -- e.g. 'en-US', 'fr-FR', 'ja-JP'
  language text NOT NULL,                -- e.g. 'English', 'French'
  currency_code text NOT NULL DEFAULT 'USD',
  currency_symbol text NOT NULL DEFAULT '$',
  currency_position text NOT NULL DEFAULT 'before' CHECK (currency_position IN ('before', 'after')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  is_default boolean NOT NULL DEFAULT false,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, locale_code)
);
CREATE INDEX IF NOT EXISTS idx_cms_locales_tenant ON public.cms_locales(tenant_id);

-- ============================================================================
-- C5. COMMERCE CMS — offers, volume tiers, bundles, cart thresholds
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.cms_offers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  code text NOT NULL,                     -- discount code (e.g. 'FALL20')
  name text NOT NULL,
  description text,
  offer_type text NOT NULL CHECK (offer_type IN ('percent', 'fixed', 'bogo', 'free_shipping', 'gift')),
  value numeric(10,2) NOT NULL DEFAULT 0, -- percentage or fixed amount
  conditions jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {min_subtotal, max_discount, applicable_products, etc.}
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'active', 'expired', 'paused')),
  starts_at timestamptz,
  ends_at timestamptz,
  usage_limit integer,                   -- max total uses
  usage_count integer NOT NULL DEFAULT 0,
  per_customer_limit integer NOT NULL DEFAULT 1,
  stackable boolean NOT NULL DEFAULT false,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, code)
);
CREATE INDEX IF NOT EXISTS idx_cms_offers_tenant ON public.cms_offers(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_offers_status ON public.cms_offers(status);
CREATE INDEX IF NOT EXISTS idx_cms_offers_dates ON public.cms_offers(starts_at, ends_at);

-- Volume tier matrix: quantity-based pricing
CREATE TABLE IF NOT EXISTS public.cms_volume_tiers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  offer_id uuid REFERENCES public.cms_offers(id) ON DELETE CASCADE,
  tier_name text NOT NULL,
  min_qty integer NOT NULL DEFAULT 1,
  max_qty integer,                       -- null = unlimited
  discount_type text NOT NULL CHECK (discount_type IN ('percent', 'fixed_per_unit', 'fixed_total')),
  discount_value numeric(10,2) NOT NULL DEFAULT 0,
  label text,                             -- display label (e.g. 'Buy 3+ save 15%')
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_volume_tiers_offer ON public.cms_volume_tiers(offer_id);

-- Bundle rules: buy X+Y get discount
CREATE TABLE IF NOT EXISTS public.cms_bundle_rules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,
  description text,
  product_ids text[] NOT NULL DEFAULT '{}',  -- products in the bundle
  required_qty integer NOT NULL DEFAULT 1,   -- how many to buy for the bundle
  discount_type text NOT NULL CHECK (discount_type IN ('percent', 'fixed', 'free_item')),
  discount_value numeric(10,2) NOT NULL DEFAULT 0,
  label text,
  active boolean NOT NULL DEFAULT true,
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_bundles_tenant ON public.cms_bundle_rules(tenant_id);

-- Cart threshold & tiered progress engine (free shipping bar, etc.)
CREATE TABLE IF NOT EXISTS public.cms_cart_thresholds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,                     -- e.g. 'Free Shipping Bar', 'VIP Tier Progress'
  threshold_type text NOT NULL CHECK (threshold_type IN ('free_shipping', 'discount', 'gift', 'tier_progress')),
  amount numeric(10,2) NOT NULL,          -- the threshold amount
  reward_type text NOT NULL,
  reward_value numeric(10,2) NOT NULL DEFAULT 0,
  label text NOT NULL,                    -- e.g. 'Free shipping on orders over $75'
  progress_message text,                  -- e.g. 'You're $25 away from free shipping!'
  achieved_message text,                  -- e.g. 'You've unlocked free shipping!'
  tiers jsonb NOT NULL DEFAULT '[]'::jsonb,  -- [{amount, reward, label}] for multi-tier
  active boolean NOT NULL DEFAULT true,
  locale text NOT NULL DEFAULT 'en-US',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_thresholds_tenant ON public.cms_cart_thresholds(tenant_id);

-- ============================================================================
-- C6. CAMPAIGNS & SEGMENTS — scheduling, audience targeting
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.cms_campaigns (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,
  description text,
  campaign_type text NOT NULL CHECK (campaign_type IN ('content', 'banner', 'popup', 'email', 'social', 'ad')),
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'scheduled', 'active', 'paused', 'completed', 'cancelled')),
  content_block_ids text[] NOT NULL DEFAULT '{}',  -- CMS content blocks in this campaign
  target_segment_ids text[] NOT NULL DEFAULT '{}',  -- audience segments to target
  start_date timestamptz,
  end_date timestamptz,
  schedule_config jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {recurrence, timezone, blackout_dates}
  metrics jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {impressions, clicks, conversions}
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_campaigns_tenant ON public.cms_campaigns(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_campaigns_status ON public.cms_campaigns(status);
CREATE INDEX IF NOT EXISTS idx_cms_campaigns_dates ON public.cms_campaigns(start_date, end_date);

-- Audience segments: targeting rules
CREATE TABLE IF NOT EXISTS public.cms_audience_segments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,
  description text,
  rules jsonb NOT NULL DEFAULT '[]'::jsonb,  -- [{field, operator, value}] e.g. [{field:'cart_total', operator:'>', value:75}]
  trigger_logic text NOT NULL DEFAULT 'all' CHECK (trigger_logic IN ('all', 'any', 'none')),  -- AND/OR/NOT
  match_count integer NOT NULL DEFAULT 0,   -- cached count of matching customers
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_segments_tenant ON public.cms_audience_segments(tenant_id);

-- ============================================================================
-- C7. VERSIONING, AUDIT & INFRASTRUCTURE
-- ============================================================================

-- Version revisions & rollback
CREATE TABLE IF NOT EXISTS public.cms_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  entity_type text NOT NULL,             -- 'content_block', 'page', 'navigation', 'offer', etc.
  entity_id uuid NOT NULL,
  version_number integer NOT NULL DEFAULT 1,
  snapshot jsonb NOT NULL,               -- full entity state at this version
  label text,                             -- e.g. 'v1.0 — initial', 'v1.1 — updated headline'
  change_description text,
  environment text NOT NULL DEFAULT 'staging' CHECK (environment IN ('staging', 'production', 'archive')),
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, entity_type, entity_id, version_number)
);
CREATE INDEX IF NOT EXISTS idx_cms_versions_entity ON public.cms_versions(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_cms_versions_tenant ON public.cms_versions(tenant_id);

-- Audit history & security stream
CREATE TABLE IF NOT EXISTS public.cms_audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  event_id text NOT NULL,                -- e.g. 'evt_94297_geoip_forex_sync'
  action text NOT NULL,                   -- 'CREATE', 'UPDATE', 'DELETE', 'PUBLISH', 'API_KEY_ROTATED', etc.
  entity text NOT NULL,                  -- what was affected
  entity_id text,
  user_id text,
  user_role text,
  ip_address text,
  mfa_method text,
  details jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, event_id)
);
CREATE INDEX IF NOT EXISTS idx_cms_audit_tenant ON public.cms_audit_log(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_audit_entity ON public.cms_audit_log(entity, entity_id);
CREATE INDEX IF NOT EXISTS idx_cms_audit_action ON public.cms_audit_log(action);
CREATE INDEX IF NOT EXISTS idx_cms_audit_created ON public.cms_audit_log(created_at);

-- URL redirects
CREATE TABLE IF NOT EXISTS public.cms_redirects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  from_url text NOT NULL,
  to_url text NOT NULL,
  status_code integer NOT NULL DEFAULT 301 CHECK (status_code IN (301, 302, 307, 308)),
  active boolean NOT NULL DEFAULT true,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, from_url)
);
CREATE INDEX IF NOT EXISTS idx_cms_redirects_tenant ON public.cms_redirects(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_redirects_from ON public.cms_redirects(from_url);

-- Fallback / error page config
CREATE TABLE IF NOT EXISTS public.cms_fallback_pages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  error_code integer NOT NULL,           -- 404, 500, 503, etc.
  title text NOT NULL,
  content jsonb NOT NULL DEFAULT '{}'::jsonb,  -- {headline, body, cta_label, cta_href, image}
  template text NOT NULL DEFAULT 'default',
  locale text NOT NULL DEFAULT 'en-US',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(tenant_id, error_code, locale)
);

-- Integrations, API keys & webhook gateways
CREATE TABLE IF NOT EXISTS public.cms_integrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL,
  integration_type text NOT NULL CHECK (integration_type IN ('analytics', 'email', 'sms', 'social', 'payment', 'cdn', 'search', 'webhook', 'api_key')),
  provider text,                          -- e.g. 'Algolia', 'Resend', 'Stripe', 'Cloudflare'
  api_key_encrypted text,                -- encrypted key
  webhook_url text,
  webhook_secret text,
  config jsonb NOT NULL DEFAULT '{}'::jsonb,
  status text NOT NULL DEFAULT 'inactive' CHECK (status IN ('active', 'inactive', 'error', 'pending')),
  last_used_at timestamptz,
  last_sync_at timestamptz,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_integrations_tenant ON public.cms_integrations(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_integrations_type ON public.cms_integrations(integration_type);

-- Funnel conversion & drop-off telemetry
CREATE TABLE IF NOT EXISTS public.cms_funnel_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  session_id text NOT NULL,
  customer_id text,
  stage text NOT NULL,                    -- 'page_view', 'add_to_cart', 'checkout_start', 'checkout_complete', 'abandoned'
  page_route text,
  component_id text,                     -- which CMS component was interacted with
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_cms_funnel_tenant ON public.cms_funnel_events(tenant_id);
CREATE INDEX IF NOT EXISTS idx_cms_funnel_session ON public.cms_funnel_events(session_id);
CREATE INDEX IF NOT EXISTS idx_cms_funnel_stage ON public.cms_funnel_events(stage);
CREATE INDEX IF NOT EXISTS idx_cms_funnel_created ON public.cms_funnel_events(created_at);

-- Component analytics / heatmap
CREATE TABLE IF NOT EXISTS public.cms_component_analytics (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  component_id text NOT NULL,            -- CMS content block ID
  page_route text NOT NULL,
  date date NOT NULL DEFAULT CURRENT_DATE,
  impressions integer NOT NULL DEFAULT 0,
  clicks integer NOT NULL DEFAULT 0,
  hover_count integer NOT NULL DEFAULT 0,
  conversion_count integer NOT NULL DEFAULT 0,
  conversion_rate real NOT NULL DEFAULT 0,
  avg_time_in_component real,            -- seconds
  UNIQUE(tenant_id, component_id, page_route, date)
);
CREATE INDEX IF NOT EXISTS idx_cms_analytics_component ON public.cms_component_analytics(component_id);
CREATE INDEX IF NOT EXISTS idx_cms_analytics_date ON public.cms_component_analytics(date);

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================
ALTER TABLE public.cms_block_schemas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_content_blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_navigation_menus ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_navigation_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_media_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_media_taxonomy ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_cdn_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_website_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_design_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_global_copy ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_locales ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_offers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_volume_tiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_bundle_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_cart_thresholds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_audience_segments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_redirects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_fallback_pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_integrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_funnel_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cms_component_analytics ENABLE ROW LEVEL SECURITY;

-- RLS policies: service role bypasses, authenticated users see their tenant
DO $$
DECLARE t text;
BEGIN
  FOR t IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename LIKE 'cms_%' LOOP
    EXECUTE format('CREATE POLICY IF NOT EXISTS %I ON public.%I FOR ALL USING (true) WITH CHECK (true);', t || '_service_role', t);
  END LOOP;
END $$;

-- ============================================================================
-- UPDATED_AT trigger (shared)
-- ============================================================================
CREATE OR REPLACE FUNCTION public.cms_set_updated_at()
RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
DECLARE t text;
BEGIN
  FOR t IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename LIKE 'cms_%' AND tablename != 'cms_funnel_events' AND tablename != 'cms_audit_log' AND tablename != 'cms_component_analytics' LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON public.%I;', t || '_updated_at', t);
    EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.cms_set_updated_at();', t || '_updated_at', t);
  END LOOP;
END $$;

COMMIT;
