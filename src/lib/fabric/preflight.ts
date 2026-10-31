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

/* ---- Rendered-text measurement ------------------------------------
 * A text node's stored `width` is the FRAME Konva wraps inside, not
 * the width of the letters that actually print: the default frame is
 * 180 design units for any content, changing the text or the font
 * size never narrows it, and the studio offers no control that does.
 * Measuring the frame made every fitting text layer fail the print-
 * area fit checks (a "Hello" layer measured 159 stage units wide
 * against the Bella + Canvas 3001's 141-unit print area, whatever
 * its content or font size) while a genuinely spilling layer
 * produced the identical verdict — the checks could not tell fit
 * from spill for text at all.
 *
 * So text bounds below measure the RENDERED GLYPHS, the way Konva
 * itself does (Konva.Text#_getTextWidth): a canvas 2D context set to
 * the node's own font (fontStyle + fontSize + fontFamily, the exact
 * string Konva builds in _getContextFont) measures the string, plus
 * letterSpacing once per grapheme. Lines are wrapped at word
 * boundaries against the frame width first (the studio renders with
 * wrap="word"), so the measured extent is the widest rendered line,
 * positioned inside the frame by the node's align — exactly the ink
 * that will print. Where no canvas exists (the server-side review
 * route), a deterministic per-glyph estimate in Arial-class metrics
 * stands in; it is an approximation of the same quantity, never the
 * frame width.
 */
let _measureCtx: CanvasRenderingContext2D | null | undefined;

function canvasMeasureContext(): CanvasRenderingContext2D | null {
  if (_measureCtx !== undefined) return _measureCtx;
  try {
    _measureCtx =
      typeof document !== "undefined" && document.createElement
        ? document.createElement("canvas").getContext("2d")
        : null;
  } catch {
    _measureCtx = null;
  }
  return _measureCtx;
}

/** Advance widths (em fractions) in Arial-class metrics — the
 *  no-canvas fallback only; the browser path measures for real. */
const GLYPH_EM: Record<string, number> = {
  a: 0.556, b: 0.556, c: 0.5, d: 0.556, e: 0.556, f: 0.278, g: 0.556,
  h: 0.556, i: 0.222, j: 0.222, k: 0.5, l: 0.222, m: 0.778, n: 0.556,
  o: 0.556, p: 0.556, q: 0.556, r: 0.333, s: 0.5, t: 0.278, u: 0.556,
  v: 0.5, w: 0.722, x: 0.5, y: 0.5, z: 0.5,
  A: 0.667, B: 0.667, C: 0.722, D: 0.722, E: 0.667, F: 0.611, G: 0.778,
  H: 0.722, I: 0.278, J: 0.5, K: 0.667, L: 0.556, M: 0.833, N: 0.722,
  O: 0.778, P: 0.667, Q: 0.778, R: 0.722, S: 0.667, T: 0.611, U: 0.722,
  V: 0.667, W: 0.944, X: 0.667, Y: 0.667, Z: 0.611,
  " ": 0.278, ".": 0.278, ",": 0.278, "'": 0.222, '"': 0.355,
  "!": 0.333, "?": 0.556, "-": 0.333, "&": 0.667, ":": 0.278,
  ";": 0.278, "(": 0.333, ")": 0.333,
};

function estimateLineWidth(text: string, n: Extract<DesignNode, { kind: "text" }>): number {
  const spacing = (n.letterSpacing ?? 0) * [...text].length;
  // Courier New is monospace: every glyph advances 0.6em.
  if (/courier/i.test(n.fontFamily)) {
    return [...text].length * 0.6 * n.fontSize + spacing;
  }
  let em = 0;
  for (const ch of text) {
    em += GLYPH_EM[ch] ?? (/[0-9]/.test(ch) ? 0.556 : 0.556);
  }
  const bold = /bold|700|800|900/.test(n.fontStyle ?? "") ? 1.03 : 1;
  return em * n.fontSize * bold + spacing;
}

/** The rendered advance width of ONE line of this text node —
 *  Konva's own formula (canvas measure + letterSpacing per grapheme)
 *  wherever a canvas exists. */
export function measureTextLineWidth(
  text: string,
  n: Extract<DesignNode, { kind: "text" }>,
): number {
  const ctx = canvasMeasureContext();
  if (ctx) {
    try {
      // Konva's _getContextFont: fontStyle, fontVariant ("normal"),
      // size, then the family wrapped in quotes.
      ctx.font = `${n.fontStyle || "normal"} normal ${n.fontSize}px "${n.fontFamily}"`;
      return (
        ctx.measureText(text).width +
        (n.letterSpacing ?? 0) * [...text].length
      );
    } catch {
      /* fall through to the estimate */
    }
  }
  return estimateLineWidth(text, n);
}

/** The lines Konva will actually render for this node: paragraphs
 *  split on \n, then wrapped at word boundaries against the frame
 *  width (wrap="word", as TextNodeView renders), splitting a single
 *  over-wide word by grapheme the way Konva's wrapper does. */
export function textRenderLines(
  n: Extract<DesignNode, { kind: "text" }>,
): string[] {
  const frame = n.width;
  const out: string[] = [];
  for (const paragraph of n.text.split("\n")) {
    if (!(frame > 0) || measureTextLineWidth(paragraph, n) <= frame) {
      out.push(paragraph);
      continue;
    }
    const splitWord = (word: string): string[] => {
      const parts: string[] = [];
      let cur = "";
      for (const ch of word) {
        if (cur && measureTextLineWidth(cur + ch, n) > frame) {
          parts.push(cur);
          cur = ch;
        } else {
          cur += ch;
        }
      }
      if (cur) parts.push(cur);
      return parts.length ? parts : [word];
    };
    let current = "";
    const tokens = paragraph.match(/\S+\s*/g) ?? [];
    for (const token of tokens) {
      const word = token.trimEnd();
      const candidate = current ? `${current} ${word}` : word;
      if (measureTextLineWidth(candidate, n) <= frame) {
        current = candidate;
        continue;
      }
      if (current) out.push(current);
      if (measureTextLineWidth(word, n) <= frame) {
        current = word;
      } else {
        const parts = splitWord(word);
        out.push(...parts.slice(0, -1));
        current = parts[parts.length - 1] ?? "";
      }
    }
    if (current) out.push(current);
    if (!tokens.length) out.push(paragraph);
  }
  return out.length ? out : [""];
}

/**
 * On-canvas bounds of one node. Exported (additive) so the Publish
 * wizard's Step 2 can run this exact geometry for its live print-area
 * fit check — one bounds implementation, never a parallel copy.
 * For text nodes the bounds are the RENDERED GLYPH extent (see the
 * measurement note above), never the stored frame width.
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
      // Curved lettering renders per-letter on an arc (TextNodeView's
      // curve branch — the frame width plays no part there either):
      // letter centres span the chord of the arc, symmetric about
      // the anchor, and the band drops from the arc's top by
      // radius × (1 − cos(halfArc)) plus one line of glyphs.
      if (n.curve) {
        const count = [...n.text].length;
        const halfArc =
          (Math.max(0, count - 1) * n.curve.spacingDeg * Math.PI) / 360;
        const chord = 2 * n.curve.radius * Math.sin(halfArc);
        const w = chord + n.fontSize;
        const h =
          n.curve.radius * (1 - Math.cos(halfArc)) +
          n.fontSize * (n.lineHeight ?? 1.15);
        const xa = n.x + (-w / 2) * n.scaleX;
        const xb = n.x + (w / 2) * n.scaleX;
        const ya = n.y + -n.curve.radius * n.scaleY;
        const yb = n.y + (-n.curve.radius + h) * n.scaleY;
        return {
          x: Math.min(xa, xb),
          y: Math.min(ya, yb),
          w: Math.abs(xb - xa),
          h: Math.abs(yb - ya),
        };
      }
      // Width = the rendered glyph extent of the widest wrapped
      // line, NOT the stored frame width (see the measurement note
      // above nodeBounds). Konva positions that line inside the
      // frame by align (left / centred / right), so the extent's
      // offset within the frame is part of the bounds; both points
      // are mapped through scaleX so flips and scales stay true.
      const lines = textRenderLines(n);
      const glyphW = lines.reduce(
        (m, line) => Math.max(m, measureTextLineWidth(line, n)),
        0,
      );
      const alignDx =
        n.align === "center"
          ? (n.width - glyphW) / 2
          : n.align === "right"
            ? n.width - glyphW
            : 0;
      const xa = n.x + alignDx * n.scaleX;
      const xb = n.x + (alignDx + glyphW) * n.scaleX;
      // Height = the canvas's own rendered height: TextNodeView
      // (canvas-editor) renders Konva Text with
      // lineHeight = node.lineHeight ?? 1.15, and Konva's text box
      // is fontSize × lineHeight per RENDERED line — the line count
      // now comes from the same wrap measurement as the width. (The
      // previous fixed 1.3 factor overstated single-line text
      // height, so text the canvas measured as fitting the print
      // area failed this bounds check — Publish wizard CP2a.)
      const sy = span(
        n.y,
        n.fontSize * (n.lineHeight ?? 1.15) * lines.length,
        n.scaleY,
      );
      return {
        x: Math.min(xa, xb),
        y: sy.start,
        w: Math.abs(xb - xa),
        h: sy.size,
      };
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
