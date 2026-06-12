# getStaticPaths (Pages Router)

## 🤔 What is this? (Plain English First)

`getStaticPaths` is like giving the **caterer the full guest list** the night before. The caterer (`getStaticProps`) prepares a plate for each guest — but first it needs the *list of guests*. `getStaticPaths` is that list: it tells Next.js exactly which dynamic pages to pre-build.

> ⚠️ Note: `getStaticPaths` is a **Pages Router** function, used together with `getStaticProps` for dynamic routes. The App Router equivalent is `generateStaticParams` (covered in Module 02). Know both for interviews.

---

## 🧠 The Simple Explanation

1. **Dynamic routes need a list of values to pre-build.** A page like `pages/blog/[id].js` could be `/blog/1`, `/blog/2`, ... thousands. To statically generate them, Next.js must know *which* IDs exist.

2. **`getStaticPaths` returns that list of values.** It runs at build time and returns an array of `params` objects — one per page to build.

3. **`getStaticProps` then runs for each path.** For every entry `getStaticPaths` returns, Next.js calls `getStaticProps` with that path's params to fetch its specific data and build its page.

4. **`fallback` controls what happens for un-listed paths.** [Fallback decides how to handle a URL that was not pre-built.] `false` → 404 for any unlisted path. `true`/`'blocking'` → generate it on first request (like on-demand SSG).

5. **It is the duo behind static dynamic pages.** `getStaticPaths` (which pages) + `getStaticProps` (data for each) = pre-built dynamic routes in the Pages Router.

---

## ⚛️ React Way vs Next.js Way

App Router `generateStaticParams` (modern) vs Pages Router `getStaticPaths` (older):

| Dimension | App Router `generateStaticParams` | Pages Router `getStaticPaths` |
|-----------|-----------------------------------|-------------------------------|
| Returns | Array of param objects | `{ paths: [...], fallback }` |
| Paired with | Fetch inside the component | `getStaticProps` |
| Fallback control | `dynamicParams` export | `fallback: false/true/'blocking'` |
| Location | Same file as the page component | Same file as the page component |
| Style | Direct array of params | Wrapped `paths` + `params` shape |

```jsx
// ❌ "OLD" WAY — Pages Router (older approach)
// File: pages/blog/[id].js
// getStaticPaths lists which ids to build; getStaticProps fetches each one.
export async function getStaticPaths() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  const posts = await res.json();
  return {
    paths: posts.slice(0, 5).map((p) => ({            // build pages for 5 posts
      params: { id: String(p.id) },                   // params must be strings
    })),
    fallback: false,                                   // any other id -> 404
  };
}

export async function getStaticProps({ params }) {     // runs per listed path
  const res = await fetch(
    `https://jsonplaceholder.typicode.com/posts/${params.id}`
  );
  const post = await res.json();
  return { props: { post } };
}

export default function Post({ post }) {               // receives post via props
  return <h1>{post.title}</h1>;
}
```

```jsx
// ✅ "NEW" WAY — App Router (recommended approach)
// File: app/blog/[id]/page.js
// generateStaticParams returns the list; the component fetches its own data.
export async function generateStaticParams() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  const posts = await res.json();
  return posts.slice(0, 5).map((p) => ({ id: String(p.id) })); // direct array
}

export default async function Post({ params }) {
  const res = await fetch(
    `https://jsonplaceholder.typicode.com/posts/${params.id}`
  );
  const post = await res.json();                       // fetched right here
  return <h1>{post.title}</h1>;
}
```

**Why the App Router wins here:** The Pages Router splits the job across `getStaticPaths` (returning a wrapped `{ paths, fallback }` shape) and `getStaticProps` (returning `props`). The App Router uses a simpler `generateStaticParams` returning a plain array of params, and the component fetches its own data inline. Fewer moving parts and less data plumbing — though `getStaticPaths` remains vital for understanding and maintaining Pages Router apps.

---

## 💻 Running Code Example

A complete Pages Router dynamic blog post page using both functions, with `fallback: 'blocking'`.

```jsx
// File: pages/blog/[slug].js   (Pages Router)
// 1) Tell Next.js which slugs to pre-build at deploy time.
export async function getStaticPaths() {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  const posts = await res.json();

  return {
    // Pre-build pages only for the first 3 posts (by id used as slug here).
    paths: posts.slice(0, 3).map((post) => ({
      params: { slug: String(post.id) },              // e.g. /blog/1, /blog/2, /blog/3
    })),
    // 'blocking': un-listed slugs are generated on first request, then cached.
    fallback: "blocking",
  };
}

// 2) Fetch the data for each individual post page.
export async function getStaticProps({ params }) {
  const res = await fetch(
    `https://jsonplaceholder.typicode.com/posts/${params.slug}`
  );

  // If the post does not exist, return a 404 instead of a broken page.
  if (!res.ok) {
    return { notFound: true };                         // shows the 404 page
  }

  const post = await res.json();
  return {
    props: { post },                                   // pass the post to the component
    revalidate: 600,                                   // ISR: refresh every 10 minutes
  };
}

// 3) Render the post.
export default function BlogPost({ post }) {
  return (
    <article>
      <h1>{post.title}</h1>                             {/* post title */}
      <p>{post.body}</p>                                 {/* post body */}
    </article>
  );
}
```

### 🖥️ What You Will See

- During `npm run build`, the terminal shows `/blog/1`, `/blog/2`, `/blog/3` pre-generated.
- Visiting `/blog/2` loads instantly from the pre-built page with the post's title and body.
- Visiting `/blog/50` (not pre-built) — because `fallback: "blocking"` — is generated on the server during that first request, then cached, so subsequent visits are instant. If you request a non-existent id, the `notFound` branch shows the 404 page.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Build starts"] --> B["getStaticPaths() returns list of slugs"]
    B --> C{"For each slug"}
    C --> D["getStaticProps(slug) fetches that post's data"]
    D --> E["Render and store static HTML for that slug"]
    E --> F["All listed pages pre-built"]
    G["Request for un-listed slug"] --> H{"fallback?"}
    H -->|false| I["Show 404"]
    H -->|blocking/true| J["Generate on first request, then cache"]
```

**Reading this diagram:** At build start, `getStaticPaths` returns the list of slugs to build. For each slug, `getStaticProps` fetches that post's data and Next.js renders and stores its static HTML — repeating until all listed pages exist. The lower branch handles a request for a slug that was *not* in the list: if `fallback` is `false`, Next.js shows a 404; if `fallback` is `blocking` or `true`, it generates the page on first request and caches it for next time. The two halves show build-time generation versus runtime fallback.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Returning numeric IDs in `params` instead of strings.
✅ **Fix:** Convert with `String(id)` — route params are always strings.
💡 **Why:** Next.js expects string params, and a number can cause the path to not match correctly.

❌ **Mistake:** Using `fallback: false` for a large or growing dataset and getting 404s for new items.
✅ **Fix:** Use `fallback: 'blocking'` (or `true`) so new paths generate on demand.
💡 **Why:** `false` only serves pre-listed paths, so anything added after build returns 404 until a rebuild.

❌ **Mistake:** Forgetting to handle non-existent items, showing a broken page.
✅ **Fix:** Return `{ notFound: true }` from `getStaticProps` when the item does not exist.
💡 **Why:** Dynamic routes can be hit with invalid IDs, and without a 404 the page renders with missing data and errors.

---

## 🎯 Interview Questions & Answers

**Q1: What is `getStaticPaths` and why is it needed?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Zoho)*
✅ Answer: `getStaticPaths` is a Pages Router function that tells Next.js which dynamic route values to pre-render at build time. For a route like `/blog/[id]`, Next.js cannot know all the IDs on its own, so `getStaticPaths` returns the list of params, and `getStaticProps` then fetches data for each to build the pages. It is required whenever you want to statically generate a dynamic route. It also configures fallback behavior for paths not in the list.
💡 Bonus point to mention: In the App Router this is replaced by `generateStaticParams`, which returns a simpler array of params and pairs with in-component fetching.

**Q2: What do the different `fallback` values do internally?**
🏢 *Asked at: Vercel*
✅ Answer: `fallback: false` means only the paths returned by `getStaticPaths` exist; any other path returns a 404 immediately. `fallback: true` serves a temporary fallback page while generating the requested page in the background, then swaps it in and caches it. `fallback: 'blocking'` waits on the server to generate the page on first request and serves the finished HTML with no intermediate state. The choice trades off build coverage against on-demand generation behavior.
💡 Bonus point to mention: `'blocking'` is usually preferred over `true` because it avoids showing a partial fallback UI and is better for SEO, since crawlers receive complete HTML.

**Q3: When would you pre-build all paths versus use fallback generation?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: Pre-build all paths when the set is small and known, so every page is ready and fast at deploy. Use fallback generation when the dataset is large, frequently growing, or has a long tail of rarely-visited pages, so you build only popular pages at deploy and generate the rest on demand. This keeps build times reasonable while still serving any valid path. The decision balances build time and coverage against first-hit latency for un-built pages.
💡 Bonus point to mention: A common pattern is pre-building the top N popular items and using `fallback: 'blocking'` plus ISR for the remainder, giving fast builds and full coverage.

**Q4: How would you statically generate a large product catalog that changes daily using `getStaticPaths`?**
🏢 *Asked at: Shopify, Zepto (senior)*
✅ Answer: I would return only the most-visited or recently-updated products from `getStaticPaths` to keep build times bounded, set `fallback: 'blocking'` so any other product generates on first request, and add a `revalidate` interval in `getStaticProps` for ISR so prices and stock stay reasonably fresh. For immediate updates I would trigger on-demand revalidation from the catalog system when a product changes. This combination handles scale, freshness, and full coverage.
💡 Bonus point to mention: Pairing fallback generation with on-demand revalidation means newly added products are both reachable immediately and updated precisely when they change, without daily full rebuilds.

**Q5: What are the limitations of `getStaticPaths`, and how does `generateStaticParams` improve on it?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: `getStaticPaths` is page-level, tightly coupled to `getStaticProps`, and uses a verbose `{ paths, fallback }` shape, which adds boilerplate and limits composition. It also cannot leverage the component-level data fetching and streaming model. `generateStaticParams` in the App Router returns a plain array of params, integrates with in-component fetching and the unified `fetch` cache, and inherits server-component benefits like deduplication and partial rendering. The newer API is simpler and composes better while serving the same purpose.
💡 Bonus point to mention: Because App Router fetching is per-component, you can statically generate nested dynamic segments more naturally than the single-function Pages Router model allowed.

---

## 🔗 Navigation

⬅️ Previous: [03 — getServerSideProps](./03-getServerSideProps.md)
➡️ Next: [05 — Client-Side Fetching](./05-client-side-fetching.md)
🏠 Module Home: [03 — Data Fetching](./README.md)
