

/**
 * Ecommerce module pages: overview, collections, publishing, orders, shipping settings, taxes, returns.
 *
 * Module framing: the (portals)/admin layout's ModuleFrame router
 * renders this module's shell around every route in this tree — one
 * frame per route, no second shell here (double-sidebar fix,
 * 2026-11-01). This layout stays for its CSS scope.
 */
export default function Layout({ children }: { children: React.ReactNode }) {
  return <>{children}</>;
}
