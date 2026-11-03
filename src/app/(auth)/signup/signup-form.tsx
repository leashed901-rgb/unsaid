"use client";

import { useActionState, useState } from "react";
import { ArrowRight, MailCheck, Megaphone, ShoppingBag } from "lucide-react";
import { signUp, type AuthResult } from "../actions";
import { GoogleMark } from "@/components/google-mark";

const initialState: AuthResult = {};

const AUDIENCE_OPTIONS = [
  {
    value: "customer",
    label: "Customer",
    blurb: "Shop, design, and order pieces.",
    Icon: ShoppingBag,
  },
  {
    value: "advertiser",
    label: "Advertiser",
    blurb: "Promote products in the Ad Center.",
    Icon: Megaphone,
  },
] as const;

export function SignupForm({
  next,
  audience,
}: {
  next: string;
  audience?: string;
}) {
  const [state, formAction, pending] = useActionState(signUp, initialState);
  const [picked, setPicked] = useState(
    audience === "advertiser" ? "advertiser" : "customer"
  );
  const [terms, setTerms] = useState(false);
  const [termsError, setTermsError] = useState(false);
  const checkEmail = state.error === "__CHECK_EMAIL__";

  // Google sign-up honors the same gates as the email form: the
  // audience picked above rides the flow, and the terms agreement is
  // required first — the callback stamps the acceptance on the account.
  function goGoogle() {
    if (!terms) {
      setTermsError(true);
      return;
    }
    window.location.href = `/api/auth/google?next=${encodeURIComponent(next)}&portal=${encodeURIComponent(picked)}`;
  }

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
              <label>Joining as</label>
              <div style={{ display: "flex", gap: 10 }}>
                {AUDIENCE_OPTIONS.map(({ value, label, blurb, Icon }) => {
                  const selected = picked === value;
                  return (
                    <label
                      key={value}
                      style={{
                        flex: 1,
                        display: "flex",
                        flexDirection: "column",
                        gap: 4,
                        padding: "12px 14px",
                        borderRadius: 12,
                        border: selected
                          ? "2px solid #171420"
                          : "1px solid #d9d9de",
                        background: selected ? "#f4f2ec" : "#ffffff",
                        color: "#171420",
                        cursor: "pointer",
                      }}
                    >
                      <input
                        type="radio"
                        name="audience"
                        value={value}
                        checked={selected}
                        onChange={() => setPicked(value)}
                        style={{ position: "absolute", opacity: 0 }}
                      />
                      <span
                        style={{
                          display: "flex",
                          alignItems: "center",
                          gap: 7,
                          fontWeight: 600,
                          fontSize: 15,
                        }}
                      >
                        <Icon size={16} /> {label}
                      </span>
                      <span style={{ fontSize: 13, lineHeight: 1.45 }}>
                        {blurb}
                      </span>
                    </label>
                  );
                })}
              </div>
            </div>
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
            <div className="auth-field">
              <label
                style={{ display: "flex", gap: 9, alignItems: "flex-start", fontWeight: 400, fontSize: 13.5, lineHeight: 1.55, cursor: "pointer", color: "#171420" }}
              >
                <input
                  type="checkbox"
                  name="terms"
                  required
                  checked={terms}
                  onChange={(e) => { setTerms(e.target.checked); if (e.target.checked) setTermsError(false); }}
                  style={{ marginTop: 3, width: 16, height: 16, flexShrink: 0 }}
                />
                <span>
                  I agree to the{" "}
                  <a href="/help/terms" target="_blank" rel="noreferrer" style={{ textDecoration: "underline" }}>
                    Terms
                  </a>{" "}
                  and{" "}
                  <a href="/help/privacy" target="_blank" rel="noreferrer" style={{ textDecoration: "underline" }}>
                    Privacy Policy
                  </a>
                  .
                </span>
              </label>
            </div>
            <button type="submit" className="auth-submit" disabled={pending}>
              {pending ? "Creating account…" : <>Create account <ArrowRight size={15} /></>}
            </button>
          </form>

          <div className="auth-or"><span>or</span></div>
          {termsError && (
            <div className="auth-error">Please agree to the Terms and Privacy Policy first.</div>
          )}
          <button type="button" className="auth-google" onClick={goGoogle}>
            <GoogleMark /> Sign up with Google
          </button>
        </>
      )}

      <div className="auth-alt">
        Already have an account? <a href={`/login${next !== "/admin" ? `?next=${encodeURIComponent(next)}` : ""}`}>Sign in</a>
      </div>
    </>
  );
}
