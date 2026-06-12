# Pages Router vs App Router

## 🤔 What is this? (Plain English First)

Think of two generations of the same phone. The **Pages Router** is the older model — reliable and familiar. The **App Router** is the new model — same brand, more powerful features, and the one the company now actively improves. Both make calls (build websites), but the new one does more with less effort.

---

## 🧠 The Simple Explanation

1. **There are two routing systems in Next.js.** This confuses many beginners. The older one uses a `pages/` folder and is called the **Pages Router**. The newer one uses an `app/` folder and is called the **App Router**.

2. **The history.** The Pages Router came first and powered Next.js for years. In Next.js 13 (and stabilized in 13.4+), the team introduced the App Router, built around React Server Components [React Server Components: components that run on the server and send finished HTML, keeping heavy logic off the user's browser]. Next.js 14+ recommends the App Router for new projects.

3. **The structural difference.** In the Pages Router, a file *is* a route (`pages/about.js` → `/about`). In the App Router, a *folder with a `page.js`* is a route (`app/about/page.js` → `/about`). The App Router also adds special files: `layout.js`, `loading.js`, `error.js`.

4. **Data fetching changed.** The Pages Router used special functions like `getServerSideProps` and `getStaticProps`. The App Router lets you `await fetch()` directly inside server components — much simpler.

5. **The migration mindset.** You do not need to rewrite old apps overnight; both routers can coexist in one project. For *new* learning and new projects, focus on the App Router — it is the present and future of Next.js.

---

## ⚛️ React Way vs Next.js Way

Here the comparison is between the **two Next.js routers** (this is the key interview comparison):

| Dimension | Pages Router (older) | App Router (newer, recommended) |
|-----------|----------------------|---------------------------------|
| Folder | `pages/` | `app/` |
| Route definition | A file = a route | A folder + `page.js` = a route |
| Default component type | Client components | Server components |
| Shared layout | `_app.js` (one global wrapper) | Nested `layout.js` per folder |
| Data fetching | `getServerSideProps`, `getStaticProps` | `async` server components + `fetch` |
| Loading state | Manual | Built-in `loading.js` |
| Error handling | Manual / `_error.js` | Built-in `error.js` |
| Status | Maintained, but legacy | Actively developed standard |

```jsx
// ❌ PAGES ROUTER (older approach)
// File: pages/blog/[id].js
// Data is fetched via a special exported function.
export async function getServerSideProps(context) { // runs on the server per request
  const { id } = context.params;                     // read the id from the URL
  const res = await fetch(`https://api.example.com/posts/${id}`); // fetch the post
  const post = await res.json();                     // parse the response
  return { props: { post } };                        // pass data to the component as props
}

export default function BlogPost({ post }) {          // receives "post" via props
  return <h1>{post.title}</h1>;                       // display the title
}
```

```jsx
// ✅ APP ROUTER (newer approach)
// File: app/blog/[id]/page.js
// The component itself is async and fetches directly — no special function needed.
export default async function BlogPost({ params }) {  // params holds the URL values
  const res = await fetch(                              // fetch runs on the server
    `https://api.example.com/posts/${params.id}`
  );
  const post = await res.json();                       // parse the response
  return <h1>{post.title}</h1>;                        // display the title
}
```

**Why Next.js wins here (App Router specifically):** The App Router removes the special `getServerSideProps`/`getStaticProps` ceremony — you simply mark the component `async` and `await` your data inline. This is less code, easier to read, and colocates data fetching with the component that uses it. Combined with built-in `layout.js`, `loading.js`, and `error.js`, the App Router handles whole categories of code you previously wrote by hand.

---

## 💻 Running Code Example

Here is the *same* About page built both ways so you can see the structural difference.

```jsx
// File: pages/about.js   (Pages Router — older approach)
// In the Pages Router, this single file becomes the "/about" route.
export default function About() {
  return (
    <main>
      <h1>About (Pages Router)</h1>  {/* rendered at /about */}
      <p>This file alone defines the route.</p>
    </main>
  );
}
```

```jsx
// File: app/about/page.js   (App Router — recommended approach)
// In the App Router, the "about" FOLDER plus page.js becomes "/about".
export default function About() {
  return (
    <main>
      <h1>About (App Router)</h1>   {/* rendered at /about */}
      <p>The folder + page.js defines the route.</p>
    </main>
  );
}
```

### 🖥️ What You Will See

Both approaches produce the identical URL `/about` with an About heading and paragraph. The visible result is the same — the difference is structural. In the Pages Router you created one file (`pages/about.js`). In the App Router you created a folder and a `page.js` inside it (`app/about/page.js`), unlocking the ability to add `layout.js`, `loading.js`, and `error.js` alongside it later.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    Start[New Next.js project] --> Q{Which router?}
    Q -->|App Router app/| App[Server components by default]
    Q -->|Pages Router pages/| Pages[Client components by default]
    App --> A1[Fetch data with async/await in component]
    App --> A2[Use layout.js, loading.js, error.js]
    Pages --> P1[Fetch data with getServerSideProps/getStaticProps]
    Pages --> P2[Use _app.js and _error.js]
    A1 --> Modern[Recommended for new projects]
    A2 --> Modern
    P1 --> Legacy[Supported, but legacy]
    P2 --> Legacy
```

**Reading this diagram:** Starting from a new project, you choose a router (the diamond). The App Router branch (left) defaults to server components and gives you inline async data fetching plus built-in layout, loading, and error files — the recommended modern path. The Pages Router branch (right) defaults to client components and uses the older `getServerSideProps`/`getStaticProps` functions and `_app.js`/`_error.js` files — still supported but considered legacy. The arrows show which features belong to each router.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Mixing App Router tutorials with Pages Router tutorials and copying incompatible code.
✅ **Fix:** Identify which router a tutorial uses (look for `app/` vs `pages/`) and stay consistent.
💡 **Why:** `getServerSideProps` does not work in the App Router, and `async` components do not work in the Pages Router — mixing them causes errors.

❌ **Mistake:** Thinking you must delete the Pages Router to use the App Router.
✅ **Fix:** Know that both can coexist in one project during migration.
💡 **Why:** Next.js supports incremental adoption, so you can migrate route by route instead of all at once.

❌ **Mistake:** Using `getStaticProps`/`getServerSideProps` inside the `app/` folder.
✅ **Fix:** In the App Router, fetch data directly in an `async` server component.
💡 **Why:** Those functions are Pages Router APIs and are simply ignored in the App Router, leaving your data undefined.

---

## 🎯 Interview Questions & Answers

**Q1: What is the difference between the Pages Router and the App Router?**
🏢 *Asked at: commonly asked in mid frontend interviews (Razorpay, Freshworks)*
✅ Answer: The Pages Router is the original Next.js routing system using a `pages/` folder where each file is a route, with data fetched through special functions like `getServerSideProps` and `getStaticProps`. The App Router, introduced in Next.js 13, uses an `app/` folder where a folder plus a `page.js` defines a route, defaults to React Server Components, and lets you fetch data directly in async components. The App Router also adds built-in conventions for layouts, loading, and error states.
💡 Bonus point to mention: The App Router is built on React Server Components and Suspense, which is the deeper reason its data-fetching and streaming model differs so much from the Pages Router.

**Q2: How does data fetching differ internally between the two routers?**
🏢 *Asked at: Vercel*
✅ Answer: In the Pages Router, Next.js calls exported functions (`getServerSideProps` per request, `getStaticProps` at build) and injects their return value as props into the page component. In the App Router, server components run on the server and can `await fetch()` directly; Next.js extends `fetch` with caching and revalidation controls, so the component itself owns its data. The App Router model colocates data with the component and removes the props-injection indirection.
💡 Bonus point to mention: The App Router's `fetch` is automatically deduplicated and cached per request, which the Pages Router's prop functions did not do natively.

**Q3: When would you still choose or keep the Pages Router over the App Router?**
🏢 *Asked at: Meesho, CRED*
✅ Answer: You might keep the Pages Router for large existing applications where a full rewrite is risky, or when a critical dependency or pattern does not yet support the App Router. It is also reasonable if the team is highly productive with the older mental model and the project gains little from server components. Otherwise, for new projects, the App Router is the recommended default. The decision balances migration cost and ecosystem support against the App Router's benefits.
💡 Bonus point to mention: Because both routers coexist, a pragmatic answer is to keep legacy routes in `pages/` and build new features in `app/`, migrating incrementally.

**Q4: How would you migrate a production app from the Pages Router to the App Router?**
🏢 *Asked at: Airbnb, Stripe (senior)*
✅ Answer: I would migrate incrementally, since both routers can run side by side. I would start with low-risk, leaf pages, recreate them under `app/`, convert `getServerSideProps`/`getStaticProps` into async server-component fetching, and move shared chrome into `layout.js`. I would carefully isolate browser-only code into client components marked with `"use client"`, and validate behavior and performance per route before removing the old `pages/` versions. Continuous verification keeps the migration safe.
💡 Bonus point to mention: A key gotcha is that code assuming it runs in the browser (using `window`, `document`, or `localStorage`) breaks in server components, so identifying and isolating those is the riskiest part of migration.

**Q5: What architectural advantages do React Server Components in the App Router provide, and what are the trade-offs?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: React Server Components let component logic and data fetching run on the server, sending only rendered output and minimal JavaScript to the browser, which reduces bundle size and keeps secrets and heavy dependencies server-side. The trade-offs include a new mental model around the server/client boundary, the inability to use hooks like `useState` in server components, and the need to mark interactive components with `"use client"`. You gain performance and security at the cost of conceptual complexity.
💡 Bonus point to mention: Server components also enable streaming with Suspense, so the page can render in chunks as data resolves — a capability the Pages Router could not express cleanly.

---

## 🔗 Navigation

⬅️ Previous: [01 — File-Based Routing](./01-file-based-routing.md)
➡️ Next: [03 — Dynamic Routes](./03-dynamic-routes.md)
🏠 Module Home: [01 — Routing](./README.md)
