import "../trust.css";
import TrustShell from "@/components/admin/TrustShell";

/**
 * Trust & Safety module frame: every route under /admin/trust
 * renders inside the fixed Trust & Safety sidebar (the winning
 * Orders/Accounting pattern), replacing the horizontal SubNav this
 * layout used to render above every page. The pages themselves
 * are unchanged.
 */
export default function TrustLayout({ children }: { children: React.ReactNode }) {
  return <TrustShell>{children}</TrustShell>;
}
