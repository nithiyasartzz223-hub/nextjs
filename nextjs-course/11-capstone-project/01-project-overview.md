# Capstone: Project Overview

## 🤔 What is this? (Plain English First)

This is the **final exam you actually enjoy** — instead of answering questions, you build a real blog that strangers could visit on the internet. Think of it like assembling a finished meal from all the cooking techniques you learned: each course module was a skill, and now you plate them together into one dish.

---

## 🎯 The Final Product

A fast, SEO-friendly blog called **"DevBlog"** with these pages and features:

- **`/`** — Home: a grid of blog post cards (thumbnail + title + excerpt), built at deploy time (SSG).
- **`/blog/[slug]`** — Post: the full article for a given slug, statically generated for every post.
- **`/about`** — About: a simple static page about the blog.
- **`/contact`** — Contact: a form that POSTs to `/api/contact`.
- **`/api/contact`** — API route that receives the form and logs it to the server console.
- **Navbar** — a persistent header (Home, Blog, About, Contact) using `next/link`.
- **Loading & error states** — `loading.tsx` and `error.tsx` for the post route.
- **Tailwind** styling and **`next/image`** thumbnails throughout.

We use the free [JSONPlaceholder API](https://jsonplaceholder.typicode.com) as our content source so the project runs without a database.

---

## 📁 Folder Structure of the Finished App

```text
devblog/
├── app/
│   ├── layout.tsx              # root layout: Navbar + footer (persistent)
│   ├── globals.css             # Tailwind directives + base styles
│   ├── page.tsx                # "/" — home page (SSG list of posts)
│   ├── about/
│   │   └── page.tsx            # "/about" — static page
│   ├── contact/
│   │   └── page.tsx            # "/contact" — contact form (client component)
│   ├── blog/
│   │   └── [slug]/
│   │       ├── page.tsx        # "/blog/[slug]" — full post (SSG)
│   │       ├── loading.tsx     # loading skeleton for the post
│   │       └── error.tsx       # error boundary for the post
│   └── api/
│       └── contact/
│           └── route.ts        # POST /api/contact (logs to console)
├── components/
│   ├── Navbar.tsx              # navigation bar with next/link
│   └── PostCard.tsx            # a post preview card with next/image
├── lib/
│   └── posts.ts                # data-fetching helpers (from JSONPlaceholder)
├── public/                     # static assets
├── next.config.js              # allow remote image host
├── tailwind.config.ts          # Tailwind config
├── postcss.config.js           # PostCSS (Tailwind) config
├── package.json
└── tsconfig.json
```

---

## 🧠 Architecture Decisions (and Why)

1. **Why SSG for the blog?** Blog posts do not change every second. Building them once at deploy time makes the site extremely fast and fully SEO-friendly — search engines see complete HTML. (See Module 02.)

2. **Why `generateStaticParams`?** It tells Next.js which post slugs to pre-build, so every post gets its own static HTML page. (See Module 03.)

3. **Why a layout for the Navbar?** A layout persists across navigation, so the Navbar does not reload between pages. (See Module 04.)

4. **Why an API route for contact?** The form submission is an action that should run on the server (so it could later email or save to a database without exposing secrets). (See Module 05.)

5. **Why `next/image` and `next/font`?** Automatic image optimization and zero-layout-shift fonts boost performance and Core Web Vitals. (See Module 08.)

---

## 🔄 Architecture Diagram

```mermaid
flowchart TD
    subgraph Build["At Build Time (SSG)"]
        GP["generateStaticParams()"] --> Posts["Fetch all post slugs"]
        Posts --> Pages["Pre-render /blog/[slug] pages"]
    end

    subgraph Runtime["At Request Time"]
        User["Visitor"] --> Layout["Root layout (Navbar + footer)"]
        Layout --> Home["/ home (static post grid)"]
        Layout --> Post["/blog/slug (static post)"]
        Layout --> About["/about (static)"]
        Layout --> Contact["/contact form"]
        Contact -->|POST| API["/api/contact route"]
        API --> Log["Logs submission on server"]
    end

    Pages -. served as static HTML .-> Post
```

**Reading this diagram:** The top box shows what happens at build time: `generateStaticParams` fetches all post slugs and Next.js pre-renders a static page for each. The bottom box shows runtime: every page is wrapped by the root layout (Navbar + footer), the home, post, and about pages are served as fast static HTML, and the contact form POSTs to the `/api/contact` route, which logs the submission on the server. The dotted arrow connects the build-time pre-rendered pages to the post route they serve.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Choosing SSR for the blog "to be safe."
✅ **Fix:** Use SSG (with optional ISR) — blog content rarely changes per request.
💡 **Why:** SSR adds per-request server work and latency for content that is identical for everyone, wasting the performance SSG gives for free.

❌ **Mistake:** Putting the Navbar inside every page instead of the layout.
✅ **Fix:** Put the Navbar in `app/layout.tsx` so it persists and renders once.
💡 **Why:** Duplicating it per page causes inconsistency and re-renders, losing the partial-rendering benefit of layouts.

❌ **Mistake:** Forgetting to allow the remote image host in `next.config.js`.
✅ **Fix:** Add the image host under `images.remotePatterns`.
💡 **Why:** `next/image` blocks unlisted remote domains, so thumbnails will error until the host is allowed.

---

## 🎯 Interview Questions & Answers

**Q1: Walk me through the architecture of a blog you built with Next.js.**
🏢 *Asked at: commonly asked in mid frontend/full-stack interviews (Razorpay, Freshworks)*
✅ Answer: The blog uses the App Router with a root layout providing a persistent Navbar and footer. The home page lists posts and individual posts live at a dynamic `/blog/[slug]` route. Both are statically generated at build time using `generateStaticParams` to pre-render every post, because blog content changes infrequently and SSG gives the fastest, most SEO-friendly delivery. A contact form posts to an `/api/contact` route handled server-side, and I added `loading.tsx` and `error.tsx` for graceful post-page states, with `next/image` and Tailwind for optimized, styled UI. This combines routing, rendering, API, and UX concerns cleanly.
💡 Bonus point to mention: I would mention that ISR could be layered on for content that updates occasionally, keeping static speed while refreshing on a schedule.

**Q2: Why did you choose static generation over server-side rendering for the posts?**
🏢 *Asked at: Vercel, Airbnb*
✅ Answer: Blog posts are the same for every visitor and do not change on each request, so building them once at deploy time (SSG) delivers pre-rendered HTML instantly from a CDN with excellent SEO and near-zero per-request cost. SSR would rebuild the page on every request, adding latency and server load with no benefit for static content. If posts needed periodic updates without redeploying, I would add ISR with a revalidation interval rather than switching to SSR. The decision is driven by content freshness needs versus performance.
💡 Bonus point to mention: For a very large blog I would pre-build popular posts and use fallback/ISR for the long tail to keep build times manageable.

**Q3: How does the contact form's data flow work end to end?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: The contact page is a client component that captures the form input and, on submit, sends a POST request to the `/api/contact` route handler. That route runs on the server, reads and validates the JSON body, and (in this project) logs it to the server console — in production it would email or persist to a database using server-side secrets. The client then shows a success or error state based on the response status. This keeps any sensitive handling on the server while the client manages only the UI.
💡 Bonus point to mention: Because the handling is server-side, I could later add spam protection, rate limiting, or a real email service without exposing any credentials to the browser.

**Q4: How would you extend this blog into a production-grade application?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would replace JSONPlaceholder with a real CMS or database, add ISR with on-demand revalidation so new posts appear without full rebuilds, implement authentication for an author dashboard, and add proper SEO metadata and Open Graph tags per post. I would integrate a real email service for the contact form with validation and rate limiting, add analytics, error monitoring, and automated tests, and set per-environment variables on Vercel. This evolves the demo into a maintainable, observable product while keeping the SSG/ISR performance foundation.
💡 Bonus point to mention: Tag-based revalidation tied to CMS publish webhooks would let a single publish event update the home grid and the new post page together, which is the production pattern for freshness.

**Q5: What trade-offs and limitations does this architecture have at scale?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Pure SSG means build times grow with the number of posts and content is frozen until rebuild, so a large or frequently-updated blog needs ISR or on-demand generation. The in-memory/console contact handling is not production-grade and must move to a durable service with validation and abuse protection. Using a third-party API as the data source couples availability and rate limits to that service. At scale I would add caching layers, a real datastore, ISR with sensible revalidation, and monitoring. The architecture is an excellent foundation but needs these production hardening steps for high traffic and large content volumes.
💡 Bonus point to mention: The subtle scaling lever is choosing per-route rendering strategies — static home/posts, dynamic or cached API — rather than treating the whole app uniformly, which is exactly what Next.js enables.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — Project Setup](./02-project-setup.md)
🏠 Module Home: [11 — Capstone Project](./README.md)
