"use client";

import { useActionState } from "react";
import { ArrowRight } from "lucide-react";
import { signIn, type AuthResult } from "../actions";

const initialState: AuthResult = {};

export function LoginForm({ next, confirmError }: { next: string; confirmError: boolean }) {
  const [state, formAction, pending] = useActionState(signIn, initialState);

  return (
    <>
      <h2>Welcome back.</h2>
      <p>Sign in to manage your studio, collections, and orders.</p>

      {confirmError && (
        <div className="auth-error">
          That confirmation link didn&apos;t work. Try signing in — or request a
          new link from your inbox.
        </div>
      )}
      {state.error && <div className="auth-error">{state.error}</div>}

      <form action={formAction}>
        <input type="hidden" name="next" value={next} />
        <div className="auth-field">
          <label htmlFor="email">Email</label>
          <input
            id="email"
            name="email"
            type="email"
            autoComplete="email"
            placeholder="you@example.com"
            required
          />
        </div>
        <div className="auth-field">
          <label htmlFor="password">Password</label>
          <input
            id="password"
            name="password"
            type="password"
            autoComplete="current-password"
            placeholder="••••••••"
            required
          />
        </div>
        <button type="submit" className="auth-submit" disabled={pending}>
          {pending ? "Signing in…" : <>Sign in <ArrowRight size={15} /></>}
        </button>
      </form>

      <div className="auth-alt">
        New to UnSaid? <a href={`/signup${next !== "/admin" ? `?next=${encodeURIComponent(next)}` : ""}`}>Create an account</a>
      </div>
    </>
  );
}
