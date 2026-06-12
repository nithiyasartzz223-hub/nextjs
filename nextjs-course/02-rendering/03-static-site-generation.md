# Static Site Generation (SSG)

## 🤔 What is this? (Plain English First)

SSG is like a **bakery that bakes all its bread at 5 AM** before opening. When customers arrive, the loaves are already on the shelf — they just grab one and go. Nothing is baked while you wait. The pages of your site are "baked" once when you deploy, then handed out instantly to everyone.

---

## 🧠 The Simple Explanation

1. **SSG builds pages once, at build time.** [Build time is the moment you deploy your site — before any real visitor arrives.] Next.js runs your code, fetches the data, and produces finished HTML files. Those files are then served to every visitor.

2. **Every visitor gets the same pre-built file.** Because the work was already done, there is no per-request rendering — the server (or a CDN) just hands over the ready file. [A CDN is a network of servers around the world that delivers files from the location nearest the user, making delivery very fast.]

3. **This is the fastest option.** Serving a pre-built file is near-instant and cheap, and it scales effortlessly because there is no computation per request.

4. **The trade-off is freshness.** The content reflects the data as of the last build. If the data changes afterward, the page stays stale until you rebuild (or use ISR, covered next).

5. **SSG is for content that rarely changes.** Marketing pages, documentation, blog posts, and landing pages are ideal — they look the same for everyone and do not need per-request updates.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js SSG |
|-----------|-------------|-------------|
| When HTML is built | In browser, per visit | Once, at build time |
| Speed | Slower first paint | Near-instant (pre-built) |
| SEO | Weak | Strong (full HTML) |
| Server cost per request | N/A (client builds) | Minimal (serve a file) |
| Best for | Private/interactive apps | Blogs, docs, marketing |

```jsx
// ❌ REACT WAY
// File: src/BlogList.jsx
// Posts are fetched in the browser every visit; nothing is pre-built.
import { useEffect, useState } from "react";

export default function BlogList() {
  const [posts, setPosts] = useState([]);
  useEffect(() => {
    fetch("https://jsonplaceholder.typicode.com/posts")
      .then((r) => r.json())
      .then(setPosts);                              // arrives after first paint
  }, []);
  return <ul>{posts.map((p) => <li key={p.id}>{p.title}</li>)}</ul>;
}
```

```jsx
// ✅ NEXT.JS WAY (SSG)
// File: app/blog/page.js
// Fetched ONCE at build time and reused for everyone — fast and SEO-friendly.
export default async function BlogList() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts", {
    cache: "force-cache",                           // SSG: build once, reuse forever
  });
  const posts = await res.json();                   // data captured at build time
  return <ul>{posts.map((p) => <li key={p.id}>{p.title}</li>)}</ul>;
}
```

**Why Next.js wins here:** The React version re-fetches the post list in every visitor's browser, paying a network round-trip and a loading state each time, with poor SEO. The Next.js SSG version fetches the list once at build and bakes it into a static HTML file, so every visitor — and every search engine — gets the complete content instantly with zero per-request work.

---

## 💻 Running Code Example

For a blog, we want both the list page and each individual post pre-built. `generateStaticParams` tells Next.js which dynamic pages to build.

```jsx
// File: app/blog/[id]/page.js
// SSG for dynamic routes: build one HTML page per post at deploy time.

// 1) Tell Next.js WHICH ids to pre-build by returning them at build time.
export async function generateStaticParams() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  const posts = await res.json();                   // all posts
  // Return an array of { id } objects — one page is built per entry.
  return posts.slice(0, 10).map((post) => ({
    id: String(post.id),                            // params are always strings
  }));
}

// 2) Build each post page using its id.
export default async function PostPage({ params }) {
  const res = await fetch(                           // fetched at build time per id
    `https://jsonplaceholder.typicode.com/posts/${params.id}`,
    { cache: "force-cache" }                        // SSG behavior
  );
  const post = await res.json();                    // the specific post
  return (
    <article>
      <h1>{post.title}</h1>                          {/* the post title */}
      <p>{post.body}</p>                              {/* the post body */}
    </article>
  );
}
```

### 🖥️ What You Will See

When you run `npm run build`, the terminal prints a list of pages and marks the blog post routes as statically generated, showing entries like `/blog/1`, `/blog/2`, up to `/blog/10`. Visiting any of those URLs serves an instantly-loaded page with the post's title and body already in the HTML. Because they are pre-built files, they load extremely fast and require no server computation per visit.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant Dev as Build (deploy time)
    participant API as Data Source
    participant CDN as CDN / Static Host
    participant U as User Browser

    Dev->>API: Fetch all data
    API-->>Dev: Data
    Dev->>Dev: Render every page to HTML files
    Dev->>CDN: Upload pre-built HTML
    Note over CDN,U: Later, when users visit...
    U->>CDN: Request /blog/1
    CDN-->>U: Pre-built HTML instantly
```

**Reading this diagram:** The top half happens once, at build/deploy time: Next.js fetches all the data, renders every page into static HTML files, and uploads them to a CDN or static host. The bottom half is what happens for *every* user afterward — they request a page and the CDN returns the already-built HTML immediately, with no data fetching or rendering at request time. The clear separation between "build time" (top) and "request time" (bottom) is the essence of SSG.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Using SSG for data that changes frequently and wondering why it is stale.
✅ **Fix:** Use ISR (revalidate) or SSR for data that updates after the build.
💡 **Why:** SSG freezes the data at build time, so post-build changes never appear until you rebuild.

❌ **Mistake:** Forgetting `generateStaticParams` for a dynamic route you want statically built.
✅ **Fix:** Export `generateStaticParams` returning the list of params to pre-render.
💡 **Why:** Without it, Next.js does not know which dynamic pages exist, so they are not pre-built at deploy time.

❌ **Mistake:** Trying to read per-user data (like cookies) in an SSG page.
✅ **Fix:** Use SSR or client-side fetching for anything user-specific.
💡 **Why:** SSG builds one shared file for everyone, so it cannot vary by user without breaking the static model.

---

## 🎯 Interview Questions & Answers

**Q1: What is Static Site Generation and when is it ideal?**
🏢 *Asked at: commonly asked in mid frontend interviews (Zoho, Freshworks)*
✅ Answer: Static Site Generation pre-renders pages into HTML at build time, so the same finished files are served to every visitor without per-request rendering. It is ideal for content that is the same for all users and changes infrequently — marketing pages, documentation, and blog articles — because it delivers the fastest possible load, excellent SEO, and minimal server cost. The trade-off is that content only updates when you rebuild the site.
💡 Bonus point to mention: SSG pages can be served entirely from a CDN, which is why they scale almost infinitely with near-zero per-request compute.

**Q2: How does Next.js statically generate dynamic routes like blog posts?**
🏢 *Asked at: Vercel*
✅ Answer: For dynamic routes, you export an async `generateStaticParams` function that returns the list of parameter values to pre-render — for example all post IDs fetched from an API at build time. Next.js then builds one static HTML page per returned value, fetching that page's specific data during the build. At request time, those pages are served as static files. This combines dynamic routing with static performance.
💡 Bonus point to mention: You can pre-render only a subset (e.g., popular posts) and let the rest generate on first request with fallback behavior, balancing build time against coverage.

**Q3: SSG vs SSR — how do you decide between them?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Choose SSG when content is identical for all users and does not need to be fresh per request, because it is faster and cheaper. Choose SSR when content must reflect the latest data on every request or varies per user, because SSG cannot represent per-request variation. The core question is freshness and personalization: static-and-shared points to SSG, fresh-or-personalized points to SSR. Many sites use SSG for public pages and SSR for authenticated areas.
💡 Bonus point to mention: ISR is the middle ground when content is mostly static but needs periodic refresh, often making the SSG-vs-SSR choice a three-way decision.

**Q4: Your blog has 50,000 posts. How would you handle SSG without an unacceptably long build?**
🏢 *Asked at: Shopify, Stripe (senior)*
✅ Answer: I would avoid pre-building all 50,000 pages at deploy. Instead I would statically generate the most-visited posts via `generateStaticParams` and enable on-demand generation for the rest, so less-popular posts build on their first request and are then cached (ISR-style). I would also set a revalidation interval so content stays reasonably fresh. This keeps build times manageable while still delivering static performance for the long tail.
💡 Bonus point to mention: On-demand revalidation triggered by a CMS webhook lets newly published posts appear immediately without rebuilding the whole site, which is the production-grade pattern for large content sites.

**Q5: What are the limitations of SSG and how do you mitigate them?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: SSG's main limitations are staleness (content frozen at build), long build times for large sites, and inability to serve per-user or per-request content. Mitigations include ISR for controlled freshness, partial/on-demand static generation for large sites, and combining a static shell with client-side or SSR fragments for personalized portions. The strategy is to keep the bulk static for speed while isolating the dynamic parts so they do not force the whole page out of the static model.
💡 Bonus point to mention: A subtle limitation is build-time data availability — if the data source is slow or rate-limited, large `generateStaticParams` fetches can themselves bottleneck the build, so batching and caching at build time matters.

---

## 🔗 Navigation

⬅️ Previous: [02 — Server-Side Rendering](./02-server-side-rendering.md)
➡️ Next: [04 — Incremental Static Regeneration](./04-incremental-static-regeneration.md)
🏠 Module Home: [02 — Rendering](./README.md)
