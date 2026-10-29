"use client";

/**
 * ProductDetail — client component for /product/[id].
 *
 * Owns all interactivity on the PDP:
 *   - main image + thumbnail strip
 *   - eyebrow (brand), serif title, "From $X.XX" price
 *   - description + materials blocks
 *   - size selector (wired to the cart store's `setSize`) + color selector
 *   - quantity stepper + "Add to bag — $X.XX" button (wired to `addToBag`)
 *   - "Added to your bag ✓" confirmation state
 *   - trust line
 *   - "Things you may like" recommendations rail (fetched client-side from
 *     /api/recommendations on mount)
 *
 * Styling reuses existing globals.css classes (`.button`, `.button-dark`,
 * `.eyebrow`, `.product-image-wrap`, `.product-card`, …) wherever they
 * fit, plus a small set of new layout classes appended to globals.css
 * (`.product-detail`, `.product-gallery`, `.buy-box`, …).
 */

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { Check, Minus, Plus, Truck, RotateCcw, ShieldCheck } from "lucide-react";
import { useStore } from "@/lib/store";
import type { SupplierProduct, SupplierVariant } from "@/lib/supabase";

// ── Props ───────────────────────────────────────────────────

interface ProductDetailProps {
  product: SupplierProduct;
  variants: SupplierVariant[];
  minPrice: number | null;
}

// ── Helpers ─────────────────────────────────────────────────

function formatPrice(n: number): string {
  return n.toLocaleString("en-US", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });
}

/** Normalise a hex color name into a swatch background. Passes unknown
 *  colors through unchanged so a named CSS color still renders. */
function colorToSwatch(color: string): string {
  const c = color.toLowerCase().trim();
  // A small palette of common names → hex so the dots feel real.
  const map: Record<string, string> = {
    black: "#1c1b20",
    white: "#ffffff",
    "soft white": "#f6f4ef",
    chalk: "#ece9e3",
    oat: "#e0d7c4",
    cream: "#efe7d6",
    natural: "#e7ddc8",
    beige: "#d8cdb6",
    heather: "#b9b3bd",
    grey: "#9aa0a8",
    "heather grey": "#b9b3bd",
    gray: "#9aa0a8",
    navy: "#2a3349",
    "midnight": "#23212b",
    blue: "#cddff4",
    lavender: "#dcd2f7",
    lilac: "#dcd2f7",
    purple: "#7860a8",
    pink: "#f0d3e1",
    rose: "#f0d3e1",
    green: "#c7dcc1",
    sage: "#bccbb3",
    olive: "#8a8a5b",
    brown: "#6b5b48",
    tan: "#c8a984",
    "light pink": "#f6dde6",
    burgundy: "#5e2330",
    red: "#c24a4a",
    maroon: "#5a2733",
    gold: "#c9a96a",
    yellow: "#ecd96b",
    orange: "#e08a3c",
    copper: "#b87340",
    silver: "#d4d6da",
    charcoal: "#3a383f",
    slate: "#5d6571",
    forest: "#37513c",
    "royal": "#3a4b9c",
  };
  return map[c] ?? c;
}

// ── Component ───────────────────────────────────────────────

export function ProductDetail({
  product,
  variants,
  minPrice,
}: ProductDetailProps) {
  // Cart store wiring.
  const size = useStore((s) => s.size);
  const setSize = useStore((s) => s.setSize);
  const addToBag = useStore((s) => s.addToBag);
  const cartCount = useStore((s) => s.cartCount);

  // Derived option lists from variants.
  const sizes = useMemo(() => {
    const set = new Set<string>();
    for (const v of variants) {
      if (v.size && v.size.trim()) set.add(v.size.trim());
    }
    return Array.from(set);
  }, [variants]);

  const colors = useMemo(() => {
    const set = new Set<string>();
    for (const v of variants) {
      if (v.color && v.color.trim()) set.add(v.color.trim());
    }
    return Array.from(set);
  }, [variants]);

  // Local color + quantity state (size lives in the shared cart store).
  const [color, setColor] = useState<string>(colors[0] ?? "");
  const [qty, setQty] = useState<number>(1);
  const [added, setAdded] = useState<boolean>(false);

  // Default-select the first size on mount IF the store's current size
  // isn't one of this product's sizes (the store is global, so a stale
  // value from another product could persist). Only auto-select when
  // there are sizes to choose from.
  useEffect(() => {
    if (sizes.length === 0) return;
    if (!size || !sizes.includes(size)) {
      setSize(sizes[0]);
    }
    // Only run when the available size set changes (i.e. on product swap).
    // We intentionally do NOT re-run on every `size` change.
  }, [sizes.join("|")]);

  // Reset local color if the product's color set changes (e.g. navigating
  // to another product via client-side transition).
  useEffect(() => {
    if (colors.length && !colors.includes(color)) {
      setColor(colors[0]);
    }
  }, [colors.join("|")]);

  // ── Gallery state ────────────────────────────────────────
  const galleryImages = useMemo(() => {
    const list: string[] = [];
    if (product.image_url) list.push(product.image_url);
    if (Array.isArray(product.images)) {
      for (const img of product.images) {
        if (img && !list.includes(img)) list.push(img);
      }
    }
    return list;
  }, [product]);

  const [activeImage, setActiveImage] = useState<string>(
    galleryImages[0] ?? "",
  );

  useEffect(() => {
    // When the product changes, reset the active image to the first one.
    setActiveImage(galleryImages[0] ?? "");
  }, [galleryImages[0]]);

  // ── Add to bag ───────────────────────────────────────────
  const canAdd = sizes.length === 0 || !!size;
  const unitPrice = minPrice ?? 0;
  const lineTotal = unitPrice * qty;

  function handleAddToBag() {
    if (!canAdd) return;
    addToBag(); // bumps global cartCount + sets store.added
    setAdded(true);
    // Auto-dismiss the "Added ✓" state after a short beat. We use a local
    // timer rather than resetting the store so the global cart count and
    // the selected size are preserved for any other UI reading them.
    window.setTimeout(() => setAdded(false), 2400);
  }

  const brand = product.brand_name ?? "UnSaid";
  const description = "Thoughtfully made. Designed to mean more.";
  const materials = "Premium fabric blend. Made for everyday living.";

  return (
    <main className="product-detail-wrap">
      <div className="product-detail">
        {/* ── Left: gallery ─────────────────────────────── */}
        <section className="product-gallery" aria-label="Product gallery">
          <div className="product-gallery-main">
            <div className="product-image-wrap product-image-wrap-lg">
              {activeImage ? (
                <img
                  src={activeImage}
                  alt={product.name}
                  className="product-hero-img"
                />
              ) : (
                <div className="product-hero-placeholder" aria-hidden="true" />
              )}
            </div>
          </div>

          {galleryImages.length > 1 && (
            <div className="product-thumbs" role="tablist" aria-label="Gallery thumbnails">
              {galleryImages.map((img, i) => (
                <button
                  key={img + i}
                  type="button"
                  role="tab"
                  aria-selected={img === activeImage}
                  aria-label={`View image ${i + 1}`}
                  className={`product-thumb${img === activeImage ? " is-active" : ""}`}
                  onClick={() => setActiveImage(img)}
                >
                  <img src={img} alt="" loading="lazy" />
                </button>
              ))}
            </div>
          )}
        </section>

        {/* ── Right: info / buy box ─────────────────────── */}
        <aside className="product-info">
          <span className="eyebrow">{brand}</span>
          <h1 className="product-title">{product.name}</h1>

          <div className="product-price-row">
            {minPrice !== null ? (
              <span className="product-price-large">
                From ${formatPrice(minPrice)}
              </span>
            ) : (
              <span className="product-price-large product-price-muted">
                Price upon selection
              </span>
            )}
            {variants.length > 0 && (
              <span className="product-variant-count">
                {variants.length} {variants.length === 1 ? "option" : "options"}
              </span>
            )}
          </div>

          <p className="product-description">{description}</p>

          {/* ── Size selector ───────────────────────────── */}
          {sizes.length > 0 && (
            <div className="variant-block">
              <div className="variant-head">
                <span className="variant-label">Size</span>
                <span className="variant-current">{size || "Select"}</span>
              </div>
              <div className="variant-chips" role="group" aria-label="Available sizes">
                {sizes.map((s) => (
                  <button
                    key={s}
                    type="button"
                    className={`size-chip${size === s ? " is-selected" : ""}`}
                    onClick={() => setSize(s)}
                    aria-pressed={size === s}
                  >
                    {s}
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* ── Color selector ──────────────────────────── */}
          {colors.length > 0 && (
            <div className="variant-block">
              <div className="variant-head">
                <span className="variant-label">Color</span>
                <span className="variant-current">{color || "Select"}</span>
              </div>
              <div className="variant-chips variant-chips-color" role="group" aria-label="Available colors">
                {colors.map((c) => (
                  <button
                    key={c}
                    type="button"
                    className={`color-dot${color === c ? " is-selected" : ""}`}
                    style={{ background: colorToSwatch(c) }}
                    onClick={() => setColor(c)}
                    aria-pressed={color === c}
                    aria-label={c}
                    title={c}
                  />
                ))}
              </div>
            </div>
          )}

          {/* ── Materials ───────────────────────────────── */}
          <div className="product-materials">
            <span className="eyebrow">Materials</span>
            <p>{materials}</p>
          </div>

          {/* ── Buy box ─────────────────────────────────── */}
          <div className="buy-box">
            <div className="qty-stepper" role="group" aria-label="Quantity">
              <button
                type="button"
                className="qty-btn"
                onClick={() => setQty((q) => Math.max(1, q - 1))}
                disabled={qty <= 1}
                aria-label="Decrease quantity"
              >
                <Minus size={14} />
              </button>
              <span className="qty-value" aria-live="polite">{qty}</span>
              <button
                type="button"
                className="qty-btn"
                onClick={() => setQty((q) => Math.min(99, q + 1))}
                disabled={qty >= 99}
                aria-label="Increase quantity"
              >
                <Plus size={14} />
              </button>
            </div>

            <button
              type="button"
              className={`button button-dark buy-btn${added ? " is-added" : ""}`}
              onClick={handleAddToBag}
              disabled={!canAdd}
              aria-live="polite"
            >
              {added ? (
                <>
                  Added to your bag <Check size={16} />
                </>
              ) : minPrice !== null ? (
                <>Add to bag — ${formatPrice(lineTotal)}</>
              ) : (
                <>Add to bag</>
              )}
            </button>

            {!canAdd && (
              <p className="buy-note">Select a size to add to your bag.</p>
            )}
          </div>

          {/* ── Trust line ──────────────────────────────── */}
          <ul className="trust-line" aria-label="Perks">
            <li>
              <Truck size={14} />
              <span>Complimentary shipping on orders $75+</span>
            </li>
            <li>
              <RotateCcw size={14} />
              <span>Returns within 30 days</span>
            </li>
            <li>
              <ShieldCheck size={14} />
              <span>Made to mean more</span>
            </li>
          </ul>

          {cartCount > 0 && (
            <p className="cart-count-line">
              {cartCount} {cartCount === 1 ? "item" : "items"} in your bag ·{" "}
              <Link href="/shop">Keep shopping</Link>
            </p>
          )}
        </aside>
      </div>

      {/* ── Recommendations rail ───────────────────────── */}
      <ThingsYouMayLike productId={product.id} categoryId={product.category_id} />
    </main>
  );
}

// ── Recommendations rail ────────────────────────────────────

function ThingsYouMayLike({
  productId,
  categoryId,
}: {
  productId: string;
  categoryId: string | null;
}) {
  const [items, setItems] = useState<SupplierProduct[]>([]);
  const [loading, setLoading] = useState<boolean>(true);

  useEffect(() => {
    let cancelled = false;
    setLoading(true);

    const params = new URLSearchParams({ productId });
    if (categoryId) params.set("category", categoryId);

    fetch(`/api/recommendations?${params.toString()}`)
      .then((r) => (r.ok ? r.json() : { products: [] }))
      .then((data: { products: SupplierProduct[] }) => {
        if (cancelled) return;
        setItems(Array.isArray(data.products) ? data.products : []);
      })
      .catch(() => {
        if (!cancelled) setItems([]);
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, [productId, categoryId]);

  if (!loading && items.length === 0) return null;

  return (
    <section className="reco-section" aria-label="Things you may like">
      <div className="reco-head">
        <span className="eyebrow">You may also like</span>
        <h2 className="reco-title">Things you may like</h2>
      </div>

      {loading ? (
        <div className="reco-grid">
          {Array.from({ length: 4 }).map((_, i) => (
            <div className="reco-skeleton" key={i} aria-hidden="true" />
          ))}
        </div>
      ) : (
        <div className="reco-grid">
          {items.slice(0, 4).map((p, i) => (
            <RecommendationCard key={p.id} p={p} index={i} />
          ))}
        </div>
      )}
    </section>
  );
}

function RecommendationCard({ p, index }: { p: SupplierProduct; index: number }) {
  const image = p.image_url ?? (Array.isArray(p.images) ? p.images[0] : null);
  return (
    <article
      className="product-card reco-card"
      style={{ animationDelay: `${index * 70}ms` }}
    >
      <div className="product-image-wrap">
        <Link
          href={`/product/${p.id}`}
          className="product-image-link"
          aria-label={`View ${p.name}`}
        >
          {image ? (
            <img src={image} alt={p.name} loading="lazy" />
          ) : (
            <div className="product-hero-placeholder" aria-hidden="true" />
          )}
        </Link>
      </div>
      <div className="product-details">
        <div>
          <span className="product-category">{p.brand_name ?? "UnSaid"}</span>
          <h3>{p.name}</h3>
        </div>
      </div>
      <div className="product-colors">
        {p.variant_count ?? 0} {p.variant_count === 1 ? "option" : "options"}{" "}
        <span>·</span> View detail
      </div>
    </article>
  );
}
