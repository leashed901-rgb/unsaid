/**
 * Fabric Design Studio — design-layer node model
 *
 * A single discriminated union describing every kind of node that can
 * live on the design layer of the Konva stage. State is kept as plain
 * JSON so it can be serialised to localStorage, restored, and pushed
 * onto the undo/redo history stack.
 */

export type DesignNodeKind = "text" | "rect" | "circle" | "image" | "line" | "arrow" | "group";

export interface BaseNode {
  id: string;
  kind: DesignNodeKind;
  name: string;
  x: number;
  y: number;
  rotation: number;
  opacity: number;
  scaleX: number;
  scaleY: number;
  /** Locked nodes ignore hit/drag/transform in the canvas editor. */
  locked?: boolean;
}

export interface TextNode extends BaseNode {
  kind: "text";
  text: string;
  fontSize: number;
  fontFamily: string;
  fontStyle: string;
  fill: string;
  align: "left" | "center" | "right";
  width: number;
  /** Curved text: arc radius + per-letter spacing (undefined = straight). */
  curve?: { radius: number; spacingDeg: number };
  lineHeight?: number;
  letterSpacing?: number;
}

export interface RectNode extends BaseNode {
  kind: "rect";
  width: number;
  height: number;
  fill: string;
  stroke: string;
  strokeWidth: number;
  cornerRadius: number;
}

export interface CircleNode extends BaseNode {
  kind: "circle";
  radius: number;
  fill: string;
  stroke: string;
  strokeWidth: number;
}

export interface ImageNode extends BaseNode {
  kind: "image";
  width: number;
  height: number;
  src: string;
  /** Clip the image into a shape (composited via a cached group). */
  mask?: ImageMask;
  /** Source-pixel window drawn into the node box (Konva crop). */
  crop?: { x: number; y: number; width: number; height: number };
  /** Konva filter chain values (Brighten / Contrast / HSL). */
  filters?: { brightness: number; contrast: number; saturation: number };
  /** Chroma-key removal: pixels within tolerance of color go transparent. */
  chromaKey?: { color: string; tolerance: number };
  /** Intrinsic bitmap size, reported once by the canvas (DPI auditor). */
  naturalWidth?: number;
  naturalHeight?: number;
  /** Blend op on the canvas (only "multiply" is special-cased today). */
  blend?: string;
}

export type MaskShape = "circle" | "rect" | "heart" | "star" | "text";

export interface ImageMask {
  shape: MaskShape;
  cornerRadius?: number;
  /** For shape: "text" — the clip is the text itself. */
  text?: string;
  fontFamily?: string;
}

export interface LineNode extends BaseNode {
  kind: "line";
  /** Flat [x1,y1,x2,y2,…] polyline, local to the node anchor. */
  points: number[];
  stroke: string;
  strokeWidth: number;
  /** Konva tension for smoothed freehand strokes (0 = straight). */
  tension?: number;
}

export interface ArrowNode extends BaseNode {
  kind: "arrow";
  points: number[];
  stroke: string;
  strokeWidth: number;
  pointerLength?: number;
  pointerWidth?: number;
}

export interface GroupNode extends BaseNode {
  kind: "group";
  children: DesignNode[];
}

export type DesignNode = TextNode | RectNode | CircleNode | ImageNode | LineNode | ArrowNode | GroupNode;

/** Canvas-side dimensions of the design stage (matches STAGE_WIDTH). */
export const DESIGN_STAGE_W = 420;
export const DESIGN_STAGE_H = 500;

export const FONT_FAMILY_OPTIONS = [
  "Space Grotesk",
  "DM Sans",
  "Manrope",
  "Arial",
  "Georgia",
  "Courier New",
] as const;

/** Quick text colors offered in the inspector. */
export const TEXT_COLOR_SWATCHES = [
  "#202126",
  "#7258e8",
  "#e45173",
  "#22a06b",
  "#c45b3c",
  "#315dba",
  "#ffffff",
  "#9aa0ad",
];

let _idCounter = 0;
export function nextId(prefix = "n"): string {
  _idCounter += 1;
  return `${prefix}_${Date.now().toString(36)}_${_idCounter}`;
}

export function defaultTextNode(overrides: Partial<TextNode> = {}): TextNode {
  return {
    id: nextId("text"),
    kind: "text",
    name: "Text",
    x: 155,
    y: 225,
    text: "YOUR TEXT",
    fontSize: 28,
    fontFamily: "Space Grotesk",
    fontStyle: "bold",
    fill: "#202126",
    align: "center",
    width: 180,
    rotation: 0,
    opacity: 1,
    scaleX: 1,
    scaleY: 1,
    ...overrides,
  };
}

export function defaultRectNode(overrides: Partial<RectNode> = {}): RectNode {
  return {
    id: nextId("rect"),
    kind: "rect",
    name: "Rectangle",
    x: 150,
    y: 200,
    width: 120,
    height: 80,
    fill: "#7258e8",
    stroke: "#ffffff",
    strokeWidth: 0,
    cornerRadius: 12,
    rotation: 0,
    opacity: 1,
    scaleX: 1,
    scaleY: 1,
    ...overrides,
  };
}

export function defaultCircleNode(overrides: Partial<CircleNode> = {}): CircleNode {
  return {
    id: nextId("circle"),
    kind: "circle",
    name: "Circle",
    x: 210,
    y: 250,
    radius: 55,
    fill: "#7258e8",
    stroke: "#ffffff",
    strokeWidth: 2,
    rotation: 0,
    opacity: 1,
    scaleX: 1,
    scaleY: 1,
    ...overrides,
  };
}

export function defaultImageNode(src: string, overrides: Partial<ImageNode> = {}): ImageNode {
  return {
    id: nextId("img"),
    kind: "image",
    name: "Image",
    x: 125,
    y: 165,
    width: 170,
    height: 170,
    src,
    rotation: 0,
    opacity: 1,
    scaleX: 1,
    scaleY: 1,
    ...overrides,
  };
}

/** Per-side project snapshot saved to localStorage. */
export interface StudioProject {
  app: "Fabric Design Studio";
  version: 1;
  productName: string;
  product: string;
  garmentColor: string;
  currentSide: "Front" | "Back";
  sides: { Front: DesignNode[]; Back: DesignNode[] };
  updatedAt: string;
}

/* Loaded Google Font families — the canvas rasterizer needs the real
   font before text nodes measure and draw correctly. */
const loadedFonts = new Set<string>();

/**
 * Load a Google Font family into the document (no-op once loaded, and
 * outside the browser). Failures are swallowed — the text falls back
 * to its family stack.
 */
export async function loadGoogleFont(family: string): Promise<void> {
  if (typeof document === "undefined" || loadedFonts.has(family)) return;
  loadedFonts.add(family);
  try {
    await document.fonts.load(`16px "${family}"`);
  } catch {
    // Font stays on its fallback stack.
  }
}
