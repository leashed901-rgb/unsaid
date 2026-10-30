"use client";

/**
 * Fabric Design Studio — react-konva canvas editor
 *
 * The Konva Stage below has THREE distinct Layers, per the studio spec:
 *   1. Background layer (bgLayer)  — product silhouette. Excluded on export.
 *   2. Guide layer (guideLayer)    — print-area dashed rect + label.
 *                                     Non-interactive, excluded on export.
 *   3. Design layer (designLayer)  — user content (Text / Rect / Circle /
 *                                     Image). The ONLY layer exported.
 *
 * The Transformer lives on the design layer and attaches to whichever node
 * is currently selected by id. Empty-stage clicks deselect.
 *
 * Export (`exportPNG`) hides the bg and guide layers, detaches the
 * Transformer, calls `stage.toDataURL({ pixelRatio: 3 })`, then restores
 * visibility. Only the design-layer content is captured.
 *
 * All silhouette coordinates are copied verbatim from `drawProduct()` in
 * `/public/fabric-admin.html` — see `src/lib/admin/product-templates.ts`.
 */

/* The inline text editor overlay measures the Konva stage's container via
 * getBoundingClientRect inside a useEffect and stores the result in React
 * state. This is a legitimate "sync React state with measured DOM" effect
 * (the lint rule's stated exception), so we disable the heuristic rule for
 * the whole file rather than littering disable comments. */
/* eslint-disable react-hooks/set-state-in-effect */

import React, {
  forwardRef,
  useCallback,
  useEffect,
  useImperativeHandle,
  useRef,
  useState,
} from "react";
import Konva from "konva";
import {
  Stage,
  Layer,
  Rect,
  Text,
  Line,
  Arrow,
  Arc,
  Circle,
  Image as KonvaImage,
  Transformer,
  Group,
  Path,
} from "react-konva";
import useImage from "use-image";
import {
  type CircleNode,
  type DesignNode,
  type GroupNode,
  type ImageMask,
  type ImageNode,
  type ArrowNode,
  type LineNode,
  type RectNode,
  type TextNode,
} from "@/lib/admin/design-node";
import {
  CUP_BODY,
  CUP_HANDLE,
  CUP_RIM,
  HOOD_POINTS,
  HOOD_POCKET_L,
  HOOD_POCKET_R,
  MUG_BODY,
  MUG_HANDLE,
  POSTER_BODY,
  PRINT_AREA_LABEL,
  type ProductType,
  SHIRT_BODY_POINTS,
  SHIRT_COLLAR_LINE_POINTS,
  SHIRT_COLLAR_POINTS,
  SHIRT_HEM_POINTS,
  STAGE_HEIGHT,
  STAGE_WIDTH,
  TOTE_BODY,
  TOTE_HANDLE,
  TUMBLER_BODY_POINTS,
  TUMBLER_LID,
  getProductTemplate,
} from "@/lib/admin/product-templates";
import type { ResolvedTemplate } from "@/lib/fabric/templates";

export interface CanvasEditorHandle {
  /** Reset the view-only pan/zoom transform (wheel/space-drag) to 1:1. */
  resetView: () => void;
  /**
   * Capture a rectangular region of the canvas (design coordinates) —
   * used by the sketch boards, book pages and the PDF annotator,
   * whose "product" is a plain sheet of paper rather than a garment.
   * With includeBackground, the background layer (the white sheet)
   * is composited under the design layer.
   */
  exportRegionPng: (
    rect: { x: number; y: number; width: number; height: number },
    pixelRatio?: number,
    opts?: { includeBackground?: boolean },
  ) => Promise<string | null>;
  /** Hide bg + guide layers, capture the design layer at 3x, restore. */
  exportPNG: (pixelRatio?: number) => string | null;
  /** Capture silhouette + design (guides hidden) as a product mockup. */
  exportMockup: (pixelRatio?: number, mimeType?: string) => string | null;
  /**
   * Rule B production file: export ONLY the design layer, cropped to
   * the print-zone (trim) rect, at the exact supplier pixel grid
   * (spec.widthPx x spec.heightPx — physical inches x DPI), computed
   * from the zone footprint so window size / zoom never change the
   * output dimensions. Null when no supplier template is resolved.
   */
  exportPrintFile: () => string | null;
  /** Current stage zoom scale (used by the parent for the % display). */
  getZoom: () => number;
}

export interface CanvasEditorProps {
  productType: ProductType;
  garmentColor: string;
  nodes: DesignNode[];
  selectedId: string | null;
  zoom: number;
  side: "Front" | "Back";
  /**
   * Resolved supplier template (from /api/admin/studio/catalog/[id]).
   * When present, the guide layer draws the REAL zones — bleed, trim,
   * safe — and the bg layer shows the supplier's own product photo.
   */
  templateMeta?: ResolvedTemplate | null;
  /** Stage mouse down on empty area OR a node → set selection (null = clear). */
  onSelect: (id: string | null) => void;
  /** Live update while dragging / transforming (no history snapshot). */
  onChange: (id: string, patch: Partial<DesignNode>) => void;
  /** Commit a history snapshot (called on dragend / transformend). */
  onCommit: () => void;
  /** Notify parent that a text node entered inline-edit mode. */
  onTextEditMode: (id: string | null) => void;
  /**
   * Active canvas tool. "draw" turns stage presses into freehand
   * strokes (Konva.Line) committed through onDrawComplete; "erase"
   * turns them into eraser passes committed through onEraseComplete.
   * Nodes are not draggable while a non-select tool is active.
   */
  tool?: "select" | "draw" | "erase" | "line" | "arrow";
  /** Stroke style for the draw tool. */
  drawStroke?: { stroke: string; strokeWidth: number };
  /** A finished freehand stroke, in design-layer coordinates. */
  onDrawComplete?: (node: LineNode | ArrowNode) => void;
  /** Eraser brush radius in design units (default 14). */
  eraseRadius?: number;
  /** A finished eraser pass: the swept path + radius, design coords. */
  onEraseComplete?: (path: { x: number; y: number }[], radius: number) => void;
  /**
   * Blank-page mode: instead of a product silhouette + print zones,
   * the canvas shows a plain sheet of paper at this rect (sketch
   * boards, book pages, PDF annotation). Snapping treats the sheet's
   * edges/centre as guides. Null/absent = the product canvas.
   */
  blankPage?: {
    x: number;
    y: number;
    width: number;
    height: number;
    label: string;
  } | null;
  /** Parent → child signal that text editing should exit (e.g. user pressed Escape elsewhere). */
  textEditId: string | null;
}

/* ------------------------------------------------------------------ */
/* Product silhouette — faithful copy of drawProduct() in the HTML     */
/* prototype. Each silhouette is a pure function of (template, color). */
/* ------------------------------------------------------------------ */

interface SilhouetteProps {
  productType: ProductType;
  color: string;
}

function ProductSilhouette({ productType, color }: SilhouetteProps) {
  const template = getProductTemplate(productType);
  const scale = template.scale;
  const silhouette = template.silhouette;
  const stroke = "#dedee5";
  const stitch = "#e3e3e8";
  const shadow = {
    shadowColor: "#000000",
    shadowBlur: 13,
    shadowOpacity: 0.06,
    shadowOffsetY: 5,
  };

  // The whole silhouette group is wrapped in a Group with scale={template.scale}
  // so the Crewneck Sweatshirt's 1.03 multiplier applies uniformly. We pass
  // `scaleX`/`scaleY` on each line/rect instead of a <Group> wrapper to keep
  // the silhouette geometry independent of Konva.Group transforms (which would
  // also re-scale the print-area guide if it lived on this layer).

  if (silhouette === "mug") {
    return (
      <>
        <Rect
          x={MUG_BODY.x}
          y={MUG_BODY.y}
          width={MUG_BODY.width}
          height={MUG_BODY.height}
          fill={color}
          cornerRadius={MUG_BODY.cornerRadius}
          stroke="#e2e2e8"
          strokeWidth={2}
          {...shadow}
        />
        <Arc
          x={MUG_HANDLE.x}
          y={MUG_HANDLE.y}
          innerRadius={MUG_HANDLE.innerRadius}
          outerRadius={MUG_HANDLE.outerRadius}
          angle={MUG_HANDLE.angle}
          rotation={MUG_HANDLE.rotation}
          fill={color}
          stroke="#e2e2e8"
          strokeWidth={2}
        />
      </>
    );
  }

  if (silhouette === "tumbler") {
    return (
      <>
        <Rect
          x={TUMBLER_LID.x}
          y={TUMBLER_LID.y}
          width={TUMBLER_LID.width}
          height={TUMBLER_LID.height}
          fill={color}
          cornerRadius={TUMBLER_LID.cornerRadius}
          stroke="#e2e2e8"
          strokeWidth={2}
        />
        <Line
          points={TUMBLER_BODY_POINTS}
          closed
          fill={color}
          stroke="#e2e2e8"
          strokeWidth={2}
          lineJoin="round"
          {...shadow}
        />
      </>
    );
  }

  if (silhouette === "cup") {
    return (
      <>
        <Arc
          x={CUP_HANDLE.x}
          y={CUP_HANDLE.y}
          innerRadius={CUP_HANDLE.innerRadius}
          outerRadius={CUP_HANDLE.outerRadius}
          angle={CUP_HANDLE.angle}
          rotation={CUP_HANDLE.rotation}
          fill={color}
          stroke="#e2e2e8"
          strokeWidth={2}
        />
        <Rect
          x={CUP_BODY.x}
          y={CUP_BODY.y}
          width={CUP_BODY.width}
          height={CUP_BODY.height}
          fill={color}
          cornerRadius={CUP_BODY.cornerRadius}
          stroke="#e2e2e8"
          strokeWidth={2}
          {...shadow}
        />
        <Rect
          x={CUP_RIM.x}
          y={CUP_RIM.y}
          width={CUP_RIM.width}
          height={CUP_RIM.height}
          fill="#d9d9de"
          cornerRadius={CUP_RIM.cornerRadius}
        />
      </>
    );
  }

  if (silhouette === "tote") {
    return (
      <>
        <Arc
          x={TOTE_HANDLE.x}
          y={TOTE_HANDLE.y}
          innerRadius={TOTE_HANDLE.innerRadius}
          outerRadius={TOTE_HANDLE.outerRadius}
          angle={TOTE_HANDLE.angle}
          rotation={TOTE_HANDLE.rotation}
          stroke="#d8d8de"
          strokeWidth={13}
        />
        <Rect
          x={TOTE_BODY.x}
          y={TOTE_BODY.y}
          width={TOTE_BODY.width}
          height={TOTE_BODY.height}
          fill={color}
          stroke="#dedee4"
          strokeWidth={2}
          cornerRadius={TOTE_BODY.cornerRadius}
          {...shadow}
        />
      </>
    );
  }

  if (silhouette === "poster") {
    return (
      <Rect
        x={POSTER_BODY.x}
        y={POSTER_BODY.y}
        width={POSTER_BODY.width}
        height={POSTER_BODY.height}
        fill={color}
        stroke="#e2e2e8"
        strokeWidth={2}
        shadowColor="#000000"
        shadowBlur={15}
        shadowOpacity={0.1}
        shadowOffsetY={6}
      />
    );
  }

  // shirt or hoodie (silhouette === "shirt" || silhouette === "hoodie")
  const isHoodie = silhouette === "hoodie";
  return (
    <>
      {/* Main body outline */}
      <Line
        points={SHIRT_BODY_POINTS}
        closed
        fill={color}
        stroke={stroke}
        strokeWidth={2}
        lineJoin="round"
        scaleX={scale}
        scaleY={scale}
        {...shadow}
      />
      {/* Collar outer rim */}
      <Line
        points={SHIRT_COLLAR_POINTS}
        closed
        fill={color}
        stroke={stroke}
        strokeWidth={2}
        lineJoin="round"
        scaleX={scale}
        scaleY={scale}
      />
      {/* Collar inner stitch line */}
      <Line
        points={SHIRT_COLLAR_LINE_POINTS}
        stroke={stitch}
        strokeWidth={2}
        lineJoin="round"
        scaleX={scale}
        scaleY={scale}
      />
      {/* Hoodie-only extras */}
      {isHoodie && (
        <>
          <Line
            points={HOOD_POINTS}
            closed
            fill={color}
            stroke={stroke}
            strokeWidth={2}
            lineJoin="round"
            scaleX={scale}
            scaleY={scale}
          />
          <Line
            points={HOOD_POCKET_L}
            stroke="#d9d9e0"
            strokeWidth={2}
            scaleX={scale}
            scaleY={scale}
          />
          <Line
            points={HOOD_POCKET_R}
            stroke="#d9d9e0"
            strokeWidth={2}
            scaleX={scale}
            scaleY={scale}
          />
        </>
      )}
      {/* Bottom hem stitch */}
      <Line
        points={SHIRT_HEM_POINTS}
        stroke={stitch}
        strokeWidth={2}
        scaleX={scale}
        scaleY={scale}
      />
    </>
  );
}

/* ------------------------------------------------------------------ */
/* Print-area guide — drawn on the (non-interactive) guide layer.      */
/* ------------------------------------------------------------------ */

function PrintAreaGuide({
  productType,
  templateMeta,
}: {
  productType: ProductType;
  templateMeta?: ResolvedTemplate | null;
}) {
  const template = getProductTemplate(productType);
  const area = template.printArea;

  // With a resolved supplier template, draw the three real zones:
  // bleed (outermost), trim (the print area), safe (innermost).
  if (templateMeta) {
    const { bleed, trim, safe } = templateMeta.stage;
    return (
      <>
        <Rect
          x={bleed.x}
          y={bleed.y}
          width={bleed.width}
          height={bleed.height}
          stroke="#e88a8a"
          strokeWidth={1}
          dash={[3, 4]}
          cornerRadius={3}
        />
        <Rect
          x={trim.x}
          y={trim.y}
          width={trim.width}
          height={trim.height}
          fill="rgba(114,88,232,0.035)"
          stroke="#bfb5ff"
          strokeWidth={1}
          dash={[5, 5]}
          cornerRadius={3}
        />
        <Rect
          x={safe.x}
          y={safe.y}
          width={safe.width}
          height={safe.height}
          stroke="#9fc7a8"
          strokeWidth={1}
          dash={[2, 4]}
          cornerRadius={3}
        />
        <Text
          x={trim.x}
          y={trim.y + trim.height + 6}
          width={trim.width}
          text={`PRINT AREA · ${templateMeta.spec.widthPx}×${templateMeta.spec.heightPx}px @${templateMeta.spec.dpi} DPI`}
          align="center"
          fontSize={8}
          fontFamily="DM Sans"
          fill="#b0a5ee"
          letterSpacing={1}
        />
      </>
    );
  }

  return (
    <>
      <Rect
        x={area.x}
        y={area.y}
        width={area.width}
        height={area.height}
        fill="rgba(114,88,232,0.035)"
        stroke="#bfb5ff"
        strokeWidth={1}
        dash={[5, 5]}
        cornerRadius={3}
      />
      <Text
        x={PRINT_AREA_LABEL.x}
        y={PRINT_AREA_LABEL.y}
        width={PRINT_AREA_LABEL.width}
        text={PRINT_AREA_LABEL.text}
        align="center"
        fontSize={PRINT_AREA_LABEL.fontSize}
        fontFamily="DM Sans"
        fill="#b0a5ee"
        letterSpacing={1}
      />
    </>
  );
}

/* Supplier product photo as the mockup layer (contain-fit in stage). */
function MockupPhoto({ url }: { url: string }) {
  const [img] = useImage(url, "anonymous");
  if (!img) return null;
  const maxW = STAGE_WIDTH - 24;
  const maxH = STAGE_HEIGHT - 24;
  const scale = Math.min(maxW / img.width, maxH / img.height, 1);
  const w = img.width * scale;
  const h = img.height * scale;
  return (
    <KonvaImage
      image={img}
      x={(STAGE_WIDTH - w) / 2}
      y={(STAGE_HEIGHT - h) / 2}
      width={w}
      height={h}
    />
  );
}

/* ------------------------------------------------------------------ */
/* Design-layer node renderer — one component per kind.                 */
/* ------------------------------------------------------------------ */

interface NodeRendererProps {
  node: DesignNode;
  isSelected: boolean;
  isEditing: boolean;
  onSelect: (id: string) => void;
  onChange: (id: string, patch: Partial<DesignNode>) => void;
  onCommit: () => void;
  onStartEdit: (id: string) => void;
  registerRef: (id: string, node: Konva.Node | null) => void;
  /** Draw tool active — nothing drags. */
  drawing?: boolean;
  /** Inside a group — rendered but not individually interactive. */
  nested?: boolean;
}

function useCommonNodeProps(node: DesignNode, opts?: { drawing?: boolean; nested?: boolean }) {
  return {
    x: node.x,
    y: node.y,
    rotation: node.rotation,
    opacity: node.opacity,
    scaleX: node.scaleX,
    scaleY: node.scaleY,
    // Locked layers render + export but never drag or transform.
    draggable: !node.locked && !opts?.drawing && !opts?.nested,
    listening: !opts?.nested,
    name: node.name,
    id: node.id,
  };
}

type DragEndEvt = Konva.KonvaEventObject<DragEvent>;
type TransformEndEvt = Konva.KonvaEventObject<Event>;
type MouseEvt = Konva.KonvaEventObject<MouseEvent>;
type TouchEvt = Konva.KonvaEventObject<TouchEvent>;

function TextNodeView({
  node,
  isEditing,
  onSelect,
  onChange,
  onCommit,
  onStartEdit,
  registerRef,
  drawing,
  nested,
}: NodeRendererProps & { node: TextNode }) {
  const ref = useRef<Konva.Text>(null);
  const groupRef = useRef<Konva.Group>(null);
  useEffect(() => {
    registerRef(node.id, node.curve ? groupRef.current : ref.current);
    return () => registerRef(node.id, null);
  }, [node.id, registerRef, node.curve]);

  // Curved lettering: per-letter Text nodes placed on an arc inside a
  // Group (Konva has no native text-on-path). The group carries the
  // node's transform; letters are resolution-independent vectors.
  if (node.curve) {
    const { radius, spacingDeg } = node.curve;
    const chars = (isEditing ? "" : node.text).split("");
    const startAngle = -((chars.length - 1) * spacingDeg) / 2;
    return (
      <Group
        ref={groupRef}
        {...useCommonNodeProps(node, { drawing, nested })}
        onClick={(e: MouseEvt) => { e.cancelBubble = true; onSelect(node.id); }}
        onTap={(e: TouchEvt) => { e.cancelBubble = true; onSelect(node.id); }}
        onDblClick={() => onStartEdit(node.id)}
        onDblTap={() => onStartEdit(node.id)}
        onDragEnd={(e: DragEndEvt) => {
          onChange(node.id, { x: e.target.x(), y: e.target.y() });
          onCommit();
        }}
        onTransformEnd={(e: TransformEndEvt) => {
          const t = e.target as unknown as Konva.Group;
          onChange(node.id, {
            x: t.x(), y: t.y(),
            scaleX: t.scaleX(), scaleY: t.scaleY(),
            rotation: t.rotation(),
          });
          onCommit();
        }}
      >
        {chars.map((ch, i) => {
          const angle = startAngle + i * spacingDeg;
          const rad = (angle * Math.PI) / 180;
          return (
            <Text
              key={i}
              x={radius * Math.sin(rad)}
              y={-radius * Math.cos(rad)}
              text={ch}
              fontSize={node.fontSize}
              fontFamily={node.fontFamily}
              fontStyle={node.fontStyle}
              fill={node.fill}
              rotation={angle}
              offsetX={node.fontSize / 4}
              listening={false}
            />
          );
        })}
      </Group>
    );
  }

  return (
    <Text
      ref={ref}
      {...useCommonNodeProps(node, { drawing, nested })}
      text={isEditing ? "" : node.text}
      fontSize={node.fontSize}
      fontFamily={node.fontFamily}
      fontStyle={node.fontStyle}
      fill={node.fill}
      align={node.align}
      width={node.width}
      wrap="word"
      lineHeight={node.lineHeight ?? 1.15}
      letterSpacing={node.letterSpacing ?? 0}
      onClick={(e: MouseEvt) => {
        e.cancelBubble = true;
        onSelect(node.id);
      }}
      onTap={(e: TouchEvt) => {
        e.cancelBubble = true;
        onSelect(node.id);
      }}
      onDblClick={() => onStartEdit(node.id)}
      onDblTap={() => onStartEdit(node.id)}
      onDragEnd={(e: DragEndEvt) => {
        onChange(node.id, { x: e.target.x(), y: e.target.y() });
        onCommit();
      }}
      onTransformEnd={(e: TransformEndEvt) => {
        const t = e.target as Konva.Text;
        const sx = t.scaleX();
        const sy = t.scaleY();
        // For text we bake the scale's MAGNITUDE into fontSize for
        // crisp editing — but the SIGN stays on scaleX/scaleY, because
        // the sign is exactly how a flip is stored; resetting it to 1
        // would silently un-flip the layer.
        onChange(node.id, {
          scaleX: sx < 0 ? -1 : 1,
          scaleY: sy < 0 ? -1 : 1,
          fontSize: Math.max(6, Math.round(node.fontSize * Math.abs(sx))),
        });
        onCommit();
      }}
    />
  );
}

function RectNodeView({
  node,
  onSelect,
  onChange,
  onCommit,
  registerRef,
  drawing,
  nested,
}: NodeRendererProps & { node: RectNode }) {
  const ref = useRef<Konva.Rect>(null);
  useEffect(() => {
    registerRef(node.id, ref.current);
    return () => registerRef(node.id, null);
  }, [node.id, registerRef]);

  return (
    <Rect
      ref={ref}
      {...useCommonNodeProps(node, { drawing, nested })}
      width={node.width}
      height={node.height}
      fill={node.fill}
      stroke={node.stroke}
      strokeWidth={node.strokeWidth}
      cornerRadius={node.cornerRadius}
      onClick={(e: MouseEvt) => {
        e.cancelBubble = true;
        onSelect(node.id);
      }}
      onTap={(e: TouchEvt) => {
        e.cancelBubble = true;
        onSelect(node.id);
      }}
      onDragEnd={(e: DragEndEvt) => {
        onChange(node.id, { x: e.target.x(), y: e.target.y() });
        onCommit();
      }}
      onTransformEnd={(e: TransformEndEvt) => {
        const t = e.target as Konva.Rect;
        onChange(node.id, {
          x: t.x(),
          y: t.y(),
          scaleX: t.scaleX(),
          scaleY: t.scaleY(),
          rotation: t.rotation(),
        });
        onCommit();
      }}
    />
  );
}

function CircleNodeView({
  node,
  onSelect,
  onChange,
  onCommit,
  registerRef,
  drawing,
  nested,
}: NodeRendererProps & { node: CircleNode }) {
  const ref = useRef<Konva.Circle>(null);
  useEffect(() => {
    registerRef(node.id, ref.current);
    return () => registerRef(node.id, null);
  }, [node.id, registerRef]);

  return (
    <Circle
      ref={ref}
      {...useCommonNodeProps(node, { drawing, nested })}
      radius={node.radius}
      fill={node.fill}
      stroke={node.stroke}
      strokeWidth={node.strokeWidth}
      onClick={(e: MouseEvt) => {
        e.cancelBubble = true;
        onSelect(node.id);
      }}
      onTap={(e: TouchEvt) => {
        e.cancelBubble = true;
        onSelect(node.id);
      }}
      onDragEnd={(e: DragEndEvt) => {
        onChange(node.id, { x: e.target.x(), y: e.target.y() });
        onCommit();
      }}
      onTransformEnd={(e: TransformEndEvt) => {
        const t = e.target as Konva.Circle;
        onChange(node.id, {
          x: t.x(),
          y: t.y(),
          scaleX: t.scaleX(),
          scaleY: t.scaleY(),
          rotation: t.rotation(),
        });
        onCommit();
      }}
    />
  );
}

function LineNodeView({
  node,
  onSelect,
  onChange,
  onCommit,
  registerRef,
  drawing,
  nested,
}: NodeRendererProps & { node: LineNode }) {
  const ref = useRef<Konva.Line>(null);
  useEffect(() => {
    if (nested) return;
    registerRef(node.id, ref.current);
    return () => registerRef(node.id, null);
  }, [node.id, registerRef, nested]);
  return (
    <Line
      ref={ref}
      {...useCommonNodeProps(node, { drawing, nested })}
      points={node.points}
      stroke={node.stroke}
      strokeWidth={node.strokeWidth}
      tension={node.tension ?? 0}
      lineCap="round"
      lineJoin="round"
      hitStrokeWidth={Math.max(12, node.strokeWidth + 8)}
      onClick={(e: MouseEvt) => { e.cancelBubble = true; onSelect(node.id); }}
      onTap={(e: TouchEvt) => { e.cancelBubble = true; onSelect(node.id); }}
      onDragEnd={(e: DragEndEvt) => {
        onChange(node.id, { x: e.target.x(), y: e.target.y() });
        onCommit();
      }}
      onTransformEnd={(e: TransformEndEvt) => {
        const t = e.target;
        onChange(node.id, {
          x: t.x(), y: t.y(),
          scaleX: t.scaleX(), scaleY: t.scaleY(),
          rotation: t.rotation(),
        });
        onCommit();
      }}
    />
  );
}

function ArrowNodeView({
  node,
  onSelect,
  onChange,
  onCommit,
  registerRef,
  drawing,
  nested,
}: NodeRendererProps & { node: ArrowNode }) {
  const ref = useRef<Konva.Line>(null);
  useEffect(() => {
    if (nested) return;
    registerRef(node.id, ref.current);
    return () => registerRef(node.id, null);
  }, [node.id, registerRef, nested]);
  return (
    <Arrow
      ref={ref as never}
      {...useCommonNodeProps(node, { drawing, nested })}
      points={node.points}
      stroke={node.stroke}
      fill={node.stroke}
      strokeWidth={node.strokeWidth}
      pointerLength={node.pointerLength ?? 16}
      pointerWidth={node.pointerWidth ?? 13}
      lineCap="round"
      lineJoin="round"
      hitStrokeWidth={Math.max(12, node.strokeWidth + 8)}
      onClick={(e: MouseEvt) => { e.cancelBubble = true; onSelect(node.id); }}
      onTap={(e: TouchEvt) => { e.cancelBubble = true; onSelect(node.id); }}
      onDragEnd={(e: DragEndEvt) => {
        onChange(node.id, { x: e.target.x(), y: e.target.y() });
        onCommit();
      }}
      onTransformEnd={(e: TransformEndEvt) => {
        const t = e.target;
        onChange(node.id, {
          x: t.x(), y: t.y(),
          scaleX: t.scaleX(), scaleY: t.scaleY(),
          rotation: t.rotation(),
        });
        onCommit();
      }}
    />
  );
}

function GroupNodeView(props: NodeRendererProps & { node: GroupNode }) {
  const { node, registerRef, nested } = props;
  const ref = useRef<Konva.Group>(null);
  useEffect(() => {
    if (nested) return;
    registerRef(node.id, ref.current);
    return () => registerRef(node.id, null);
  }, [node.id, registerRef, nested]);
  const childProps: NodeRendererProps = {
    ...props,
    isSelected: false,
    isEditing: false,
    nested: true,
  };
  return (
    <Group
      ref={ref}
      {...useCommonNodeProps(node, { drawing: props.drawing, nested })}
      onClick={(e: MouseEvt) => { e.cancelBubble = true; props.onSelect(node.id); }}
      onTap={(e: TouchEvt) => { e.cancelBubble = true; props.onSelect(node.id); }}
      onDragEnd={(e: DragEndEvt) => {
        props.onChange(node.id, { x: e.target.x(), y: e.target.y() });
        props.onCommit();
      }}
      onTransformEnd={(e: TransformEndEvt) => {
        const t = e.target;
        props.onChange(node.id, {
          x: t.x(), y: t.y(),
          scaleX: t.scaleX(), scaleY: t.scaleY(),
          rotation: t.rotation(),
        });
        props.onCommit();
      }}
    >
      {node.children.map((child) => {
        switch (child.kind) {
          case "text":
            return <TextNodeView key={child.id} {...childProps} node={child} />;
          case "rect":
            return <RectNodeView key={child.id} {...childProps} node={child} />;
          case "circle":
            return <CircleNodeView key={child.id} {...childProps} node={child} />;
          case "image":
            return <ImageNodeView key={child.id} {...childProps} node={child} />;
          case "line":
            return <LineNodeView key={child.id} {...childProps} node={child} />;
          case "arrow":
            return <ArrowNodeView key={child.id} {...childProps} node={child} />;
          case "group":
            return <GroupNodeView key={child.id} {...childProps} node={child} />;
          default:
            return null;
        }
      })}
    </Group>
  );
}

/**
 * Chroma key — a custom Konva filter in the same pipeline as the
 * built-in Brighten/Contrast/HSL: pixels within `tolerance` (0..1 of
 * the max RGB distance) of the key color go transparent, with a
 * feathered band above the threshold so edges don't alias.
 */
function makeChromaKeyFilter(color: string, tolerance: number) {
  const hex = color.replace("#", "");
  const kr = parseInt(hex.slice(0, 2), 16) || 0;
  const kg = parseInt(hex.slice(2, 4), 16) || 0;
  const kb = parseInt(hex.slice(4, 6), 16) || 0;
  const maxDist = Math.sqrt(3 * 255 * 255);
  const threshold = tolerance * maxDist;
  const feather = Math.max(1, maxDist * 0.1);
  return (imageData: ImageData) => {
    const d = imageData.data;
    for (let i = 0; i < d.length; i += 4) {
      const dr = d[i] - kr;
      const dg = d[i + 1] - kg;
      const db = d[i + 2] - kb;
      const dist = Math.sqrt(dr * dr + dg * dg + db * db);
      if (dist < threshold) {
        d[i + 3] = 0;
      } else if (dist < threshold + feather) {
        d[i + 3] = Math.min(d[i + 3], ((dist - threshold) / feather) * 255);
      }
    }
  };
}

/* Mask shapes drawn on a 100x100 grid, scaled into the image box. */
const MASK_HEART_PATH =
  "M50 88 C20 62 4 44 4 28 C4 13 16 4 28 4 C38 4 47 10 50 19 C53 10 62 4 72 4 C84 4 96 13 96 28 C96 44 80 62 50 88 Z";
const MASK_STAR_PATH =
  "M50 2 L61.8 37.1 L98.5 38.2 L69.1 60.9 L79.4 96.8 L50 75.6 L20.6 96.8 L30.9 60.9 L1.5 38.2 L38.2 37.1 Z";

/**
 * The shape a mask keeps: drawn AFTER the image inside the node's
 * cached group with destination-in compositing, so only the pixels
 * inside the shape survive. The group cache is what scopes the
 * compositing to this node alone.
 */
function MaskShape({
  mask,
  width,
  height,
}: {
  mask: ImageMask;
  width: number;
  height: number;
}) {
  const op = "destination-in" as const;
  switch (mask.shape) {
    case "circle":
      return (
        <Circle
          x={width / 2}
          y={height / 2}
          radius={Math.min(width, height) / 2}
          fill="#000"
          globalCompositeOperation={op}
          listening={false}
        />
      );
    case "rect":
      return (
        <Rect
          width={width}
          height={height}
          cornerRadius={mask.cornerRadius ?? 18}
          fill="#000"
          globalCompositeOperation={op}
          listening={false}
        />
      );
    case "heart":
      return (
        <Path
          data={MASK_HEART_PATH}
          scaleX={width / 100}
          scaleY={height / 100}
          fill="#000"
          globalCompositeOperation={op}
          listening={false}
        />
      );
    case "star":
      return (
        <Path
          data={MASK_STAR_PATH}
          scaleX={width / 100}
          scaleY={height / 100}
          fill="#000"
          globalCompositeOperation={op}
          listening={false}
        />
      );
    case "text": {
      const text = (mask.text ?? "LOVE").toUpperCase() || "LOVE";
      const fontSize = Math.min(
        height * 0.92,
        (width / Math.max(1, text.length)) * 1.7,
      );
      return (
        <Text
          text={text}
          width={width}
          height={height}
          align="center"
          verticalAlign="middle"
          fontSize={fontSize}
          fontFamily={mask.fontFamily ?? "Space Grotesk"}
          fontStyle="bold"
          fill="#000"
          globalCompositeOperation={op}
          listening={false}
        />
      );
    }
  }
}

function ImageNodeView({
  node,
  onSelect,
  onChange,
  onCommit,
  registerRef,
  drawing,
  nested,
}: NodeRendererProps & { node: ImageNode }) {
  const ref = useRef<Konva.Image>(null);
  const groupRef = useRef<Konva.Group>(null);
  const [img] = useImage(node.src, "anonymous");
  const masked = !!node.mask;
  useEffect(() => {
    // With a mask, the wrapping GROUP is the interactive/transformable
    // node; without one, the image itself is (unchanged behaviour).
    registerRef(node.id, masked ? groupRef.current : ref.current);
    return () => registerRef(node.id, null);
  }, [node.id, registerRef, masked]);

  // Report the asset's intrinsic size once — the DPI auditor needs it.
  const naturalReported = useRef(false);
  useEffect(() => {
    if (img && !node.naturalWidth && !naturalReported.current) {
      naturalReported.current = true;
      onChange(node.id, { naturalWidth: img.naturalWidth, naturalHeight: img.naturalHeight });
    }
  }, [img, node.id, node.naturalWidth, onChange]);

  // Konva filter engine: Brighten / Contrast / HSL with node caching.
  // The chroma-key filter rides the SAME pipeline — any active piece
  // caches the node and runs the chain in order.
  useEffect(() => {
    const kimg = ref.current;
    if (!kimg || !img) return;
    const chain: unknown[] = [];
    if (node.filters) {
      chain.push(Konva.Filters.Brighten, Konva.Filters.Contrast, Konva.Filters.HSL);
    }
    if (node.chromaKey) {
      chain.push(makeChromaKeyFilter(node.chromaKey.color, node.chromaKey.tolerance));
    }
    if (chain.length) {
      kimg.filters(chain as never);
      if (node.filters) {
        kimg.brightness(node.filters.brightness);
        kimg.contrast(node.filters.contrast);
        kimg.saturation(node.filters.saturation);
      }
      kimg.cache();
    } else {
      kimg.filters([]);
      kimg.clearCache();
    }
    kimg.getLayer()?.batchDraw();
  }, [img, node.filters, node.chromaKey]);

  // Mask compositing lives in the wrapping group's cache: caching is
  // what scopes the destination-in shape to this node. Re-cache
  // whenever anything that changes the pixels changes. Export paths
  // re-cache at their capture ratio so print files stay sharp.
  useEffect(() => {
    const g = groupRef.current;
    if (!g || !img || !node.mask) return;
    const raf = requestAnimationFrame(() => {
      g.clearCache();
      g.cache();
      g.getLayer()?.batchDraw();
    });
    return () => cancelAnimationFrame(raf);
  }, [img, node.mask, node.crop, node.filters, node.chromaKey, node.width, node.height]);

  const common = useCommonNodeProps(node, { drawing, nested });
  const handlers = {
    onClick: (e: MouseEvt) => {
      e.cancelBubble = true;
      onSelect(node.id);
    },
    onTap: (e: TouchEvt) => {
      e.cancelBubble = true;
      onSelect(node.id);
    },
    onDragEnd: (e: DragEndEvt) => {
      onChange(node.id, { x: e.target.x(), y: e.target.y() });
      onCommit();
    },
    onTransformEnd: (e: TransformEndEvt) => {
      const t = e.target;
      onChange(node.id, {
        x: t.x(),
        y: t.y(),
        scaleX: t.scaleX(),
        scaleY: t.scaleY(),
        rotation: t.rotation(),
      });
      onCommit();
    },
  };
  const cropProps = node.crop
    ? {
        cropX: node.crop.x,
        cropY: node.crop.y,
        cropWidth: node.crop.width,
        cropHeight: node.crop.height,
      }
    : {};
  const blendOp = node.blend === "multiply" ? "multiply" : "source-over";

  if (!node.mask) {
    return (
      <KonvaImage
        ref={ref}
        {...common}
        image={img}
        width={node.width}
        height={node.height}
        {...cropProps}
        globalCompositeOperation={blendOp}
        {...handlers}
      />
    );
  }

  return (
    <Group ref={groupRef} {...common} name={`mask-group ${node.name}`} {...handlers}>
      <KonvaImage
        ref={ref}
        image={img}
        width={node.width}
        height={node.height}
        {...cropProps}
        globalCompositeOperation={blendOp}
        listening={false}
      />
      <MaskShape mask={node.mask} width={node.width} height={node.height} />
    </Group>
  );
}

/* ------------------------------------------------------------------ */
/* Inline text editor — HTML textarea overlay positioned over the      */
/* active text node. Standard react-konva editing pattern.            */
/* ------------------------------------------------------------------ */

interface TextEditorOverlayProps {
  stageRef: React.RefObject<Konva.Stage | null>;
  node: TextNode | null;
  zoom: number;
  /** Changes whenever the view-only pan/zoom transform changes. */
  viewKey?: string;
  onCommit: (text: string) => void;
  onCancel: () => void;
}

function TextEditorOverlay({
  stageRef,
  node,
  zoom,
  viewKey,
  onCommit,
  onCancel,
}: TextEditorOverlayProps) {
  const textareaRef = useRef<HTMLTextAreaElement>(null);
  // The parent remounts this component with `key={node.id}`, so a lazy
  // initializer is enough — no effect needed to sync `text` from props.
  const [text, setText] = useState(() => node?.text ?? "");

  useEffect(() => {
    const ta = textareaRef.current;
    if (ta && node) {
      ta.focus();
      ta.select();
    }
  }, [node]);

  // Re-position the textarea whenever the node moves or the zoom changes.
  // This is a legitimate "sync React state with measured DOM" effect — the
  // lint rule fires because of the setState calls, but they are required to
  // reflect the latest stage-container bounding box (an external system).
  const [position, setPosition] = useState<{ left: number; top: number; width: number; height: number; scale: number } | null>(null);
  useEffect(() => {
    if (!node || !stageRef.current) {
      setPosition(null);
      return;
    }
    const containerRect = stageRef.current.container().getBoundingClientRect();
    // Node screen position via the stage's absolute transform, so the
    // overlay tracks the node under the view pan/zoom as well as the
    // plain zoom prop (ignores rotation — text nodes are rarely
    // rotated before editing).
    const abs = stageRef.current
      .getAbsoluteTransform()
      .point({ x: node.x, y: node.y });
    const effZoom = stageRef.current.getAbsoluteScale().x || zoom;
    setPosition({
      left: containerRect.left + abs.x,
      top: containerRect.top + abs.y,
      width: Math.max(40, node.width * effZoom),
      height: Math.max(28, node.fontSize * 1.4 * effZoom),
      scale: effZoom,
    });
  }, [node?.id, node?.x, node?.y, node?.width, node?.fontSize, zoom, stageRef, node, viewKey]);

  if (!node || !position) return null;

  const handleKeyDown = (e: React.KeyboardEvent<HTMLTextAreaElement>) => {
    if (e.key === "Escape") {
      e.preventDefault();
      onCancel();
    } else if (e.key === "Enter" && (e.ctrlKey || e.metaKey)) {
      e.preventDefault();
      onCommit(text);
    }
  };

  return (
    <textarea
      ref={textareaRef}
      data-tip="Type your words here. Click anywhere else (or press Ctrl+Enter) to keep them; Escape cancels and restores the old words."
      value={text}
      onChange={(e) => setText(e.target.value)}
      onBlur={() => onCommit(text)}
      onKeyDown={handleKeyDown}
      style={{
        position: "fixed",
        left: position.left,
        top: position.top,
        width: position.width,
        minHeight: position.height,
        border: "1px solid #7258e8",
        borderRadius: 4,
        padding: "2px 4px",
        margin: 0,
        background: "rgba(255,255,255,0.96)",
        color: node.fill,
        fontSize: Math.max(8, node.fontSize * position.scale),
        fontFamily: node.fontFamily,
        fontWeight: node.fontStyle.includes("bold") ? 700 : 400,
        fontStyle: node.fontStyle.includes("italic") ? "italic" : "normal",
        textAlign: node.align,
        lineHeight: 1.15,
        overflow: "hidden",
        resize: "none",
        outline: "none",
        zIndex: 50,
        boxShadow: "0 4px 14px #0000001a",
      }}
    />
  );
}

/* ------------------------------------------------------------------ */
/* The editor itself.                                                  */
/* ------------------------------------------------------------------ */

export const CanvasEditor = forwardRef<CanvasEditorHandle, CanvasEditorProps>(
  function CanvasEditor(props, ref) {
    const {
      productType,
      garmentColor,
      nodes,
      selectedId,
      zoom,
      side,
      templateMeta,
      onSelect,
      onChange,
      onCommit,
      onTextEditMode,
      textEditId,
      tool = "select",
      drawStroke = { stroke: "#202126", strokeWidth: 4 },
      onDrawComplete,
      eraseRadius = 14,
      onEraseComplete,
      blankPage = null,
    } = props;

    const stageRef = useRef<Konva.Stage | null>(null);
    const bgLayerRef = useRef<Konva.Layer | null>(null);
    const guideLayerRef = useRef<Konva.Layer | null>(null);
    const designLayerRef = useRef<Konva.Layer | null>(null);
    const snapLayerRef = useRef<Konva.Layer | null>(null);
    const transformerRef = useRef<Konva.Transformer | null>(null);
    const nodeRefs = useRef<Map<string, Konva.Node>>(new Map());

    const registerRef = useCallback(
      (id: string, node: Konva.Node | null) => {
        if (node) {
          nodeRefs.current.set(id, node);
        } else {
          nodeRefs.current.delete(id);
        }
      },
      [],
    );

    const selectedNode =
      (selectedId && nodes.find((n) => n.id === selectedId)) || null;
    void selectedNode; // kept for future inspector sync; transformer uses nodeRefs map
    const editingTarget = textEditId
      ? ((nodes.find(
          (n) => n.id === textEditId && n.kind === "text",
        ) as TextNode | undefined) ?? null)
      : null;

    // Attach/detach the transformer whenever selection changes or nodes change.
    useEffect(() => {
      const tr = transformerRef.current;
      if (!tr) return;
      if (selectedId && !textEditId) {
        const model = nodes.find((n) => n.id === selectedId);
        const node = model?.locked ? null : nodeRefs.current.get(selectedId);
        if (node) {
          tr.nodes([node]);
          tr.getLayer()?.batchDraw();
          return;
        }
      }
      tr.nodes([]);
      tr.getLayer()?.batchDraw();
    }, [selectedId, textEditId, nodes]);

    const handleStageMouseDown = useCallback(
      (e: Konva.KonvaEventObject<MouseEvent | TouchEvent>) => {
        // Clicking the empty stage area (background or guide, which have
        // listening={false}) lands on the stage itself — clear selection.
        if (e.target === stageRef.current) {
          onSelect(null);
        }
      },
      [onSelect],
    );

    // ── Snapping (smart guides) ───────────────────────────────────
    // While a node is dragged, snap its bounding box to the stage
    // centre/edges, the print-area (trim) edges/centre and the other
    // top-level nodes' edges/centres. Matched lines render on a
    // dedicated overlay layer. Snapping reads the node's live Konva
    // position and nudges it — the node's own drag-end handler then
    // commits the snapped position into the design model, so saved
    // coordinates are always plain design-space numbers.
    const [snapGuides, setSnapGuides] = useState<{ v: number[]; h: number[] }>({
      v: [],
      h: [],
    });
    const handleDragSnap = useCallback(
      (e: Konva.KonvaEventObject<DragEvent>) => {
        if (tool !== "select") return;
        const stage = stageRef.current;
        const target = e.target;
        if (!stage || target === stage) return;
        if (target.getClassName() === "Transformer") return;
        const draggedId = target.id();
        if (!draggedId || !nodeRefs.current.has(draggedId)) return;
        const s = stage.scaleX() || 1;
        const rect = target.getClientRect();
        const box = {
          x: (rect.x - stage.x()) / s,
          y: (rect.y - stage.y()) / s,
          w: rect.width / s,
          h: rect.height / s,
        };
        const trim =
          templateMeta?.stage.trim ??
          (blankPage
            ? {
                x: blankPage.x,
                y: blankPage.y,
                width: blankPage.width,
                height: blankPage.height,
              }
            : getProductTemplate(productType).printArea);
        const vTargets: number[] = [
          0,
          STAGE_WIDTH / 2,
          STAGE_WIDTH,
          trim.x,
          trim.x + trim.width / 2,
          trim.x + trim.width,
        ];
        const hTargets: number[] = [
          0,
          STAGE_HEIGHT / 2,
          STAGE_HEIGHT,
          trim.y,
          trim.y + trim.height / 2,
          trim.y + trim.height,
        ];
        nodeRefs.current.forEach((kn, id) => {
          if (id === draggedId || kn === target) return;
          const r = kn.getClientRect();
          const bx = (r.x - stage.x()) / s;
          const by = (r.y - stage.y()) / s;
          const bw = r.width / s;
          const bh = r.height / s;
          vTargets.push(bx, bx + bw / 2, bx + bw);
          hTargets.push(by, by + bh / 2, by + bh);
        });
        const threshold = 6 / s; // ≈6 screen px of magnetic pull
        const snapAxis = (edges: number[], targets: number[]) => {
          let best: { delta: number; line: number } | null = null;
          for (const edge of edges) {
            for (const t of targets) {
              const d = t - edge;
              if (
                Math.abs(d) <= threshold &&
                (!best || Math.abs(d) < Math.abs(best.delta))
              ) {
                best = { delta: d, line: t };
              }
            }
          }
          return best;
        };
        const vSnap = snapAxis([box.x, box.x + box.w / 2, box.x + box.w], vTargets);
        const hSnap = snapAxis([box.y, box.y + box.h / 2, box.y + box.h], hTargets);
        if (vSnap) target.x(target.x() + vSnap.delta);
        if (hSnap) target.y(target.y() + hSnap.delta);
        const next = {
          v: vSnap ? [vSnap.line] : [],
          h: hSnap ? [hSnap.line] : [],
        };
        setSnapGuides((prev) =>
          prev.v.join() === next.v.join() && prev.h.join() === next.h.join()
            ? prev
            : next,
        );
      },
      [tool, templateMeta, productType, blankPage],
    );
    const clearSnapGuides = useCallback(
      () => setSnapGuides({ v: [], h: [] }),
      [],
    );

    // ── Pan / zoom (view-only transform) ──────────────────────────
    // A multiplier + offset layered over the `zoom` prop: wheel zooms
    // toward the cursor, Space-drag and middle-drag pan. The transform
    // is view-only — node coordinates always stay in design space, and
    // every export resets the stage to (zoom, 0, 0) before capturing.
    const [view, setView] = useState({ k: 1, x: 0, y: 0 });
    const viewRef = useRef(view);
    viewRef.current = view;
    const [spaceHeld, setSpaceHeld] = useState(false);
    // Synchronous mirror of spaceHeld: the key listener sets it in the
    // event handler itself, so a press that lands in the same frame as
    // the mouse-down is still recognised as a pan (React state alone
    // can lag one render behind the native event).
    const spaceHeldRef = useRef(false);
    const [panning, setPanning] = useState(false);
    const panStart = useRef<{
      px: number;
      py: number;
      vx: number;
      vy: number;
    } | null>(null);

    useEffect(() => {
      const isTyping = () => {
        const a = document.activeElement;
        return (
          a instanceof HTMLInputElement ||
          a instanceof HTMLTextAreaElement ||
          (a instanceof HTMLElement && a.isContentEditable)
        );
      };
      const down = (e: KeyboardEvent) => {
        if (e.code === "Space" && !isTyping()) {
          e.preventDefault();
          spaceHeldRef.current = true;
          setSpaceHeld(true);
        }
      };
      const up = (e: KeyboardEvent) => {
        if (e.code === "Space") {
          spaceHeldRef.current = false;
          setSpaceHeld(false);
        }
      };
      window.addEventListener("keydown", down);
      window.addEventListener("keyup", up);
      return () => {
        window.removeEventListener("keydown", down);
        window.removeEventListener("keyup", up);
      };
    }, []);

    const handleWheel = useCallback(
      (e: Konva.KonvaEventObject<WheelEvent>) => {
        e.evt.preventDefault();
        const stage = stageRef.current;
        if (!stage) return;
        const pointer = stage.getPointerPosition();
        if (!pointer) return;
        const cur = viewRef.current;
        const total = zoom * cur.k;
        const designPt = {
          x: (pointer.x - cur.x) / total,
          y: (pointer.y - cur.y) / total,
        };
        const factor = e.evt.deltaY < 0 ? 1.09 : 1 / 1.09;
        const k = Math.min(3, Math.max(0.45, cur.k * factor));
        const totalNext = zoom * k;
        setView({
          k,
          x: pointer.x - designPt.x * totalNext,
          y: pointer.y - designPt.y * totalNext,
        });
      },
      [zoom],
    );

    const maybeStartPan = useCallback(
      (e: Konva.KonvaEventObject<MouseEvent | TouchEvent>): boolean => {
        const evt = e.evt as MouseEvent;
        const isMiddle = typeof evt.button === "number" && evt.button === 1;
        if (!isMiddle && !spaceHeldRef.current) return false;
        evt.preventDefault();
        const stage = stageRef.current;
        const p = stage?.getPointerPosition();
        if (!p) return true;
        panStart.current = {
          px: p.x,
          py: p.y,
          vx: viewRef.current.x,
          vy: viewRef.current.y,
        };
        setPanning(true);
        return true;
      },
      [],
    );
    const handlePanMove = useCallback(() => {
      const start = panStart.current;
      const stage = stageRef.current;
      if (!start || !stage) return;
      const p = stage.getPointerPosition();
      if (!p) return;
      setView((v) => ({
        ...v,
        x: start.vx + (p.x - start.px),
        y: start.vy + (p.y - start.py),
      }));
    }, []);
    const endPan = useCallback(() => {
      if (panStart.current) {
        panStart.current = null;
        setPanning(false);
      }
    }, []);

    // ── Freehand drawing ──────────────────────────────────────────
    // Pointer positions come from the design layer's relative
    // pointer (accounts for stage zoom), so committed points land in
    // the same coordinate space as every other node.
    const [draftPoints, setDraftPoints] = useState<number[] | null>(null);
    const drawingStroke = useRef(false);
    const layerPos = useCallback(() => {
      return designLayerRef.current?.getRelativePointerPosition() ?? null;
    }, []);
    const handleDrawStart = useCallback(() => {
      if (tool !== "draw" && tool !== "line" && tool !== "arrow") return;
      const p = layerPos();
      if (!p) return;
      drawingStroke.current = true;
      // Straight tools anchor both ends at the press point; the move
      // handler stretches the second end. Freehand appends samples.
      setDraftPoints(tool === "draw" ? [p.x, p.y] : [p.x, p.y, p.x, p.y]);
      onSelect(null);
    }, [tool, layerPos, onSelect]);
    const handleDrawMove = useCallback(() => {
      if (!drawingStroke.current) return;
      const p = layerPos();
      if (!p) return;
      setDraftPoints((prev) => {
        if (!prev) return prev;
        if (tool === "line" || tool === "arrow") {
          return [prev[0], prev[1], p.x, p.y];
        }
        return [...prev, p.x, p.y];
      });
    }, [layerPos, tool]);
    const handleDrawEnd = useCallback(() => {
      if (!drawingStroke.current) return;
      drawingStroke.current = false;
      setDraftPoints((prev) => {
        if (prev && prev.length >= 4 && onDrawComplete) {
          const base = {
            x: 0,
            y: 0,
            rotation: 0,
            opacity: 1,
            scaleX: 1,
            scaleY: 1,
            points: prev,
            stroke: drawStroke.stroke,
            strokeWidth: drawStroke.strokeWidth,
          };
          if (tool === "arrow") {
            onDrawComplete({
              ...base,
              id: `arrow-${Math.random().toString(36).slice(2, 10)}`,
              kind: "arrow",
              name: "Arrow",
              pointerLength: 16,
              pointerWidth: 13,
            });
          } else {
            onDrawComplete({
              ...base,
              id: `line-${Math.random().toString(36).slice(2, 10)}`,
              kind: "line",
              name: tool === "line" ? "Line" : "Drawing",
              tension: tool === "line" ? 0 : 0.4,
            });
          }
        }
        return null;
      });
    }, [onDrawComplete, drawStroke, tool]);

    // ── Eraser ────────────────────────────────────────────────────
    // The gesture collects the swept path in design coordinates with
    // a live trail + brush cursor preview; on release the whole path
    // is committed ONCE through onEraseComplete, so one eraser pass
    // is one history entry in the parent.
    const erasing = useRef(false);
    const erasePath = useRef<{ x: number; y: number }[]>([]);
    const [eraseTrail, setEraseTrail] = useState<number[] | null>(null);
    const [eraseCursor, setEraseCursor] = useState<{ x: number; y: number } | null>(null);
    const handleEraseStart = useCallback(() => {
      if (tool !== "erase") return;
      const p = layerPos();
      if (!p) return;
      erasing.current = true;
      erasePath.current = [p];
      setEraseTrail([p.x, p.y]);
    }, [tool, layerPos]);
    const handleEraseMove = useCallback(() => {
      if (tool !== "erase") return;
      const p = layerPos();
      if (!p) return;
      setEraseCursor(p);
      if (!erasing.current) return;
      erasePath.current = [...erasePath.current, p];
      setEraseTrail((prev) => (prev ? [...prev, p.x, p.y] : prev));
    }, [tool, layerPos]);
    const handleEraseEnd = useCallback(() => {
      if (!erasing.current) return;
      erasing.current = false;
      const path = erasePath.current;
      erasePath.current = [];
      setEraseTrail(null);
      if (path.length > 0 && onEraseComplete) {
        onEraseComplete(path, eraseRadius);
      }
    }, [onEraseComplete, eraseRadius]);

    // Combined stage pointer handlers: pan (space / middle-drag) takes
    // precedence, then the draw tool, then selection.
    const handleMouseDownAny = useCallback(
      (e: Konva.KonvaEventObject<MouseEvent | TouchEvent>) => {
        if (maybeStartPan(e)) return;
        if (tool === "draw" || tool === "line" || tool === "arrow") {
          handleDrawStart();
        } else if (tool === "erase") {
          handleEraseStart();
        } else {
          handleStageMouseDown(e);
        }
      },
      [maybeStartPan, tool, handleDrawStart, handleEraseStart, handleStageMouseDown],
    );
    const handleMouseMoveAny = useCallback(() => {
      if (panStart.current) {
        handlePanMove();
        return;
      }
      if (tool === "erase") {
        handleEraseMove();
        return;
      }
      handleDrawMove();
    }, [handlePanMove, handleDrawMove, handleEraseMove, tool]);
    const handleMouseUpAny = useCallback(() => {
      if (panStart.current) {
        endPan();
        return;
      }
      if (tool === "erase") {
        handleEraseEnd();
        return;
      }
      handleDrawEnd();
    }, [endPan, handleDrawEnd, handleEraseEnd, tool]);

    // Run `fn` with the stage transform reset to the plain prop zoom,
    // so exports never see the view-only pan/zoom transform.
    const withViewReset = useCallback(
      <T,>(fn: () => T): T => {
        const stage = stageRef.current;
        if (!stage) return fn();
        const prev = {
          sx: stage.scaleX(),
          sy: stage.scaleY(),
          x: stage.x(),
          y: stage.y(),
        };
        stage.scale({ x: zoom, y: zoom });
        stage.position({ x: 0, y: 0 });
        stage.draw();
        try {
          return fn();
        } finally {
          stage.scale({ x: prev.sx, y: prev.sy });
          stage.position({ x: prev.x, y: prev.y });
          stage.draw();
        }
      },
      [zoom],
    );

    // Masked images render through a cached group; re-cache those
    // groups at the capture ratio so exports stay sharp, then put the
    // screen-resolution cache back.
    const withMaskRatio = useCallback(<T,>(ratio: number, fn: () => T): T => {
      const groups = designLayerRef.current?.find(".mask-group") ?? [];
      groups.forEach((g) => (g as Konva.Group).cache({ pixelRatio: ratio }));
      try {
        return fn();
      } finally {
        groups.forEach((g) => (g as Konva.Group).cache());
      }
    }, []);

    useImperativeHandle(
      ref,
      () => ({
        resetView: () => setView({ k: 1, x: 0, y: 0 }),
        exportRegionPng: async (rect, pixelRatio = 2, opts) => {
          const layer = designLayerRef.current;
          const bg = bgLayerRef.current;
          const tr = transformerRef.current;
          if (!layer) return null;
          tr?.nodes([]);
          try {
            const part = (l: Konva.Layer | null) =>
              l?.toDataURL({
                mimeType: "image/png",
                pixelRatio,
                x: rect.x,
                y: rect.y,
                width: rect.width,
                height: rect.height,
              }) ?? null;
            const designUrl = withViewReset(() =>
              withMaskRatio(pixelRatio, () => part(layer)),
            );
            if (!designUrl) return null;
            if (!opts?.includeBackground || !bg) return designUrl;
            const bgUrl = withViewReset(() => part(bg));
            if (!bgUrl) return designUrl;
            const load = (src: string) =>
              new Promise<HTMLImageElement>((resolve, reject) => {
                const i = new Image();
                i.onload = () => resolve(i);
                i.onerror = reject;
                i.src = src;
              });
            const [bgImg, designImg] = await Promise.all([
              load(bgUrl),
              load(designUrl),
            ]);
            const canvas = document.createElement("canvas");
            canvas.width = Math.max(1, Math.round(rect.width * pixelRatio));
            canvas.height = Math.max(1, Math.round(rect.height * pixelRatio));
            const ctx = canvas.getContext("2d");
            if (!ctx) return designUrl;
            ctx.drawImage(bgImg, 0, 0, canvas.width, canvas.height);
            ctx.drawImage(designImg, 0, 0, canvas.width, canvas.height);
            return canvas.toDataURL("image/png");
          } finally {
            if (selectedId) {
              const node = nodeRefs.current.get(selectedId);
              if (node) tr?.nodes([node]);
            }
            tr?.getLayer()?.batchDraw();
          }
        },
        exportPNG: (pixelRatio = 3) => {
          const stage = stageRef.current;
          const bg = bgLayerRef.current;
          const guide = guideLayerRef.current;
          const tr = transformerRef.current;
          if (!stage) return null;
          const prevBgVisible = bg ? bg.visible() : true;
          const prevGuideVisible = guide ? guide.visible() : true;
          const snap = snapLayerRef.current;
          const prevSnapVisible = snap ? snap.visible() : true;
          bg?.visible(false);
          guide?.visible(false);
          snap?.visible(false);
          tr?.nodes([]);
          const url = withViewReset(() =>
            withMaskRatio(pixelRatio, () => stage.toDataURL({ pixelRatio })),
          );
          bg?.visible(prevBgVisible);
          guide?.visible(prevGuideVisible);
          snap?.visible(prevSnapVisible);
          // Re-attach transformer if we still have a selection
          if (selectedId) {
            const node = nodeRefs.current.get(selectedId);
            if (node) tr?.nodes([node]);
          }
          tr?.getLayer()?.batchDraw();
          return url;
        },
        exportMockup: (pixelRatio = 2, mimeType = "image/png") => {
          const stage = stageRef.current;
          const guide = guideLayerRef.current;
          const snap = snapLayerRef.current;
          const tr = transformerRef.current;
          if (!stage) return null;
          const prevGuideVisible = guide ? guide.visible() : true;
          const prevSnapVisible = snap ? snap.visible() : true;
          guide?.visible(false);
          snap?.visible(false);
          tr?.nodes([]);
          const url = withViewReset(() =>
            withMaskRatio(pixelRatio, () =>
              stage.toDataURL({ pixelRatio, mimeType, quality: 0.92 }),
            ),
          );
          guide?.visible(prevGuideVisible);
          snap?.visible(prevSnapVisible);
          if (selectedId) {
            const node = nodeRefs.current.get(selectedId);
            if (node) tr?.nodes([node]);
          }
          tr?.getLayer()?.batchDraw();
          return url;
        },
        exportPrintFile: () => {
          const layer = designLayerRef.current;
          const tr = transformerRef.current;
          if (!layer || !templateMeta) return null;
          const trim = templateMeta.stage.trim;
          tr?.nodes([]);
          // Output must land on the exact spec grid regardless of the
          // on-screen zoom: layer coords are pre-zoom, the layer's
          // absolute scale includes zoom, so divide it back out.
          const ratio = templateMeta.spec.widthPx / (trim.width * zoom);
          const url = withViewReset(() =>
            withMaskRatio(ratio, () =>
              layer.toDataURL({
                mimeType: "image/png",
                pixelRatio: ratio,
                x: trim.x,
                y: trim.y,
                width: trim.width,
                height: trim.height,
              }),
            ),
          );
          if (selectedId) {
            const node = nodeRefs.current.get(selectedId);
            if (node) tr?.nodes([node]);
          }
          tr?.getLayer()?.batchDraw();
          return url;
        },
        getZoom: () => zoom * viewRef.current.k,
      }),
      [zoom, selectedId, templateMeta, withViewReset, withMaskRatio],
    );

    // Stage dimensions scale with zoom (matches setCanvasZoom in the HTML prototype).
    const stageWidth = STAGE_WIDTH * zoom;
    const stageHeight = STAGE_HEIGHT * zoom;

    return (
      <div
        className="fabric-canvas-frame"
        style={{ width: stageWidth, height: stageHeight, position: "relative" }}
        data-zoom={zoom}
      >
        <span className="fabric-product-label">
          {productType.toUpperCase()} · {side.toUpperCase()}
        </span>
        <Stage
          ref={stageRef}
          width={stageWidth}
          height={stageHeight}
          scaleX={zoom * view.k}
          scaleY={zoom * view.k}
          x={view.x}
          y={view.y}
          onWheel={handleWheel}
          onMouseDown={handleMouseDownAny}
          onTouchStart={tool === "draw" ? handleDrawStart : handleStageMouseDown}
          onMouseMove={handleMouseMoveAny}
          onTouchMove={handleDrawMove}
          onMouseUp={handleMouseUpAny}
          onTouchEnd={handleDrawEnd}
          onDragMove={handleDragSnap}
          onDragEnd={clearSnapGuides}
          style={{
            cursor: panning
              ? "grabbing"
              : spaceHeld
                ? "grab"
                : tool === "erase"
                  ? "crosshair"
                  : undefined,
          }}
        >
          {/* 1. Background layer — a plain sheet of paper in
                 blank-page mode; else the supplier photo mockup when
                 a real catalog product is loaded, else the vector
                 silhouette. */}
          <Layer ref={bgLayerRef} listening={false}>
            {blankPage ? (
              <Rect
                x={blankPage.x}
                y={blankPage.y}
                width={blankPage.width}
                height={blankPage.height}
                fill="#ffffff"
                stroke="#d9d9e2"
                strokeWidth={1}
                shadowColor="#1c1c22"
                shadowBlur={14}
                shadowOpacity={0.14}
                shadowOffsetY={3}
              />
            ) : templateMeta?.mockupUrl ? (
              <MockupPhoto url={templateMeta.mockupUrl} />
            ) : (
              <ProductSilhouette productType={productType} color={garmentColor} />
            )}
          </Layer>

          {/* 2. Guide layer — bleed / trim / safe zones (or the sheet
                 outline in blank-page mode). Non-interactive. */}
          <Layer ref={guideLayerRef} listening={false}>
            {blankPage ? (
              <>
                <Rect
                  x={blankPage.x}
                  y={blankPage.y}
                  width={blankPage.width}
                  height={blankPage.height}
                  stroke="#b9b9c9"
                  strokeWidth={1}
                  dash={[6, 5]}
                />
                <Text
                  x={blankPage.x}
                  y={blankPage.y + blankPage.height + 8}
                  width={blankPage.width}
                  align="center"
                  text={blankPage.label}
                  fontSize={12}
                  fill="#8a8a96"
                  fontFamily="DM Sans, sans-serif"
                />
              </>
            ) : (
              <PrintAreaGuide productType={productType} templateMeta={templateMeta} />
            )}
          </Layer>

          {/* 3. Design layer — user content + Transformer. */}
          <Layer ref={designLayerRef}>
            {nodes.map((node) => {
              const rendererProps: NodeRendererProps = {
                node,
                isSelected: node.id === selectedId,
                isEditing: node.id === textEditId,
                onSelect,
                onChange,
                onCommit,
                onStartEdit: onTextEditMode,
                registerRef,
                drawing: tool !== "select" || panning || spaceHeld,
              };
              switch (node.kind) {
                case "text":
                  return <TextNodeView key={node.id} {...rendererProps} node={node} />;
                case "rect":
                  return <RectNodeView key={node.id} {...rendererProps} node={node} />;
                case "circle":
                  return <CircleNodeView key={node.id} {...rendererProps} node={node} />;
                case "image":
                  return <ImageNodeView key={node.id} {...rendererProps} node={node} />;
                case "line":
                  return <LineNodeView key={node.id} {...rendererProps} node={node} />;
                case "arrow":
                  return <ArrowNodeView key={node.id} {...rendererProps} node={node} />;
                case "group":
                  return <GroupNodeView key={node.id} {...rendererProps} node={node} />;
                default:
                  return null;
              }
            })}
            {draftPoints && tool === "arrow" ? (
              <Arrow
                points={draftPoints}
                stroke={drawStroke.stroke}
                fill={drawStroke.stroke}
                strokeWidth={drawStroke.strokeWidth}
                pointerLength={16}
                pointerWidth={13}
                lineCap="round"
                lineJoin="round"
                listening={false}
              />
            ) : draftPoints ? (
              <Line
                points={draftPoints}
                stroke={drawStroke.stroke}
                strokeWidth={drawStroke.strokeWidth}
                tension={tool === "line" ? 0 : 0.4}
                lineCap="round"
                lineJoin="round"
                listening={false}
              />
            ) : null}
            <Transformer
              ref={transformerRef}
              rotateEnabled
              enabledAnchors={[
                "top-left",
                "top-right",
                "bottom-left",
                "bottom-right",
              ]}
              borderStroke="#7258e8"
              anchorStroke="#7258e8"
              anchorFill="#ffffff"
              anchorSize={8}
              borderDash={[4, 3]}
              padding={5}
              ignoreStroke
            />
          </Layer>

          {/* 4. Snap-guide overlay — smart guides shown while dragging.
                 Non-interactive and hidden from every export. */}
          <Layer ref={snapLayerRef} listening={false}>
            {snapGuides.v.map((x) => (
              <Line
                key={`snap-v-${x}`}
                points={[x, -60, x, STAGE_HEIGHT + 60]}
                stroke="#e45173"
                strokeWidth={1 / zoom}
                dash={[5 / zoom, 4 / zoom]}
              />
            ))}
            {snapGuides.h.map((y) => (
              <Line
                key={`snap-h-${y}`}
                points={[-60, y, STAGE_WIDTH + 60, y]}
                stroke="#e45173"
                strokeWidth={1 / zoom}
                dash={[5 / zoom, 4 / zoom]}
              />
            ))}
            {/* Eraser preview: the swept trail and the brush circle.
                Same overlay layer, so exports never see them. */}
            {eraseTrail && eraseTrail.length >= 2 && (
              <Line
                points={eraseTrail}
                stroke="#e45173"
                strokeWidth={1.5 / zoom}
                dash={[4 / zoom, 3 / zoom]}
                lineCap="round"
                lineJoin="round"
              />
            )}
            {tool === "erase" && eraseCursor && (
              <Circle
                x={eraseCursor.x}
                y={eraseCursor.y}
                radius={eraseRadius}
                stroke="#e45173"
                strokeWidth={1.2 / zoom}
                fill="#e451730d"
              />
            )}
          </Layer>
        </Stage>

        {/* HTML overlay for inline text editing — lives outside the Stage.
            A `key` prop forces remount when the target node changes so the
            textarea's internal state resets cleanly via useState lazy
            initializer rather than a prop-sync effect. */}
        <TextEditorOverlay
          key={editingTarget?.id ?? "none"}
          stageRef={stageRef}
          node={editingTarget}
          zoom={zoom}
          viewKey={`${view.k},${view.x},${view.y}`}
          onCommit={(text) => {
            if (editingTarget) {
              onChange(editingTarget.id, { text });
              onCommit();
            }
            onTextEditMode(null);
          }}
          onCancel={() => onTextEditMode(null)}
        />
      </div>
    );
  },
);
