import "../trust.css";
import { SubNav, SUPPORT_NAV } from "@/components/trust/subnav";
import SupportShell from "@/components/admin/SupportShell";

/**
 * Support Desk module frame: the fixed Support Desk sidebar
 * (Accounting pattern, via SupportShell — the same treatment the
 * Orders and CRM modules shipped with) wraps every page under
 * /admin/support: the ticket queue and ticket detail, reporting,
 * operations, configuration, and notifications. The module's own
 * SubNav bar is preserved verbatim above the frame, exactly where
 * it rendered before (it is reported as a navigation duplicate of
 * the sidebar for the owner's decision — not removed here).
 */
export default function SupportLayout({ children }: { children: React.ReactNode }) {
  return (
    <div>
      <SubNav items={SUPPORT_NAV} />
      <SupportShell>{children}</SupportShell>
    </div>
  );
}
