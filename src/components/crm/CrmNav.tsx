import Link from "next/link";

const LINKS = [
  { href: "/admin/crm", label: "Overview", match: "/admin/crm", tip: "The CRM home page — customer totals and recent activity." },
  { href: "/admin/customers", label: "Customers", match: "/admin/customers", tip: "Your full customer list — everyone who has bought or enquired." },
  { href: "/admin/crm/segments", label: "Segments", match: "/admin/crm/segments", tip: "Groups of customers — like “VIPs” or “hasn't ordered in 6 months” — so you can write to just them." },
  { href: "/admin/crm/leads", label: "Leads", match: "/admin/crm/leads", tip: "People who showed interest but haven't bought yet. Your follow-up list." },
  { href: "/admin/crm/automations", label: "Automations", match: "/admin/crm/automations", tip: "Messages and tasks that run by themselves — like a thank-you email after an order." },
  { href: "/admin/crm/templates", label: "Templates", match: "/admin/crm/templates", tip: "Ready-made wording for messages you send often, so you don't retype it." },
  { href: "/admin/crm/dedupe", label: "Data Management", match: "/admin/crm/dedupe", tip: "Tidy-up tools — find customers who appear twice and merge them into one." },
  { href: "/admin/crm/search", label: "Global Search", match: "/admin/crm/search", tip: "One search box for everything — customers, orders, and more." },
];

/** Static CRM sub-navigation (client-side tree, per build plan — never DB-rendered). */
export default function CrmNav({ current }: { current: string }) {
  return (
    <nav className="crm-subnav" aria-label="CRM">
      {LINKS.map((l) => (
        <Link key={l.href} href={l.href} className={current === l.match ? "crm-on" : undefined} data-tip={l.tip}>
          {l.label}
        </Link>
      ))}
    </nav>
  );
}
