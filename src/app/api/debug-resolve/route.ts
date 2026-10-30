import { NextRequest, NextResponse } from "next/server";
import { slugsToNames, resolveCategoryByNames } from "@/lib/catalog-cache";
import { fetchCategoryByPath } from "@/lib/supabase";

// TEMPORARY debug endpoint — diagnosing why name-resolution works locally
// but returns 0 products on Vercel. Reports each step of the chain.
export async function GET(req: NextRequest) {
  const path = req.nextUrl.searchParams.get("path") || "";
  const slugs = path.split("/").filter(Boolean);

  // Step 1: slug-based walk (expected to fail for mismatched slugs)
  let slugResult: unknown;
  try {
    slugResult = await fetchCategoryByPath(slugs);
  } catch (e) {
    slugResult = { error: String(e) };
  }

  // Step 2: slugs → names via the static taxonomy
  const names = slugsToNames(slugs);

  // Step 3: name-based resolution
  let nameResult: unknown;
  try {
    nameResult = names ? await resolveCategoryByNames(names) : null;
  } catch (e) {
    nameResult = { error: String(e) };
  }

  return NextResponse.json({
    slugs,
    slugWalk: slugResult ? "FOUND" : "NULL",
    slugWalkDetail: slugResult,
    taxonomyNames: names,
    nameResolve: nameResult ? "FOUND" : "NULL",
    nameResolveDetail: nameResult,
    env: {
      SUPABASE_URL: !!process.env.SUPABASE_URL,
      SERVICE_KEY: !!process.env.SUPABASE_SERVICE_ROLE_KEY,
      ANON_KEY: !!process.env.SUPABASE_ANON_KEY,
    },
  });
}
