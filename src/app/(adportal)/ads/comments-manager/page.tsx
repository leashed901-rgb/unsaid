"use client";

import { useEffect, useState } from "react";
import { PageHeader, TabBar, FilterBar, DataTable, Button, EmptyState } from "@/components/ads/ui";

// Comments Manager, wired to the real session. There is no live comments
// source in this app (no comments table, no comments API), so this page
// never invents commenters or comments: a signed-out visitor is asked to
// sign in, and a signed-in advertiser sees an honest empty state until
// real comments on their ads exist to show. The header, tabs, and search
// stay in place; only the data source changed — template comment rows
// (including a fabricated "Alex Rivera" comment) are no longer rendered.
export default function CommentsManagerPage() {
  const [tab, setTab] = useState(0);
  const [search, setSearch] = useState("");
  const [state, setState] = useState<"loading" | "signed-out" | "ready">("loading");

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const res = await fetch("/api/auth/portal-session", { cache: "no-store" });
        const json = await res.json().catch(() => ({}));
        if (!cancelled) setState(json?.user ? "ready" : "signed-out");
      } catch {
        if (!cancelled) setState("signed-out");
      }
    })();
    return () => { cancelled = true; };
  }, []);

  return (
    <div className="mx-auto max-w-7xl p-6">
      <PageHeader
        title="Comments Manager"
        description="Monitor, reply to, and moderate comments on your ads."
      />
      <TabBar tabs={["All Comments", "Unreplied", "Flagged", "Hidden"]} active={tab} onChange={setTab} />
      <FilterBar searchPlaceholder="Search comments…" onSearch={setSearch} />
      {state === "loading" ? (
        <p>Loading comments…</p>
      ) : state === "signed-out" ? (
        <EmptyState title="You're not signed in" description="Sign in to manage comments on your ads." action={{ label: "Sign in", href: "/login" }} />
      ) : (
        <EmptyState title="No comments yet" description="Nobody has commented on your ads yet. New comments will appear here when they arrive." />
      )}
    </div>
  );
}
