import "../trust.css";

/**
 * Trust & Safety module pages: identity and business verification,
 * risk, disputes, fraud, policies, compliance, moderation, appeals,
 * and the trust audit log.
 *
 * Module framing: the (portals)/admin layout's ModuleFrame router
 * renders TrustShell around every Trust route — including the tree's
 * flat siblings (/admin/sellers, /admin/sellers/*, /admin/listings)
 * — one frame per route, no second shell here (double-sidebar fix,
 * 2026-11-01). This layout stays because the trust pages use
 * trust.css .ts-* classes throughout.
 */
export default function TrustLayout({ children }: { children: React.ReactNode }) {
  return <>{children}</>;
}
