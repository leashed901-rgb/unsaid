import { NextRequest, NextResponse } from "next/server";
import { getCategoryProducts } from "@/lib/products-server";

// GET /api/products?path=apparel&limit=32&offset=0
// Shares the SAME name-resolution + cache as the shop pages (RSCs), so the
// API and the SSR always return identical data. Used for Load More /
// pagination — the first page comes baked into the SSR HTML.
export async function GET(req: NextRequest) {
  try {
    const path = req.nextUrl.searchParams.get("path") || "";
    const limit = Math.min(Number(req.nextUrl.searchParams.get("limit")) || 32, 64);
    const offset = Math.max(Number(req.nextUrl.searchParams.get("offset")) || 0, 0);
    const { products, total } = await getCategoryProducts(path, limit, offset);
    return NextResponse.json({ products, total });
  } catch (e) {
    // Missing Supabase env vars at runtime or unexpected failure — return
    // empty so the grid shows "No products here yet" instead of a 500.
    return NextResponse.json({ products: [], total: 0, error: "catalog-unavailable" });
  }
}
