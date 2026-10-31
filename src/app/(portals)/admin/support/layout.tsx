import "../trust.css";
import SupportShell from "@/components/admin/SupportShell";

/**
 * Support Desk module frame: the fixed Support Desk sidebar
 * (Accounting pattern, via SupportShell — the same treatment the
 * Orders and CRM modules shipped with) wraps every page under
 * /admin/support: the ticket queue and ticket detail, reporting,
 * operations, configuration, and notifications.
 *
 * The module's old SubNav bar is removed under the owner's view-bar
 * law (2026-10-30): a module sidebar owns navigation between the
 * module's pages; a page-level bar may coexist only when it switches
 * views of the same page. The bar duplicated the sidebar's links, so
 * it goes — the same removal CRM's inner nav got on the owner's
 * order. src/components/trust/subnav.tsx is NOT touched: Trust &
 * Safety still renders its own nav (TRUST_NAV) from that file.
 * trust.css stays imported — the support pages use its .ts-* classes
 * throughout; only the SubNav render and its import are gone. Page
 * heads are unaffected: each page's own .fabric-page-head sits
 * inside the shell frame, whose sticky offsets never depended on
 * the bar (CRM's removal needed no spacing compensation either).
 */
export default function SupportLayout({ children }: { children: React.ReactNode }) {
  return (
    <div>
      <SupportShell>{children}</SupportShell>
    </div>
  );
}
