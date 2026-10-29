import type { Metadata } from "next";
import { Suspense } from "react";

export const metadata: Metadata = {
  title: "Fabric — Design Studio",
  description: "Admin workspace for product design, CRM, orders, and catalog management.",
};

// Admin route — renders the Fabric Design Studio HTML template.
// The template is a standalone HTML file with Konva.js, inline scripts, and
// inline styles. We serve it via a full-viewport iframe so all canvas logic,
// product library, and route switching work exactly as designed.
// To wire up real data (Supabase tables, API contracts, hooks), the prior
// "pets" codebase and Supabase credentials need to be shared.
export default function AdminPage() {
  return (
    <div style={{ margin: 0, padding: 0, height: "100vh", overflow: "hidden" }}>
      <iframe
        src="/fabric-admin.html"
        title="Fabric Admin"
        style={{
          width: "100%",
          height: "100%",
          border: "none",
          display: "block",
        }}
      />
    </div>
  );
}
