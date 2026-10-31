"use client";

/**
 * Publish wizard — CHECKPOINT 1 (stepper shell + Steps 1–2).
 *
 * Wizard #2 in notes/wizard-catalog.md, built under its rules and
 * notes/publish-wizard-spec.md: ONE job (publish this design), ONE
 * decision per step, checks inside the flow in plain language, Back
 * always allowed, and a failing step cannot be passed. The full step
 * list is Product → Artwork & print checks → Collection → Price &
 * details → Destinations → Publish. CP1 makes Steps 1–2 real; Steps
 * 3–6 render as honest "next checkpoint" placeholders inside the
 * stepper — no fake data, no buttons that pretend to work. The Help
 * article (wizard rule 7) and any publish plumbing are CP2: nothing
 * here calls publish.ts, the export path, or the publish API.
 *
 * Launch: the studio's Review tab keeps its status/gates summary and
 * gains one additive button ("Publish wizard — step by step") whose
 * handler saves the current design first, then navigates here with
 * ?designId=<designs id>&catalogProduct=<supplier_catalog_products
 * id>. Direct visits with fewer params degrade honestly: a
 * catalogProduct alone still binds Step 1's product; no params at
 * all shows the plain "no product bound" state. Nothing is invented.
 *
 * Data contracts — the SAME ones the studio itself uses, no parallel
 * reads:
 *   GET /api/admin/designs/<id>
 *     → the saved design row (canvas_state, product_title,
 *       retail_price, category_id, supplier_catalog_product_id,
 *       garment_color, print_file_path) + its printFiles — the exact
 *       record the studio's loadDesign() reopens.
 *   GET /api/admin/studio/catalog/<id>
 *     → one product + variants + the resolved template — the exact
 *       response chooseCatalogProduct() binds in design-studio.tsx.
 *   GET /api/admin/studio/product-stage?catalogProductId=<id>
 *     → the captured supplier stage (supplier_print_specs +
 *       supplier_mockup_templates, each row with captured_at) — the
 *       exact payload loadProductStage() hydrates the canvas with.
 *       404 means "no capture yet", never an error state.
 *
 * Step 1 reads its print area from stageSpecForSide (canvas-editor)
 * over that stage — the same lookup the canvas guide, the exports,
 * and the studio's auditor use. Step 2 reuses the existing checks,
 * never reimplemented math:
 *   - DPI: auditDesign() from lib/fabric/dpi (the production
 *     auditor), run per side against the CAPTURED spec exactly as
 *     design-studio.tsx's audit does (spec override on the template).
 *   - Print-area fit: the CANVAS's own computation, never a
 *     parallel one (CP2a). Per designed side the wizard resolves
 *     the canvas's stage layout — computeStageLayout() from
 *     canvas-editor over the captured stage, with the same design
 *     zone the editor uses (the catalog template's trim) — maps
 *     each saved node's bounds into stage units with
 *     designNodeStageBox(), and tests them with the canvas's
 *     boxSpillsArea() against layout.areaStageRect, the exact rect
 *     and tolerance the live spill warning uses. (CP1 instead ran
 *     preflight's design-units trim test here: different units,
 *     different rect, different tolerance than the canvas, so a
 *     design that fit on the canvas failed this step.) Only where
 *     a side has NO captured template layout — the canvas draws
 *     its standard stage there and runs no spill test — does
 *     runPreflight()'s trim verdict stand in for that side.
 *   - Stored-artwork readiness: runPreflight() from
 *     lib/fabric/preflight against the saved design + the catalog
 *     template; Step 2 consumes its artwork/print issues only (its
 *     title/price/category issues belong to Steps 1/4 and are not
 *     double-gated here). The per-item bounds listed under the fit
 *     check are measured by the same computation that gates it.
 *   - Spec presence: where no captured spec exists the check FAILS
 *     in plain words. Specs are captured ahead of time into Supabase
 *     (publish-wizard-spec data layer); a missing capture is never
 *     papered over with invented numbers, and the template's
 *     standard-stage size is only ever labelled as such.
 */

import { useEffect, useMemo, useRef, useState } from "react";
import {
  boxSpillsArea,
  computeStageLayout,
  designNodeStageBox,
  stageSpecForSide,
  type StageLayout,
} from "../canvas-editor";
import { auditDesign, TARGET_DPI } from "@/lib/fabric/dpi";
import {
  asCanvasStateV2,
  nodeBounds,
  runPreflight,
  type CanvasStateV2,
} from "@/lib/fabric/preflight";
import type { ProductStage } from "@/lib/fabric/product-stage";
import {
  colorNameToHex,
  type ResolvedTemplate,
  type Surface,
} from "@/lib/fabric/templates";
import "./publish-wizard.css";

/** The catalog detail the studio binds — mirrors CatalogDetail in
 *  design-studio.tsx (the chooseCatalogProduct response type). */
interface CatalogDetail {
  product: {
    id: string;
    name: string;
    supplier_name: string | null;
    supplier_slug: string | null;
    category_id: string | null;
    category_name: string | null;
    image_url: string | null;
  };
  variants: {
    id: string;
    external_id: string;
    size: string | null;
    color: string | null;
    price_snapshot: number | null;
  }[];
  template: ResolvedTemplate;
}

/** The slice of the saved design row this wizard reads — the row
 *  GET /api/admin/designs/<id> returns (select *), same fields the
 *  review route's runPreflight consumes server-side. */
interface DesignRow {
  id: string;
  name: string;
  status: string;
  canvas_state: unknown;
  product_title: string | null;
  retail_price: number | string | null;
  category_id: string | null;
  supplier_catalog_product_id: string | null;
  garment_color: string | null;
  print_file_path: string | null;
}

/** One print-file record from the design read (design_files rows). */
interface PrintFileRow {
  id: string;
  placement: string | null;
  width_px: number | null;
  height_px: number | null;
  dpi: number | null;
}

const STEP_LABELS = [
  "Product",
  "Artwork & print checks",
  "Collection",
  "Price & details",
  "Destinations",
  "Publish",
] as const;

type Step = 1 | 2 | 3 | 4 | 5 | 6;

const PLACEHOLDER_COPY: Record<number, { title: string; body: string }> = {
  3: {
    title: "Collection",
    body: "This is where you will choose or create the collection this design is published in — and where publishing a whole collection together will live. The collection check (one supplier per collection) moves here from the Review tab's gate box.",
  },
  4: {
    title: "Price & details",
    body: "This is where the product title, category, and description will be confirmed, and the price set in the owner's order: the supplier's captured cost first, then the suggested selling price, then your final price.",
  },
  5: {
    title: "Destinations",
    body: "This is where you will choose where this publish goes — the storefront, social media, or both — once those choices are wired in.",
  },
  6: {
    title: "Publish",
    body: "This is the finish: a final summary, then Publish itself, ending on the live storefront product page — proof, not a toast. Publishing does not happen from this wizard yet.",
  },
};

interface PrintCheck {
  id: string;
  title: string;
  status: "pass" | "fail" | "note";
  /** Only blocking checks gate Continue (wizard rule: checks inside
   *  the flow; a failing step cannot be passed). */
  blocking: boolean;
  detail: string;
}

function fmtDate(iso: string): string {
  const d = new Date(iso);
  return Number.isNaN(d.getTime())
    ? iso
    : d.toLocaleDateString("en-US", { year: "numeric", month: "long", day: "numeric" });
}

export default function PublishWizard() {
  const [step, setStep] = useState<Step>(1);
  const [busy, setBusy] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [design, setDesign] = useState<DesignRow | null>(null);
  const [designMissing, setDesignMissing] = useState(false);
  const [printFiles, setPrintFiles] = useState<PrintFileRow[]>([]);
  const [catalogDetail, setCatalogDetail] = useState<CatalogDetail | null>(null);
  const [stage, setStage] = useState<ProductStage | null>(null);
  const startedRef = useRef(false);

  /* ---- First load: the studio's own reads, in its own order ---- */
  useEffect(() => {
    if (startedRef.current) return;
    startedRef.current = true;
    (async () => {
      const params = new URLSearchParams(window.location.search);
      const designId = params.get("designId");
      const catalogParam = params.get("catalogProduct");
      try {
        let row: DesignRow | null = null;
        if (designId) {
          const res = await fetch(`/api/admin/designs/${encodeURIComponent(designId)}`);
          const data = await res.json();
          if (!res.ok) throw new Error(data.error || "That design could not be loaded.");
          row = data.design as DesignRow;
          setDesign(row);
          setPrintFiles((data.printFiles ?? []) as PrintFileRow[]);
        } else {
          // Launched without a saved design (e.g. typed URL): Step 1
          // can still show a bound product, Step 2 will say plainly
          // that the design must be saved before checks can run.
          setDesignMissing(true);
        }
        const state = row ? asCanvasStateV2(row.canvas_state) : null;
        const catalogId =
          catalogParam ??
          row?.supplier_catalog_product_id ??
          state?.supplierCatalogProductId ??
          null;
        if (catalogId) {
          const res = await fetch(
            `/api/admin/studio/catalog/${encodeURIComponent(catalogId)}`,
          );
          const data = await res.json();
          if (!res.ok) throw new Error(data.error || "That product could not be loaded.");
          setCatalogDetail(data as CatalogDetail);
          // The stage read mirrors loadProductStage(): a 404 is the
          // honest "no capture yet" state, not a failure.
          try {
            const sres = await fetch(
              `/api/admin/studio/product-stage?catalogProductId=${encodeURIComponent(catalogId)}`,
            );
            if (sres.ok) setStage((await sres.json()) as ProductStage);
            else setStage(null);
          } catch {
            setStage(null);
          }
        }
      } catch (e) {
        setLoadError(
          e instanceof Error
            ? e.message
            : "The design could not be loaded. Check your connection and try again.",
        );
      } finally {
        setBusy(false);
      }
    })();
  }, []);

  const canvasState: CanvasStateV2 | null = useMemo(
    () => (design ? asCanvasStateV2(design.canvas_state) : null),
    [design],
  );
  const sides: Record<Surface, import("@/lib/admin/design-node").DesignNode[]> =
    canvasState?.surfaces ?? { Front: [], Back: [] };
  const designedSides = (Object.keys(sides) as Surface[]).filter(
    (s) => sides[s].length > 0,
  );
  const template = catalogDetail?.template ?? null;

  /* Garment colour: the hex the design was saved with (canvas_state /
   * garment_color — the studio's own saved value). The colour NAME is
   * shown only when one of the product's real variant colours maps to
   * that exact hex through the studio's colorNameToHex — otherwise
   * the hex stands alone; no name is guessed. */
  const garmentHex = canvasState?.garmentColor ?? design?.garment_color ?? null;
  const garmentColorName = useMemo(() => {
    if (!garmentHex || !catalogDetail) return null;
    for (const v of catalogDetail.variants) {
      if (v.color && colorNameToHex(v.color).toLowerCase() === garmentHex.toLowerCase()) {
        return v.color;
      }
    }
    return null;
  }, [garmentHex, catalogDetail]);

  /* Captured specs for the designed sides (stageSpecForSide — the
   * canvas's own lookup), plus the freshness line: the OLDEST
   * captured_at among the specs in use is the honest floor. */
  const sideSpecs = useMemo(() => {
    if (!stage) return [] as { side: Surface; placement: string; spec: ProductStage["specs"][number] }[];
    const out: { side: Surface; placement: string; spec: ProductStage["specs"][number] }[] = [];
    for (const s of designedSides.length ? designedSides : (["Front", "Back"] as Surface[])) {
      const hit = stageSpecForSide(stage, s);
      if (hit) out.push({ side: s, placement: hit.placement, spec: hit.spec });
    }
    return out;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [stage, canvasState]);
  const specsCapturedAt = sideSpecs.length
    ? sideSpecs.map((h) => h.spec.capturedAt).sort()[0]
    : null;

  /* The canvas's stage layout per designed side (CP2a) — the same
   * resolution the editor performs: computeStageLayout over the
   * captured stage with the design zone the editor authors against
   * (templateMeta.stage.trim in canvas-editor). Null for a side
   * with no captured template (or no stage at all): the canvas
   * draws its standard stage there and runs no spill test, so the
   * fit gate falls back to preflight's trim verdict for that side
   * only. One layout map feeds both the fit gate and the per-item
   * bounds panel below, so they can never disagree. */
  const layoutBySide = useMemo(() => {
    const map = new Map<Surface, StageLayout | null>();
    if (!template) return map;
    for (const s of designedSides) {
      map.set(
        s,
        stage ? computeStageLayout(stage, s, template.stage.trim) : null,
      );
    }
    return map;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [stage, template, canvasState]);

  /* ---- Step 2 — the checks (existing logic only) ---- */
  const checks: PrintCheck[] = useMemo(() => {
    const out: PrintCheck[] = [];
    if (!design || designMissing) {
      out.push({
        id: "saved",
        title: "Design is saved",
        status: "fail",
        blocking: true,
        detail:
          "This design has not been saved yet, so there is no artwork on record to check. Go back to the studio, press “Save design”, then open this wizard again from the Review tab.",
      });
      return out;
    }
    if (!canvasState) {
      out.push({
        id: "saved",
        title: "Design opens in the current studio",
        status: "fail",
        blocking: true,
        detail:
          "This design was saved by the older studio, so its artwork cannot be checked here. Reopen it in the Design Studio and save it again, then run this wizard.",
      });
      return out;
    }

    /* Preflight (lib/fabric/preflight) against the saved design +
     * the catalog template — the review route's own check. Step 2
     * consumes its artwork/print issues; title, price, category and
     * product-binding issues belong to Steps 1 and 4. Its fit
     * verdict gates only designed sides with no captured template
     * layout — sides with a layout are gated by the canvas's own
     * spill computation (check 3 below, CP2a). */
    const preflight = template
      ? runPreflight(
          {
            canvas_state: design.canvas_state,
            product_title: design.product_title,
            retail_price:
              design.retail_price != null ? Number(design.retail_price) : null,
            category_id: design.category_id,
            supplier_catalog_product_id: design.supplier_catalog_product_id,
            print_file_path: design.print_file_path,
          },
          template,
        )
      : null;
    const artworkErrors = (preflight?.errors ?? []).filter(
      (i) =>
        i.message.includes("extends outside the print area") ||
        i.message.includes("temporary browser image") ||
        i.message.includes("canvas is empty") ||
        i.message.includes("legacy studio"),
    );

    /* 1 — Captured supplier spec present for every designed side. */
    if (!stage) {
      out.push({
        id: "spec",
        title: "Supplier print spec captured",
        status: "fail",
        blocking: true,
        detail:
          "No print spec has been captured for this product yet, so its print size and sharpness cannot be checked against the supplier's real requirements. Specs are captured ahead of time from the supplier — until that capture exists, this step cannot pass, and no size is guessed here.",
      });
    } else if (designedSides.length === 0) {
      out.push({
        id: "spec",
        title: "Supplier print spec captured",
        status: "pass",
        blocking: true,
        detail: `Captured for ${stage.canonical.name} (${stage.supplier}) — specs captured ${specsCapturedAt ? fmtDate(specsCapturedAt) : "date not recorded"}. There is no artwork yet to measure against it.`,
      });
    } else {
      const missing = designedSides.filter(
        (s) => !stageSpecForSide(stage, s),
      );
      out.push({
        id: "spec",
        title: "Supplier print spec captured",
        status: missing.length ? "fail" : "pass",
        blocking: true,
        detail: missing.length
          ? `A spec is captured for ${sideSpecs.map((h) => `${h.side} (${h.placement})`).join(", ") || "another side"}, but not for ${missing.join(", ")} — specs captured ${specsCapturedAt ? fmtDate(specsCapturedAt) : "date not recorded"}. The missing side cannot be checked, so this step cannot pass yet.`
          : sideSpecs
              .map(
                (h) =>
                  `${h.side} (${h.placement}): ${h.spec.printWidthPx.toLocaleString()}×${h.spec.printHeightPx.toLocaleString()}px at ${h.spec.targetDpi} DPI`,
              )
              .join(" · ") +
            ` — specs captured ${specsCapturedAt ? fmtDate(specsCapturedAt) : "date not recorded"}.`,
      });
    }

    /* 2 — DPI auditor (lib/fabric/dpi auditDesign), per side against
     * the captured spec, exactly as the studio's own audit runs. */
    if (designedSides.length === 0) {
      out.push({
        id: "artwork",
        title: "Artwork on the canvas",
        status: "fail",
        blocking: true,
        detail:
          "The canvas is empty — add artwork in the studio before publishing. There is nothing to print yet.",
      });
      out.push({
        id: "dpi",
        title: "Artwork sharpness (DPI)",
        status: "fail",
        blocking: true,
        detail: "No artwork to measure. Add artwork in the studio first.",
      });
    } else if (!template) {
      out.push({
        id: "dpi",
        title: "Artwork sharpness (DPI)",
        status: "fail",
        blocking: true,
        detail:
          "The product's print template could not be loaded, so sharpness cannot be measured. Go back to Step 1 and confirm the product, or pick the product again in the studio.",
      });
    } else {
      const merged = { worstDpi: null as number | null, failing: [] as { name: string; dpi: number }[], ready: true };
      for (const s of designedSides) {
        const hit = stage ? stageSpecForSide(stage, s) : null;
        const perSide = auditDesign(
          { [s]: sides[s] },
          hit
            ? {
                ...template,
                spec: {
                  ...template.spec,
                  widthPx: hit.spec.printWidthPx,
                  heightPx: hit.spec.printHeightPx,
                  dpi: hit.spec.targetDpi,
                  source: "supplier" as const,
                },
              }
            : template,
        );
        if (perSide.worstDpi != null) {
          merged.worstDpi =
            merged.worstDpi == null
              ? perSide.worstDpi
              : Math.min(merged.worstDpi, perSide.worstDpi);
        }
        merged.failing.push(...perSide.failing);
        merged.ready = merged.ready && perSide.isPrintReady;
      }
      if (merged.worstDpi == null) {
        out.push({
          id: "dpi",
          title: "Artwork sharpness (DPI)",
          status: "pass",
          blocking: true,
          detail:
            "No photo artwork — text and shapes are printed from their outlines, so they are sharp at any size and do not need a DPI check.",
        });
      } else {
        out.push({
          id: "dpi",
          title: "Artwork sharpness (DPI)",
          status: merged.ready ? "pass" : "fail",
          blocking: true,
          detail: merged.ready
            ? `The least sharp picture measures ${merged.worstDpi} DPI against the ${stage ? "captured supplier spec" : "studio's standard stage"} — ${TARGET_DPI} DPI or more is needed to print sharp.`
            : `Too low to print sharp: ${merged.failing.map((f) => `“${f.name}” at ${f.dpi} DPI`).join(", ")}. ${TARGET_DPI} DPI is needed — use a bigger original picture, or make the picture smaller on the product in the studio.`,
        });
      }

      /* 3 — Print-area fit, gated on the CANVAS's own verdict
       * (CP2a): each saved node's box in stage units
       * (designNodeStageBox) tested with boxSpillsArea against the
       * side's captured print-area rect (layout.areaStageRect) —
       * the same rect, units and tolerance as the live spill
       * warning on the canvas. Preflight's trim verdict stands in
       * ONLY for a designed side with no captured template layout
       * (the canvas runs no spill test there); its fit errors for
       * sides WITH a layout are superseded, never double-counted. */
      const fitMessages: string[] = [];
      for (const s of designedSides) {
        const layout = layoutBySide.get(s) ?? null;
        if (!layout) continue;
        for (const n of sides[s]) {
          if (
            boxSpillsArea(
              designNodeStageBox(n, layout),
              layout.areaStageRect,
            )
          ) {
            fitMessages.push(
              `“${n.name}” extends outside the print area on the ${s} — it would be clipped in production.`,
            );
          }
        }
      }
      for (const i of artworkErrors) {
        if (!i.message.includes("extends outside the print area")) continue;
        if (i.surface && layoutBySide.get(i.surface)) continue;
        fitMessages.push(i.message);
      }
      out.push({
        id: "fit",
        title: "Artwork fits the print area",
        status: fitMessages.length ? "fail" : "pass",
        blocking: true,
        detail: fitMessages.length
          ? fitMessages.join(" ")
          : "Every item sits inside the print area — nothing will be clipped off in production.",
      });

      /* 4 — Artwork stored with the design (format readiness). */
      const blobErrors = artworkErrors.filter((i) =>
        i.message.includes("temporary browser image"),
      );
      out.push({
        id: "stored",
        title: "Artwork files are stored",
        status: blobErrors.length ? "fail" : "pass",
        blocking: true,
        detail: blobErrors.length
          ? blobErrors.map((i) => i.message).join(" ")
          : "Every picture in this design is stored with the design, ready to be turned into the print file.",
      });
    }

    /* 5 — Print file on record (informational in CP1: the file is
     * generated during the Publish step in the next checkpoint, so
     * its absence is reported, never hidden — and never blocks). */
    const hasPrintFile = Boolean(design.print_file_path) || printFiles.length > 0;
    out.push({
      id: "printfile",
      title: "Print file",
      status: hasPrintFile ? "pass" : "note",
      blocking: false,
      detail: hasPrintFile
        ? `A print file is already on record for this design${printFiles.length ? ` (${printFiles.length} file${printFiles.length === 1 ? "" : "s"}: ${printFiles.map((f) => `${f.width_px ?? "?"}×${f.height_px ?? "?"}px${f.dpi ? ` at ${f.dpi} DPI` : ""}`).join(", ")})` : ""}.`
        : "No print file has been exported yet. That is expected at this step — the print-ready file (a transparent PNG at full print size, plus the shop mockup) is created during the Publish step, which arrives in the next checkpoint.",
    });

    return out;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [design, designMissing, canvasState, template, stage, printFiles, layoutBySide]);

  const step2Pass = checks.every((c) => !c.blocking || c.status === "pass");

  /* Per-item bounds for the fit panel — measured by the SAME
   * computation that gates the fit check above (CP2a): with a
   * captured layout, the node's stage-units box (designNodeStageBox)
   * against the layout's print-area rect (boxSpillsArea); without
   * one, preflight's nodeBounds against the template trim, matching
   * the fallback gate for that side. */
  const boundsRows = useMemo(() => {
    if (!template) return [];
    const trim = template.stage.trim;
    const rows: { side: Surface; name: string; inside: boolean; text: string }[] = [];
    for (const s of designedSides) {
      const layout = layoutBySide.get(s) ?? null;
      for (const n of sides[s]) {
        if (layout) {
          const box = designNodeStageBox(n, layout);
          const area = layout.areaStageRect;
          rows.push({
            side: s,
            name: n.name,
            inside: !boxSpillsArea(box, area),
            text: `${s}: “${n.name}” — ${Math.round(box.w)}×${Math.round(box.h)} of the ${Math.round(area.width)}×${Math.round(area.height)} print area`,
          });
          continue;
        }
        const b = nodeBounds(n);
        const inside =
          b.x >= trim.x - 1 &&
          b.y >= trim.y - 1 &&
          b.x + b.w <= trim.x + trim.width + 1 &&
          b.y + b.h <= trim.y + trim.height + 1;
        rows.push({
          side: s,
          name: n.name,
          inside,
          text: `${s}: “${n.name}” — ${Math.round(b.w)}×${Math.round(b.h)} of the ${trim.width}×${trim.height} print area`,
        });
      }
    }
    return rows;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [template, canvasState, layoutBySide]);

  /* ---- Stepper header ---- */
  const stepState = (n: number): "done" | "current" | "todo" =>
    n < step ? "done" : n === step ? "current" : "todo";
  /** Clicking a finished step goes back to it (rule 6). */
  const jumpBack = (n: number) => {
    if (n < step) setStep(n as Step);
  };
  const back = () => {
    if (step > 1) setStep((step - 1) as Step);
  };

  return (
    <div className="pw-wrap">
      <div className="pw-head">
        <h1>Publish this design</h1>
        <p>
          Publishing, one step at a time. First we confirm the product, then the
          artwork is checked against the supplier&apos;s real print requirements —
          a step that fails cannot be skipped. Nothing goes on sale until the
          last step, in the next part of this wizard.
        </p>
      </div>

      <ol className="pw-steps" aria-label="Publish steps">
        {STEP_LABELS.map((label, i) => {
          const n = i + 1;
          const state = stepState(n);
          const labelEl = (
            <>
              <span className="pw-step-num" aria-hidden="true">
                {state === "done" ? "✓" : n}
              </span>
              <span className="pw-step-label">{label}</span>
            </>
          );
          return (
            <li
              key={label}
              className={`pw-step ${state}`}
              aria-current={state === "current" ? "step" : undefined}
            >
              {state === "done" ? (
                <button
                  type="button"
                  onClick={() => jumpBack(n)}
                  data-tip={`Go back to the ${label} step.`}
                >
                  {labelEl}
                </button>
              ) : (
                labelEl
              )}
            </li>
          );
        })}
      </ol>

      {loadError && (
        <div className="pw-error" role="alert">
          {loadError} Nothing was changed.{" "}
          <a href="/admin/studio">Go back to the Design Studio</a> and open this
          wizard again from the Review tab.
        </div>
      )}

      {/* ================= STEP 1 — Product ================= */}
      {step === 1 && (
        <section className="pw-panel" aria-label="Step 1: confirm the product">
          <h2>Step 1 of 6 — The product</h2>
          <p className="pw-lede">
            This is the exact product this design is bound to in the studio —
            check it is the right one before anything else. The print area is
            the supplier&apos;s captured size for this product, the same one
            the canvas draws its guides from.
          </p>
          {busy ? (
            <p className="pw-loading">Loading your design…</p>
          ) : !catalogDetail ? (
            <>
              <p className="pw-empty">
                No product is bound to this design yet — there is nothing to
                publish until the design sits on a real product. Go back to
                the Design Studio, pick the product on the Product tab, save
                the design, then open this wizard again from Review &amp;
                publish.
              </p>
              <div className="pw-actions">
                <a
                  className="pw-btn pw-btn-primary"
                  href="/admin/studio"
                  data-tip="Return to the Design Studio to pick the product this design belongs on."
                >
                  ← Back to the Design Studio — pick a product
                </a>
              </div>
            </>
          ) : (
            <>
              <div className="pw-summary">
                {catalogDetail.product.image_url ? (
                  <img src={catalogDetail.product.image_url} alt="" />
                ) : null}
                <dl>
                  <dt>Product</dt>
                  <dd>{catalogDetail.product.name}</dd>
                  <dt>Supplier</dt>
                  <dd>
                    {catalogDetail.product.supplier_name ??
                      stage?.supplier ??
                      "Not recorded for this product"}
                  </dd>
                  <dt>Garment colour</dt>
                  <dd>
                    {garmentHex ? (
                      <>
                        <span
                          className="pw-swatch"
                          style={{ background: garmentHex }}
                          aria-hidden="true"
                        />
                        {garmentColorName ?? garmentHex}
                      </>
                    ) : (
                      "Not set — the studio's default colour applies"
                    )}
                  </dd>
                  <dt>Design</dt>
                  <dd>
                    {design
                      ? `${design.name} (${design.status.replace(/_/g, " ")})`
                      : "Not saved yet — shown from the product link only"}
                  </dd>
                  {(["Front", "Back"] as Surface[]).map((s) => {
                    const hit = stage ? stageSpecForSide(stage, s) : null;
                    return (
                      <div key={s} style={{ display: "contents" }}>
                        <dt>Print area — {s}</dt>
                        <dd>
                          {hit
                            ? `${hit.spec.printWidthPx.toLocaleString()}×${hit.spec.printHeightPx.toLocaleString()}px at ${hit.spec.targetDpi} DPI (${(hit.spec.printWidthPx / hit.spec.targetDpi).toFixed(1)}″ × ${(hit.spec.printHeightPx / hit.spec.targetDpi).toFixed(1)}″) — the supplier's captured spec`
                            : template
                              ? `${template.spec.widthPx.toLocaleString()}×${template.spec.heightPx.toLocaleString()}px at ${template.spec.dpi} DPI — the studio's standard stage size for this kind of product (no supplier spec captured for this side)`
                              : "Not available — no print template could be loaded for this product"}
                        </dd>
                      </div>
                    );
                  })}
                </dl>
              </div>
              {stage && specsCapturedAt && (
                <p className="pw-field-hint">
                  Supplier specs captured {fmtDate(specsCapturedAt)} — checks in
                  the next step run against these captured requirements.
                </p>
              )}
              {!stage && (
                <p className="pw-field-hint">
                  No supplier stage has been captured for this product yet, so
                  the next step&apos;s checks cannot pass until that capture
                  exists — the wizard will say so plainly rather than guess.
                </p>
              )}
              <div className="pw-actions">
                <a
                  className="pw-btn"
                  href="/admin/studio"
                  data-tip="Back to the Design Studio. Nothing here is final until the Publish step."
                >
                  ← Back to the studio
                </a>
                <button
                  type="button"
                  className="pw-btn pw-btn-primary"
                  onClick={() => setStep(2)}
                  data-tip="Continue to Step 2: the artwork and print checks."
                >
                  Continue — check the artwork →
                </button>
              </div>
            </>
          )}
        </section>
      )}

      {/* ================= STEP 2 — Artwork & print checks ================= */}
      {step === 2 && (
        <section className="pw-panel" aria-label="Step 2: artwork and print checks">
          <h2>Step 2 of 6 — Artwork &amp; print checks</h2>
          <p className="pw-lede">
            The sharpness gate lives here — not in a bar over the canvas. Each
            check runs against the supplier&apos;s captured requirements for{" "}
            <b>{catalogDetail?.product.name ?? "this product"}</b>
            {specsCapturedAt ? (
              <> (specs captured {fmtDate(specsCapturedAt)})</>
            ) : null}
            . A check that fails holds this step: fix it in the studio, save,
            and open the wizard again — Continue unlocks when every check
            passes.
          </p>
          {busy ? (
            <p className="pw-loading">Loading the checks…</p>
          ) : (
            <>
              <ul className="pw-checks">
                {checks.map((c) => (
                  <li
                    key={c.id}
                    className={`pw-check pw-check-${c.status === "pass" ? "pass" : c.status === "fail" ? "fail" : "note"}`}
                  >
                    <p className="pw-check-title">
                      {c.status === "pass" ? "✓ PASS" : c.status === "fail" ? "✗ FAIL" : "• NOTE"} — {c.title}
                    </p>
                    <p className="pw-check-detail">{c.detail}</p>
                  </li>
                ))}
              </ul>
              {boundsRows.length > 0 && (
                <ul className="pw-bounds" aria-label="Artwork items measured against the print area">
                  {boundsRows.map((r, i) => (
                    <li key={i}>
                      {r.inside ? "✓" : "✗"} {r.text}
                      {r.inside ? " — inside" : " — spills outside"}
                    </li>
                  ))}
                </ul>
              )}
              {!step2Pass && (
                <div className="pw-note">
                  Continue is locked because a check above failed. The fix
                  happens in the studio (a bigger original picture, artwork
                  moved inside the print area, or the design saved), never by
                  skipping the check.
                </div>
              )}
              <div className="pw-actions">
                <button
                  type="button"
                  className="pw-btn"
                  onClick={back}
                  data-tip="Go back to Step 1. Nothing is final until the Publish step."
                >
                  ← Back
                </button>
                <a
                  className="pw-btn"
                  href="/admin/studio"
                  data-tip="Open the Design Studio to fix the artwork, then return here from the Review tab."
                >
                  Fix it in the studio
                </a>
                <button
                  type="button"
                  className="pw-btn pw-btn-primary"
                  disabled={!step2Pass}
                  onClick={() => setStep(3)}
                  data-tip="Continue to Step 3: the collection. Locked until every print check passes."
                >
                  Continue — collection →
                </button>
              </div>
            </>
          )}
        </section>
      )}

      {/* ================= STEPS 3–6 — next-checkpoint placeholders ================= */}
      {step >= 3 && (
        <section
          className="pw-panel"
          aria-label={`Step ${step}: ${STEP_LABELS[step - 1]}`}
        >
          <h2>
            Step {step} of 6 — {PLACEHOLDER_COPY[step].title}
          </h2>
          <p className="pw-lede">{PLACEHOLDER_COPY[step].body}</p>
          <p className="pw-empty">
            This step is coming in the next checkpoint of the Publish wizard.
            Steps 1 and 2 — the product confirmation and the print checks —
            are the working steps today; nothing on this step is wired up
            yet, and nothing has been published.
          </p>
          <div className="pw-actions">
            <button
              type="button"
              className="pw-btn"
              onClick={back}
              data-tip="Go back one step. Nothing is final until the Publish step."
            >
              ← Back
            </button>
            <a
              className="pw-btn"
              href="/admin/studio"
              data-tip="Return to the Design Studio."
            >
              Back to the studio
            </a>
          </div>
        </section>
      )}
    </div>
  );
}
