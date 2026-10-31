"use client";

import { useRouter } from "next/navigation";
import { LogOut } from "lucide-react";

export default function AdminTopbar({
  email,
  role,
}: {
  email: string | null;
  role: string | null;
}) {
  const router = useRouter();

  async function signOut() {
    try {
      await fetch("/api/auth/logout", { method: "POST" });
    } catch {
      // session cookie may already be gone — leave anyway
    }
    router.push("/login");
    router.refresh();
  }

  return (
    <header className="adm-topbar">
      <span className="adm-topbar-title">Admin Center</span>
      <div className="adm-topbar-user">
        {role && <span className="adm-badge adm-badge-teal">{role}</span>}
        {email && <span style={{ color: "var(--muted-foreground)" }}>{email}</span>}
        <button type="button" className="adm-btn adm-btn-ghost adm-btn-sm" onClick={signOut}>
          <LogOut size={13} /> Sign out
        </button>
      </div>
    </header>
  );
}
