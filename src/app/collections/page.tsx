import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";

export const metadata = { title: "Collections — UnSaid" };

export default function CollectionsPage() {
  // Collections are under Home & Living > Collections in the taxonomy
  const homeNode = (taxonomy as any[]).find((n: any) => n.name === "Home & Living");
  const collectionsNode = homeNode?.children.find((c: any) => c.name === "Collections");
  const slugs = collectionsNode ? [homeNode.slug, collectionsNode.slug] : [];
  return <ShopApp slugs={slugs} />;
}
