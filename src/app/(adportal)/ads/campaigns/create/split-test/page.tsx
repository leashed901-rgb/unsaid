"use client";

import { CreateStepShell } from "@/components/ads/create-step";

export default function Page() {
  return (
    <CreateStepShell title="Split Test" description="Run an A/B experiment inside the campaign.">
      <div className="rounded-xl border border-neutral-100 bg-white p-6 text-sm text-neutral-600">
        <p>Split testing isn't part of the campaign model — there is no variant split, holdout or winner selection in the create flow or the delivery ledger. The practical route is two campaigns with different creatives, compared on the Analytics pages.</p>
      </div>
    </CreateStepShell>
  );
}
