"use client";

import { create } from "zustand";
import type { Product } from "./catalog";
import { addToCart, fetchCurrentCustomerId } from "./commerce/cart-client";

type State = {
  cartCount: number;
  saved: (number | string)[];
  quickProduct: Product | null;
  size: string;
  added: boolean;
  cartError: string | null;
  searchOpen: boolean;
  mobileMenu: boolean;
  assistantOpen: boolean;
  accountOpen: boolean;
  openQuickAdd: (p: Product) => void;
  closeQuickAdd: () => void;
  setSize: (s: string) => void;
  addToBag: () => Promise<void>;
  toggleSaved: (id: number | string) => void;
  setSearchOpen: (v: boolean) => void;
  setMobileMenu: (v: boolean) => void;
  setAssistantOpen: (v: boolean) => void;
  setAccountOpen: (v: boolean) => void;
};

export const useStore = create<State>((set, get) => ({
  cartCount: 0,
  saved: [],
  quickProduct: null,
  size: "",
  added: false,
  cartError: null,
  searchOpen: false,
  mobileMenu: false,
  assistantOpen: false,
  accountOpen: false,
  openQuickAdd: (p) => set({ quickProduct: p, size: "", added: false, cartError: null }),
  closeQuickAdd: () => set({ quickProduct: null }),
  setSize: (s) => set({ size: s }),
  addToBag: async () => {
    const { size, quickProduct } = get();
    if (!size || !quickProduct) return;
    set({ cartError: null });
    try {
      const customerId = await fetchCurrentCustomerId();
      await addToCart({
        customerId,
        supplier_catalog_product_id: String(quickProduct.id),
        quantity: 1,
      });
      set((s) => ({ cartCount: s.cartCount + 1, added: true, cartError: null }));
    } catch (err: unknown) {
      const msg = err instanceof Error ? err.message : "Could not add to bag.";
      set({ cartError: msg, added: false });
    }
  },
  toggleSaved: (id: number | string) =>
    set((s) => ({
      saved: s.saved.includes(id)
        ? s.saved.filter((x) => x !== id)
        : [...s.saved, id],
    })),
  setSearchOpen: (v) => set({ searchOpen: v }),
  setMobileMenu: (v) => set({ mobileMenu: v }),
  setAssistantOpen: (v) => set({ assistantOpen: v }),
  setAccountOpen: (v) => set({ accountOpen: v }),
}));
