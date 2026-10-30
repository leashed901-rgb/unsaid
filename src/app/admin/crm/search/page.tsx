import type { Metadata } from "next";
import CrmNav from "@/components/crm/CrmNav";
import GlobalSearch from "@/components/crm/GlobalSearch";

export const metadata: Metadata = { title: "Global Search — CRM" };
export const dynamic = "force-dynamic";

export default function CrmSearchPage() {
  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Global search</h1>
          <p>One search across customers, orders, payments, invoices, documents, and messages.</p>
        </div>
      </div>
      <CrmNav current="/admin/crm/search" />
      <GlobalSearch />
    </div>
  );
}
