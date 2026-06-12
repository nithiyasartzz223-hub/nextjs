# Capstone: Building Step by Step

## 🤔 What is this? (Plain English First)

This is the **guided cooking session** — we add one ingredient at a time, tasting as we go. Rather than dumping everything in at once, we build the blog feature by feature, and you see the app come alive after each step. By the end, the full meal is plated.

---

## 🧠 The Build Order

We build in this deliberate order, each step depending on the previous:

1. The root layout (Navbar + footer) — the frame for everything.
2. The reusable `PostCard` component — used by the home page.
3. The home page (`/`) — the SSG list of posts.
4. The dynamic post page (`/blog/[slug]`) — SSG with `generateStaticParams`.
5. Loading and error states for the post page.
6. The about page — a simple static page.
7. The contact form + `/api/contact` route.

Each step below shows the complete file with every line commented.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React build | This Next.js build |
|-----------|-------------------|--------------------|
| Routing setup | Configure router first | Just create files |
| List page data | Fetch in browser | Fetch at build (SSG) |
| Post pages | Client-rendered | Pre-rendered per slug |
| Shared Navbar | Manual wrapper | Layout (persists) |
| Backend for form | Separate server | Built-in API route |

```jsx
// ❌ REACT WAY (sketch)
// You'd set up React Router, fetch posts in useEffect, render an empty list first,
// build a separate Express server for the contact form, and wire CORS — many moving parts.
```

```text
// ✅ NEXT.JS WAY (sketch)
// Create files in app/, fetch at build time in server components,
// add a route.ts for the form. The framework wires routing + backend for you.
```

**Why Next.js wins here:** The plain React path means juggling a router, client fetching with loading states, and a separate backend with CORS for the form. In Next.js, each feature is a file in the right place: server components fetch at build time, the layout gives a persistent Navbar, and an API route is the backend — all in one project with far fewer moving parts.

---

## 💻 Step-by-Step Build

### Step 1 — Root Layout (Navbar + Footer)

```tsx
// File: app/layout.tsx
// The persistent frame around every page: Navbar on top, footer on bottom.
import type { Metadata } from "next";        // type for page metadata
import { Inter } from "next/font/google";    // optimized, self-hosted font
import Navbar from "@/components/Navbar";     // our navigation component
import "./globals.css";                       // Tailwind + base styles

const inter = Inter({ subsets: ["latin"] });  // load the body font once

export const metadata: Metadata = {           // SEO + tab title
  title: "DevBlog",
  description: "A blog built with Next.js",
};

export default function RootLayout({
  children,                                    // the current page
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className={inter.className}>
      <body className="min-h-screen flex flex-col">
        <Navbar />                              {/* persists across navigation */}
        <main className="flex-1 max-w-4xl mx-auto w-full p-6">
          {children}                            {/* page content renders here */}
        </main>
        <footer className="text-center text-gray-500 p-4 border-t">
          © 2026 DevBlog. Built with Next.js.
        </footer>
      </body>
    </html>
  );
}
```

### Step 2 — Navbar Component

```tsx
// File: components/Navbar.tsx
// Navigation bar using next/link for instant client-side navigation.
import Link from "next/link";                  // fast internal navigation

export default function Navbar() {
  // The links to show in the nav bar.
  const links = [
    { href: "/", label: "Home" },
    { href: "/blog", label: "Blog" },
    { href: "/about", label: "About" },
    { href: "/contact", label: "Contact" },
  ];
  return (
    <header className="border-b bg-white">
      <nav className="max-w-4xl mx-auto flex gap-6 p-4">
        <span className="font-bold text-blue-600">📝 DevBlog</span>
        {links.map((link) => (                  // render each nav link
          <Link
            key={link.href}
            href={link.href}
            className="text-gray-700 hover:text-blue-600"
          >
            {link.label}
          </Link>
        ))}
      </nav>
    </header>
  );
}
```

### Step 3 — PostCard Component

```tsx
// File: components/PostCard.tsx
// A reusable preview card: thumbnail (next/image) + title + excerpt + link.
import Image from "next/image";                // optimized images
import Link from "next/link";                  // navigate to the post
import type { Post } from "@/lib/posts";       // the Post type

export default function PostCard({ post }: { post: Post }) {
  return (
    <article className="border rounded-lg overflow-hidden bg-white shadow-sm">
      <Image
        src={`https://picsum.photos/seed/${post.id}/400/200`} // unique thumbnail per post
        alt={post.title}                        // accessible alt text
        width={400}                              // reserve space (no layout shift)
        height={200}
        className="w-full h-40 object-cover"
      />
      <div className="p-4">
        <h2 className="font-semibold text-lg capitalize">{post.title}</h2>
        <p className="text-gray-600 text-sm mt-2 line-clamp-2">{post.body}</p>
        <Link
          href={`/blog/${post.id}`}             // link to the full post
          className="text-blue-600 text-sm mt-3 inline-block"
        >
          Read more →
        </Link>
      </div>
    </article>
  );
}
```

### Step 4 — Home Page (SSG list)

```tsx
// File: app/page.tsx
// The home page: a static grid of post cards built at deploy time (SSG).
import { getAllPosts } from "@/lib/posts";     // our data helper
import PostCard from "@/components/PostCard";   // the card component

// No cache option + no dynamic data => statically generated by default.
export default async function HomePage() {
  const posts = await getAllPosts();            // fetched at BUILD time
  return (
    <section>
      <h1 className="text-3xl font-bold mb-6">Latest Posts</h1>
      <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {posts.map((post) => (                   // render a card per post
          <PostCard key={post.id} post={post} />
        ))}
      </div>
    </section>
  );
}
```

### Step 5 — Dynamic Post Page (SSG + generateStaticParams)

```tsx
// File: app/blog/[slug]/page.tsx
// The full post page. We pre-build one static page per post.
import { getAllPosts, getPost } from "@/lib/posts";
import Image from "next/image";

// Tell Next.js WHICH slugs to pre-render at build time.
export async function generateStaticParams() {
  const posts = await getAllPosts();
  return posts.map((post) => ({ slug: String(post.id) })); // one page per post id
}

// Build each post page using its slug.
export default async function PostPage({
  params,
}: {
  params: { slug: string };
}) {
  const post = await getPost(params.slug);      // fetch this post at build time
  return (
    <article>
      <Image
        src={`https://picsum.photos/seed/${post.id}/800/300`} // hero image
        alt={post.title}
        width={800}
        height={300}
        className="w-full h-64 object-cover rounded-lg mb-6"
      />
      <h1 className="text-3xl font-bold capitalize mb-4">{post.title}</h1>
      <p className="text-gray-700 leading-relaxed">{post.body}</p>
    </article>
  );
}
```

### Step 6 — Loading and Error States

```tsx
// File: app/blog/[slug]/loading.tsx
// Shown instantly while the post page's data loads.
export default function Loading() {
  return (
    <div className="animate-pulse">             {/* subtle pulsing skeleton */}
      <div className="w-full h-64 bg-gray-200 rounded-lg mb-6" />
      <div className="h-8 bg-gray-200 rounded w-2/3 mb-4" />
      <div className="h-4 bg-gray-200 rounded w-full mb-2" />
      <div className="h-4 bg-gray-200 rounded w-5/6" />
    </div>
  );
}
```

```tsx
// File: app/blog/[slug]/error.tsx
// Catches errors thrown while rendering the post page. Must be a client component.
"use client";

export default function Error({
  error,
  reset,
}: {
  error: Error;
  reset: () => void;
}) {
  return (
    <div className="text-center py-12">
      <h2 className="text-2xl font-bold mb-2">😕 Could not load this post</h2>
      <p className="text-gray-600 mb-4">{error.message}</p>
      <button
        onClick={() => reset()}                 // retry rendering
        className="bg-blue-600 text-white px-4 py-2 rounded"
      >
        Try again
      </button>
    </div>
  );
}
```

### Step 7 — About Page (static)

```tsx
// File: app/about/page.tsx
// A simple static page — no data fetching needed.
export default function AboutPage() {
  return (
    <section>
      <h1 className="text-3xl font-bold mb-4">About DevBlog</h1>
      <p className="text-gray-700">
        DevBlog is a demo blog built to teach Next.js — covering routing,
        static generation, API routes, images, and more.
      </p>
    </section>
  );
}
```

### Step 8 — Contact Form + API Route

```tsx
// File: app/contact/page.tsx
// A client component form that POSTs to our API route.
"use client";                                    // interactive form -> client
import { useState } from "react";

export default function ContactPage() {
  const [name, setName] = useState("");          // form fields
  const [message, setMessage] = useState("");
  const [status, setStatus] = useState("");      // feedback to the user

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();                            // stop full-page reload
    setStatus("Sending...");
    const res = await fetch("/api/contact", {      // call our API route
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name, message }),
    });
    if (res.ok) {
      setStatus("✅ Thanks! Your message was received.");
      setName("");                                 // clear the form
      setMessage("");
    } else {
      setStatus("❌ Something went wrong. Please try again.");
    }
  }

  return (
    <section className="max-w-md">
      <h1 className="text-3xl font-bold mb-4">Contact Us</h1>
      <form onSubmit={handleSubmit} className="flex flex-col gap-3">
        <input
          className="border rounded p-2"
          placeholder="Your name"
          value={name}
          onChange={(e) => setName(e.target.value)}
          required
        />
        <textarea
          className="border rounded p-2"
          placeholder="Your message"
          value={message}
          onChange={(e) => setMessage(e.target.value)}
          required
        />
        <button className="bg-blue-600 text-white py-2 rounded">Send</button>
      </form>
      {status && <p className="mt-3">{status}</p>}  {/* show feedback */}
    </section>
  );
}
```

```ts
// File: app/api/contact/route.ts
// The backend for the contact form. Runs on the server only.
export async function POST(request: Request) {
  const body = await request.json();             // read the submitted JSON

  // Basic validation.
  if (!body.name || !body.message) {
    return Response.json(
      { error: "Name and message are required" },
      { status: 400 }
    );
  }

  // In a real app: send an email or save to a database here.
  // For the demo, we log it on the SERVER (visible in your terminal).
  console.log("📨 New contact submission:", body);

  return Response.json({ success: true });       // confirm to the client
}
```

### 🖥️ What You Will See

Running `npm run dev`: the Navbar and footer wrap every page. The home page (`/`) shows a responsive grid of post cards with optimized thumbnails. Clicking "Read more →" goes to `/blog/<id>`, which briefly shows the pulsing skeleton (loading.tsx) then the full post with a hero image. `/about` is a static page. On `/contact`, submitting the form shows "Sending..." then "✅ Thanks!", and the submission is printed in your terminal by the API route. If a post fails to load, the error.tsx fallback with a "Try again" button appears.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    Build["Build time"] --> GSP["generateStaticParams() lists post ids"]
    GSP --> Pre["Pre-render /blog/[id] pages (SSG)"]
    Visit["Visitor"] --> Layout["layout.tsx: Navbar + footer"]
    Layout --> Home["/ home: static grid of PostCards"]
    Home --> PostLink["Click Read more"]
    PostLink --> Post["/blog/id: static post + hero image"]
    Post -->|while loading| Loading["loading.tsx skeleton"]
    Post -->|on error| Err["error.tsx fallback"]
    Layout --> Contact["/contact form"]
    Contact -->|POST| API["/api/contact logs to server"]
```

**Reading this diagram:** At build time, `generateStaticParams` lists the post ids and Next.js pre-renders a static page for each. At runtime, every page is wrapped by the layout's Navbar and footer. The home page shows the static grid; clicking a card navigates to the static post page, which shows the loading skeleton while data resolves or the error fallback if it fails. The contact form POSTs to the API route, which logs the submission server-side. The diagram traces each feature we built and how they connect.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Marking the home or post page `"use client"` unnecessarily.
✅ **Fix:** Keep data pages as server components; only the contact form needs `"use client"`.
💡 **Why:** Server components enable SSG and ship no JS for the content; making them client components loses SSG and SEO benefits.

❌ **Mistake:** Forgetting `e.preventDefault()` in the contact form.
✅ **Fix:** Call it at the top of the submit handler.
💡 **Why:** Without it the browser does a full-page form submission, breaking the client-side fetch flow.

❌ **Mistake:** Returning a 200 status from the API route even when validation fails.
✅ **Fix:** Return 400 for invalid input so the client can detect the failure.
💡 **Why:** The client checks `res.ok`; always-200 would make it show success even when the submission was rejected.

---

## 🎯 Interview Questions & Answers

**Q1: How did you decide which components are server vs client in this blog?**
🏢 *Asked at: commonly asked in mid interviews (Razorpay, Freshworks)*
✅ Answer: I kept data-driven, non-interactive pages — the home grid, post page, and about page — as server components so they could fetch at build time, ship no JavaScript, and be SEO-friendly. I made only the contact form a client component because it needs state and event handling for the input and submission. This "server by default, client only where interactive" approach minimizes the bundle while preserving SSG and SEO. The Navbar and PostCard are also server components since they only render markup and links.
💡 Bonus point to mention: Pushing `"use client"` to the smallest interactive leaf (the form) keeps everything above it on the server, which is the bundle-minimizing best practice.

**Q2: Why use `generateStaticParams` for the post pages, and what happens without it?**
🏢 *Asked at: Vercel*
✅ Answer: `generateStaticParams` returns the list of slugs to pre-render, so Next.js builds a static HTML page for each post at deploy time, giving instant, SEO-friendly post pages. Without it, the dynamic route would not be statically generated for known posts — it would render on demand instead, losing the build-time static benefit for those pages. Providing the params is what turns the dynamic `[slug]` route into a set of fast static pages. It is the App Router equivalent of the Pages Router's `getStaticPaths`.
💡 Bonus point to mention: For a large blog I would pre-render only popular posts and let the rest generate on first request, balancing build time against coverage.

**Q3: How does the loading skeleton improve the user experience here?**
🏢 *Asked at: Airbnb, Meesho*
✅ Answer: The `loading.tsx` skeleton, shown via Suspense while the post page's data resolves, gives the user immediate visual feedback that matches the eventual layout, so there is no blank screen and minimal layout shift when the content arrives. Because it streams instantly alongside the persistent layout, the page feels fast even if the data takes a moment. A matching skeleton shape also reduces Cumulative Layout Shift versus a generic spinner. This improves both perceived performance and stability.
💡 Bonus point to mention: Matching the skeleton's dimensions to the real content directly improves the CLS Core Web Vital, not just perceived speed.

**Q4: How would you productionize the contact form beyond logging to the console?**
🏢 *Asked at: Stripe, Razorpay (senior)*
✅ Answer: I would validate the input with a schema, integrate a real email service or persist to a database using server-side secrets, and add spam protection (a honeypot or CAPTCHA) and rate limiting to prevent abuse. I would return precise status codes and field-level errors for good UX, disable the button while submitting to prevent double sends, and log failures to a monitoring service. Since the route runs server-side, all secrets stay safe. This turns the demo handler into a secure, reliable endpoint.
💡 Bonus point to mention: Adding an idempotency mechanism prevents duplicate submissions from network retries, complementing the client-side button disabling.

**Q5: What would break if you deployed this exactly as-is to high traffic, and how would you fix it?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: The static pages would scale well via the CDN, but the dependence on JSONPlaceholder couples build success to that third party and its rate limits, and the console-logging contact handler is not durable or abuse-resistant. New posts would not appear until a rebuild because the blog is pure SSG. I would add ISR or on-demand revalidation for fresh content, move to a real data source and a durable, rate-limited contact backend, and add caching, monitoring, and per-environment config. The static foundation is sound; the data source and the form handler are what need hardening.
💡 Bonus point to mention: The key scaling insight is that the read path (static pages) and the write path (contact API) have very different needs — static scales for free, while the API path needs durability, validation, and rate limiting.

---

## 🔗 Navigation

⬅️ Previous: [02 — Project Setup](./02-project-setup.md)
➡️ Next: [04 — Final Code](./04-final-code.md)
🏠 Module Home: [11 — Capstone Project](./README.md)
