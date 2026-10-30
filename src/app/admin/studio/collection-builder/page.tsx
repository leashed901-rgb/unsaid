import type { Metadata } from "next";
import CollectionBuilderClient from "./collection-builder-client";

export const metadata: Metadata = {
  title: "Collection Builder — Fabric Studio",
  description:
    "Build shippable collections from studio designs with supplier conflict detection.",
};

export default function CollectionBuilderPage() {
  return (
    <div className="mx-auto max-w-7xl px-4 py-8">
      <div className="mb-6">
        <h1 className="text-2xl font-bold tracking-tight">Collection Builder</h1>
        <p className="mt-1 text-muted-foreground">
          Select designs, name the collection, and publish — everything ships
          together when it shares one supplier.
        </p>
      </div>
      <CollectionBuilderClient />
    </div>
  );
}
