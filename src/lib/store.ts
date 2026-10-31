"use client";

import { create } from "zustand";
import type { Product } from "./catalog";

type State = {
  cartCount: number;
  saved: (number | string)[];
  quickProduct: Product | null;
  size: string;
  added: boolean;
  searchOpen: boolean;
  mobileMenu: boolean;
  /** Shopping assistant flyout (assistant-panel.tsx) — opened from the header. */
  assistantOpen: boolean;
  setAssistantOpen: (v: boolean) => void;
  /** Account flyout (account-flyout.tsx) — opened from the header's Account control. */
  accountOpen: boolean;
  setAccountOpen: (v: boolean) => void;
  openQuickAdd: (p: Product) => void;
  closeQuickAdd: () => void;
  setSize: (s: string) => void;
  addToBag: () => void;
  toggleSaved: (id: number | string) => void;
  setSearchOpen: (v: boolean) => void;
  setMobileMenu: (v: boolean) => void;
};

export const useStore = create<State>((set, get) => ({
  cartCount: 0,
  saved: [],
  quickProduct: null,
  size: "",
  added: false,
  searchOpen: false,
  mobileMenu: false,
  assistantOpen: false,
  setAssistantOpen: (v) => set({ assistantOpen: v }),
  accountOpen: false,
  setAccountOpen: (v) => set({ accountOpen: v }),
  openQuickAdd: (p) => set({ quickProduct: p, size: "", added: false }),
  closeQuickAdd: () => set({ quickProduct: null }),
  setSize: (s) => set({ size: s }),
  addToBag: () => {
    if (!get().size) return;
    set((s) => ({ cartCount: s.cartCount + 1, added: true }));
  },
  toggleSaved: (id: number | string) =>
    set((s) => ({
      saved: s.saved.includes(id)
        ? s.saved.filter((x) => x !== id)
        : [...s.saved, id],
    })),
  setSearchOpen: (v) => set({ searchOpen: v }),
  setMobileMenu: (v) => set({ mobileMenu: v }),
}));
