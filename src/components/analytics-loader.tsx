"use client";

import { useEffect, useRef } from "react";
import { CONSENT_CHANGED_EVENT, readConsentCookie } from "@/lib/consent";

/**
 * Loads GA4 and/or PostHog on the storefront when she has connected
 * them on the Connections & Keys page. Configuration comes from
 * /api/public/analytics-config (public-safe values only). Nothing
 * loads when nothing is connected.
 *
 * CONSENT GATE (2026-10-30, adapted from All About Pawz): nothing
 * fires before consent. The loaders run only when the visitor's
 * consent record grants analytics. With no record yet (banner
 * unanswered) or analytics denied, no tag script is added and no
 * pageview is captured. When the visitor grants analytics later
 * (Accept All, or Save Preferences with analytics on), the
 * consent-changed event loads the tags then.
 */
export default function AnalyticsLoader() {
  const loaded = useRef(false);

  useEffect(() => {
    let cancelled = false;

    const load = async () => {
      if (loaded.current) return;
      try {
        const res = await fetch("/api/public/analytics-config");
        if (!res.ok || cancelled) return;
        const cfg = await res.json();
        if (cancelled) return;
        loaded.current = true;

        if (cfg.ga4MeasurementId && !(window as any).gtag) {
          const s = document.createElement("script");
          s.async = true;
          s.src = `https://www.googletagmanager.com/gtag/js?id=${encodeURIComponent(cfg.ga4MeasurementId)}`;
          document.head.appendChild(s);
          const inline = document.createElement("script");
          inline.text = `window.dataLayer = window.dataLayer || []; function gtag(){dataLayer.push(arguments);} window.gtag = gtag; gtag('js', new Date()); gtag('config', '${cfg.ga4MeasurementId}');`;
          document.head.appendChild(inline);
        }

        if (cfg.posthogKey && !(window as any).posthog) {
          const ph = document.createElement("script");
          ph.async = true;
          ph.src = `${cfg.posthogHost || "https://us.i.posthog.com"}/static/array.js`;
          ph.onload = () => {
            try {
              (window as any).posthog?.init(cfg.posthogKey, {
                api_host: cfg.posthogHost || "https://us.i.posthog.com",
                capture_pageview: true,
              });
            } catch {
              /* analytics must never break the store */
            }
          };
          document.head.appendChild(ph);
        }
      } catch {
        /* analytics must never break the store */
      }
    };

    // Only load now if analytics is already granted. No record or a
    // denial means: load nothing, and wait for a grant event.
    try {
      if (readConsentCookie()?.analytics) void load();
    } catch {
      /* consent unreadable — load nothing until granted */
    }

    const onConsent = (e: Event) => {
      const detail = (e as CustomEvent).detail as { analytics?: boolean } | undefined;
      const granted = detail?.analytics ?? readConsentCookie()?.analytics ?? false;
      if (granted) void load();
    };
    window.addEventListener(CONSENT_CHANGED_EVENT, onConsent);
    return () => {
      cancelled = true;
      window.removeEventListener(CONSENT_CHANGED_EVENT, onConsent);
    };
  }, []);
  return null;
}
