import "../trust.css";

/**
 * Support Desk module pages: the ticket queue and ticket detail,
 * reporting, operations, configuration, and notifications.
 *
 * Module framing: the (portals)/admin layout's ModuleFrame router
 * renders SupportShell around every Support route — one frame per
 * route, no second shell here (double-sidebar fix, 2026-11-01). This
 * layout stays because the support pages use trust.css .ts-* classes
 * throughout.
 */
export default function SupportLayout({ children }: { children: React.ReactNode }) {
  return <div>{children}</div>;
}
