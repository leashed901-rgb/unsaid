-- Canonical products + supplier print specs (owner's schema, 2026-10-30).
-- One-to-many law: our internal taxonomy (the physical blank) is separate
-- from each fulfillment provider's factory-floor specs. The studio and the
-- DPI auditor read ONLY these tables; supplier APIs are touched at capture
-- time, never at design/publish time. Platform reference data: no tenant_id,
-- RLS enabled with no public policies (server reads via service role),
-- matching product_canvas_templates / supplier_catalog_products.

CREATE TABLE canonical_products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sku_slug VARCHAR(255) UNIQUE NOT NULL, -- e.g., 'bella-canvas-3001', 'ceramic-mug-11oz'
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,       -- e.g., 'apparel', 'drinkware', 'headwear'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

CREATE TABLE supplier_print_specs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    canonical_product_id UUID REFERENCES canonical_products(id) ON DELETE CASCADE,
    supplier_name VARCHAR(100) NOT NULL,   -- e.g., 'printful', 'gelato', 'prodigi'
    supplier_blueprint_id VARCHAR(255),    -- The raw ID the supplier uses
    placement_tag VARCHAR(100) NOT NULL,   -- Supplier's own tag, e.g. 'front', 'back'

    -- Absolute Output Metrics for Export Generation
    print_width_px INT NOT NULL,
    print_height_px INT NOT NULL,
    target_dpi INT DEFAULT 300 NOT NULL,

    -- Studio Scaling & Offset Modifiers for our Konva Layer
    offset_top_percent NUMERIC(5,2) DEFAULT 0.00,
    offset_left_percent NUMERIC(5,2) DEFAULT 0.00,

    -- Sync Metadata & Verification
    raw_payload JSONB,                     -- Complete audit trail from the supplier endpoint
    captured_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,

    UNIQUE(canonical_product_id, supplier_name, placement_tag)
);

CREATE INDEX idx_specs_lookup ON supplier_print_specs (canonical_product_id, supplier_name);

ALTER TABLE canonical_products ENABLE ROW LEVEL SECURITY;
ALTER TABLE supplier_print_specs ENABLE ROW LEVEL SECURITY;
