import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";

export const metadata = { title: "Relationships — UnSaid" };

export default function RelationshipsPage() {
  const node = (taxonomy as any[]).find((n: any) => n.name === "Relationships");
  const slugs = node ? [node.slug] : [];
  return <ShopApp slugs={slugs} />;
}
