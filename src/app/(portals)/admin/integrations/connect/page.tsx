import type { Metadata } from "next";
import Subnav from "../subnav";
import ConnectWizard from "./connect-wizard";

export const metadata: Metadata = { title: "Connect a Service — Admin" };
export const dynamic = "force-dynamic";

/**
 * Connect a Service wizard (Wizard #3 in notes/wizard-catalog.md) —
 * the guided way to plug in one service, launched from the
 * Connections & Keys page's "Connect a service — step by step"
 * button. All four steps work: pick the service from the shared
 * integrations catalog, what it does + what you'll need, paste the
 * key through the existing connections save path, then Step 4 tests
 * the key against the real service (POST /api/admin/integrations/
 * test) and ends on the proof line — or says plainly why not. The
 * matching Help article (wizard rule 7) is "connect-a-service-wizard"
 * in lib/help/articles.
 */
export default function ConnectServicePage() {
  return (
    <div>
      <Subnav />
      <ConnectWizard />
    </div>
  );
}
