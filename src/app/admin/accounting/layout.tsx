"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./accounting.css";

const NAV: { section: string; items: { href: string; label: string }[] }[] = [
  { section: "Overview", items: [{ href: "/admin/accounting", label: "Dashboard" }] },
  {
    section: "Books",
    items: [
      { href: "/admin/accounting/books", label: "Transactions" },
      { href: "/admin/accounting/books/journal", label: "Journal Entries" },
      { href: "/admin/accounting/books/accounts", label: "Chart of Accounts" },
      { href: "/admin/accounting/books/ledger", label: "General Ledger" },
    ],
  },
  {
    section: "Sales",
    items: [
      { href: "/admin/accounting/sales", label: "Customer Accounts" },
      { href: "/admin/accounting/sales/estimates", label: "Estimates" },
      { href: "/admin/accounting/sales/recurring", label: "Recurring Invoices" },
      { href: "/admin/accounting/sales/checkouts", label: "Checkouts" },
      { href: "/admin/accounting/sales/statements", label: "Customer Statements" },
    ],
  },
  {
    section: "Money In / Out",
    items: [
      { href: "/admin/accounting/invoices", label: "Invoices" },
      { href: "/admin/accounting/deposits", label: "Deposits" },
      { href: "/admin/accounting/payments", label: "Payments" },
      { href: "/admin/accounting/refunds", label: "Refunds" },
      { href: "/admin/accounting/refunds/disputes", label: "Disputes" },
      { href: "/admin/accounting/gift-cards", label: "Gift Cards & Store Credit" },
      { href: "/admin/accounting/purchases", label: "Bills & Purchases" },
      { href: "/admin/accounting/purchases/vendors", label: "Vendors" },
      { href: "/admin/accounting/purchases/services", label: "Products & Services" },
    ],
  },
  {
    section: "Banking & Tax",
    items: [
      { href: "/admin/accounting/banking", label: "Banking" },
      { href: "/admin/accounting/banking/payouts", label: "Payouts & Reconciliation" },
      { href: "/admin/accounting/taxes", label: "Taxes" },
    ],
  },
  {
    section: "Reports",
    items: [
      { href: "/admin/accounting/reports/trial-balance", label: "Trial Balance" },
      { href: "/admin/accounting/reports/profit-loss", label: "Profit & Loss" },
      { href: "/admin/accounting/reports/balance-sheet", label: "Balance Sheet" },
      { href: "/admin/accounting/reports/revenue", label: "Revenue" },
    ],
  },
];

export default function AccountingLayout({ children }: { children: React.ReactNode }) {
  const path = usePathname();
  return (
    <div className="acct-shell">
      <aside className="acct-side">
        <div className="acct-side-title">Accounting</div>
        {NAV.map((group) => (
          <div key={group.section} className="acct-side-group">
            <div className="acct-side-section">{group.section}</div>
            {group.items.map((item) => (
              <Link
                key={item.href}
                href={item.href}
                className={`acct-side-item${path === item.href ? " active" : ""}`}
              >
                {item.label}
              </Link>
            ))}
          </div>
        ))}
      </aside>
      <div className="acct-body">{children}</div>
    </div>
  );
}
