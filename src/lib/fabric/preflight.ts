/**
 * Fabric studio — preflight validation (architecture doc §8).
 *
 * Runs before a design may move draft → needs_review → ready_to_publish.
 * Errors block the transition; warnings surface in the review panel but
 * do not block. Checks are geometric (artwork inside the real print
 * spec), commercial (title/price/category/supplier), and structural
 * (a persisted print file exists for every designed surface).
 */

import type { DesignNode } from "@/lib/admin/design-node";
import type { ResolvedTemplate, Surface } from "./templates";

export interface CanvasStateV2 {
  app: "Fabric Design Studio";
  version: 2;
  productName: string;
  productType: string;
  garmentColor: string;
  supplierCatalogProductId: string | null;
  templateKind: string;
  surfaces: Record<Surface, DesignNode[]>;
  /**
   * Additive workspace extensions (Konva completion build). All
   * optional — older saved designs simply don't have them, and every
   * reader treats absence as "none". They ride the same canvas_state
   * JSON; no migration is involved.
   */
  boards?: SketchBoard[];
  gangSheets?: GangSheet[];
  book?: BookState | null;
  annotations?: AnnotationState | null;
}

/** A freehand sketch board: draw first, deliver to AI when ready. */
export interface SketchBoard {
  id: string;
  name: string;
  nodes: DesignNode[];
}

/** One placed artwork on a DTF gang sheet (positions in inches). */
export interface GangItem {
  id: string;
  src: string;
  name: string;
  xIn: number;
  yIn: number;
  wIn: number;
  /** height / width of the source image. */
  aspect: number;
  rotation: number;
}

/** A DTF gang sheet: many artworks arranged on one printable sheet. */
export interface GangSheet {
  id: string;
  name: string;
  widthIn: number;
  heightIn: number;
  items: GangItem[];
}

export interface BookPage {
  id: string;
  label: string;
  nodes: DesignNode[];
}

/** A multi-page book design (cover + interior pages). */
export interface BookState {
  trimWIn: number;
  trimHIn: number;
  pages: BookPage[];
}

/**
 * A PDF annotation board: the first node of `nodes` is the locked
 * page image; the rest are the annotation layers drawn over it.
 */
export interface AnnotationState {
  sourceName: string;
  /** The page image the annotations sit on (asset URL or data URL). */
  imageSrc: string;
  /** Physical page size when known (from the PDF MediaBox). */
  physWIn: number | null;
  physHIn: number | null;
  nodes: DesignNode[];
}

export interface PreflightIssue {
  level: "error" | "warning";
  surface: Surface | null;
  message: string;
}

export interface PreflightResult {
  ok: boolean;
  errors: PreflightIssue[];
  warnings: PreflightIssue[];
}

interface DesignFacts {
  canvas_state: unknown;
  product_title: string | null;
  retail_price: number | null;
  category_id: string | null;
  supplier_catalog_product_id: string | null;
  print_file_path: string | null;
}

/**
 * On-canvas bounds of one node. Exported (additive) so the Publish
 * wizard's Step 2 can run this exact geometry for its live print-area
 * fit check — one bounds implementation, never a parallel copy.
 */
export function nodeBounds(n: DesignNode): { x: number; y: number; w: number; h: number } {
  // A flipped node (negative scale) renders in the negative direction
  // from its anchor; span() maps (origin, size, scale) to the true
  // on-canvas start + positive size either way.
  const span = (origin: number, size: number, scale: number) => {
    const a = origin;
    const b = origin + size * scale;
    return { start: Math.min(a, b), size: Math.abs(b - a) };
  };
  switch (n.kind) {
    case "text": {
      const sx = span(n.x, n.width, n.scaleX);
      // Height = the canvas's own rendered height: TextNodeView
      // (canvas-editor) renders Konva Text with
      // lineHeight = node.lineHeight ?? 1.15, and Konva's text box
      // is fontSize × lineHeight per line. The previous fixed 1.3
      // factor overstated single-line text height, so text the
      // canvas measured as fitting the print area failed this
      // bounds check (Publish wizard CP2a root cause). One line is
      // the model here, as before — glyph wrapping is not measured
      // in this pure helper.
      const sy = span(n.y, n.fontSize * (n.lineHeight ?? 1.15), n.scaleY);
      return { x: sx.start, y: sy.start, w: sx.size, h: sy.size };
    }
    case "rect":
    case "image": {
      const sx = span(n.x, n.width, n.scaleX);
      const sy = span(n.y, n.height, n.scaleY);
      return { x: sx.start, y: sy.start, w: sx.size, h: sy.size };
    }
    case "circle":
      return {
        x: n.x - n.radius * Math.abs(n.scaleX),
        y: n.y - n.radius * Math.abs(n.scaleY),
        w: n.radius * 2 * Math.abs(n.scaleX),
        h: n.radius * 2 * Math.abs(n.scaleY),
      };
    case "line":
    case "arrow": {
      if (!n.points.length) return { x: n.x, y: n.y, w: 0, h: 0 };
      let minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity;
      for (let i = 0; i + 1 < n.points.length; i += 2) {
        minX = Math.min(minX, n.points[i]);
        maxX = Math.max(maxX, n.points[i]);
        minY = Math.min(minY, n.points[i + 1]);
        maxY = Math.max(maxY, n.points[i + 1]);
      }
      const xa = n.x + minX * n.scaleX;
      const xb = n.x + maxX * n.scaleX;
      const ya = n.y + minY * n.scaleY;
      const yb = n.y + maxY * n.scaleY;
      return {
        x: Math.min(xa, xb),
        y: Math.min(ya, yb),
        w: Math.abs(xb - xa),
        h: Math.abs(yb - ya),
      };
    }
    case "group": {
      // Union of child bounds in local space, mapped through the
      // group's own anchor + scale.
      let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      for (const child of n.children) {
        const b = nodeBounds(child);
        x0 = Math.min(x0, b.x);
        y0 = Math.min(y0, b.y);
        x1 = Math.max(x1, b.x + b.w);
        y1 = Math.max(y1, b.y + b.h);
      }
      if (!n.children.length) return { x: n.x, y: n.y, w: 0, h: 0 };
      const gxa = n.x + x0 * n.scaleX;
      const gxb = n.x + x1 * n.scaleX;
      const gya = n.y + y0 * n.scaleY;
      const gyb = n.y + y1 * n.scaleY;
      return {
        x: Math.min(gxa, gxb),
        y: Math.min(gya, gyb),
        w: Math.abs(gxb - gxa),
        h: Math.abs(gyb - gya),
      };
    }
  }
}

export function asCanvasStateV2(raw: unknown): CanvasStateV2 | null {
  if (!raw || typeof raw !== "object") return null;
  const s = raw as Record<string, unknown>;
  if (s.version !== 2 || typeof s.surfaces !== "object" || !s.surfaces) {
    return null;
  }
  const surfaces = s.surfaces as Record<string, unknown>;
  return {
    app: "Fabric Design Studio",
    version: 2,
    productName: String(s.productName ?? ""),
    productType: String(s.productType ?? ""),
    garmentColor: String(s.garmentColor ?? "#ffffff"),
    supplierCatalogProductId:
      typeof s.supplierCatalogProductId === "string"
        ? s.supplierCatalogProductId
        : null,
    templateKind: String(s.templateKind ?? ""),
    surfaces: {
      Front: Array.isArray(surfaces.Front) ? (surfaces.Front as DesignNode[]) : [],
      Back: Array.isArray(surfaces.Back) ? (surfaces.Back as DesignNode[]) : [],
    },
    // Additive workspace extensions pass through untouched (they are
    // the studio's own data; preflight only validates surfaces).
    ...(Array.isArray(s.boards) ? { boards: s.boards as SketchBoard[] } : {}),
    ...(Array.isArray(s.gangSheets)
      ? { gangSheets: s.gangSheets as GangSheet[] }
      : {}),
    ...(s.book && typeof s.book === "object"
      ? { book: s.book as BookState }
      : {}),
    ...(s.annotations && typeof s.annotations === "object"
      ? { annotations: s.annotations as AnnotationState }
      : {}),
  };
}

export function runPreflight(
  design: DesignFacts,
  template: ResolvedTemplate | null,
): PreflightResult {
  const errors: PreflightIssue[] = [];
  const warnings: PreflightIssue[] = [];
  const err = (surface: Surface | null, message: string) =>
    errors.push({ level: "error", surface, message });
  const warn = (surface: Surface | null, message: string) =>
    warnings.push({ level: "warning", surface, message });

  const state = asCanvasStateV2(design.canvas_state);
  if (!state) {
    err(null, "Design was saved by the legacy studio (no per-surface state). Reopen it in the studio and save again.");
    return { ok: false, errors, warnings };
  }

  if (!design.supplier_catalog_product_id) {
    err(null, "No supplier catalog product selected — the design is not tied to a real product.");
  }
  if (!design.product_title?.trim()) err(null, "Product title is empty.");
  if (!design.retail_price || design.retail_price <= 0) {
    err(null, "Retail price must be greater than zero.");
  }
  if (!design.category_id) err(null, "No storefront category chosen.");

  const designedSurfaces = (Object.keys(state.surfaces) as Surface[]).filter(
    (s) => state.surfaces[s].length > 0,
  );
  if (designedSurfaces.length === 0) {
    err(null, "The canvas is empty — add artwork before review.");
  }

  if (template) {
    const { trim, safe } = template.stage;
    for (const surface of designedSurfaces) {
      for (const node of state.surfaces[surface]) {
        const b = nodeBounds(node);
        const outsideTrim =
          b.x < trim.x - 1 ||
          b.y < trim.y - 1 ||
          b.x + b.w > trim.x + trim.width + 1 ||
          b.y + b.h > trim.y + trim.height + 1;
        if (outsideTrim) {
          err(
            surface,
            `"${node.name}" extends outside the print area on the ${surface} — it would be clipped in production.`,
          );
          continue;
        }
        const outsideSafe =
          b.x < safe.x ||
          b.y < safe.y ||
          b.x + b.w > safe.x + safe.width ||
          b.y + b.h > safe.y + safe.height;
        if (outsideSafe) {
          warn(
            surface,
            `"${node.name}" crosses the safe area on the ${surface} — keep important content inside it.`,
          );
        }
        if (node.kind === "image" && node.src.startsWith("blob:")) {
          err(
            surface,
            `"${node.name}" is a temporary browser image — upload it so the artwork is stored with the design.`,
          );
        }
      }
    }
    if (template.spec.source === "default") {
      warn(
        null,
        "This supplier variant carries no print spec — per-kind default dimensions were used. Verify against the supplier before fulfilling.",
      );
    }
  }

  if (designedSurfaces.length > 0 && !design.print_file_path) {
    warn(null, "No print file exported yet — one will be generated during publish if still missing.");
  }

  return { ok: errors.length === 0, errors, warnings };
}
