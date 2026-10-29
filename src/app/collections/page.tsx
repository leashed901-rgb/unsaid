import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/marketplace-static";

export const metadata = { title: "Collections — UnSaid" };

export default function CollectionsPage() {
  const collectionsNode = (taxonomy as any[]).find((n: any) => n.name === "Collections");
  const slugs = collectionsNode ? [collectionsNode.slug] : [];
  return <ShopApp slugs={slugs} />;
}
