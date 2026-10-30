import "../trust.css";
import { SubNav, SUPPORT_NAV } from "@/components/trust/subnav";

export default function SupportLayout({ children }: { children: React.ReactNode }) {
  return (
    <div>
      <SubNav items={SUPPORT_NAV} />
      {children}
    </div>
  );
}
