# Layouts

## 🤔 What is this? (Plain English First)

A layout is like a **picture frame**. The frame stays exactly the same while you swap the photo inside it. In a website, the frame is the navbar and footer that never change, and the photo is the page content that changes as you move around the site.

---

## 🧠 The Simple Explanation

1. **A layout is shared UI that wraps pages.** Things like a navbar, sidebar, and footer appear on many pages. Instead of copying them into every page, you put them once in a `layout.js`.

2. **The page renders inside the layout's `children`.** [`children` is a special prop holding whatever is nested inside a component — here, the current page.] The layout decides where the page content goes.

3. **Layouts persist across navigation.** When you move from one page to another inside the same layout, the frame does *not* reload — only the photo (page content) changes. This is called **partial rendering** and it keeps navigation fast and preserves layout state (like a scroll position or an open menu).

4. **Layouts nest.** A root layout wraps the whole app; a `dashboard/layout.js` wraps only dashboard pages, *inside* the root layout. Deeper folders can add more layers.

5. **The root layout is required.** `app/layout.js` must define the `<html>` and `<body>` tags — it is the outermost frame for everything.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js layouts |
|-----------|-------------|-----------------|
| Defining shared shell | Wrap routes in a component manually | `layout.js` file |
| Persistence across pages | Re-renders unless you optimize | Persists automatically (partial render) |
| Nesting layouts | Manual nested wrappers | Nested `layout.js` files |
| Preserving state (e.g. sidebar) | Manual effort | Built in (layout stays mounted) |
| Root document tags | In `index.html` | In root `layout.js` |

```jsx
// ❌ REACT WAY
// File: src/App.jsx
// You wrap routes in a Layout component; without care it re-renders on navigation.
import { BrowserRouter, Routes, Route } from "react-router-dom";

function Layout({ children }) {
  return (
    <>
      <nav>My Navbar</nav>          {/* shared navbar */}
      {children}                     {/* the routed page */}
      <footer>My Footer</footer>    {/* shared footer */}
    </>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <Layout>
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/about" element={<About />} />
        </Routes>
      </Layout>
    </BrowserRouter>
  );
}
```

```jsx
// ✅ NEXT.JS WAY
// File: app/layout.js
// The root layout wraps every page and persists across navigation automatically.
import "./globals.css";

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        <nav>My Navbar</nav>        {/* shared navbar, stays mounted */}
        {children}                   {/* the current page renders here */}
        <footer>My Footer</footer>  {/* shared footer, stays mounted */}
      </body>
    </html>
  );
}
```

**Why Next.js wins here:** In React the layout is just a component you wrap routes in, and naive setups re-render the navbar and footer on every navigation. Next.js layouts persist by design — when you navigate between pages under the same layout, only the page content updates while the navbar and footer stay mounted, preserving their state and avoiding flicker. You get this performance optimization for free.

---

## 💻 Running Code Example

A site with a persistent navbar (root layout) and a dashboard section with its own sidebar (nested layout).

```jsx
// File: app/layout.js  (root layout — wraps everything)
import Link from "next/link";
import "./globals.css";

export const metadata = { title: "Layouts Demo" }; // tab title

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        <nav style={{ display: "flex", gap: "1rem" }}>
          <Link href="/">Home</Link>               {/* persistent nav links */}
          <Link href="/dashboard">Dashboard</Link>
        </nav>
        {children}                                  {/* page or nested layout */}
        <footer>© 2026 My Site</footer>            {/* persistent footer */}
      </body>
    </html>
  );
}
```

```jsx
// File: app/dashboard/layout.js  (nested layout — wraps only dashboard pages)
import Link from "next/link";

export default function DashboardLayout({ children }) {
  return (
    <div style={{ display: "flex", gap: "1rem" }}>
      <aside>                                       {/* sidebar only for dashboard */}
        <Link href="/dashboard">Overview</Link><br />
        <Link href="/dashboard/settings">Settings</Link>
      </aside>
      <section>{children}</section>                 {/* dashboard page renders here */}
    </div>
  );
}
```

```jsx
// File: app/dashboard/page.js
export default function DashboardHome() {
  return <h1>Dashboard Overview</h1>;              // shown inside BOTH layouts
}
```

### 🖥️ What You Will See

Every page shows the top navbar (Home, Dashboard) and the footer from the root layout. Navigating to `/dashboard` additionally shows the dashboard sidebar (Overview, Settings) from the nested layout, with "Dashboard Overview" as the content. Moving from `/dashboard` to `/dashboard/settings` keeps both the navbar *and* the sidebar perfectly still — only the right-hand content changes. The navbar never flickers or reloads during navigation.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    Root["app/layout.js (navbar + footer)"] --> Dash["app/dashboard/layout.js (sidebar)"]
    Dash --> Page["app/dashboard/settings/page.js (content)"]
    Page --> Output["Rendered: navbar > sidebar > settings content"]
    Nav["Navigate to another dashboard page"] -.only content changes.-> Page
```

**Reading this diagram:** The root layout (navbar and footer) wraps the dashboard layout (sidebar), which wraps the actual page content — nesting from outside in. The combined output is navbar, then sidebar, then the settings content. The dotted arrow shows partial rendering: when you navigate to a different dashboard page, only the innermost content re-renders while both layouts stay mounted and unchanged. That persistence is the defining feature of layouts.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Removing the `<html>` and `<body>` tags from the root layout.
✅ **Fix:** Keep them — the root `layout.js` must render `<html>` and `<body>`.
💡 **Why:** They form the document shell every page renders into; without them the app errors.

❌ **Mistake:** Putting page-specific content in a layout.
✅ **Fix:** Keep only shared UI in layouts; put page-specific content in `page.js`.
💡 **Why:** Layouts persist across navigation, so page-specific content in a layout would wrongly stay when the page changes.

❌ **Mistake:** Expecting a layout to re-run its data fetch on every navigation.
✅ **Fix:** Understand layouts do not re-render on navigation between their children; fetch per-navigation data in the page.
💡 **Why:** Partial rendering keeps the layout mounted, so its code does not re-execute when only the child page changes.

---

## 🎯 Interview Questions & Answers

**Q1: What is a layout in the Next.js App Router?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Razorpay)*
✅ Answer: A layout is a component defined in `layout.js` that wraps a route and all its nested routes with shared UI, such as a navbar, sidebar, or footer. The wrapped page is provided via the `children` prop, and the layout decides where it renders. Crucially, layouts persist across navigations between their child pages — they stay mounted while only the page content changes. The root layout is required and renders the `<html>` and `<body>` tags.
💡 Bonus point to mention: Because layouts persist, any state they hold (like an open menu) survives navigation, which is both a UX and performance benefit called partial rendering.

**Q2: What is partial rendering and why does it matter?**
🏢 *Asked at: Vercel*
✅ Answer: Partial rendering means that when you navigate between routes sharing a layout, Next.js only re-renders the parts of the tree that actually changed — typically the inner page — while shared layouts stay mounted and unchanged. This makes navigation faster because less work is done and less is sent over the network, and it preserves layout state and avoids visual flicker of shared chrome. It is a direct benefit of the nested layout architecture.
💡 Bonus point to mention: This is enabled by React Server Components and the router sending only the changed segment's payload, rather than re-rendering the whole page tree.

**Q3: How do nested layouts compose, and when would you use one?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Nested layouts compose from the outermost (root) inward, each wrapping the next via `children`, so a deep route is rendered as root layout → section layout → page. You use a nested layout when a section of the app needs its own persistent chrome — for example a dashboard sidebar that should appear on all dashboard pages but not on marketing pages. This scopes shared UI precisely to where it belongs without duplicating it.
💡 Bonus point to mention: Each layout level can also fetch its own data and define its own loading and error boundaries, so nesting is about scoping behavior, not just visuals.

**Q4: How would you preserve UI state like a sidebar's scroll position across page navigations?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would place that UI in a layout, because layouts stay mounted across navigations between their child pages, so the sidebar component is not unmounted and its state (scroll position, expanded items) persists naturally. If the stateful part needs interactivity, I would make it a client component within the layout. This leverages partial rendering instead of manually lifting and restoring state. For state that must reset on navigation, I would use a `template.js` instead, which re-mounts.
💡 Bonus point to mention: The distinction between `layout.js` (persists) and `template.js` (re-mounts per navigation) is exactly the lever for choosing preserve-vs-reset behavior.

**Q5: What are the limitations of layouts, and how do you work around them?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Layouts cannot access the current pathname or route params of their children directly during server render in the way pages can, they persist state which is sometimes undesirable, and they cannot pass props down to pages (data flows via fetching, not props). Workarounds include using `template.js` when you need re-mounting, reading route info in client components via hooks like `usePathname`, and fetching shared data within the layout using the deduplicated `fetch` cache. Understanding these boundaries prevents misusing layouts for page-specific concerns.
💡 Bonus point to mention: Since layouts and pages both fetch independently, shared data is best fetched in both using cached `fetch` (deduped automatically) rather than trying to pass it from layout to page, which the architecture intentionally does not allow.

---

## 🔗 Navigation

⬅️ Previous: [01 — App Directory Intro](./01-app-directory-intro.md)
➡️ Next: [03 — Loading UI](./03-loading-ui.md)
🏠 Module Home: [04 — App Router](./README.md)
