import type { SupabaseClient } from "@supabase/supabase-js";
import {
  resolveCartRouting,
  type CommerceLineRef,
  type RoutingResult,
} from "./supplier-routing";

/**
 * Shipping estimates, wired to the real tables:
 *   shipping_profiles        — the methods/rates a supplier (or the platform)
 *                              offers, with day ranges.
 *   order_shipping_estimates — one row per (order, supplier, method) quote,
 *                              `selected` marks the customer's choice.
 *
 * Model (Printify-style): every supplier group in the cart ships separately,
 * so an estimate is quoted per supplier group. The customer picks one method
 * per group at checkout; the order's shipping total is the sum of the picks.
 * The PDP and the checkout both call quoteShipping() through
 * GET/POST /api/shipping/estimates — one code path, one set of numbers.
 */

export type ShippingMethodOption = {
  profile_id: string;
  method_name: string;
  cost: number;
  currency: string;
  min_days: number | null;
  max_days: number | null;
};

export type SupplierShippingQuote = {
  supplier_id: string;
  supplier_name: string;
  item_count: number;
  methods: ShippingMethodOption[];
};

export type ShippingQuote = {
  groups: SupplierShippingQuote[];
  unrouted_labels: string[];
  /** Cheapest possible combined total (one method per group). */
  cheapest_total: number;
  currency: string;
};

type ProfileRow = Record<string, any>;

/**
 * Real shipping_profiles shape (verified against the live DB):
 *   supplier_id, profile_name ("US Standard - Apparel"), method_name
 *   ("Standard"), destination_countries text[] (empty = everywhere),
 *   first_item_cost, additional_item_cost, currency, min_days, max_days,
 *   is_default, tenant_id (null = platform-wide).
 * Cost for a group = first_item_cost + additional_item_cost × (items − 1).
 * A supplier can carry several rate cards per method (per product family);
 * the is_default card represents the method, falling back to the cheapest
 * first-item card.
 */
function profileMethods(profiles: ProfileRow[], itemCount: number): ShippingMethodOption[] {
  const byMethod = new Map<string, ProfileRow[]>();
  for (const p of profiles) {
    const key = String(p.method_name ?? "Standard");
    if (!byMethod.has(key)) byMethod.set(key, []);
    byMethod.get(key)!.push(p);
  }
  const options: ShippingMethodOption[] = [];
  for (const [method, cards] of byMethod) {
    const rep =
      cards.find((c) => c.is_default) ??
      [...cards].sort(
        (a, b) => Number(a.first_item_cost ?? 0) - Number(b.first_item_cost ?? 0)
      )[0];
    const first = Number(rep.first_item_cost ?? 0);
    const additional = Number(rep.additional_item_cost ?? 0);
    options.push({
      profile_id: rep.id,
      method_name: method,
      cost: Math.round((first + additional * Math.max(0, itemCount - 1)) * 100) / 100,
      currency: String(rep.currency ?? "USD"),
      min_days: rep.min_days ?? null,
      max_days: rep.max_days ?? null,
    });
  }
  return options;
}

async function loadProfiles(
  sb: SupabaseClient,
  tenantId: string,
  supplierId: string,
  country: string
): Promise<ProfileRow[]> {
  const { data } = await sb.from("shipping_profiles").select("*");
  const rows = (data ?? []) as ProfileRow[];
  const matches = rows.filter((p) => {
    if (p.tenant_id && p.tenant_id !== tenantId) return false;
    // Supplier-specific profile wins; platform-wide (null supplier) applies to all.
    if (p.supplier_id && p.supplier_id !== supplierId) return false;
    const dest: string[] | null = p.destination_countries ?? null;
    if (Array.isArray(dest) && dest.length > 0) {
      if (!dest.map((d) => String(d).toUpperCase()).includes(country.toUpperCase())) return false;
    }
    return true;
  });
  // Prefer supplier-specific profiles when any exist for this supplier.
  const specific = matches.filter((p) => p.supplier_id === supplierId);
  return specific.length ? specific : matches;
}

export async function quoteShipping(
  sb: SupabaseClient,
  opts: {
    tenantId: string;
    lines: CommerceLineRef[];
    country: string;
    postalCode?: string | null;
    routing?: RoutingResult;
  }
): Promise<ShippingQuote> {
  const routing = opts.routing ?? (await resolveCartRouting(sb, opts.lines));
  const groups: SupplierShippingQuote[] = [];
  let cheapest = 0;
  let currency = "USD";

  for (const group of routing.groups) {
    const itemCount = group.lines.reduce((n, l) => n + (l.quantity || 1), 0);
    const profiles = await loadProfiles(sb, opts.tenantId, group.supplier_id, opts.country);
    const methods = profileMethods(profiles, itemCount).sort((a, b) => a.cost - b.cost);
    if (methods.length) {
      cheapest += methods[0].cost;
      currency = methods[0].currency;
    }
    groups.push({
      supplier_id: group.supplier_id,
      supplier_name: group.supplier_name,
      item_count: itemCount,
      methods,
    });
  }

  return {
    groups,
    unrouted_labels: routing.unrouted.map((l) => l.label ?? "Item"),
    cheapest_total: Math.round(cheapest * 100) / 100,
    currency,
  };
}

/**
 * Persist a quote as order_shipping_estimates rows for an order and mark the
 * chosen method per supplier group as selected. selections maps
 * supplier_id → shipping_profile_id. Returns the combined shipping total.
 */
export async function persistOrderEstimates(
  sb: SupabaseClient,
  opts: {
    tenantId: string;
    orderId: string;
    quote: ShippingQuote;
    country: string;
    postalCode?: string | null;
    selections: Record<string, string>;
  }
): Promise<{ shipping_total: number; method_label: string }> {
  const rows: any[] = [];
  let total = 0;
  const labels: string[] = [];

  for (const group of opts.quote.groups) {
    const chosenId = opts.selections[group.supplier_id];
    const chosen =
      group.methods.find((m) => m.profile_id === chosenId) ?? group.methods[0];
    for (const m of group.methods) {
      const isSelected = chosen ? m.profile_id === chosen.profile_id : false;
      rows.push({
        tenant_id: opts.tenantId,
        order_id: opts.orderId,
        supplier_id: group.supplier_id,
        shipping_profile_id: m.profile_id,
        method_name: m.method_name,
        destination_country: opts.country,
        destination_zip: opts.postalCode ?? null,
        estimated_cost: m.cost,
        currency: m.currency,
        min_days: m.min_days,
        max_days: m.max_days,
        item_count: group.item_count,
        selected: isSelected,
      });
      if (isSelected && chosen) {
        total += m.cost;
        labels.push(`${group.supplier_name}: ${m.method_name}`);
      }
    }
  }

  if (rows.length) {
    const { error } = await sb.from("order_shipping_estimates").insert(rows);
    if (error) throw new Error(`shipping estimates persist failed: ${error.message}`);
  }
  return {
    shipping_total: Math.round(total * 100) / 100,
    method_label: labels.join(" · "),
  };
}
