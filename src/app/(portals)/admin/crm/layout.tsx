import "./crm.css";

/**
 * CRM module pages: the customers list + profiles, leads,
 * automations, and Global Search.
 *
 * Module framing: the (portals)/admin layout's ModuleFrame router
 * renders CrmShell around every CRM route — including this tree's
 * flat siblings (/admin/customers, /admin/leads, /admin/automation)
 * — one frame per route, no second shell here (double-sidebar fix,
 * 2026-11-01). This layout stays for its .crm-root token scope.
 */
export default function CrmLayout({ children }: { children: React.ReactNode }) {
  return <div className="crm-root">{children}</div>;
}
