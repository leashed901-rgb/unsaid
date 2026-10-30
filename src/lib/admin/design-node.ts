/**
 * Fabric Design Studio — design-layer node model
 *
 * A single discriminated union describing every kind of node that can
 * live on the design layer of the Konva stage. State is kept as plain
 * JSON so it can be serialised to localStorage, restored, and pushed
 * onto the undo/redo history stack.
 */

export type DesignNodeKind = "text" | "rect" | "circle" | "image";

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
  /** Optional typography extensions (Konva spec additions). */
  letterSpacing?: number;
  lineHeight?: number;
  /** Curved lettering: letters are placed on an arc when set. */
  curve?: { radius: number; spacingDeg: number } | null;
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

export interface ImageFilters {
  brightness: number; // -1..1 (Konva Brighten)
  contrast: number; // -100..100 (Konva Contrast)
  saturation: number; // 0..2 (Konva HSL)
}

export interface ImageNode extends BaseNode {
  kind: "image";
  width: number;
  height: number;
  src: string;
  /** Intrinsic pixel size of the source asset — drives the DPI auditor. */
  naturalWidth?: number;
  naturalHeight?: number;
  /** Konva filter engine values (unset = no filters applied). */
  filters?: ImageFilters;
  /** Mockup realism: multiply weaves the fabric texture into the art. */
  blend?: "multiply" | "normal";
}

export type DesignNode = TextNode | RectNode | CircleNode | ImageNode;

/** Canvas-side dimensions of the design stage (matches STAGE_WIDTH). */
export const DESIGN_STAGE_W = 420;
export const DESIGN_STAGE_H = 500;

export const FONT_FAMILY_OPTIONS = [
  "Space Grotesk",
  "DM Sans",
  "Manrope",
  "Anton",
  "Archivo Black",
  "Bebas Neue",
  "Lobster",
  "Montserrat",
  "Oswald",
  "Pacifico",
  "Playfair Display",
  "Poppins",
  "Arial",
  "Georgia",
  "Courier New",
] as const;

/** Families served locally/system — everything else loads from Google Fonts. */
const LOCAL_FONTS = new Set(["Arial", "Georgia", "Courier New"]);
const fontLinkLoaded = new Set<string>();

/**
 * Load a Google Font on the fly and WAIT until the browser has it
 * parsed (FontFace set), so Konva text renders — and exports — in the
 * real typeface instead of falling back mid-snapshot.
 */
export async function loadGoogleFont(family: string): Promise<boolean> {
  if (LOCAL_FONTS.has(family)) return true;
  try {
    if (!fontLinkLoaded.has(family)) {
      const link = document.createElement("link");
      link.rel = "stylesheet";
      link.href = `https://fonts.googleapis.com/css2?family=${family.replace(/\s+/g, "+")}:wght@400;700&display=swap`;
      document.head.appendChild(link);
      fontLinkLoaded.add(family);
    }
    await document.fonts.load(`16px "${family}"`);
    await document.fonts.load(`700 16px "${family}"`);
    return true;
  } catch {
    return false;
  }
}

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
