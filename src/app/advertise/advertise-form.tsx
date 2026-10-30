"use client";

import { useActionState } from "react";
import { ArrowRight } from "lucide-react";
import { signIn, type AuthResult } from "@/app/(auth)/actions";

const initialState: AuthResult = {};

/**
 * Advertiser sign-in for the Ad Center door (/advertise). Posts to the
 * same signIn action as the admin login, with next=/advertise: the
 * action sends the user back here, and the /advertise page — now
 * seeing a session — continues them into the advertising portal
 * at /ads.
 */
export function AdvertiseForm() {
  const [state, formAction, pending] = useActionState(signIn, initialState);

  return (
    <>
      <h2>Advertiser sign in.</h2>
      <p>
        This is where advertisers sign in to the Ad Center — the place to
        run ads on the UnSaid store, manage your campaigns, and see how
        your ads are doing.
      </p>

      {state.error && <div className="auth-error">{state.error}</div>}

      <form action={formAction}>
        <input type="hidden" name="next" value="/advertise" />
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
          {pending ? "Signing in…" : <>Sign in to the Ad Center <ArrowRight size={15} /></>}
        </button>
      </form>

      <div className="auth-alt">
        New to the Ad Center?{" "}
        <a href={`/signup?next=${encodeURIComponent("/advertise")}`}>Create an account</a>
      </div>
    </>
  );
}
