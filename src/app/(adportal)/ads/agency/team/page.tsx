"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { PageHeader, MetricCard, StatusBadge, DataTable, FilterBar, BulkActionToolbar, EmptyState, Button, TabBar, FormField, EstimatePanel, PolicyPanel, ActivityTimeline, CardGrid, StatusToggle } from "@/components/ads/ui";

// Agency team, wired to the real roster: GET /api/ads/team returns the
// signed-in user's ad account members (ad_team_members rows, keyed by
// invited email until the person is linked to a user). No member is
// invented here: a signed-out visitor gets an honest empty state, a
// signed-in account with no roster gets an empty roster, and an
// unavailable team service says so instead of showing template names.
type TeamMember = { id: string; name: string; email: string; role: string; status: string };

export default function AgencyTeamPage() {
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [search, setSearch] = useState("");
  const [members, setMembers] = useState<TeamMember[] | null>(null);
  const [state, setState] = useState<"loading" | "signed-out" | "unavailable" | "ready">("loading");
  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const res = await fetch("/api/ads/team", { cache: "no-store" });
        if (cancelled) return;
        if (res.status === 401) { setState("signed-out"); setMembers([]); return; }
        if (!res.ok) { setState("unavailable"); setMembers([]); return; }
        const json = await res.json().catch(() => ({}));
        const rows: TeamMember[] = (json.members || []).map((m: any) => ({
          id: String(m.id),
          name: String(m.invited_email || ""),
          email: String(m.invited_email || ""),
          role: String(m.role || "viewer"),
          status: String(m.status || "invited"),
        }));
        setMembers(rows);
        setState("ready");
      } catch {
        if (!cancelled) { setState("unavailable"); setMembers([]); }
      }
    })();
    return () => { cancelled = true; };
  }, []);
  const visible = (members || []).filter((m) =>
    search.trim() === "" ||
    m.name.toLowerCase().includes(search.toLowerCase()) ||
    m.email.toLowerCase().includes(search.toLowerCase())
  );
  const toggleSelect = (id: string) => { const n = new Set(selected); n.has(id) ? n.delete(id) : n.add(id); setSelected(n); };
  const toggleAll = () => { setSelected(selected.size === visible.length ? new Set() : new Set(visible.map((item: any) => item.id))); };

  return (
    <div>
      <PageHeader title="Agency Team" description="Manage agency users and roles." actions={<Link href="/ads/agency/team/invite"><Button>Invite Member</Button></Link>} />

      <FilterBar searchPlaceholder="Search members…" onSearch={setSearch} />

      {state === "loading" ? (
        <p>Loading your team…</p>
      ) : state === "signed-out" ? (
        <EmptyState title="You're not signed in" description="Sign in to see your agency team." action={{ label: "Sign in", href: "/login" }} />
      ) : state === "unavailable" ? (
        <EmptyState title="Team list isn't available right now" description="Your agency team couldn't be loaded. Try again in a moment — no team members are shown until the real list loads." />
      ) : visible.length === 0 ? (
        <EmptyState title="No team members yet" description="Nobody has been added to this ad account's team yet. Invite someone to get started." action={{ label: "Invite Member", href: "/ads/agency/team/invite" }} />
      ) : (
        <>
          <BulkActionToolbar selectedCount={selected.size} actions={[
              { label: "Remove", onClick: () => {}, variant: "danger" as const }
          ]} />

          <DataTable
            columns={[
              { key: "name", label: "Member", render: (v: string) => <span className="font-medium text-neutral-900">{v}</span> },
              { key: "email", label: "Email" },
              { key: "role", label: "Role" },
              { key: "status", label: "Status", render: (v: string) => <StatusBadge status={v as any} /> }
            ]}
            data={visible}
            selectable
            selected={selected}
            onToggleSelect={toggleSelect}
            onToggleAll={toggleAll}
          />
        </>
      )}
    </div>
  );
}
