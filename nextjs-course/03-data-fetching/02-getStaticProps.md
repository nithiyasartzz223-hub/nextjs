# getStaticProps (Pages Router)

## 🤔 What is this? (Plain English First)

`getStaticProps` is like a **caterer preparing all the food the night before a party**. By the time guests arrive, every plate is ready. It runs once, before anyone visits, gathers the data, and hands it to your page as a finished tray.

> ⚠️ Note: `getStaticProps` belongs to the **older Pages Router**. In the modern App Router you fetch directly in server components (Module 03, file 01). You still must know `getStaticProps` because it appears in interviews and in many existing codebases.

---

## 🧠 The Simple Explanation

1. **It runs at build time only.** [Build time is when you deploy, before any visitor arrives.] `getStaticProps` fetches data once during the build and bakes the result into static HTML — this is how the Pages Router does SSG.

2. **It runs on the server, never in the browser.** Code inside `getStaticProps` is stripped from the browser bundle, so it is safe to use secrets like API keys or database connections there.

3. **It passes data to the page via `props`.** [Props are inputs handed to a component, like arguments to a function.] Whatever you return under `props` becomes available to your page component.

4. **It can enable ISR with `revalidate`.** Returning `revalidate: 60` tells Next.js to regenerate the page at most every 60 seconds — the Pages Router's version of ISR.

5. **Use it for content that is the same for everyone and changes rarely.** Blog lists, docs, and marketing pages are ideal; per-user data is not.

---

## ⚛️ React Way vs Next.js Way

Here the comparison is the **App Router way** (modern) vs the **Pages Router `getStaticProps`** (older).

| Dimension | App Router (modern) | Pages Router `getStaticProps` |
|-----------|---------------------|-------------------------------|
| Where you fetch | Inside async server component | In a separate exported function |
| Data delivery | Used directly in component | Returned as `props` |
| SSG trigger | `cache: "force-cache"` | Presence of `getStaticProps` |
| ISR trigger | `next: { revalidate: N }` | `return { revalidate: N }` |
| Boilerplate | Minimal | More (separate function + props) |

```jsx
// ❌ "OLD" WAY — Pages Router (older approach)
// File: pages/blog/index.js
// Data is fetched in a special function and passed in as props.
export async function getStaticProps() {              // runs at build time on the server
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  const posts = await res.json();                     // fetched once at build
  return {
    props: { posts },                                 // hand data to the page as props
    revalidate: 60,                                   // optional: ISR every 60 seconds
  };
}

export default function Blog({ posts }) {              // receives posts via props
  return <ul>{posts.map((p) => <li key={p.id}>{p.title}</li>)}</ul>;
}
```

```jsx
// ✅ "NEW" WAY — App Router (recommended approach)
// File: app/blog/page.js
// Fetch directly in the async server component — no separate function, no props plumbing.
export default async function Blog() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts", {
    next: { revalidate: 60 },                          // ISR, set right on the fetch
  });
  const posts = await res.json();                      // data used directly
  return <ul>{posts.map((p) => <li key={p.id}>{p.title}</li>)}</ul>;
}
```

**Why the App Router wins here:** `getStaticProps` requires a separate exported function and manual `props` plumbing between it and your component. The App Router lets you fetch inline in the component that uses the data, with the caching/ISR setting attached right to the fetch. It is less code and keeps data next to where it is rendered. That said, `getStaticProps` is still essential knowledge for legacy projects and interviews.

---

## 💻 Running Code Example

A complete Pages Router blog list page with build-time data and ISR.

```jsx
// File: pages/blog/index.js   (Pages Router)
// 1) getStaticProps runs at BUILD time, on the server only.
export async function getStaticProps() {
  // Fetch the list of posts from a public API.
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  const posts = await res.json();                      // array of posts

  // Return the data as props, and enable ISR every 5 minutes.
  return {
    props: {
      posts: posts.slice(0, 10),                       // only the first 10 posts
    },
    revalidate: 300,                                   // regenerate at most every 300s
  };
}

// 2) The page receives "posts" as a prop and renders it.
export default function Blog({ posts }) {
  return (
    <main>
      <h1>📝 Blog (built at deploy, refreshed every 5 min)</h1>
      <ul>
        {posts.map((post) => (                          // render each post title
          <li key={post.id}>{post.title}</li>
        ))}
      </ul>
    </main>
  );
}
```

### 🖥️ What You Will See

When you build the project, the terminal marks `/blog` as statically generated (often with an "ISR" indicator showing the revalidate interval). Visiting `/blog` instantly displays a list of 10 post titles, already present in the HTML source. The same content is served to every visitor. After 5 minutes, the next visit quietly triggers a background regeneration with any updated data.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant Build as Build Time
    participant API as Data Source
    participant Host as Static Host
    participant U as User

    Build->>API: getStaticProps() fetches data
    API-->>Build: Data
    Build->>Build: Render page with props -> HTML
    Build->>Host: Store static HTML
    U->>Host: Request /blog
    Host-->>U: Pre-built HTML instantly
    Note over Host: After revalidate window, regenerate in background
```

**Reading this diagram:** At build time (top), `getStaticProps` fetches the data and Next.js renders the page into static HTML stored on the host. When a user requests `/blog`, the host returns the pre-built HTML immediately — no per-request fetching. The bottom note shows ISR: once the `revalidate` window passes, the page regenerates in the background so future visitors get fresher data. The arrows separate the one-time build work from the instant per-request serving.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Using `getStaticProps` inside the `app/` directory.
✅ **Fix:** In the App Router, fetch in an async server component instead.
💡 **Why:** `getStaticProps` is a Pages Router API and is ignored in `app/`, leaving your data undefined.

❌ **Mistake:** Trying to access request-specific data (cookies, headers) in `getStaticProps`.
✅ **Fix:** Use `getServerSideProps` for per-request data, since `getStaticProps` runs at build with no request.
💡 **Why:** At build time there is no incoming request, so request data simply does not exist there.

❌ **Mistake:** Forgetting `revalidate` and wondering why content never updates.
✅ **Fix:** Add `revalidate: N` to enable ISR, or redeploy to rebuild.
💡 **Why:** Without `revalidate`, the page is built once and stays frozen until the next deployment.

---

## 🎯 Interview Questions & Answers

**Q1: What is `getStaticProps` and when does it run?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Zoho)*
✅ Answer: `getStaticProps` is a Pages Router function that runs at build time on the server to fetch data and pass it to a page as props, enabling Static Site Generation. Its code never ships to the browser, so it can safely use secrets. By returning a `revalidate` value, it can also enable Incremental Static Regeneration, refreshing the page on a schedule. It is ideal for content that is identical for all users and changes infrequently.
💡 Bonus point to mention: In the App Router this pattern is replaced by fetching directly in server components with cache options, but `getStaticProps` remains important for legacy Pages Router apps.

**Q2: How does `getStaticProps` differ from fetching in a server component internally?**
🏢 *Asked at: Vercel*
✅ Answer: `getStaticProps` is a build-time function whose return value Next.js injects into the page component as props, with a clear separation between fetching and rendering. Server-component fetching colocates the `fetch` inside the component itself and relies on the extended `fetch` cache to decide static, ISR, or dynamic behavior. Functionally both can produce static pages, but the server-component model removes the props indirection and unifies the caching API. The mechanisms differ even when the output (a static page) is similar.
💡 Bonus point to mention: Server-component fetch is automatically deduplicated and cacheable per-tag, whereas `getStaticProps` runs once per build per page with no built-in deduplication across pages.

**Q3: `getStaticProps` vs `getServerSideProps` — when do you choose each?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: Choose `getStaticProps` when the data is the same for everyone and can be generated at build time, giving the fastest, most cacheable pages. Choose `getServerSideProps` when the data must be fresh on every request or depends on the request itself (cookies, query, user), since it runs per request on the server. The deciding factor is whether content can be pre-built (static) or must be computed per request (dynamic). `getStaticProps` with `revalidate` covers the in-between "mostly static" case.
💡 Bonus point to mention: Overusing `getServerSideProps` hurts performance and scalability, so a senior answer favors `getStaticProps`+ISR unless per-request freshness is truly required.

**Q4: How would you use `getStaticProps` with ISR for a content site that publishes several times a day?**
🏢 *Asked at: Shopify, Stripe (senior)*
✅ Answer: I would fetch the content in `getStaticProps` and return a `revalidate` interval aligned to publishing frequency — perhaps a few minutes — so pages stay fast and SEO-friendly while picking up new content shortly after publication. For immediate updates I would add on-demand revalidation triggered by the CMS on publish, invalidating the specific paths. This keeps the bulk of traffic served from static cache while ensuring new articles appear promptly.
💡 Bonus point to mention: In the Pages Router, on-demand revalidation uses `res.revalidate(path)` in an API route, which the CMS webhook calls — the equivalent of the App Router's `revalidatePath`.

**Q5: What are the limitations of `getStaticProps` and how have they shaped Next.js's evolution?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: `getStaticProps` cannot access per-request context, forces a separation between data fetching and the component, and operates only at the page level, which limits composition and can cause data duplication across pages. Large sites also face long build times since each page's data is fetched at build. These limitations motivated the App Router's React Server Components model, where any server component can fetch its own data with unified caching, deduplication, and streaming. Understanding `getStaticProps`'s constraints explains *why* the newer model exists.
💡 Bonus point to mention: The page-level granularity of `getStaticProps` is the key limitation server components solve — fetching can now happen at any node in the tree, enabling partial rendering and streaming.

---

## 🔗 Navigation

⬅️ Previous: [01 — Fetch in Server Components](./01-fetch-in-server-components.md)
➡️ Next: [03 — getServerSideProps](./03-getServerSideProps.md)
🏠 Module Home: [03 — Data Fetching](./README.md)
