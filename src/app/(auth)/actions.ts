"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { createAuthClient } from "@/lib/supabase/server";

export type AuthResult = { error?: string };

/**
 * Email + password sign in. On success the session cookie is set by
 * @supabase/ssr and the user is sent to `next` (default /admin).
 */
export async function signIn(
  prevState: AuthResult,
  formData: FormData
): Promise<AuthResult> {
  const email = String(formData.get("email") ?? "").trim();
  const password = String(formData.get("password") ?? "");
  const next = String(formData.get("next") ?? "/admin") || "/admin";

  if (!email || !password) {
    return { error: "Enter your email and password." };
  }

  const supabase = await createAuthClient();
  const { error } = await supabase.auth.signInWithPassword({ email, password });

  if (error) {
    return { error: error.message };
  }

  revalidatePath("/", "layout");
  redirect(next);
}

/**
 * Email + password sign up. If Supabase email confirmation is enabled,
 * the user gets a "check your inbox" message; otherwise they're signed
 * straight in and sent to `next`.
 */
export async function signUp(
  prevState: AuthResult,
  formData: FormData
): Promise<AuthResult> {
  const email = String(formData.get("email") ?? "").trim();
  const password = String(formData.get("password") ?? "");
  const next = String(formData.get("next") ?? "/admin") || "/admin";

  if (!email || !password) {
    return { error: "Enter your email and password." };
  }
  if (password.length < 8) {
    return { error: "Password must be at least 8 characters." };
  }

  const supabase = await createAuthClient();
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: {
      emailRedirectTo: `${process.env.NEXTAUTH_URL ?? ""}/auth/callback?next=${encodeURIComponent(next)}`,
    },
  });

  if (error) {
    return { error: error.message };
  }

  // No session yet = email confirmation required.
  if (data.user && !data.session) {
    return { error: "__CHECK_EMAIL__" };
  }

  revalidatePath("/", "layout");
  redirect(next);
}

/** Signs the user out and returns them to the storefront. */
export async function signOut() {
  const supabase = await createAuthClient();
  await supabase.auth.signOut();
  revalidatePath("/", "layout");
  redirect("/login");
}
