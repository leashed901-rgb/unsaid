-- 3D preview asset contract (owner hybrid architecture 2026-10-30):
-- Konva stays the authoritative 2D engine; an optional view-only 3D
-- previewer consumes the canvas as a texture. Suppliers serve no meshes,
-- so .glb models are PLATFORM assets mapped per canonical blank family.
-- Columns land now so captures/asset work can fill them without another
-- schema change; all nullable — a product without a mesh simply has no
-- 3D preview.
alter table supplier_mockup_templates
  add column if not exists model_glb_url text,
  add column if not exists mesh_target_name varchar(100),
  add column if not exists default_camera_angle jsonb;
