"use client";

import { useActionState } from "react";
import { ArrowRight, MailCheck } from "lucide-react";
import { signUp, type AuthResult } from "../actions";

const initialState: AuthResult = {};

export function SignupForm({ next }: { next: string }) {
  const [state, formAction, pending] = useActionState(signUp, initialState);
  const checkEmail = state.error === "__CHECK_EMAIL__";

  return (
    <>
      <h2>Create your account.</h2>
      <p>Join UnSaid to design, publish, and share pieces that say what matters.</p>

      {checkEmail ? (
        <div className="auth-success">
          <span style={{ display: "flex", alignItems: "center", gap: 9, marginBottom: 8 }}>
            <MailCheck size={17} /> Check your inbox
          </span>
          We sent a confirmation link to your email. Click it to finish creating
          your account.
        </div>
      ) : (
        <>
          {state.error && <div className="auth-error">{state.error}</div>}

          <form action={formAction}>
            <input type="hidden" name="next" value={next} />
            <div className="auth-field">
              <label htmlFor="name">Your name</label>
              <input
                id="name"
                name="name"
                type="text"
                autoComplete="name"
                placeholder="What should we call you?"
              />
            </div>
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
                autoComplete="new-password"
                placeholder="At least 8 characters"
                required
                minLength={8}
              />
            </div>
            <button type="submit" className="auth-submit" disabled={pending}>
              {pending ? "Creating account…" : <>Create account <ArrowRight size={15} /></>}
            </button>
          </form>
        </>
      )}

      <div className="auth-alt">
        Already have an account? <a href={`/login${next !== "/admin" ? `?next=${encodeURIComponent(next)}` : ""}`}>Sign in</a>
      </div>
    </>
  );
}
