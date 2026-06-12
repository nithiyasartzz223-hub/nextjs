# getServerSideProps (Pages Router)

## 🤔 What is this? (Plain English First)

`getServerSideProps` is like a **barista making your coffee fresh the instant you order**. Nothing is pre-made. Every single request triggers a brand-new preparation on the server, so what you get is always current — and tailored to your specific order.

> ⚠️ Note: `getServerSideProps` is a **Pages Router** function. In the App Router you achieve the same thing by fetching with `cache: "no-store"` in a server component. You still need to know it for interviews and legacy code.

---

## 🧠 The Simple Explanation

1. **It runs on every request, on the server.** Unlike `getStaticProps` (build time only), `getServerSideProps` runs fresh each time a user requests the page — this is how the Pages Router does SSR.

2. **It has access to the request.** It receives a `context` object containing the request, query parameters, cookies, and headers — so it can produce personalized or request-specific content.

3. **It returns data as `props`.** Like `getStaticProps`, whatever you return under `props` is handed to your page component.

4. **It keeps secrets safe.** The code never reaches the browser, so API keys and database credentials are safe to use inside it.

5. **Use it when freshness or personalization matters.** Dashboards, search results, and anything that depends on the logged-in user or the exact moment of the request are good fits — at the cost of per-request server work.

---

## ⚛️ React Way vs Next.js Way

App Router (modern) vs Pages Router `getServerSideProps` (older):

| Dimension | App Router (modern) | Pages Router `getServerSideProps` |
|-----------|---------------------|-----------------------------------|
| SSR trigger | `cache: "no-store"` in fetch | Presence of `getServerSideProps` |
| Request access | `cookies()`, `headers()`, `searchParams` | `context.req`, `context.query` |
| Data delivery | Used directly in component | Returned as `props` |
| Runs when | Per request | Per request |
| Boilerplate | Minimal | Separate function + props |

```jsx
// ❌ "OLD" WAY — Pages Router (older approach)
// File: pages/dashboard.js
// Runs on the server for EVERY request; can read cookies/query from context.
export async function getServerSideProps(context) {   // context holds the request
  const { req, query } = context;                     // access request + query string
  const res = await fetch("https://jsonplaceholder.typicode.com/users/1");
  const user = await res.json();                      // fetched fresh each request
  return { props: { user } };                         // hand data to the page
}

export default function Dashboard({ user }) {          // receives user via props
  return <h1>Welcome back, {user.name}</h1>;
}
```

```jsx
// ✅ "NEW" WAY — App Router (recommended approach)
// File: app/dashboard/page.js
// Fetch with no-store in a server component to render fresh per request.
import { cookies } from "next/headers";               // read cookies on the server

export default async function Dashboard() {
  const session = cookies().get("session");           // request-specific data
  const res = await fetch("https://jsonplaceholder.typicode.com/users/1", {
    cache: "no-store",                                 // SSR: fresh every request
  });
  const user = await res.json();                       // used directly
  return <h1>Welcome back, {user.name}</h1>;
}
```

**Why the App Router wins here:** `getServerSideProps` separates fetching into its own function and plumbs data through `props`, and request access goes through a `context` object. The App Router lets you read request data with helpers like `cookies()` and fetch with `no-store` directly in the component, removing the boilerplate. Both run per request; the App Router version is simply more concise and colocated.

---

## 💻 Running Code Example

A personalized greeting page that reads the query string and fetches fresh data per request.

```jsx
// File: pages/greeting.js   (Pages Router)
// getServerSideProps runs on EVERY request, on the server.
export async function getServerSideProps(context) {
  // Read the ?name=... from the URL query string (request-specific).
  const name = context.query.name || "Guest";         // default to "Guest"

  // Fetch a fresh "tip of the moment" on every request.
  const res = await fetch("https://jsonplaceholder.typicode.com/posts/1");
  const tip = await res.json();                        // fetched per request

  // Capture the server time to prove it runs fresh each time.
  const serverTime = new Date().toLocaleTimeString();

  return {
    props: { name, tip, serverTime },                  // pass everything to the page
  };
}

export default function Greeting({ name, tip, serverTime }) {
  return (
    <main>
      <h1>👋 Hello, {name}!</h1>                        {/* personalized from query */}
      <p>Rendered on server at: {serverTime}</p>        {/* changes every reload */}
      <h2>Tip of the moment</h2>
      <p>{tip.title}</p>                                 {/* fresh data each request */}
    </main>
  );
}
```

### 🖥️ What You Will See

- Visiting `/greeting?name=Asha` shows "👋 Hello, Asha!" with a server-rendered timestamp and a tip.
- Reloading the page changes the timestamp every single time — proof that `getServerSideProps` runs on each request, not once.
- Changing the query to `/greeting?name=Ravi` updates the greeting immediately, demonstrating request-specific personalization.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant U as User Browser
    participant S as Next.js Server
    participant API as Data Source

    U->>S: Request /greeting?name=Asha
    S->>S: getServerSideProps reads query (name=Asha)
    S->>API: Fetch fresh data
    API-->>S: Data
    S->>S: Render page with props -> HTML
    S-->>U: Fresh, personalized HTML
    Note over U,S: This repeats on EVERY request
```

**Reading this diagram:** Each request from the user triggers the full cycle on the server. `getServerSideProps` reads the request's query (here `name=Asha`), fetches fresh data, renders the page with those props into HTML, and returns it. The bottom note emphasizes the defining trait: this entire sequence repeats for *every* request, which is what makes it fresh and personalized but also more server-intensive than static generation.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Using `getServerSideProps` for content that never changes.
✅ **Fix:** Use `getStaticProps` (or App Router static fetch) so the page is pre-built.
💡 **Why:** Running per-request work for static content wastes server resources and slows responses unnecessarily.

❌ **Mistake:** Doing slow, sequential fetches inside `getServerSideProps`, blocking the response.
✅ **Fix:** Parallelize independent fetches with `Promise.all` and add timeouts.
💡 **Why:** The user waits for everything in the function to finish before any HTML is sent, so slow serial calls directly delay the page.

❌ **Mistake:** Expecting `getServerSideProps` to work in the App Router's `app/` folder.
✅ **Fix:** In the App Router, fetch with `cache: "no-store"` in a server component.
💡 **Why:** It is a Pages Router API and has no effect in `app/`, leaving the page without its data.

---

## 🎯 Interview Questions & Answers

**Q1: What is `getServerSideProps` and when does it run?**
🏢 *Asked at: commonly asked in mid frontend interviews (Razorpay, Freshworks)*
✅ Answer: `getServerSideProps` is a Pages Router function that runs on the server for every incoming request, fetching data and passing it to the page as props — this is how the Pages Router implements Server-Side Rendering. It can read request-specific information like cookies, headers, and query parameters from its `context` argument, making it suitable for personalized or always-fresh pages. Its code stays on the server, so secrets are safe. The cost is per-request computation.
💡 Bonus point to mention: In the App Router, the equivalent is fetching with `cache: "no-store"` or reading request data via `cookies()`/`headers()` inside a server component.

**Q2: How does `getServerSideProps` access request data, and why can't `getStaticProps`?**
🏢 *Asked at: Vercel*
✅ Answer: `getServerSideProps` receives a `context` object containing the request and response objects, the query string, route params, and cookies, because it executes per request when a real request exists. `getStaticProps` runs at build time, before any user request, so there is simply no request context to read — that is why it cannot access cookies or headers. The presence or absence of a live request is the fundamental distinction.
💡 Bonus point to mention: This is also why `getServerSideProps` cannot be statically cached at build — its output depends on runtime request data.

**Q3: When should you use `getServerSideProps` versus `getStaticProps` with ISR?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Use `getServerSideProps` when each request genuinely needs fresh or request-specific data — authenticated dashboards, search results, or anything depending on cookies. Use `getStaticProps` with `revalidate` (ISR) when content is shared across users and only needs periodic freshness, because it serves cached pages and regenerates on a schedule, which is far cheaper and faster. Prefer ISR unless per-request freshness or personalization is strictly required.
💡 Bonus point to mention: A common senior insight is that many pages mistakenly use `getServerSideProps` when ISR would serve the same content with better performance and lower cost.

**Q4: How would you keep a `getServerSideProps` page fast and reliable under load?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would parallelize independent data fetches with `Promise.all`, add timeouts and fallbacks for slow upstreams, and cache expensive upstream responses where possible. I would minimize the data fetched to what the initial render needs, deferring the rest to client-side fetching. I would also add caching headers or a CDN layer for any portion that can be shared, and monitor server response times. The goal is to shrink and protect the per-request work.
💡 Bonus point to mention: Setting appropriate `Cache-Control` headers on the response lets a CDN cache SSR output briefly, dramatically cutting origin load for identical requests.

**Q5: What are the scalability trade-offs of `getServerSideProps`?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Because it runs on every request, `getServerSideProps` scales with traffic and depends on server and upstream capacity, so high load can saturate compute and overwhelm data sources without caching. It also prevents pure CDN caching since output is request-dependent, and slow upstreams directly increase latency for users. Mitigations include response caching, request coalescing, parallel fetches, and moving non-personalized content to ISR. The trade-off is real-time freshness against cost and scalability.
💡 Bonus point to mention: The deeper architectural point is that SSR shifts cost from build time to request time, so capacity planning and caching strategy become first-class concerns rather than afterthoughts.

---

## 🔗 Navigation

⬅️ Previous: [02 — getStaticProps](./02-getStaticProps.md)
➡️ Next: [04 — getStaticPaths](./04-getStaticPaths.md)
🏠 Module Home: [03 — Data Fetching](./README.md)
