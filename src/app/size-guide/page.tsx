import type { Metadata } from "next";
import { BrandPage } from "@/components/brand-page";
import { SizeCharts } from "@/components/size-charts";
import { findBrandPage } from "@/lib/brand-pages";

// The owner's size-guide page (his editorial frame) + the REAL
// per-supplier charts from src/lib/size-guides.ts — every number
// traced to the supplier's own published chart.
const page = findBrandPage("size-guide")!;

export const metadata: Metadata = { title: page.title };

export default function Page() {
  return (
    <BrandPage page={page}>
      <section className="brand-extra">
        <SizeCharts />
      </section>
    </BrandPage>
  );
}
