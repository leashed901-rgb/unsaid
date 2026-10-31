import type { Metadata } from "next";
import PublishClient from "./publish-client";

export const metadata: Metadata = {
  title: "Publish — UnSaid",
  description:
    "Publish a design step by step: confirm the product, pass the artwork and print checks against the supplier's captured spec, then — in the next checkpoint — collection, price, destinations, and publish.",
};

/**
 * Publish wizard (Wizard #2 in notes/wizard-catalog.md) — the guided
 * exit from the Design Studio, launched from the studio Review tab's
 * "Publish wizard — step by step" button with ?designId= and
 * ?catalogProduct= for the design being published.
 *
 * CHECKPOINT 1: the stepper shell (all six steps named) plus Steps
 * 1–2 working — Product (the studio's bound product/stage state) and
 * Artwork & print checks (the DPI auditor gate + preflight fit/stored
 * checks against the captured supplier spec). Steps 3–6 are honest
 * placeholders; no publish plumbing is touched. The server page
 * renders the client wrapper (PublishClient) because the wizard
 * reuses canvas-editor's stage lookup, which pulls in Konva.
 */
export default function PublishPage() {
  return <PublishClient />;
}
