/**
 * Size guides — REAL charts, per supplier, transcribed from each
 * supplier's own published size information (researched 2026-10-30).
 * No number here is invented: every chart names its source, and the
 * source URLs are kept beside the data. Where a supplier publishes
 * only per-product charts, this page carries the flagship product
 * families we could verify from the supplier's own pages, and the
 * product page's own chart remains the source of truth.
 *
 * Measurement conventions follow each supplier's chart:
 * - "Width" = garment laid flat, across the chest (half chest).
 * - "Length" = high point of shoulder to hem.
 * - Teemill's chart is BODY measurements (measure yourself);
 *   Prodigi publishes "chest to fit" for some products.
 * Conversions are exact (1 in = 2.54 cm) where the supplier published
 * one unit only; where the supplier published both, theirs are used.
 */

export interface SizeChart {
  supplier: string;
  product: string;
  /** What the measurements describe, in plain words. */
  basis: string;
  sizes: string[];
  rows: { label: string; inches: string[]; cm: string[] }[];
  source: string;
  sourceLabel: string;
}

const in2cm = (v: number) => (Math.round(v * 2.54 * 10) / 10).toString();
const row = (label: string, inches: number[]): { label: string; inches: string[]; cm: string[] } => ({
  label,
  inches: inches.map((v) => String(v)),
  cm: inches.map(in2cm),
});

// ── Shared blank charts (manufacturer specs, used by several suppliers) ──

// Bella+Canvas 3001 — Printful's published size guide for this product
// (length / width / chest-to-fit, in + cm as Printful publishes them).
const BC3001_PRINTFUL: SizeChart["rows"] = [
  { label: "Length", inches: ["27", "28", "29", "30", "31", "32", "33", "34", "35"], cm: ["68.6", "71.1", "73.7", "76.2", "78.7", "81.3", "83.8", "86.4", "89"] },
  { label: "Width (laid flat)", inches: ["16.5", "18", "20", "22", "24", "26", "28", "30", "31"], cm: ["42", "45.7", "50.8", "55.9", "61", "66", "71.1", "76.2", "78.7"] },
  { label: "Chest to fit", inches: ["31–34", "34–37", "38–41", "42–45", "46–49", "50–53", "54–57", "58–61", "62–65"], cm: ["78.7–86.4", "86.4–94", "96.5–104.1", "106.7–114.3", "116.8–124.5", "127–134.6", "137.2–144.8", "147.3–155", "157.5–165"] },
];
const SIZES_XS_5XL = ["XS", "S", "M", "L", "XL", "2XL", "3XL", "4XL", "5XL"];
const SIZES_S_5XL = ["S", "M", "L", "XL", "2XL", "3XL", "4XL", "5XL"];

// Gildan 18500 manufacturer specification.
const G18500_ROWS: SizeChart["rows"] = [
  row("Body length", [27, 28, 29, 30, 31, 32, 33, 34]),
  row("Chest width (laid flat)", [20, 22, 24, 26, 28, 30, 32, 34]),
  row("Sleeve length (from centre back)", [33.5, 34.5, 35.5, 36.5, 37.5, 38.5, 39.5, 40.5]),
];

export const sizeCharts: SizeChart[] = [
  // ───────────────────────────── Printful ─────────────────────────────
  {
    supplier: "Printful",
    product: "Unisex tee — Bella + Canvas 3001",
    basis: "Garment measurements, laid flat. Printful’s flagship unisex tee.",
    sizes: SIZES_XS_5XL,
    rows: BC3001_PRINTFUL,
    source: "https://www.moonflowercrystalbar.com/products/unisex-t-shirt",
    sourceLabel: "Printful’s published size guide for the 3001, as carried on Printful-fulfilled stores",
  },
  {
    supplier: "Printful",
    product: "Hoodie — Gildan 18500 Heavy Blend",
    basis: "Garment measurements, laid flat. The classic pullover hoodie in Printful’s catalogue.",
    sizes: SIZES_S_5XL,
    rows: G18500_ROWS,
    source: "https://paranoidprintcompany.com/products/gildan%C2%AE-18500-heavy-blend%E2%84%A2-hooded-sweatshirt",
    sourceLabel: "Gildan’s published 18500 specification",
  },
  {
    supplier: "Printful",
    product: "Women’s tee — Bella + Canvas 6004 (slim fit)",
    basis: "Garment measurements, laid flat. A fitted women’s cut — it runs smaller than the unisex tee.",
    sizes: ["S", "M", "L", "XL", "2XL"],
    rows: [
      row("Body width", [16, 16.75, 17.75, 18.75, 19.75]),
      row("Body length", [26.25, 26.75, 27.25, 28, 28.5]),
      row("Sleeve length", [6.25, 6.5, 6.75, 7.25, 7.5]),
    ],
    source: "https://www.jiffy.com/bellacanvas-6004.html?ac=Team+Purple",
    sourceLabel: "Bella + Canvas published 6004 specification",
  },
  {
    supplier: "Printful",
    product: "Baby bodysuit — Bella + Canvas 100B",
    basis: "Printful’s guide for the one-piece: garment width, and the baby length / weight each size fits.",
    sizes: ["3-6M", "6-12M", "12-18M", "18-24M"],
    rows: [
      { label: "Width", inches: ["9 ⅜", "9 ⅞", "10 ⅜", "10 ⅞"], cm: ["23.8", "25.1", "26.4", "27.6"] },
      { label: "Fits baby length", inches: ["20–25", "25–28", "28–30", "30–32"], cm: ["51–64", "64–71", "71–76", "76–81"] },
      { label: "Fits baby weight", inches: ["12–16 lbs", "16–22 lbs", "22–27 lbs", "27–30 lbs"], cm: ["5–7 kg", "7–10 kg", "10–12 kg", "12–14 kg"] },
    ],
    source: "https://printful-demo-store.myshopify.com/products/baby-short-sleeve-one-piece-bella-canvas-100b",
    sourceLabel: "Printful’s own demo store, product size guide",
  },

  // ───────────────────────────── Gelato ─────────────────────────────
  {
    supplier: "Gelato",
    product: "Unisex tee — Bella + Canvas 3001",
    basis: "Garment measurements, laid flat (length + half chest, Gelato’s stated method; the garment-maker’s numbers, tolerance up to 1 in).",
    sizes: SIZES_XS_5XL,
    rows: BC3001_PRINTFUL,
    source: "https://www.gelato.com/blog/bella-canvas-3001-size-chart",
    sourceLabel: "Gelato’s Bella Canvas 3001 size-chart guide",
  },
  {
    supplier: "Gelato",
    product: "Hoodie — Gildan 18500 Pullover Hoodie",
    basis: "Garment measurements, laid flat. Sold by Gelato as the Gildan Pullover 18500 Hoodie.",
    sizes: SIZES_S_5XL,
    rows: G18500_ROWS,
    source: "https://paranoidprintcompany.com/products/gildan%C2%AE-18500-heavy-blend%E2%84%A2-hooded-sweatshirt",
    sourceLabel: "Gildan’s published 18500 specification",
  },

  // ───────────────────────────── Prodigi ─────────────────────────────
  {
    supplier: "Prodigi",
    product: "Classic tee — Bella + Canvas 3001 (Prodigi’s sizing)",
    basis: "Prodigi’s own published sizing for this product: chest to fit, and body length from the high point of shoulder.",
    sizes: ["S", "M", "L", "XL", "2XL", "3XL"],
    rows: [
      { label: "Chest to fit", inches: ["34–37", "38–41", "43–45", "46–49", "50–53", "54–57"], cm: ["86.4–94", "96.5–104.1", "109.2–114.3", "116.8–124.5", "127–134.6", "137.2–144.8"] },
      row("Body length from HPS", [28, 29, 30, 31, 32, 33]),
    ],
    source: "https://www.prodigi.com/products/mens-clothing/t-shirts/classic/bella-canvas-3001/",
    sourceLabel: "Prodigi product page, sizing information",
  },
  {
    supplier: "Prodigi",
    product: "Classic tee — Gildan 64000",
    basis: "Prodigi publishes this chart in millimetres; inches are their conversions. XS length is not published.",
    sizes: ["XS", "S", "M", "L", "XL", "2XL", "3XL"],
    rows: [
      { label: "Chest to fit", inches: ["32", "34", "38", "42", "46", "50", "54"], cm: ["81.2", "86.3", "96.5", "106.6", "116.8", "127", "137.1"] },
      { label: "Garment length", inches: ["—", "28", "29.2", "30.2", "31.2", "32.5", "33.5"], cm: ["—", "71.1", "74.2", "76.8", "79.3", "82.5", "85"] },
    ],
    source: "https://www.prodigi.com/products/mens-clothing/t-shirts/classic/gildan-64000/",
    sourceLabel: "Prodigi product page, sizing information",
  },
  {
    supplier: "Prodigi",
    product: "Baby tee — LAT Apparel 3322",
    basis: "Prodigi publishes this chart in millimetres; inches are their conversions.",
    sizes: ["6 months", "12 months", "18 months", "24 months"],
    rows: [
      { label: "Width", inches: ["10", "11", "12", "13"], cm: ["25.4", "27.9", "30.5", "33"] },
      { label: "Length", inches: ["12.5", "13.5", "14.4", "15.5"], cm: ["31.7", "34.2", "36.7", "39.3"] },
      { label: "Sleeve length", inches: ["3.7", "4", "4.5", "4.8"], cm: ["9.5", "10.2", "11.4", "12.1"] },
    ],
    source: "https://www.prodigi.com/products/kids-clothing/baby-t-shirts/lat-apparel-3322/",
    sourceLabel: "Prodigi product page, sizing information",
  },

  // ───────────────────────────── Gooten ─────────────────────────────
  {
    supplier: "Gooten",
    product: "Unisex tee — Bella + Canvas 3001",
    basis: "Garment measurements, laid flat — Gooten publishes this chart in inches and centimetres on the product page.",
    sizes: ["XS", "S", "M", "L", "XL", "2XL", "3XL", "4XL"],
    rows: [
      { label: "Width", inches: ["16.5", "18", "20", "22", "24", "26", "28", "30"], cm: ["41.91", "45.72", "50.8", "55.88", "60.96", "66.04", "71.12", "76.2"] },
      { label: "Length", inches: ["27", "28", "29", "30", "31", "32", "33", "34"], cm: ["68.58", "71.12", "73.66", "76.2", "78.74", "81.28", "83.82", "86.36"] },
    ],
    source: "https://www.gooten.com/print-on-demand/bella-canvas-3001-unisex-jersey-crew-neck-tee/",
    sourceLabel: "Gooten product page, size chart",
  },
  {
    supplier: "Gooten",
    product: "Hoodie — Gildan 18500 Unisex Pullover Hoodie",
    basis: "Garment measurements, laid flat — Gooten publishes this chart in inches and centimetres on the product page.",
    sizes: SIZES_S_5XL,
    rows: [
      { label: "Width", inches: ["20", "22", "24", "26", "28", "30", "32", "34"], cm: ["50.8", "55.88", "60.96", "66.04", "71.12", "76.2", "81.28", "86.36"] },
      { label: "Length", inches: ["27", "28", "29", "30", "31", "32", "33", "34"], cm: ["68.58", "71.12", "73.66", "76.2", "78.74", "81.28", "83.82", "86.36"] },
    ],
    source: "https://www.gooten.com/print-on-demand/gildan-18500-unisex-pullover-hoodie/",
    sourceLabel: "Gooten product page, size chart",
  },

  // ───────────────────────────── Teemill ─────────────────────────────
  {
    supplier: "Teemill",
    product: "Men’s tees & sweatshirts — body measurements",
    basis: "Teemill sizes by YOUR body, not the garment: measure around your chest just below your armpits. If you fall between sizes, Teemill advises the larger one.",
    sizes: SIZES_XS_5XL,
    rows: [
      { label: "Chest (body)", inches: ["34", "37", "39", "41", "46", "51", "53", "56", "63.8"], cm: ["86", "93", "99", "104", "116", "129", "135", "142", "162"] },
      { label: "Waist (body)", inches: ["28", "30", "32", "35", "39", "44", "47", "51", "54"], cm: ["71", "76", "81", "89", "99", "112", "119", "130", "137"] },
    ],
    source: "https://shop.bl.uk/pages/teemill-size-chart",
    sourceLabel: "Teemill size chart, as published on Teemill stores",
  },
  {
    supplier: "Teemill",
    product: "Women’s tees & sweatshirts — body measurements (UK sizes)",
    basis: "Teemill sizes by YOUR body: bust around the fullest part of your torso, just below your armpits.",
    sizes: ["8", "10", "12", "14", "16", "18"],
    rows: [
      { label: "Bust (body)", inches: ["33", "35", "36", "38", "41", "43"], cm: ["84", "88", "92", "97", "103", "108"] },
      { label: "Waist (body)", inches: ["26", "28", "30", "32", "34", "36"], cm: ["66", "70", "75", "80", "85", "91"] },
    ],
    source: "https://indycoffee.guide/indy-coffee-shop/clothing/t-shirts/womans-for-brew-freaks-bean-geeks/",
    sourceLabel: "Teemill size guide, as published on Teemill stores",
  },

  {
    supplier: "Teemill",
    product: "Kids' clothing — body measurements",
    basis: "Teemill's published kids' chart: the child's height and chest, in centimetres (inches converted).",
    sizes: ["3-4 years", "5-6 years", "7-8 years", "9-10 years", "11-12 years"],
    rows: [
      { label: "Height (body)", inches: ["38.6", "44.1", "49.2", "53.5", "57.9"], cm: ["98", "112", "125", "136", "147"] },
      { label: "Chest (body)", inches: ["23.6", "26", "27.6", "29.5", "33.1"], cm: ["60", "66", "70", "75", "84"] },
    ],
    source: "https://shop.bl.uk/pages/teemill-size-chart",
    sourceLabel: "Teemill size chart, as published on Teemill stores",
  },

  // ───────────────────────── SpreadConnect ─────────────────────────
  {
    supplier: "SpreadConnect",
    product: "Men’s Premium T-Shirt (slim fit)",
    basis: "Garment measurements, laid flat — SpreadConnect is Spreadshirt’s print-on-demand service; this is the published chart for its flagship men’s tee.",
    sizes: SIZES_S_5XL,
    rows: [
      row("Length", [26.5, 27.5, 28.5, 30.2, 31.5, 32, 33, 34]),
      row("Width", [17.5, 20, 21.5, 24, 25.5, 27.7, 29.5, 31.5]),
      row("Sleeve length", [8, 8.3, 9, 9.3, 9.4, 10.2, 10.5, 11]),
    ],
    source: "https://www.spreadshirt.com/marketplace-product-selection/detail/mens-premium-t-shirt-PT812?productType=812&appearance=648",
    sourceLabel: "Spreadshirt product page, size chart",
  },
];

/** Non-apparel dimensions, published by the supplier (Printful's mug specs). */
export const drinkwareDims = {
  title: "Mugs & drinkware — Printful White Glossy Mug",
  basis:
    "Finished dimensions from Printful’s published product details. For other drinkware, the product page lists the exact dimensions and capacity.",
  rows: [
    { size: "11 oz", height: "3.85 in / 9.8 cm", diameter: "3.35 in / 8.5 cm" },
    { size: "15 oz", height: "4.7 in / 12 cm", diameter: "3.35 in / 8.5 cm" },
    { size: "20 oz", height: "4.3 in / 10.9 cm", diameter: "3.7 in / 9.3 cm" },
  ],
  source: "https://theautomationblog.com/?p=247246",
  sourceLabel: "Printful’s published mug dimensions, as carried on Printful-fulfilled stores",
};
