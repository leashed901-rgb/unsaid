import Link from "next/link";

/**
 * CRM sub-navigation in the owner's tree order (§1): Customers, Segments,
 * Leads, Automations, Data Management, Search. The CRM lands on 1.2
 * Customers. Templates are NOT a tab — the tree files them inside the
 * customer profile's Communication section (1.3), which is where they live.
 */
const LINKS = [
  { href: "/admin/crm", label: "Customers", match: "/admin/crm", tip: "Your customer list with the totals on top — everyone who has bought or enquired, and who needs a follow-up." },
  { href: "/admin/crm/segments", label: "Segments", match: "/admin/crm/segments", tip: "Groups of customers — like “VIPs” or “hasn't ordered in 6 months” — so you can write to just them." },
  { href: "/admin/crm/leads", label: "Leads", match: "/admin/crm/leads", tip: "People who showed interest but haven't bought yet. Your follow-up list." },
  { href: "/admin/crm/automations", label: "Automations", match: "/admin/crm/automations", tip: "Messages that run by themselves — cart reminders, birthday messages, win-backs, payment reminders." },
  { href: "/admin/crm/dedupe", label: "Data Management", match: "/admin/crm/dedupe", tip: "Tidy-up tools — find customers who appear twice and merge them into one, and spot missing contact details." },
  { href: "/admin/crm/search", label: "Search", match: "/admin/crm/search", tip: "One search box for everything — customers, orders, payments, invoices, documents, and messages." },
];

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
