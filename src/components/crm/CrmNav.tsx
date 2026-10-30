import Link from "next/link";

const LINKS = [
  { href: "/admin/crm", label: "Overview", match: "/admin/crm" },
  { href: "/admin/customers", label: "Customers", match: "/admin/customers" },
  { href: "/admin/crm/segments", label: "Segments", match: "/admin/crm/segments" },
  { href: "/admin/crm/leads", label: "Leads", match: "/admin/crm/leads" },
  { href: "/admin/crm/automations", label: "Automations", match: "/admin/crm/automations" },
  { href: "/admin/crm/templates", label: "Templates", match: "/admin/crm/templates" },
  { href: "/admin/crm/dedupe", label: "Data Management", match: "/admin/crm/dedupe" },
  { href: "/admin/crm/search", label: "Global Search", match: "/admin/crm/search" },
];

/** Static CRM sub-navigation (client-side tree, per build plan — never DB-rendered). */
export default function CrmNav({ current }: { current: string }) {
  return (
    <nav className="crm-subnav" aria-label="CRM">
      {LINKS.map((l) => (
        <Link key={l.href} href={l.href} className={current === l.match ? "crm-on" : undefined}>
          {l.label}
        </Link>
      ))}
    </nav>
  );
}
