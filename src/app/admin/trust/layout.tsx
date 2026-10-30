import "../trust.css";
import { SubNav, TRUST_NAV } from "@/components/trust/subnav";

export default function TrustLayout({ children }: { children: React.ReactNode }) {
  return (
    <div>
      <SubNav items={TRUST_NAV} />
      {children}
    </div>
  );
}
