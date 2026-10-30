import { redirect } from "next/navigation";

export const dynamic = "force-dynamic";

/**
 * The customer list moved home to the CRM (tree 1.2): /admin/crm IS the
 * Customers page now. This old URL keeps working — it redirects (307) to
 * the CRM Customers page carrying the same view/filters/search.
 */
export default async function CustomersRedirect({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const sp = await searchParams;
  const u = new URLSearchParams();
  for (const [k, v] of Object.entries(sp)) {
    if (typeof v === "string" && v) u.set(k, v);
    else if (Array.isArray(v) && v[0]) u.set(k, v[0]);
  }
  const qs = u.toString();
  redirect(qs ? `/admin/crm?${qs}` : "/admin/crm");
}
