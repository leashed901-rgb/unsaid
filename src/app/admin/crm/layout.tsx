import "./crm.css";
import CrmShell from "@/components/admin/CrmShell";

/**
 * CRM module frame: the fixed CRM sidebar (Accounting pattern, via
 * CrmShell — the same treatment the Orders module shipped with)
 * wraps every page under /admin/crm: the customers list and
 * profiles, segments, leads, automations, Customer Data
 * Management, Global Search, and Message templates. The module's
 * own .crm-root token scope is preserved verbatim inside the frame.
 */
export default function CrmLayout({ children }: { children: React.ReactNode }) {
  return (
    <CrmShell>
      <div className="crm-root">{children}</div>
    </CrmShell>
  );
}
