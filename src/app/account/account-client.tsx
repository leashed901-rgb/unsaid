"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { ArrowRight, MapPin, MessageSquare, Package, Trash2, User } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import { primaryCtaStyle } from "@/components/commerce/cta-style";
import { PaymentMethodsCard } from "./payment-methods-card";
import { AdvertisingCard } from "./advertising-card";

const money = (n: number) =>
  new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" }).format(n);

// Plain-language status words for customers. The raw code is kept in the
// data-tip so nothing is hidden, just translated.
const STATUS_WORDS: Record<string, string> = {
  pending_payment: "Awaiting payment",
  paid: "Paid",
  pending: "Order received",
  confirmed: "Confirmed",
  processing: "Being prepared",
  unfulfilled: "Waiting to be made",
  in_production: "Being made",
  ready_to_ship: "Ready to ship",
  shipped: "Shipped",
  fulfilled: "Fulfilled",
  delivered: "Delivered",
  cancelled: "Cancelled",
  refunded: "Refunded",
  on_hold: "On hold",
  payment_failed: "Payment didn’t go through",
  draft: "Being prepared",
  submitted: "With the maker",
  failed: "There’s a problem",
  released: "Released to be made",
  picked: "Picked",
  packed: "Packed",
  staged: "Staged",
  dispatched: "Dispatched",
  completed: "Completed",
  label_created: "Label created",
  in_transit: "On its way",
};
const statusWords = (code: string) =>
  STATUS_WORDS[code] ?? String(code).replace(/_/g, " ");

// One obvious next step per status, in plain words.
function nextStepFor(status: string, hasTracking: boolean): string {
  switch (status) {
    case "shipped":
    case "dispatched":
    case "in_transit":
      return hasTracking
        ? "Your package is on its way — follow it with the carrier tracking link below."
        : "Your package is on its way — the carrier tracking link appears here as soon as it exists.";
    case "delivered":
      return "Delivered. If anything arrived damaged or wrong, mention your order number in the help center and we’ll make it right.";
    case "cancelled":
      return "This order was cancelled and nothing further will ship.";
    case "refunded":
      return "This order was refunded. The money goes back to the card you paid with.";
    case "payment_failed":
    case "pending_payment":
      return "Payment didn’t finish for this order, so nothing was made. Check out again with a different card.";
    case "on_hold":
      return "This order is on hold — we’ll be in touch about what it needs.";
    case "failed":
      return "There’s a problem with this shipment — please contact us and mention your order number.";
    default:
      return "We’re working on this order — the tracking detail below shows each step as it happens.";
  }
}

// Scroll the account page to the section named by the URL hash and put
// keyboard focus on it. Runs after the async load because the sections
// only exist once the data arrives (the loading skeleton has no targets,
// so the browser's native anchor scroll would fire too early and land
// nowhere). Also handles in-page hash changes, e.g. flyout links clicked
// while already on /account.
function scrollToHashSection() {
  if (typeof window === "undefined") return;
  const id = window.location.hash.replace(/^#/, "");
  if (!id) return;
  const el = document.getElementById(id);
  if (!el) return;
  el.scrollIntoView({ block: "start" });
  (el as HTMLElement).focus({ preventScroll: true });
}

const emptyAddress = {
  first_name: "",
  last_name: "",
  line1: "",
  line2: "",
  city: "",
  state: "",
  postal_code: "",
  country_code: "US",
  phone: "",
};

export function AccountClient() {
  const [loading, setLoading] = useState(true);
  const [profile, setProfile] = useState<any>(null);
  const [name, setName] = useState("");
  const [addresses, setAddresses] = useState<any[]>([]);
  const [orders, setOrders] = useState<any[]>([]);
  const [newAddress, setNewAddress] = useState(emptyAddress);
  const [showAddressForm, setShowAddressForm] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const [meRes, addrRes, ordRes] = await Promise.all([
        fetch("/api/customers/me", { cache: "no-store" }),
        fetch("/api/customers/me/addresses", { cache: "no-store" }),
        fetch("/api/customers/me/orders", { cache: "no-store" }),
      ]);
      if (meRes.ok) {
        const me = await meRes.json();
        setProfile(me);
        setName(me.name ?? "");
      }
      if (addrRes.ok) setAddresses((await addrRes.json()).addresses ?? []);
      if (ordRes.ok) setOrders((await ordRes.json()).orders ?? []);
    } catch (e: any) {
      setError(e.message || "Could not load your account.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  useEffect(() => {
    if (!loading) scrollToHashSection();
  }, [loading]);

  useEffect(() => {
    window.addEventListener("hashchange", scrollToHashSection);
    return () => window.removeEventListener("hashchange", scrollToHashSection);
  }, []);

  async function saveName() {
    setBusy(true);
    setError(null);
    setMessage(null);
    try {
      const res = await fetch("/api/customers/me", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ name }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Could not save your name.");
      setMessage("Profile saved.");
      await load();
    } catch (e: any) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  }

  async function addAddress() {
    setBusy(true);
    setError(null);
    setMessage(null);
    try {
      const res = await fetch("/api/customers/me/addresses", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(newAddress),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Could not save that address.");
      setNewAddress(emptyAddress);
      setShowAddressForm(false);
      setMessage("Address saved.");
      await load();
    } catch (e: any) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  }

  async function deleteAddress(id: string) {
    setBusy(true);
    try {
      await fetch(`/api/customers/me/addresses/${id}`, { method: "DELETE" });
      await load();
    } finally {
      setBusy(false);
    }
  }

  if (loading) {
    return (
      <div className="space-y-4">
        <Skeleton className="h-32 w-full" />
        <Skeleton className="h-32 w-full" />
      </div>
    );
  }

  return (
    <div className="grid gap-6 lg:grid-cols-[380px_1fr]">
      <div className="space-y-6">
        <section id="overview" tabIndex={-1} style={{ scrollMarginTop: 96 }}>
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <User className="h-5 w-5" /> Profile
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-4 text-sm">
            <div>
              <Label htmlFor="acc-name">Display name</Label>
              <Input id="acc-name" value={name} onChange={(e) => setName(e.target.value)} />
            </div>
            <p className="text-muted-foreground">
              Email: {profile?.email}
              <br />
              Member since:{" "}
              {profile?.memberSince ? new Date(profile.memberSince).toLocaleDateString() : "—"}
              <br />
              Email confirmed: {profile?.emailConfirmed ? "Yes" : "Not yet"}
            </p>
            {message && <p className="rounded-md bg-green-50 px-3 py-2 text-green-800">{message}</p>}
            {error && <p className="rounded-md bg-destructive/10 px-3 py-2 text-destructive">{error}</p>}
            <Button onClick={saveName} disabled={busy} style={primaryCtaStyle} data-tip="Saves the display name shown on your account.">
              Save profile
            </Button>
          </CardContent>
        </Card>
        </section>

        <section id="support" tabIndex={-1} style={{ scrollMarginTop: 96 }}>
          <SupportCard />
        </section>

        <section id="addresses" tabIndex={-1} style={{ scrollMarginTop: 96 }}>
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <MapPin className="h-5 w-5" /> Saved addresses
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-3 text-sm">
            {addresses.length === 0 && !showAddressForm && (
              <p className="text-muted-foreground">No saved addresses yet.</p>
            )}
            {addresses.map((a) => (
              <div key={a.id} className="flex items-start justify-between gap-3 rounded-md border px-4 py-3">
                <div>
                  <p className="font-medium">
                    {[a.first_name, a.last_name].filter(Boolean).join(" ") || "Address"}
                    {a.is_default ? " · Default" : ""}
                  </p>
                  <p className="text-muted-foreground">
                    {a.line1}
                    {a.line2 ? `, ${a.line2}` : ""}
                    <br />
                    {a.city}, {a.state} {a.postal_code} · {a.country_code ?? a.country}
                  </p>
                </div>
                <Button variant="ghost" size="icon" disabled={busy} onClick={() => deleteAddress(a.id)} aria-label="Delete address">
                  <Trash2 className="h-4 w-4" />
                </Button>
              </div>
            ))}
            {showAddressForm ? (
              <div className="grid gap-3">
                <div className="grid grid-cols-2 gap-3">
                  <Input placeholder="First name" value={newAddress.first_name} onChange={(e) => setNewAddress({ ...newAddress, first_name: e.target.value })} />
                  <Input placeholder="Last name" value={newAddress.last_name} onChange={(e) => setNewAddress({ ...newAddress, last_name: e.target.value })} />
                </div>
                <Input placeholder="Street address" value={newAddress.line1} onChange={(e) => setNewAddress({ ...newAddress, line1: e.target.value })} />
                <Input placeholder="Apartment, suite (optional)" value={newAddress.line2} onChange={(e) => setNewAddress({ ...newAddress, line2: e.target.value })} />
                <div className="grid grid-cols-2 gap-3">
                  <Input placeholder="City" value={newAddress.city} onChange={(e) => setNewAddress({ ...newAddress, city: e.target.value })} />
                  <Input placeholder="State" value={newAddress.state} onChange={(e) => setNewAddress({ ...newAddress, state: e.target.value })} />
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <Input placeholder="Postal code" value={newAddress.postal_code} onChange={(e) => setNewAddress({ ...newAddress, postal_code: e.target.value })} />
                  <Input placeholder="Country" value={newAddress.country_code} onChange={(e) => setNewAddress({ ...newAddress, country_code: e.target.value.toUpperCase() })} maxLength={2} />
                </div>
                <div className="flex gap-2">
                  <Button onClick={addAddress} disabled={busy}>Save address</Button>
                  <Button variant="ghost" onClick={() => setShowAddressForm(false)}>Cancel</Button>
                </div>
              </div>
            ) : (
              <Button variant="outline" onClick={() => setShowAddressForm(true)}>
                Add an address
              </Button>
            )}
          </CardContent>
        </Card>
        </section>

        <section id="payment-methods" tabIndex={-1} style={{ scrollMarginTop: 96 }}>
        <PaymentMethodsCard />
        </section>

        <section id="advertising" tabIndex={-1} style={{ scrollMarginTop: 96 }}>
        <AdvertisingCard />
        </section>
      </div>

      <section id="orders" tabIndex={-1} style={{ scrollMarginTop: 96 }}>
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Package className="h-5 w-5" /> Order history
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-4 text-sm">
          {orders.length === 0 && (
            <div className="py-6 text-center">
              <p className="text-muted-foreground">
                No orders yet. Orders you place will appear here, each with its
                tracking as soon as it ships.
              </p>
              <Button asChild className="mt-3" style={primaryCtaStyle}>
                <Link href="/shop">Browse the shop <ArrowRight className="ml-2 h-4 w-4" /></Link>
              </Button>
            </div>
          )}
          {orders.map((o) => {
            const displayStatus = o.erp_status ?? o.status;
            const hasTracking =
              (o.shipments ?? []).some((sh: any) => sh.tracking_number) ||
              (o.erp_shipments ?? []).some((sh: any) => sh.tracking_number);
            return (
            <div key={`${o.source}-${o.id}`} className="rounded-md border px-4 py-3">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <p className="font-medium">
                  Order{" "}
                  <span className="font-mono text-xs">
                    {o.order_number ?? `${String(o.id).slice(0, 8)}…`}
                  </span>
                </p>
                <p className="text-muted-foreground">{o.created_at ? new Date(o.created_at).toLocaleString() : "—"}</p>
              </div>
              <p className="mt-1 text-muted-foreground">
                Status:{" "}
                <span className="font-medium text-foreground" data-tip={`Order status: ${displayStatus}.`}>
                  {statusWords(displayStatus)}
                </span>
                {o.shipping_method ? ` · ${o.shipping_method}` : ""} · Total {money(Number(o.total))}
                {o.shipping_cost != null ? ` (incl. ${money(Number(o.shipping_cost))} shipping)` : ""}
              </p>
              <p className="mt-1 text-muted-foreground">{nextStepFor(displayStatus, hasTracking)}</p>
              {(o.items ?? []).map((i: any) => (
                <p key={i.id} className="mt-1 text-muted-foreground">
                  {i.product_name ?? "Item"}
                  {i.size ? ` · ${i.size}` : ""}
                  {i.color ? ` · ${i.color}` : ""}
                  {i.design_publication_id ? " · Custom design" : ""} × {i.quantity} —{" "}
                  {money(Number(i.unit_price) * i.quantity)}
                </p>
              ))}
              {(o.shipments ?? []).map((sh: any) => (
                <p key={sh.id} className="mt-1 text-muted-foreground">
                  {sh.tracking_number ? (
                    <>
                      Shipped{sh.supplier ? ` · made by ${sh.supplier}` : ""} · Tracking{" "}
                      {sh.tracking_url ? (
                        <a className="text-link" href={sh.tracking_url} target="_blank" rel="noreferrer" data-tip="Opens the carrier’s tracking page for this package.">
                          {sh.tracking_number}
                        </a>
                      ) : (
                        <span className="font-medium text-foreground">{sh.tracking_number}</span>
                      )}
                    </>
                  ) : (
                    <>
                      Fulfillment:{" "}
                      <span className="font-medium text-foreground">{statusWords(sh.status)}</span>
                      {sh.supplier ? ` · ${sh.supplier}` : ""}
                    </>
                  )}
                </p>
              ))}
              <details className="mt-2">
                <summary
                  className="text-link cursor-pointer"
                  data-tip="Opens the full tracking timeline, warehouse shipments, and carrier links for this order."
                >
                  Tracking detail
                </summary>
                <div className="mt-2 space-y-2">
                  {(o.timeline ?? []).length > 0 ? (
                    <div>
                      <p className="font-medium">Order progress</p>
                      {(o.timeline ?? []).slice().reverse().map((t: any, idx: number) => (
                        <p key={`${t.changed_at}-${idx}`} className="mt-1 text-muted-foreground">
                          {statusWords(t.to_status)}
                          {t.changed_at ? ` · ${new Date(t.changed_at).toLocaleString()}` : ""}
                        </p>
                      ))}
                    </div>
                  ) : (
                    <p className="text-muted-foreground">No tracking updates yet — progress appears here as the order moves.</p>
                  )}
                  {(o.erp_fulfillments ?? []).map((f: any) => (
                    <p key={f.id} className="text-muted-foreground">
                      Warehouse fulfillment{f.fulfillment_number ? ` ${f.fulfillment_number}` : ""}:{" "}
                      <span className="font-medium text-foreground">{statusWords(f.status)}</span>
                      {f.dispatched_at ? ` · dispatched ${new Date(f.dispatched_at).toLocaleString()}` : ""}
                    </p>
                  ))}
                  {(o.erp_shipments ?? []).map((sh: any) => (
                    <p key={sh.id} className="text-muted-foreground">
                      Warehouse shipment{sh.shipment_number ? ` ${sh.shipment_number}` : ""}:{" "}
                      <span className="font-medium text-foreground">{statusWords(sh.status)}</span>
                      {sh.tracking_number ? (
                        <>
                          {" · Tracking "}
                          {sh.tracking_url ? (
                            <a className="text-link" href={sh.tracking_url} target="_blank" rel="noreferrer" data-tip="Opens the carrier’s tracking page for this package.">
                              {sh.tracking_number}
                            </a>
                          ) : (
                            <span className="font-medium text-foreground">{sh.tracking_number}</span>
                          )}
                        </>
                      ) : (
                        " · no carrier tracking yet"
                      )}
                    </p>
                  ))}
                  {(o.shipments ?? []).length === 0 &&
                    (o.erp_shipments ?? []).length === 0 &&
                    (o.erp_fulfillments ?? []).length === 0 && (
                      <p className="text-muted-foreground">
                        Nothing has shipped yet. When it does, the carrier tracking link shows up here.
                      </p>
                    )}
                </div>
              </details>
              {o.source === "storefront" ? (
                <Link className="text-link mt-2 inline-block" href={`/checkout/success?order_id=${o.id}`} data-tip="Opens the checkout confirmation page for this order, with its payment and fulfillment status.">
                  View order status
                </Link>
              ) : (
                <p className="mt-2 text-muted-foreground">
                  This order was placed for you by the shop — its tracking above is the full record.
                </p>
              )}
            </div>
            );
          })}
        </CardContent>
      </Card>
      </section>
    </div>
  );
}

/* Support status on the account overview — the signed-in shopper's
   pointer to their conversations: how many are open, and the thread
   one click away on /help. Live data from the customer support API;
   renders nothing extra when the account has never written in. */
function SupportCard() {
  const [tickets, setTickets] = useState<any[] | null>(null);
  useEffect(() => {
    fetch("/api/customer/support/tickets", { cache: "no-store" })
      .then((r) => (r.ok ? r.json() : { tickets: [] }))
      .then((j) => setTickets(Array.isArray(j.tickets) ? j.tickets : []))
      .catch(() => setTickets([]));
  }, []);
  const open = (tickets ?? []).filter((t) => t.status === "open" || t.status === "pending");
  const latest = open[0] ?? (tickets ?? [])[0];
  const label = (st: string) => ({ open: "Open", pending: "Waiting for you", resolved: "Resolved", closed: "Closed" } as Record<string, string>)[st] ?? st;
  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <MessageSquare className="h-5 w-5" /> Support
        </CardTitle>
      </CardHeader>
      <CardContent className="space-y-3 text-sm">
        {tickets === null ? (
          <p className="text-muted-foreground">Loading your conversations…</p>
        ) : latest ? (
          <>
            <p>
              {open.length > 0
                ? <>You have <strong>{open.length} open conversation{open.length === 1 ? "" : "s"}</strong> with the team.</>
                : <>Your most recent conversation is {label(latest.status).toLowerCase()}.</>}
              {" "}Latest: <strong>{latest.ticketRef}</strong> — {latest.subject} ({label(latest.status)}).
            </p>
            <Link
              href={`/help?ticket=${latest.ticketRef}`}
              className="inline-flex items-center gap-1 font-medium underline underline-offset-4"
              data-tip="Opens your support conversation on the help page."
            >
              View your conversation <ArrowRight className="h-4 w-4" />
            </Link>
          </>
        ) : (
          <>
            <p className="text-muted-foreground">No support conversations yet — when you write to us, the whole thread lives here and on the help page.</p>
            <Link href="/help" className="inline-flex items-center gap-1 font-medium underline underline-offset-4">
              Go to Help &amp; care <ArrowRight className="h-4 w-4" />
            </Link>
          </>
        )}
      </CardContent>
    </Card>
  );
}
