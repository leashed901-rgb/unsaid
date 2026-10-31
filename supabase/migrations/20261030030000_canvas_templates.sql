-- Structural Asset Registration Repository (Sunny's framework):
-- product_canvas_templates — multi-view canvas blueprints for the
-- studio, keyed to supplier_product_mappings, with Master Archetype
-- rows (product_mapping_id NULL) covering whole category families so
-- the 19k SKU matrix never needs per-SKU files.
--
-- Adaptations from the reference DDL to this schema: mockup URL is
-- nullable (the studio renders vector silhouettes when no photo
-- exists); archetype rows carry no mapping; normalized (0..1)
-- coordinates are the durable geometry — pixel columns are the
-- 450x600 reference-stage projection of them.

do $$ begin
  create type public.product_view_angle as enum (
    'FRONT', 'BACK', 'LEFT_SIDE', 'RIGHT_SIDE', 'WRAPAROUND', 'TOP_DOWN', 'INSIDE_LABEL'
  );
exception when duplicate_object then null;
end $$;

create table if not exists public.product_canvas_templates (
  id uuid primary key default gen_random_uuid(),
  product_mapping_id uuid references public.supplier_product_mappings(id) on delete cascade,
  category_path varchar(512) not null,
  view_angle public.product_view_angle not null default 'FRONT',
  mockup_image_url text,
  displacement_map_url text,
  print_zone_x int not null,
  print_zone_y int not null,
  print_zone_width int not null,
  print_zone_height int not null,
  physical_width_inches numeric(6,2) not null,
  physical_height_inches numeric(6,2) not null,
  archetype_class varchar(64) not null default 'APPAREL',
  normalized_x numeric(5,4) not null default 0.150,
  normalized_y numeric(5,4) not null default 0.150,
  normalized_width numeric(5,4) not null default 0.700,
  normalized_height numeric(5,4) not null default 0.700,
  hardware_modifiers jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_canvas_templates_lookup
  on public.product_canvas_templates (product_mapping_id, view_angle);
create index if not exists idx_canvas_templates_category
  on public.product_canvas_templates (category_path);
