import Link from "next/link";

const LINKS = [
  { href: "/admin/integrations", label: "Overview" },
  { href: "/admin/integrations/connections", label: "Connections & Keys" },
  { href: "/admin/integrations/social", label: "Social accounts" },
  { href: "/admin/integrations/calendar", label: "Calendar & queue" },
  { href: "/admin/integrations/share", label: "Share a product" },
  { href: "/admin/integrations/partners", label: "Partner portals" },
];

export default function Subnav() {
  return (
    <nav className="int-subnav">
      {LINKS.map((l) => (
        <Link key={l.href} href={l.href}>{l.label}</Link>
      ))}
    </nav>
  );
}
