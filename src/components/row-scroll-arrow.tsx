"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { ChevronRight } from "lucide-react";

// Reusable horizontal-scroll arrow. Sits next to any scrollable row,
// advances by one card+gap per click, and hides once the row reaches
// the end. Re-checks on scroll, resize, and a delayed mount check
// (images/layout may not have settled when the effect first runs).
export function RowScrollArrow({
  gridSelector,
  arrowClassName = "collection-scroll-arrow",
}: {
  gridSelector: string;
  arrowClassName?: string;
}) {
  const [atEnd, setAtEnd] = useState(false);
  const gridRef = useRef<HTMLElement | null>(null);

  const check = useCallback(() => {
    const el = gridRef.current;
    if (!el) return;
    // Only hide if the row can actually scroll AND we're at the end.
    // If scrollWidth <= clientWidth the row hasn't overflowed yet —
    // keep the arrow visible (images may still be loading).
    const canScroll = el.scrollWidth > el.clientWidth + 2;
    setAtEnd(!canScroll || el.scrollLeft + el.clientWidth >= el.scrollWidth - 2);
  }, []);

  useEffect(() => {
    const grid = document.querySelector<HTMLElement>(gridSelector);
    if (!grid) return;
    gridRef.current = grid;
    check();
    // Re-check after a beat — flexbox + images settle late.
    const t1 = setTimeout(check, 200);
    const t2 = setTimeout(check, 1000);
    grid.addEventListener("scroll", check, { passive: true });
    const ro = new ResizeObserver(check);
    ro.observe(grid);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
      grid.removeEventListener("scroll", check);
      ro.disconnect();
    };
  }, [gridSelector, check]);

  function next() {
    const el = gridRef.current;
    if (!el) return;
    const card = el.querySelector<HTMLElement>(".collection-card, .department-card, .product-card");
    if (!card) return;
    const gap = parseFloat(getComputedStyle(el).columnGap || "0") || 0;
    el.scrollBy({ left: card.offsetWidth + gap, behavior: "smooth" });
  }

  if (atEnd) return null;

  return (
    <button
      type="button"
      className={arrowClassName}
      onClick={next}
      aria-label="See more cards"
    >
      <ChevronRight size={20} />
    </button>
  );
}
