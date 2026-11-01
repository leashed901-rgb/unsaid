import type { Metadata } from "next";
import Subnav from "../subnav";
import ConnectionsClient from "./connections-client";

export const metadata: Metadata = { title: "Connections & Keys — Admin" };
export const dynamic = "force-dynamic";

export default function ConnectionsPage() {
  return (
    <div>
      <Subnav />
      <h1 style={{ marginBottom: 6 }}>Connections &amp; Keys</h1>
      <p className="small-muted" style={{ maxWidth: 640, marginBottom: 22 }}>
        This page connects your store to the services it works with — payments, your printing
        suppliers, visitor statistics, and more. For each service: open its website with the
        button, copy your key from there, paste it here, and press Save. That is all there is
        to it — the store starts using it right away. Keys are stored locked (encrypted) and
        are never shown again after saving.
      </p>
      <p style={{ marginBottom: 22 }}>
        <a
          className="btn btn-primary"
          href="/admin/integrations/connect"
          data-tip="Connect one service the guided way: pick it, see what it does and what to have ready, then paste its key. It saves to this same page — nothing is different underneath, just explained step by step."
        >
          Connect a service — step by step →
        </a>
      </p>
      <ConnectionsClient />
    </div>
  );
}
