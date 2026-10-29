import ShopApp, { type ShopData } from "../shop-app";
import {
  fetchCategoryByPath,
  fetchChildren,
  fetchTopCategories,
  fetchProductsByCategoryRecursive,
  fetchBrandsByCategory,
  fetchAllCategoryPaths,
} from "@/lib/supabase";
import { notFound } from "next/navigation";

export default async function ShopCategoryPage({ params }: { params: Promise<{ slug: string[] }> }) {
  const { slug } = await params;

  const result = await fetchCategoryByPath(slug);
  if (!result) notFound();

  const { category, ancestors } = result;

  // Fetch: children, products (recursive), brands, top departments
  const [children, { products, total }, brands, topDepartments] = await Promise.all([
    fetchChildren(category.id),
    fetchProductsByCategoryRecursive(category.id, 24, 0),
    fetchBrandsByCategory(category.id),
    fetchTopCategories(),
  ]);

  const breadcrumb = [...ancestors, category].map(c => ({ name: c.name, slug: c.slug }));

  const data: ShopData = {
    categoryName: category.name,
    categorySlug: category.slug,
    breadcrumb: breadcrumb.map(b => ({ name: b.name, slug: b.slug })),
    children,
    topDepartments,
    products,
    totalProducts: total,
    brands,
  };

  return <ShopApp data={data} />;
}

export async function generateStaticParams() {
  const paths = await fetchAllCategoryPaths();
  return paths.map(slug => ({ slug }));
}
