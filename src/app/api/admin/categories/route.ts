/**
 * /api/admin/categories
 *
 * GET  — full category tree (nested) for admin pickers.
 * POST — create a category or subcategory.
 *        Body: { name, parentId?, parentSlug?, description?, sortOrder? }
 *        - parentId or parentSlug = create as a subcategory of that parent.
 *        - Neither = create as a top-level (L1) department.
 *        Level is computed from the parent (parent.level + 1), enforced 1–5.
 *        Slug is auto-generated from the name and deduped.
 *
 * Publishing steps (Kim's question — "what are the steps for publishing
 * to a category, a subcategory, or creating a new category/subcategory,
 * and rendering those pages?"):
 *
 *   1. PUBLISH TO A CATEGORY:       POST /api/admin/publish { ..., categoryId }
 *   2. PUBLISH TO A SUBCATEGORY:    POST /api/admin/publish { ..., categoryId: <sub-id> }
 *                                    (subcategories are just categories with a parent_id)
 *   3. CREATE A NEW CATEGORY:       POST /api/admin/categories { name }
 *   4. CREATE A NEW SUBCATEGORY:    POST /api/admin/categories { name, parentId }
 *   5. RENDER: /shop/[...slug] resolves DB categories first (fallback to the
 *      static taxonomy), so a newly created category renders immediately —
 *      no code deploy needed. generateStaticParams includes DB categories.
 */

import { NextResponse, type NextRequest } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { requireAdminApi } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PLATFORM_TENANT_ID = getTenantId();

/**
 * Platform-shared rows use tenant_id = NULL. Match both the platform
 * tenant and NULL so admin sees the real catalog.
 */
function tenantFilter(query: any) {
  return query.or(`tenant_id.eq.${PLATFORM_TENANT_ID},tenant_id.is.null`);
}

function slugify(name: string): string {
  return (
    name
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
      .slice(0, 80) || "category"
  );
}

type CategoryRow = {
  id: string;
  parent_id: string | null;
  level: number;
  name: string;
  slug: string;
  description: string | null;
  sort_order: number | null;
  is_active: boolean;
};

export async function GET() {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const supabase = createServerClient();
    const { data, error } = await tenantFilter(
      supabase
        .from("categories")
        .select("id, parent_id, level, name, slug, description, sort_order, is_active"),
    )
      .order("sort_order", { ascending: true })
      .order("name", { ascending: true });
    if (error) throw error;

    const rows = (data ?? []) as CategoryRow[];
    // Build nested tree.
    const byId = new Map<string, CategoryRow & { children: unknown[] }>();
    for (const r of rows) byId.set(r.id, { ...r, children: [] });
    const roots: unknown[] = [];
    for (const r of rows) {
      const node = byId.get(r.id)!;
      if (r.parent_id && byId.has(r.parent_id)) {
        (byId.get(r.parent_id)!.children as unknown[]).push(node);
      } else {
        roots.push(node);
      }
    }
    return NextResponse.json({ categories: roots, total: rows.length });
  } catch (e: unknown) {
    return NextResponse.json(
      { error: e instanceof Error ? e.message : "Failed to list categories" },
      { status: 500 },
    );
  }
}

export async function POST(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const supabase = createServerClient();
    const body = await req.json().catch(() => ({}));
    const name: string = (body?.name ?? "").trim();
    if (!name) {
      return NextResponse.json({ error: "name is required" }, { status: 400 });
    }
    const description: string | null = body?.description ?? null;
    const sortOrder: number | null =
      typeof body?.sortOrder === "number" ? body.sortOrder : null;

    // ── Resolve parent (subcategory) ──
    let parent: { id: string; level: number; slug: string } | null = null;
    if (body?.parentId) {
      const { data, error } = await tenantFilter(
        supabase.from("categories").select("id, level, slug"),
      )
        .eq("id", body.parentId)
        .single();
      if (error || !data) {
        return NextResponse.json({ error: "Parent category not found" }, { status: 404 });
      }
      parent = data;
    } else if (body?.parentSlug) {
      const { data, error } = await tenantFilter(
        supabase.from("categories").select("id, level, slug"),
      )
        .eq("slug", body.parentSlug)
        .limit(1)
        .maybeSingle();
      if (error || !data) {
        return NextResponse.json({ error: "Parent category not found" }, { status: 404 });
      }
      parent = data;
    }

    const level = parent ? parent.level + 1 : 1;
    if (level > 5) {
      return NextResponse.json(
        { error: "Category depth is limited to 5 levels" },
        { status: 400 },
      );
    }

    // ── Unique slug ──
    let slug = slugify(name);
    const { data: taken } = await tenantFilter(
      supabase.from("categories").select("id"),
    )
      .eq("slug", slug)
      .limit(1);
    if (taken?.length) slug = `${slug}-${Date.now().toString(36)}`;

    // sort_order is NOT NULL — default to end of sibling list.
    let finalSortOrder = sortOrder;
    if (finalSortOrder === null) {
      const siblingQuery = parent
        ? supabase.from("categories").select("sort_order").eq("parent_id", parent.id)
        : supabase.from("categories").select("sort_order").is("parent_id", null);
      const { data: siblings } = await siblingQuery;
      const maxSort = Math.max(0, ...((siblings ?? []).map((s) => s.sort_order ?? 0)));
      finalSortOrder = maxSort + 1;
    }

    const { data: created, error } = await supabase
      .from("categories")
      .insert({
        tenant_id: null, // platform-shared (matches existing catalog rows)
        parent_id: parent?.id ?? null,
        level,
        name,
        slug,
        description,
        sort_order: finalSortOrder,
        is_active: true,
      })
      .select("id, parent_id, level, name, slug, description, is_active")
      .single();
    if (error) {
      return NextResponse.json(
        { error: `Insert failed: ${error.message}` },
        { status: 500 },
      );
    }

    return NextResponse.json({
      ok: true,
      category: created,
      // The shop page this category renders at (DB-resolved, no deploy needed).
      url: parent ? `/shop/${parent.slug}/${slug}` : `/shop/${slug}`,
    });
  } catch (e: unknown) {
    return NextResponse.json(
      { error: e instanceof Error ? e.message : "Failed to create category" },
      { status: 500 },
    );
  }
}
