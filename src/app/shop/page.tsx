import ShopApp from "./shop-app";
import { LicenseeAdSlot } from "@/components/ads/licensee-ad-slot";
import { getCachedCategoryProducts } from "@/lib/catalog-cache";
import { GiftFinderBox } from "@/components/gift-finder-box";
import { getCatalogTotal } from "@/lib/gift-finder";

const PER_PAGE = 32;

export default async function ShopPage() {
  const [{ products, total }, catalogTotal] = await Promise.all([
    getCachedCategoryProducts("", PER_PAGE, 0),
    getCatalogTotal(),
  ]);
  return (
    <>
      <section className="section" style={{ paddingBottom: 0 }}>
        <div className="section-inner">
          <GiftFinderBox catalogTotal={catalogTotal} />
        </div>
      </section>
      {/* Licensee ad slots (W5): render nothing when no ad serves. */}
      <div className="section-inner">
        <LicenseeAdSlot placement="plp_in_grid" />
      </div>
      <ShopApp
        slugs={[]}
        initialProducts={products}
        initialTotal={total}
        perPage={PER_PAGE}
      />
      <div className="section-inner">
        <LicenseeAdSlot placement="plp_below_grid" />
      </div>
    </>
  );
}
