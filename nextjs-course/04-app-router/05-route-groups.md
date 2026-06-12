# Route Groups

## 🤔 What is this? (Plain English First)

Route groups are like **labeled dividers in a binder** that help *you* organize papers into sections — but the labels themselves do not appear when you photocopy the pages. You get organization behind the scenes, while the final URLs stay clean and unaffected.

---

## 🧠 The Simple Explanation

1. **Normally every folder adds to the URL.** A folder `marketing/` would make URLs start with `/marketing`. Sometimes you want to *group* pages without that grouping showing up in the address.

2. **Wrapping a folder name in parentheses hides it from the URL.** A folder named `(marketing)` organizes files inside it but contributes *nothing* to the URL path. So `app/(marketing)/about/page.js` is served at `/about`, not `/marketing/about`.

3. **Why do this? To give different sections their own layout.** You can have `(marketing)` with a marketing layout and `(dashboard)` with a dashboard layout — two completely different shells — while keeping clean top-level URLs.

4. **It also keeps large apps tidy.** Grouping related routes makes the folder tree readable without polluting the URLs your users see.

5. **The parentheses are the only signal.** `(folder)` = organizational group, invisible in URLs. `folder` = normal segment, visible in URLs.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js route groups |
|-----------|-------------|----------------------|
| Grouping routes | Comments or file organization only | `(group)` folders |
| Different layouts per section | Manual conditional layouts | A layout per group folder |
| URL impact of grouping | N/A (routes are in code) | None — parentheses are invisible |
| Discoverability | Read the routes file | Browse grouped folders |
| Clean URLs while organized | Manual | Automatic |

```jsx
// ❌ REACT WAY
// File: src/App.jsx
// To give sections different layouts, you branch manually and keep URLs in sync by hand.
import { BrowserRouter, Routes, Route } from "react-router-dom";

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        {/* Marketing section: you wrap each route in MarketingLayout yourself */}
        <Route path="/about" element={<MarketingLayout><About /></MarketingLayout>} />
        {/* Dashboard section: a different layout, wrapped manually again */}
        <Route path="/dashboard" element={<DashboardLayout><Dashboard /></DashboardLayout>} />
      </Routes>
    </BrowserRouter>
  );
}
```

```text
// ✅ NEXT.JS WAY
// File: folder structure — parentheses group without affecting URLs
app/
├── (marketing)/
│   ├── layout.js     // marketing-only shell (e.g. big header, CTA)
│   └── about/
│       └── page.js   // URL: /about   (NOT /marketing/about)
└── (dashboard)/
    ├── layout.js     // dashboard-only shell (e.g. sidebar)
    └── settings/
        └── page.js   // URL: /settings (NOT /dashboard/settings)
```

**Why Next.js wins here:** In React you manually wrap each route in the right layout and keep paths consistent by hand. With route groups, you physically organize routes into `(marketing)` and `(dashboard)` folders, each with its own `layout.js`, and the parentheses keep those group names out of the URL entirely. You get clean URLs *and* per-section layouts *and* a tidy folder structure, with zero extra wiring.

---

## 💻 Running Code Example

Two sections — marketing and app — with different layouts but clean top-level URLs.

```jsx
// File: app/(marketing)/layout.js
// Layout applied ONLY to marketing pages (about, pricing, etc.).
export default function MarketingLayout({ children }) {
  return (
    <div>
      <header style={{ background: "#fef3c7", padding: "1rem" }}>
        🎯 Welcome — Marketing Site                  {/* marketing-only header */}
      </header>
      {children}                                      {/* marketing page content */}
    </div>
  );
}
```

```jsx
// File: app/(marketing)/about/page.js
// Served at /about (the "(marketing)" group name does NOT appear in the URL).
export default function About() {
  return <h1>About Our Company</h1>;
}
```

```jsx
// File: app/(app)/layout.js
// A different layout applied ONLY to app pages.
export default function AppLayout({ children }) {
  return (
    <div style={{ display: "flex" }}>
      <aside style={{ background: "#e0e7ff", padding: "1rem" }}>
        🧭 App Sidebar                                {/* app-only sidebar */}
      </aside>
      <section>{children}</section>                   {/* app page content */}
    </div>
  );
}
```

```jsx
// File: app/(app)/settings/page.js
// Served at /settings (the "(app)" group name does NOT appear in the URL).
export default function Settings() {
  return <h1>Account Settings</h1>;
}
```

### 🖥️ What You Will See

- Visiting `/about` shows the yellow "🎯 Welcome — Marketing Site" header (from the marketing group's layout) above "About Our Company". The URL is simply `/about` — there is no `/marketing` in it.
- Visiting `/settings` shows the blue "🧭 App Sidebar" (from the app group's layout) beside "Account Settings". The URL is just `/settings` — no `/app` prefix.
- Two distinct section shells, both with clean URLs, purely because the group folders are wrapped in parentheses.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    Files["Folder: app/(marketing)/about/page.js"] --> Strip["Next.js ignores (marketing) for the URL"]
    Strip --> URL["Final URL: /about"]
    Files2["Folder: app/(app)/settings/page.js"] --> Strip2["Next.js ignores (app) for the URL"]
    Strip2 --> URL2["Final URL: /settings"]
    Layout1["(marketing)/layout.js"] -.wraps.-> URL
    Layout2["(app)/layout.js"] -.wraps.-> URL2
```

**Reading this diagram:** On the left are two file paths in different parenthesized groups. The middle step shows Next.js stripping the parenthesized names when computing the URL, so `(marketing)` and `(app)` disappear. The result is clean URLs `/about` and `/settings`. The dotted arrows show that each group's `layout.js` still wraps its pages — so you get section-specific layouts without the group name ever appearing in the address bar.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Expecting `(marketing)` to appear in the URL as `/marketing`.
✅ **Fix:** Remember parentheses make the folder invisible to the URL.
💡 **Why:** Route groups are purely organizational; the parenthesized name is intentionally excluded from the path.

❌ **Mistake:** Creating two pages that resolve to the same URL across different groups.
✅ **Fix:** Ensure each final URL is unique across all groups.
💡 **Why:** Since group names are stripped, `(a)/about/page.js` and `(b)/about/page.js` both map to `/about`, causing a conflict.

❌ **Mistake:** Using a normal folder name when you wanted grouping, accidentally adding a URL segment.
✅ **Fix:** Wrap the organizational folder name in parentheses.
💡 **Why:** Without parentheses the folder becomes a real path segment, changing your URLs unexpectedly.

---

## 🎯 Interview Questions & Answers

**Q1: What are route groups and how do you create them?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Zoho)*
✅ Answer: Route groups are folders whose names are wrapped in parentheses, like `(marketing)`, used to organize routes without affecting the URL. Next.js strips the parenthesized name from the path, so `app/(marketing)/about/page.js` is served at `/about`. They let you group related routes and, importantly, give different sections their own `layout.js` while keeping clean URLs. You create one simply by naming a folder with surrounding parentheses.
💡 Bonus point to mention: Route groups are the standard way to apply multiple distinct root-level layouts (e.g., a marketing shell and an app shell) without nesting them under a visible URL segment.

**Q2: How do route groups affect the URL and layout structure internally?**
🏢 *Asked at: Vercel*
✅ Answer: For URL resolution, Next.js ignores any path segment whose folder name is parenthesized, so groups contribute zero to the route path. For layout composition, however, a `layout.js` inside a group still wraps the pages within that group. This decoupling means you can introduce layout boundaries and organizational structure that exist in the component tree but are invisible in the URL, giving section-specific shells with clean addresses.
💡 Bonus point to mention: You can even have multiple separate root layouts by placing each in its own top-level group, which is otherwise impossible since there is normally one root layout.

**Q3: When would you use a route group versus a normal nested folder?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: Use a normal nested folder when the grouping should appear in the URL — like `/dashboard/settings` where `dashboard` is meaningful in the path. Use a route group when you want to organize routes or apply a section-specific layout *without* the grouping showing in the URL — like separating marketing and app sections that both have top-level URLs. The deciding factor is whether the segment should be part of the public URL.
💡 Bonus point to mention: Route groups are also handy for splitting a large `app/` directory into logical areas for maintainability, even when layouts are similar.

**Q4: How would you architect an app with a public marketing site and an authenticated app using route groups?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would create `app/(marketing)` with its own `layout.js` for public pages like `/`, `/about`, and `/pricing`, and `app/(app)` (or `(dashboard)`) with a different `layout.js` for authenticated pages like `/settings` and `/billing`. Each group gets its own chrome — marketing header versus app sidebar — while URLs stay clean and top-level. I would add auth checks (middleware or layout-level) to the app group. This cleanly separates concerns, layouts, and even loading/error boundaries per section.
💡 Bonus point to mention: Pairing the authenticated group with middleware-based route protection lets you guard the entire `(app)` section by path prefix matching, without touching individual pages.

**Q5: What are the pitfalls and limits of route groups at scale?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: The main pitfall is URL collisions: because group names are stripped, two pages in different groups can resolve to the same path and conflict. Groups also do not add any runtime behavior — they are purely organizational — so overusing them can create a folder structure that no longer matches the URL mental model, confusing new developers. At scale you need conventions to keep group usage consistent and to audit for path uniqueness. The benefit is organization and per-section layouts; the cost is a folder-to-URL mapping that requires understanding the parenthesis convention.
💡 Bonus point to mention: Tooling or a simple CI check that detects duplicate resolved routes across groups is a practical safeguard against the silent URL-collision failure mode.

---

## 🔗 Navigation

⬅️ Previous: [04 — Error Handling](./04-error-handling.md)
➡️ Next: [Module 05 — API Routes](../05-api-routes/README.md)
🏠 Module Home: [04 — App Router](./README.md)
