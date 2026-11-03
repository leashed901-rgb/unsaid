"use client";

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
export function CatalogCard({ p, index }: { p: CatalogProduct; index: number }) {
  const saved = useStore((s) => s.saved.includes(p.id));
  const toggleSaved = useStore((s) => s.toggleSaved);
  const openQuickAdd = useStore((s) => s.openQuickAdd);

  const price = p.minPrice != null ? `$${p.minPrice.toFixed(2)}` : "—";

  return (
    <article className="product-card" style={{ animationDelay: `${index * 70}ms` }}>
      <div className="product-image-wrap">
        <Link href={`/product/${productSlug(p.name, p.id)}`} className="product-image-link" aria-label={`View ${p.name}`}>
          {p.image ? (
            <Image unoptimized src={p.image} alt={p.name} fill sizes="(max-width: 768px) 50vw, (max-width: 1200px) 33vw, 25vw" loading="lazy" />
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
        <button className="quick-add-btn" onClick={() => openQuickAdd({
          ...p,
          // Map CatalogProduct → Product shape the modal expects.
          // The modal reads .price, .category, .color, .description.
          price: p.minPrice ?? 0,
          category: p.brand ?? "UnSaid",
          color: p.colors[0] ?? "Multiple options",
          description: p.variantCount > 0 ? `${p.variantCount} variants available` : "Made to order",
          image: p.image ?? "",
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
      <div className="product-colors">
        {p.colors.length > 0 ? `${p.colors.slice(0, 3).join(" · ")}` : "Multiple options"}
        {p.variantCount > 0 && <span> · {p.variantCount} variants</span>}
      </div>
    </article>
  );
}
