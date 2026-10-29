import Link from "next/link";
import {
  fetchSupplierProducts,
  fetchMarketplacePricing,
  type SupplierProduct,
} from "@/lib/supabase";
import { toCardData, RETAIL_MARKUP, PER_PAGE } from "@/lib/marketplace-mapping";
import { MarketplaceListing } from "@/components/marketplace-listing";

export const dynamic = "force-dynamic";

type SearchParams = { page?: string; q?: string };

/**
 * /marketplace — the landing page. Renders the mockup's exact promo hero,
 * section head, and the shared listing (chips + toolbar + grid + pagination +
 * ad-banner + footer) populated with the 680 real Printful-backed products
 * from Supabase. Pricing comes from the real `supplier_catalog_variants` rows
 * (min variant price × 1.4 retail markup).
 */
export default async function MarketplaceLandingPage({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const { page: pageStr, q } = await searchParams;
  const page = Math.max(1, Number(pageStr) || 1);
  const query = (q ?? "").trim().toLowerCase();
  const offset = (page - 1) * PER_PAGE;

  // ── Fetch the product rows for this page ────────────────────────────────
  // When there's a search query, fetch all 680 image-backed products and
  // filter server-side (the helper doesn't support text search). Otherwise use
  // the paginated helper directly.
  let products: SupplierProduct[] = [];
  let total = 0;

  if (query) {
    const { products: all } = await fetchSupplierProducts({
      hasImagesOnly: true,
      limit: 680,
      offset: 0,
    });
    const filtered = all.filter(
      (p) =>
        p.name.toLowerCase().includes(query) ||
        (p.brand_name ?? "").toLowerCase().includes(query),
    );
    total = filtered.length;
    products = filtered.slice(offset, offset + PER_PAGE);
  } else {
    const { products: rows, total: t } = await fetchSupplierProducts({
      hasImagesOnly: true,
      limit: PER_PAGE,
      offset,
    });
    products = rows;
    total = t;
  }

  // ── Fetch pricing (min supplier cost + variant count + colors/sizes) ────
  const pricing = await fetchMarketplacePricing(products.map((p) => p.id));

  const cards = products.map((p) => toCardData(p, pricing.get(p.id)));

  const shown = cards.length;
  const startN = shown === 0 ? 0 : offset + 1;
  const endN = offset + shown;
  const resultMeta = shown
    ? `Showing ${startN}–${endN} of ${total} products`
    : "0 products";

  return (
    <div className="content">
      <div className="crumb">MARKETPLACE&nbsp; / &nbsp;ALL PRODUCTS</div>

      <section className="promo">
        <img
          className="promo-img"
          src="https://images.unsplash.com/photo-1513364776144-60967b0f800f?auto=format&fit=crop&w=1800&q=85"
          alt="Colorful art and creative objects"
        />
        <div className="promo-copy">
          <div className="eyebrow">THE UNSAID EDIT / NEW ARRIVALS</div>
          <h1 className="serif">
            Meaningful things.
            <br />
            Made for real life.
          </h1>
          <p>
            Explore apparel, objects, keepsakes and everyday essentials designed
            around the people who matter.
          </p>
          <a className="btn-primary" href="#products">
            EXPLORE THE MARKETPLACE&nbsp; ↗
          </a>
        </div>
        <div className="promo-meta">SHOP THE COLLECTION&nbsp; / &nbsp;01—04</div>
      </section>

      <div className="section-head">
        <div>
          <h2 className="serif">Shop the marketplace</h2>
          <p>
            Browse the catalog by product type, collection or connection.{" "}
            {total} real products with live supplier pricing (×{RETAIL_MARKUP}{" "}
            retail).
          </p>
        </div>
        <Link href="#products" className="plain-link">
          VIEW ALL PRODUCTS ↗
        </Link>
      </div>

      <MarketplaceListing
        title={query ? `Results for “${q}”` : "All products"}
        resultMeta={resultMeta}
        cards={cards}
        page={page}
        perPage={PER_PAGE}
        total={total}
        baseHref="/marketplace"
        query={q ?? ""}
        activeChipHref="/marketplace"
      />
    </div>
  );
}
