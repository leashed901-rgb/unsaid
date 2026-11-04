"use client";

import { useRef, useState } from "react";
import { Heart, Plus } from "lucide-react";
import Image from "next/image";
import Link from "next/link";
import { useStore } from "@/lib/store";
import { productSlug } from "@/lib/product-slug";

export type CatalogProduct = {
  id: string;
  name: string;
  brand: string | null;
  image: string | null;
  images: string[] | null;
  variantCount: number;
  minPrice: number | null;
  sizes: string[];
  colors: string[];
  /** Taxonomy facets (Product type / Occasion / Relationship / Collection). */
  facets?: { group: string; label: string }[];
};

// CatalogCard — renders a real supplier-catalog product (from Supabase) in the
// shop grid. Reuses the existing `.product-card` CSS classes for visual
// consistency. Links to /product/[id] (the premium product detail page).
// The card's photos are swappable in place — finger swipe or the dots —
// which is what motivates the Quick add; variants live on the PDP buy box.
export function CatalogCard({ p, index }: { p: CatalogProduct; index: number }) {
  const saved = useStore((s) => s.saved.includes(p.id));
  const toggleSaved = useStore((s) => s.toggleSaved);
  const openQuickAdd = useStore((s) => s.openQuickAdd);

  const price = p.minPrice != null ? `$${p.minPrice.toFixed(2)}` : "—";

  const gallery = Array.from(
    new Set([p.image, ...(p.images ?? [])].filter((u): u is string => !!u)),
  ).slice(0, 8);
  const [imgIndex, setImgIndex] = useState(0);
  const touchX = useRef<number | null>(null);
  const swiped = useRef(false);
  const currentImg = gallery[imgIndex] ?? gallery[0] ?? null;

  const onTouchStart = (e: React.TouchEvent) => {
    touchX.current = e.touches[0]?.clientX ?? null;
  };
  const onTouchEnd = (e: React.TouchEvent) => {
    if (touchX.current == null || gallery.length < 2) return;
    const dx = (e.changedTouches[0]?.clientX ?? touchX.current) - touchX.current;
    touchX.current = null;
    if (Math.abs(dx) < 40) return;
    swiped.current = true;
    setImgIndex((i) => {
      const next = dx < 0 ? i + 1 : i - 1;
      return ((next % gallery.length) + gallery.length) % gallery.length;
    });
  };
  const onLinkClick = (e: React.MouseEvent) => {
    if (swiped.current) {
      e.preventDefault();
      swiped.current = false;
    }
  };

  return (
    <article className="product-card" style={{ animationDelay: `${index * 70}ms` }}>
      <div className="product-image-wrap" onTouchStart={onTouchStart} onTouchEnd={onTouchEnd}>
        <Link href={`/product/${productSlug(p.name, p.id)}`} className="product-image-link" aria-label={`View ${p.name}`} onClick={onLinkClick}>
          {currentImg ? (
            <Image unoptimized src={currentImg} alt={p.name} fill sizes="(max-width: 768px) 50vw, (max-width: 1200px) 33vw, 25vw" loading="lazy" />
          ) : (
            <div style={{ width: "100%", height: "100%", background: "#fff" }} />
          )}
        </Link>
        {p.variantCount > 1 && <span className="product-badge">{p.variantCount} options</span>}
        <button
          className={`save-btn ${saved ? "saved" : ""}`}
          onClick={() => toggleSaved(p.id)}
          aria-label={saved ? "Remove from saved" : "Save item"}
        >
          <Heart size={17} fill={saved ? "currentColor" : "none"} />
        </button>
        {gallery.length > 1 && (
          <div className="card-dots">
            {gallery.map((u, i) => (
              <button
                key={`${u}-${i}`}
                type="button"
                className={i === imgIndex ? "on" : ""}
                aria-label={`View photo ${i + 1} of ${p.name}`}
                aria-current={i === imgIndex}
                onClick={(e) => {
                  e.preventDefault();
                  e.stopPropagation();
                  setImgIndex(i);
                }}
              />
            ))}
          </div>
        )}
        <button className="quick-add-btn" onClick={() => openQuickAdd({
          ...p,
          // Map CatalogProduct → Product shape the modal expects.
          // The modal reads .price, .category, .color, .description.
          price: p.minPrice ?? 0,
          category: p.brand ?? "UnSaid",
          color: p.colors[0] ?? "Multiple options",
          description: p.variantCount > 0 ? `${p.variantCount} variants available` : "Made to order",
          image: currentImg ?? "",
          badge: undefined,
        } as any)}>
          Quick add <Plus size={15} />
        </button>
        <div className="product-swatch">
          <span />
          <span />
          <span />
        </div>
      </div>
      <div className="product-details">
        <div>
          <span className="product-category">{p.brand || "UnSaid"}</span>
          <h3>{p.name}</h3>
        </div>
        <span className="product-price">{price}</span>
      </div>
    </article>
  );
}
