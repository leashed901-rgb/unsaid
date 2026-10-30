"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { ArrowRight, MapPin, Package, Trash2, User } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import { primaryCtaStyle } from "@/components/commerce/cta-style";
import { PaymentMethodsCard } from "./payment-methods-card";

const money = (n: number) =>
  new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" }).format(n);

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
            <Button onClick={saveName} disabled={busy} style={primaryCtaStyle}>
              Save profile
            </Button>
          </CardContent>
        </Card>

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

        <PaymentMethodsCard />
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Package className="h-5 w-5" /> Order history
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-4 text-sm">
          {orders.length === 0 && (
            <div className="py-6 text-center">
              <p className="text-muted-foreground">No orders yet.</p>
              <Button asChild className="mt-3" style={primaryCtaStyle}>
                <Link href="/shop">Browse the shop <ArrowRight className="ml-2 h-4 w-4" /></Link>
              </Button>
            </div>
          )}
          {orders.map((o) => (
            <div key={o.id} className="rounded-md border px-4 py-3">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <p className="font-medium">
                  Order <span className="font-mono text-xs">{String(o.id).slice(0, 8)}…</span>
                </p>
                <p className="text-muted-foreground">{new Date(o.created_at).toLocaleString()}</p>
              </div>
              <p className="mt-1 text-muted-foreground">
                Status: <span className="font-medium text-foreground">{o.status}</span>
                {o.shipping_method ? ` · ${o.shipping_method}` : ""} · Total {money(Number(o.total))}
                {o.shipping_cost != null ? ` (incl. ${money(Number(o.shipping_cost))} shipping)` : ""}
              </p>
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
                        <a className="text-link" href={sh.tracking_url} target="_blank" rel="noreferrer">
                          {sh.tracking_number}
                        </a>
                      ) : (
                        <span className="font-medium text-foreground">{sh.tracking_number}</span>
                      )}
                    </>
                  ) : (
                    <>
                      Fulfillment:{" "}
                      <span className="font-medium text-foreground">{String(sh.status).replace(/_/g, " ")}</span>
                      {sh.supplier ? ` · ${sh.supplier}` : ""}
                    </>
                  )}
                </p>
              ))}
              <Link className="text-link mt-2 inline-block" href={`/checkout/success?order_id=${o.id}`}>
                View order status
              </Link>
            </div>
          ))}
        </CardContent>
      </Card>
    </div>
  );
}
