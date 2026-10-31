import type { Metadata } from "next";
import Subnav from "../subnav";
import ConnectWizard from "./connect-wizard";

export const metadata: Metadata = { title: "Connect a Service — Admin" };
export const dynamic = "force-dynamic";

/**
 * Connect a Service wizard (Wizard #3 in notes/wizard-catalog.md) —
 * the guided way to plug in one service, launched from the
 * Connections & Keys page's "Connect a service — step by step"
 * button. CHECKPOINT 1: Steps 1–3 working (pick the service from the
 * shared integrations catalog, what it does + what you'll need, paste
 * the key through the existing connections save path). Step 4 — the
 * live test ending on the proof line — is the next checkpoint and
 * renders as an honest placeholder; the matching Help article
 * (wizard rule 7) ships with it.
 */
export default function ConnectServicePage() {
  return (
    <div>
      <Subnav />
      <ConnectWizard />
    </div>
  );
}
