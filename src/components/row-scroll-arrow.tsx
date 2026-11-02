"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { ChevronRight } from "lucide-react";

// Reusable horizontal-scroll arrow. Drop it next to any scrollable row;
// it finds the row by selector, advances by one card+gap per click, and
// hides itself once the row reaches the end.
//
// Used by the "Made for your people." collection row and the "Shop by
// department." row — same arrow, same behaviour, same look.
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
    setAtEnd(el.scrollLeft + el.clientWidth >= el.scrollWidth - 2);
  }, []);

  useEffect(() => {
    const grid = document.querySelector<HTMLElement>(gridSelector);
    if (!grid) return;
    gridRef.current = grid;
    check();
    grid.addEventListener("scroll", check, { passive: true });
    const ro = new ResizeObserver(check);
    ro.observe(grid);
    return () => {
      grid.removeEventListener("scroll", check);
      ro.disconnect();
    };
  }, [gridSelector, check]);

  function next() {
    const el = gridRef.current;
    if (!el) return;
    const card = el.querySelector<HTMLElement>(".collection-card, .department-card");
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
