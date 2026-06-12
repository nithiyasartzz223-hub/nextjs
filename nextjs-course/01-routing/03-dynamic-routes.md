# Dynamic Routes

## 🤔 What is this? (Plain English First)

Imagine a hotel with thousands of identical rooms. You do not build a separate door design for every room — you build **one room template** and just change the **number on the door**. Dynamic routes are that template: one file handles `/product/1`, `/product/2`, and `/product/999`, with only the number (or name) changing.

---

## 🧠 The Simple Explanation

1. **Some URLs have a variable part.** A blog has `/blog/why-i-love-next`, `/blog/css-tips`, and thousands more. A store has `/product/1`, `/product/2`. You cannot create a folder for every possible value — there could be millions.

2. **Square brackets mean "this part is a variable."** In Next.js, naming a folder `[id]` or `[slug]` tells it "anything can go here, capture it as a value." [A slug is the human-readable part of a URL, like `why-i-love-next` — usually a title turned into a URL-safe string.]

3. **You read the value from `params`.** Inside the page component, Next.js gives you a `params` object containing the captured value. For a folder named `[id]`, you read `params.id`.

4. **One file, infinite pages.** The file `app/product/[id]/page.js` handles every product URL. The `[id]` value changes per request, but the same component renders each one.

5. **You use the value to fetch the right data.** Typically you take `params.id` and fetch that specific product or post from an API or database, then display it.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React (React Router) | Next.js (App Router) |
|-----------|----------------------|----------------------|
| Declaring a variable segment | `<Route path="/product/:id" />` | Folder named `[id]` |
| Reading the value | `useParams()` hook | `params` prop on the page |
| Where it runs | In the browser | On the server (by default) |
| Pre-rendering all values | Not built in | `generateStaticParams` |
| SEO for each value | Weak (client-rendered) | Strong (server/static HTML) |

```jsx
// ❌ REACT WAY
// File: src/ProductPage.jsx
// You declare ":id" in the route and read it with a hook in the browser.
import { useParams } from "react-router-dom"; // hook to read URL variables

export default function ProductPage() {
  const { id } = useParams();        // grab the :id value from the URL
  // Data must then be fetched in the browser with useEffect (not shown).
  return <h1>Product #{id}</h1>;      // display the id
}
// In App.jsx you would also write: <Route path="/product/:id" element={<ProductPage />} />
```

```jsx
// ✅ NEXT.JS WAY
// File: app/product/[id]/page.js
// The folder name [id] declares the variable; params gives you the value.
export default async function ProductPage({ params }) {
  const { id } = params;             // read the captured id from the URL
  const res = await fetch(           // fetch THIS product on the server
    `https://jsonplaceholder.typicode.com/todos/${id}`
  );
  const product = await res.json();  // parse the response
  return (
    <main>
      <h1>Product #{id}</h1>         {/* show the id from the URL */}
      <p>{product.title}</p>          {/* show fetched data for this product */}
    </main>
  );
}
```

**Why Next.js wins here:** In React you declare the variable route in one file and read it with a hook in another, then fetch data in the browser — meaning search engines may see an empty page. In Next.js, the folder name declares the variable, `params` hands you the value directly, and the data is fetched on the server so the finished HTML (with the real product title) is sent to the browser. That is both simpler and far better for SEO.

---

## 💻 Running Code Example

Let's build a real blog with dynamic post pages.

```jsx
// File: app/blog/[slug]/page.js
// The [slug] folder captures the post's URL-friendly name, e.g. /blog/hello-world.
export default async function BlogPost({ params }) {
  const { slug } = params;                    // e.g. "hello-world"
  // We fetch a post by id here for demo; real apps map slug -> post.
  const res = await fetch(                     // runs on the server
    "https://jsonplaceholder.typicode.com/posts/1"
  );
  const post = await res.json();               // parse the post data
  return (
    <article>
      <p>URL slug: <strong>{slug}</strong></p> {/* show the captured slug */}
      <h1>{post.title}</h1>                     {/* the post title from the API */}
      <p>{post.body}</p>                         {/* the post body from the API */}
    </article>
  );
}
```

```jsx
// File: app/blog/page.js
// A list page that links to several dynamic post URLs.
import Link from "next/link"; // Next.js component for fast client-side navigation

export default function BlogList() {
  const slugs = ["hello-world", "why-nextjs", "css-tips"]; // sample post slugs
  return (
    <main>
      <h1>Blog</h1>
      <ul>
        {slugs.map((slug) => (                  // create one link per slug
          <li key={slug}>
            <Link href={`/blog/${slug}`}>{slug}</Link> {/* go to /blog/<slug> */}
          </li>
        ))}
      </ul>
    </main>
  );
}
```

### 🖥️ What You Will See

- Visiting `/blog` shows a list of three links: `hello-world`, `why-nextjs`, `css-tips`.
- Clicking `hello-world` navigates to `/blog/hello-world`, which displays "URL slug: hello-world" followed by a real post title and body fetched from the API.
- Changing the URL manually to `/blog/anything-you-type` still works — the same `[slug]` file handles it and shows whatever slug you typed.

---

## 🔄 Flow Diagram

```mermaid
flowchart LR
    A["User visits /product/42"] --> B["Next.js matches app/product/[id]/page.js"]
    B --> C["params.id = '42'"]
    C --> D["Server fetches product 42 from API"]
    D --> E["Component renders with that data"]
    E --> F["HTML for product 42 sent to browser"]
```

**Reading this diagram:** When a user visits `/product/42`, Next.js matches it to the dynamic file `app/product/[id]/page.js` because the `[id]` segment accepts any value. It sets `params.id` to the string `"42"`, which the component uses to fetch product 42 from the API on the server. The component renders with that specific data, and the finished HTML for product 42 is sent to the browser. The same file would handle `/product/999` identically, only with a different `params.id`.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Treating `params.id` as a number when it is always a string.
✅ **Fix:** Convert it explicitly with `Number(params.id)` when you need a number.
💡 **Why:** URL segments are always strings, so math or strict equality with a number can silently fail.

❌ **Mistake:** Naming the folder `id` instead of `[id]`.
✅ **Fix:** Wrap the segment name in square brackets to make it dynamic.
💡 **Why:** Without brackets, Next.js treats `id` as a literal route (`/product/id`), not a variable.

❌ **Mistake:** Forgetting that a typo in the URL still hits the dynamic route with a bad value.
✅ **Fix:** Validate the value and call `notFound()` when no matching data exists.
💡 **Why:** Dynamic routes match *any* value, so invalid IDs reach your code and must be handled to avoid broken pages.

---

## 🎯 Interview Questions & Answers

**Q1: What are dynamic routes in Next.js and how do you create one?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Zoho)*
✅ Answer: Dynamic routes let one file handle many URLs that share a pattern but differ in a variable segment, such as `/product/1` and `/product/2`. You create one by naming a folder with square brackets, like `app/product/[id]/page.js`. Next.js then matches any value in that position and passes it to the page through the `params` object, so `params.id` holds the actual value from the URL. This avoids creating a separate file per item.
💡 Bonus point to mention: The bracket name becomes the key on `params`, so `[slug]` gives `params.slug` — the naming directly maps to how you read the value.

**Q2: How does Next.js extract the dynamic value and make it available to the page?**
🏢 *Asked at: Vercel*
✅ Answer: When a request matches a dynamic segment, Next.js parses the URL, captures the value at the bracketed position, and provides it on the `params` object passed as a prop to the server component. The key name matches the folder name, so `[id]` yields `params.id`. Because this happens on the server before rendering, you can use the value immediately to fetch the corresponding data and render finished HTML.
💡 Bonus point to mention: Values are always strings, and for statically generated dynamic routes Next.js calls `generateStaticParams` at build time to know which values to pre-render.

**Q3: When would you use a single dynamic route versus many static routes?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Use a dynamic route when the set of values is large, open-ended, or data-driven — like blog posts or products pulled from a database — because hand-creating thousands of files is impractical. Use static routes for a small, fixed set of distinct pages such as `/about` and `/contact`, where each page has unique content and structure. The deciding factor is whether pages share a template and differ only by data (dynamic) or are genuinely distinct (static).
💡 Bonus point to mention: You can combine both — a static `/blog` index page plus a dynamic `/blog/[slug]` for individual posts is a very common and clean pattern.

**Q4: How would you statically generate thousands of dynamic product pages at build time?**
🏢 *Asked at: Shopify, Zepto (senior)*
✅ Answer: In the App Router I would export an async `generateStaticParams` function from the dynamic route file, returning the list of all IDs or slugs to pre-render — typically by fetching them from the database or API at build time. Next.js then builds an HTML page for each returned value, giving fast, SEO-friendly static pages. For very large or frequently-changing catalogs, I would combine this with Incremental Static Regeneration so new or updated products generate on demand rather than rebuilding everything.
💡 Bonus point to mention: For huge catalogs, pre-rendering only the most popular products and letting the rest generate on first request (fallback/ISR) balances build time against coverage.

**Q5: What are the risks of dynamic routes and how do you make them production-safe?**
🏢 *Asked at: Google, Stripe (staff frontend)*
✅ Answer: The main risk is that dynamic segments match *any* value, so invalid, malicious, or non-existent IDs reach your code and can cause errors or expose data. Production-safe handling means validating the param, returning `notFound()` for unmatched data, sanitizing values before using them in queries to prevent injection, and adding error boundaries via `error.js`. You should also consider caching and rate-limiting since a dynamic route can be hit with unlimited unique values.
💡 Bonus point to mention: Unbounded unique URLs can be abused to bypass caches and overload origins, so combining validation with caching and revalidation strategy is both a correctness and a security concern.

---

## 🔗 Navigation

⬅️ Previous: [02 — Pages Router vs App Router](./02-pages-vs-app-router.md)
➡️ Next: [04 — Nested Routes](./04-nested-routes.md)
🏠 Module Home: [01 — Routing](./README.md)
