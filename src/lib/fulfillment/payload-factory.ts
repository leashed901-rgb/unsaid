/**
 * Rule C — Supplier Payload Factory (Sunny's translation matrix).
 *
 * Pure builders: normalized order data + a supplier_product_mappings
 * row + the Rule B transparent print-file URL in, the supplier's exact
 * API payload out. Gelato and Prodigi take standalone per-order
 * payloads; Printful works on pre-registered sync products, so its
 * builders produce the sync-product / sync-variant registration
 * payloads and orders pass through against the synced SKUs.
 */

export interface ShipTo {
  firstName: string;
  lastName: string;
  company?: string;
  line1: string;
  line2?: string;
  city: string;
  postalCode: string;
  countryCode: string; // ISO 2-letter
  stateCode?: string;
  email: string;
  phone?: string;
}

export interface PayloadLine {
  itemId: string;
  quantity: number;
  /** supplier_product_mappings.supplier_sku */
  supplierSku: string;
  /** Rule B high-res transparent PNG (public URL), when designed. */
  printFileUrl: string | null;
  /** supplier_product_mappings.print_job_config */
  printJobConfig: Record<string, unknown>;
}

export interface GelatoPayload {
  orderType: "order";
  orderReferenceId: string;
  customerReferenceId: string;
  currency: string;
  shippingAddress: Record<string, string>;
  items: Record<string, unknown>[];
}

export function createGelatoPayload(args: {
  orderReferenceId: string;
  customerReferenceId: string;
  shipTo: ShipTo;
  lines: PayloadLine[];
}): GelatoPayload {
  const { shipTo } = args;
  return {
    orderType: "order",
    orderReferenceId: args.orderReferenceId,
    customerReferenceId: args.customerReferenceId,
    currency: "USD",
    shippingAddress: {
      firstName: shipTo.firstName,
      lastName: shipTo.lastName,
      companyName: shipTo.company || "",
      addressLine1: shipTo.line1,
      addressLine2: shipTo.line2 || "",
      city: shipTo.city,
      // Gelato v3 spells this postCode (their docs' create-order example).
      postCode: shipTo.postalCode,
      country: shipTo.countryCode,
      state: shipTo.stateCode || "",
      email: shipTo.email,
      phone: shipTo.phone || "",
    },
    items: args.lines.map((line) => ({
      itemReferenceId: `item_${line.itemId}`,
      productUid: line.supplierSku,
      quantity: line.quantity,
      ...(line.printFileUrl ? { fileUrl: line.printFileUrl } : {}),
    })),
  };
}

export interface ProdigiPayload {
  shippingInfo: Record<string, unknown>;
  idempotencyKey: string;
  merchantReference: string;
  items: Record<string, unknown>[];
}

export function createProdigiPayload(args: {
  orderReferenceId: string;
  shipTo: ShipTo;
  lines: PayloadLine[];
}): ProdigiPayload {
  const { shipTo } = args;
  return {
    shippingInfo: {
      destinationCountryCode: shipTo.countryCode,
      address: {
        line1: shipTo.line1,
        line2: shipTo.line2 || "",
        locality: shipTo.city,
        postalOrZipCode: shipTo.postalCode,
        stateOrCounty: shipTo.stateCode || "",
      },
      recipientName: `${shipTo.firstName} ${shipTo.lastName}`.trim(),
    },
    // One idempotency key per order (Prodigi dedupes on it); the
    // per-item merchantReference keeps lines individually traceable.
    idempotencyKey: `prod_idemp_${args.orderReferenceId}`,
    merchantReference: args.orderReferenceId,
    items: args.lines.map((line) => ({
      merchantReference: `item_${line.itemId}`,
      sku: line.supplierSku,
      copies: line.quantity,
      ...(line.printFileUrl
        ? {
            assets: [
              {
                printArea: String(line.printJobConfig.print_area_id ?? "default"),
                url: line.printFileUrl,
              },
            ],
          }
        : {}),
    })),
  };
}

/** Printful STEP 1 — register the skeleton sync product. */
export function createPrintfulSyncProductPayload(args: {
  collectionName: string;
  designId: string;
  name?: string;
}) {
  return {
    external_id: `prod_${args.designId}`,
    name: args.name ?? `AI Collection Design - ${args.collectionName}`,
    thumbnail: "",
  };
}

/** Printful STEP 2 — bind the Rule B print file to a sync variant. */
export function createPrintfulSyncVariantPayload(args: {
  storeSku: string;
  printJobConfig: Record<string, unknown>;
  printFileUrl: string;
}) {
  return {
    external_id: args.storeSku,
    catalog_variant_id: parseInt(String(args.printJobConfig.catalog_variant_id ?? ""), 10),
    files: [
      {
        type: String(args.printJobConfig.placement ?? "front"),
        url: args.printFileUrl,
        options: [] as unknown[],
      },
    ],
  };
}
