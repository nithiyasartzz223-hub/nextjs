# Catch-All Routes

## 🤔 What is this? (Plain English First)

Imagine a **post office sorting bin** labeled "Everything else." Most letters go to specific labeled slots, but this one bin catches *any* address that doesn't fit elsewhere — no matter how long. Catch-all routes are that bin: one file that handles `/docs/a`, `/docs/a/b`, and `/docs/a/b/c/d`, however deep the URL goes.

---

## 🧠 The Simple Explanation

1. **Sometimes you don't know how deep a URL will be.** Documentation sites have paths like `/docs/intro`, `/docs/guides/routing`, `/docs/guides/routing/dynamic`. The depth varies, so a fixed folder structure can't cover every case.

2. **`[...slug]` catches one or more segments.** Naming a folder `[...slug]` (three dots before the name) tells Next.js "capture everything from here on as an array." [An array is an ordered list of values, like `["guides", "routing"]`.]

3. **You receive an array, not a string.** For `/docs/guides/routing`, the catch-all gives `params.slug = ["guides", "routing"]`. You can read each piece or join them.

4. **`[[...slug]]` is the optional version.** Double square brackets mean the segment is *optional* — the same file also matches the base path with nothing after it (e.g. `/docs` itself, where `slug` is `undefined`).

5. **The three patterns summarized:**
   - `[slug]` → exactly one segment (`/blog/post`).
   - `[...slug]` → one or more segments (`/docs/a`, `/docs/a/b`), but **not** the bare base.
   - `[[...slug]]` → zero or more segments (matches `/docs` AND `/docs/a/b`).

---

## ⚛️ React Way vs Next.js Way

| Dimension | React (React Router) | Next.js (App Router) |
|-----------|----------------------|----------------------|
| Match many segments | `path="/docs/*"` wildcard | Folder `[...slug]` |
| Read captured path | `useParams()["*"]` (a string) | `params.slug` (an array) |
| Optional base match | Extra route or logic | `[[...slug]]` double brackets |
| Single vs multi clarity | One wildcard syntax | Distinct `[id]`, `[...slug]`, `[[...slug]]` |
| Where it runs | Browser | Server by default |

```jsx
// ❌ REACT WAY
// File: src/App.jsx
// A wildcard "*" catches the rest of the path as a single string.
import { BrowserRouter, Routes, Route, useParams } from "react-router-dom";

function Docs() {
  const params = useParams();          // params["*"] holds the rest of the path
  const rest = params["*"];            // e.g. "guides/routing" as ONE string
  return <h1>Docs: {rest}</h1>;        // you must split it yourself if needed
}

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/docs/*" element={<Docs />} /> {/* * = catch the rest */}
      </Routes>
    </BrowserRouter>
  );
}
```

```jsx
// ✅ NEXT.JS WAY
// File: app/docs/[...slug]/page.js
// [...slug] captures every following segment as an ARRAY.
export default function Docs({ params }) {
  const segments = params.slug;        // e.g. ["guides", "routing"]
  return (
    <main>
      <h1>Docs page</h1>
      <p>Path pieces: {segments.join(" / ")}</p> {/* show each segment */}
    </main>
  );
}
```

**Why Next.js wins here:** React's wildcard gives you the remaining path as one string you must parse yourself. Next.js hands you a ready-made array of segments, so working with the individual pieces (to look up a doc, build breadcrumbs, etc.) is immediate. Plus Next.js distinguishes "one or more" (`[...slug]`) from "zero or more" (`[[...slug]]`), giving precise control that a single `*` wildcard cannot express.

---

## 💻 Running Code Example

Let's build a documentation route that handles any depth, plus the base path.

```jsx
// File: app/docs/[[...slug]]/page.js
// Double brackets = OPTIONAL catch-all. Matches /docs AND /docs/a/b/c.
export default function DocsPage({ params }) {
  // For /docs (no extra segments), params.slug is undefined.
  // For /docs/guides/routing, params.slug is ["guides", "routing"].
  const segments = params.slug ?? [];          // default to empty array if undefined

  if (segments.length === 0) {                  // we are at the bare /docs URL
    return <h1>📚 Documentation Home</h1>;     // show the docs landing page
  }

  return (
    <main>
      <h1>📄 Doc: {segments[segments.length - 1]}</h1> {/* last piece = page name */}
      <nav>
        {/* Build a simple breadcrumb from the segments */}
        <p>You are at: /docs/{segments.join("/")}</p>
      </nav>
    </main>
  );
}
```

```jsx
// File: app/docs-links/page.js
// A helper page with links to test different depths.
import Link from "next/link"; // for navigation

export default function DocsLinks() {
  const paths = ["/docs", "/docs/intro", "/docs/guides/routing"]; // varying depths
  return (
    <ul>
      {paths.map((p) => (                      // one link per test path
        <li key={p}>
          <Link href={p}>{p}</Link>            {/* navigate to that depth */}
        </li>
      ))}
    </ul>
  );
}
```

### 🖥️ What You Will See

- Visiting `/docs` shows "📚 Documentation Home" because `params.slug` is undefined (optional catch-all matched the bare path).
- Visiting `/docs/intro` shows "📄 Doc: intro" with the breadcrumb "You are at: /docs/intro".
- Visiting `/docs/guides/routing` shows "📄 Doc: routing" with "You are at: /docs/guides/routing".

The single file handles every depth, including the base `/docs`, thanks to the double-bracket optional catch-all.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Incoming URL under /docs"] --> B{How many segments after /docs?}
    B -->|Zero e.g. /docs| C["[[...slug]] matches, slug = undefined"]
    B -->|One e.g. /docs/intro| D["slug = ['intro']"]
    B -->|Many e.g. /docs/a/b| E["slug = ['a','b']"]
    C --> F["Render docs home"]
    D --> G["Render single doc"]
    E --> G
```

**Reading this diagram:** Every URL beginning with `/docs` enters the optional catch-all. The diamond checks how many path segments follow `/docs`. With zero segments (the bare `/docs`), `slug` is `undefined` and we render the docs home. With one or many segments, `slug` becomes an array of those pieces and we render the specific doc page. The key insight is that the *double-bracket* version is what allows the zero-segment branch — a single-bracket `[...slug]` would not match the bare `/docs`.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Using `[...slug]` and expecting it to match the bare base path like `/docs`.
✅ **Fix:** Use `[[...slug]]` (double brackets) when you also need to match the base.
💡 **Why:** Single-bracket catch-all requires at least one segment, so `/docs` returns a 404 unless you make it optional.

❌ **Mistake:** Treating `params.slug` as a string and calling string methods on it.
✅ **Fix:** Remember it is an array; use `params.slug.join("/")` to get a string.
💡 **Why:** Catch-all captures multiple segments, so it is always an array (or undefined for the optional base), and string methods will throw.

❌ **Mistake:** Forgetting to handle the `undefined` case in an optional catch-all.
✅ **Fix:** Default it with `params.slug ?? []` before using array methods.
💡 **Why:** On the base path the value is `undefined`, and calling `.length` or `.map` on `undefined` crashes the page.

---

## 🎯 Interview Questions & Answers

**Q1: What is a catch-all route and how do you create one in Next.js?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Zoho)*
✅ Answer: A catch-all route is a single route file that matches a variable number of URL segments, useful for paths whose depth is unknown, like documentation. You create it by naming a folder `[...slug]`, with three dots before the name, so `app/docs/[...slug]/page.js` matches `/docs/a`, `/docs/a/b`, and deeper. Next.js then provides the captured segments as an array on `params.slug`. This lets one file handle an entire branch of the URL tree.
💡 Bonus point to mention: The captured value is always an array of segments, which makes building breadcrumbs or mapping nested content straightforward.

**Q2: What is the difference between `[...slug]` and `[[...slug]]`?**
🏢 *Asked at: Vercel*
✅ Answer: `[...slug]` is a required catch-all — it matches one or more segments but not the bare base path, so `/docs/a` matches while `/docs` does not. `[[...slug]]` is an optional catch-all using double brackets — it additionally matches the base path itself, where `params.slug` is `undefined`. So the optional version is what you use when the same file must serve both `/docs` and any depth beneath it. The distinction is "at least one segment" versus "zero or more segments."
💡 Bonus point to mention: Because the optional version yields `undefined` at the base, you must guard with a default like `params.slug ?? []` to avoid runtime errors.

**Q3: When would you use a catch-all route instead of nested dynamic routes?**
🏢 *Asked at: Razorpay, Swiggy*
✅ Answer: Use a catch-all when the path depth is unknown or arbitrary and the rendering logic is uniform — documentation, file-system-like browsers, or CMS-driven pages where editors create arbitrary nesting. Use nested dynamic routes when each level has distinct, known structure and possibly its own layout, like `/shop/[category]/[product]`. The choice is between flexible, uniform handling of any depth (catch-all) and explicit, structured handling of known levels (nested dynamic).
💡 Bonus point to mention: Catch-all routes pair well with a headless CMS, where the slug array maps directly to a content lookup, decoupling URL structure from the codebase.

**Q4: How would you statically generate a CMS-driven documentation site using a catch-all route?**
🏢 *Asked at: Shopify, Stripe (senior)*
✅ Answer: I would use `app/docs/[[...slug]]/page.js` and export `generateStaticParams` to fetch every document path from the CMS at build time, returning each as a `slug` array. Next.js then pre-renders an HTML page per path for fast, SEO-friendly delivery. For frequently-updated docs, I would add Incremental Static Regeneration so new or edited pages regenerate without a full rebuild, and I would call `notFound()` for slugs that don't resolve to content.
💡 Bonus point to mention: Because the optional catch-all also covers the base `/docs`, the same file cleanly serves the landing page and every nested article, simplifying the route tree.

**Q5: What are the edge cases and risks of catch-all routes in production?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Catch-all routes match effectively unlimited URLs, so risks include serving content for non-existent paths, cache pollution from infinite unique URLs, and potential injection if segments are used unsafely in queries. They can also accidentally shadow more specific routes if precedence is misunderstood. Production-safe usage means validating the slug against known content, calling `notFound()` for misses, sanitizing segments, and being deliberate about route specificity so static and dynamic routes resolve as intended.
💡 Bonus point to mention: Next.js resolves more specific routes before catch-all ones, so understanding this precedence is essential to avoid a broad catch-all swallowing requests meant for a specific page.

---

## 🔗 Navigation

⬅️ Previous: [04 — Nested Routes](./04-nested-routes.md)
➡️ Next: [Module 02 — Rendering](../02-rendering/README.md)
🏠 Module Home: [01 — Routing](./README.md)
