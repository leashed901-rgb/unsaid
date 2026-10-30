import type { Metadata } from "next";
import { createServerClient } from "@/lib/supabase";
import Link from "next/link";

export const metadata: Metadata = { title: "Customers — Admin" };
export const dynamic = "force-dynamic";

export default async function AdminCustomersPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; page?: string }>;
}) {
  const params = await searchParams;
  const q = params.q || "";
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const perPage = 48;

  const db = createServerClient();
  let query = db
    .from("crm_customers")
    .select("id, email, first_name, last_name, created_at", { count: "exact" })
    .order("created_at", { ascending: false })
    .range((page - 1) * perPage, page * perPage - 1);

  if (q) query = query.or(`email.ilike.%${q}%,first_name.ilike.%${q}%,last_name.ilike.%${q}%`);
  const { data: customers, count } = await query;
  const totalPages = Math.ceil((count || 0) / perPage);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Customers</h1>
        <p>{(count || 0).toLocaleString()} customers</p>
      </div>

      <div className="fabric-toolbar">
        <form method="GET" style={{ display: "flex", gap: 8 }}>
          <input
            name="q"
            defaultValue={q}
            placeholder="Search name or email…"
            className="fabric-search"
          />
          <button type="submit" className="fabric-btn fabric-btn-sm">Search</button>
        </form>
      </div>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr>
              <th>Name</th>
              <th>Email</th>
              <th>Since</th>
            </tr>
          </thead>
          <tbody>
            {(customers || []).map((c: any) => (
              <tr key={c.id}>
                <td style={{ fontWeight: 600 }}>
                  {[c.first_name, c.last_name].filter(Boolean).join(" ") || "—"}
                </td>
                <td>{c.email || "—"}</td>
                <td>{new Date(c.created_at).toLocaleDateString()}</td>
              </tr>
            ))}
          </tbody>
        </table>
        {(!customers || customers.length === 0) && (
          <div className="fabric-empty">No customers found.</div>
        )}
      </div>

      {totalPages > 1 && (
        <div style={{ display: "flex", gap: 8, justifyContent: "center", marginTop: 16 }}>
          {page > 1 && (
            <Link href={`/admin/customers?q=${encodeURIComponent(q)}&page=${page - 1}`} className="fabric-btn fabric-btn-sm">
              ← Prev
            </Link>
          )}
          <span style={{ padding: "7px 12px", fontSize: 13, color: "#7c7e89" }}>
            Page {page} of {totalPages}
          </span>
          {page < totalPages && (
            <Link href={`/admin/customers?q=${encodeURIComponent(q)}&page=${page + 1}`} className="fabric-btn fabric-btn-sm">
              Next →
            </Link>
          )}
        </div>
      )}
    </div>
  );
}
