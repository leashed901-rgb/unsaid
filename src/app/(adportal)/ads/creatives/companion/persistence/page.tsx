"use client";

import Link from "next/link";

export default function Page() {
  return (
    <div>
      <div className="mb-6 flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-neutral-900">Persistence</h1>
          <p className="mt-1 text-sm text-neutral-500">Companion persistence settings.</p>
        </div>
      </div>
      <div className="rounded-xl border border-neutral-100 bg-white p-6 text-sm text-neutral-600">
        <p>Companion persistence isn't a setting in this system — there's no persistence store behind this page. Companion behavior follows the creative itself, which lives in the <a className="font-medium text-neutral-900 underline" href="/ads/creatives/library">Creative Library</a>.</p>
      </div>
    </div>
  );
}
