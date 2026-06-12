# File-Based Routing

## 🤔 What is this? (Plain English First)

Imagine the folders on your computer. If you have `Desktop > Projects > Blog`, that path describes exactly where the Blog is. Next.js works **exactly the same way**: the folders you create become the web addresses (URLs) of your site. Make a folder called `about`, and you automatically get the page `/about`.

---

## 🧠 The Simple Explanation

1. **A URL is just an address.** [A URL is the text in the browser's address bar, like `mysite.com/about` — the part after the domain (`/about`) is the route.] Routing is the system that decides which page to show for each address.

2. **In Next.js, folders are the routes.** Inside the `app/` folder, every folder you create becomes a part of the URL. A folder named `about` creates the `/about` route.

3. **`page.js` makes a route real.** A folder alone is not enough — you put a special file named `page.js` (or `page.tsx`) inside it. That file's exported component is what visitors see at that URL. [Exported means made available to the rest of the app using `export default`.]

4. **The root `page.js` is the homepage.** The file `app/page.js` (directly in `app/`, no subfolder) is served at `/` — your homepage.

5. **No configuration needed.** You never edit a "routes list." You just create folders and `page.js` files, and the URLs appear automatically. This is why it is called *file-based* routing.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React (React Router) | Next.js (App Router) |
|-----------|----------------------|----------------------|
| How routes are defined | In code, inside a `<Routes>` block | By folder + `page.js` file |
| Adding a page | Import component + add `<Route>` | Create a folder with `page.js` |
| Central routes file | Yes — one place lists all routes | No — structure is the routes |
| Risk of typos | High (manual path strings) | Low (folders are the paths) |
| Discoverability | Read the routes file | Browse the folder tree |

```jsx
// ❌ REACT WAY
// File: src/App.jsx
// Routes are declared in code; every new page needs a manual entry.
import { BrowserRouter, Routes, Route } from "react-router-dom";
import Home from "./Home";        // import each page component
import About from "./About";      // ...
import Contact from "./Contact";  // ...

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Home />} />        {/* manually map / */}
        <Route path="/about" element={<About />} />   {/* manually map /about */}
        <Route path="/contact" element={<Contact />} />{/* manually map /contact */}
      </Routes>
    </BrowserRouter>
  );
}
```

```text
// ✅ NEXT.JS WAY
// File: folder structure (no routing code at all!)
app/
├── page.js          →  /          (homepage)
├── about/
│   └── page.js      →  /about
└── contact/
    └── page.js      →  /contact
```

**Why Next.js wins here:** In React you maintain a central list of routes and must remember to import and register every new page — easy to forget, easy to mistype. In Next.js the folder structure *is* the route map, so adding a page is just creating a folder. Fewer steps, no mismatch between a path string and a component, and any developer can understand the routes by browsing the folder tree.

---

## 💻 Running Code Example

Let's build a small site with three real pages.

```jsx
// File: app/page.js
// The homepage, served at "/".
export default function HomePage() {
  return (
    <main>
      <h1>🏠 Home</h1>                {/* the homepage heading */}
      <p>Welcome to my Next.js site.</p> {/* intro text */}
    </main>
  );
}
```

```jsx
// File: app/about/page.js
// Because this file is inside the "about" folder, it is served at "/about".
export default function AboutPage() {
  return (
    <main>
      <h1>ℹ️ About</h1>                  {/* the about page heading */}
      <p>This site teaches Next.js routing.</p>
    </main>
  );
}
```

```jsx
// File: app/contact/page.js
// Inside the "contact" folder, so it is served at "/contact".
export default function ContactPage() {
  return (
    <main>
      <h1>📨 Contact</h1>                 {/* the contact page heading */}
      <p>Email us at hello@example.com.</p>
    </main>
  );
}
```

### 🖥️ What You Will See

- Visiting `http://localhost:3000/` shows "🏠 Home" with the welcome text.
- Visiting `http://localhost:3000/about` shows "ℹ️ About".
- Visiting `http://localhost:3000/contact` shows "📨 Contact".

You created three working URLs without writing a single line of routing configuration — only folders and `page.js` files.

---

## 🔄 Flow Diagram

```mermaid
flowchart LR
    A["Browser requests /about"] --> B["Next.js looks in app/"]
    B --> C["Finds folder named about/"]
    C --> D["Finds page.js inside it"]
    D --> E["Renders that component"]
    E --> F["Sends HTML for /about"]
```

**Reading this diagram:** When the browser asks for `/about`, Next.js looks inside the `app/` folder for a folder matching that path segment — here, `about/`. It then finds the `page.js` file inside that folder, renders the component it exports, and sends the resulting HTML back. Each arrow is a lookup step; if any matching folder or `page.js` is missing, Next.js shows a 404 "not found" page instead.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Creating an `about/` folder but forgetting the `page.js` file inside it.
✅ **Fix:** Always add a `page.js` (or `page.tsx`) file to make a folder a visitable route.
💡 **Why:** A folder alone defines a path segment but has no content to render, so the route results in a 404 until `page.js` exists.

❌ **Mistake:** Naming the file `Page.js` or `index.js` instead of `page.js`.
✅ **Fix:** Use the exact lowercase name `page.js` — it is a reserved Next.js filename.
💡 **Why:** Next.js only recognizes the precise reserved name; any other name is treated as a regular module, not a route.

❌ **Mistake:** Forgetting `export default` on the page component.
✅ **Fix:** Each `page.js` must `export default` its component.
💡 **Why:** Next.js loads the route's UI from the default export, so without it there is nothing to render.

---

## 🎯 Interview Questions & Answers

**Q1: What is file-based routing in Next.js?**
🏢 *Asked at: commonly asked in junior frontend interviews (Freshworks, Zoho)*
✅ Answer: File-based routing means the structure of your files and folders directly defines your application's URLs, with no separate routing configuration. In the App Router, each folder under `app/` represents a URL segment, and a `page.js` file inside a folder provides the content rendered at that route. So creating `app/about/page.js` automatically produces the `/about` route. This eliminates the manual route registration required by libraries like React Router.
💡 Bonus point to mention: Beyond `page.js`, Next.js reserves other filenames like `layout.js`, `loading.js`, and `error.js`, so the filesystem encodes not just routes but also their loading and error behavior.

**Q2: How does Next.js know which file to render for a given URL?**
🏢 *Asked at: Vercel*
✅ Answer: At build time and during requests, Next.js maps the URL path to the folder structure inside `app/`. It walks each segment of the URL, matching it to a folder of the same name, and when it reaches the final segment it renders the `page.js` in that folder, wrapped by any `layout.js` files along the path. If no matching folder or `page.js` exists, it renders the not-found page. The filesystem is effectively the routing table.
💡 Bonus point to mention: Layouts compose top-down, so the rendered output is the nested chain of layouts from the root down to the matched page — this is what enables persistent shared UI.

**Q3: How does file-based routing compare to React Router's approach, and what are the trade-offs?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: React Router defines routes in code, which is explicit and flexible — you can compute routes dynamically and keep them in one file. File-based routing in Next.js infers routes from the folder tree, which reduces boilerplate and keeps structure discoverable, but it is more convention-driven and less programmatically flexible. The trade-off is explicit-and-flexible versus convention-and-zero-config; Next.js favors convention to minimize setup and human error.
💡 Bonus point to mention: Next.js still supports dynamic and catch-all segments through bracket naming, so it recovers much of the flexibility while keeping the filesystem convention.

**Q4: In a real project, how would you organize routes for a site with marketing pages and an authenticated dashboard?**
🏢 *Asked at: Swiggy, CRED (senior)*
✅ Answer: I would use the `app/` folder with clear segments — for example `app/page.js` and `app/about/page.js` for marketing, and `app/dashboard/...` for the authenticated area. To keep shared layouts separate without affecting URLs, I would use route groups (parentheses folders) like `(marketing)` and `(dashboard)`, each with its own `layout.js`. This gives distinct shells for public and private sections while keeping clean URLs.
💡 Bonus point to mention: I would also colocate `loading.js` and `error.js` per section, so each area has appropriate loading skeletons and error boundaries without leaking into the other.

**Q5: What are the limitations of file-based routing, and how do you work around them?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: The main limitation is that routes are tied to physical folders, so highly dynamic or computed routing is less natural than code-defined routes, and very large route trees can become unwieldy. Workarounds include dynamic segments (`[id]`), catch-all routes (`[...slug]`) for flexible paths, and route groups for organization without URL impact. For truly dynamic redirects or rewrites, you use `next.config.js` rewrites or middleware to remap requests before they hit the filesystem router.
💡 Bonus point to mention: Middleware running at the edge can rewrite or redirect based on runtime conditions like geolocation or auth, recovering dynamic behavior that pure filesystem routing cannot express.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — Pages Router vs App Router](./02-pages-vs-app-router.md)
🏠 Module Home: [01 — Routing](./README.md)
