"use client";

import { useEffect } from "react";

/**
 * Loads GA4 and/or PostHog on the storefront when she has connected
 * them on the Connections & Keys page. Configuration comes from
 * /api/public/analytics-config (public-safe values only). Nothing
 * loads when nothing is connected.
 */
export default function AnalyticsLoader() {
  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const res = await fetch("/api/public/analytics-config");
        if (!res.ok) return;
        const cfg = await res.json();
        if (cancelled) return;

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
    })();
    return () => {
      cancelled = true;
    };
  }, []);
  return null;
}
