"use client";

/**
 * Fabric Design Studio — rebuilt to match Kim's fabric_business_workspace.html EXACTLY.
 *
 * Layout (from Kim's HTML):
 * - Topbar (68px): brand "fabric", breadcrumb, Products button, status, Open project, Save design, Save product
 * - Global nav (48px): Dashboard, CRM, Orders, Products, Accounting, Marketplace, Support Desk, Analytics | Design Studio, Settings
 * - Main layout: 248px left sidebar | canvas workspace | 290px right sidebar
 * - Left: tabrow (Designs/Text), design themes grid, design library
 * - Center: canvas-toolbar, canvas-area (Konva), canvas-footer (zoom)
 * - Right: right-tabs (Design/Product), design inspector, product inspector (with PRODUCT SWITCHER)
 *
 * The product switcher is the #productType select in the Product tab.
 * Uses the existing CanvasEditor (react-konva) for the canvas — not rewritten.
 */

import React, { useCallback, useRef, useState } from "react";
import "./studio-fabric.css";
import { CanvasEditor, type CanvasEditorHandle } from "./canvas-editor";
import type { DesignNode } from "@/lib/admin/design-node";
import type { ProductType } from "@/lib/admin/product-templates";

/* ------------------------------------------------------------------ */
/* Theme data — copied from Kim's HTML                                 */
/* ------------------------------------------------------------------ */

const THEMES: [string, string][] = [
  ["💐", "Mother's Day"], ["🎓", "School Spirit"], ["🥂", "Bachelor(ette) Party"],
  ["🕊️", "In Loving Memory"], ["💘", "Valentine's Day"], ["🧶", "Ugly Christmas Sweater"],
  ["🔥", "Trending Now"], ["🦃", "Thanksgiving"], ["🏳️‍🌈", "LGBTQ+"],
  ["🏡", "Family"], ["😂", "Funny"], ["🩺", "Professions"],
  ["🇺🇸", "Patriotism"], ["🏀", "Sports"], ["💚", "Causes & Awareness"],
  ["☀️", "Positive Vibes"], ["✝️", "Faith & Spirituality"], ["🎸", "Hobbies"],
  ["❄️", "Winter Holidays"], ["🎉", "Life Events"], ["🔤", "Typography"],
  ["📍", "Places"], ["🌿", "Nature"], ["📼", "Vintage"],
  ["🦇", "Gothic"], ["🐾", "Pets"], ["🎬", "Pop Culture"],
  ["☕", "Food & Drink"], ["🦋", "Animals"], ["🎨", "Cartoons"],
  ["🌀", "Abstract"], ["👾", "Characters"], ["🎃", "Halloween"],
];

/* Map Kim's HTML product names to our ProductType */
const HTML_TO_PRODUCT: Record<string, ProductType> = {
  "Classic T-shirt": "Classic Tee",
  "Premium Hoodie": "Premium Hoodie",
  "Crewneck Sweatshirt": "Crewneck Sweatshirt",
  "Ceramic Mug": "Ceramic Mug",
  "Tote Bag": "Tote Bag",
  "Poster": "Poster",
};

const PRODUCT_TO_HTML: Record<ProductType, string> = {
  "Classic Tee": "Classic T-shirt",
  "Premium Tee": "Classic T-shirt",
  "Premium Hoodie": "Premium Hoodie",
  "Crewneck Sweatshirt": "Crewneck Sweatshirt",
  "Ceramic Mug": "Ceramic Mug",
  "Tote Bag": "Tote Bag",
  "Poster": "Poster",
};

export default function DesignStudio() {
  /* ---- Studio state ---- */
  const [productType, setProductType] = useState<ProductType>("Classic Tee");
  const [garmentColor, setGarmentColor] = useState("#ffffff");
  const [nodes, setNodes] = useState<DesignNode[]>([]);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [zoom, setZoom] = useState(1);
  const [side, setSide] = useState<"Front" | "Back">("Front");
  const [textEditId, setTextEditId] = useState<string | null>(null);
  const [productName, setProductName] = useState("Untitled project");
  const [saveStatus, setSaveStatus] = useState("All changes saved");

  /* ---- UI state (from Kim's HTML) ---- */
  const [leftTab, setLeftTab] = useState<"designs" | "text">("designs");
  const [rightTab, setRightTab] = useState<"design" | "product">("design");
  const [themeSearch, setThemeSearch] = useState("");
  const [selectedTheme, setSelectedTheme] = useState("Trending Now");
  const [toastMsg, setToastMsg] = useState("");
  const [toastVisible, setToastVisible] = useState(false);

  const editorRef = useRef<CanvasEditorHandle>(null);

  /* ---- Toast ---- */
  const toast = useCallback((msg: string) => {
    setToastMsg(msg);
    setToastVisible(true);
    setTimeout(() => setToastVisible(false), 2400);
  }, []);

  /* ---- Canvas callbacks ---- */
  const handleSelect = useCallback((id: string | null) => setSelectedId(id), []);
  const handleChange = useCallback((id: string, patch: Partial<DesignNode>) => {
    setNodes((prev) => prev.map((n) => (n.id === id ? { ...n, ...patch } as DesignNode : n)));
  }, []);
  const handleCommit = useCallback(() => setSaveStatus("Unsaved changes"), []);
  const handleTextEditMode = useCallback((id: string | null) => setTextEditId(id), []);

  /* ---- Product switcher (Kim's #productType select) ---- */
  const handleProductChange = useCallback((htmlName: string) => {
    const mapped = HTML_TO_PRODUCT[htmlName] || "Classic Tee";
    setProductType(mapped);
    setSaveStatus("Unsaved changes");
  }, []);

  /* ---- Zoom ---- */
  const setCanvasZoom = useCallback((z: number) => {
    setZoom(Math.max(0.65, Math.min(1.35, z)));
  }, []);

  /* ---- Save to cloud (existing API) ---- */
  const saveToCloud = useCallback(async () => {
    try {
      const res = await fetch("/api/admin/designs", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: productName,
          canvas_state: {
            app: "Fabric Design Studio",
            version: 1,
            productName,
            product: productType,
            garmentColor,
            nodes,
          },
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Save failed");
      setSaveStatus("All changes saved");
      toast("Design saved to cloud");
    } catch (e: any) {
      toast("Save failed: " + e.message);
    }
  }, [productName, productType, garmentColor, nodes, toast]);

  /* ---- Save product (existing API) ---- */
  const saveProduct = useCallback(async () => {
    await saveToCloud();
    toast("Product saved");
  }, [saveToCloud, toast]);

  /* ---- Export PNG ---- */
  const exportPNG = useCallback(() => {
    const editor = editorRef.current;
    if (!editor) return;
    const url = editor.exportPNG(3);
    if (!url) { toast("Export failed"); return; }
    const a = document.createElement("a");
    a.href = url;
    a.download = `${productName.replace(/[^a-z0-9_-]+/gi, "_") || "fabric"}-design.png`;
    a.click();
    toast("PNG exported");
  }, [productName, toast]);

  /* ---- Add text ---- */
  const addText = useCallback((text: string, fontFamily = "Space Grotesk", fontSize = 28) => {
    const id = `text-${Date.now()}`;
    const node = {
      id,
      type: "text",
      name: "Text",
      x: 155, y: 225,
      text: text || "Your text",
      fontSize, fontFamily,
      fontStyle: "bold",
      fill: "#202126",
      width: 180,
      rotation: 0,
      opacity: 1,
    } as unknown as DesignNode;
    setNodes((prev) => [...prev, node]);
    setSelectedId(id);
    setSaveStatus("Unsaved changes");
  }, []);

  /* ---- Filtered themes ---- */
  const filteredThemes = THEMES.filter(([_, name]) =>
    name.toLowerCase().includes(themeSearch.toLowerCase())
  );

  /* ---- Selected node for inspector ---- */
  const selectedNode = nodes.find((n) => n.id === selectedId) || null;

  return (
    <>
      {/* ============ TOPBAR (from Kim's HTML) ============ */}
      <header className="topbar">
        <div className="brand"><span className="brandmark">✳</span> fabric</div>
        <div className="crumb"><span>Studio</span> <span style={{ margin: "0 7px", color: "#c4c4cd" }}>/</span> <b>{productName}</b></div>
        <button className="btn btn-ghost btn-sm" title="Open product library">
          <span aria-hidden="true">▤</span> Products
        </button>
        <div className="topspacer"></div>
        <div className="status"><span className="dot"></span><span>{saveStatus}</span></div>
        <button className="btn btn-ghost btn-sm">↥ <span>Open project</span></button>
        <button className="btn btn-ghost btn-sm" onClick={saveToCloud}>↧ <span>Save design</span></button>
        <button className="btn btn-primary btn-sm" onClick={saveProduct}>Save product&nbsp; ↗</button>
      </header>

      {/* ============ GLOBAL NAV (from Kim's HTML) ============ */}
      <nav className="global-nav" aria-label="Main navigation">
        <button>⌂ Dashboard</button>
        <button>♙ CRM</button>
        <button>▣ Orders</button>
        <button>▤ Products</button>
        <button>＄ Accounting</button>
        <button>◇ Marketplace</button>
        <button>✉ Support Desk</button>
        <button>▥ Analytics</button>
        <span className="nav-divider"></span>
        <button className="active">✳ Design Studio</button>
        <button>⚙ Settings</button>
      </nav>

      {/* ============ MAIN 3-COLUMN LAYOUT (from Kim's HTML) ============ */}
      <main className="layout" id="designStudioRoute">
        {/* ---- LEFT SIDEBAR ---- */}
        <aside className="sidebar leftbar">
          <div className="tabrow">
            <button
              className={`tab ${leftTab === "designs" ? "active" : ""}`}
              onClick={() => setLeftTab("designs")}
            >Designs</button>
            <button
              className={`tab ${leftTab === "text" ? "active" : ""}`}
              onClick={() => setLeftTab("text")}
            >Text</button>
          </div>

          {leftTab === "designs" && (
            <section id="designsPanel">
              <div className="left-section">
                <div className="section-head"><h3>Design themes</h3><span className="badge">34 themes</span></div>
                <div className="search"><span>⌕</span><input
                  placeholder="Search themes..."
                  value={themeSearch}
                  onChange={(e) => setThemeSearch(e.target.value)}
                /></div>
                <div className="theme-grid">
                  {filteredThemes.map(([emoji, name]) => (
                    <button
                      key={name}
                      className={`theme ${selectedTheme === name ? "selected" : ""}`}
                      onClick={() => setSelectedTheme(name)}
                    >
                      <span className="emoji">{emoji}</span>
                      <span>{name}</span>
                    </button>
                  ))}
                </div>
              </div>
              <div className="divider"></div>
              <div className="left-section">
                <div className="section-head"><h3>Design library</h3><button className="btn btn-ghost btn-sm">＋ Upload</button></div>
                <div className="search"><span>⌕</span><input placeholder="Search uploaded designs..." /></div>
                <div className="design-cards"></div>
                <button className="btn btn-ghost" style={{ width: "100%", marginTop: 12 }}>✦ Create design with AI</button>
                <p className="small-muted" style={{ marginTop: 9 }}>Your uploaded artwork and generated designs will appear here.</p>
              </div>
            </section>
          )}

          {leftTab === "text" && (
            <section id="textPanel">
              <div className="section-head"><h3>Add typography</h3></div>
              <p className="small-muted">Make it yours with editable text on the canvas.</p>
              <div className="field"><label>Text content</label><input defaultValue="Your design starts here" id="quickText" /></div>
              <button
                className="btn btn-primary"
                style={{ width: "100%" }}
                onClick={() => {
                  const input = document.getElementById("quickText") as HTMLInputElement;
                  addText(input?.value || "Your text");
                }}
              >＋ Add text to canvas</button>
              <div className="divider"></div>
              <p className="eyebrow">Text styles</p>
              <div className="design-cards">
                <div className="design-card" onClick={() => addText("GOOD VIBES ONLY", "Space Grotesk", 30)}>
                  <div className="design-art" style={{ fontSize: 15, fontWeight: 800, letterSpacing: -1 }}>GOOD<br />VIBES ONLY</div><p>Bold statement</p>
                </div>
                <div className="design-card" onClick={() => addText("made with love", "Georgia", 28)}>
                  <div className="design-art" style={{ font: "italic 23px Georgia" }}>made with love</div><p>Classic script</p>
                </div>
                <div className="design-card" onClick={() => addText("EST. 2026", "DM Sans", 25)}>
                  <div className="design-art" style={{ fontSize: 17, letterSpacing: 3 }}>EST. 2026</div><p>Minimal</p>
                </div>
                <div className="design-card" onClick={() => addText("MAIN CHARACTER", "Space Grotesk", 23)}>
                  <div className="design-art" style={{ fontSize: 13, fontWeight: 800 }}>MAIN<br />CHARACTER</div><p>Retro block</p>
                </div>
              </div>
            </section>
          )}
        </aside>

        {/* ---- WORKSPACE (canvas) ---- */}
        <section className="workspace">
          <div className="canvas-toolbar">
            <div className="tool-group">
              <span className="toolbar-label">Canvas</span>
              <button className="iconbtn active" title="Select / move">↖</button>
              <button className="iconbtn" title="Add text" onClick={() => addText("Your text")}>T</button>
              <button className="iconbtn" title="Undo">↶</button>
              <button className="iconbtn" title="Redo">↷</button>
            </div>
            <div className="tool-group">
              <button
                className="btn btn-ghost btn-sm"
                onClick={() => setSide(side === "Front" ? "Back" : "Front")}
              >⇄ Flip to {side === "Front" ? "back" : "front"}</button>
              <button className="iconbtn" title="Add shape">◇</button>
              <button className="iconbtn" title="Export PNG" onClick={exportPNG}>⇩</button>
              <button className="iconbtn" title="Fit to view" onClick={() => setCanvasZoom(1)}>⤢</button>
            </div>
          </div>
          <div className="canvas-area" id="canvasArea">
            <div className="canvas-frame" id="canvasFrame">
              <div className="product-label">{PRODUCT_TO_HTML[productType].toUpperCase()} · {side.toUpperCase()}</div>
              <CanvasEditor
                ref={editorRef}
                productType={productType}
                garmentColor={garmentColor}
                nodes={nodes}
                selectedId={selectedId}
                zoom={zoom}
                side={side}
                onSelect={handleSelect}
                onChange={handleChange}
                onCommit={handleCommit}
                onTextEditMode={handleTextEditMode}
                textEditId={textEditId}
              />
            </div>
            <div className="canvas-tip">✦ Select an element to edit · Drag to reposition · Double-click text to edit</div>
          </div>
          <div className="canvas-footer">
            <span>{PRODUCT_TO_HTML[productType]} · {side} view</span>
            <div className="zoom-control">
              <button onClick={() => setCanvasZoom(zoom - 0.1)} aria-label="Zoom out">−</button>
              <span>{Math.round(zoom * 100)}%</span>
              <button onClick={() => setCanvasZoom(zoom + 0.1)} aria-label="Zoom in">＋</button>
              <button style={{ fontSize: 11 }} onClick={() => setCanvasZoom(1)}>Reset</button>
            </div>
          </div>
        </section>

        {/* ---- RIGHT SIDEBAR ---- */}
        <aside className="sidebar rightbar">
          <div className="right-tabs">
            <button
              className={`right-tab ${rightTab === "design" ? "active" : ""}`}
              onClick={() => setRightTab("design")}
            >Design</button>
            <button
              className={`right-tab ${rightTab === "product" ? "active" : ""}`}
              onClick={() => setRightTab("product")}
            >Product</button>
          </div>

          {rightTab === "design" && (
            <div id="designInspector">
              <div className="section-head"><h3>Customize design</h3><span className="badge">{selectedNode ? "Selected" : "No selection"}</span></div>
              {!selectedNode && (
                <div className="empty-state">Select an element on your canvas to customize its size, color, and position.</div>
              )}
              {selectedNode && (
                <div>
                  <div className="field"><label>Layer name</label><input value={selectedNode.name || "Artwork"} readOnly /></div>
                  <div className="field-row">
                    <div className="field"><label>X position</label><input type="number" value={Math.round(selectedNode.x)} readOnly /></div>
                    <div className="field"><label>Y position</label><input type="number" value={Math.round(selectedNode.y)} readOnly /></div>
                  </div>
                  <div className="field-row">
                    <button className="btn btn-ghost btn-sm" onClick={() => {
                      setNodes((prev) => prev.filter((n) => n.id !== selectedId));
                      setSelectedId(null);
                      setSaveStatus("Unsaved changes");
                    }}>⌫ Delete</button>
                  </div>
                </div>
              )}
              <div className="divider"></div>
              <div className="section-head"><h3>Layers</h3><span className="small-muted">{nodes.length} items</span></div>
              <div className="category-list">
                {nodes.length === 0 && <div className="small-muted">Your canvas is ready for its first design.</div>}
                {[...nodes].reverse().map((n) => (
                  <button
                    key={n.id}
                    className={`category ${n.id === selectedId ? "active" : ""}`}
                    onClick={() => setSelectedId(n.id)}
                  >
                    <span className="cat-icon">{n.kind === "text" ? "T" : "▧"}</span>
                    <span style={{ overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>{n.name || "Artwork"}</span>
                    <span className="count">◉</span>
                  </button>
                ))}
              </div>
            </div>
          )}

          {rightTab === "product" && (
            <div id="productInspector">
              <div className="section-head"><h3>Product setup</h3></div>
              {/* PRODUCT SWITCHER — from Kim's HTML */}
              <div className="field"><label>Product</label>
                <select
                  value={PRODUCT_TO_HTML[productType]}
                  onChange={(e) => handleProductChange(e.target.value)}
                >
                  <option>Classic T-shirt</option>
                  <option>Premium Hoodie</option>
                  <option>Crewneck Sweatshirt</option>
                  <option>Ceramic Mug</option>
                  <option>Tote Bag</option>
                  <option>Poster</option>
                </select>
              </div>
              <div className="field"><label>Garment color</label>
                <div className="color-row">
                  {["#ffffff", "#202126", "#e9d9c4", "#d9e7f4", "#e9d8ed", "#c9e6d7"].map((c) => (
                    <button
                      key={c}
                      className={`swatch ${garmentColor === c ? "active" : ""}`}
                      style={{ background: c }}
                      onClick={() => { setGarmentColor(c); setSaveStatus("Unsaved changes"); }}
                    />
                  ))}
                </div>
              </div>
              <div className="field"><label>Print area</label>
                <select><option>Front center</option><option>Full front</option><option>Left chest</option><option>Back center</option></select>
              </div>
              <div className="field"><label>Project name</label>
                <input value={productName} onChange={(e) => setProductName(e.target.value)} placeholder="Name this design project" />
              </div>
              <div className="field"><label>Product title</label><input defaultValue="My custom design" /></div>
              <div className="field"><label>Retail price (USD)</label><input type="number" min="0" step=".01" defaultValue="24.99" /></div>
              <div className="field"><label>Product category</label>
                <select><option>Apparel</option><option>Home & Living</option><option>Accessories</option><option>Wall Art</option><option>Gifts</option><option>Drinkware</option><option>Other</option></select>
              </div>
              <div className="field"><label>Product description</label>
                <textarea defaultValue="A custom-designed product made just for you." placeholder="Describe the product, materials, fit, and who it's for..." />
              </div>
              <div className="field"><label>Supplier / provider</label>
                <select><option value="printful">Printful</option><option value="gelato">Gelato</option><option value="prodigi">Prodigi</option><option value="gooten">Gooten</option><option value="custom">Custom provider</option></select>
              </div>
              <div className="divider"></div>
              <div className="action-stack">
                <button className="btn btn-primary" onClick={saveProduct}>Save designed product ↗</button>
                <button className="btn btn-ghost" onClick={saveToCloud}>↧ Save to cloud</button>
                <button className="btn btn-ghost" onClick={exportPNG}>⇩ Export PNG</button>
              </div>
            </div>
          )}
        </aside>
      </main>

      {/* Toast */}
      <div className={`toast ${toastVisible ? "show" : ""}`}>{toastMsg}</div>
    </>
  );
}
