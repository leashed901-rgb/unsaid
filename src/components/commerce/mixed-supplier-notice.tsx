"use client";

import { AlertTriangle } from "lucide-react";
import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert";

/**
 * Mixed-supplier cart notice. Wording matches the design studio's
 * collection builder exactly ("Ships separately — N suppliers" /
 * "These items come from different suppliers…") so customers hear one
 * consistent message in the studio, the cart, and checkout.
 */
export function MixedSupplierNotice({
  supplierCount,
  groups,
}: {
  supplierCount: number;
  groups: { supplier_id: string; supplier_name: string; labels: string[] }[];
}) {
  if (supplierCount < 2) return null;
  return (
    <Alert variant="destructive">
      <AlertTriangle className="h-4 w-4" />
      <AlertTitle>Ships separately — {supplierCount} suppliers</AlertTitle>
      <AlertDescription>
        <p className="mb-2">
          These items come from different suppliers. You will receive{" "}
          <strong>separate shipments</strong>.
        </p>
        <ul className="space-y-1">
          {groups.map((g) => (
            <li key={g.supplier_id} className="text-sm">
              <strong>{g.supplier_name}:</strong> {g.labels.join(", ")}
            </li>
          ))}
        </ul>
      </AlertDescription>
    </Alert>
  );
}
