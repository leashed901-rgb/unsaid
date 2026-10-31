import Link from "next/link";
import { getAdminContext } from "@/lib/admin/gate";
import { listStaffWithGrants, listAuthUsers } from "@/lib/admin/data";
import { PageHead, StaffDenied, fmtDate } from "@/components/admin/ui";
import { InviteUserForm, StaffStatusButton } from "@/components/admin/StaffWidgets";

export const dynamic = "force-dynamic";

/** Admin Users — Users (tree: Admin Users → Users: User, Assigned Role,
 *  2FA Security, Status, Last Active, Actions). */
export default async function AdminUsersPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;

  const [staff, authUsers] = await Promise.all([listStaffWithGrants(), listAuthUsers()]);
  const authById = new Map(authUsers.map((u) => [u.id, u]));

  return (
    <div>
      <PageHead title="Admin Users" sub="Staff accounts for the admin center — roles, 2FA, status and module access." />
      <div className="adm-grid adm-grid-2" style={{ alignItems: "start" }}>
        <div className="adm-table-wrap">
          <table className="adm-table">
            <thead>
              <tr>
                <th>User</th>
                <th>Assigned Role</th>
                <th>2FA Security</th>
                <th>Status</th>
                <th>Last Active</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {staff.map((s) => {
                const auth = authById.get(s.user_id);
                const status = !s.is_active ? "Inactive" : !s.accepted_at ? "Invited" : "Active";
                return (
                  <tr key={s.id}>
                    <td>
                      <Link href={`/admin/users/${s.id}`} style={{ fontWeight: 600 }} data-tip="Open this person’s staff record — their details, security, and module access.">
                        {s.display_name || s.email || "—"}
                      </Link>
                      <br />
                      <span style={{ color: "var(--muted-foreground)", fontSize: 12 }}>{s.email}</span>
                      {s.isPlatformAdmin && (
                        <>
                          {" "}
                          <span className="adm-badge adm-badge-brand">Platform Admin</span>
                        </>
                      )}
                      {s.is_owner && <span className="adm-badge adm-badge-teal">Owner</span>}
                    </td>
                    <td>{s.role_type ?? "—"}</td>
                    <td>{auth?.mfaEnabled ? <span className="adm-badge adm-badge-green">Enabled</span> : <span className="adm-badge adm-badge-amber">Not set up</span>}</td>
                    <td>
                      <span className={`adm-badge ${status === "Active" ? "adm-badge-green" : status === "Invited" ? "adm-badge-amber" : "adm-badge-red"}`}>
                        {status}
                      </span>
                    </td>
                    <td>{fmtDate(auth?.last_sign_in_at)}</td>
                    <td>
                      <span style={{ display: "inline-flex", gap: 6 }}>
                        <Link className="adm-btn adm-btn-ghost adm-btn-sm" href={`/admin/users/${s.id}`} data-tip="Open this person’s staff record to change their details or role.">Edit</Link>
                        {ctx.portalUserId !== s.id && <StaffStatusButton id={s.id} isActive={s.is_active} />}
                      </span>
                    </td>
                  </tr>
                );
              })}
              {staff.length === 0 && (
                <tr>
                  <td colSpan={6} style={{ color: "var(--muted-foreground)" }}>
                    No staff accounts yet — invite the first one.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
        <div className="adm-card">
          <h2>Invite a user</h2>
          <p style={{ color: "var(--muted-foreground)", fontSize: 13, marginTop: 0 }}>
            Creates the sign-in account and the staff record. Module access is
            granted afterwards under Roles &amp; Permissions.
          </p>
          <InviteUserForm />
        </div>
      </div>
    </div>
  );
}
