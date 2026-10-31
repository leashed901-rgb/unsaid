import { redirect } from "next/navigation";

// /admin-login — the admin shell sends visitors here when the server
// session resolves to no staff user (see (portals)/admin/layout.tsx).
// There was no page at this address, so those visitors landed on a 404.
// The admin door is /login: send them there, carrying a safe `next`
// destination through when one was given.
export default async function AdminLoginPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string }>;
}) {
  const params = await searchParams;
  const next = params.next || "";
  const safeNext = next.startsWith("/") && !next.startsWith("//") ? next : "";
  redirect(safeNext ? `/login?next=${encodeURIComponent(safeNext)}` : "/login");
}
