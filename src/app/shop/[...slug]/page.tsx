import ShopApp from "../shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { notFound } from "next/navigation";

export default async function ShopCategoryPage({ params }: { params: Promise<{ slug: string[] }> }) {
  const { slug } = await params;
  // Validate against the real taxonomy
  let nodes: any[] = taxonomy;
  for (const s of slug) {
    const found = nodes.find((n: any) => n.slug === s);
    if (!found) notFound();
    nodes = found.children || [];
  }
  return <ShopApp slugs={slug} />;
}

export async function generateStaticParams() {
  const paths: { slug: string[] }[] = [];
  function walk(nodes: any[], path: string[] = []) {
    for (const n of nodes) {
      const full = [...path, n.slug];
      paths.push({ slug: full });
      if (n.children?.length) walk(n.children, full);
    }
  }
  walk(taxonomy);
  return paths;
}
