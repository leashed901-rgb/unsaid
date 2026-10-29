"use client";

/**
 * ProductDetail — /product/[id], rebuilt pixel-for-pixel from the
 * allaboutpawz PDP enterprise pattern:
 *   product-detail.tsx  (ProductBuyBox / ProductGallery / PdpStars / ReviewForm)
 *   pdp-experience.tsx  (buy-box-LEFT ~40% / gallery-RIGHT ~60% grid, PdpInfoTabs)
 *   pdp-recs.tsx        ("You may also like" rail + cards)
 *   pdp-reviews.tsx     (reviews summary + list + sort)
 *
 * Adaptations for UnSaid Memories (nothing invented):
 *   - aapawz green (brand-teal #126e68) → BLACK everywhere it appeared
 *     (review rating buttons, review submit, rec-card buttons, FBT checkbox).
 *     Red #E53935 kept for price / primary CTA / badges (pixel-for-pixel).
 *   - Brand eyebrow + "Sold by UnSaid" seller line; no supplier names shown.
 *   - Product imagery from Supabase (image_url / images) — "UnSaid product pics".
 *   - FULL BLEED: every section spans the viewport edge-to-edge; inner
 *     content caps at max-w-7xl.
 *   - Fonts: DM Sans inherited from the UnSaid shell.
 *   - Wired to the existing unsaid-prod cart store (@/lib/store) — the
 *     shared store is untouched.
 *   - Server/client boundary unchanged: page.tsx fetches everything and
 *     passes props; this file owns interactivity only.
 *
 * Dropped — aapawz-specific with no UnSaid equivalent (not design):
 *   Reship & Save cards, Pawz Club strip, Pawzsly AI panel, Stripe express
 *   wallets (checkout is a separate build), GA4 view_item tracking.
 */

import { useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import {
  Check,
  Heart,
  Minus,
  Play,
  Plus,
  ShoppingBag,
  Truck,
} from "lucide-react";
import { useStore } from "@/lib/store";
import { productSlug } from "@/lib/product-slug";
import type { SupplierProduct, SupplierVariant } from "@/lib/supabase";
import type { EnrichedProduct } from "@/lib/catalog-cache";
import type { MaterialsInfo } from "./page";

// ── Props — unchanged, so page.tsx needs no edits ───────────────────

interface ProductDetailProps {
  product: SupplierProduct;
  variants: SupplierVariant[];
  minPrice: number | null;
  /** Non-null only when variants span a real price range (max > min). */
  priceRange: { min: number; max: number } | null;
  /** Real, derived description (brand + category + options + material). */
  description: string;
  /** Materials extracted from variant `print_specs`. */
  materials: MaterialsInfo;
  /** Derived feature bullets. */
  features: string[];
  categoryName: string | null;
  /** Related products — server-fetched (unstable_cache, 5-min revalidate). */
  recommendations: EnrichedProduct[];
}

// ── Constants / helpers ─────────────────────────────────────────────

const RED = "#E53935";
const BLACK = "#0A0A0A";
const MAX_QTY = 10;

function formatCents(cents: number): string {
  return `$${(cents / 100).toLocaleString("en-US", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  })}`;
}

const toCents = (dollars: number | null | undefined): number | null =>
  dollars != null && dollars > 0 ? Math.round(dollars * 100) : null;

// ── Stars — aapawz PdpStars, verbatim ───────────────────────────────

export function PdpStars({ value, size = 16 }: { value: number; size?: number }) {
  const rounded = Math.max(0, Math.min(5, Math.round(value)));
  return (
    <span
      className="inline-flex items-center gap-[3px]"
      role="img"
      aria-label={`Rated ${value.toFixed(1)} out of 5`}
    >
      {[1, 2, 3, 4, 5].map((i) => (
        <svg
          key={i}
          width={size}
          height={size}
          viewBox="0 0 24 24"
          aria-hidden
          className={i <= rounded ? "fill-neutral-900 text-neutral-900" : "fill-neutral-200 text-neutral-200"}
        >
          <path d="M12 2l2.9 6.26 6.6.56-5 4.36 1.5 6.45L12 16.9 5.99 19.63l1.5-6.45-5-4.36 6.6-.56L12 2z" />
        </svg>
      ))}
    </span>
  );
}

// ── Gallery — aapawz ProductGallery, verbatim ───────────────────────
// main image + thumbnails, zoom on hover, pure white canvas so product
// shots feel transparent. Badges top-left.

export type GalleryImage = { url: string; alt: string | null };
export type GalleryBadge = { label: string; tone: "black" | "red" };

export function ProductGallery({
  images,
  name,
  badges,
}: {
  images: GalleryImage[];
  name: string;
  badges?: GalleryBadge[];
}) {
  const [active, setActive] = useState(0);
  const [zooming, setZooming] = useState(false);
  const [origin, setOrigin] = useState("50% 50%");
  const frameRef = useRef<HTMLDivElement>(null);
  const stripRef = useRef<HTMLDivElement>(null);

  const main = images[active] ?? images[0];

  const onMove = (e: React.MouseEvent) => {
    const rect = frameRef.current?.getBoundingClientRect();
    if (!rect) return;
    const x = ((e.clientX - rect.left) / rect.width) * 100;
    const y = ((e.clientY - rect.top) / rect.height) * 100;
    setOrigin(`${x.toFixed(1)}% ${y.toFixed(1)}%`);
  };

  const scrollStrip = (dir: 1 | -1) => {
    stripRef.current?.scrollBy({ left: dir * 220, behavior: "smooth" });
  };

  const isVideo = (url: string) => /\.(mp4|webm|mov)(\?|$)/i.test(url);

  if (!main) {
    return (
      <div className="flex h-[320px] w-full items-center justify-center rounded-2xl bg-white sm:h-[440px] lg:h-[540px]">
        <span className="text-[13px] text-neutral-400">No image available</span>
      </div>
    );
  }

  return (
    <div>
      <div
        ref={frameRef}
        className="relative cursor-zoom-in overflow-hidden rounded-2xl bg-white"
        onMouseEnter={() => setZooming(true)}
        onMouseLeave={() => setZooming(false)}
        onMouseMove={onMove}
      >
        {badges && badges.length > 0 && (
          <div className="absolute left-5 top-5 z-10 flex flex-col items-start gap-2">
            {badges.map((b) => (
              <span
                key={b.label}
                className={`rounded-full px-3 py-1.5 text-[10.5px] font-bold uppercase tracking-[0.1em] text-white ${
                  b.tone === "red" ? "bg-[#E53935]" : "bg-black"
                }`}
              >
                {b.label}
              </span>
            ))}
          </div>
        )}
        <img
          src={main.url}
          alt={main.alt || name}
          width={1000}
          height={1000}
          className="h-[320px] w-full bg-white object-contain transition-transform duration-200 sm:h-[440px] lg:h-[540px]"
          style={{
            transform: zooming ? "scale(1.8)" : "scale(1)",
            transformOrigin: origin,
          }}
        />
      </div>
      {images.length > 1 && (
        <div className="relative mt-4">
          <button
            type="button"
            onClick={() => scrollStrip(-1)}
            aria-label="Previous images"
            className="absolute -left-3 top-1/2 z-10 flex h-9 w-9 -translate-y-1/2 cursor-pointer items-center justify-center rounded-full border border-neutral-200 bg-white shadow-md transition-colors hover:border-neutral-400"
          >
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" aria-hidden>
              <path d="M15 18l-6-6 6-6" />
            </svg>
          </button>
          <div
            ref={stripRef}
            className="no-scrollbar flex gap-3 overflow-x-auto px-6 pb-1"
            role="tablist"
            aria-label={`${name} images`}
          >
            {images.slice(0, 8).map((img, i) => (
              <button
                key={`${img.url}-${i}`}
                type="button"
                role="tab"
                aria-selected={i === active}
                aria-label={`Show image ${i + 1} of ${name}`}
                onClick={() => setActive(i)}
                className={`relative h-[76px] w-[76px] shrink-0 overflow-hidden rounded-xl bg-white transition-all ${
                  i === active ? "ring-2 ring-[#E53935] ring-offset-2" : "opacity-80 hover:opacity-100"
                }`}
              >
                <img
                  src={img.url}
                  alt=""
                  width={152}
                  height={152}
                  loading="lazy"
                  className="h-full w-full object-contain"
                />
                {isVideo(img.url) && (
                  <span className="absolute inset-0 flex items-center justify-center bg-black/25">
                    <span className="flex h-8 w-8 items-center justify-center rounded-full bg-white/90">
                      <Play size={13} className="ml-0.5 text-neutral-900" fill="currentColor" aria-hidden />
                    </span>
                  </span>
                )}
              </button>
            ))}
          </div>
          <button
            type="button"
            onClick={() => scrollStrip(1)}
            aria-label="Next images"
            className="absolute -right-3 top-1/2 z-10 flex h-9 w-9 -translate-y-1/2 cursor-pointer items-center justify-center rounded-full border border-neutral-200 bg-white shadow-md transition-colors hover:border-neutral-400"
          >
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" aria-hidden>
              <path d="M9 6l6 6-6 6" />
            </svg>
          </button>
        </div>
      )}
    </div>
  );
}

// ── Buy column — aapawz ProductBuyBox pattern, UnSaid wiring ─────────
// LEFT column (~40%), dense. Sections mirror the aapawz numbering:
//   1 brand eyebrow · 2 title · 3 rating · 4 price · 6 pack-size cards ·
//   color pills · 8 quantity · 10 Add to Bag (red) · 11 Buy Now (outline) ·
//   12 shipping + seller line.

function ProductBuyBox({
  product,
  variants,
  minPrice,
  sizes,
  colors,
}: {
  product: SupplierProduct;
  variants: SupplierVariant[];
  minPrice: number | null;
  sizes: string[];
  colors: string[];
}) {
  const size = useStore((s) => s.size);
  const setSize = useStore((s) => s.setSize);
  const addToBag = useStore((s) => s.addToBag);
  const cartCount = useStore((s) => s.cartCount);

  const [color, setColor] = useState<string>(colors[0] ?? "");
  const [qty, setQty] = useState(1);
  const [added, setAdded] = useState(false);
  const [buyNowNote, setBuyNowNote] = useState("");

  // Default the shared size when this product's size set changes.
  useEffect(() => {
    if (sizes.length === 0) return;
    if (!size || !sizes.includes(size)) setSize(sizes[0]);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [sizes.join("|")]);

  useEffect(() => {
    if (colors.length && !colors.includes(color)) setColor(colors[0]);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [colors.join("|")]);

  // Active variant = the row matching the current size+color picks.
  const activeVariant = useMemo(() => {
    const sized = sizes.length === 0 ? variants : variants.filter((v) => (v.size ?? "").trim() === size);
    const pool = sized.length > 0 ? sized : variants;
    const colored =
      colors.length === 0 || !color
        ? pool
        : pool.filter((v) => (v.color ?? "").trim() === color);
    return (colored.length > 0 ? colored : pool)[0] ?? null;
  }, [variants, sizes.length, colors.length, size, color]);

  const unitCents = toCents(activeVariant?.price_snapshot) ?? toCents(minPrice) ?? 0;
  const canBuy = unitCents > 0 && (sizes.length === 0 || !!size);

  const sizePrices = useMemo(() => {
    const map = new Map<string, number | null>();
    for (const s of sizes) {
      const ps = variants
        .filter((v) => (v.size ?? "").trim() === s)
        .map((v) => v.price_snapshot)
        .filter((p): p is number => p != null && p > 0);
      map.set(s, ps.length ? Math.min(...ps) : null);
    }
    return map;
  }, [variants, sizes]);

  const handleAddToBag = () => {
    if (!canBuy) return;
    addToBag();
    setAdded(true);
    setBuyNowNote("");
    window.setTimeout(() => setAdded(false), 2400);
  };

  const handleBuyNow = () => {
    if (!canBuy) return;
    // Checkout flow is a separate build; keep the existing prod behavior.
    setBuyNowNote("Checkout coming soon — your bag is ready when you are.");
    setAdded(false);
    window.setTimeout(() => setBuyNowNote(""), 3200);
  };

  const brand = product.brand_name ?? "UnSaid";

  return (
    <div className="min-w-0">
      {/* 1 — Brand eyebrow */}
      <div className="flex items-center justify-between gap-3">
        <p className="text-[13px] font-semibold text-neutral-700">{brand}</p>
      </div>

      {/* 2 — Title */}
      <h1 className="mt-2 text-[28px] font-bold leading-[1.18] tracking-[-0.01em] text-neutral-900 lg:text-[32px]">
        {product.name}
      </h1>

      {/* 3 — Rating (honest: no review data in the DB yet) */}
      <div className="mt-2 flex flex-wrap items-center gap-x-2 gap-y-1 text-[13.5px]">
        <PdpStars value={0} size={15} />
        <a href="#reviews" className="text-neutral-400 hover:underline">
          No reviews yet
        </a>
      </div>

      {/* 4 — Price */}
      <div className="mt-3 flex flex-wrap items-baseline gap-x-2.5 gap-y-1">
        <span
          className="text-[30px] font-bold leading-none tracking-[-0.01em]"
          style={{ color: RED }}
        >
          {unitCents > 0 ? formatCents(unitCents) : "—"}
        </span>
        {variants.length > 0 && (
          <span className="text-[13px] font-medium text-neutral-500">
            {variants.length} {variants.length === 1 ? "option" : "options"}
          </span>
        )}
      </div>

      {/* 6 — Pack Size cards */}
      {sizes.length > 0 && (
        <div className="mt-4">
          <p className="text-[13px] font-bold text-neutral-900">Pack Size</p>
          <div className="mt-2 grid grid-cols-3 gap-2.5" role="radiogroup" aria-label="Pack size">
            {sizes.map((s, i) => {
              const isActive = size === s;
              const p = sizePrices.get(s);
              return (
                <button
                  key={s}
                  type="button"
                  role="radio"
                  aria-checked={isActive}
                  onClick={() => {
                    setSize(s);
                    setAdded(false);
                  }}
                  className={`relative cursor-pointer rounded-xl border-2 bg-white px-3 py-2.5 text-left transition-colors ${
                    isActive
                      ? "border-[#E53935]"
                      : "border-neutral-200 hover:border-neutral-400"
                  }`}
                >
                  {i === 0 && (
                    <span className="absolute -top-2.5 left-2 rounded-full bg-[#E53935] px-2 py-px text-[9px] font-bold uppercase tracking-[0.04em] text-white">
                      Most Popular
                    </span>
                  )}
                  <span className="block text-[13.5px] font-bold text-neutral-900">{s}</span>
                  <span className="mt-0.5 block text-[13px] font-medium text-neutral-600">
                    {p != null ? formatCents(toCents(p) ?? 0) : ""}
                  </span>
                </button>
              );
            })}
          </div>
        </div>
      )}

      {/* Color pills */}
      {colors.length > 0 && (
        <div className="mt-4">
          <p className="text-[13px] font-bold text-neutral-900">
            Color:{" "}
            <span className="font-medium text-neutral-500">
              {color || "Select color"}
            </span>
          </p>
          <div className="mt-2 flex flex-wrap gap-2">
            {colors.map((c) => {
              const isActive = color === c;
              return (
                <button
                  key={c}
                  type="button"
                  onClick={() => {
                    setColor(isActive ? "" : c);
                    setAdded(false);
                  }}
                  aria-pressed={isActive}
                  className={`min-h-[40px] rounded-full border px-4 py-1.5 text-[13px] font-semibold transition-colors ${
                    isActive
                      ? "border-black bg-black text-white"
                      : "border-neutral-300 bg-white text-neutral-900 hover:border-neutral-500"
                  }`}
                >
                  {c}
                </button>
              );
            })}
          </div>
        </div>
      )}

      {/* 8 — Quantity */}
      <div className="mt-4">
        <p className="text-[13px] font-bold text-neutral-900">Quantity</p>
        <div className="mt-1.5 inline-flex items-center rounded-full border border-neutral-300 bg-white">
          <button
            type="button"
            onClick={() => {
              setQty((q) => Math.max(1, q - 1));
              setAdded(false);
            }}
            disabled={qty <= 1}
            aria-label="Decrease quantity"
            className="flex h-10 w-10 cursor-pointer items-center justify-center text-neutral-900 transition-colors hover:text-black disabled:cursor-not-allowed disabled:opacity-30"
          >
            <Minus size={15} strokeWidth={2.5} />
          </button>
          <span className="w-8 text-center text-[14px] font-bold text-neutral-900" aria-live="polite">
            {qty}
          </span>
          <button
            type="button"
            onClick={() => setQty((q) => Math.min(MAX_QTY, q + 1))}
            disabled={qty >= MAX_QTY}
            aria-label="Increase quantity"
            className="flex h-10 w-10 cursor-pointer items-center justify-center text-neutral-900 transition-colors hover:text-black disabled:cursor-not-allowed disabled:opacity-30"
          >
            <Plus size={15} strokeWidth={2.5} />
          </button>
        </div>
      </div>

      {/* 10 — Add to Bag (red) */}
      <button
        type="button"
        onClick={handleAddToBag}
        disabled={!canBuy}
        className={`mt-3 flex min-h-[52px] w-full items-center justify-center gap-2 rounded-xl px-6 text-[15px] font-bold tracking-[0.01em] transition-colors ${
          canBuy
            ? "cursor-pointer bg-[#E53935] text-white hover:bg-[#d32f2f]"
            : "cursor-not-allowed bg-neutral-200 text-neutral-500"
        }`}
      >
        {added ? (
          <span className="inline-flex items-center gap-2">
            <Check size={17} strokeWidth={2.5} /> Added to bag
          </span>
        ) : (
          <span className="inline-flex items-center gap-2">
            <ShoppingBag size={17} /> Add to Bag
          </span>
        )}
      </button>

      {/* 11 — Buy Now (black outline) */}
      <button
        type="button"
        onClick={handleBuyNow}
        disabled={!canBuy}
        className={`mt-2.5 flex min-h-[52px] w-full items-center justify-center gap-2 rounded-xl border-2 border-black bg-white px-6 text-[15px] font-bold tracking-[0.01em] transition-colors ${
          canBuy
            ? "cursor-pointer text-black hover:bg-neutral-100"
            : "cursor-not-allowed border-neutral-200 text-neutral-400"
        }`}
      >
        Buy Now
      </button>
      {buyNowNote && (
        <p role="status" className="mt-2 text-[13px] font-medium text-neutral-600">
          {buyNowNote}
        </p>
      )}
      {added && (
        <p className="mt-3 flex items-center gap-2 text-[13.5px] text-neutral-700">
          <Check size={15} strokeWidth={2.5} style={{ color: RED }} />
          Added to your bag.
          <Link href="/shop" className="font-bold text-black underline underline-offset-4">
            Keep shopping
          </Link>
        </p>
      )}
      {!canBuy && sizes.length > 0 && (
        <p className="mt-2 text-[13px] font-medium text-neutral-500">
          Select a size to add to your bag.
        </p>
      )}

      {/* 12 — Shipping + seller line */}
      <p className="mt-4 flex items-center gap-2 text-[13px] text-neutral-600">
        <Truck size={16} aria-hidden className="shrink-0" />
        Free shipping on orders over $75 <span aria-hidden className="text-neutral-300">·</span> Sold by{" "}
        <span className="font-bold text-neutral-900">UnSaid</span>
      </p>

      {cartCount > 0 && !added && (
        <p className="mt-2 text-[13px] text-neutral-600">
          {cartCount} {cartCount === 1 ? "item" : "items"} in your bag ·{" "}
          <Link href="/shop" className="font-bold text-black underline underline-offset-4">
            Keep shopping
          </Link>
        </p>
      )}
    </div>
  );
}

// ── Info tabs — aapawz PdpInfoTabs, verbatim ────────────────────────
// Simple underline tabs. UnSaid tabs: Details | Specifications |
// Shipping & Returns.

export type PdpInfoTab = { id: string; label: string; content: React.ReactNode };

export function PdpInfoTabs({ tabs }: { tabs: PdpInfoTab[] }) {
  const [active, setActive] = useState(tabs[0]?.id);
  if (tabs.length === 0) return null;
  return (
    <section className="bg-white px-4 py-8 sm:px-6 lg:px-10 lg:py-10" aria-label="Product information">
      <div className="mx-auto max-w-7xl">
        <div role="tablist" className="flex gap-7 overflow-x-auto border-b border-neutral-200">
          {tabs.map((t) => (
            <button
              key={t.id}
              role="tab"
              aria-selected={active === t.id}
              onClick={() => setActive(t.id)}
              className={`-mb-px whitespace-nowrap border-b-2 px-1 py-3 text-[14px] transition-colors ${
                active === t.id
                  ? "border-neutral-900 font-bold text-neutral-900"
                  : "border-transparent font-medium text-neutral-500 hover:text-neutral-900"
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>
        {tabs.map((t) => (
          <div key={t.id} role="tabpanel" hidden={active !== t.id} className="pt-6">
            {t.content}
          </div>
        ))}
      </div>
    </section>
  );
}

// ── "You may also like" — aapawz PdpRailSection pattern ────────────
// Card layout is the aapawz PdpRecCard verbatim; the quick-add button that
// was brand-teal is BLACK here. It links to the product page (the shared
// cart store requires a size selection, which happens on the PDP).

function RecCard({ item }: { item: EnrichedProduct }) {
  const cents = toCents(item.minPrice);
  return (
    <div className="group relative flex flex-col overflow-hidden rounded-2xl border border-neutral-200 bg-white transition-shadow hover:shadow-lg">
      <Link
        href={`/product/${productSlug(item.name, item.id)}`}
        className="relative block bg-white p-4"
        aria-label={item.name}
      >
        <div className="flex h-44 items-center justify-center sm:h-48">
          {item.image ? (
            <img
              src={item.image}
              alt=""
              width={400}
              height={400}
              loading="lazy"
              className="max-h-full max-w-full object-contain transition-transform duration-200 group-hover:scale-[1.04]"
            />
          ) : (
            <span className="text-[11px] text-neutral-400">No image</span>
          )}
        </div>
      </Link>
      <div className="flex flex-1 flex-col px-4 pb-4">
        <Link href={`/product/${productSlug(item.name, item.id)}`} className="hover:underline">
          <p className="line-clamp-2 min-h-[2.6em] text-[13.5px] font-semibold leading-snug text-neutral-900">
            {item.name}
          </p>
        </Link>
        {cents != null && (
          <p className="mt-1.5 flex items-baseline gap-2">
            <span className="text-[15px] font-bold" style={{ color: RED }}>
              {formatCents(cents)}
            </span>
          </p>
        )}
        <Link
          href={`/product/${productSlug(item.name, item.id)}`}
          aria-label={`View ${item.name}`}
          className="mt-2.5 flex min-h-[40px] w-full cursor-pointer items-center justify-center gap-1.5 rounded-full border border-neutral-300 bg-white text-[13px] font-bold text-black transition-colors hover:border-black/60 hover:bg-black/5"
        >
          View Product
        </Link>
      </div>
    </div>
  );
}

function YouMayAlsoLike({ recommendations }: { recommendations: EnrichedProduct[] }) {
  // Seeded from server props. No fetch on mount, no loading state.
  const [items] = useState<EnrichedProduct[]>(recommendations);
  if (items.length === 0) return null;
  return (
    <section className="bg-white px-4 py-8 sm:px-6 lg:px-10 lg:py-10" aria-label="You may also like">
      <div className="mx-auto max-w-7xl">
        <div className="flex items-start justify-between gap-4">
          <div>
            <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-neutral-400">
              You may also like
            </p>
            <h2 className="mt-1 text-[22px] font-bold tracking-[-0.01em] text-neutral-900 lg:text-[24px]">
              Things you may like
            </h2>
          </div>
        </div>
        <div className="mt-6 grid grid-cols-2 gap-4 sm:gap-5 lg:grid-cols-4 lg:gap-5">
          {items.slice(0, 4).map((item) => (
            <RecCard key={item.id} item={item} />
          ))}
        </div>
      </div>
    </section>
  );
}

// ── Reviews — aapawz PdpReviews pattern ────────────────────────────
// No review rows exist in the DB, so this renders the honest empty state
// ("No reviews yet") plus the write-a-review form. Green (brand-teal) →
// BLACK on the rating buttons and the submit button.

type PdpReview = {
  id: string;
  rating: number;
  title?: string | null;
  body?: string | null;
  author: string;
  verified?: boolean;
  createdAt?: string | null;
};

function fmtDate(iso: string | null | undefined): string {
  if (!iso) return "";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "";
  return d.toLocaleDateString("en-US", { month: "long", day: "numeric", year: "numeric" });
}

function ReviewForm({ productId }: { productId: string }) {
  const [author, setAuthor] = useState("");
  const [rating, setRating] = useState(5);
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [done, setDone] = useState(false);

  const submit = async () => {
    setError(null);
    if (author.trim().length < 2) return setError("Please add your name (at least 2 characters).");
    if (body.trim().length < 10) return setError("Please write a few words (at least 10 characters).");
    setSubmitting(true);
    try {
      const res = await fetch("/api/reviews", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ productId, author, rating, title, body }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) {
        setError(data.error || "Could not submit your review. Please try again.");
        return;
      }
      setDone(true);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : "Network error — please try again.");
    } finally {
      setSubmitting(false);
    }
  };

  if (done) {
    return (
      <div className="rounded-xl border border-neutral-200 bg-neutral-50 p-8 text-center">
        <div className="mx-auto flex h-11 w-11 items-center justify-center rounded-full bg-black">
          <Check size={20} strokeWidth={2.5} className="text-white" />
        </div>
        <p className="mt-3 text-[14px] font-bold text-neutral-900">
          Thank you — your review is pending approval.
        </p>
        <p className="mx-auto mt-1.5 max-w-sm text-[13px] leading-relaxed text-neutral-500">
          Our team reads every review before it appears on the site.
        </p>
      </div>
    );
  }

  const inputCls =
    "w-full rounded-lg border border-neutral-300 bg-white px-4 py-3 text-[14px] text-neutral-900 placeholder:text-neutral-400 focus:border-black focus:outline-none focus:ring-2 focus:ring-black/10";
  const labelCls = "mb-1.5 block text-[11px] font-bold uppercase tracking-[0.12em] text-neutral-500";

  return (
    <div className="rounded-xl border border-neutral-200 bg-white p-6 lg:p-8">
      <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-neutral-400">Write a review</p>
      <h3 className="mt-2 text-[20px] font-bold text-neutral-900">Share your experience</h3>

      <div className="mt-5 grid gap-4 sm:grid-cols-2">
        <div>
          <label className={labelCls} htmlFor={`rr-name-${productId}`}>
            Your name *
          </label>
          <input
            id={`rr-name-${productId}`}
            value={author}
            onChange={(e) => setAuthor(e.target.value)}
            placeholder="e.g. Maya"
            maxLength={80}
            className={inputCls}
          />
        </div>
        <div>
          <span className={labelCls}>Your rating *</span>
          <div className="flex min-h-[46px] items-center gap-1.5" role="radiogroup" aria-label="Rating">
            {[1, 2, 3, 4, 5].map((n) => (
              <button
                key={n}
                type="button"
                onClick={() => setRating(n)}
                role="radio"
                aria-checked={rating === n}
                aria-label={`Rate ${n} out of 5`}
                className={`h-11 w-11 cursor-pointer rounded-lg border text-[13px] font-bold transition-colors ${
                  n === rating
                    ? "border-black bg-black/10 text-black"
                    : "border-neutral-300 bg-white text-neutral-500 hover:border-black"
                }`}
              >
                {n}
              </button>
            ))}
          </div>
        </div>
      </div>

      <div className="mt-4">
        <label className={labelCls} htmlFor={`rr-title-${productId}`}>
          Title
        </label>
        <input
          id={`rr-title-${productId}`}
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="Sum it up in a few words"
          maxLength={100}
          className={inputCls}
        />
      </div>

      <div className="mt-4">
        <label className={labelCls} htmlFor={`rr-body-${productId}`}>
          Your review *
        </label>
        <textarea
          id={`rr-body-${productId}`}
          value={body}
          onChange={(e) => setBody(e.target.value)}
          rows={4}
          placeholder="What did you think of this piece?"
          maxLength={1500}
          className={inputCls}
        />
      </div>

      {error && (
        <p role="alert" className="mt-3 rounded-lg bg-red-50 px-4 py-2.5 text-[13px] font-medium text-[#E53935]">
          {error}
        </p>
      )}

      <button
        type="button"
        onClick={submit}
        disabled={submitting}
        className={`mt-5 inline-flex min-h-[48px] cursor-pointer items-center justify-center gap-2 rounded-full border px-8 text-[13px] font-bold uppercase tracking-[0.08em] transition-colors ${
          submitting
            ? "cursor-wait border-neutral-200 bg-neutral-200 text-neutral-500"
            : "border-neutral-300 bg-white text-black hover:border-black/60 hover:bg-black/5"
        }`}
      >
        {submitting ? "Submitting…" : "Submit review"}
      </button>
    </div>
  );
}

function PdpReviews({ productId }: { productId: string }) {
  // No review rows in the DB yet — honest empty state, exactly the
  // aapawz pattern for zero reviews.
  const reviews: PdpReview[] = [];
  const [sort, setSort] = useState<"recent" | "highest" | "lowest">("recent");
  const [saved, setSaved] = useState<Record<string, boolean>>({});

  const sorted = useMemo(() => {
    const arr = [...reviews];
    if (sort === "highest") arr.sort((x, y) => y.rating - x.rating);
    else if (sort === "lowest") arr.sort((x, y) => x.rating - y.rating);
    return arr;
  }, [reviews, sort]);

  return (
    <section id="reviews" className="scroll-mt-24 bg-white px-4 py-8 sm:px-6 lg:px-10 lg:py-10">
      <div className="mx-auto max-w-7xl">
        <div className="flex flex-wrap items-end justify-between gap-4">
          <h2 className="text-[20px] font-bold tracking-[-0.01em] text-neutral-900 lg:text-[22px]">
            Customer Reviews
          </h2>
          <label className="flex items-center gap-2 text-[13px] text-neutral-500">
            Sort by:
            <select
              value={sort}
              onChange={(e) => setSort(e.target.value as "recent" | "highest" | "lowest")}
              className="cursor-pointer rounded-lg border border-neutral-300 bg-white px-3 py-1.5 text-[13px] font-medium text-neutral-900"
            >
              <option value="recent">Most Recent</option>
              <option value="highest">Highest Rated</option>
              <option value="lowest">Lowest Rated</option>
            </select>
          </label>
        </div>

        <div className="mt-5 flex flex-col gap-8 lg:flex-row lg:gap-14">
          {/* Summary */}
          <div className="shrink-0">
            <div className="flex items-center gap-3">
              <span className="text-[40px] font-bold leading-none tracking-[-0.02em] text-neutral-900">
                —
              </span>
              <div>
                <PdpStars value={0} size={16} />
                <p className="mt-1 text-[13px] text-neutral-500">No reviews yet</p>
              </div>
            </div>
          </div>

          {/* Review list */}
          <div className="min-w-0 flex-1">
            {sorted.length > 0 ? (
              <ul className="divide-y divide-neutral-200 border-y border-neutral-200">
                {sorted.map((r) => (
                  <li key={r.id} className="flex gap-4 py-5">
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-x-2.5 gap-y-1">
                        <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-neutral-200 text-[13px] font-bold text-neutral-600" aria-hidden>
                          {r.author.charAt(0).toUpperCase()}
                        </span>
                        <span className="text-[13.5px] font-bold text-neutral-900">{r.author}</span>
                        {r.verified && (
                          <span className="text-[11.5px] text-neutral-400">· Verified Purchase</span>
                        )}
                      </div>
                      <div className="mt-2">
                        <PdpStars value={r.rating} size={13} />
                      </div>
                      {r.title && (
                        <h3 className="mt-1.5 text-[14.5px] font-bold text-neutral-900">{r.title}</h3>
                      )}
                      {r.body && (
                        <p className="mt-1 max-w-2xl text-[13.5px] leading-[1.75] text-neutral-600">{r.body}</p>
                      )}
                      {r.createdAt && (
                        <p className="mt-1.5 text-[12px] text-neutral-400">{fmtDate(r.createdAt)}</p>
                      )}
                    </div>
                    <button
                      type="button"
                      aria-label={saved[r.id] ? "Unsave review" : "Save review"}
                      aria-pressed={!!saved[r.id]}
                      onClick={() => setSaved((s) => ({ ...s, [r.id]: !s[r.id] }))}
                      className={`flex h-9 w-9 shrink-0 cursor-pointer items-center justify-center rounded-full border transition-colors ${
                        saved[r.id]
                          ? "border-[#E53935] text-[#E53935]"
                          : "border-neutral-200 text-neutral-400 hover:border-neutral-400 hover:text-neutral-700"
                      }`}
                    >
                      <Heart size={16} fill={saved[r.id] ? "currentColor" : "none"} aria-hidden />
                    </button>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="rounded-2xl border border-neutral-200 bg-neutral-50 p-8 text-center text-[14px] text-neutral-500">
                No reviews yet — be the first to share your thoughts.
              </p>
            )}
          </div>
        </div>

        <div className="mt-8 max-w-3xl">
          <ReviewForm productId={productId} />
        </div>
      </div>
    </section>
  );
}

// ── Page assembly ───────────────────────────────────────────────────
// aapawz PdpExperience pattern: buy box LEFT (~40%), gallery RIGHT
// (~60%), sticky gallery on desktop. Buy box first on mobile (decision
// before imagery). Then info tabs, "You may also like", reviews.
// Every section is FULL BLEED (edge-to-edge backgrounds, max-w-7xl inner).

export function ProductDetail({
  product,
  variants,
  minPrice,
  priceRange,
  description,
  materials,
  features,
  categoryName,
  recommendations,
}: ProductDetailProps) {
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

  const galleryImages: GalleryImage[] = useMemo(() => {
    const list: GalleryImage[] = [];
    if (product.image_url) list.push({ url: product.image_url, alt: product.name });
    if (Array.isArray(product.images)) {
      for (const img of product.images) {
        if (typeof img === "string" && img && !list.some((l) => l.url === img)) {
          list.push({ url: img, alt: product.name });
        }
      }
    }
    return list;
  }, [product]);

  const tabs: PdpInfoTab[] = [
    {
      id: "details",
      label: "Details",
      content: (
        <div className="max-w-3xl">
          <p className="text-[14px] leading-[1.75] text-neutral-600">{description}</p>
          {features.length > 0 && (
            <ul className="mt-5 space-y-2">
              {features.map((f, i) => (
                <li key={i} className="flex items-start gap-2.5 text-[13.5px] text-neutral-700">
                  <Check size={15} strokeWidth={2.5} className="mt-0.5 shrink-0 text-neutral-900" aria-hidden />
                  <span>{f}</span>
                </li>
              ))}
            </ul>
          )}
          <p className="mt-5 text-[13px] text-neutral-500">
            Sold by <span className="font-bold text-neutral-900">UnSaid</span>
          </p>
        </div>
      ),
    },
    {
      id: "specifications",
      label: "Specifications",
      content: materials.hasAny ? (
        <dl className="max-w-3xl divide-y divide-neutral-100">
          {materials.entries.map((e) => (
            <div key={e.label} className="flex gap-6 py-3">
              <dt className="w-40 shrink-0 text-[13px] font-bold text-neutral-900">{e.label}</dt>
              <dd className="text-[13.5px] text-neutral-600">{e.value}</dd>
            </div>
          ))}
        </dl>
      ) : (
        <p className="max-w-3xl text-[14px] leading-relaxed text-neutral-500">
          Material details being finalized.
        </p>
      ),
    },
    {
      id: "shipping",
      label: "Shipping & Returns",
      content: (
        <div className="grid max-w-4xl gap-8 sm:grid-cols-2">
          <div>
            <h3 className="text-[14px] font-bold text-neutral-900">Shipping</h3>
            <p className="mt-2 text-[13.5px] leading-[1.75] text-neutral-600">
              Every piece is made to order. Complimentary shipping on all
              orders over $75.
            </p>
          </div>
          <div>
            <h3 className="text-[14px] font-bold text-neutral-900">Returns</h3>
            <p className="mt-2 text-[13.5px] leading-[1.75] text-neutral-600">
              Returns are accepted within 30 days of delivery.
            </p>
          </div>
        </div>
      ),
    },
  ];

  return (
    <main>
      {/* Breadcrumb */}
      <nav
        aria-label="Breadcrumb"
        className="bg-white px-4 pt-5 sm:px-6 lg:px-10"
      >
        <div className="mx-auto flex max-w-7xl flex-wrap items-center gap-2 text-[12.5px] text-neutral-500">
          <Link href="/shop" className="hover:text-neutral-900 hover:underline">
            Shop
          </Link>
          {categoryName && (
            <>
              <span aria-hidden className="text-neutral-300">/</span>
              <span>{categoryName}</span>
            </>
          )}
          <span aria-hidden className="text-neutral-300">/</span>
          <span className="font-semibold text-neutral-900">{product.name}</span>
        </div>
      </nav>

      {/* Hero — buy box LEFT, gallery RIGHT */}
      <section className="bg-white px-4 py-6 sm:px-6 lg:px-10 lg:py-8">
        <div className="mx-auto max-w-7xl">
          <div className="grid grid-cols-1 gap-6 lg:grid-cols-[minmax(0,0.4fr)_minmax(0,0.6fr)] lg:gap-10">
            {/* Buy box FIRST on mobile (decision before imagery) */}
            <div className="min-w-0">
              <ProductBuyBox
                product={product}
                variants={variants}
                minPrice={minPrice}
                sizes={sizes}
                colors={colors}
              />
            </div>
            {/* Gallery second on mobile, right on desktop */}
            <div className="min-w-0">
              <div className="lg:sticky lg:top-24">
                <ProductGallery images={galleryImages} name={product.name} badges={[]} />
              </div>
            </div>
          </div>
        </div>
      </section>

      <PdpInfoTabs tabs={tabs} />

      <YouMayAlsoLike recommendations={recommendations} />

      <PdpReviews productId={product.id} />
    </main>
  );
}
