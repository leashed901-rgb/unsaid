import { redirect } from 'next/navigation';

/**
 * CRM unification CP2 — the imported (portals) customers face is retired;
 * the native CRM face (src/app/admin/crm/**) is the surviving module.
 *
 *   /admin/customers                    → /admin/crm
 *   /admin/customers?customer_id=<id>   → /admin/crm/customers/<id>
 *
 * Every other query param is forwarded untouched: the native list reads
 * q/page/view/type/stage/sort and the native profile reads
 * tab/note_filter/channel/type_filter. CustomersView.tsx stays on disk
 * (component preservation) — it is simply no longer routed.
 */
export default async function CustomersRedirectPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const sp = await searchParams;
  const customerId = typeof sp.customer_id === 'string' ? sp.customer_id : undefined;
  const rest = new URLSearchParams();
  for (const [key, value] of Object.entries(sp)) {
    if (key === 'customer_id') continue;
    if (Array.isArray(value)) value.forEach((v) => rest.append(key, v));
    else if (value !== undefined) rest.set(key, value);
  }
  const qs = rest.toString();
  if (customerId) {
    redirect(`/admin/crm/customers/${customerId}${qs ? `?${qs}` : ''}`);
  }
  redirect(`/admin/crm${qs ? `?${qs}` : ''}`);
}
