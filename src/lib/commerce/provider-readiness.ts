/**
 * Provider dispatch readiness — the operational truth about which
 * elevated suppliers can actually receive an order right now.
 *
 * Readiness is a provider-level state, not a per-product one: a
 * provider is dispatchable when its account, store, and submission
 * path all exist. Flip an entry here when its plug-in step lands
 * (a Printful store is created, the Cloudprinter quote wiring ships);
 * routing reads this map and nothing else.
 */

export type ProviderReadiness = {
  ready: boolean;
  /** Why not, in operator words — surfaces in held-order reasons. */
  why?: string;
};

export const PROVIDER_READINESS: Record<string, ProviderReadiness> = {
  printful: {
    ready: false,
    why: "Printful account has no store yet — orders have nowhere to land",
  },
  printify: {
    ready: true,
  },
  cloudprinter: {
    ready: false,
    why: "Cloudprinter quote-at-order wiring is not built yet",
  },
};

export function providerReadiness(provider: string): ProviderReadiness {
  return (
    PROVIDER_READINESS[provider] ?? {
      ready: false,
      why: `provider ${provider} is not in the elevated supplier set`,
    }
  );
}
