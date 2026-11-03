"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { Bookmark, Share2 } from "lucide-react";
import { OrderCard, Thumb, fmtDay, isDelivered } from "./order-card";
import { PaymentMethodsCard } from "./payment-methods-card";
import { AdvertisingCard } from "./advertising-card";

// The account center sections, converted from Sunny's mockup
// (UnSaid_customer_account__mockup___1.html) onto the real customer
// APIs: Overview / Orders / Saved / My posts / Notifications /
// Preferences / Help and care. Every control here calls a real
// endpoint; anything the platform cannot do yet is left out and
// reported, never faked.

function useToast(): [string | null, (m: string) => void] {
  const [toast, setToast] = useState<string | null>(null);
  const show = useCallback((m: string) => {
    setToast(m);
    window.setTimeout(() => setToast(null), 2400);
  }, []);
  return [toast, show];
}

function Toast({ msg }: { msg: string | null }) {
  if (!msg) return null;
  return (
    <div className="ua-toast" role="status">
      {msg}
    </div>
  );
}

async function jfetch(url: string, init?: RequestInit) {
  const res = await fetch(url, { cache: "no-store", ...init });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.error || `Request failed (${res.status})`);
  return data;
}

// ---------------------------------------------------------------- Overview

export function OverviewSection() {
  const [toast, showToast] = useToast();
  const [profile, setProfile] = useState<any>(null);
  const [orders, setOrders] = useState<any[]>([]);
  const [saved, setSaved] = useState<any[]>([]);
  const [posts, setPosts] = useState<any[]>([]);
  const [name, setName] = useState("");
  const [busy, setBusy] = useState(false);
  const [loading, setLoading] = useState(true);

  const load = useCallback(async () => {
    const [me, ord, wl, ps] = await Promise.allSettled([
      jfetch("/api/customers/me"),
      jfetch("/api/customers/me/orders"),
      jfetch("/api/customers/me/wishlist"),
      jfetch("/api/customers/me/posts"),
    ]);
    if (me.status === "fulfilled") {
      setProfile(me.value);
      setName(me.value.name ?? "");
    }
    if (ord.status === "fulfilled") setOrders(ord.value.orders ?? []);
    if (wl.status === "fulfilled") setSaved(wl.value.items ?? []);
    if (ps.status === "fulfilled") setPosts(ps.value.posts ?? []);
    setLoading(false);
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  async function saveName() {
    if (!name.trim()) {
      showToast("Enter a name first");
      return;
    }
    setBusy(true);
    try {
      await jfetch("/api/customers/me", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ name: name.trim() }),
      });
      showToast("Saved");
      await load();
    } catch (e: any) {
      showToast(e.message || "Could not save your name.");
    } finally {
      setBusy(false);
    }
  }

  const readyToReview = useMemo(() => {
    const out: { order: any; item: any }[] = [];
    for (const o of orders) {
      if (!isDelivered(o)) continue;
      for (const item of o.items || []) out.push({ order: o, item });
    }
    return out;
  }, [orders]);

  const postCounts = {
    live: posts.filter((p) => p.status === "published").length,
    pending: posts.filter((p) => p.status === "pending").length,
    rejected: posts.filter((p) => p.status === "rejected").length,
  };

  if (loading) return <p className="ua-mut">Loading your account…</p>;

  return (
    <>
      {!profile?.name && (
        <div className="ua-nudge">
          <p>
            <b>Add a display name.</b> It&rsquo;s how you&rsquo;ll appear when
            you like, comment, or post. We never show your email.
          </p>
          <input
            className="ua-input"
            type="text"
            placeholder="Display name"
            aria-label="Display name"
            value={name}
            onChange={(e) => setName(e.target.value)}
          />
          <button className="ua-btn sm" onClick={saveName} disabled={busy}>
            Save name
          </button>
        </div>
      )}

      <section className="ua-blk">
        <h2 className="ua-h2">
          {profile?.name ? `Hello, ${profile.name}.` : "Your latest order"}
        </h2>
        <p className="ua-sub">
          Orders are made to order, so each one shows where it is.
        </p>
        {orders.length ? (
          <OrderCard order={orders[0]} onToast={showToast} />
        ) : (
          <p className="ua-mut">
            No orders yet. <Link href="/shop">Browse the shop</Link>.
          </p>
        )}
        <p className="ua-sub" style={{ marginTop: 12 }}>
          Ordered as a guest? <Link href="/track-order">Find it with your email</Link>.
        </p>
      </section>

      <section className="ua-blk">
        <div className="ua-cols">
          <div>
            <h2 className="ua-h2">Ready to review</h2>
            <p className="ua-sub">
              Delivered items you can review or share photos and video of.
            </p>
            {readyToReview.length ? (
              readyToReview.map(({ order, item }) => (
                <div
                  className="ua-item"
                  style={{ border: 0, padding: "8px 0" }}
                  key={item.id}
                >
                  <Thumb src={item.image_url} name={item.product_name} />
                  <div className="nm">
                    <div>{item.product_name ?? "Item"}</div>
                    <div className="ua-mut">
                      Delivered {fmtDay(order.created_at)}
                    </div>
                  </div>
                  <Link className="ua-btn sm" href={`/account/posts?item=${item.id}`}>
                    Write
                  </Link>
                </div>
              ))
            ) : (
              <p className="ua-mut">
                Nothing yet. Items appear here once they arrive.
              </p>
            )}
          </div>
          <div>
            <h2 className="ua-h2">Your posts</h2>
            <p className="ua-sub">
              {postCounts.live} live, {postCounts.pending} in review,{" "}
              {postCounts.rejected} needs changes.
            </p>
            <Link className="ua-btn ghost sm" href="/account/posts">
              See my posts
            </Link>
          </div>
        </div>
      </section>

      <section className="ua-blk">
        <div className="ua-row" style={{ justifyContent: "space-between" }}>
          <h2 className="ua-h2">Saved</h2>
          <Link href="/account/saved" className="ua-mut">
            See all {saved.length}
          </Link>
        </div>
        <p className="ua-sub">Only you can see what you save.</p>
        {saved.length ? (
          <div className="ua-strip">
            {saved.map((s) => (
              <Link key={s.id} href={s.slug ? `/product/${s.slug}` : "/account/saved"}>
                <Thumb src={s.image_url} name={s.name} big />
              </Link>
            ))}
          </div>
        ) : (
          <p className="ua-mut">Nothing saved yet.</p>
        )}
      </section>
      <Toast msg={toast} />
    </>
  );
}

// ------------------------------------------------------------------ Orders

export function OrdersSection() {
  const [toast, showToast] = useToast();
  const [orders, setOrders] = useState<any[] | null>(null);
  const [filter, setFilter] = useState<"all" | "progress" | "done">("all");

  useEffect(() => {
    jfetch("/api/customers/me/orders")
      .then((j) => setOrders(j.orders ?? []))
      .catch(() => setOrders([]));
  }, []);

  const shown = (orders ?? []).filter((o) =>
    filter === "all" ? true : filter === "done" ? isDelivered(o) : !isDelivered(o)
  );

  return (
    <section className="ua-blk">
      <h2 className="ua-h2">Orders</h2>
      <p className="ua-sub">Track, return, reorder, or review any item.</p>
      <div className="ua-tabs">
        {(
          [
            ["all", "All"],
            ["progress", "In progress"],
            ["done", "Delivered"],
          ] as const
        ).map(([key, label]) => (
          <button
            key={key}
            aria-pressed={filter === key}
            onClick={() => setFilter(key)}
          >
            {label}
          </button>
        ))}
      </div>
      {orders === null ? (
        <p className="ua-mut">Loading your orders…</p>
      ) : shown.length ? (
        <div style={{ display: "grid", gap: 16 }}>
          {shown.map((o) => (
            <OrderCard key={`${o.source}-${o.id}`} order={o} full onToast={showToast} />
          ))}
        </div>
      ) : (
        <p className="ua-mut">
          {orders.length
            ? "No orders in this view."
            : "No orders yet. Orders you place will appear here, each with its tracking as soon as it ships."}
        </p>
      )}
      <Toast msg={toast} />
    </section>
  );
}

// ------------------------------------------------------------------- Saved

export function SavedSection() {
  const [toast, showToast] = useToast();
  const [items, setItems] = useState<any[] | null>(null);

  const load = useCallback(async () => {
    try {
      const j = await jfetch("/api/customers/me/wishlist");
      setItems(j.items ?? []);
    } catch {
      setItems([]);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  async function unsave(productId: string) {
    try {
      await jfetch(`/api/customers/me/wishlist?product_id=${encodeURIComponent(productId)}`, {
        method: "DELETE",
      });
      showToast("Removed from saved");
      await load();
    } catch (e: any) {
      showToast(e.message || "Could not remove that item.");
    }
  }

  async function share(item: any) {
    const url = `${window.location.origin}/product/${item.slug ?? item.product_id}`;
    try {
      await navigator.clipboard.writeText(url);
      showToast("Link copied");
    } catch {
      showToast(url);
    }
  }

  return (
    <section className="ua-blk">
      <h2 className="ua-h2">Saved</h2>
      <p className="ua-sub">Saved items are private — only you can see this list.</p>
      {items === null ? (
        <p className="ua-mut">Loading your saved items…</p>
      ) : items.length ? (
        <div className="ua-grid">
          {items.map((item) => (
            <div className="ua-pc" key={item.id}>
              <Link href={item.slug ? `/product/${item.slug}` : "#"} className="img" style={{ display: "grid" }}>
                <div className="img">
                  {item.image_url ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img src={item.image_url} alt="" loading="lazy" />
                  ) : (
                    <span className="init">
                      {(item.name || "U").trim().charAt(0).toUpperCase()}
                    </span>
                  )}
                </div>
              </Link>
              <div className="nm">{item.name ?? "Product"}</div>
              <div className="meta">
                <span />
                <span>{item.price != null ? `$${Number(item.price).toFixed(2)}` : ""}</span>
              </div>
              <div className="ua-acts">
                <button className="ua-ic on" onClick={() => unsave(item.product_id)} aria-pressed="true" aria-label="Saved — tap to remove">
                  <Bookmark size={18} fill="currentColor" /> Saved
                </button>
                <button className="ua-ic" onClick={() => share(item)} aria-label="Share">
                  <Share2 size={18} /> Share
                </button>
              </div>
            </div>
          ))}
        </div>
      ) : (
        <>
          <p className="ua-mut">
            Nothing saved. Tap the bookmark on any product to keep it here.
          </p>
          <Link className="ua-btn" href="/shop">
            Browse the shop
          </Link>
        </>
      )}
      <Toast msg={toast} />
    </section>
  );
}

// ------------------------------------------------------------------- Posts

const POST_STATUS: Record<string, { label: string; cls: string }> = {
  published: { label: "Live", cls: "ok" },
  pending: { label: "In review", cls: "warn" },
  rejected: { label: "Needs changes", cls: "bad" },
};

export function PostsSection() {
  const [toast, showToast] = useToast();
  const searchParams = useSearchParams();
  const preselect = searchParams.get("item");
  const [posts, setPosts] = useState<any[] | null>(null);
  const [deliveredItems, setDeliveredItems] = useState<any[]>([]);
  const [composerOpen, setComposerOpen] = useState(false);
  const [itemId, setItemId] = useState<string>("");
  const [rating, setRating] = useState(0);
  const [text, setText] = useState("");
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    try {
      const j = await jfetch("/api/customers/me/posts");
      setPosts(j.posts ?? []);
    } catch {
      setPosts([]);
    }
    try {
      const j = await jfetch("/api/customers/me/orders");
      const flat: any[] = [];
      for (const o of j.orders ?? []) {
        if (!isDelivered(o)) continue;
        for (const item of o.items || []) {
          flat.push({ ...item, order_number: o.order_number });
        }
      }
      setDeliveredItems(flat);
    } catch {
      setDeliveredItems([]);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  useEffect(() => {
    if (preselect && deliveredItems.some((i) => i.id === preselect)) {
      setItemId(preselect);
      setComposerOpen(true);
    }
  }, [preselect, deliveredItems]);

  async function submit() {
    if (!itemId) {
      showToast("Choose the item first");
      return;
    }
    if (!rating && !text.trim()) {
      showToast("Add a rating or a few words first");
      return;
    }
    setBusy(true);
    try {
      await jfetch("/api/customers/me/posts", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          order_item_id: itemId,
          rating: rating || null,
          body: text.trim(),
        }),
      });
      setComposerOpen(false);
      setRating(0);
      setText("");
      showToast("Submitted for review. We'll tell you when it's live.");
      await load();
    } catch (e: any) {
      showToast(e.message || "Could not submit your post.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <section className="ua-blk">
      <div className="ua-row" style={{ justifyContent: "space-between" }}>
        <div>
          <h2 className="ua-h2">My posts</h2>
          <p className="ua-sub">Photos and videos wait for approval before they go live.</p>
        </div>
        <button
          className="ua-btn"
          onClick={() => setComposerOpen(true)}
          disabled={!deliveredItems.length}
          title={deliveredItems.length ? undefined : "Delivered items you bought can be reviewed"}
        >
          Create a post
        </button>
      </div>
      {posts === null ? (
        <p className="ua-mut">Loading your posts…</p>
      ) : posts.length ? (
        <div className="ua-list">
          {posts.map((p) => {
            const st = POST_STATUS[p.status] ?? { label: p.status, cls: "warn" };
            return (
              <div key={p.id}>
                <Thumb name={p.product_name} />
                <div style={{ flex: 1 }}>
                  <div>
                    <b>{p.title || p.product_name || "Your post"}</b>{" "}
                    <span className={`ua-pillst ${st.cls}`}>{st.label}</span>
                  </div>
                  <div className="ua-mut">{p.product_name ?? ""}</div>
                  {p.status === "pending" && (
                    <div className="ua-mut" style={{ marginTop: 4 }}>
                      We&rsquo;re reviewing it, usually within a day.
                    </div>
                  )}
                  {p.status === "rejected" && p.moderation_reason && (
                    <div style={{ marginTop: 4 }}>{p.moderation_reason}</div>
                  )}
                  {p.status === "published" && p.rating && (
                    <div className="ua-mut" style={{ marginTop: 4 }}>
                      {"★".repeat(Number(p.rating))}
                    </div>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      ) : (
        <p className="ua-mut">
          No posts yet. Once an order arrives, you can review it and share
          photos or video here.
        </p>
      )}

      {composerOpen && (
        <div className="ua-ov" role="dialog" aria-modal="true" aria-labelledby="ua-post-title">
          <div className="ua-md">
            <h2 className="ua-h2" id="ua-post-title" style={{ marginBottom: 14 }}>
              Review or share
            </h2>
            <div className="ua-f">
              <label htmlFor="ua-post-item">Item</label>
              <select
                id="ua-post-item"
                className="ua-select"
                value={itemId}
                onChange={(e) => setItemId(e.target.value)}
              >
                <option value="">Choose an item…</option>
                {deliveredItems.map((i) => (
                  <option key={i.id} value={i.id}>
                    {i.product_name ?? "Item"}
                    {i.order_number ? ` (Order ${i.order_number})` : ""}
                  </option>
                ))}
              </select>
              <span className="ua-mut" style={{ fontSize: 12 }}>
                Only delivered items you bought can be reviewed.
              </span>
            </div>
            <div className="ua-f">
              <label>Rating</label>
              <div className="ua-stars">
                {[1, 2, 3, 4, 5].map((n) => (
                  <button
                    key={n}
                    className={n <= rating ? "on" : ""}
                    onClick={() => setRating(n)}
                    aria-label={`${n} stars`}
                    type="button"
                  >
                    ★
                  </button>
                ))}
              </div>
            </div>
            <div className="ua-f">
              <label htmlFor="ua-post-text">What would you tell a friend?</label>
              <textarea
                id="ua-post-text"
                className="ua-textarea"
                rows={3}
                value={text}
                onChange={(e) => setText(e.target.value)}
              />
            </div>
            <div className="ua-row" style={{ justifyContent: "flex-end" }}>
              <button className="ua-btn ghost" onClick={() => setComposerOpen(false)}>
                Cancel
              </button>
              <button className="ua-btn" onClick={submit} disabled={busy}>
                Submit for review
              </button>
            </div>
          </div>
        </div>
      )}
      <Toast msg={toast} />
    </section>
  );
}

// ------------------------------------------------------------ Notifications

export function NotificationsSection() {
  const [notes, setNotes] = useState<any[] | null>(null);

  const load = useCallback(async () => {
    try {
      const j = await jfetch("/api/customers/me/notifications");
      setNotes(j.notifications ?? []);
    } catch {
      setNotes([]);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  async function markAllRead() {
    await jfetch("/api/customers/me/notifications", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ all: true }),
    }).catch(() => {});
    await load();
  }

  return (
    <section className="ua-blk">
      <div className="ua-row" style={{ justifyContent: "space-between" }}>
        <h2 className="ua-h2">Notifications</h2>
        <button className="ua-btn ghost sm" onClick={markAllRead}>
          Mark all read
        </button>
      </div>
      {notes === null ? (
        <p className="ua-mut">Loading your notifications…</p>
      ) : notes.length ? (
        <div className="ua-list" style={{ marginTop: 14 }}>
          {notes.map((n) => (
            <div key={n.id}>
              <span className={`ua-dot${n.read_at ? " off" : ""}`} />
              <div style={{ flex: 1 }}>
                {n.title}
                {n.body ? <div className="ua-mut">{n.body}</div> : null}
              </div>
              <span className="ua-mut">{fmtDay(n.created_at)}</span>
            </div>
          ))}
        </div>
      ) : (
        <p className="ua-mut" style={{ marginTop: 14 }}>
          Nothing here yet. When an order ships or a post is reviewed,
          it shows up here.
        </p>
      )}
    </section>
  );
}

// ------------------------------------------------------------- Preferences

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

export function PreferencesSection() {
  const [toast, showToast] = useToast();
  const [profile, setProfile] = useState<any>(null);
  const [name, setName] = useState("");
  const [addresses, setAddresses] = useState<any[]>([]);
  const [newAddress, setNewAddress] = useState(emptyAddress);
  const [showForm, setShowForm] = useState(false);
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    const [me, addr] = await Promise.allSettled([
      jfetch("/api/customers/me"),
      jfetch("/api/customers/me/addresses"),
    ]);
    if (me.status === "fulfilled") {
      setProfile(me.value);
      setName(me.value.name ?? "");
    }
    if (addr.status === "fulfilled") setAddresses(addr.value.addresses ?? []);
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  async function saveProfile() {
    if (!name.trim()) {
      showToast("Enter a name first");
      return;
    }
    setBusy(true);
    try {
      await jfetch("/api/customers/me", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ name: name.trim() }),
      });
      showToast("Saved");
      await load();
    } catch (e: any) {
      showToast(e.message || "Could not save your profile.");
    } finally {
      setBusy(false);
    }
  }

  async function addAddress() {
    setBusy(true);
    try {
      await jfetch("/api/customers/me/addresses", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(newAddress),
      });
      setNewAddress(emptyAddress);
      setShowForm(false);
      showToast("Address saved");
      await load();
    } catch (e: any) {
      showToast(e.message || "Could not save that address.");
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

  const set = (k: string) => (e: any) =>
    setNewAddress((a) => ({ ...a, [k]: e.target.value }));

  return (
    <>
      <section className="ua-blk">
        <h2 className="ua-h2">Profile</h2>
        <p className="ua-sub">
          {profile?.memberSince
            ? `Member since ${fmtDay(profile.memberSince)}. `
            : ""}
          {profile?.emailConfirmed ? "Email confirmed." : "Email not confirmed yet."}
        </p>
        <div className="ua-f">
          <label htmlFor="ua-pn">Display name</label>
          <input id="ua-pn" className="ua-input" type="text" value={name} onChange={(e) => setName(e.target.value)} />
        </div>
        <div className="ua-f">
          <label>Email</label>
          <input className="ua-input" type="email" value={profile?.email ?? ""} disabled />
        </div>
        <button className="ua-btn" onClick={saveProfile} disabled={busy}>
          Save profile
        </button>
      </section>

      <section className="ua-blk">
        <h2 className="ua-h2">Addresses</h2>
        {addresses.length ? (
          <div style={{ marginBottom: 14 }}>
            {addresses.map((a) => (
              <div className="ua-item" key={a.id}>
                <div className="nm">
                  <div>
                    {[a.first_name, a.last_name].filter(Boolean).join(" ") || "Address"}
                    {a.is_default ? " · Default" : ""}
                  </div>
                  <div className="ua-mut">
                    {a.line1}
                    {a.line2 ? `, ${a.line2}` : ""} · {a.city}, {a.state}{" "}
                    {a.postal_code} · {a.country_code ?? a.country}
                  </div>
                </div>
                <button className="ua-btn ghost sm" onClick={() => deleteAddress(a.id)} disabled={busy}>
                  Remove
                </button>
              </div>
            ))}
          </div>
        ) : (
          <p className="ua-sub">No saved addresses yet.</p>
        )}
        {showForm ? (
          <div>
            <div className="ua-cols" style={{ gap: 14 }}>
              <div className="ua-f"><label>First name</label><input className="ua-input" value={newAddress.first_name} onChange={set("first_name")} /></div>
              <div className="ua-f"><label>Last name</label><input className="ua-input" value={newAddress.last_name} onChange={set("last_name")} /></div>
            </div>
            <div className="ua-f"><label>Street address</label><input className="ua-input" value={newAddress.line1} onChange={set("line1")} /></div>
            <div className="ua-f"><label>Apartment, suite (optional)</label><input className="ua-input" value={newAddress.line2} onChange={set("line2")} /></div>
            <div className="ua-cols" style={{ gap: 14 }}>
              <div className="ua-f"><label>City</label><input className="ua-input" value={newAddress.city} onChange={set("city")} /></div>
              <div className="ua-f"><label>State</label><input className="ua-input" value={newAddress.state} onChange={set("state")} /></div>
            </div>
            <div className="ua-cols" style={{ gap: 14 }}>
              <div className="ua-f"><label>Postal code</label><input className="ua-input" value={newAddress.postal_code} onChange={set("postal_code")} /></div>
              <div className="ua-f"><label>Country</label><input className="ua-input" value={newAddress.country_code} onChange={(e) => setNewAddress((a) => ({ ...a, country_code: e.target.value.toUpperCase() }))} maxLength={2} /></div>
            </div>
            <div className="ua-row">
              <button className="ua-btn" onClick={addAddress} disabled={busy}>Save address</button>
              <button className="ua-btn ghost" onClick={() => setShowForm(false)}>Cancel</button>
            </div>
          </div>
        ) : (
          <button className="ua-btn ghost" onClick={() => setShowForm(true)}>
            Add an address
          </button>
        )}
      </section>

      <section className="ua-blk">
        <PaymentMethodsCard />
      </section>

      <section className="ua-blk">
        <AdvertisingCard />
      </section>
      <Toast msg={toast} />
    </>
  );
}

// -------------------------------------------------------------------- Help

export function HelpSection() {
  const [tickets, setTickets] = useState<any[] | null>(null);
  useEffect(() => {
    fetch("/api/customer/support/tickets", { cache: "no-store" })
      .then((r) => (r.ok ? r.json() : { tickets: [] }))
      .then((j) => setTickets(Array.isArray(j.tickets) ? j.tickets : []))
      .catch(() => setTickets([]));
  }, []);
  const open = (tickets ?? []).filter((t) => t.status === "open" || t.status === "pending");
  const latest = open[0] ?? (tickets ?? [])[0];
  const label = (st: string) =>
    ({ open: "Open", pending: "Waiting for you", resolved: "Resolved", closed: "Closed" })[st] ?? st;

  return (
    <section className="ua-blk">
      <h2 className="ua-h2">Help and care</h2>
      <p className="ua-sub">
        When you write to us, the whole thread lives here and on the help page.
      </p>
      {tickets === null ? (
        <p className="ua-mut">Loading your conversations…</p>
      ) : latest ? (
        <>
          <p>
            {open.length > 0 ? (
              <>
                You have <strong>{open.length} open conversation{open.length === 1 ? "" : "s"}</strong> with the team.{" "}
              </>
            ) : (
              <>Your most recent conversation is {label(latest.status).toLowerCase()}. </>
            )}
            Latest: <strong>{latest.ticketRef}</strong> — {latest.subject} ({label(latest.status)}).
          </p>
          <Link className="ua-btn ghost" href={`/help?ticket=${latest.ticketRef}`}>
            View your conversation
          </Link>
        </>
      ) : (
        <>
          <p className="ua-mut">No conversations yet.</p>
          <Link className="ua-btn ghost" href="/help">
            Go to Help and care
          </Link>
        </>
      )}
    </section>
  );
}
