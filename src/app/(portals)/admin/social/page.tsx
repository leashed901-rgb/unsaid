import { Suspense } from "react";
import PublishingStudio from "./PublishingStudio";

// Social — the Publishing Studio (owner's design). Composing, scheduling
// and the queue, wired to the social engine's posts/accounts APIs.
// Oversight (connection health across accounts) lives at /admin/social/oversight.
export default function SocialPage() {
  return (
    <Suspense fallback={null}>
      <PublishingStudio />
    </Suspense>
  );
}
