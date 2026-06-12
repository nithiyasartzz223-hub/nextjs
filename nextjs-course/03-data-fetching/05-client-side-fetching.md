# Client-Side Fetching (useEffect & SWR)

## 🤔 What is this? (Plain English First)

Client-side fetching is like a **diner refilling their own coffee from a pot left at the table**. The kitchen already served the main meal (the page), and now you top up your own cup (extra data) whenever you want — without bothering the kitchen. It happens in the browser, after the page is already showing.

---

## 🧠 The Simple Explanation

1. **Sometimes data must be fetched in the browser.** For things that depend on user interaction (typing in a search box), need frequent updates (live prices), or belong to the logged-in user after load, fetching on the client is the right tool.

2. **The classic way is `useEffect` + `fetch`.** [`useEffect` runs code after the component appears on screen.] You fetch the data, store it in state, and the component re-renders when it arrives. You must manage loading and error states yourself.

3. **The better way is SWR.** [SWR is a small data-fetching library from Vercel; the name means "stale-while-revalidate".] It handles caching, revalidation, loading, and error states for you, and shares data across components.

4. **SWR shows cached data instantly, then refreshes.** It returns the last-known value immediately (no spinner on repeat visits) while quietly fetching the latest in the background.

5. **Client fetching requires a client component.** Anything using `useEffect` or SWR's `useSWR` must be in a file marked `"use client"`.

---

## ⚛️ React Way vs Next.js Way

Here the comparison is **manual `useEffect`** vs **SWR** (both run on the client; SWR is the recommended approach in Next.js client components).

| Dimension | useEffect + fetch | SWR |
|-----------|-------------------|-----|
| Loading/error state | You write it manually | Built in (`isLoading`, `error`) |
| Caching | None (refetch every mount) | Automatic cache |
| Revalidation | Manual | Automatic (focus, interval, etc.) |
| Deduplication | None | Shared requests deduped |
| Code length | More boilerplate | Concise |

```jsx
// ❌ MANUAL WAY — useEffect + fetch
// File: app/profile/ManualProfile.js
"use client";                                          // client component required
import { useEffect, useState } from "react";

export default function ManualProfile() {
  const [user, setUser] = useState(null);              // data state
  const [loading, setLoading] = useState(true);        // loading state (manual)
  const [error, setError] = useState(null);            // error state (manual)

  useEffect(() => {
    fetch("https://jsonplaceholder.typicode.com/users/1")
      .then((r) => {
        if (!r.ok) throw new Error("Failed");          // handle HTTP errors
        return r.json();
      })
      .then(setUser)                                    // store data
      .catch(setError)                                  // store error
      .finally(() => setLoading(false));                // stop loading
  }, []);

  if (loading) return <p>Loading...</p>;               // manual loading UI
  if (error) return <p>Something went wrong.</p>;      // manual error UI
  return <h1>{user.name}</h1>;
}
```

```jsx
// ✅ RECOMMENDED WAY — SWR
// File: app/profile/SwrProfile.js
"use client";                                          // client component required
import useSWR from "swr";                              // install with: npm install swr

// A "fetcher" is a tiny function that gets the data for a URL.
const fetcher = (url) => fetch(url).then((r) => r.json());

export default function SwrProfile() {
  // useSWR(key, fetcher) returns data, error, and loading automatically.
  const { data, error, isLoading } = useSWR(
    "https://jsonplaceholder.typicode.com/users/1",
    fetcher
  );

  if (isLoading) return <p>Loading...</p>;             // provided for you
  if (error) return <p>Something went wrong.</p>;      // provided for you
  return <h1>{data.name}</h1>;                          // cached + auto-revalidated
}
```

**Why SWR wins here:** The manual `useEffect` version forces you to hand-write loading, error, and caching logic in every component, and it refetches from scratch on each mount. SWR gives you `isLoading` and `error` for free, caches results so repeat renders are instant, deduplicates identical requests, and automatically revalidates (for example when the window regains focus). Less code, fewer bugs, better UX.

---

## 💻 Running Code Example

A live search box: as the user types, it fetches matching results on the client using SWR.

```jsx
// File: app/live-search/page.js
"use client";                                          // interactive -> client component
import { useState } from "react";
import useSWR from "swr";                              // npm install swr

// Fetcher: turn a URL into parsed JSON.
const fetcher = (url) => fetch(url).then((r) => r.json());

export default function LiveSearch() {
  const [query, setQuery] = useState("");              // what the user typed

  // Only fetch when there is a query; SWR caches per unique URL.
  const { data, isLoading } = useSWR(
    query ? "https://jsonplaceholder.typicode.com/posts" : null, // null = don't fetch
    fetcher
  );

  // Filter the fetched posts by the query (client-side).
  const results = (data || []).filter((p) =>
    p.title.toLowerCase().includes(query.toLowerCase())
  );

  return (
    <main>
      <h1>🔎 Live Search</h1>
      <input
        value={query}                                  // controlled input
        onChange={(e) => setQuery(e.target.value)}     // update query as user types
        placeholder="Type to search posts..."
      />
      {isLoading && <p>Loading...</p>}                 {/* SWR loading flag */}
      <ul>
        {results.slice(0, 8).map((p) => (              // show up to 8 matches
          <li key={p.id}>{p.title}</li>
        ))}
      </ul>
    </main>
  );
}
```

### 🖥️ What You Will See

The page shows a search box. As soon as you type a letter, SWR fetches the posts (only once, then serves from cache) and the list filters live to titles containing what you typed. Typing more letters narrows the results instantly because the data is already cached — there is no repeated network spinner after the first fetch. Clearing the box stops fetching (the SWR key becomes `null`).

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant U as User (typing)
    participant C as Client Component (SWR)
    participant Cache as SWR Cache
    participant API as API

    U->>C: Types "sun"
    C->>Cache: Is this URL cached?
    Cache-->>C: Yes -> return cached data instantly
    C->>API: Revalidate in background
    API-->>C: Fresh data
    C->>Cache: Update cache
    C-->>U: Render filtered results
```

**Reading this diagram:** When the user types, the client component asks SWR's cache for the data. If it is cached, SWR returns it instantly so the UI updates immediately. In parallel, SWR revalidates by fetching fresh data from the API in the background and updates its cache, so the next render reflects the latest data. This stale-while-revalidate cycle is why SWR feels fast: the user sees cached results right away and freshness arrives quietly afterward.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Using client-side fetching for data that could be server-rendered.
✅ **Fix:** Fetch initial, SEO-relevant data on the server; use client fetching for interactive/live data.
💡 **Why:** Client fetching hurts SEO and first paint, so it should be reserved for genuinely client-driven needs.

❌ **Mistake:** Forgetting `"use client"` on a component that uses `useEffect` or `useSWR`.
✅ **Fix:** Add `"use client"` at the very top of the file.
💡 **Why:** These hooks require the browser runtime, so without the directive the component is treated as a server component and errors.

❌ **Mistake:** Re-fetching on every render with `useEffect` and no caching, causing flicker and waste.
✅ **Fix:** Use SWR (or React Query) for built-in caching, deduplication, and revalidation.
💡 **Why:** Uncached refetching repeats network calls and resets loading states, producing a janky experience.

---

## 🎯 Interview Questions & Answers

**Q1: How do you fetch data on the client in Next.js, and when is it appropriate?**
🏢 *Asked at: commonly asked in mid frontend interviews (Razorpay, Freshworks)*
✅ Answer: Client-side fetching happens inside a client component (marked `"use client"`) using `useEffect` with `fetch`, or a library like SWR or React Query. It is appropriate for data that depends on user interaction, needs frequent live updates, or is personalized and fetched after the initial load — for example search-as-you-type, polling dashboards, or actions triggered by clicks. For initial, SEO-relevant content, server fetching is preferred; client fetching complements it for interactivity.
💡 Bonus point to mention: A common production pattern is to server-render the initial data and then hydrate a client library like SWR with that data as its initial cache, getting both SEO and live updates.

**Q2: What does SWR do under the hood, and what does "stale-while-revalidate" mean?**
🏢 *Asked at: Vercel*
✅ Answer: SWR maintains an in-memory cache keyed by the request key (usually the URL). On render it returns any cached value immediately — the "stale" data — while triggering a background fetch to get fresh data, then updates the cache and re-renders — the "revalidate" step. It also deduplicates concurrent requests for the same key, and can revalidate on window focus, reconnection, or intervals. This gives instant perceived loads with eventual freshness.
💡 Bonus point to mention: Because the cache is shared by key, multiple components requesting the same data trigger only one network call and stay in sync automatically.

**Q3: useEffect + fetch vs SWR — what are the trade-offs?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Manual `useEffect` + `fetch` is dependency-free and fine for one-off, simple fetches, but you must hand-write loading, error, caching, and revalidation, and it refetches on every mount. SWR adds a small dependency but provides caching, deduplication, automatic revalidation, and built-in loading/error states, reducing boilerplate and bugs. For anything beyond a trivial fetch, SWR (or React Query) is usually the better choice; for a single isolated call, manual fetch can be acceptable.
💡 Bonus point to mention: SWR's request deduplication is a subtle but big win in component trees where the same data is needed in multiple places, avoiding redundant network calls.

**Q4: How would you implement a live-updating dashboard widget efficiently on the client?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would use SWR with a `refreshInterval` to poll at a sensible cadence, or subscribe to a websocket and feed updates into SWR's cache via mutation. I would server-render the initial value for fast first paint and pass it as SWR's fallback data to avoid an initial spinner. I would also pause revalidation when the tab is hidden to save resources and dedupe requests so multiple widgets sharing data hit the network once. This balances freshness, performance, and cost.
💡 Bonus point to mention: Using `fallbackData` from a server fetch eliminates the loading flash on first render while still getting live client updates — the best of both worlds.

**Q5: What are the performance and correctness pitfalls of client-side fetching at scale?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Pitfalls include request waterfalls and over-fetching that bloat network usage, race conditions where a slower earlier request overwrites a newer response, memory leaks from setting state after unmount, and SEO loss because content is not in the initial HTML. Caching libraries mitigate races and duplication, AbortController cancels stale requests, and cleanup in effects prevents leaks. At scale, you also need throttling/debouncing for inputs and careful cache invalidation to avoid stale or inconsistent data.
💡 Bonus point to mention: The classic race-condition bug — typing fast in a search box and getting an out-of-order result — is solved by aborting in-flight requests or keying responses to the latest query, which SWR/React Query handle for you.

---

## 🔗 Navigation

⬅️ Previous: [04 — getStaticPaths](./04-getStaticPaths.md)
➡️ Next: [Module 04 — App Router](../04-app-router/README.md)
🏠 Module Home: [03 — Data Fetching](./README.md)
