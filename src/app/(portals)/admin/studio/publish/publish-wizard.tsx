"use client";

/**
 * Publish wizard — CP1/CP2a (Steps 1–2) + CP2b (Steps 3–6).
 *
 * Wizard #2 in notes/wizard-catalog.md, built under its rules and
 * notes/publish-wizard-spec.md: ONE job (publish this design), ONE
 * decision per step, checks inside the flow in plain language, Back
 * always allowed, and a failing step cannot be passed. The full step
 * list is Product → Artwork & print checks → Collection → Price &
 * details → Destinations → Publish.
 *
 * CP2b wiring (all underneath the CP1 shell; Steps 1–2 unchanged
 * except the additive reads/writes below):
 *   Step 3 — collections from GET /api/admin/collections (create via
 *     its POST), Rule A checked EXACTLY as the studio checks it
 *     (GET /api/admin/collections/[id]/designs + POST
 *     /api/admin/collections/builder/conflicts), the choice saved
 *     through PUT /api/admin/designs/[id], and a publish-as-
 *     collection option that Step 6 fires through POST
 *     /api/admin/collections/[id]/publish (the existing collection
 *     publish path in lib/fabric/publish).
 *   Step 4 — title / category / description edited on the design
 *     (same PUT; categories from GET /api/admin/categories, the
 *     studio's own picker source) and the price block in the owner's
 *     order: captured cost from supplier_product_costs via GET
 *     /api/admin/studio/supplier-options (the New Design wizard's
 *     cost read — cost + last-checked stamp, null when uncaptured)
 *     → suggested price = cost / (1 − target margin), the margin an
 *     editable field → the final editable retail price.
 *   Step 5 — destinations (storefront / social / both) with the
 *     social state read from GET
 *     /api/admin/integrations/social/accounts: only accounts whose
 *     status is "connected" can be picked, and with none connected
 *     the social choices cannot be passed — no fake dispatch.
 *   Step 6 — Publish fires through the EXISTING publish path: the
 *     review lifecycle (submit → approve → publish) over POST
 *     /api/admin/designs/[id]/review — the same calls the studio's
 *     Review tab makes into lib/fabric/publish — or the collection
 *     publish above. Rule B print-file exports stay where they live
 *     (the canvas editor's exportPrintFiles, which needs the live
 *     canvas): this wizard never reimplements them, and Step 6 shows
 *     the print-file state of record before publishing. A chosen
 *     social destination dispatches after the storefront publish
 *     through POST /api/admin/integrations/social/posts (the Share
 *     composer's own API). The flow ends on the LIVE storefront
 *     product URL returned by the publish call — proof, not a toast.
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
import type { ProductStage, SupplierOptions } from "@/lib/fabric/product-stage";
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
  description: string | null;
  retail_price: number | string | null;
  category_id: string | null;
  collection_id: string | null;
  supplier_catalog_product_id: string | null;
  garment_color: string | null;
  print_file_path: string | null;
  mockup_path: string | null;
  published_product_id: string | null;
}

/** One row of GET /api/admin/collections (folders with live counts). */
interface CollectionRow {
  id: string;
  name: string;
  slug: string;
  design_count: number;
  product_count: number;
}

/** One row of GET /api/admin/categories — the flat taxonomy_nodes
 *  list the studio's own category picker reads. */
interface CategoryRow {
  id: string;
  parent_id: string | null;
  name: string;
  display_name: string | null;
  depth: number | string | null;
}

/** One row of GET /api/admin/integrations/social/accounts. */
interface SocialAccount {
  id: string;
  network: string;
  handle: string | null;
  display_name: string | null;
  status: string;
}

/** What Step 6 shows when publishing finishes: the proof. */
interface PublishProof {
  productUrl: string | null;
  productId: string | null;
  variantCount: number | null;
  alreadyPublished: boolean;
  collection: {
    name: string;
    items: { designId: string; productId: string }[];
  } | null;
  social: { attempted: boolean; ok: boolean; text: string } | null;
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

/** Session snapshot of every step's choices (Defect A fix). Step
 *  state used to live ONLY in this component's useState, and Step
 *  5's choices were never saved anywhere at all — Steps 3 and 4 PUT
 *  their fields to the design, Step 5's Continue was a bare
 *  setStep(6). Any remount of this ssr:false component (browser
 *  back/forward, a workspace-tab frame reload) therefore destroyed
 *  the session's choices, and the load effect below unconditionally
 *  re-derived its defaults from the saved row, so the user's actual
 *  choices could never come back. The snapshot is written on every
 *  change and read BEFORE any default is applied, so Back/forward
 *  navigation — in-session or across a remount — preserves the
 *  user's choices for the whole wizard session. It is cleared when
 *  a publish completes. */
interface WizardSessionSnapshot {
  step?: number;
  collectionChoice?: string;
  publishAsCollection?: boolean;
  title?: string;
  description?: string;
  categoryId?: string;
  marginPct?: string;
  finalPrice?: string;
  destination?: "storefront" | "both" | "social";
  caption?: string;
  socialTargets?: Record<string, string>;
}

const wizardSessionKey = (id: string | null | undefined) =>
  `publish-wizard-session:${id ?? "unbound"}`;

function readWizardSession(
  id: string | null | undefined,
): WizardSessionSnapshot | null {
  try {
    const raw = sessionStorage.getItem(wizardSessionKey(id));
    return raw ? (JSON.parse(raw) as WizardSessionSnapshot) : null;
  } catch {
    return null;
  }
}

type Step = 1 | 2 | 3 | 4 | 5 | 6;

function fmtMoney(n: number): string {
  return `$${n.toFixed(2)}`;
}

function fmtDateTime(iso: string): string {
  const d = new Date(iso);
  return Number.isNaN(d.getTime())
    ? iso
    : d.toLocaleDateString("en-US", { year: "numeric", month: "long", day: "numeric" });
}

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
  /* Set once the first load has applied the session snapshot / row
   * defaults — the persist effect below stays silent until then, so
   * it can never overwrite a stored snapshot with initial defaults. */
  const sessionReadyRef = useRef(false);

  /* ---- CP2b reference data + step state (Steps 3–6) ---- */
  const [collections, setCollections] = useState<CollectionRow[]>([]);
  const [categories, setCategories] = useState<CategoryRow[]>([]);
  const [supplierOptions, setSupplierOptions] = useState<SupplierOptions | null>(null);
  const [supplierOptionsFailed, setSupplierOptionsFailed] = useState(false);
  const [socialAccounts, setSocialAccounts] = useState<SocialAccount[]>([]);
  /* Step 3 */
  const [collectionChoice, setCollectionChoice] = useState("");
  const [newCollectionName, setNewCollectionName] = useState("");
  const [creatingCollection, setCreatingCollection] = useState(false);
  const [publishAsCollection, setPublishAsCollection] = useState(false);
  const [collectionLock, setCollectionLock] = useState<{
    lockedSupplier: string;
    ownSupplier: string;
  } | null>(null);
  const [collectionCheckBusy, setCollectionCheckBusy] = useState(false);
  const [collectionMembers, setCollectionMembers] = useState<
    { id: string; name: string }[]
  >([]);
  /* Step 4 */
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [categoryId, setCategoryId] = useState("");
  const [marginPct, setMarginPct] = useState("40");
  const [finalPrice, setFinalPrice] = useState("");
  /* Step 5 */
  const [destination, setDestination] = useState<"storefront" | "both" | "social">(
    "storefront",
  );
  const [caption, setCaption] = useState("");
  const [socialTargets, setSocialTargets] = useState<Record<string, string>>({});
  /* Shared step plumbing + Step 6 */
  const [stepBusy, setStepBusy] = useState(false);
  const [stepError, setStepError] = useState<string | null>(null);
  const [publishError, setPublishError] = useState<string | null>(null);
  const [proof, setProof] = useState<PublishProof | null>(null);

  /* ---- First load: the studio's own reads, in its own order ---- */
  useEffect(() => {
    if (startedRef.current) return;
    startedRef.current = true;
    (async () => {
      const params = new URLSearchParams(window.location.search);
      const designId = params.get("designId");
      const catalogParam = params.get("catalogProduct");
      /* The session snapshot is read FIRST, before any default is
       * applied: where a snapshot exists its values — the user's
       * own choices from earlier in this wizard session — win over
       * the saved row's defaults for every field it covers. */
      const snapshot = readWizardSession(designId);
      try {
        let row: DesignRow | null = null;
        if (designId) {
          const res = await fetch(`/api/admin/designs/${encodeURIComponent(designId)}`);
          const data = await res.json();
          if (!res.ok) throw new Error(data.error || "That design could not be loaded.");
          row = data.design as DesignRow;
          setDesign(row);
          setPrintFiles((data.printFiles ?? []) as PrintFileRow[]);
          /* CP2b form defaults — the design's own saved values (wizard
           * rule 3: defaults come from real data; she confirms more
           * than she types). */
          setTitle(snapshot?.title ?? row.product_title ?? row.name ?? "");
          setDescription(snapshot?.description ?? row.description ?? "");
          setFinalPrice(
            snapshot?.finalPrice ??
              (row.retail_price != null ? String(Number(row.retail_price)) : ""),
          );
          setCollectionChoice(snapshot?.collectionChoice ?? row.collection_id ?? "");
          if (snapshot?.categoryId) setCategoryId(snapshot.categoryId);
          else if (row.category_id) setCategoryId(row.category_id);
          if (snapshot) {
            if (snapshot.publishAsCollection != null) {
              setPublishAsCollection(snapshot.publishAsCollection);
            }
            if (snapshot.marginPct) setMarginPct(snapshot.marginPct);
            if (snapshot.destination) setDestination(snapshot.destination);
            if (snapshot.socialTargets) setSocialTargets(snapshot.socialTargets);
          }
          setCaption(
            snapshot?.caption ??
              `New in the shop: ${(row.product_title ?? row.name ?? "a new design").trim()} — made to order, made to mean something.`,
          );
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
          if (!snapshot?.categoryId && !row?.category_id && data.product?.category_id) {
            setCategoryId(data.product.category_id);
          }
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
        /* CP2b reference data — the same endpoints the studio and
         * the integrations pages read. Each fetch fails soft: an
         * empty result renders as its step's plain "nothing here
         * yet" state, never as invented data. */
        try {
          const r = await fetch("/api/admin/collections");
          if (r.ok) {
            const d = await r.json();
            setCollections((d.collections ?? []) as CollectionRow[]);
          }
        } catch {
          /* Step 3 shows its empty state. */
        }
        try {
          const r = await fetch("/api/admin/categories");
          if (r.ok) {
            const d = await r.json();
            setCategories((d.categories ?? []) as CategoryRow[]);
          }
        } catch {
          /* Step 4 says plainly that no categories loaded. */
        }
        try {
          const r = await fetch("/api/admin/integrations/social/accounts");
          if (r.ok) {
            const d = await r.json();
            setSocialAccounts((d.accounts ?? []) as SocialAccount[]);
          }
        } catch {
          /* Step 5 shows the not-connected state. */
        }
        if (catalogId) {
          try {
            const r = await fetch(
              `/api/admin/studio/supplier-options?catalogProductId=${encodeURIComponent(catalogId)}`,
            );
            if (r.ok) setSupplierOptions((await r.json()) as SupplierOptions);
            else setSupplierOptionsFailed(true);
          } catch {
            setSupplierOptionsFailed(true);
          }
        }
        /* Restore the session's step LAST, after every read the
         * step's checks depend on, then open the persist gate. */
        if (snapshot?.step && snapshot.step >= 1 && snapshot.step <= 6) {
          setStep(snapshot.step as Step);
        }
        sessionReadyRef.current = true;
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

  /* Persist every step's choices on every change (Defect A fix) —
   * the snapshot the load effect reads back before applying any
   * default, so a remount mid-session returns the user to the step
   * they were on with their choices intact. */
  useEffect(() => {
    if (!sessionReadyRef.current) return;
    try {
      const snapshot: WizardSessionSnapshot = {
        step,
        collectionChoice,
        publishAsCollection,
        title,
        description,
        categoryId,
        marginPct,
        finalPrice,
        destination,
        caption,
        socialTargets,
      };
      sessionStorage.setItem(wizardSessionKey(design?.id), JSON.stringify(snapshot));
    } catch {
      /* Session storage unavailable — the in-memory state above
       * still holds every choice for this mount. */
    }
  }, [
    step,
    collectionChoice,
    publishAsCollection,
    title,
    description,
    categoryId,
    marginPct,
    finalPrice,
    destination,
    caption,
    socialTargets,
    design,
  ]);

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

  /* The studio link that carries THIS design back with it ("Fix it
   * in the studio", Step 2): the wizard was itself launched with
   * ?designId=&catalogProduct=, and those exact params go back on
   * the studio URL — the design's id from the loaded design row,
   * the product's from the loaded catalog detail (falling back to
   * the design row's own binding). The studio's deep-link handoff
   * reads catalogProduct to bind the product and designId to reopen
   * the saved design through loadDesign — without them the link
   * landed on an empty canvas and the design could only be
   * recovered through Open project. */
  const studioHref = (() => {
    const q = new URLSearchParams();
    if (design?.id) q.set("designId", design.id);
    const catalogId =
      catalogDetail?.product.id ?? design?.supplier_catalog_product_id ?? null;
    if (catalogId) q.set("catalogProduct", catalogId);
    const qs = q.toString();
    return qs ? `/admin/studio?${qs}` : "/admin/studio";
  })();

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
        : "No print file has been exported yet. That is expected at this step — the print-ready file (a transparent PNG at full print size, plus the shop mockup) is rendered from the canvas in the studio, and Step 6 shows this state again before you publish.",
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

  /* ================= CP2b — Steps 3–6 plumbing ================= */

  /* The locked supplier's captured cost (Step 4's price block): the
   * supplier-options row for THIS design's supplier — the stage's
   * supplier first, then the catalog row's own supplier. Costs come
   * only from supplier_product_costs (via the supplier-options API);
   * a null cost is shown as "price not captured yet", never filled
   * in from the variants' price snapshots or any other number. */
  const lockedOption = useMemo(() => {
    if (!supplierOptions) return null;
    const slug = (
      stage?.supplier ??
      catalogDetail?.product.supplier_slug ??
      ""
    ).toLowerCase();
    return (
      supplierOptions.options.find((o) => o.supplier.toLowerCase() === slug) ??
      supplierOptions.options.find((o) => o.isOwnSupplier) ??
      null
    );
  }, [supplierOptions, stage, catalogDetail]);
  const capturedCost = lockedOption?.cost ?? null;
  const marginNum = Number(marginPct);
  const suggestedPrice =
    capturedCost &&
    Number.isFinite(marginNum) &&
    marginNum >= 0 &&
    marginNum < 100
      ? capturedCost.minBaseCostUsd / (1 - marginNum / 100)
      : null;
  const finalPriceNum = Number(finalPrice);

  /* Category paths (Step 4): walk the flat taxonomy list's parent
   * chain so the chosen shelf reads as a path, e.g. "Clothing ›
   * T-Shirts". */
  const categoryById = useMemo(
    () => new Map(categories.map((c) => [c.id, c])),
    [categories],
  );
  const categoryPath = (id: string): string => {
    const parts: string[] = [];
    const seen = new Set<string>();
    let cur = categoryById.get(id);
    while (cur && !seen.has(cur.id)) {
      seen.add(cur.id);
      parts.unshift(cur.display_name ?? cur.name);
      cur = cur.parent_id ? categoryById.get(cur.parent_id) : undefined;
    }
    return parts.join(" › ");
  };
  const selectedCollection = collections.find((c) => c.id === collectionChoice);

  /* Rule A (Step 3) — the studio's own check, the studio's own
   * endpoints: the target collection's member designs plus this one,
   * grouped by supplier through the builder conflicts report. More
   * than one supplier group = locked, and the warning NAMES both
   * suppliers, exactly as the studio's gate box does. The report's
   * groups also carry the member names the step lists. */
  useEffect(() => {
    let cancelled = false;
    (async () => {
      if (!collectionChoice || !design || !catalogDetail) {
        setCollectionLock(null);
        setCollectionMembers([]);
        return;
      }
      setCollectionCheckBusy(true);
      try {
        const mRes = await fetch(
          `/api/admin/collections/${encodeURIComponent(collectionChoice)}/designs`,
        );
        const mData = await mRes.json();
        const memberIds: string[] = (mData.designIds ?? []).filter(
          (id: string) => id !== design.id,
        );
        const cRes = await fetch("/api/admin/collections/builder/conflicts", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ designIds: [...memberIds, design.id] }),
        });
        const report = await cRes.json();
        if (cancelled) return;
        const groups: any[] = report.groups ?? [];
        const members: { id: string; name: string }[] = [];
        for (const g of groups) {
          (g.design_ids as string[]).forEach((id, i) => {
            if (id !== design.id) {
              members.push({ id, name: g.design_names[i] ?? "A design" });
            }
          });
        }
        for (const u of report.unknownSupplier ?? []) {
          if (u.id !== design.id) members.push({ id: u.id, name: u.name });
        }
        setCollectionMembers(members);
        if (groups.length > 1) {
          const ownGroup = groups.find((g) => g.design_ids.includes(design.id));
          const locked = groups.find((g) => g !== ownGroup) ?? groups[0];
          setCollectionLock({
            lockedSupplier: locked.supplier_name,
            ownSupplier:
              ownGroup?.supplier_name ??
              catalogDetail.product.supplier_name ??
              "another supplier",
          });
        } else {
          setCollectionLock(null);
        }
      } catch {
        if (!cancelled) {
          setCollectionLock(null);
          setCollectionMembers([]);
        }
      } finally {
        if (!cancelled) setCollectionCheckBusy(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [collectionChoice, design, catalogDetail]);

  const step3Pass = !collectionLock && !collectionCheckBusy;
  const step4Pass =
    title.trim().length > 0 &&
    categoryId !== "" &&
    Number.isFinite(finalPriceNum) &&
    finalPriceNum > 0;

  const connectedAccounts = socialAccounts.filter(
    (a) => a.status === "connected",
  );
  const socialChosen = destination !== "storefront";
  const chosenTargets = Object.entries(socialTargets).map(
    ([network, accountId]) => ({ network, accountId: accountId || null }),
  );
  /* A social post links to the live product page, so "social only"
   * needs this design already live — or going live as a collection
   * in this same run. Anything else would dispatch a post with no
   * product to point at. */
  const socialOnlyBlocked =
    destination === "social" &&
    !design?.published_product_id &&
    !(publishAsCollection && collectionChoice);
  const step5Pass =
    (!socialChosen || chosenTargets.length > 0) && !socialOnlyBlocked;

  /** Save fields onto the design through its own PUT (the studio's
   *  save contract) — Steps 3 and 4 persist before advancing, so
   *  the publish in Step 6 reads exactly what these steps showed. */
  const saveDesignFields = async (patch: Record<string, unknown>) => {
    if (!design) throw new Error("This design has not been saved yet.");
    const res = await fetch(
      `/api/admin/designs/${encodeURIComponent(design.id)}`,
      {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(patch),
      },
    );
    if (!res.ok) {
      const d = await res.json().catch(() => ({}));
      throw new Error(d.error || "The change could not be saved.");
    }
  };

  const createCollection = async () => {
    const name = newCollectionName.trim();
    if (!name) return;
    setCreatingCollection(true);
    setStepError(null);
    try {
      const res = await fetch("/api/admin/collections", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ name }),
      });
      const d = await res.json().catch(() => ({}));
      if (!res.ok) throw new Error(d.error || "The collection could not be created.");
      const col = d.collection as { id: string; name: string; slug: string };
      setCollections((prev) => [
        { ...col, design_count: 0, product_count: 0 },
        ...prev,
      ]);
      setCollectionChoice(col.id);
      setNewCollectionName("");
    } catch (e) {
      setStepError(
        e instanceof Error ? e.message : "The collection could not be created.",
      );
    } finally {
      setCreatingCollection(false);
    }
  };

  const continueFromStep3 = async () => {
    setStepError(null);
    setStepBusy(true);
    try {
      if (design && (design.collection_id ?? "") !== collectionChoice) {
        await saveDesignFields({ collection_id: collectionChoice || null });
        setDesign({ ...design, collection_id: collectionChoice || null });
      }
      setStep(4);
    } catch (e) {
      setStepError(
        e instanceof Error ? e.message : "The collection could not be saved.",
      );
    } finally {
      setStepBusy(false);
    }
  };

  const continueFromStep4 = async () => {
    setStepError(null);
    setStepBusy(true);
    try {
      await saveDesignFields({
        product_title: title.trim(),
        description: description.trim() || null,
        retail_price: finalPriceNum,
        category_id: categoryId,
      });
      if (design) {
        setDesign({
          ...design,
          product_title: title.trim(),
          description: description.trim() || null,
          retail_price: finalPriceNum,
          category_id: categoryId,
        });
      }
      setStep(5);
    } catch (e) {
      setStepError(
        e instanceof Error ? e.message : "The details could not be saved.",
      );
    } finally {
      setStepBusy(false);
    }
  };

  /* Step 6 — Publish through the EXISTING publish path. Single
   * design: the review lifecycle the studio's Review tab drives
   * (submit → approve → publish over /api/admin/designs/[id]/review,
   * into lib/fabric/publish's publishDesign). Collection: POST
   * /api/admin/collections/[id]/publish (publishCollection). Social:
   * the Share composer's posts API, after the storefront publish,
   * only to the accounts Step 5 picked. Rule B print-file exports
   * are NOT reimplemented here — they are rendered by the studio's
   * canvas editor; Step 6 reports the print-file state of record
   * instead of pretending to create one. */
  const runPublish = async () => {
    if (!design) return;
    setPublishError(null);
    setStepBusy(true);
    try {
      let productId: string | null = design.published_product_id ?? null;
      let productUrl: string | null = productId ? `/product/${productId}` : null;
      let variantCount: number | null = null;
      let already = design.status === "published" && Boolean(productId);
      let collectionResult: PublishProof["collection"] = null;

      if (publishAsCollection && collectionChoice) {
        const res = await fetch(
          `/api/admin/collections/${encodeURIComponent(collectionChoice)}/publish`,
          {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({}),
          },
        );
        const d = await res.json().catch(() => ({}));
        if (!res.ok) {
          throw new Error(
            d.message || d.error || "The collection could not be published.",
          );
        }
        collectionResult = {
          name: d.collection?.name ?? selectedCollection?.name ?? "Collection",
          items: (d.items ?? []) as { designId: string; productId: string }[],
        };
        const mine = collectionResult.items.find((i) => i.designId === design.id);
        if (mine) {
          productId = mine.productId;
          productUrl = `/product/${mine.productId}`;
        }
        already = false;
      } else if (!already) {
        let status = design.status;
        const lifecycleCall = async (action: string) => {
          const res = await fetch(
            `/api/admin/designs/${encodeURIComponent(design.id)}/review`,
            {
              method: "POST",
              headers: { "Content-Type": "application/json" },
              body: JSON.stringify({ action }),
            },
          );
          const d = await res.json().catch(() => ({}));
          if (!res.ok) {
            if (Array.isArray(d.preflight?.errors) && d.preflight.errors.length) {
              throw new Error(
                `The review check failed: ${d.preflight.errors
                  .map((i: any) => i.message)
                  .join(" ")}`,
              );
            }
            throw new Error(d.error || `Could not ${action} this design.`);
          }
          return d;
        };
        if (status === "draft" || status === "publish_failed") {
          await lifecycleCall("submit");
          status = "needs_review";
        }
        if (status === "needs_review") {
          await lifecycleCall("approve");
          status = "ready_to_publish";
        }
        if (status === "ready_to_publish") {
          const d = await lifecycleCall("publish");
          productId = d.productId ?? productId;
          productUrl = d.url ?? productUrl;
          variantCount =
            typeof d.variantCount === "number" ? d.variantCount : null;
          status = "published";
        }
        if (status !== "published") {
          throw new Error(
            `This design is “${status.replace(/_/g, " ")}” and cannot be published from here. Open it in the studio's Review tab to move it forward.`,
          );
        }
        setDesign({ ...design, status, published_product_id: productId });
      }

      let social: PublishProof["social"] = null;
      if (socialChosen && chosenTargets.length) {
        if (!productId || !productUrl) {
          social = {
            attempted: false,
            ok: false,
            text: "The social post was not sent: there is no live product page for it to link to yet.",
          };
        } else {
          try {
            const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
            const mediaUrls =
              design.mockup_path && supabaseUrl
                ? [
                    `${supabaseUrl}/storage/v1/object/public/design-files/${design.mockup_path}`,
                  ]
                : catalogDetail?.product.image_url
                  ? [catalogDetail.product.image_url]
                  : [];
            const res = await fetch("/api/admin/integrations/social/posts", {
              method: "POST",
              headers: { "Content-Type": "application/json" },
              body: JSON.stringify({
                caption: caption.trim(),
                mediaUrls,
                productId,
                productUrl,
                targets: chosenTargets,
                publishNow: true,
              }),
            });
            const d = await res.json().catch(() => ({}));
            if (!res.ok) throw new Error(d.error || "The post could not be created.");
            const post = d.post;
            social =
              post?.status === "published"
                ? {
                    attempted: true,
                    ok: true,
                    text: `Posted live to ${chosenTargets.map((t) => t.network).join(", ")}.`,
                  }
                : {
                    attempted: true,
                    ok: false,
                    text: `The post was created but did not go live${post?.error ? `: ${post.error}` : "."} See Calendar & queue for the per-network detail.`,
                  };
          } catch (e) {
            social = {
              attempted: true,
              ok: false,
              text: `The social post failed: ${e instanceof Error ? e.message : "unknown error"}`,
            };
          }
        }
      }

      if (!productUrl && !collectionResult) {
        throw new Error(
          "Publishing finished without a product page to show. Check the Products list before trying again — nothing here is claimed live without its page.",
        );
      }
      setProof({
        productUrl,
        productId,
        variantCount,
        alreadyPublished: already,
        collection: collectionResult,
        social,
      });
      /* Published — the session's choices have done their job; a
       * future wizard visit for this design starts from its saved
       * values, not from this run's snapshot. */
      try {
        sessionStorage.removeItem(wizardSessionKey(design.id));
      } catch {
        /* best-effort */
      }
      try {
        const { broadcastWorkspaceEvent } = await import("@/lib/workspace-bus");
        broadcastWorkspaceEvent("products:changed", {
          designId: design.id,
          action: "publish",
        });
      } catch {
        /* relay is best-effort */
      }
    } catch (e) {
      setPublishError(
        e instanceof Error ? e.message : "Publishing failed. Nothing was changed.",
      );
    } finally {
      setStepBusy(false);
    }
  };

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
          a step that fails cannot be skipped. Then the collection, the price,
          and where this publish goes. Nothing goes on sale until the last step.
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
                  href={studioHref}
                  data-tip="Open the Design Studio with this design loaded, to fix the artwork, then return here from the Review tab."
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

      {/* ================= STEP 3 — Collection ================= */}
      {step === 3 && (
        <section className="pw-panel" aria-label="Step 3: collection">
          <h2>Step 3 of 6 — Collection</h2>
          <p className="pw-lede">
            Choose the collection this design is published in — or no
            collection. One rule protects every collection: all of its
            designs must print with the SAME supplier, so customers get one
            parcel, not several. If the collection you pick already holds
            designs from a different supplier, this step stops and names
            both suppliers.
          </p>
          {!design ? (
            <p className="pw-empty">
              This design has not been saved yet, so it cannot be filed into
              a collection. Go back to the studio, press “Save design”, then
              open this wizard again from the Review tab.
            </p>
          ) : (
            <>
              <div className="pw-choices" role="radiogroup" aria-label="Choose a collection">
                <label className={`pw-choice ${collectionChoice === "" ? "pw-choice-selected" : ""}`}>
                  <input
                    type="radio"
                    name="pw-collection"
                    checked={collectionChoice === ""}
                    onChange={() => setCollectionChoice("")}
                  />
                  <span>
                    <span className="pw-choice-title">No collection</span>
                    Publish this design on its own. It can be filed into a
                    collection later.
                  </span>
                </label>
                {collections.map((c) => (
                  <label
                    key={c.id}
                    className={`pw-choice ${collectionChoice === c.id ? "pw-choice-selected" : ""}`}
                  >
                    <input
                      type="radio"
                      name="pw-collection"
                      checked={collectionChoice === c.id}
                      onChange={() => setCollectionChoice(c.id)}
                    />
                    <span>
                      <span className="pw-choice-title">{c.name}</span>
                      {c.design_count} design{c.design_count === 1 ? "" : "s"} filed
                      {" · "}
                      {c.product_count} product{c.product_count === 1 ? "" : "s"} live
                    </span>
                  </label>
                ))}
              </div>
              {collections.length === 0 && (
                <p className="pw-field-hint">
                  No collections exist yet — create the first one below, or
                  publish without one.
                </p>
              )}
              <div className="pw-field" style={{ marginTop: 14 }}>
                <label htmlFor="pw-new-collection">Or create a new collection</label>
                <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
                  <input
                    id="pw-new-collection"
                    className="pw-input"
                    style={{ flex: "1 1 240px", width: "auto" }}
                    value={newCollectionName}
                    onChange={(e) => setNewCollectionName(e.target.value)}
                    placeholder="e.g. Kin Keeper Month"
                    data-tip="Type a name and press Create — the new collection is chosen for this design straight away."
                  />
                  <button
                    type="button"
                    className="pw-btn"
                    disabled={!newCollectionName.trim() || creatingCollection}
                    onClick={() => void createCollection()}
                    data-tip="Create this collection and choose it for this design."
                  >
                    {creatingCollection ? "Creating…" : "Create collection"}
                  </button>
                </div>
              </div>

              {collectionChoice && (
                <>
                  {collectionCheckBusy ? (
                    <p className="pw-field-hint">
                      Checking this collection&apos;s supplier rule…
                    </p>
                  ) : collectionMembers.length > 0 ? (
                    <p className="pw-field-hint">
                      Already in “{selectedCollection?.name}”:{" "}
                      {collectionMembers.map((m) => m.name).join(", ")}.
                    </p>
                  ) : (
                    <p className="pw-field-hint">
                      This design will be the first one filed in “
                      {selectedCollection?.name}”.
                    </p>
                  )}
                  {collectionLock && (
                    <div className="pw-lock" role="alert">
                      <b>Collection locked to {collectionLock.lockedSupplier}.</b>{" "}
                      This design prints with {collectionLock.ownSupplier} — a
                      collection can only use one supplier, so this design
                      cannot join “{selectedCollection?.name}”. Pick a
                      different collection, or start a new one for{" "}
                      {collectionLock.ownSupplier}.
                    </div>
                  )}
                  {!collectionLock && !collectionCheckBusy && (
                    <label className="pw-choice" style={{ marginTop: 14 }}>
                      <input
                        type="checkbox"
                        checked={publishAsCollection}
                        onChange={(e) => setPublishAsCollection(e.target.checked)}
                      />
                      <span>
                        <span className="pw-choice-title">
                          Publish the whole collection together
                        </span>
                        At the Publish step, every design filed in “
                        {selectedCollection?.name}” (
                        {collectionMembers.length + 1} design
                        {collectionMembers.length === 0 ? "" : "s"}, this one
                        included) goes live in one run, each through the same
                        publish path. If one design is missing its title or
                        price, publishing stops at that design and says why —
                        designs already published in the run stay live.
                      </span>
                    </label>
                  )}
                </>
              )}
              {stepError && (
                <div className="pw-error" role="alert" style={{ marginTop: 14 }}>
                  {stepError}
                </div>
              )}
              <div className="pw-actions">
                <button
                  type="button"
                  className="pw-btn"
                  onClick={back}
                  data-tip="Go back to Step 2. Nothing is final until the Publish step."
                >
                  ← Back
                </button>
                <button
                  type="button"
                  className="pw-btn pw-btn-primary"
                  disabled={!step3Pass || stepBusy}
                  onClick={() => void continueFromStep3()}
                  data-tip="Save this collection choice on the design and continue to Step 4: price and details. Locked while the supplier rule fails."
                >
                  {stepBusy ? "Saving…" : "Continue — price & details →"}
                </button>
              </div>
            </>
          )}
        </section>
      )}

      {/* ================= STEP 4 — Price & details ================= */}
      {step === 4 && (
        <section className="pw-panel" aria-label="Step 4: price and details">
          <h2>Step 4 of 6 — Price &amp; details</h2>
          <p className="pw-lede">
            The words on the product page, and the price — in this order: the
            supplier&apos;s captured cost first, then the suggested selling
            price worked out from it, then your final price. Costs are
            captured ahead of time from what the supplier actually charges;
            nothing here is guessed.
          </p>
          {!design ? (
            <p className="pw-empty">
              This design has not been saved yet, so there is nothing to put
              details on. Go back to the studio, press “Save design”, then
              open this wizard again from the Review tab.
            </p>
          ) : (
            <>
              <div className="pw-field">
                <label htmlFor="pw-title">Product title</label>
                <input
                  id="pw-title"
                  className="pw-input"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  placeholder="The name shoppers see, e.g. Kin Keeper Tee"
                  data-tip="The name of this product in your shop, exactly as shoppers will read it."
                />
              </div>
              <div className="pw-field">
                <label htmlFor="pw-category">Category — the shelf it sits on</label>
                <select
                  id="pw-category"
                  className="pw-select"
                  value={categoryId}
                  onChange={(e) => setCategoryId(e.target.value)}
                  data-tip="The shelf this product sits on in your shop — shoppers browse by category, deepest shelf last."
                >
                  <option value="">Choose a category…</option>
                  {categories.map((c) => (
                    <option key={c.id} value={c.id}>
                      {"— ".repeat(Math.min(Number(c.depth) || 0, 3))}
                      {c.display_name ?? c.name}
                    </option>
                  ))}
                </select>
                {categoryId && categoryPath(categoryId) && (
                  <p className="pw-field-hint">
                    Shelf path: {categoryPath(categoryId)}
                  </p>
                )}
                {categories.length === 0 && (
                  <p className="pw-field-hint">
                    No categories loaded — the shop&apos;s shelves could not
                    be read, so a category cannot be chosen here yet. The
                    review check needs one; try opening this wizard again.
                  </p>
                )}
              </div>
              <div className="pw-field">
                <label htmlFor="pw-description">Description</label>
                <textarea
                  id="pw-description"
                  className="pw-textarea"
                  rows={4}
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  placeholder="Describe the product, materials, fit, and who it's for…"
                  data-tip="The words on the product page — what it is, what it is made of, and who it is for."
                />
              </div>

              <div className="pw-priceblock">
                <h3 style={{ margin: "0 0 8px", fontSize: 14 }}>
                  The price, in order
                </h3>
                {supplierOptionsFailed ? (
                  <p className="pw-field-hint" style={{ margin: 0 }}>
                    The captured supplier costs could not be read just now,
                    so no cost or suggested price can be shown. Set the final
                    price yourself below — it is saved exactly as typed.
                  </p>
                ) : capturedCost ? (
                  <>
                    <dl className="pw-pricelist">
                      <dt>1 — Supplier cost (captured)</dt>
                      <dd>
                        {fmtMoney(capturedCost.minBaseCostUsd)} — the cheapest
                        captured variant price from{" "}
                        {lockedOption?.displayName ?? "the supplier"}, last
                        checked {fmtDateTime(capturedCost.lastCheckedAt)} (
                        {capturedCost.variantCount} variant price
                        {capturedCost.variantCount === 1 ? "" : "s"} captured
                        {capturedCost.anyInStock ? "; in stock" : ""}). This
                        is what printing one costs before shipping and fees.
                      </dd>
                      <dt>2 — Suggested selling price</dt>
                      <dd>
                        {suggestedPrice != null ? (
                          <>
                            {fmtMoney(suggestedPrice)} — the captured cost
                            divided by (1 − your target margin).{" "}
                            <button
                              type="button"
                              className="pw-btn"
                              style={{ padding: "4px 10px", marginLeft: 6 }}
                              onClick={() =>
                                setFinalPrice(suggestedPrice.toFixed(2))
                              }
                              data-tip="Copy the suggested price into the final price. You can still change it afterwards."
                            >
                              Use suggested price
                            </button>
                          </>
                        ) : (
                          "Type a target margin between 0% and 99% to work out the suggested price."
                        )}
                      </dd>
                    </dl>
                    <div className="pw-field" style={{ maxWidth: 260 }}>
                      <label htmlFor="pw-margin">Your target margin (%)</label>
                      <input
                        id="pw-margin"
                        className="pw-input"
                        type="number"
                        min={0}
                        max={99}
                        step={1}
                        value={marginPct}
                        onChange={(e) => setMarginPct(e.target.value)}
                        data-tip="The share of the selling price you keep after the supplier's cost. 40% means: of every $10, $4 covers everything beyond the print cost."
                      />
                    </div>
                  </>
                ) : (
                  <p className="pw-field-hint" style={{ margin: 0 }}>
                    <b>Price not captured yet.</b> No cost has been captured
                    for{" "}
                    {lockedOption?.displayName ??
                      catalogDetail?.product.supplier_name ??
                      "this supplier"}{" "}
                    in the supplier cost table, so no suggested price can be
                    worked out — and none is invented here. Set the final
                    price yourself below; it is saved exactly as typed. As
                    costs are captured, the suggested price will appear here
                    automatically.
                  </p>
                )}
                <div className="pw-field" style={{ maxWidth: 260, marginTop: 12 }}>
                  <label htmlFor="pw-final-price">3 — Your final price ($)</label>
                  <input
                    id="pw-final-price"
                    className="pw-input"
                    type="number"
                    min={0}
                    step="0.01"
                    value={finalPrice}
                    onChange={(e) => setFinalPrice(e.target.value)}
                    placeholder="e.g. 24.00"
                    data-tip="The price shoppers pay for this product. Every variant of the product sells at this price."
                  />
                </div>
              </div>

              {!step4Pass && (
                <div className="pw-note">
                  Continue needs a title, a category, and a final price above
                  $0 — the same three things the review check at publish time
                  asks for.
                </div>
              )}
              {stepError && (
                <div className="pw-error" role="alert" style={{ marginTop: 14 }}>
                  {stepError}
                </div>
              )}
              <div className="pw-actions">
                <button
                  type="button"
                  className="pw-btn"
                  onClick={back}
                  data-tip="Go back to Step 3. Nothing is final until the Publish step."
                >
                  ← Back
                </button>
                <button
                  type="button"
                  className="pw-btn pw-btn-primary"
                  disabled={!step4Pass || stepBusy}
                  onClick={() => void continueFromStep4()}
                  data-tip="Save the title, category, description and price on the design, then continue to Step 5: destinations."
                >
                  {stepBusy ? "Saving…" : "Continue — destinations →"}
                </button>
              </div>
            </>
          )}
        </section>
      )}

      {/* ================= STEP 5 — Destinations ================= */}
      {step === 5 && (
        <section className="pw-panel" aria-label="Step 5: destinations">
          <h2>Step 5 of 6 — Destinations</h2>
          <p className="pw-lede">
            Where this publish goes. Social posting uses your own connected
            accounts — what you see below is the real connection state of
            this shop, read just now. Nothing is sent to a network that is
            not connected.
          </p>
          <div className="pw-choices" role="radiogroup" aria-label="Choose where this publish goes">
            <label className={`pw-choice ${destination === "storefront" ? "pw-choice-selected" : ""}`}>
              <input
                type="radio"
                name="pw-destination"
                checked={destination === "storefront"}
                onChange={() => setDestination("storefront")}
              />
              <span>
                <span className="pw-choice-title">Storefront only</span>
                The product goes live in your shop. Nothing is posted to
                social media.
              </span>
            </label>
            <label
              className={`pw-choice ${destination === "both" ? "pw-choice-selected" : ""} ${connectedAccounts.length === 0 ? "pw-choice-disabled" : ""}`}
            >
              <input
                type="radio"
                name="pw-destination"
                checked={destination === "both"}
                disabled={connectedAccounts.length === 0}
                onChange={() => setDestination("both")}
              />
              <span>
                <span className="pw-choice-title">Storefront + social media</span>
                {connectedAccounts.length === 0
                  ? "Not available yet — no social account is connected (see below)."
                  : "The product goes live in your shop, and a post about it goes out to the accounts you pick below."}
              </span>
            </label>
            <label
              className={`pw-choice ${destination === "social" ? "pw-choice-selected" : ""} ${connectedAccounts.length === 0 ? "pw-choice-disabled" : ""}`}
            >
              <input
                type="radio"
                name="pw-destination"
                checked={destination === "social"}
                disabled={connectedAccounts.length === 0}
                onChange={() => setDestination("social")}
              />
              <span>
                <span className="pw-choice-title">Social media only</span>
                {connectedAccounts.length === 0
                  ? "Not available yet — no social account is connected (see below)."
                  : "Only the post goes out — the shop listing is not changed. The post links to the live product page, so this design must already be live (or be published as a collection in this run)."}
              </span>
            </label>
          </div>

          {connectedAccounts.length === 0 ? (
            <div className="pw-note">
              <b>No social accounts are connected yet.</b> Social posting
              becomes available the moment an account is connected — your
              password never touches this admin; you sign in on the
              network&apos;s own site.{" "}
              <a href="/admin/integrations/social">
                Connect an account in Integrations → Social accounts
              </a>{" "}
              — then come back to this step. Until then, “Storefront only” is
              the honest choice.
            </div>
          ) : (
            socialChosen && (
              <>
                <h3 style={{ fontSize: 14, margin: "18px 0 8px" }}>
                  Post to these accounts
                </h3>
                <div className="pw-choices">
                  {connectedAccounts.map((a) => {
                    const picked = a.network in socialTargets;
                    return (
                      <label
                        key={a.id}
                        className={`pw-choice ${picked ? "pw-choice-selected" : ""}`}
                      >
                        <input
                          type="checkbox"
                          checked={picked}
                          onChange={(e) => {
                            setSocialTargets((cur) => {
                              const next = { ...cur };
                              if (e.target.checked) next[a.network] = a.id;
                              else delete next[a.network];
                              return next;
                            });
                          }}
                        />
                        <span>
                          <span className="pw-choice-title">
                            {a.network}
                            {a.handle ? ` — ${a.handle}` : ""}
                          </span>
                          Connected
                          {a.display_name ? ` as ${a.display_name}` : ""}. The
                          post goes out from this account when you publish.
                        </span>
                      </label>
                    );
                  })}
                </div>
                <div className="pw-field" style={{ marginTop: 14 }}>
                  <label htmlFor="pw-caption">The post&apos;s words</label>
                  <textarea
                    id="pw-caption"
                    className="pw-textarea"
                    rows={3}
                    value={caption}
                    onChange={(e) => setCaption(e.target.value)}
                    data-tip="What the social post says. The product's photo and its shop link travel with it automatically."
                  />
                  <p className="pw-field-hint">
                    {caption.length} characters. The product&apos;s picture
                    and its live shop link are attached when the post is sent.
                  </p>
                </div>
              </>
            )
          )}
          {socialAccounts.some((a) => a.status !== "connected") && (
            <p className="pw-field-hint">
              Also on file but not connected right now:{" "}
              {socialAccounts
                .filter((a) => a.status !== "connected")
                .map((a) => `${a.network}${a.handle ? ` (${a.handle})` : ""}`)
                .join(", ")}
              . Reconnect them in Integrations → Social accounts to post from
              them again.
            </p>
          )}
          {socialOnlyBlocked && (
            <div className="pw-lock" role="alert">
              “Social media only” needs this design&apos;s product page to be
              live already — a post has to link somewhere. This design is not
              live yet: choose “Storefront + social media”, or publish the
              whole collection in Step 3, or publish to the storefront first
              and share afterwards from Integrations → Share a product.
            </div>
          )}
          {socialChosen && connectedAccounts.length > 0 && chosenTargets.length === 0 && (
            <div className="pw-note">
              Pick at least one connected account above — otherwise the
              social half of this publish would go nowhere.
            </div>
          )}
          <div className="pw-actions">
            <button
              type="button"
              className="pw-btn"
              onClick={back}
              data-tip="Go back to Step 4. Nothing is final until the Publish step."
            >
              ← Back
            </button>
            <button
              type="button"
              className="pw-btn pw-btn-primary"
              disabled={!step5Pass}
              onClick={() => setStep(6)}
              data-tip="Continue to Step 6: the final summary and Publish itself."
            >
              Continue — review &amp; publish →
            </button>
          </div>
        </section>
      )}

      {/* ================= STEP 6 — Publish ================= */}
      {step === 6 && (
        <section className="pw-panel" aria-label="Step 6: publish">
          <h2>Step 6 of 6 — Publish</h2>
          {proof ? (
            <>
              <p className="pw-lede">
                {proof.collection
                  ? "The collection is live. Every product below is on sale in the shop now — these are the real pages, not a confirmation message."
                  : proof.alreadyPublished
                    ? "This design was already live — its product page is below. Nothing was republished."
                    : "It is live. The product page below is the proof — the same page your customers see."}
              </p>
              {proof.collection && (
                <>
                  <h3 style={{ fontSize: 14, margin: "0 0 8px" }}>
                    “{proof.collection.name}” — {proof.collection.items.length}{" "}
                    product{proof.collection.items.length === 1 ? "" : "s"} live
                  </h3>
                  <ul className="pw-bounds" style={{ margin: "0 0 14px" }}>
                    {proof.collection.items.map((i) => (
                      <li key={i.productId}>
                        ✓{" "}
                        <a href={`/product/${i.productId}`}>
                          /product/{i.productId}
                        </a>
                        {i.designId === design?.id ? " — this design" : ""}
                      </li>
                    ))}
                  </ul>
                </>
              )}
              {proof.productUrl && (
                <p className="pw-proof-url">
                  <a
                    href={proof.productUrl}
                    data-tip="Open the live product page exactly as a customer sees it."
                  >
                    {typeof window !== "undefined"
                      ? `${window.location.origin}${proof.productUrl}`
                      : proof.productUrl}{" "}
                    ↗
                  </a>
                </p>
              )}
              {proof.variantCount != null && (
                <p className="pw-field-hint">
                  {proof.variantCount} variant
                  {proof.variantCount === 1 ? "" : "s"} on sale at{" "}
                  {fmtMoney(finalPriceNum)}.
                </p>
              )}
              {proof.social && (
                <div
                  className={`pw-check ${proof.social.ok ? "pw-check-pass" : "pw-check-fail"}`}
                  style={{ marginTop: 14 }}
                >
                  <p className="pw-check-title">
                    {proof.social.ok ? "✓ SOCIAL" : "✗ SOCIAL"} —{" "}
                    {proof.social.text}
                  </p>
                </div>
              )}
              <div className="pw-actions">
                {proof.productUrl && (
                  <a
                    className="pw-btn pw-btn-primary"
                    href={proof.productUrl}
                    data-tip="Open the live product page."
                  >
                    View the live product page ↗
                  </a>
                )}
                <a
                  className="pw-btn"
                  href="/admin/studio"
                  data-tip="Return to the Design Studio."
                >
                  Back to the Design Studio
                </a>
                <a
                  className="pw-btn"
                  href="/admin/integrations/calendar"
                  data-tip="See every social post sent and scheduled, per network."
                >
                  Social calendar &amp; queue
                </a>
              </div>
            </>
          ) : (
            <>
              <p className="pw-lede">
                Everything from the steps before, in one place. Publishing
                uses the same path as the studio&apos;s own Publish button —
                the review lifecycle into the real publish — and this page
                ends on the live product page, not a toast.
              </p>
              <div className="pw-summary">
                <dl>
                  <dt>Product</dt>
                  <dd>
                    {catalogDetail?.product.name ?? "—"} (
                    {catalogDetail?.product.supplier_name ??
                      stage?.supplier ??
                      "supplier not recorded"}
                    )
                  </dd>
                  <dt>Design</dt>
                  <dd>
                    {design ? `${design.name} (${design.status.replace(/_/g, " ")})` : "—"}
                  </dd>
                  <dt>Collection</dt>
                  <dd>
                    {collectionChoice
                      ? `${selectedCollection?.name ?? "Chosen collection"}${
                          publishAsCollection
                            ? ` — PUBLISH AS A COLLECTION: all ${collectionMembers.length + 1} designs go live together`
                            : ""
                        }`
                      : "No collection — this design on its own"}
                  </dd>
                  <dt>Title</dt>
                  <dd>{title.trim() || "—"}</dd>
                  <dt>Category</dt>
                  <dd>{categoryId ? categoryPath(categoryId) || "—" : "—"}</dd>
                  <dt>Price</dt>
                  <dd>
                    {fmtMoney(finalPriceNum)}
                    {capturedCost
                      ? ` (captured cost ${fmtMoney(capturedCost.minBaseCostUsd)}, last checked ${fmtDateTime(capturedCost.lastCheckedAt)})`
                      : " (no captured cost — price set by hand in Step 4)"}
                  </dd>
                  <dt>Goes to</dt>
                  <dd>
                    {destination === "storefront"
                      ? "Storefront only"
                      : destination === "both"
                        ? `Storefront + social (${chosenTargets.map((t) => t.network).join(", ")})`
                        : `Social only (${chosenTargets.map((t) => t.network).join(", ")})`}
                  </dd>
                  <dt>Print checks</dt>
                  <dd>
                    {step2Pass
                      ? "All passed at Step 2"
                      : "A check failed at Step 2 — publishing will be refused by the review check until it is fixed"}
                  </dd>
                  <dt>Print file</dt>
                  <dd>
                    {design?.print_file_path || printFiles.length > 0
                      ? `On record (${printFiles.length} file${printFiles.length === 1 ? "" : "s"})`
                      : "None exported yet — the print file is rendered from the canvas in the studio (Export print files). Publishing here does not create one; export before orders come in."}
                  </dd>
                </dl>
              </div>
              {publishError && (
                <div className="pw-error" role="alert">
                  {publishError} Nothing is claimed live — fix the problem
                  and press Publish again, or go back a step.
                </div>
              )}
              <div className="pw-actions">
                <button
                  type="button"
                  className="pw-btn"
                  onClick={back}
                  data-tip="Go back to Step 5. Nothing has been published yet."
                >
                  ← Back
                </button>
                <button
                  type="button"
                  className="pw-btn pw-btn-primary"
                  disabled={stepBusy || !design}
                  onClick={() => void runPublish()}
                  data-tip="Publish now, through the same publish path the studio uses. This page then shows the live product page as proof."
                >
                  {stepBusy
                    ? "Publishing…"
                    : publishAsCollection && collectionChoice
                      ? `Publish the whole collection — “${selectedCollection?.name ?? ""}”`
                      : design?.status === "published"
                        ? "Show the live page"
                        : "Publish now"}
                </button>
              </div>
            </>
          )}
        </section>
      )}
    </div>
  );
}
