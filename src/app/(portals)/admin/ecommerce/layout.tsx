import EcommerceShell from "@/components/admin/EcommerceShell";

/**
 * Ecommerce module frame: the fixed Ecommerce sidebar (Accounting
 * pattern, via EcommerceShell — the same treatment the Orders, CRM
 * and Support Desk modules shipped with) wraps every page under
 * /admin/ecommerce: the overview, Product Collections, Product
 * Publishing, Ecommerce Orders, Shipping Settings, Ecommerce Taxes,
 * and Ecommerce Returns.
 */
export default function EcommerceLayout({ children }: { children: React.ReactNode }) {
  return <EcommerceShell>{children}</EcommerceShell>;
}
