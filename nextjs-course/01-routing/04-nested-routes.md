# Nested Routes

## 🤔 What is this? (Plain English First)

Think of a **filing cabinet**. A drawer labeled "Dashboard" contains folders, and inside one folder labeled "Settings" there is another folder labeled "Profile." To reach a document you open drawer → folder → folder. Nested routes work the same way: folders inside folders create deep URLs like `/dashboard/settings/profile`.

---

## 🧠 The Simple Explanation

1. **URLs can have many levels.** A real app rarely has only `/about`. It has `/dashboard/settings`, `/shop/shoes/running`, `/docs/getting-started/install`. Each slash is one level deeper.

2. **Each slash is a folder.** In Next.js, every segment between slashes is just another folder inside the previous one. `/dashboard/settings` means a `settings` folder inside a `dashboard` folder.

3. **`page.js` at each level you want visitable.** Only folders containing a `page.js` are real, visitable pages. A folder can exist purely to group children without being a page itself.

4. **Layouts nest too.** [A layout is shared UI that wraps pages, like a sidebar.] If `dashboard/` has a `layout.js`, every page beneath it (`/dashboard`, `/dashboard/settings`, etc.) is wrapped by that layout automatically. We cover layouts deeply in Module 04.

5. **The URL mirrors the folders exactly.** There is no surprise mapping — read the folder path and you know the URL, and vice versa.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React (React Router) | Next.js (App Router) |
|-----------|----------------------|----------------------|
| Defining deep routes | Nested `<Route>` components | Nested folders |
| Shared layout for a section | `<Outlet />` + layout route | `layout.js` in the parent folder |
| Reading the structure | Read the routes file | Browse the folder tree |
| Adding a sub-page | Add a nested `<Route>` | Add a subfolder with `page.js` |
| Mental model | Code-defined hierarchy | Filesystem hierarchy |

```jsx
// ❌ REACT WAY
// File: src/App.jsx
// Nested routes are declared with nested <Route> elements and <Outlet/>.
import { BrowserRouter, Routes, Route, Outlet } from "react-router-dom";

function DashboardLayout() {
  return (
    <div>
      <nav>Dashboard Nav</nav> {/* shared sidebar for all dashboard pages */}
      <Outlet />                {/* child route renders here */}
    </div>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/dashboard" element={<DashboardLayout />}>
          <Route path="settings" element={<h1>Settings</h1>} /> {/* /dashboard/settings */}
        </Route>
      </Routes>
    </BrowserRouter>
  );
}
```

```text
// ✅ NEXT.JS WAY
// File: folder structure (the nesting IS the routing)
app/
└── dashboard/
    ├── layout.js     // shared sidebar for ALL dashboard pages
    ├── page.js       // /dashboard
    └── settings/
        └── page.js   // /dashboard/settings
```

**Why Next.js wins here:** In React you express nesting through nested JSX and `<Outlet />`, which can become hard to scan in a large routes file. In Next.js the nesting is physical — folders inside folders — so the URL hierarchy and the file hierarchy are identical. Adding `/dashboard/settings/profile` is just creating one more nested folder with a `page.js`, and any `layout.js` along the path automatically wraps it.

---

## 💻 Running Code Example

Let's build a dashboard with a settings page nested inside it.

```jsx
// File: app/dashboard/layout.js
// This layout wraps EVERY page under /dashboard (settings, profile, etc.).
export default function DashboardLayout({ children }) {
  return (
    <div style={{ display: "flex", gap: "1rem" }}>
      <nav>                              {/* a sidebar shared across dashboard pages */}
        <p>📊 Dashboard Menu</p>
      </nav>
      <section>{children}</section>      {/* the current nested page renders here */}
    </div>
  );
}
```

```jsx
// File: app/dashboard/page.js
// Served at /dashboard — the dashboard home.
export default function DashboardHome() {
  return <h1>Dashboard Home</h1>;       // shown inside the layout above
}
```

```jsx
// File: app/dashboard/settings/page.js
// Served at /dashboard/settings — nested one level deeper.
export default function SettingsPage() {
  return <h1>Settings</h1>;             // also shown inside the dashboard layout
}
```

### 🖥️ What You Will See

- Visiting `/dashboard` shows the "📊 Dashboard Menu" sidebar on the left and "Dashboard Home" on the right.
- Visiting `/dashboard/settings` keeps the *same* sidebar and shows "Settings" on the right — proving the layout persists across nested pages while only the inner content changes.
- The sidebar does not reload or flicker when moving between the two pages, because the layout is shared.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    URL["Request /dashboard/settings"] --> Root["app/layout.js (root frame)"]
    Root --> Dash["app/dashboard/layout.js (sidebar)"]
    Dash --> Page["app/dashboard/settings/page.js (content)"]
    Page --> Final["Final HTML = root + sidebar + settings content"]
```

**Reading this diagram:** A request for `/dashboard/settings` is rendered by composing layouts from the outside in. First the root `app/layout.js` provides the page shell, then `app/dashboard/layout.js` adds the dashboard sidebar, and finally `app/dashboard/settings/page.js` supplies the settings content. The final HTML is all three nested together. Each arrow represents one level of the folder hierarchy wrapping the next.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Expecting `/dashboard/settings` to work without a `page.js` in the `settings` folder.
✅ **Fix:** Add a `page.js` to every folder you want to be a visitable URL.
💡 **Why:** A folder without `page.js` is only a grouping container, so the route returns a 404.

❌ **Mistake:** Duplicating the sidebar code in every nested page.
✅ **Fix:** Put shared UI in a `layout.js` in the parent folder.
💡 **Why:** A layout renders once and wraps all children, avoiding repetition and keeping shared UI consistent.

❌ **Mistake:** Building deep nesting when the URL does not actually need it.
✅ **Fix:** Keep the folder depth equal to the real URL depth you want.
💡 **Why:** Unnecessary nesting creates confusing URLs and harder-to-maintain folders for no benefit.

---

## 🎯 Interview Questions & Answers

**Q1: How do you create nested routes in the Next.js App Router?**
🏢 *Asked at: commonly asked in mid frontend interviews (Zoho, Freshworks)*
✅ Answer: You create nested routes by nesting folders inside the `app/` directory, where each folder is one URL segment. For example, `app/dashboard/settings/page.js` produces the URL `/dashboard/settings`. Only folders containing a `page.js` become visitable pages, while folders without one serve purely to group children. The folder hierarchy mirrors the URL hierarchy exactly.
💡 Bonus point to mention: You can add a `layout.js` at any level, and it automatically wraps all nested pages beneath it, enabling shared section UI like a dashboard sidebar.

**Q2: How do nested layouts render together for a deep route?**
🏢 *Asked at: Vercel*
✅ Answer: Next.js composes layouts from the outermost to the innermost along the matched path. For `/dashboard/settings`, it renders the root layout, then the dashboard layout, then the settings page, each wrapping the next through the `children` prop. Importantly, when you navigate between sibling pages under the same layout, the shared layout is not re-rendered or remounted — only the changing page content updates, which preserves layout state and avoids flicker.
💡 Bonus point to mention: This selective re-rendering is called partial rendering, and it is a major performance advantage of nested layouts in the App Router.

**Q3: When should a folder have a layout versus repeating UI in each page?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: Use a layout when multiple pages in a section share the same surrounding UI — a sidebar, header, or navigation — because the layout renders it once and keeps it mounted across navigations. Repeat UI in individual pages only when it is genuinely unique to that page. Choosing layouts for shared chrome reduces duplication, ensures consistency, and improves performance through partial rendering.
💡 Bonus point to mention: Because layout state persists across navigations, things like an expanded sidebar or a scroll position can be preserved in a layout but would reset if duplicated per page.

**Q4: How would you structure routes for a multi-section app like an e-commerce site with a storefront and an admin panel?**
🏢 *Asked at: Swiggy, CRED (senior)*
✅ Answer: I would nest each section under its own folder with a dedicated layout — for instance `app/(shop)/...` with a storefront layout and `app/(admin)/...` with an admin layout — using route groups so the section names do not appear in the URL. Within each, I would nest category and detail routes naturally, like `shop/products/[id]`. This gives each section its own persistent chrome, isolates concerns, and keeps URLs clean while reflecting the real hierarchy.
💡 Bonus point to mention: Route groups let two sections have entirely different layouts at the same URL depth without polluting the path, which is the cleanest way to separate public and admin shells.

**Q5: What are the performance and maintainability trade-offs of deep nesting?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Nesting with layouts improves performance through partial rendering — only the changed segment re-renders — and improves maintainability by colocating section UI. However, excessive depth can make the structure hard to navigate, complicate data flow across many layouts, and create confusing URLs. The trade-off is that nesting should reflect genuine hierarchy and shared UI needs; nesting purely for organization is better handled with route groups so URLs stay clean and layouts stay meaningful.
💡 Bonus point to mention: Each layout boundary is also a potential Suspense and caching boundary, so thoughtful nesting can improve streaming and revalidation granularity, while careless nesting can fragment it.

---

## 🔗 Navigation

⬅️ Previous: [03 — Dynamic Routes](./03-dynamic-routes.md)
➡️ Next: [05 — Catch-All Routes](./05-catch-all-routes.md)
🏠 Module Home: [01 — Routing](./README.md)
