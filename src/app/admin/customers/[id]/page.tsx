import { redirect } from "next/navigation";

export const dynamic = "force-dynamic";

/**
 * The customer profile moved home to the CRM (tree 1.3):
 * /admin/crm/customers/[id]. This old URL keeps working — it redirects
 * (307) to the profile's CRM home carrying the same tab/filters.
 */
export default async function CustomerProfileRedirect({
  params,
  searchParams,
}: {
  params: Promise<{ id: string }>;
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const { id } = await params;
  const sp = await searchParams;
  const u = new URLSearchParams();
  for (const [k, v] of Object.entries(sp)) {
    if (typeof v === "string" && v) u.set(k, v);
    else if (Array.isArray(v) && v[0]) u.set(k, v[0]);
  }
  const qs = u.toString();
  redirect(qs ? `/admin/crm/customers/${id}?${qs}` : `/admin/crm/customers/${id}`);
}
