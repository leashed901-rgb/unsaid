"use client";

import { PageHeader } from "@/components/ads/v2-ui";
import { SmartLinksManager } from "@/components/ads/smart-links-manager";

// Smart Links & Pre-Save Engine (W8).
export default function SmartLinksPage() {
  return (
    <div>
      <PageHeader
        title="Smart Links"
        description="One short link per campaign — share it anywhere, and every click is counted on the link."
        breadcrumbs={[
          { label: "Ad Center", href: "/ads" },
          { label: "Tools" },
          { label: "Smart Links" },
        ]}
      />
      <SmartLinksManager />
    </div>
  );
}
