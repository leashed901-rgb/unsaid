 "use client";

import { useEffect, useRef, useState } from "react";
import type { MouseEvent as ReactMouseEvent } from "react";
import {
  ArrowDownRight, ArrowRight, ArrowUpRight, Check, ChevronDown, ChevronLeft,
  ChevronRight, Heart, Menu, Minus, Plus, Search, ShoppingBag, Sparkles, X,
  Gift, Truck, ShieldCheck, MoveUpRight, Play, Instagram, Youtube, Mail
} from "lucide-react";

type Product = {
  id: number; name: string; category: string; price: number; color: string;
  image: string; badge?: string; description: string; sizes: string[];
};

const products: Product[] = [
  { id: 1, name: "The Kin Keeper Tee", category: "Everyday essentials", price: 32, color: "Chalk", badge: "Bestseller", image: "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=900&q=85", description: "A considered everyday tee, made for the people who show up.", sizes: ["XS", "S", "M", "L", "XL", "2XL"] },
  { id: 2, name: "Chosen Family Crew", category: "Fleece & layers", price: 68, color: "Oat", image: "https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=900&q=85", description: "A soft, substantial layer for the ones you choose.", sizes: ["S", "M", "L", "XL", "2XL"] },
  { id: 3, name: "Day Ones Cap", category: "Accessories", price: 28, color: "Midnight", badge: "Just in", image: "https://images.unsplash.com/photo-1588850561407-ed78c282e89b?auto=format&fit=crop&w=900&q=85", description: "Low-key, everyday headwear with a little meaning built in.", sizes: ["One size"] },
  { id: 4, name: "Work Bestie Mug", category: "Objects with meaning", price: 24, color: "Cloud", image: "https://images.unsplash.com/photo-1514228742587-6b1558fdda3d?auto=format&fit=crop&w=900&q=85", description: "For the person who makes the long days lighter.", sizes: ["12 oz", "16 oz"] },
  { id: 5, name: "The Always Hoodie", category: "Fleece & layers", price: 74, color: "Heather grey", image: "https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=900&q=85", description: "An easy, elevated staple with room for what matters.", sizes: ["S", "M", "L", "XL", "2XL"] },
  { id: 6, name: "Little Reminder Tote", category: "Bags & carry", price: 26, color: "Natural", image: "https://images.unsplash.com/photo-1590874103328-eac38a683ce7?auto=format&fit=crop&w=900&q=85", description: "A useful everyday carryall, made more personal.", sizes: ["One size"] },
  { id: 7, name: "Sister-Friend Long Sleeve", category: "Everyday essentials", price: 42, color: "Soft white", image: "https://images.unsplash.com/photo-1503341504253-dff4815485f1?auto=format&fit=crop&w=900&q=85", description: "A little sentiment, designed to live in your weekly rotation.", sizes: ["XS", "S", "M", "L", "XL"] },
  { id: 8, name: "Keep Close Print", category: "Home & keepsakes", price: 36, color: "Lilac / ink", image: "https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?auto=format&fit=crop&w=900&q=85", description: "A quiet visual reminder of the people who make a place feel like home.", sizes: ["8 × 10", "11 × 14", "16 × 20"] },
];

const menus: Record<string, { eyebrow: string; groups: { title: string; links: string[] }[]; feature: string }> = {
  Shop: { eyebrow: "Find something that feels like them", groups: [
    { title: "Apparel", links: ["Men's clothing", "Women's clothing", "Kids & youth", "T-shirts & tops", "Hoodies & sweatshirts", "Hats"] },
    { title: "Accessories", links: ["Bags & backpacks", "Socks & footwear", "Tech accessories", "Pins & patches", "Drinkware"] },
    { title: "Home & living", links: ["Wall art & prints", "Blankets & pillows", "Mugs & tumblers", "Stationery", "Keepsakes"] },
    { title: "Shop by edit", links: ["Best sellers", "New arrivals", "Bundles & gifts", "Shop all products"] },
  ], feature: "Thoughtful things. Everyday meaning." },
  Relationships: { eyebrow: "For the people who make life life", groups: [
    { title: "Your people", links: ["Kin Keeper", "Work Bestie", "Chosen family", "Caregiver"] },
    { title: "The ones who guide us", links: ["Mentor", "Godparent", "Sister-Friend", "Ride or Die"] },
    { title: "Shop by feeling", links: ["I see you", "Thank you for showing up", "Just because", "A little encouragement"] },
  ], feature: "The right words, when they matter." },
  Collections: { eyebrow: "Made for your kind of connection", groups: [
    { title: "Featured collections", links: ["Kin Keeper Month", "Family by Choice", "Just Because", "Day Ones"] },
    { title: "Seasonal edits", links: ["UnSaid Holidays", "Celebration moments", "New season, new meaning", "Gift-ready bundles"] },
  ], feature: "Every relationship deserves its own language." },
  "Our world": { eyebrow: "More than a gift", groups: [
    { title: "Discover", links: ["How it works", "Gift finder", "Guides & stories", "Our story"] },
    { title: "Explore", links: ["The Memory Box", "KinnectAI", "Community partnerships", "Corporate gifting"] },
  ], feature: "A little more thought, in everything." },
};

export default function Home() {
  const [activeMenu, setActiveMenu] = useState<string | null>(null);
  const [mobileMenu, setMobileMenu] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [quickProduct, setQuickProduct] = useState<Product | null>(null);
  const [size, setSize] = useState("");
  const [cartCount, setCartCount] = useState(0);
  const [added, setAdded] = useState(false);
  const [saved, setSaved] = useState<number[]>([]);
  const [email, setEmail] = useState("");
  const [subscribed, setSubscribed] = useState(false);

  // Orbital system: cursor-driven parallax for the "Our world" relationship band.
  // Writes CSS custom properties directly to the DOM (no React re-renders).
  const artRef = useRef<HTMLDivElement>(null);
  const reducedMotion = useRef(false);
  useEffect(() => {
    reducedMotion.current = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  }, []);
  const handleArtMove = (e: ReactMouseEvent<HTMLDivElement>) => {
    const el = artRef.current;
    if (!el || reducedMotion.current) return;
    const rect = el.getBoundingClientRect();
    el.style.setProperty("--px", ((e.clientX - rect.left) / rect.width - 0.5).toFixed(4));
    el.style.setProperty("--py", ((e.clientY - rect.top) / rect.height - 0.5).toFixed(4));
  };
  const handleArtLeave = () => {
    const el = artRef.current;
    if (!el) return;
    el.style.setProperty("--px", "0");
    el.style.setProperty("--py", "0");
  };

  useEffect(() => {
    document.body.style.overflow = quickProduct || mobileMenu || searchOpen ? "hidden" : "";
    return () => { document.body.style.overflow = ""; };
  }, [quickProduct, mobileMenu, searchOpen]);

  const openQuickAdd = (p: Product) => { setQuickProduct(p); setSize(""); setAdded(false); };
  const addToBag = () => { if (!size) return; setCartCount(c => c + 1); setAdded(true); };

  return (
    <main onMouseLeave={() => setActiveMenu(null)}>
      <div className="announcement"><span className="announce-dot" /> A little meaning, delivered. Complimentary shipping on orders $75+ <ArrowRight size={13} /></div>
      <header className="site-header">
        <button className="icon-btn mobile-menu-trigger" aria-label="Open menu" onClick={() => setMobileMenu(true)}><Menu size={22} /></button>
        <a className="wordmark" href="#" aria-label="UnSaid home">un<span>said</span><i>®</i></a>
        <nav className="desktop-nav" aria-label="Main navigation">
          {Object.keys(menus).map(item => <button key={item} className={`nav-link ${activeMenu === item ? "is-active" : ""}`} onMouseEnter={() => setActiveMenu(item)} onClick={() => setActiveMenu(activeMenu === item ? null : item)}>{item}<ChevronDown size={13} /></button>)}
          <a className="nav-link simple-link" href="#signature">UnSaid signature</a>
        </nav>
        <div className="header-actions">
          <button className="icon-btn" aria-label="Search" onClick={() => setSearchOpen(true)}><Search size={20} /></button>
          <a className="account-link" href="#help">Account</a>
          <button className="bag-btn" aria-label={`Shopping bag, ${cartCount} items`} onClick={() => alert(cartCount ? `Your bag has ${cartCount} item(s). Checkout integration is a next step.` : "Your bag is ready for something meaningful.")}><ShoppingBag size={19} /><span>Bag</span><b>{cartCount}</b></button>
        </div>
      </header>

      {activeMenu && <div className="mega-backdrop" onMouseEnter={() => setActiveMenu(null)}><section className="mega-menu" onMouseEnter={() => setActiveMenu(activeMenu)}><div className="mega-intro"><span className="eyebrow">{menus[activeMenu].eyebrow}</span><h2>{menus[activeMenu].feature}</h2><a href="#shop" className="text-link">Explore the edit <ArrowUpRight size={15} /></a><div className="mega-art"><span>Made to<br/>mean more.</span><div className="art-orb" /></div></div><div className="mega-groups">{menus[activeMenu].groups.map(group => <div className="mega-group" key={group.title}><h3>{group.title}</h3>{group.links.map(link => <a href="#shop" key={link} onClick={() => setActiveMenu(null)}>{link}<ArrowUpRight size={12} /></a>)}</div>)}</div></section></div>}

      <section className="hero">
        <div className="hero-image" />
        {/* Add a licensed public/brand video to public/hero-fashion.mp4 and enable this for a true video background.
        <video className="hero-video" autoPlay muted loop playsInline poster="/hero-poster.jpg"><source src="/hero-fashion.mp4" type="video/mp4" /></video> */}
        <div className="hero-shade" />
        <div className="hero-copy"><div className="eyebrow light"><span className="eyebrow-line" /> A new language for connection</div><h1>Some things<br/>are better <em>felt.</em></h1><p>Wear it. Give it. Keep it close. Thoughtful pieces for the people who make your world.</p><div className="hero-ctas"><a className="button button-light" href="#shop">Shop the collection <ArrowRight size={16} /></a><a className="hero-secondary" href="#our-world">Discover our world <ArrowUpRight size={15} /></a></div><div className="hero-note"><span className="note-star">✳</span><span>Designed for real life.<br/><b>Made to mean more.</b></span></div></div>
        <div className="hero-index"><span>01</span><i /><span>04</span></div><div className="hero-caption">THE UNSAID SIGNATURE / VOL. 01</div>
      </section>

      <section className="trust-strip"><div><span className="trust-icon"><Truck size={19}/></span><p><b>Complimentary shipping</b><small>On orders $75 and over</small></p></div><div><span className="trust-icon"><ShieldCheck size={19}/></span><p><b>Considered quality</b><small>Made for everyday living</small></p></div><div><span className="trust-icon"><Gift size={19}/></span><p><b>Gift-ready by design</b><small>Meaningful, from the start</small></p></div><div><span className="trust-icon"><Heart size={19}/></span><p><b>Made around connection</b><small>Because people are the point</small></p></div></section>

      <section className="section shop-section" id="shop"><div className="section-heading"><div><span className="eyebrow">The considered edit / 001</span><h2>Good things.<br/><em>Good people.</em></h2></div><div className="heading-aside"><p>Everyday essentials, meaningful objects, and small reminders of the people who matter most.</p><a href="#departments" className="text-link">Shop all products <ArrowRight size={15}/></a></div></div>
        <div className="product-toolbar"><div className="product-count">A few things we love <span>08 products</span></div><a href="#departments" className="filter-link">Explore all <ArrowUpRight size={15}/></a></div>
        <div className="product-grid">{products.slice(0,4).map((p, i) => <ProductCard key={p.id} p={p} index={i} saved={saved.includes(p.id)} onSave={() => setSaved(s => s.includes(p.id) ? s.filter(x => x !== p.id) : [...s,p.id])} onQuickAdd={() => openQuickAdd(p)} />)}</div>
      </section>

      <section className="editorial" id="signature"><div className="editorial-image"><div className="editorial-image-overlay" /><div className="image-label">THE UNSAID SIGNATURE <span>— 01 / 03</span></div><div className="editorial-quote">For all the things<br/>you <em>never quite say.</em></div></div><div className="editorial-content"><span className="eyebrow">A little more personal</span><h2>Say it without<br/>saying <em>everything.</em></h2><p>Some people just know. Others deserve a reminder. Our signature line turns the words that stay with us into pieces you can wear, share, and keep close.</p><a className="button button-dark" href="#shop">Discover the signature <ArrowRight size={16}/></a><div className="editorial-bottom"><span>01</span><i/><span>Thoughtfully made for connection</span></div></div></section>

      <section className="section department-section" id="departments"><div className="section-heading compact"><div><span className="eyebrow">Find your kind of something</span><h2>Shop by <em>department.</em></h2></div><a href="#shop" className="text-link">View all departments <ArrowRight size={15}/></a></div><div className="department-grid"><a className="department-card dept-men" href="#shop"><div className="dept-photo"/><span className="dept-number">01 / APPAREL</span><div className="dept-bottom"><h3>Clothing, <em>considered.</em></h3><span className="round-arrow"><ArrowUpRight size={18}/></span></div><p>Elevated everyday layers for every version of you.</p></a><a className="department-card dept-home" href="#shop"><div className="dept-photo"/><span className="dept-number">02 / HOME & LIVING</span><div className="dept-bottom"><h3>Keep it <em>close.</em></h3><span className="round-arrow"><ArrowUpRight size={18}/></span></div><p>Objects that make the everyday feel a little more personal.</p></a><a className="department-card dept-gifts" href="#shop"><div className="dept-photo"/><span className="dept-number">03 / GIFTS & OBJECTS</span><div className="dept-bottom"><h3>Just because.</h3><span className="round-arrow"><ArrowUpRight size={18}/></span></div><p>No occasion required. The feeling is reason enough.</p></a></div></section>

      <section className="relationship-band" id="our-world"><div className="relationship-art" ref={artRef} onMouseMove={handleArtMove} onMouseLeave={handleArtLeave}><div className="gradient-orb orb-one"/><div className="gradient-orb orb-two"/><div className="orbit-ring ring-one"/><div className="orbit-ring ring-two"/><span className="orbit-word word-one">KIN</span><span className="orbit-word word-two">CHOSEN</span><span className="orbit-word word-three">ALWAYS</span><div className="center-mark">u<span>.</span></div></div><div className="relationship-copy"><span className="eyebrow">Our world is people</span><h2>Every relationship<br/>has its own <em>language.</em></h2><p>Kin Keeper. Work Bestie. Chosen family. The ones who make the hard days lighter and the good days better. Find the words that feel like yours.</p><a className="button button-dark" href="#collections">Find your people <ArrowRight size={16}/></a><div className="relationship-meta"><span>Relationships, celebrated</span><span>EST. WITH LOVE&nbsp; / &nbsp;UNSAID</span></div></div></section>

      <section className="section collection-section" id="collections"><div className="section-heading compact"><div><span className="eyebrow">The feeling behind the gift</span><h2>Made for <em>your people.</em></h2></div><p className="section-description">Shop by the connection, not the calendar.</p></div><div className="collection-grid"><a href="#shop" className="collection-card"><div className="collection-photo collection-one"/><span className="collection-label">01 / THE EVERYDAY ONES</span><div className="collection-title"><h3>Day Ones</h3><ArrowUpRight size={18}/></div></a><a href="#shop" className="collection-card"><div className="collection-photo collection-two"/><span className="collection-label">02 / THE FAMILY WE CHOOSE</span><div className="collection-title"><h3>Family by Choice</h3><ArrowUpRight size={18}/></div></a><a href="#shop" className="collection-card"><div className="collection-photo collection-three"/><span className="collection-label">03 / NO REASON NEEDED</span><div className="collection-title"><h3>Just Because</h3><ArrowUpRight size={18}/></div></a></div></section>

      <section className="quote-section"><span className="quote-mark">“</span><p>Connection isn't always a grand gesture.<br/>Sometimes it's a <em>small thing, said well.</em></p><span className="quote-attribution">THE UNSAID POINT OF VIEW</span><div className="quote-decoration"><span>u.</span><i/><span>MEAN MORE</span></div></section>

      <section className="newsletter"><div className="newsletter-mark"><Mail size={22}/></div><div className="newsletter-copy"><span className="eyebrow">A note from us</span><h2>Good things, <em>in your inbox.</em></h2><p>New drops, meaningful stories, and a little inspiration for showing up.</p></div><form className="newsletter-form" onSubmit={e => {e.preventDefault(); if(email.includes("@")) setSubscribed(true);}}>{subscribed ? <div className="success-message"><Check size={17}/> You're on the list. Talk soon.</div> : <><label htmlFor="email">Your email address</label><div className="email-field"><input id="email" type="email" placeholder="you@example.com" value={email} onChange={e=>setEmail(e.target.value)} required/><button aria-label="Subscribe"><ArrowRight size={18}/></button></div><small>By subscribing, you agree to our Privacy Policy.</small></>}</form></section>

      <footer className="footer" id="help"><div className="footer-top"><div className="footer-brand"><a className="wordmark footer-wordmark" href="#">un<span>said</span><i>®</i></a><p>For all the things you<br/>never quite say.</p><div className="social-links"><a href="#" aria-label="Instagram"><Instagram size={17}/></a><a href="#" aria-label="YouTube"><Youtube size={17}/></a><a href="#" aria-label="Email"><Mail size={17}/></a></div></div><FooterColumn title="Explore" links={["Shop all products","Best sellers","New arrivals","Bundles & gifts","UnSaid signature line"]}/><FooterColumn title="Our world" links={["How it works","Gift finder","Guides & stories","KinnectAI","Our story"]}/><FooterColumn title="Help & care" links={["Contact us","FAQ","Shipping & returns","Track your order","Size guide","Login"]}/><FooterColumn title="Inspirations" links={["Funeral homes","Senior living","Schools & hospitals","Wedding planners","Corporate gifting"]}/><FooterColumn title="Collections" links={["Kin Keeper Month","Family by Choice","Just Because","Day Ones"]}/></div><div className="footer-bottom"><span>© 2025 UnSaid. Made with meaning.</span><div><a href="#help">Privacy</a><a href="#help">Terms</a><a href="#help">Accessibility</a></div><span className="footer-location">Designed for connection <span>✳</span></span></div></footer>

      {quickProduct && <div className="modal-backdrop" onMouseDown={e => {if(e.target === e.currentTarget) setQuickProduct(null);}}><section className="quick-modal" role="dialog" aria-modal="true" aria-label={`Quick add ${quickProduct.name}`}><button className="modal-close icon-btn" onClick={() => setQuickProduct(null)} aria-label="Close"><X size={21}/></button><div className="modal-image"><img src={quickProduct.image} alt={quickProduct.name}/><span className="modal-image-label">THE UNSAID EDIT</span></div><div className="modal-info"><span className="eyebrow">{quickProduct.category}</span><h2>{quickProduct.name}</h2><div className="modal-price">${quickProduct.price.toFixed(2)}</div><p>{quickProduct.description}</p><div className="option-label"><span>Color</span><b>{quickProduct.color}</b></div><div className="color-dot-row"><span className="color-dot selected"/><span className="color-dot color-dot-alt"/><span className="color-dot color-dot-blue"/></div><div className="option-label size-label"><span>Choose size</span><a href="#help">Size guide</a></div><div className="size-options">{quickProduct.sizes.map(s => <button key={s} className={size === s ? "size-option selected" : "size-option"} onClick={() => setSize(s)}>{s}</button>)}</div>{added ? <div className="added-confirm"><Check size={17}/> Added to your bag <button onClick={() => setQuickProduct(null)}>Continue shopping</button></div> : <button className="button button-dark modal-add" onClick={addToBag} disabled={!size}>Add to bag — ${quickProduct.price.toFixed(2)} <ArrowRight size={16}/></button>}<div className="modal-footnote"><Truck size={15}/> Complimentary shipping on orders $75+</div></div></section></div>}

      {searchOpen && <div className="search-overlay"><button className="search-close icon-btn" aria-label="Close search" onClick={() => setSearchOpen(false)}><X size={22}/></button><span className="eyebrow">What are you looking for?</span><form onSubmit={e=>{e.preventDefault(); setSearchOpen(false); document.getElementById("shop")?.scrollIntoView({behavior:"smooth"});}}><Search size={24}/><input autoFocus placeholder="Try “chosen family” or “gifts”"/><button>Search <ArrowRight size={16}/></button></form><div className="search-suggestions"><span>POPULAR RIGHT NOW</span><a href="#shop" onClick={()=>setSearchOpen(false)}>Kin Keeper</a><a href="#shop" onClick={()=>setSearchOpen(false)}>New arrivals</a><a href="#shop" onClick={()=>setSearchOpen(false)}>Gifts under $50</a></div></div>}

      {mobileMenu && <div className="mobile-drawer-backdrop" onClick={() => setMobileMenu(false)}><aside className="mobile-drawer" onClick={e=>e.stopPropagation()}><div className="drawer-head"><a className="wordmark" href="#">un<span>said</span><i>®</i></a><button className="icon-btn" onClick={() => setMobileMenu(false)} aria-label="Close menu"><X size={22}/></button></div>{Object.entries(menus).map(([key,menu])=><details key={key} className="mobile-menu-group"><summary>{key}<Plus size={16}/></summary>{menu.groups.flatMap(g=>g.links).map(link=><a key={link} href="#shop" onClick={()=>setMobileMenu(false)}>{link}</a>)}</details>)}<a href="#shop" className="button button-dark drawer-cta" onClick={()=>setMobileMenu(false)}>Shop all products <ArrowRight size={16}/></a></aside></div>}
    </main>
  );
}

function ProductCard({p,index,saved,onSave,onQuickAdd}:{p:Product;index:number;saved:boolean;onSave:()=>void;onQuickAdd:()=>void}) {
  return <article className="product-card" style={{animationDelay:`${index*70}ms`}}><div className="product-image-wrap"><a href="#shop" className="product-image-link" aria-label={`View ${p.name}`}><img src={p.image} alt={p.name} loading="lazy"/></a>{p.badge && <span className="product-badge">{p.badge}</span>}<button className={`save-btn ${saved?"saved":""}`} onClick={onSave} aria-label={saved?"Remove from saved":"Save item"}><Heart size={17} fill={saved?"currentColor":"none"}/></button><button className="quick-add-btn" onClick={onQuickAdd}>Quick add <Plus size={15}/></button><div className="product-swatch"><span/><span/><span/></div></div><div className="product-details"><div><span className="product-category">{p.category}</span><h3>{p.name}</h3></div><span className="product-price">${p.price.toFixed(2)}</span></div><div className="product-colors">{p.color} <span>·</span> Multiple options</div></article>;
}
function FooterColumn({title,links}:{title:string;links:string[]}) {
  return <div className="footer-column"><h3>{title}</h3>{links.map(link=><a key={link} href="#shop">{link}</a>)}</div>;
}