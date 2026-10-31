import { redirect } from "next/navigation";

export const dynamic = "force-dynamic";

/**
 * CRM route reversal R1 (owner ruling 2026-10-31 05:52 CDT): this old
 * profile URL now lands on the SURVIVING CRM design — the imported
 * customers face, where a profile is addressed by the CustomersView
 * deep link. (CP2 had pointed this redirect at the native profile,
 * /admin/crm/customers/[id]; the ruling reverses the direction, and
 * the native profile route itself now redirects to the same place.)
 *
 *   /admin/customers/[id] → /admin/customers?customer_id=[id]
 *
 * Any other query params are forwarded untouched.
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
  u.set("customer_id", id);
  for (const [k, v] of Object.entries(sp)) {
    if (k === "customer_id") continue;
    if (Array.isArray(v)) v.forEach((x) => u.append(k, x));
    else if (v !== undefined) u.set(k, v);
  }
  redirect(`/admin/customers?${u.toString()}`);
}
