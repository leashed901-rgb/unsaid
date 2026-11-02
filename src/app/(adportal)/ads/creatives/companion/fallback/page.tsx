"use client";

import Link from "next/link";

export default function Page() {
  return (
    <div>
      <div className="mb-6 flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-neutral-900">Fallback</h1>
          <p className="mt-1 text-sm text-neutral-500">Companion fallback behavior.</p>
        </div>
      </div>
      <div className="rounded-xl border border-neutral-100 bg-white p-6 text-sm text-neutral-600">
        <p>There's no fallback configuration store in this system — when an ad serves without a companion asset, the serving layer simply runs the primary creative. There's nothing to configure here because the fallback behavior isn't a setting.</p>
      </div>
    </div>
  );
}
