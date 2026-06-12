# CSR vs SSR vs SSG (and ISR)

## 🤔 What is this? (Plain English First)

Think about how a **newspaper** reaches you. Sometimes the printing machine is in *your house* and you wait while it prints (slow first time). Sometimes it is printed *the moment you order it* (always fresh). Sometimes it was printed *last night and stacked*, so you grab one instantly (super fast, but slightly old). "Rendering" is just *where and when* your web page gets "printed."

---

## 🧠 The Simple Explanation

Let's use the newspaper analogy for all four strategies. [Rendering means turning your code and data into the final HTML the user sees.]

1. **CSR — Client-Side Rendering.** *The printing machine is inside your house.* When someone visits, they wait while the machine prints the paper in front of them. → The browser downloads JavaScript and builds the page itself. **Slow first visit, fast after**, and bad for SEO because the page starts empty.

2. **SSR — Server-Side Rendering.** *The newspaper is printed at the press the moment you order it.* → The server builds the full HTML for each request, right when it arrives. **Always fresh**, slightly slower than pre-printed because it builds on demand. Great for pages that change per user or per request.

3. **SSG — Static Site Generation.** *The newspaper is printed once at midnight and stacked.* When you arrive, you are handed a copy instantly. → Pages are built once at **build time** [build time: the moment you deploy your site, before any user visits] and reused for everyone. **Super fast**, but content reflects the last build.

4. **ISR — Incremental Static Regeneration.** *Like the stacked newspapers, but the stack quietly reprints itself every X minutes.* → Static pages that automatically refresh on a schedule without a full redeploy. **Fast like SSG, but stays reasonably fresh.**

5. **The mental shortcut:**
   - Content never changes → **SSG**.
   - Content changes occasionally → **ISR**.
   - Content changes every request or is user-specific → **SSR**.
   - Highly interactive, private, SEO-irrelevant → **CSR** is acceptable.

---

## ⚛️ React Way vs Next.js Way

Plain React gives you essentially **only CSR** by default. Next.js gives you all four.

| Dimension | Plain React (CSR only) | Next.js (CSR + SSR + SSG + ISR) |
|-----------|------------------------|---------------------------------|
| Where HTML is built | In the browser | Browser, server, or build time |
| First-load speed | Slower (waits for JS) | Can be instant (pre-built HTML) |
| SEO | Weak | Strong (server/static HTML) |
| Freshness control | Always live (client fetch) | Choose per page: fresh or cached |
| Choosing strategy | Not applicable | Per-page, via fetch options |

```jsx
// ❌ REACT WAY (CSR only)
// File: src/Posts.jsx
// The page renders empty, then fetches in the browser — slow first paint, weak SEO.
import { useEffect, useState } from "react";

export default function Posts() {
  const [posts, setPosts] = useState([]);          // starts empty
  useEffect(() => {                                  // runs AFTER first paint
    fetch("https://jsonplaceholder.typicode.com/posts")
      .then((r) => r.json())
      .then(setPosts);                               // fill in later
  }, []);
  return <ul>{posts.map((p) => <li key={p.id}>{p.title}</li>)}</ul>;
}
```

```jsx
// ✅ NEXT.JS WAY (choose your strategy per page)
// File: app/posts/page.js
// Default: data fetched on the server. The cache option picks the strategy.
export default async function Posts() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts", {
    // cache: "force-cache"  -> SSG (built once, reused)            [default-ish]
    // next: { revalidate: 60 } -> ISR (rebuild at most every 60s)
    // cache: "no-store"     -> SSR (rebuilt on every request)
    cache: "no-store",                               // here we pick SSR (always fresh)
  });
  const posts = await res.json();                    // data ready before HTML is sent
  return <ul>{posts.map((p) => <li key={p.id}>{p.title}</li>)}</ul>;
}
```

**Why Next.js wins here:** Plain React locks you into client-side rendering — every page pays the "empty page, then fetch" cost and struggles with SEO. Next.js lets you pick the right strategy *per page* with a single option: `no-store` for always-fresh SSR, `force-cache` for blazing-fast SSG, or `revalidate` for self-refreshing ISR. One framework, four tools, the right one for each page.

---

## 💻 Running Code Example

Here are three versions of the same posts page, one per strategy, so you can compare.

```jsx
// File: app/ssg-posts/page.js  (SSG — built once at deploy time)
export default async function SsgPosts() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts", {
    cache: "force-cache",          // build once, serve the same HTML to everyone
  });
  const posts = await res.json();  // fetched at BUILD time
  return (
    <main>
      <h1>SSG Posts (fast, built at deploy)</h1>
      <ul>{posts.slice(0, 5).map((p) => <li key={p.id}>{p.title}</li>)}</ul>
    </main>
  );
}
```

```jsx
// File: app/isr-posts/page.js  (ISR — refreshes every 60 seconds)
export default async function IsrPosts() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts", {
    next: { revalidate: 60 },      // rebuild this page at most once per 60s
  });
  const posts = await res.json();  // served from cache, refreshed on schedule
  return (
    <main>
      <h1>ISR Posts (fast + auto-refresh)</h1>
      <ul>{posts.slice(0, 5).map((p) => <li key={p.id}>{p.title}</li>)}</ul>
    </main>
  );
}
```

```jsx
// File: app/ssr-posts/page.js  (SSR — rebuilt on every request)
export default async function SsrPosts() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts", {
    cache: "no-store",             // never cache; rebuild fresh every request
  });
  const posts = await res.json();  // fetched at REQUEST time, always current
  return (
    <main>
      <h1>SSR Posts (always fresh)</h1>
      <ul>{posts.slice(0, 5).map((p) => <li key={p.id}>{p.title}</li>)}</ul>
    </main>
  );
}
```

### 🖥️ What You Will See

All three pages display the same first five post titles. The difference is *when the data was fetched*:

- `/ssg-posts` shows data captured at the last deploy — reloading never changes it until you rebuild.
- `/isr-posts` shows cached data that silently refreshes at most once per minute.
- `/ssr-posts` re-fetches on every single reload, always reflecting the latest API response.

In all three, "View Page Source" shows the post titles already present in the HTML — unlike a plain React app where they would be missing.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant B as Browser
    participant S as Next.js Server
    participant D as Data/API

    Note over B,D: CSR (Client-Side Rendering)
    B->>S: Request page
    S-->>B: Near-empty HTML + JS bundle
    B->>D: Browser fetches data
    D-->>B: Data
    B->>B: Browser builds page (user finally sees content)

    Note over B,D: SSR (Server-Side Rendering)
    B->>S: Request page
    S->>D: Server fetches data (per request)
    D-->>S: Data
    S-->>B: Full HTML (user sees content immediately)

    Note over B,D: SSG (Static Site Generation)
    Note over S,D: At build time: S fetches data, builds HTML, stores it
    B->>S: Request page
    S-->>B: Pre-built HTML instantly
```

**Reading this diagram:** Each block is one rendering strategy showing who talks to whom and when. In CSR, the server sends an empty shell and the *browser* fetches data and builds the page — so content appears last. In SSR, the *server* fetches data on each request and sends complete HTML, so the user sees content immediately but the server works per request. In SSG, the work happens once at build time (top note), so a request just returns the already-built HTML instantly. The arrows show the request/response direction; the notes show what happens at build time versus request time.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Using SSR for a page whose content rarely changes.
✅ **Fix:** Use SSG (or ISR) so the page is pre-built and served instantly.
💡 **Why:** SSR rebuilds on every request, wasting server work and slowing responses for content that could be cached.

❌ **Mistake:** Using SSG for highly personalized, per-user content like a dashboard.
✅ **Fix:** Use SSR (or client-side fetching) so each user gets their own data.
💡 **Why:** SSG builds one shared HTML for everyone, so it cannot show user-specific data correctly.

❌ **Mistake:** Believing one strategy must be used for the entire site.
✅ **Fix:** Choose the strategy per page — mix SSG, ISR, and SSR as needed.
💡 **Why:** Next.js decides rendering per route, so a marketing page can be SSG while a dashboard is SSR in the same app.

---

## 🎯 Interview Questions & Answers

**Q1: Explain the difference between CSR, SSR, and SSG.**
🏢 *Asked at: extremely common — Razorpay, Freshworks, Swiggy*
✅ Answer: CSR (Client-Side Rendering) builds the page in the browser using JavaScript, so the first load is slower and SEO is weak. SSR (Server-Side Rendering) builds the full HTML on the server for each request, giving fresh content and good SEO at the cost of per-request server work. SSG (Static Site Generation) builds the HTML once at deploy time and serves the same pre-built page to everyone, which is the fastest and most cacheable but reflects data only as of the last build. The choice depends on how fresh the data must be versus how fast you want delivery.
💡 Bonus point to mention: ISR sits between SSG and SSR — it serves static pages but regenerates them on a schedule, giving near-static speed with controlled freshness.

**Q2: How does the server actually produce HTML in SSR, and what is hydration?**
🏢 *Asked at: Vercel, Airbnb*
✅ Answer: In SSR, when a request arrives, the server runs the React components, fetches any needed data, and serializes the result into a complete HTML string that it sends to the browser, so content is visible immediately. The browser then downloads the JavaScript and performs hydration — attaching event listeners and React's internal state to the already-rendered HTML so it becomes interactive. Before hydration the page is visible but not clickable; after hydration it behaves like a normal React app.
💡 Bonus point to mention: A common pitfall is a hydration mismatch, where the server-rendered HTML differs from what the client renders (e.g., using `Date.now()` or `window`), causing React warnings and visual glitches.

**Q3: When would you choose ISR over SSR or SSG?**
🏢 *Asked at: Shopify, Meesho*
✅ Answer: ISR is ideal when content changes occasionally but not on every request — like blog posts, product listings, or news — and you want static-page speed without redeploying for every change. SSG is better when content essentially never changes between deploys, and SSR is better when content must be perfectly fresh or is personalized per request. ISR's sweet spot is "mostly static, refreshed every N seconds," giving you the performance of SSG with bounded staleness.
💡 Bonus point to mention: ISR uses a stale-while-revalidate model — it serves the cached page instantly while regenerating in the background, so users never wait for the rebuild.

**Q4: For an e-commerce product page with prices that update a few times a day, which strategy would you use and why?**
🏢 *Asked at: Zepto, Stripe (senior)*
✅ Answer: I would use ISR with a revalidation interval matched to how often prices change — perhaps a few minutes to an hour — so pages stay fast and SEO-friendly while reflecting price updates without a full rebuild. Pure SSG would risk showing stale prices, and SSR would add unnecessary server load and latency for content that does not change per request. For critical real-time fields like live stock, I might layer a small client-side fetch on top of the ISR page.
💡 Bonus point to mention: Combining ISR for the bulk of the page with on-demand revalidation (triggered by a webhook when prices change) gives both freshness and efficiency, avoiding fixed-interval guesswork.

**Q5: What are the limitations and failure modes of each rendering strategy at scale?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: CSR struggles with SEO and first-paint performance and shifts load to the user's device. SSR can become a bottleneck under high traffic since every request does work and hits data sources, requiring caching and careful capacity planning. SSG has long build times and large numbers of pages can make full rebuilds impractical. ISR mitigates build time but introduces cache-coherence complexity and possible stale reads during regeneration, plus storage for many cached pages. The art is matching each route's freshness and traffic profile to the right strategy and adding caching layers accordingly.
💡 Bonus point to mention: At very large scale, the real lever is the caching hierarchy — CDN, ISR cache, and data-layer caching — because raw SSR rarely scales without it, and full SSG rarely scales for huge dynamic catalogs.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — Server-Side Rendering](./02-server-side-rendering.md)
🏠 Module Home: [02 — Rendering](./README.md)
