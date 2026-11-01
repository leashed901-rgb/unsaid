import type { SupabaseClient } from "@supabase/supabase-js";

/**
 * Supplier identification for commerce lines.
 *
 * One resolution path, used by the cart, checkout, the Stripe webhook, and
 * the shipping estimator so a line's supplier can never differ between
 * what the customer saw and what fulfillment receives:
 *
 *   1. Line carries a supplier_catalog_variant_id → that variant's supplier.
 *   2. Line carries a product_variant_id → the winning ACTIVE route in
 *      variant_fulfillment_routes (lowest priority number wins); the route
 *      also names the supplier catalog variant fulfillment must order.
 *   3. Line carries only a design_publication_id → the publication's linked
 *      variant (product_variant_id / supplier_catalog_variant_id columns
 *      when present), then rules 1–2 apply.
 *
 * A line that resolves to no supplier is reported as unrouted — it is never
 * silently dropped and never guessed.
 */

export type CommerceLineRef = {
  product_variant_id?: string | null;
  supplier_catalog_variant_id?: string | null;
  design_publication_id?: string | null;
  quantity: number;
  /** Display name for notices; filled by callers when known. */
  label?: string | null;
};

export type ResolvedLine = CommerceLineRef & {
  supplier_id: string | null;
  supplier_name: string | null;
  route_id: string | null;
  /** The supplier catalog variant fulfillment will order for this line. */
  fulfillment_catalog_variant_id: string | null;
  technique: string | null;
  lead_time_days: number | null;
  unit_cost_snapshot: number | null;
};

export type SupplierGroup = {
  supplier_id: string;
  supplier_name: string;
  lines: ResolvedLine[];
};

export type RoutingResult = {
  lines: ResolvedLine[];
  groups: SupplierGroup[];
  unrouted: ResolvedLine[];
  supplierCount: number;
  mixed: boolean;
};

async function supplierName(
  sb: SupabaseClient,
  cache: Map<string, string>,
  supplierId: string
): Promise<string> {
  const hit = cache.get(supplierId);
  if (hit) return hit;
  const { data } = await sb
    .from("suppliers")
    .select("name")
    .eq("id", supplierId)
    .maybeSingle();
  const name = data?.name ?? "Supplier";
  cache.set(supplierId, name);
  return name;
}

export async function resolveLineSupplier(
  sb: SupabaseClient,
  line: CommerceLineRef,
  nameCache = new Map<string, string>()
): Promise<ResolvedLine> {
  const base: ResolvedLine = {
    ...line,
    supplier_id: null,
    supplier_name: null,
    route_id: null,
    fulfillment_catalog_variant_id: line.supplier_catalog_variant_id ?? null,
    technique: null,
    lead_time_days: null,
    unit_cost_snapshot: null,
  };

  let productVariantId = line.product_variant_id ?? null;
  let catalogVariantId = line.supplier_catalog_variant_id ?? null;

  // Rule 3: design-only line → follow the publication to its variant.
  if (!productVariantId && !catalogVariantId && line.design_publication_id) {
    const { data: pub } = await sb
      .from("design_publications")
      .select("*")
      .eq("id", line.design_publication_id)
      .maybeSingle();
    if (pub) {
      productVariantId = (pub as any).product_variant_id ?? null;
      catalogVariantId = (pub as any).supplier_catalog_variant_id ?? null;
      base.product_variant_id = productVariantId;
      if (catalogVariantId) base.fulfillment_catalog_variant_id = catalogVariantId;
    }
  }

  // Rule 1: direct supplier catalog variant.
  if (catalogVariantId) {
    const { data: v } = await sb
      .from("supplier_catalog_variants")
      .select("supplier_id")
      .eq("id", catalogVariantId)
      .maybeSingle();
    if (v?.supplier_id) {
      base.supplier_id = v.supplier_id;
      base.supplier_name = await supplierName(sb, nameCache, v.supplier_id);
      return base;
    }
  }

  // Rule 2: curated variant → winning fulfillment route.
  if (productVariantId) {
    const { data: route } = await sb
      .from("variant_fulfillment_routes")
      .select(
        "id, supplier_id, supplier_catalog_variant_id, technique, cost_snapshot, lead_time_days"
      )
      .eq("product_variant_id", productVariantId)
      .eq("is_active", true)
      .order("priority", { ascending: true })
      .limit(1)
      .maybeSingle();
    if (route?.supplier_id) {
      base.supplier_id = route.supplier_id;
      base.supplier_name = await supplierName(sb, nameCache, route.supplier_id);
      base.route_id = route.id;
      base.fulfillment_catalog_variant_id =
        route.supplier_catalog_variant_id ?? base.fulfillment_catalog_variant_id;
      base.technique = route.technique ?? null;
      base.lead_time_days = route.lead_time_days ?? null;
      base.unit_cost_snapshot =
        route.cost_snapshot != null ? Number(route.cost_snapshot) : null;
      return base;
    }
  }

  return base;
}

export async function resolveCartRouting(
  sb: SupabaseClient,
  lines: CommerceLineRef[]
): Promise<RoutingResult> {
  const cache = new Map<string, string>();
  const resolved: ResolvedLine[] = [];
  for (const line of lines) {
    resolved.push(await resolveLineSupplier(sb, line, cache));
  }
  const groups = new Map<string, SupplierGroup>();
  const unrouted: ResolvedLine[] = [];
  for (const line of resolved) {
    if (!line.supplier_id) {
      unrouted.push(line);
      continue;
    }
    let g = groups.get(line.supplier_id);
    if (!g) {
      g = {
        supplier_id: line.supplier_id,
        supplier_name: line.supplier_name ?? "Supplier",
        lines: [],
      };
      groups.set(line.supplier_id, g);
    }
    g.lines.push(line);
  }
  const groupList = [...groups.values()];
  return {
    lines: resolved,
    groups: groupList,
    unrouted,
    supplierCount: groupList.length,
    mixed: groupList.length > 1,
  };
}

/**
 * The mixed-supplier warning language — identical wording to the design
 * studio's collection builder ("Ships separately — N suppliers"), so a
 * customer hears one consistent message everywhere.
 */
export function mixedSupplierCopy(routing: RoutingResult) {
  if (!routing.mixed) return null;
  return {
    title: `Ships separately — ${routing.supplierCount} suppliers`,
    body: "These items come from different suppliers. You will receive separate shipments.",
    groups: routing.groups.map((g) => ({
      supplier_id: g.supplier_id,
      supplier_name: g.supplier_name,
      labels: g.lines.map((l) => l.label ?? "Item"),
    })),
  };
}
