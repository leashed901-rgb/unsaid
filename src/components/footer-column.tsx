import Link from "next/link";

export type FooterLink = { label: string; href: string };

export function FooterColumn({ title, links }: { title: string; links: FooterLink[] }) {
  return (
    <div className="footer-column">
      <h3>{title}</h3>
      {links.map((link) => (
        <Link key={link.label} href={link.href}>{link.label}</Link>
      ))}
    </div>
  );
}
