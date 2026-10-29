import ShopApp, { type ShopData } from "./shop-app";
import { fetchTopCategories, fetchSupplierProducts, fetchBrandsByCategory } from "@/lib/supabase";

export default async function ShopPage() {
  const topDepartments = await fetchTopCategories();
  const { products, total } = await fetchSupplierProducts({ hasImagesOnly: true, limit: 24, offset: 0 });

  const data: ShopData = {
    categoryName: "All products",
    categorySlug: "",
    breadcrumb: [],
    children: topDepartments,
    topDepartments,
    products,
    totalProducts: total,
    brands: [],
  };

  return <ShopApp data={data} />;
}
