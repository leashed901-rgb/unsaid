"use client";

/**
 * Fabric Design Studio — main client component
 *
 * Three-column layout (sidebar | workspace | properties) that drives the
 * react-konva canvas editor. State shape:
 *
 *   sides: { Front: DesignNode[]; Back: DesignNode[] }  — per-side content
 *   side:  "Front" | "Back"                              — currently shown
 *   selectedId / textEditId / zoom / productType / garmentColor — shared
 *
 * Undo/redo are per-side stacks (historyRef / futureRef).
 *
 * The CanvasEditor is rendered via a dynamic ssr:false import from the
 * page.tsx wrapper, so this file is only ever mounted in the browser.
 */

import React, {
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { useSearchParams } from "next/navigation";
import { useToast } from "@/hooks/use-toast";
import {
  AI_STYLE_OPTIONS,
  type AiStyle,
  DESIGN_PRESETS,
  THEMES,
  themePreset,
} from "@/lib/admin/studio-themes";
import {
  type CircleNode,
  type DesignNode,
  type ImageNode,
  type RectNode,
  type TextNode,
  FONT_FAMILY_OPTIONS,
  TEXT_COLOR_SWATCHES,
  defaultCircleNode,
  defaultImageNode,
  defaultRectNode,
  defaultTextNode,
  nextId,
  type StudioProject,
} from "@/lib/admin/design-node";
import {
  DEFAULT_PRODUCT,
  PRODUCT_TEMPLATES,
  ZOOM_MAX,
  ZOOM_MIN,
  ZOOM_STEP,
  type ProductType,
  getProductTemplate,
} from "@/lib/admin/product-templates";
import {
  type CanvasEditorHandle,
  CanvasEditor,
} from "@/app/admin/studio/canvas-editor";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Slider } from "@/components/ui/slider";
import {
  Bold,
  ChevronDown,
  ChevronUp,
  Circle as CircleIcon,
  Copy,
  Download,
  FlipHorizontal,
  Italic,
  Loader2,
  Package,
  Plus,
  Redo2,
  Save,
  Shapes,
  Sparkles,
  Square,
  Trash2,
  Type,
  Undo2,
  Upload,
} from "lucide-react";

const STORAGE_KEY = "fabricStudioProject";
const MAX_HISTORY = 40;

export default function DesignStudio() {
  /* ----- top-level state ----- */
  const [productName, setProductName] = useState("Untitled project");
  const [productType, setProductType] = useState<ProductType>(DEFAULT_PRODUCT);
  const [garmentColor, setGarmentColor] = useState(
    getProductTemplate(DEFAULT_PRODUCT).defaultColor,
  );
  const [selectedTheme, setSelectedTheme] = useState("Trending Now");
  const [themeSearch, setThemeSearch] = useState("");
  const [side, setSide] = useState<"Front" | "Back">("Front");
  const [sides, setSides] = useState<{ Front: DesignNode[]; Back: DesignNode[] }>({
    Front: [],
    Back: [],
  });
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [textEditId, setTextEditId] = useState<string | null>(null);
  const [zoom, setZoom] = useState(1);
  const [saveStatus, setSaveStatus] = useState("All changes saved");
  const [linkedProductId, setLinkedProductId] = useState<string | null>(null);

  /* ----- deep link: ?product=<id> opens a product directly in the studio ----- */
  const searchParams = useSearchParams();
  useEffect(() => {
    const pid = searchParams.get("product");
    if (!pid) return;
    (async () => {
      try {
        const res = await fetch(`/api/products/${pid}`);
        if (!res.ok) return;
        const data = await res.json();
        const p = data.product || data;
        if (p?.name) setProductName(p.name);
        setLinkedProductId(pid);
        toast({ title: `Loaded "${p.name || pid}" into the studio` });
      } catch {
        /* product may not have a public API route yet — keep studio usable */
      }
    })();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [searchParams]);
  const [aiModalOpen, setAiModalOpen] = useState(false);
  const [aiPrompt, setAiPrompt] = useState("");
  const [aiStyle, setAiStyle] = useState<AiStyle>("Retro and playful");
  const [aiLoading, setAiLoading] = useState(false);
  const [, setHistoryTick] = useState(0);

  const editorRef = useRef<CanvasEditorHandle | null>(null);
  const historyRef = useRef<{ Front: DesignNode[][]; Back: DesignNode[][] }>({
    Front: [],
    Back: [],
  });
  const futureRef = useRef<{ Front: DesignNode[][]; Back: DesignNode[][] }>({
    Front: [],
    Back: [],
  });
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  const { toast } = useToast();

  const nodes = sides[side];
  const selectedNode = useMemo(
    () => (selectedId ? nodes.find((n) => n.id === selectedId) ?? null : null),
    [selectedId, nodes],
  );

  /* ----- history helpers ----- */
  const markUnsaved = useCallback(() => setSaveStatus("Unsaved changes"), []);
  const tick = useCallback(() => setHistoryTick((n) => n + 1), []);

  const snapshot = useCallback(() => {
    historyRef.current[side].push(sides[side]);
    if (historyRef.current[side].length > MAX_HISTORY) {
      historyRef.current[side].shift();
    }
    futureRef.current[side] = [];
    markUnsaved();
    tick();
  }, [side, sides, markUnsaved, tick]);

  const commit = useCallback(() => {
    // commit is called AFTER a drag/transform has already mutated state via onChange.
    // We snapshot the PRE-mutation state would be ideal, but since onChange already
    // applied the change, we instead capture the current state as the new "clean"
    // checkpoint and mark unsaved. The next undo will restore to the state captured
    // BEFORE this drag. (We snapshot proactively on add/delete operations.)
    markUnsaved();
    tick();
  }, [markUnsaved, tick]);

  const undo = useCallback(() => {
    const hist = historyRef.current[side];
    if (!hist.length) {
      toast({ title: "Nothing to undo" });
      return;
    }
    futureRef.current[side].push(sides[side]);
    const prev = hist.pop()!;
    setSides((s) => ({ ...s, [side]: prev }));
    setSelectedId(null);
    setTextEditId(null);
    markUnsaved();
    tick();
    toast({ title: "Undo" });
  }, [side, sides, markUnsaved, tick, toast]);

  const redo = useCallback(() => {
    const fut = futureRef.current[side];
    if (!fut.length) {
      toast({ title: "Nothing to redo" });
      return;
    }
    historyRef.current[side].push(sides[side]);
    const next = fut.pop()!;
    setSides((s) => ({ ...s, [side]: next }));
    setSelectedId(null);
    setTextEditId(null);
    markUnsaved();
    tick();
    toast({ title: "Redo" });
  }, [side, sides, markUnsaved, tick, toast]);

  const canUndo = historyRef.current[side].length > 0;
  const canRedo = futureRef.current[side].length > 0;

  /* ----- node mutation ----- */
  const updateNode = useCallback(
    (id: string, patch: Partial<DesignNode>) => {
      setSides((s) => ({
        ...s,
        [side]: s[side].map((n) => (n.id === id ? ({ ...n, ...patch } as DesignNode) : n)),
      }));
    },
    [side],
  );

  const addNode = useCallback(
    (node: DesignNode) => {
      snapshot();
      setSides((s) => ({ ...s, [side]: [...s[side], node] }));
      setSelectedId(node.id);
      setTextEditId(null);
    },
    [side, snapshot],
  );

  const addText = useCallback(() => {
    addNode(defaultTextNode());
    toast({ title: "Text added — double-click on the canvas to edit" });
  }, [addNode, toast]);

  const addRect = useCallback(() => {
    addNode(defaultRectNode());
    toast({ title: "Rectangle added" });
  }, [addNode, toast]);

  const addCircle = useCallback(() => {
    addNode(defaultCircleNode());
    toast({ title: "Circle added" });
  }, [addNode, toast]);

  const addImageFromSrc = useCallback(
    (src: string, name = "Image") => {
      const node = defaultImageNode(src);
      node.name = name;
      addNode(node);
      toast({ title: "Artwork added to canvas" });
    },
    [addNode, toast],
  );

  const onFileSelected = useCallback(
    (e: React.ChangeEvent<HTMLInputElement>) => {
      const files = e.target.files;
      if (!files) return;
      Array.from(files).forEach((file) => {
        const reader = new FileReader();
        reader.onload = (ev) => {
          const src = ev.target?.result;
          if (typeof src === "string") {
            addImageFromSrc(src, file.name.replace(/\.[^.]+$/, ""));
          }
        };
        reader.readAsDataURL(file);
      });
      e.target.value = "";
    },
    [addImageFromSrc],
  );

  /* ----- AI inspire ----- */
  const submitAi = useCallback(async () => {
    const prompt = aiPrompt.trim();
    if (!prompt) {
      toast({ title: "Enter a prompt first", variant: "destructive" });
      return;
    }
    setAiLoading(true);
    try {
      const res = await fetch("/api/admin/inspire", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ prompt, style: aiStyle }),
      });
      if (!res.ok) {
        const data = await res.json().catch(() => ({}));
        throw new Error(data.error || `Server returned ${res.status}`);
      }
      const data = (await res.json()) as { imageUrl: string };
      addImageFromSrc(data.imageUrl, "AI concept");
      setAiModalOpen(false);
      setAiPrompt("");
    } catch (err) {
      toast({
        title: "AI generation failed",
        description: err instanceof Error ? err.message : "Unknown error",
        variant: "destructive",
      });
    } finally {
      setAiLoading(false);
    }
  }, [aiPrompt, aiStyle, addImageFromSrc, toast]);

  /* ----- selection / layer ops ----- */
  const deleteNode = useCallback(() => {
    if (!selectedId) return;
    snapshot();
    setSides((s) => ({
      ...s,
      [side]: s[side].filter((n) => n.id !== selectedId),
    }));
    setSelectedId(null);
    setTextEditId(null);
    toast({ title: "Element deleted" });
  }, [selectedId, side, snapshot, toast]);

  const duplicateNode = useCallback(() => {
    if (!selectedNode) return;
    snapshot();
    const clone = {
      ...selectedNode,
      id: nextId(selectedNode.kind),
      x: selectedNode.x + 18,
      y: selectedNode.y + 18,
    } as DesignNode;
    setSides((s) => ({ ...s, [side]: [...s[side], clone] }));
    setSelectedId(clone.id);
    toast({ title: "Element duplicated" });
  }, [selectedNode, side, snapshot, toast]);

  const reorder = useCallback(
    (direction: "forward" | "backward") => {
      if (!selectedId) return;
      snapshot();
      setSides((s) => {
        const list = [...s[side]];
        const idx = list.findIndex((n) => n.id === selectedId);
        if (idx < 0) return s;
        const swapWith = direction === "forward" ? idx + 1 : idx - 1;
        if (swapWith < 0 || swapWith >= list.length) return s;
        [list[idx], list[swapWith]] = [list[swapWith], list[idx]];
        return { ...s, [side]: list };
      });
    },
    [selectedId, side, snapshot],
  );

  /* ----- product / color ----- */
  const onProductChange = useCallback((next: ProductType) => {
    setProductType(next);
    const tpl = getProductTemplate(next);
    setGarmentColor(tpl.defaultColor);
  }, []);

  const onThemeClick = useCallback(
    (name: string) => {
      setSelectedTheme(name);
      const preset = themePreset(name);
      // Build a "design preset" node = a Group-like rect+text composite.
      // Since our DesignNode union doesn't have a Group kind, we add two
      // sibling nodes (a colored rect + a text) positioned together.
      snapshot();
      const rectId = nextId("rect");
      const textId = nextId("text");
      const baseX = 120;
      const baseY = 200;
      const rect: RectNode = {
        ...defaultRectNode({
          id: rectId,
          name: preset.title,
          x: baseX,
          y: baseY,
          width: 180,
          height: 140,
          fill: preset.bg,
          stroke: preset.fg,
          strokeWidth: 0,
          cornerRadius: 14,
        }),
      };
      const text: TextNode = {
        ...defaultTextNode({
          id: textId,
          name: preset.title,
          text: preset.text,
          x: baseX + 8,
          y: baseY + 79,
          width: 164,
          fontSize: 20,
          fontFamily: "Space Grotesk",
          fontStyle: "bold",
          fill: preset.fg,
          align: "center",
        }),
      };
      setSides((s) => ({
        ...s,
        [side]: [...s[side], rect, text],
      }));
      setSelectedId(rectId);
      toast({ title: `${preset.title} added` });
    },
    [side, snapshot, toast],
  );

  /* ----- zoom ----- */
  const setZoomClamped = useCallback(
    (z: number) => {
      const clamped = Math.max(ZOOM_MIN, Math.min(ZOOM_MAX, z));
      setZoom(clamped);
    },
    [],
  );

  /* ----- flip side ----- */
  const flipSide = useCallback(() => {
    setTextEditId(null);
    setSelectedId(null);
    setSide((s) => (s === "Front" ? "Back" : "Front"));
    toast({ title: `Showing ${side === "Front" ? "back" : "front"} design` });
  }, [side, toast]);

  /* ----- save / export ----- */
  const saveDraft = useCallback(() => {
    const project: StudioProject = {
      app: "Fabric Design Studio",
      version: 1,
      productName,
      product: productType,
      garmentColor,
      currentSide: side,
      sides,
      updatedAt: new Date().toISOString(),
    };
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(project));
      setSaveStatus("Saved locally");
      toast({ title: "Draft saved", description: "Saved to this browser" });
    } catch {
      toast({
        title: "Save failed",
        description: "localStorage quota exceeded",
        variant: "destructive",
      });
    }
  }, [productName, productType, garmentColor, side, sides, toast]);

  /* ----- save design to Supabase (linked to product if deep-linked) ----- */
  const saveToCloud = useCallback(async () => {
    const project: StudioProject = {
      app: "Fabric Design Studio",
      version: 1,
      productName,
      product: productType,
      garmentColor,
      currentSide: side,
      sides,
      updatedAt: new Date().toISOString(),
    };
    try {
      const res = await fetch("/api/admin/designs", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: productName,
          canvas_state: project,
          product_id: linkedProductId,
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Save failed");
      setSaveStatus("Saved to Supabase");
      toast({
        title: "Design saved",
        description: linkedProductId
          ? "Linked to product in Supabase"
          : `Design ID ${String(data.design_id).slice(0, 8)}`,
      });
    } catch (e: any) {
      toast({ title: "Cloud save failed", description: e.message, variant: "destructive" });
    }
  }, [productName, productType, garmentColor, side, sides, linkedProductId, toast]);

  const exportPNG = useCallback(() => {
    const editor = editorRef.current;
    if (!editor) return;
    setTextEditId(null);
    setSelectedId(null);
    // Defer one frame so the transformer detaches before capture.
    requestAnimationFrame(() => {
      const url = editor.exportPNG(3);
      if (!url) {
        toast({ title: "Export failed", variant: "destructive" });
        return;
      }
      const a = document.createElement("a");
      a.href = url;
      a.download = `${productName.replace(/[^a-z0-9_-]+/gi, "_") || "fabric"}-design.png`;
      a.click();
      toast({ title: "PNG exported", description: "3× pixel ratio" });
    });
  }, [productName, toast]);

  /* ----- load draft on mount ----- */
  useEffect(() => {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return;
      const project = JSON.parse(raw) as StudioProject;
      if (project.app !== "Fabric Design Studio") return;
      if (project.productName) setProductName(project.productName);
      if (project.product) {
        const tpl = getProductTemplate(project.product as ProductType);
        if (tpl) {
          setProductType(tpl.type);
          setGarmentColor(project.garmentColor || tpl.defaultColor);
        }
      }
      if (project.sides) {
        setSides({
          Front: Array.isArray(project.sides.Front) ? project.sides.Front : [],
          Back: Array.isArray(project.sides.Back) ? project.sides.Back : [],
        });
      }
      if (project.currentSide === "Front" || project.currentSide === "Back") {
        setSide(project.currentSide);
      }
      toast({ title: "Draft restored", description: "Loaded from this browser" });
    } catch {
      /* ignore */
    }
  }, []);

  /* ----- keyboard shortcuts ----- */
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const target = e.target as HTMLElement | null;
      const typing =
        target &&
        (target.tagName === "INPUT" ||
          target.tagName === "TEXTAREA" ||
          target.isContentEditable);

      // Escape exits text edit / modal
      if (e.key === "Escape") {
        setTextEditId(null);
        setAiModalOpen(false);
        return;
      }

      // Undo / redo
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "z") {
        e.preventDefault();
        if (e.shiftKey) redo();
        else undo();
        return;
      }
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "y") {
        e.preventDefault();
        redo();
        return;
      }

      // Save
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "s") {
        e.preventDefault();
        saveDraft();
        return;
      }

      // Delete selected (only when not typing)
      if (
        !typing &&
        (e.key === "Delete" || e.key === "Backspace") &&
        selectedId
      ) {
        e.preventDefault();
        deleteNode();
        return;
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [undo, redo, saveDraft, deleteNode, selectedId]);

  /* ----- derived ----- */
  const template = getProductTemplate(productType);
  const filteredThemes = useMemo(
    () =>
      THEMES.filter((t) =>
        t.name.toLowerCase().includes(themeSearch.toLowerCase()),
      ),
    [themeSearch],
  );

  /* ----- render ----- */
  return (
    <div className="admin-studio">
      <TopBar
        productName={productName}
        onProductName={setProductName}
        saveStatus={saveStatus}
        onSave={saveDraft}
        onSaveCloud={saveToCloud}
        onExport={exportPNG}
        linkedProduct={!!linkedProductId}
      />
      <div className="fabric-layout">
        <LeftSidebar
          productType={productType}
          onProductChange={onProductChange}
          garmentColor={garmentColor}
          onGarmentColor={setGarmentColor}
          themes={filteredThemes}
          selectedTheme={selectedTheme}
          onTheme={onThemeClick}
          themeSearch={themeSearch}
          onThemeSearch={setThemeSearch}
        />
        <section className="fabric-workspace">
          <CanvasToolbar
            onAddText={addText}
            onAddRect={addRect}
            onAddCircle={addCircle}
            onUpload={() => fileInputRef.current?.click()}
            onAi={() => setAiModalOpen(true)}
            onUndo={undo}
            onRedo={redo}
            canUndo={canUndo}
            canRedo={canRedo}
            side={side}
            onFlip={flipSide}
          />
          <CanvasArea
            productType={productType}
            garmentColor={garmentColor}
            nodes={nodes}
            selectedId={selectedId}
            zoom={zoom}
            side={side}
            onSelect={setSelectedId}
            onChange={updateNode}
            onCommit={commit}
            onTextEditMode={setTextEditId}
            textEditId={textEditId}
            editorRef={editorRef}
          />
          <CanvasFooter
            zoom={zoom}
            onZoomIn={() => setZoomClamped(zoom + ZOOM_STEP)}
            onZoomOut={() => setZoomClamped(zoom - ZOOM_STEP)}
            onReset={() => setZoomClamped(1)}
            productType={productType}
            side={side}
          />
        </section>
        <RightPanel
          selectedNode={selectedNode}
          nodes={nodes}
          selectedId={selectedId}
          onSelect={setSelectedId}
          onChange={updateNode}
          onCommit={commit}
          onDelete={deleteNode}
          onDuplicate={duplicateNode}
          onReorder={reorder}
          onTextEditMode={setTextEditId}
          onStartEditText={(id) => {
            setSelectedId(id);
            setTextEditId(id);
          }}
        />
      </div>

      {/* hidden file input for image uploads */}
      <input
        ref={fileInputRef}
        type="file"
        accept="image/*"
        multiple
        style={{ display: "none" }}
        onChange={onFileSelected}
      />

      {/* AI inspiration modal */}
      <Dialog open={aiModalOpen} onOpenChange={setAiModalOpen}>
        <DialogContent className="fabric-modal">
          <DialogHeader>
            <DialogTitle>Create design with AI</DialogTitle>
            <DialogDescription>
              Describe the artwork you want. The server calls the image
              generation API and loads the result onto your canvas.
            </DialogDescription>
          </DialogHeader>
          <div className="fabric-field">
            <Label htmlFor="ai-prompt">What should we create?</Label>
            <Textarea
              id="ai-prompt"
              value={aiPrompt}
              onChange={(e) => setAiPrompt(e.target.value)}
              placeholder="e.g. a retro sunset with mountain shapes and the words Adventure Club"
              className="min-h-[80px]"
            />
          </div>
          <div className="fabric-field">
            <Label>Style</Label>
            <Select value={aiStyle} onValueChange={(v) => setAiStyle(v as AiStyle)}>
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {AI_STYLE_OPTIONS.map((s) => (
                  <SelectItem key={s} value={s}>
                    {s}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setAiModalOpen(false)}>
              Cancel
            </Button>
            <Button onClick={submitAi} disabled={aiLoading}>
              {aiLoading ? (
                <>
                  <Loader2 className="size-4 animate-spin" /> Generating…
                </>
              ) : (
                <>
                  <Sparkles className="size-4" /> Generate
                </>
              )}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Top bar                                                              */
/* ------------------------------------------------------------------ */

function TopBar({
  productName,
  onProductName,
  saveStatus,
  onSave,
  onSaveCloud,
  onExport,
  linkedProduct,
}: {
  productName: string;
  onProductName: (v: string) => void;
  saveStatus: string;
  onSave: () => void;
  onSaveCloud: () => void;
  onExport: () => void;
  linkedProduct: boolean;
}) {
  return (
    <header className="fabric-topbar">
      <div className="fabric-brand">
        <span className="fabric-brandmark" aria-hidden>
          f
        </span>
        fabric
      </div>
      <div className="fabric-crumb">
        Studio / <b>{productName}</b>
      </div>
      <input
        className="fabric-project-name"
        value={productName}
        onChange={(e) => onProductName(e.target.value)}
        aria-label="Project name"
      />
      <div className="fabric-topspace" />
      <div className="fabric-status">
        <span className="fabric-dot" /> {saveStatus}
      </div>
      <Button variant="outline" size="sm" className="fabric-btn-ghost" onClick={onSave}>
        <Save className="size-4" /> Save draft
      </Button>
      <Button variant="outline" size="sm" className="fabric-btn-ghost" onClick={onSaveCloud} title={linkedProduct ? "Save design to Supabase and link to product" : "Save design to Supabase"}>
        <Save className="size-4" /> {linkedProduct ? "Save to product" : "Save to cloud"}
      </Button>
      <Button variant="outline" size="sm" className="fabric-btn-ghost" asChild>
        <a href="/admin/studio/collection-builder">
          <Package className="size-4" /> Collection Builder
        </a>
      </Button>
      <Button size="sm" className="fabric-btn-primary" onClick={onExport}>
        <Download className="size-4" /> Export PNG
      </Button>
    </header>
  );
}

/* ------------------------------------------------------------------ */
/* Left sidebar — product / color / themes / categories                */
/* ------------------------------------------------------------------ */

function LeftSidebar({
  productType,
  onProductChange,
  garmentColor,
  onGarmentColor,
  themes,
  selectedTheme,
  onTheme,
  themeSearch,
  onThemeSearch,
}: {
  productType: ProductType;
  onProductChange: (p: ProductType) => void;
  garmentColor: string;
  onGarmentColor: (c: string) => void;
  themes: typeof THEMES;
  selectedTheme: string;
  onTheme: (name: string) => void;
  themeSearch: string;
  onThemeSearch: (v: string) => void;
}) {
  const tpl = getProductTemplate(productType);
  return (
    <aside className="fabric-sidebar fabric-leftbar">
      <div className="fabric-left-section">
        <p className="fabric-eyebrow">Product</p>
        <Select value={productType} onValueChange={(v) => onProductChange(v as ProductType)}>
          <SelectTrigger className="fabric-field-select">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            {PRODUCT_TEMPLATES.map((p) => (
              <SelectItem key={p.type} value={p.type}>
                {p.label}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>

      <div className="fabric-left-section">
        <p className="fabric-eyebrow">Garment color</p>
        <div className="fabric-color-row">
          {tpl.colorOptions.map((c) => (
            <button
              key={c}
              type="button"
              className={`fabric-swatch ${c === garmentColor ? "active" : ""}`}
              style={{ background: c }}
              aria-label={`Garment color ${c}`}
              onClick={() => onGarmentColor(c)}
            />
          ))}
        </div>
      </div>

      <div className="fabric-left-section">
        <div className="fabric-section-head">
          <h3>Themes</h3>
        </div>
        <div className="fabric-search">
          <input
            type="search"
            placeholder="Search themes…"
            value={themeSearch}
            onChange={(e) => onThemeSearch(e.target.value)}
          />
        </div>
        <div className="fabric-theme-grid">
          {themes.map((t) => (
            <button
              key={t.name}
              type="button"
              className={`fabric-theme ${selectedTheme === t.name ? "selected" : ""}`}
              onClick={() => onTheme(t.name)}
            >
              <span className="fabric-emoji">{t.emoji}</span>
              <span>{t.name}</span>
            </button>
          ))}
          {!themes.length && (
            <p className="fabric-small-muted" style={{ gridColumn: "1/-1" }}>
              No themes match your search.
            </p>
          )}
        </div>
      </div>

      <div className="fabric-divider" />

      <div className="fabric-left-section">
        <p className="fabric-eyebrow">Design presets</p>
        <div className="fabric-design-cards">
          {DESIGN_PRESETS.map((p) => (
            <button
              key={p.title}
              type="button"
              className="fabric-design-card"
              onClick={() => onTheme(p.category)}
              title={`Add “${p.title}” preset`}
            >
              <div
                className="fabric-design-art"
                style={{ background: p.bg, color: p.fg }}
              >
                {p.emoji}
              </div>
              <p>{p.title}</p>
            </button>
          ))}
        </div>
      </div>
    </aside>
  );
}

/* ------------------------------------------------------------------ */
/* Canvas toolbar                                                       */
/* ------------------------------------------------------------------ */

function CanvasToolbar({
  onAddText,
  onAddRect,
  onAddCircle,
  onUpload,
  onAi,
  onUndo,
  onRedo,
  canUndo,
  canRedo,
  side,
  onFlip,
}: {
  onAddText: () => void;
  onAddRect: () => void;
  onAddCircle: () => void;
  onUpload: () => void;
  onAi: () => void;
  onUndo: () => void;
  onRedo: () => void;
  canUndo: boolean;
  canRedo: boolean;
  side: "Front" | "Back";
  onFlip: () => void;
}) {
  return (
    <div className="fabric-canvas-toolbar">
      <div className="fabric-tool-group">
        <button type="button" className="fabric-iconbtn" onClick={onAddText} title="Add text">
          <Type className="size-4" />
        </button>
        <button type="button" className="fabric-iconbtn" onClick={onAddRect} title="Add rectangle">
          <Square className="size-4" />
        </button>
        <button type="button" className="fabric-iconbtn" onClick={onAddCircle} title="Add circle">
          <CircleIcon className="size-4" />
        </button>
        <button type="button" className="fabric-iconbtn" onClick={onUpload} title="Upload artwork">
          <Upload className="size-4" />
        </button>
        <button type="button" className="fabric-iconbtn fabric-ai-btn" onClick={onAi} title="AI inspiration">
          <Sparkles className="size-4" />
        </button>
        <span className="fabric-toolbar-label">Add element</span>
      </div>

      <div className="fabric-tool-group">
        <button
          type="button"
          className="fabric-iconbtn"
          onClick={onUndo}
          disabled={!canUndo}
          title="Undo (Ctrl+Z)"
        >
          <Undo2 className="size-4" />
        </button>
        <button
          type="button"
          className="fabric-iconbtn"
          onClick={onRedo}
          disabled={!canRedo}
          title="Redo (Ctrl+Shift+Z)"
        >
          <Redo2 className="size-4" />
        </button>
        <span className="fabric-toolbar-label">History</span>
      </div>

      <div className="fabric-tool-group">
        <Button variant="outline" size="sm" className="fabric-btn-ghost" onClick={onFlip}>
          <FlipHorizontal className="size-4" /> Flip to {side === "Front" ? "back" : "front"}
        </Button>
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Canvas area — wraps the CanvasEditor                                 */
/* ------------------------------------------------------------------ */

function CanvasArea({
  productType,
  garmentColor,
  nodes,
  selectedId,
  zoom,
  side,
  onSelect,
  onChange,
  onCommit,
  onTextEditMode,
  textEditId,
  editorRef,
}: {
  productType: ProductType;
  garmentColor: string;
  nodes: DesignNode[];
  selectedId: string | null;
  zoom: number;
  side: "Front" | "Back";
  onSelect: (id: string | null) => void;
  onChange: (id: string, patch: Partial<DesignNode>) => void;
  onCommit: () => void;
  onTextEditMode: (id: string | null) => void;
  textEditId: string | null;
  editorRef: React.MutableRefObject<CanvasEditorHandle | null>;
}) {
  return (
    <div className="fabric-canvas-area">
      <CanvasEditor
        ref={editorRef}
        productType={productType}
        garmentColor={garmentColor}
        nodes={nodes}
        selectedId={selectedId}
        zoom={zoom}
        side={side}
        onSelect={onSelect}
        onChange={onChange}
        onCommit={onCommit}
        onTextEditMode={onTextEditMode}
        textEditId={textEditId}
      />
      <div className="fabric-canvas-tip">
        Click to select · drag to move · double-click text to edit
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Canvas footer — zoom controls                                        */
/* ------------------------------------------------------------------ */

function CanvasFooter({
  zoom,
  onZoomIn,
  onZoomOut,
  onReset,
  productType,
  side,
}: {
  zoom: number;
  onZoomIn: () => void;
  onZoomOut: () => void;
  onReset: () => void;
  productType: ProductType;
  side: "Front" | "Back";
}) {
  return (
    <div className="fabric-canvas-footer">
      <span>
        {productType} · {side} view · 420 × 500 canvas
      </span>
      <div className="fabric-zoom-control">
        <button type="button" onClick={onZoomOut} aria-label="Zoom out">−</button>
        <button type="button" onClick={onReset} className="fabric-zoom-value">
          {Math.round(zoom * 100)}%
        </button>
        <button type="button" onClick={onZoomIn} aria-label="Zoom in">+</button>
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Right panel — properties + layers                                    */
/* ------------------------------------------------------------------ */

function RightPanel({
  selectedNode,
  nodes,
  selectedId,
  onSelect,
  onChange,
  onCommit,
  onDelete,
  onDuplicate,
  onReorder,
  onTextEditMode,
  onStartEditText,
}: {
  selectedNode: DesignNode | null;
  nodes: DesignNode[];
  selectedId: string | null;
  onSelect: (id: string | null) => void;
  onChange: (id: string, patch: Partial<DesignNode>) => void;
  onCommit: () => void;
  onDelete: () => void;
  onDuplicate: () => void;
  onReorder: (dir: "forward" | "backward") => void;
  onTextEditMode: (id: string | null) => void;
  onStartEditText: (id: string) => void;
}) {
  const [tab, setTab] = useState<"properties" | "layers">("properties");

  return (
    <aside className="fabric-sidebar fabric-rightbar">
      <div className="fabric-right-tabs">
        <button
          type="button"
          className={`fabric-right-tab ${tab === "properties" ? "active" : ""}`}
          onClick={() => setTab("properties")}
        >
          Properties
        </button>
        <button
          type="button"
          className={`fabric-right-tab ${tab === "layers" ? "active" : ""}`}
          onClick={() => setTab("layers")}
        >
          Layers
        </button>
      </div>

      {tab === "properties" ? (
        selectedNode ? (
          <PropertiesPanel
            node={selectedNode}
            onChange={onChange}
            onCommit={onCommit}
            onDelete={onDelete}
            onDuplicate={onDuplicate}
            onReorder={onReorder}
            onTextEditMode={onTextEditMode}
            onStartEditText={onStartEditText}
          />
        ) : (
          <EmptyState />
        )
      ) : (
        <LayersList
          nodes={nodes}
          selectedId={selectedId}
          onSelect={onSelect}
        />
      )}
    </aside>
  );
}

function EmptyState() {
  return (
    <div className="fabric-empty-state">
      <Shapes className="size-5 mb-2" style={{ margin: "0 auto" }} />
      Nothing selected. Click an element on the canvas to edit its properties,
      or add a new one from the toolbar.
    </div>
  );
}

function PropertiesPanel({
  node,
  onChange,
  onCommit,
  onDelete,
  onDuplicate,
  onReorder,
  onTextEditMode,
  onStartEditText,
}: {
  node: DesignNode;
  onChange: (id: string, patch: Partial<DesignNode>) => void;
  onCommit: () => void;
  onDelete: () => void;
  onDuplicate: () => void;
  onReorder: (dir: "forward" | "backward") => void;
  onTextEditMode: (id: string | null) => void;
  onStartEditText: (id: string) => void;
}) {
  const update = (patch: Partial<DesignNode>) => {
    onChange(node.id, patch);
  };
  const commitNow = () => onCommit();

  return (
    <div className="fabric-properties">
      <div className="fabric-selected-title">
        {node.kind === "text" ? "Text" : node.kind === "image" ? "Image" : node.kind === "circle" ? "Circle" : "Rectangle"}
        <span className="fabric-badge">{node.name}</span>
      </div>

      {/* common: name + position + rotation + opacity */}
      <div className="fabric-field">
        <Label>Layer name</Label>
        <Input
          value={node.name}
          onChange={(e) => update({ name: e.target.value })}
          onBlur={commitNow}
        />
      </div>

      <div className="fabric-field-row">
        <div className="fabric-field">
          <Label>X</Label>
          <Input
            type="number"
            value={Math.round(node.x)}
            onChange={(e) => update({ x: Number(e.target.value) || 0 })}
            onBlur={commitNow}
          />
        </div>
        <div className="fabric-field">
          <Label>Y</Label>
          <Input
            type="number"
            value={Math.round(node.y)}
            onChange={(e) => update({ y: Number(e.target.value) || 0 })}
            onBlur={commitNow}
          />
        </div>
      </div>

      <div className="fabric-field-row">
        <div className="fabric-field">
          <Label>Rotation</Label>
          <Input
            type="number"
            value={Math.round(node.rotation)}
            onChange={(e) => update({ rotation: Number(e.target.value) || 0 })}
            onBlur={commitNow}
          />
        </div>
        <div className="fabric-field">
          <Label>Opacity</Label>
          <div className="fabric-slider-row">
            <Slider
              value={[Math.round(node.opacity * 100)]}
              max={100}
              step={1}
              onValueChange={(v) => update({ opacity: v[0] / 100 })}
              onValueCommit={commitNow}
            />
            <span className="fabric-slider-value">{Math.round(node.opacity * 100)}%</span>
          </div>
        </div>
      </div>

      {/* type-specific fields */}
      {node.kind === "text" && (
        <TextProperties
          node={node as TextNode}
          update={update}
          commitNow={commitNow}
          onStartEditText={() => onStartEditText(node.id)}
          onTextEditMode={onTextEditMode}
        />
      )}
      {node.kind === "rect" && (
        <RectProperties node={node as RectNode} update={update} commitNow={commitNow} />
      )}
      {node.kind === "circle" && (
        <CircleProperties node={node as CircleNode} update={update} commitNow={commitNow} />
      )}
      {node.kind === "image" && (
        <ImageProperties node={node as ImageNode} update={update} commitNow={commitNow} />
      )}

      <div className="fabric-divider" />

      <div className="fabric-action-stack">
        <div className="fabric-field-row">
          <Button variant="outline" size="sm" onClick={() => onReorder("backward")}>
            <ChevronUp className="size-4" /> Forward
          </Button>
          <Button variant="outline" size="sm" onClick={() => onReorder("forward")}>
            <ChevronDown className="size-4" /> Backward
          </Button>
        </div>
        <Button variant="outline" size="sm" onClick={onDuplicate}>
          <Copy className="size-4" /> Duplicate
        </Button>
        <Button variant="destructive" size="sm" onClick={onDelete}>
          <Trash2 className="size-4" /> Delete element
        </Button>
      </div>
    </div>
  );
}

function TextProperties({
  node,
  update,
  commitNow,
  onStartEditText,
}: {
  node: TextNode;
  update: (p: Partial<DesignNode>) => void;
  commitNow: () => void;
  onStartEditText: () => void;
  onTextEditMode: (id: string | null) => void;
}) {
  const bold = node.fontStyle.includes("bold");
  const italic = node.fontStyle.includes("italic");
  const toggleBold = () => {
    update({ fontStyle: !bold ? "bold italic" : italic ? "italic" : "normal" });
    commitNow();
  };
  const toggleItalic = () => {
    update({ fontStyle: !italic ? `${bold ? "bold " : ""}italic` : bold ? "bold" : "normal" });
    commitNow();
  };
  return (
    <>
      <div className="fabric-field">
        <Label>Text content</Label>
        <Textarea
          value={node.text}
          onChange={(e) => update({ text: e.target.value })}
          onBlur={commitNow}
          className="min-h-[68px]"
        />
      </div>
      <Button variant="outline" size="sm" onClick={onStartEditText} className="mb-3">
        <Type className="size-4" /> Edit on canvas
      </Button>
      <div className="fabric-field-row">
        <div className="fabric-field">
          <Label>Font size</Label>
          <Input
            type="number"
            value={node.fontSize}
            onChange={(e) => update({ fontSize: Number(e.target.value) || 12 })}
            onBlur={commitNow}
          />
        </div>
        <div className="fabric-field">
          <Label>Width</Label>
          <Input
            type="number"
            value={node.width}
            onChange={(e) => update({ width: Number(e.target.value) || 100 })}
            onBlur={commitNow}
          />
        </div>
      </div>
      <div className="fabric-field">
        <Label>Font family</Label>
        <Select
          value={node.fontFamily}
          onValueChange={(v) => {
            update({ fontFamily: v });
            commitNow();
          }}
        >
          <SelectTrigger>
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            {FONT_FAMILY_OPTIONS.map((f) => (
              <SelectItem key={f} value={f}>
                {f}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>
      <div className="fabric-field-row">
        <Button
          variant={bold ? "default" : "outline"}
          size="sm"
          onClick={toggleBold}
          className="flex-1"
        >
          <Bold className="size-4" /> Bold
        </Button>
        <Button
          variant={italic ? "default" : "outline"}
          size="sm"
          onClick={toggleItalic}
          className="flex-1"
        >
          <Italic className="size-4" /> Italic
        </Button>
      </div>
      <div className="fabric-field">
        <Label>Alignment</Label>
        <div className="fabric-field-row">
          {(["left", "center", "right"] as const).map((a) => (
            <Button
              key={a}
              variant={node.align === a ? "default" : "outline"}
              size="sm"
              onClick={() => {
                update({ align: a });
                commitNow();
              }}
              className="flex-1"
            >
              {a}
            </Button>
          ))}
        </div>
      </div>
      <div className="fabric-field">
        <Label>Fill color</Label>
        <div className="fabric-color-row">
          {TEXT_COLOR_SWATCHES.map((c) => (
            <button
              key={c}
              type="button"
              className={`fabric-swatch ${c === node.fill ? "active" : ""}`}
              style={{ background: c }}
              aria-label={`Fill ${c}`}
              onClick={() => {
                update({ fill: c });
                commitNow();
              }}
            />
          ))}
          <input
            type="color"
            value={node.fill}
            onChange={(e) => update({ fill: e.target.value })}
            onBlur={commitNow}
            className="fabric-color-input"
            aria-label="Custom fill color"
          />
        </div>
      </div>
    </>
  );
}

function RectProperties({
  node,
  update,
  commitNow,
}: {
  node: RectNode;
  update: (p: Partial<DesignNode>) => void;
  commitNow: () => void;
}) {
  return (
    <>
      <div className="fabric-field-row">
        <div className="fabric-field">
          <Label>Width</Label>
          <Input
            type="number"
            value={Math.round(node.width * node.scaleX)}
            onChange={(e) => update({ width: Number(e.target.value) || 1, scaleX: 1 })}
            onBlur={commitNow}
          />
        </div>
        <div className="fabric-field">
          <Label>Height</Label>
          <Input
            type="number"
            value={Math.round(node.height * node.scaleY)}
            onChange={(e) => update({ height: Number(e.target.value) || 1, scaleY: 1 })}
            onBlur={commitNow}
          />
        </div>
      </div>
      <ColorField
        label="Fill"
        value={node.fill}
        onChange={(c) => {
          update({ fill: c });
          commitNow();
        }}
      />
      <ColorField
        label="Stroke"
        value={node.stroke}
        onChange={(c) => {
          update({ stroke: c });
          commitNow();
        }}
      />
      <div className="fabric-field">
        <Label>Stroke width</Label>
        <Input
          type="number"
          value={node.strokeWidth}
          onChange={(e) => update({ strokeWidth: Number(e.target.value) || 0 })}
          onBlur={commitNow}
        />
      </div>
      <div className="fabric-field">
        <Label>Corner radius</Label>
        <Input
          type="number"
          value={node.cornerRadius}
          onChange={(e) => update({ cornerRadius: Number(e.target.value) || 0 })}
          onBlur={commitNow}
        />
      </div>
    </>
  );
}

function CircleProperties({
  node,
  update,
  commitNow,
}: {
  node: CircleNode;
  update: (p: Partial<DesignNode>) => void;
  commitNow: () => void;
}) {
  return (
    <>
      <div className="fabric-field">
        <Label>Radius</Label>
        <Input
          type="number"
          value={Math.round(node.radius * node.scaleX)}
          onChange={(e) => update({ radius: Number(e.target.value) || 1, scaleX: 1, scaleY: 1 })}
          onBlur={commitNow}
        />
      </div>
      <ColorField
        label="Fill"
        value={node.fill}
        onChange={(c) => {
          update({ fill: c });
          commitNow();
        }}
      />
      <ColorField
        label="Stroke"
        value={node.stroke}
        onChange={(c) => {
          update({ stroke: c });
          commitNow();
        }}
      />
      <div className="fabric-field">
        <Label>Stroke width</Label>
        <Input
          type="number"
          value={node.strokeWidth}
          onChange={(e) => update({ strokeWidth: Number(e.target.value) || 0 })}
          onBlur={commitNow}
        />
      </div>
    </>
  );
}

function ImageProperties({
  node,
  update,
  commitNow,
}: {
  node: ImageNode;
  update: (p: Partial<DesignNode>) => void;
  commitNow: () => void;
}) {
  return (
    <>
      <div className="fabric-field-row">
        <div className="fabric-field">
          <Label>Width</Label>
          <Input
            type="number"
            value={Math.round(node.width * node.scaleX)}
            onChange={(e) => update({ width: Number(e.target.value) || 1, scaleX: 1 })}
            onBlur={commitNow}
          />
        </div>
        <div className="fabric-field">
          <Label>Height</Label>
          <Input
            type="number"
            value={Math.round(node.height * node.scaleY)}
            onChange={(e) => update({ height: Number(e.target.value) || 1, scaleY: 1 })}
            onBlur={commitNow}
          />
        </div>
      </div>
      <div className="fabric-field">
        <Label>Source</Label>
        <Input value={node.src.slice(0, 60)} readOnly />
      </div>
    </>
  );
}

function ColorField({
  label,
  value,
  onChange,
}: {
  label: string;
  value: string;
  onChange: (c: string) => void;
}) {
  return (
    <div className="fabric-field">
      <Label>{label}</Label>
      <div className="fabric-color-row">
        <input
          type="color"
          value={value}
          onChange={(e) => onChange(e.target.value)}
          className="fabric-color-input"
          aria-label={`${label} color`}
        />
        <Input
          value={value}
          onChange={(e) => onChange(e.target.value)}
          className="fabric-hex-input"
        />
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Layers list                                                          */
/* ------------------------------------------------------------------ */

function LayersList({
  nodes,
  selectedId,
  onSelect,
}: {
  nodes: DesignNode[];
  selectedId: string | null;
  onSelect: (id: string | null) => void;
}) {
  if (!nodes.length) {
    return (
      <div className="fabric-empty-state">
        Your canvas is ready for its first design. Use the toolbar to add text,
        shapes, or artwork.
      </div>
    );
  }
  return (
    <div className="fabric-category-list">
      <p className="fabric-small-muted" style={{ marginBottom: 8 }}>
        {nodes.length} item{nodes.length === 1 ? "" : "s"} · top = front of stack
      </p>
      {[...nodes]
        .map((n, i) => ({ n, i }))
        .reverse()
        .map(({ n }) => (
          <button
            key={n.id}
            type="button"
            className={`fabric-category ${n.id === selectedId ? "active" : ""}`}
            onClick={() => onSelect(n.id)}
          >
            <span className="fabric-cat-icon">
              {n.kind === "text" ? "T" : n.kind === "image" ? "▦" : n.kind === "circle" ? "●" : "■"}
            </span>
            <span className="fabric-cat-label">{n.name || "Artwork"}</span>
            <span className="fabric-count">◉</span>
          </button>
        ))}
    </div>
  );
}
