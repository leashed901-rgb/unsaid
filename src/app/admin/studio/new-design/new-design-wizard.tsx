"use client";

/**
 * New Design wizard — CHECKPOINT 1 (stepper shell + steps 1–3).
 *
 * Wizard #1 in notes/wizard-catalog.md, built under its rules:
 * one job (start a design on a real product), ONE decision per step,
 * defaults/checks from REAL data, Back always allowed. The full step
 * list is Category → Subcategory → Product → Supplier → Organize →
 * Canvas (notes/design-entry-pricing-architecture.md).
 *
 * Data contract — the SAME one the studio picker uses, no parallel
 * read: GET /api/admin/studio/catalog
 *   ?level=children[&parent=<id>]  → { cards, path, parentCount }
 *     category cards for one tree level, each with its live subtree
 *     product count and hasChildren; `path` is the root→parent chain.
 *   ?category=<id>&limit&offset    → { total, products }
 *     one page of products in that category's whole subtree, each
 *     with category_path, supplier, image, variant count, min price.
 *   /api/admin/studio/catalog/<id> → one product + variants (used
 *     only to resolve the ?catalogProduct= preselect below).
 *
 * Entry points wired in this checkpoint:
 *   - the studio action bar's “✦ New design” link (additive),
 *   - /admin/products “+ New Design” and its row “Design” actions,
 *   - ?catalogProduct=<supplier_catalog_products id> — the id the
 *     /admin/catalog supplier rows already emit as “Quick add”; when
 *     present, the wizard resolves that product and its real category
 *     chain and lands on the chosen-product panel.
 *
 * CONTINUATION POINT (Checkpoint 2): when a product is chosen,
 * `selection` below holds { category, subcategory, product } — the
 * exact context steps 4–6 consume: Supplier (ranked by
 * supplier_product_costs), Organize (project name / folder /
 * collection), then the canvas handoff into the existing studio via
 * its chooseCatalogProduct path. This checkpoint ends at product
 * selection on purpose — nothing past it is stubbed or faked.
 */

import { useCallback, useEffect, useRef, useState } from "react";
import "./new-design-wizard.css";

/** One category card from the catalog API's browse mode — mirrors
 *  BrowseCard in design-studio.tsx (the studio picker's own type). */
interface BrowseCard {
  id: string;
  name: string;
  slug: string;
  count: number;
  hasChildren: boolean;
}

/** One product from the catalog API's products mode — mirrors
 *  CatalogListItem in design-studio.tsx. */
interface CatalogProduct {
  id: string;
  name: string;
  brand_name: string | null;
  supplier_name: string | null;
  supplier_slug: string | null;
  image_url: string | null;
  variant_count: number | null;
  category_id: string | null;
  category_path: string[];
  category_name: string | null;
  kind: string;
  productType: string | null;
  minPrice: number | null;
}

/** The wizard's selection — the context steps 4–6 will consume. */
interface WizardSelection {
  category: BrowseCard | null;
  subcategory: BrowseCard | null;
  product: CatalogProduct | null;
}

const PAGE_SIZE = 18;

const STEP_LABELS = [
  "Category",
  "Subcategory",
  "Product",
  "Supplier",
  "Organize",
  "Canvas",
] as const;

/** Step state: "selected" is the checkpoint-1 end state (a product is
 *  chosen; steps 4–6 continue from there in the next checkpoint). */
type Step = 1 | 2 | 3 | "selected";

export default function NewDesignWizard() {
  const [step, setStep] = useState<Step>(1);
  const [selection, setSelection] = useState<WizardSelection>({
    category: null,
    subcategory: null,
    product: null,
  });
  /** Drill path INSIDE step 2, below the chosen category: the taxonomy
   *  is up to 4 levels deep, so a subcategory can itself hold narrower
   *  groups. Mirrors the studio browser's browsePath. */
  const [subPath, setSubPath] = useState<BrowseCard[]>([]);
  const [cards, setCards] = useState<BrowseCard[]>([]);
  const [cardsFor, setCardsFor] = useState<string>("roots");
  const [parentCount, setParentCount] = useState(0);
  const [products, setProducts] = useState<CatalogProduct[]>([]);
  const [productsTotal, setProductsTotal] = useState(0);
  const [page, setPage] = useState(1);
  // Starts busy: the mount effect immediately loads the first cards
  // (or resolves a preselect), so the first paint must not flash the
  // empty state.
  const [busy, setBusy] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [preselectNote, setPreselectNote] = useState<string | null>(null);
  const startedRef = useRef(false);

  /* ---- Catalog reads (the studio picker's contract) ---- */

  const loadCards = useCallback(async (parent: BrowseCard | null) => {
    setBusy(true);
    setError(null);
    try {
      const res = await fetch(
        `/api/admin/studio/catalog?level=children${parent ? `&parent=${encodeURIComponent(parent.id)}` : ""}`,
      );
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "The category list could not be loaded.");
      setCards(data.cards ?? []);
      setParentCount(data.parentCount ?? 0);
      setCardsFor(parent ? parent.id : "roots");
    } catch (e) {
      setCards([]);
      setError(
        e instanceof Error
          ? e.message
          : "The category list could not be loaded. Check your connection and try again.",
      );
    } finally {
      setBusy(false);
    }
  }, []);

  const loadProducts = useCallback(async (node: BrowseCard, pageNum: number) => {
    setBusy(true);
    setError(null);
    try {
      const params = new URLSearchParams({
        category: node.id,
        limit: String(PAGE_SIZE),
        offset: String((pageNum - 1) * PAGE_SIZE),
      });
      const res = await fetch(`/api/admin/studio/catalog?${params.toString()}`);
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "The product list could not be loaded.");
      setProducts(data.products ?? []);
      setProductsTotal(data.total ?? 0);
    } catch (e) {
      setProducts([]);
      setProductsTotal(0);
      setError(
        e instanceof Error
          ? e.message
          : "The product list could not be loaded. Check your connection and try again.",
      );
    } finally {
      setBusy(false);
    }
  }, []);

  /* ---- First load: roots, or a ?catalogProduct= preselect ---- */
  useEffect(() => {
    if (startedRef.current) return;
    startedRef.current = true;
    (async () => {
      const cp = new URLSearchParams(window.location.search).get("catalogProduct");
      if (!cp) {
        void loadCards(null);
        return;
      }
      // Preselect: resolve the product, then its category chain from
      // the same browse contract (path = root→leaf for its category).
      setBusy(true);
      try {
        const res = await fetch(`/api/admin/studio/catalog/${encodeURIComponent(cp)}`);
        const data = await res.json();
        if (!res.ok) throw new Error(data.error || "That product could not be found.");
        const detail = data as {
          product: {
            id: string;
            name: string;
            brand_name: string | null;
            supplier_name: string | null;
            supplier_slug: string | null;
            category_id: string | null;
            category_name: string | null;
            image_url: string | null;
          };
          variants: { price_snapshot: number | null }[];
        };
        let category: BrowseCard | null = null;
        let subcategory: BrowseCard | null = null;
        let pathNames: string[] = [];
        if (detail.product.category_id) {
          const cres = await fetch(
            `/api/admin/studio/catalog?level=children&parent=${encodeURIComponent(detail.product.category_id)}`,
          );
          if (cres.ok) {
            const cdata = await cres.json();
            const chain = (cdata.path ?? []) as { id: string; name: string; slug: string }[];
            pathNames = chain.map((n) => n.name);
            if (chain.length > 0) {
              category = {
                ...chain[0],
                count: cdata.parentCount ?? 0,
                hasChildren: chain.length > 1,
              };
            }
            if (chain.length > 1) {
              subcategory = {
                ...chain[chain.length - 1],
                count: cdata.parentCount ?? 0,
                hasChildren: (cdata.cards ?? []).length > 0,
              };
            }
          }
        }
        const prices = detail.variants
          .map((v) => v.price_snapshot)
          .filter((p): p is number => p != null);
        setSelection({
          category,
          subcategory,
          product: {
            id: detail.product.id,
            name: detail.product.name,
            brand_name: detail.product.brand_name,
            supplier_name: detail.product.supplier_name,
            supplier_slug: detail.product.supplier_slug,
            image_url: detail.product.image_url,
            variant_count: detail.variants.length,
            category_id: detail.product.category_id,
            category_path: pathNames,
            category_name: detail.product.category_name,
            kind: "",
            productType: null,
            minPrice: prices.length ? Math.min(...prices) : null,
          },
        });
        setStep("selected");
      } catch (e) {
        setPreselectNote(
          `The product link could not be opened (${e instanceof Error ? e.message : "unknown error"}). Start from Step 1 instead — nothing was changed.`,
        );
        void loadCards(null);
      } finally {
        setBusy(false);
      }
    })();
  }, [loadCards]);

  /* ---- Step transitions (Back is always allowed — rule 6) ---- */

  /** The node whose children step 2 is currently showing. */
  const currentSubNode: BrowseCard | null =
    subPath.length > 0 ? subPath[subPath.length - 1] : selection.category;

  const chooseCategory = (card: BrowseCard) => {
    setSelection({ category: card, subcategory: null, product: null });
    setSubPath([]);
    setProducts([]);
    setPage(1);
    if (!card.hasChildren) {
      // A category with no subcategories: it IS the shelf — go
      // straight to its products (same rule as the studio browser's
      // leaf cards). subcategory stays null, which is how Back knows
      // step 2 never happened for this category.
      setStep(3);
      void loadProducts(card, 1);
      return;
    }
    setStep(2);
    void loadCards(card);
  };

  const chooseSubcategoryCard = (card: BrowseCard) => {
    if (card.hasChildren) {
      // Drill one level deeper inside step 2 — the decision is still
      // "which subcategory", just at the narrower level.
      setSubPath((p) => [...p, card]);
      void loadCards(card);
      return;
    }
    setSelection((s) => ({ ...s, subcategory: card, product: null }));
    setPage(1);
    setStep(3);
    void loadProducts(card, 1);
  };

  /** "All products in <node>" — the studio browser's own escape hatch:
   *  design on anything in this group's whole subtree. */
  const chooseAllIn = (node: BrowseCard) => {
    setSelection((s) => ({ ...s, subcategory: node, product: null }));
    setPage(1);
    setStep(3);
    void loadProducts(node, 1);
  };

  const chooseProduct = (p: CatalogProduct) => {
    setSelection((s) => ({ ...s, product: p }));
    setStep("selected");
  };

  const back = () => {
    setError(null);
    if (step === "selected") {
      setSelection((s) => ({ ...s, product: null }));
      setStep(3);
      if (products.length === 0) {
        const node = selection.subcategory ?? selection.category;
        if (node) void loadProducts(node, 1);
      }
      return;
    }
    if (step === 3) {
      if (!selection.subcategory) {
        // Leaf-category shortcut: step 2 never happened — Back goes
        // all the way to the category list.
        setStep(1);
        void loadCards(null);
        return;
      }
      // Restore step 2 at the level the subcategory was picked from:
      // that level's parent node is the current drill node.
      setStep(2);
      void loadCards(currentSubNode);
      return;
    }
    if (step === 2) {
      if (subPath.length > 0) {
        const next = subPath.slice(0, -1);
        setSubPath(next);
        void loadCards(next.length > 0 ? next[next.length - 1] : selection.category);
        return;
      }
      setStep(1);
      void loadCards(null);
    }
  };

  const startAgain = () => {
    setSelection({ category: null, subcategory: null, product: null });
    setSubPath([]);
    setProducts([]);
    setPage(1);
    setStep(1);
    void loadCards(null);
  };

  const goToPage = (next: number) => {
    const node = selection.subcategory ?? selection.category;
    if (!node) return;
    setPage(next);
    void loadProducts(node, next);
  };

  /* ---- Stepper header ---- */
  const stepState = (n: number): "done" | "current" | "todo" =>
    step === "selected"
      ? n <= 3
        ? "done"
        : "todo"
      : n < step
        ? "done"
        : n === step
          ? "current"
          : "todo";
  /** Clicking a finished step's label goes back to it (rule 6). */
  const jumpBack = (n: number) => {
    if (step === "selected") {
      if (n === 1) {
        startAgain();
        return;
      }
      setSelection((s) => ({ ...s, product: null }));
      if (n === 3) {
        setStep(3);
        // A preselect arrival never loaded the product list — load it
        // now for the chosen subcategory/category.
        if (products.length === 0) {
          const node = selection.subcategory ?? selection.category;
          if (node) void loadProducts(node, 1);
        }
        return;
      }
      // n === 2: restore step 2 at the drill level in use. A preselect
      // arrival has no drill path — show the chosen category's level.
      setStep(2);
      void loadCards(subPath.length > 0 ? currentSubNode : selection.category);
      return;
    }
    if (n < step) {
      if (n === 1) startAgain();
      else if (n === 2 && step === 3) back();
    }
  };

  const chosenPath = [
    selection.category?.name,
    ...(subPath.map((n) => n.name).filter((name) => name !== selection.subcategory?.name)),
    selection.subcategory && selection.subcategory.id !== selection.category?.id
      ? selection.subcategory.name
      : null,
  ].filter(Boolean) as string[];

  return (
    <div className="ndw-wrap">
      <div className="ndw-head">
        <h1>New design</h1>
        <p>
          Start a design the guided way — one decision at a time. First, what kind of
          product do you want to design on? You will pick the supplier and file the
          design next, then the canvas opens with everything already chosen.
        </p>
      </div>

      <ol className="ndw-steps" aria-label="New design steps">
        {STEP_LABELS.map((label, i) => {
          const n = i + 1;
          const state = stepState(n);
          const labelEl = (
            <>
              <span className="ndw-step-num" aria-hidden="true">
                {state === "done" ? "✓" : n}
              </span>
              <span className="ndw-step-label">
                {label}
                {n > 3 ? " · next" : ""}
              </span>
            </>
          );
          return (
            <li key={label} className={`ndw-step ${state}`} aria-current={state === "current" ? "step" : undefined}>
              {state === "done" && n <= 3 ? (
                <button type="button" onClick={() => jumpBack(n)} data-tip={`Go back to the ${label} step — your later choices stay until you change this one.`}>
                  {labelEl}
                </button>
              ) : (
                labelEl
              )}
            </li>
          );
        })}
      </ol>

      {preselectNote && <div className="ndw-error" role="alert">{preselectNote}</div>}
      {error && (
        <div className="ndw-error" role="alert">
          {error}{" "}
          <button
            type="button"
            className="ndw-btn"
            onClick={() => {
              if (step === 3) {
                const node = selection.subcategory ?? selection.category;
                if (node) void loadProducts(node, page);
              } else if (step === 2) {
                void loadCards(currentSubNode);
              } else {
                void loadCards(null);
              }
            }}
          >
            Try again
          </button>
        </div>
      )}

      {/* ================= STEP 1 — Category ================= */}
      {step === 1 && (
        <section className="ndw-panel" aria-label="Step 1: pick a category">
          <h2>Step 1 of 6 — What kind of product?</h2>
          <p className="ndw-lede">
            Pick the shelf it belongs on. The numbers are the real products on each
            shelf right now, counted from the suppliers’ catalogs.
          </p>
          {busy ? (
            <p className="ndw-loading">Loading the categories…</p>
          ) : cards.length === 0 && !error ? (
            <p className="ndw-empty">No categories yet — the catalog has not been loaded.</p>
          ) : (
            <div className="ndw-cards">
              {cards.map((card) => (
                <button
                  key={card.id}
                  type="button"
                  className="ndw-card"
                  onClick={() => chooseCategory(card)}
                  data-tip={`Design on a product in ${card.name}.`}
                >
                  <p className="ndw-card-name">{card.name}{card.hasChildren ? " ›" : ""}</p>
                  <p className="ndw-card-meta">{card.count.toLocaleString()} products</p>
                </button>
              ))}
            </div>
          )}
          <div className="ndw-actions">
            <a className="ndw-btn" href="/admin/studio" data-tip="Skip the guided steps and open the Design Studio directly — its own product picker is on the Product tab.">
              Skip the guide — open the studio
            </a>
          </div>
        </section>
      )}

      {/* ================= STEP 2 — Subcategory ================= */}
      {step === 2 && selection.category && (
        <section className="ndw-panel" aria-label="Step 2: pick a subcategory">
          <h2>Step 2 of 6 — Narrow it down</h2>
          <p className="ndw-lede">
            Pick the subcategory inside <b>{selection.category.name}</b>. One decision —
            you can always go back and pick a different one.
          </p>
          <nav className="ndw-crumbs" aria-label="Where you are">
            <button type="button" onClick={startAgain}>All categories</button>
            <span className="ndw-sep" aria-hidden="true">›</span>
            {subPath.length === 0 ? (
              <span className="ndw-here">{selection.category.name}</span>
            ) : (
              <>
                <button
                  type="button"
                  onClick={() => {
                    setSubPath([]);
                    void loadCards(selection.category);
                  }}
                >
                  {selection.category.name}
                </button>
                {subPath.map((node, i) => (
                  <span key={node.id} style={{ display: "inline-flex", alignItems: "center", gap: 4 }}>
                    <span className="ndw-sep" aria-hidden="true">›</span>
                    {i === subPath.length - 1 ? (
                      <span className="ndw-here">{node.name}</span>
                    ) : (
                      <button
                        type="button"
                        onClick={() => {
                          const next = subPath.slice(0, i + 1);
                          setSubPath(next);
                          void loadCards(node);
                        }}
                      >
                        {node.name}
                      </button>
                    )}
                  </span>
                ))}
              </>
            )}
          </nav>
          {busy ? (
            <p className="ndw-loading">Loading the subcategories…</p>
          ) : (
            <div className="ndw-cards">
              {currentSubNode && (
                <button
                  type="button"
                  className="ndw-card ndw-card-all"
                  onClick={() => chooseAllIn(currentSubNode)}
                  data-tip={`See every product in ${currentSubNode.name}, including all of its subcategories.`}
                >
                  <p className="ndw-card-name">All products in {currentSubNode.name}</p>
                  <p className="ndw-card-meta">
                    {(cardsFor === currentSubNode.id ? parentCount : currentSubNode.count).toLocaleString()} products
                  </p>
                </button>
              )}
              {cards.map((card) => (
                <button
                  key={card.id}
                  type="button"
                  className="ndw-card"
                  onClick={() => chooseSubcategoryCard(card)}
                  data-tip={
                    card.hasChildren
                      ? `Open ${card.name} — see the narrower groups inside it.`
                      : `See the products in ${card.name}.`
                  }
                >
                  <p className="ndw-card-name">{card.name}{card.hasChildren ? " ›" : ""}</p>
                  <p className="ndw-card-meta">{card.count.toLocaleString()} products</p>
                </button>
              ))}
              {cards.length === 0 && !error && (
                <p className="ndw-empty">Nothing narrower in here — use “All products in {currentSubNode?.name}” above to see everything on this shelf.</p>
              )}
            </div>
          )}
          <div className="ndw-actions">
            <button type="button" className="ndw-btn" onClick={back} data-tip="Go back one step. Nothing you picked is final until the end.">
              ← Back
            </button>
          </div>
        </section>
      )}

      {/* ================= STEP 3 — Product ================= */}
      {step === 3 && (selection.subcategory ?? selection.category) && (
        <section className="ndw-panel" aria-label="Step 3: pick the product">
          <h2>Step 3 of 6 — Pick the product</h2>
          <p className="ndw-lede">
            These are the real products in{" "}
            <b>{(selection.subcategory ?? selection.category)?.name}</b>
            {chosenPath.length > 1 ? <> — under {chosenPath.slice(0, -1).join(" › ")}</> : null}.
            Pick the one blank you want to design on; the supplier choices for it come next.
          </p>
          {busy ? (
            <p className="ndw-loading">Loading the products…</p>
          ) : products.length === 0 && !error ? (
            <p className="ndw-empty">
              No products here yet. Go back and pick a different subcategory.
            </p>
          ) : (
            <>
              <div className="ndw-cards">
                {products.map((p) => (
                  <button
                    key={p.id}
                    type="button"
                    className="ndw-card"
                    onClick={() => chooseProduct(p)}
                    data-tip="Design on this product — the supplier, print size, and prices all come from it."
                  >
                    {p.image_url ? (
                      <img src={p.image_url} alt="" />
                    ) : null}
                    <p className="ndw-card-name">{p.name}</p>
                    <p className="ndw-card-meta">
                      {p.supplier_name ?? ""}
                      {p.productType ? ` · ${p.productType}` : ""}
                      {p.minPrice != null ? ` · from $${p.minPrice.toFixed(2)}` : ""}
                      {p.variant_count != null ? ` · ${p.variant_count} variants` : ""}
                    </p>
                    {p.category_path.length > 0 && (
                      <p className="ndw-card-meta">{p.category_path.join(" › ")}</p>
                    )}
                  </button>
                ))}
              </div>
              {productsTotal > PAGE_SIZE && (
                <div className="ndw-pager">
                  <button
                    type="button"
                    className="ndw-btn"
                    disabled={busy || page <= 1}
                    onClick={() => goToPage(Math.max(1, page - 1))}
                    data-tip="Show the previous page of products."
                  >
                    ← Prev
                  </button>
                  <span>
                    Showing {products.length} of {productsTotal.toLocaleString()} — page {page} of{" "}
                    {Math.max(1, Math.ceil(productsTotal / PAGE_SIZE))}
                  </span>
                  <button
                    type="button"
                    className="ndw-btn"
                    disabled={busy || page * PAGE_SIZE >= productsTotal}
                    onClick={() => goToPage(page + 1)}
                    data-tip="Show the next page of products."
                  >
                    Next →
                  </button>
                </div>
              )}
            </>
          )}
          <div className="ndw-actions">
            <button type="button" className="ndw-btn" onClick={back} data-tip="Go back one step. Nothing you picked is final until the end.">
              ← Back
            </button>
          </div>
        </section>
      )}

      {/* ============ END OF CHECKPOINT 1 — product chosen ============ */}
      {step === "selected" && selection.product && (
        <section className="ndw-panel" aria-label="Product chosen">
          <h2>Product chosen</h2>
          <p className="ndw-lede">
            This is the blank your design will be built on. Check it is the right one —
            you can still go back and change any of these choices.
          </p>
          <div className="ndw-summary">
            {selection.product.image_url ? (
              <img src={selection.product.image_url} alt="" />
            ) : null}
            <dl>
              <dt>Product</dt>
              <dd>{selection.product.name}</dd>
              <dt>Category</dt>
              <dd>
                {selection.product.category_path.length > 0
                  ? selection.product.category_path.join(" › ")
                  : chosenPath.join(" › ") || "—"}
              </dd>
              <dt>Supplier catalog</dt>
              <dd>{selection.product.supplier_name ?? "—"}</dd>
              <dt>Variants</dt>
              <dd>{selection.product.variant_count ?? "—"}</dd>
              <dt>Prices from</dt>
              <dd>
                {selection.product.minPrice != null
                  ? `$${selection.product.minPrice.toFixed(2)}`
                  : "—"}
              </dd>
            </dl>
          </div>
          <div className="ndw-note">
            <b>What happens next in this wizard:</b> Step 4 picks the supplier for this
            product (cheapest captured cost first), Step 5 asks where the design lives —
            its project name, folder, and collection — and Step 6 opens the canvas in the
            Design Studio with all of it already chosen. Those steps are the next
            checkpoint of this build, so the wizard stops here for now; nothing you
            picked is saved as a design yet.
          </div>
          <div className="ndw-actions">
            <button type="button" className="ndw-btn" onClick={back} data-tip="Go back to the product list and pick a different product.">
              ← Pick a different product
            </button>
            <button type="button" className="ndw-btn" onClick={startAgain} data-tip="Clear these choices and start the wizard again from Step 1.">
              Start again
            </button>
            <a className="ndw-btn" href="/admin/studio" data-tip="Open the Design Studio. Its Product tab picker reads the same catalog — pick this product there to start designing on it right away.">
              Open the Design Studio
            </a>
          </div>
        </section>
      )}
    </div>
  );
}
