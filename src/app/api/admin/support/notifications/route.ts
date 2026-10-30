import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { notificationsFor } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function GET(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  return NextResponse.json(await notificationsFor(gate.portalUserId));
}
