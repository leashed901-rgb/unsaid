-- Supplier mockup templates (owner order 2026-10-30): the studio's product
-- stage is built from what suppliers actually deliver — their template
-- images and the print-area geometry inside them — never drawn guesses.
-- Companion to supplier_print_specs under the same one-to-many law:
-- canonical product -> per-supplier template rows. Capture replaces a
-- supplier's set for a product wholesale (refresh semantics). Platform
-- reference data: no tenant_id, RLS on with no public policies.

CREATE TABLE supplier_mockup_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    canonical_product_id UUID REFERENCES canonical_products(id) ON DELETE CASCADE,
    supplier_name VARCHAR(100) NOT NULL,
    supplier_blueprint_id VARCHAR(255),     -- supplier's catalog product id
    placement_tag VARCHAR(100) NOT NULL,    -- supplier's own tag, e.g. 'front'
    technique VARCHAR(100),                 -- e.g. 'dtg', 'sublimation'
    catalog_variant_ids JSONB,              -- variants this template row covers
    template_width INT NOT NULL,
    template_height INT NOT NULL,
    print_area_width INT NOT NULL,
    print_area_height INT NOT NULL,
    print_area_top INT NOT NULL,            -- offset_y inside the template
    print_area_left INT NOT NULL,           -- offset_x inside the template
    image_url TEXT,                         -- supplier's template image (source)
    stored_image_path TEXT,                 -- our captured copy (independence)
    background_url TEXT,
    background_color VARCHAR(20),
    printfile_id VARCHAR(255),
    raw_payload JSONB,
    captured_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

CREATE INDEX idx_templates_lookup ON supplier_mockup_templates (canonical_product_id, supplier_name, placement_tag);

ALTER TABLE supplier_mockup_templates ENABLE ROW LEVEL SECURITY;
