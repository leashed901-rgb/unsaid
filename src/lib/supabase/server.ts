import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";

/**
 * Server-side Supabase client for auth (uses anon key, respects RLS,
 * reads/writes the auth session via cookies).
 *
 * Use in Server Components, Server Actions, and Route Handlers.
 * For service-role (bypasses RLS) work, use createServerClient()
 * from @/lib/supabase instead.
 */
export async function createAuthClient() {
  const cookieStore = await cookies();

  return createServerClient(
    process.env.SUPABASE_URL!,
    process.env.SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll();
        },
        setAll(cookiesToSet) {
          try {
            cookiesToSet.forEach(({ name, value, options }) =>
              cookieStore.set(name, value, options)
            );
          } catch {
            // Called from a Server Component — cookies can only be
            // modified in a Server Action or Route Handler. The
            // middleware refresh keeps the session alive instead.
          }
        },
      },
    }
  );
}
