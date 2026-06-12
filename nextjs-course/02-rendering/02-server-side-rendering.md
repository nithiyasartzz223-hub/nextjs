# Server-Side Rendering (SSR)

## 🤔 What is this? (Plain English First)

SSR is like a **made-to-order restaurant dish**. The moment you order, the chef cooks it fresh and brings out a complete plate. Nothing is pre-made and sitting around — every plate is built right when you ask, so it is always current.

---

## 🧠 The Simple Explanation

1. **SSR builds the page on the server, per request.** [The server is another computer that holds your site and sends pages to visitors.] Each time a visitor requests the page, the server runs your code, fetches fresh data, and produces complete HTML right then.

2. **The user receives a finished page.** Unlike client-side rendering, the browser does not start with an empty shell. It receives HTML that already contains the content, so the user sees it immediately.

3. **Then comes hydration.** [Hydration: the browser attaches JavaScript behavior to the already-visible HTML so buttons, forms, and interactions start working.] The page is visible first, interactive a moment later.

4. **SSR is for fresh or personalized content.** Use it when the page must reflect the latest data on every visit, or when it differs per user — like a logged-in user's feed, a search results page, or a live dashboard.

5. **In the App Router, SSR is opt-in via cache settings.** A server component that fetches with `cache: "no-store"` (or reads request-specific data like cookies) renders dynamically on each request — that is SSR.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js SSR |
|-----------|-------------|-------------|
| Where HTML is built | Browser (after JS loads) | Server, on each request |
| Initial content visible | After JS runs | Immediately |
| SEO | Weak | Strong |
| Freshness | Live (client fetch) | Fresh per request |
| Setup | Manual (no SSR by default) | `cache: "no-store"` / dynamic data |

```jsx
// ❌ REACT WAY
// File: src/Dashboard.jsx
// The browser shows nothing until it fetches the user's data itself.
import { useEffect, useState } from "react";

export default function Dashboard() {
  const [user, setUser] = useState(null);            // no data at first
  useEffect(() => {
    fetch("https://jsonplaceholder.typicode.com/users/1")
      .then((r) => r.json())
      .then(setUser);                                  // fills in after first paint
  }, []);
  if (!user) return <p>Loading...</p>;                // user stares at a spinner
  return <h1>Welcome, {user.name}</h1>;
}
```

```jsx
// ✅ NEXT.JS WAY (SSR)
// File: app/dashboard/page.js
// The server fetches the user and sends finished HTML — no spinner, fresh each visit.
export default async function Dashboard() {
  const res = await fetch("https://jsonplaceholder.typicode.com/users/1", {
    cache: "no-store",                                 // SSR: rebuild every request
  });
  const user = await res.json();                       // data ready before HTML is sent
  return <h1>Welcome, {user.name}</h1>;                // content is in the HTML already
}
```

**Why Next.js wins here:** The React version makes the user wait through a "Loading..." state on every visit because data is fetched in the browser, and search engines see only the spinner. The Next.js SSR version fetches on the server and ships complete HTML, so the name is visible instantly and indexable — while still being freshly fetched on every request.

---

## 💻 Running Code Example

A search results page is a classic SSR use case because results change per query and must be current.

```jsx
// File: app/search/page.js
// SSR search page. It reads the query from the URL and fetches matching data per request.
export default async function SearchPage({ searchParams }) {
  // searchParams holds the ?q=... part of the URL, e.g. /search?q=sun
  const query = searchParams.q ?? "";                  // default to empty string

  const res = await fetch(                              // runs on the server, each request
    "https://jsonplaceholder.typicode.com/posts",
    { cache: "no-store" }                              // SSR: always fetch fresh
  );
  const allPosts = await res.json();                   // every post from the API

  // Filter posts whose title contains the search query (case-insensitive).
  const results = allPosts.filter((p) =>
    p.title.toLowerCase().includes(query.toLowerCase())
  );

  return (
    <main>
      <h1>Search results for: "{query}"</h1>           {/* echo the query */}
      <p>{results.length} match(es) found</p>          {/* count the matches */}
      <ul>
        {results.slice(0, 10).map((p) => (             // show up to 10 results
          <li key={p.id}>{p.title}</li>
        ))}
      </ul>
    </main>
  );
}
```

### 🖥️ What You Will See

- Visiting `/search?q=sun` shows "Search results for: "sun"" and lists every post title containing "sun", with a count.
- Changing the URL to `/search?q=qui` re-runs the fetch and filter on the server and shows a different set of matches.
- Because the filtering happens on the server before the HTML is sent, the results are present in the page source — good for SEO and instant display, with no client-side loading spinner.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant U as User Browser
    participant S as Next.js Server
    participant API as Data Source

    U->>S: GET /search?q=sun
    S->>API: Fetch data (no-store, fresh)
    API-->>S: Return data
    S->>S: Render React to full HTML
    S-->>U: Complete HTML (content visible)
    U->>U: Download JS and hydrate (now interactive)
```

**Reading this diagram:** The user requests the page (top). The server immediately fetches fresh data from the data source, then renders the React components into a complete HTML string and sends it back — at this point the user can already *see* the content. Finally, the browser downloads the JavaScript and hydrates the page, making it interactive. The key point versus CSR: the content-producing work happens on the server before the response, not in the browser after it.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Using `cache: "no-store"` everywhere, making every page SSR.
✅ **Fix:** Reserve SSR for genuinely dynamic pages; cache the rest as SSG/ISR.
💡 **Why:** SSR runs work on every request, so overusing it increases server load and latency without benefit for static content.

❌ **Mistake:** Using browser-only APIs like `window` or `localStorage` in an SSR server component.
✅ **Fix:** Move browser-only logic into a client component marked `"use client"`.
💡 **Why:** Server components run on the server where `window` does not exist, so referencing it throws an error during rendering.

❌ **Mistake:** Forgetting that SSR adds latency from the data fetch on each request.
✅ **Fix:** Cache slow upstream calls or use ISR when per-request freshness is unnecessary.
💡 **Why:** The user waits for the server's data fetch before any HTML arrives, so a slow API directly slows the page.

---

## 🎯 Interview Questions & Answers

**Q1: What is Server-Side Rendering and what problem does it solve?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Razorpay)*
✅ Answer: Server-Side Rendering builds a page's full HTML on the server for each incoming request, then sends that finished HTML to the browser. It solves two problems that client-side rendering has: poor SEO (search engines see real content instead of an empty shell) and slow first paint (users see content immediately rather than waiting for JavaScript). It is especially valuable for pages that must reflect fresh or user-specific data on every visit.
💡 Bonus point to mention: After the HTML arrives, the browser hydrates it to make it interactive, so SSR improves *perceived* performance even though total interactivity arrives slightly later.

**Q2: Walk through the SSR request lifecycle internally.**
🏢 *Asked at: Vercel, Airbnb*
✅ Answer: A request hits the Next.js server, which matches the route and runs the corresponding server component. The component fetches any required data, then React renders the component tree to an HTML string on the server. That HTML, along with a reference to the needed JavaScript, is streamed back to the browser, which paints the content immediately. The browser then downloads the JavaScript bundle and hydrates the markup, attaching event handlers so the page becomes interactive.
💡 Bonus point to mention: With the App Router, this can be streamed in chunks using Suspense, so parts of the page can display before slower data resolves, improving time-to-first-byte and perceived speed.

**Q3: When would you choose SSR over SSG or ISR?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Choose SSR when the content must be correct on every single request or depends on the specific user or request — for example a personalized feed, a search results page driven by query params, or a dashboard showing live data. SSG and ISR serve cached HTML, which cannot reflect per-request or per-user variation accurately. The deciding factor is whether the page's content varies by request; if yes, SSR (or client fetching) is appropriate.
💡 Bonus point to mention: You can blend approaches — render a mostly-static shell with ISR and fetch the small personalized part on the client — to avoid paying SSR cost for the whole page.

**Q4: How would you keep an SSR page performant under heavy traffic?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would add caching at multiple layers: cache slow upstream API or database calls, use a CDN for any cacheable fragments, and consider converting non-personalized parts to ISR so they are not rebuilt per request. I would also minimize the data fetched per request, parallelize independent fetches, and stream the response with Suspense so the user sees content before all data resolves. Capacity planning and monitoring of server response times round it out.
💡 Bonus point to mention: A powerful pattern is "SSR the personalized shell, cache everything else," so the per-request work is minimal and the bulk of the page is served from cache.

**Q5: What are the trade-offs and failure modes of SSR at scale?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: SSR shifts rendering cost to the server on every request, so under high traffic it can saturate CPU and overwhelm upstream data sources, increasing latency or causing outages without caching. It also requires always-on server infrastructure, unlike static files served from a CDN. Failure modes include slow upstreams blocking the whole response, hydration mismatches between server and client output, and cache stampedes when many requests miss simultaneously. Mitigations are caching, streaming, request coalescing, and graceful fallbacks.
💡 Bonus point to mention: Hydration mismatches from non-deterministic rendering (timestamps, random values, `window` access) are a subtle but common SSR bug that causes React to discard and re-render, hurting performance and UX.

---

## 🔗 Navigation

⬅️ Previous: [01 — CSR vs SSR vs SSG](./01-csr-vs-ssr-vs-ssg.md)
➡️ Next: [03 — Static Site Generation](./03-static-site-generation.md)
🏠 Module Home: [02 — Rendering](./README.md)
