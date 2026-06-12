# Fetch in Server Components

## 🤔 What is this? (Plain English First)

Imagine ordering at a restaurant where the **waiter walks straight into the kitchen, picks up your finished dish, and brings it out** — all before you even see the table. In the App Router, a server component can grab the data and build the page in the "kitchen" (server), so you receive a complete plate, not an empty table with a "food is coming" note.

---

## 🧠 The Simple Explanation

1. **Server components can fetch data directly.** Because they run on the server, you can `await fetch(...)` right inside the component function. No special helper functions, no extra hooks.

2. **You mark the component `async`.** [`async` lets a function pause and wait for something slow, like a network request, using `await`.] This is the entire mechanism: an async server component that awaits its data.

3. **The data is ready before HTML is sent.** Since fetching happens on the server during rendering, the finished HTML already contains the data — great for speed and SEO.

4. **`fetch` controls the rendering strategy.** The same `fetch` call decides whether the page is SSG, ISR, or SSR via its cache options: `force-cache` (SSG), `next: { revalidate: N }` (ISR), `no-store` (SSR). One API, all strategies.

5. **No `useEffect`, no loading flicker.** Unlike client fetching, you do not render an empty page first and fill it later. The server waits, then sends a complete page.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React (`useEffect`) | Next.js server component |
|-----------|---------------------|--------------------------|
| Where fetch runs | Browser | Server |
| When | After first paint | Before HTML is sent |
| Loading state needed? | Yes (spinner) | No (data ready) |
| SEO | Weak | Strong |
| API keys safe? | No (exposed) | Yes (stay on server) |

```jsx
// ❌ REACT WAY
// File: src/Users.jsx
// Fetch happens in the browser after render; you must manage loading + errors.
import { useEffect, useState } from "react";

export default function Users() {
  const [users, setUsers] = useState([]);            // empty until fetch resolves
  const [loading, setLoading] = useState(true);      // track loading manually
  useEffect(() => {
    fetch("https://jsonplaceholder.typicode.com/users")
      .then((r) => r.json())
      .then((data) => { setUsers(data); setLoading(false); });
  }, []);
  if (loading) return <p>Loading...</p>;             // user sees a spinner first
  return <ul>{users.map((u) => <li key={u.id}>{u.name}</li>)}</ul>;
}
```

```jsx
// ✅ NEXT.JS WAY
// File: app/users/page.js
// Async server component: fetch and await directly, no hooks, no loading flicker.
export default async function Users() {
  const res = await fetch("https://jsonplaceholder.typicode.com/users"); // on the server
  const users = await res.json();                    // data ready right here
  return (
    <ul>
      {users.map((u) => (                             // render the complete list
        <li key={u.id}>{u.name}</li>
      ))}
    </ul>
  );
}
```

**Why Next.js wins here:** The React version requires manual `loading` and error state, fetches in the browser (slow, weak SEO), and risks exposing API keys. The server-component version is shorter, runs on the server so the HTML arrives complete, keeps secrets safe, and needs no loading spinner. The same `fetch` you already know — just placed where it belongs.

---

## 💻 Running Code Example

A real users directory page that fetches a list and links to each profile.

```jsx
// File: app/directory/page.js
// Server component that fetches a list of users and renders them with links.
import Link from "next/link"; // for navigation to each user's page

export default async function Directory() {
  const res = await fetch("https://jsonplaceholder.typicode.com/users", {
    next: { revalidate: 3600 },                       // ISR: refresh hourly
  });
  const users = await res.json();                     // array of user objects
  return (
    <main>
      <h1>👥 User Directory</h1>
      <ul>
        {users.map((user) => (                         // one entry per user
          <li key={user.id}>
            {/* Link to a dynamic profile page for this user */}
            <Link href={`/directory/${user.id}`}>
              {user.name} — {user.email}               {/* show name and email */}
            </Link>
          </li>
        ))}
      </ul>
    </main>
  );
}
```

```jsx
// File: app/directory/[id]/page.js
// Server component that fetches ONE user by id from the URL.
export default async function UserProfile({ params }) {
  const res = await fetch(                              // fetch the specific user
    `https://jsonplaceholder.typicode.com/users/${params.id}`
  );
  const user = await res.json();                       // the user object
  return (
    <article>
      <h1>{user.name}</h1>                              {/* full name */}
      <p>📧 {user.email}</p>                            {/* email */}
      <p>🏢 {user.company.name}</p>                     {/* company name */}
      <p>🌐 {user.website}</p>                          {/* website */}
    </article>
  );
}
```

### 🖥️ What You Will See

- Visiting `/directory` shows "👥 User Directory" and a list of 10 users (name and email), each a clickable link.
- Clicking a user navigates to `/directory/3` (for example), showing that user's name, email, company, and website.
- Both pages display data instantly with no loading spinner, and the content appears in the page source — confirming the fetch happened on the server before the HTML was sent.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant U as Browser
    participant S as Next.js Server (component)
    participant API as JSONPlaceholder API

    U->>S: Request /directory
    S->>API: await fetch(users)
    API-->>S: JSON data
    S->>S: Render list to HTML
    S-->>U: Complete HTML (list already filled)
    U->>U: Hydrate any client islands
```

**Reading this diagram:** The browser requests the page. The server component runs and `await`s the fetch to the API, which returns JSON. The server renders the list into HTML and sends the *complete* page back — the list is already filled in. Only then does the browser hydrate any interactive parts. Contrast this with client fetching, where the empty page would be sent first and the API call would happen in the browser afterward.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Adding `"use client"` and then trying to `await fetch` at the top level of the component.
✅ **Fix:** Keep data-fetching components as server components (no `"use client"`).
💡 **Why:** Client components cannot be `async` in the same way; top-level `await` for rendering data belongs in server components.

❌ **Mistake:** Forgetting to handle a failed fetch, so the page crashes on API errors.
✅ **Fix:** Check `res.ok` and throw or call `notFound()` when appropriate; add an `error.js`.
💡 **Why:** `fetch` does not throw on HTTP errors like 404, so unhandled bad responses produce confusing crashes.

❌ **Mistake:** Not setting a cache option and being surprised by the default caching behavior.
✅ **Fix:** Explicitly choose `force-cache`, `revalidate`, or `no-store` to match your freshness needs.
💡 **Why:** The cache option determines whether the page is SSG, ISR, or SSR, so being explicit avoids stale-or-too-fresh surprises.

---

## 🎯 Interview Questions & Answers

**Q1: How do you fetch data in the Next.js App Router?**
🏢 *Asked at: commonly asked in mid frontend interviews (Razorpay, Freshworks)*
✅ Answer: In the App Router you fetch data directly inside an async server component using the standard `fetch` API with `await`. Because the component runs on the server, the data is retrieved during rendering and baked into the HTML before it is sent, so there is no client-side loading flicker and SEO is strong. You no longer need `getStaticProps` or `getServerSideProps` — the component itself owns its data. The `fetch` call's cache options determine whether the page behaves as SSG, ISR, or SSR.
💡 Bonus point to mention: Next.js extends the native `fetch` with automatic request deduplication and caching, so the same fetch called in multiple components during one render hits the network only once.

**Q2: How does fetch caching work in server components, and how do you control it?**
🏢 *Asked at: Vercel*
✅ Answer: Next.js augments `fetch` with caching controls. Using `cache: "force-cache"` caches the result and makes the page effectively static (SSG); `next: { revalidate: N }` enables ISR by refreshing at most every N seconds; and `cache: "no-store"` opts out of caching for fully dynamic SSR. You can also set `revalidate` at the route segment level. These options let a single fetch call dictate the page's rendering and freshness behavior.
💡 Bonus point to mention: You can tag fetches with `next: { tags: [...] }` and later call `revalidateTag` to invalidate related caches on demand, which is powerful for CMS-driven updates.

**Q3: When should data be fetched on the server versus the client in Next.js?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Fetch on the server when the data is needed for the initial render, affects SEO, or involves secrets like API keys, because server fetching produces complete HTML and keeps credentials safe. Fetch on the client when the data is user-specific, highly interactive, or changes after load in response to user actions — like live search-as-you-type or polling. The default should be server fetching, with client fetching reserved for genuinely interactive or post-load needs.
💡 Bonus point to mention: A hybrid is common — server-render the initial data for speed and SEO, then use a client library like SWR to keep it fresh as the user interacts.

**Q4: How would you handle errors and loading states for server-component data fetching in production?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would check `res.ok` after each fetch and either throw to trigger the nearest `error.js` boundary or call `notFound()` for missing resources, ensuring graceful failure. For loading, I would add a `loading.js` file so Next.js streams a fallback UI via Suspense while the server data resolves. I would also set timeouts and fallbacks for slow upstreams and log failures for observability. This combines route-level error boundaries with Suspense-based loading for a robust UX.
💡 Bonus point to mention: Because server fetches can be wrapped in Suspense boundaries, you can stream parts of the page independently, showing fast content immediately while slower sections load behind their own fallbacks.

**Q5: What are the performance implications and limits of server-component fetching?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Server fetching reduces client JavaScript and improves first paint, but it shifts the work to the server, so slow or numerous upstream calls directly increase response latency. Sequential awaits create waterfalls; you should parallelize independent fetches with `Promise.all`. Caching and revalidation must be tuned to avoid either staleness or excessive origin load, and unbounded dynamic routes can defeat caching. The discipline is to parallelize, cache appropriately, and stream with Suspense so slow data does not block the whole page.
💡 Bonus point to mention: Request waterfalls are the most common hidden performance bug — awaiting one fetch before starting an independent next one — and `Promise.all` or restructuring the component tree fixes it.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — getStaticProps](./02-getStaticProps.md)
🏠 Module Home: [03 — Data Fetching](./README.md)
