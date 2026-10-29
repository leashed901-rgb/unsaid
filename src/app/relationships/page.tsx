import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/marketplace-static";

export const metadata = { title: "Relationships — UnSaid" };

export default function RelationshipsPage() {
  // Find the Relationships slug path in the taxonomy
  const relationshipsNode = (taxonomy as any[]).find((n: any) => n.name === "Relationships");
  const slugs = relationshipsNode ? [relationshipsNode.slug] : [];
  return <ShopApp slugs={slugs} />;
}
