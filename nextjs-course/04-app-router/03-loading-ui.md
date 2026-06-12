# Loading UI

## 🤔 What is this? (Plain English First)

Imagine ordering food at a restaurant. Instead of staring at an empty table while the kitchen cooks, the waiter brings you **bread to nibble on** while you wait. `loading.js` is that bread — something pleasant to show instantly while the real content is still being prepared.

---

## 🧠 The Simple Explanation

1. **Server data takes time to arrive.** When a page fetches data on the server, there is a brief moment before the content is ready. Without help, the user might stare at a blank screen.

2. **`loading.js` fills that gap automatically.** Drop a `loading.js` file in a route folder, and Next.js shows it *instantly* while the page's data loads, then swaps in the real content when ready.

3. **It is powered by React Suspense.** [Suspense is a React feature that lets a component "pause" while waiting for something, showing a fallback in the meantime.] Next.js wraps your page in Suspense and uses `loading.js` as the fallback — you do not write the Suspense code yourself.

4. **It enables streaming.** [Streaming means sending the page in pieces as they become ready, instead of waiting for everything.] The shared layout and loading UI appear immediately; the slow content streams in after.

5. **It is scoped per folder.** A `loading.js` in `dashboard/` covers the dashboard route. You can place loading files at different levels for granular loading states.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js `loading.js` |
|-----------|-------------|----------------------|
| Loading state | Manual `useState(true/false)` | Automatic via file |
| Fallback UI | You write Suspense or conditionals | `loading.js` is the fallback |
| Streaming | Manual / complex | Built in |
| Scope | Wherever you add it | Per route segment folder |
| Boilerplate | High | None (just a file) |

```jsx
// ❌ REACT WAY
// File: src/Dashboard.jsx
// You track loading yourself and conditionally render a spinner.
import { useEffect, useState } from "react";

export default function Dashboard() {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);   // manual loading flag
  useEffect(() => {
    fetch("https://jsonplaceholder.typicode.com/users")
      .then((r) => r.json())
      .then((d) => { setData(d); setLoading(false); });
  }, []);
  if (loading) return <p>Loading...</p>;          // manual fallback
  return <ul>{data.map((u) => <li key={u.id}>{u.name}</li>)}</ul>;
}
```

```jsx
// ✅ NEXT.JS WAY
// File: app/dashboard/loading.js
// Next.js shows this automatically while page.js loads its data. No flags needed.
export default function Loading() {
  return <p>⏳ Loading users...</p>;             // instant fallback UI
}

// File: app/dashboard/page.js
export default async function Dashboard() {
  const res = await fetch("https://jsonplaceholder.typicode.com/users"); // on server
  const users = await res.json();                 // when ready, replaces loading.js
  return <ul>{users.map((u) => <li key={u.id}>{u.name}</li>)}</ul>;
}
```

**Why Next.js wins here:** The React version makes you create and toggle a `loading` flag and branch your render logic in every data-loading component. With Next.js, a single `loading.js` file is shown automatically through Suspense while the server fetches data — no flags, no conditionals, and you also get streaming so the layout appears instantly. Less code, better perceived performance.

---

## 💻 Running Code Example

A slow page demonstrating the loading fallback and a reusable skeleton.

```jsx
// File: app/feed/loading.js
// A skeleton placeholder shown instantly while the feed loads.
export default function Loading() {
  return (
    <div>
      <h1>📰 Feed</h1>
      {/* Render 3 grey skeleton bars to mimic the upcoming content shape */}
      {[1, 2, 3].map((n) => (
        <div
          key={n}
          style={{
            height: "20px",
            background: "#e0e0e0",                 // light grey placeholder
            margin: "8px 0",
            borderRadius: "4px",
          }}
        />
      ))}
    </div>
  );
}
```

```jsx
// File: app/feed/page.js
// A deliberately slow server component to make the loading state visible.
export default async function Feed() {
  // Simulate a slow data source by delaying 2 seconds.
  await new Promise((resolve) => setTimeout(resolve, 2000)); // artificial delay

  const res = await fetch("https://jsonplaceholder.typicode.com/posts", {
    cache: "no-store",                             // always fetch fresh
  });
  const posts = await res.json();
  return (
    <div>
      <h1>📰 Feed</h1>
      <ul>
        {posts.slice(0, 5).map((p) => (            // show 5 posts
          <li key={p.id}>{p.title}</li>
        ))}
      </ul>
    </div>
  );
}
```

### 🖥️ What You Will See

When you visit `/feed`, the grey skeleton bars (from `loading.js`) appear **immediately**, giving the impression the page is alive and working. After about 2 seconds (the simulated delay), the skeleton is replaced by the real list of 5 post titles. The shared layout and the "📰 Feed" heading are visible the entire time — the user never sees a blank screen.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant U as Browser
    participant S as Next.js Server
    participant API as Data Source

    U->>S: Request /feed
    S-->>U: Instantly stream layout + loading.js (skeleton)
    S->>API: Fetch feed data
    API-->>S: Data (after delay)
    S-->>U: Stream real page content, replacing skeleton
    Note over U: User saw the skeleton the whole time (no blank screen)
```

**Reading this diagram:** The request arrives and the server *immediately* streams the layout and the `loading.js` skeleton — so the user sees something within milliseconds. Meanwhile the server fetches the feed data. When the data resolves, the server streams the real content, which replaces the skeleton in place. The note highlights the key benefit: thanks to streaming and Suspense, there is never a blank screen, only a smooth skeleton-to-content transition.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Expecting `loading.js` to show for client-side fetches inside a page.
✅ **Fix:** `loading.js` covers the server render/data of the route; manage client-fetch loading inside the client component.
💡 **Why:** `loading.js` is tied to the route's server rendering via Suspense, not to fetches that happen later in the browser.

❌ **Mistake:** Making the loading UI look nothing like the final content.
✅ **Fix:** Use a skeleton that mirrors the real layout's shape.
💡 **Why:** A matching skeleton reduces layout shift and feels faster than a generic spinner.

❌ **Mistake:** Placing `loading.js` at the wrong level, so it covers too much or too little.
✅ **Fix:** Put `loading.js` in the specific folder whose content is slow to load.
💡 **Why:** Scope determines what is replaced by the fallback; the wrong level shows a loading state for unrelated content.

---

## 🎯 Interview Questions & Answers

**Q1: What does `loading.js` do in the App Router?**
🏢 *Asked at: commonly asked in mid frontend interviews (Razorpay, Freshworks)*
✅ Answer: `loading.js` defines an instant loading UI for a route segment. Next.js automatically wraps that segment's page in a React Suspense boundary and uses `loading.js` as the fallback, so it appears immediately while the page's server data is being fetched, then is replaced by the real content. This removes the need to manually track loading state, and it enables streaming so the layout shows right away. It is scoped to the folder it lives in.
💡 Bonus point to mention: Because it leverages Suspense and streaming, the shared layout and loading UI reach the user before the slow data resolves, improving perceived performance and Core Web Vitals.

**Q2: How does `loading.js` relate to React Suspense internally?**
🏢 *Asked at: Vercel*
✅ Answer: Next.js implicitly wraps the route's `page` in a `<Suspense>` boundary whose fallback is the `loading.js` component. When the server component's data fetching suspends, React renders the fallback and streams it to the browser immediately; once the data resolves, React streams the actual content to replace the fallback. So `loading.js` is essentially the Suspense fallback you would otherwise write by hand, provided through a file convention.
💡 Bonus point to mention: You can also place explicit `<Suspense>` boundaries inside a page for finer-grained streaming of individual slow components, complementing the route-level `loading.js`.

**Q3: When would you use `loading.js` versus a manual Suspense boundary inside the page?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Use `loading.js` for a route-wide loading state covering the whole page segment while its primary data loads. Use explicit `<Suspense>` boundaries inside the page when different sections load at different speeds and you want them to stream independently — for example a fast header with a slow data table below. The file convention handles the common whole-route case, while in-page Suspense gives granular control for complex layouts.
💡 Bonus point to mention: Combining both — a `loading.js` skeleton plus inner Suspense boundaries — lets the page shell appear instantly and individual widgets stream in as their data arrives.

**Q4: How would you design loading states to minimize layout shift and improve perceived speed?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would use skeleton screens that match the exact dimensions and structure of the final content so that when real data arrives, elements do not jump — minimizing Cumulative Layout Shift. I would scope loading boundaries so fast content renders immediately and only slow sections show skeletons, and I would stream independent sections with Suspense. Matching shapes plus granular streaming makes the page feel fast and stable rather than flashing a full-page spinner.
💡 Bonus point to mention: Reserving space with fixed-dimension skeletons directly improves the CLS metric, which is a measurable Core Web Vital interviewers at performance-focused companies care about.

**Q5: What are the limitations of file-based loading UI and how do you address complex cases?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: `loading.js` only covers the initial server render of its segment, not subsequent client-side fetches, and it applies to the whole segment, which can be too coarse for pages with mixed-speed content. It also cannot easily represent progressive states beyond "loading then loaded." The fixes are explicit nested Suspense boundaries for granular streaming, client-side loading indicators for post-load fetches, and structuring routes so loading scope matches the actual data dependencies. The convention handles the common case; complex UIs need manual Suspense composition.
💡 Bonus point to mention: For client-driven loading after navigation, the `useTransition` hook and `useFormStatus` give pending states that `loading.js` cannot, rounding out the loading-UX toolkit.

---

## 🔗 Navigation

⬅️ Previous: [02 — Layouts](./02-layouts.md)
➡️ Next: [04 — Error Handling](./04-error-handling.md)
🏠 Module Home: [04 — App Router](./README.md)
