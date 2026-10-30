/**
 * /api/admin/inspire
 *
 * Server-side image generation endpoint for the Fabric Design Studio.
 *
 * The client posts `{ prompt: string, style?: string }` and receives
 * `{ imageUrl: string }`. The server is the ONLY place the image-
 * generation API key lives — it is read from `process.env.POLLINATIONS_API_KEY`
 * or `process.env.ZAI_API_KEY` and never sent to the browser.
 *
 * Implementation uses the z-ai-web-dev-sdk's `images.generations.create`
 * capability (see `/skills/image-generation/SKILL.md`). The SDK returns
 * a base64-encoded PNG; we decode it, write it to `public/inspire-img/`
 * under a unique filename, and return a publicly-loadable URL.
 *
 * If no API key is configured, we return 503 with a friendly message.
 */

import { promises as fs } from "node:fs";
import path from "node:path";
import type { NextRequest } from "next/server";
import { requireAdminApi } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

interface InspireBody {
  prompt?: unknown;
  style?: unknown;
}

interface ZaiImageResponse {
  data?: Array<{ base64?: string }>;
}

const OUTPUT_DIR = path.join(process.cwd(), "public", "inspire-img");

function safeName(s: string): string {
  return s
    .toLowerCase()
    .replace(/[^a-z0-9_-]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 40) || "concept";
}

function buildFullPrompt(prompt: string, style?: string): string {
  const parts = [prompt, style, "high quality", "transparent or solid background, centered, suitable for apparel print"];
  return parts.filter(Boolean).join(", ");
}

export async function POST(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  let body: InspireBody = {};
  try {
    body = (await req.json()) as InspireBody;
  } catch {
    return Response.json({ error: "Invalid JSON body" }, { status: 400 });
  }

  const promptRaw = typeof body.prompt === "string" ? body.prompt.trim() : "";
  if (!promptRaw) {
    return Response.json({ error: "Prompt is required" }, { status: 400 });
  }
  const style = typeof body.style === "string" && body.style.trim() ? body.style.trim() : undefined;
  const fullPrompt = buildFullPrompt(promptRaw, style);

  // API key check — server-side only. The browser never sees this value.
  const apiKey =
    process.env.POLLINATIONS_API_KEY ||
    process.env.ZAI_API_KEY ||
    process.env.ZAI_API_KEY ||
    "";
  if (!apiKey) {
    return Response.json(
      {
        error:
          "Image generation is not configured. Set POLLINATIONS_API_KEY or ZAI_API_KEY in the server environment to enable AI inspiration.",
      },
      { status: 503 },
    );
  }

  // The z-ai-web-dev-sdk reads its credentials from env automatically;
  // we only need to verify the env var is present so we can short-circuit
  // with a helpful 503 instead of letting the SDK throw.
  let ZAI: typeof import("z-ai-web-dev-sdk").default | null = null;
  try {
    ZAI = (await import("z-ai-web-dev-sdk")).default;
  } catch {
    return Response.json(
      { error: "Image generation SDK is not installed on the server." },
      { status: 503 },
    );
  }

  let base64: string | null = null;
  try {
    const zai = await ZAI.create();
    const response: ZaiImageResponse = await zai.images.generations.create({
      prompt: fullPrompt,
      size: "1024x1024",
    });
    base64 = response.data?.[0]?.base64 ?? null;
  } catch (err) {
    return Response.json(
      {
        error:
          "Image generation failed: " +
          (err instanceof Error ? err.message : "unknown error"),
      },
      { status: 502 },
    );
  }

  if (!base64) {
    return Response.json(
      { error: "Image generation returned no image data." },
      { status: 502 },
    );
  }

  // Persist the PNG to public/inspire-img/<slug>.<timestamp>.png and return
  // a relative URL the client can load into Konva.
  await fs.mkdir(OUTPUT_DIR, { recursive: true });
  const slug = safeName(promptRaw);
  const filename = `${slug}-${Date.now()}.png`;
  const filepath = path.join(OUTPUT_DIR, filename);
  try {
    await fs.writeFile(filepath, Buffer.from(base64, "base64"));
  } catch (err) {
    return Response.json(
      {
        error:
          "Failed to persist generated image: " +
          (err instanceof Error ? err.message : "unknown error"),
      },
      { status: 500 },
    );
  }

  return Response.json({
    imageUrl: `/inspire-img/${filename}`,
    prompt: promptRaw,
    style,
  });
}

export async function GET() {
  const gate = await requireAdminApi();
  if (gate) return gate;
  return Response.json({
    endpoint: "/api/admin/inspire",
    method: "POST",
    body: { prompt: "string (required)", style: "string (optional)" },
    returns: { imageUrl: "string" },
    configured: Boolean(
      process.env.POLLINATIONS_API_KEY || process.env.ZAI_API_KEY,
    ),
  });
}
