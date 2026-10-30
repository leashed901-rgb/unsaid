import type { Metadata } from "next";
import NewDesignWizard from "./new-design-wizard";

export const metadata: Metadata = {
  title: "New Design — UnSaid",
  description:
    "Start a new design the guided way: pick a category, then a subcategory, then the product — one decision at a time.",
};

/**
 * New Design wizard (Wizard #1 in notes/wizard-catalog.md) — the guided
 * entry into the Design Studio. CHECKPOINT 1: the stepper shell plus
 * steps 1–3 (Category → Subcategory → Product) against the same catalog
 * contract the studio picker reads. Steps 4–6 (Supplier, Organize,
 * Canvas) are the next checkpoint; the flow ends at product selection.
 * The studio itself is untouched — this is an additive entry flow that
 * will hand off into it.
 */
export default function NewDesignPage() {
  return <NewDesignWizard />;
}
