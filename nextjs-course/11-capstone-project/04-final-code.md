# Capstone: Final Code

## 🤔 What is this? (Plain English First)

This is the **complete recipe card, all ingredients listed in order** — every file of the finished DevBlog, ready to copy into a fresh `create-next-app` project and run. No fragments, no "...". Just create each file at the shown path, install, and go.

---

## 🧠 How to Use This Page

1. Scaffold a project: `npx create-next-app@latest devblog` (TypeScript=Yes, Tailwind=Yes, App Router=Yes, `src/`=No).
2. Create each file below at its exact path, copying the full contents.
3. Run `npm run dev` and open `http://localhost:3000`.
4. Build with `npm run build` and deploy to Vercel (Module 10).

> No diagram needed: this file is a complete code listing organized by file path.

---

## 💻 The Complete Code (every file)

### Configuration

```js
// File: next.config.js
/** @type {import('next').NextConfig} */
const nextConfig = {
  images: {
    remotePatterns: [
      { protocol: "https", hostname: "picsum.photos" }, // allow remote thumbnails
    ],
  },
};
module.exports = nextConfig;
```

```json
// File: package.json (key parts — create-next-app generates the rest)
{
  "name": "devblog",
  "version": "1.0.0",
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint"
  },
  "dependencies": {
    "next": "14.2.0",
    "react": "^18",
    "react-dom": "^18"
  }
}
```

### Styles

```css
/* File: app/globals.css */
@tailwind base;
@tailwind components;
@tailwind utilities;

body {
  @apply bg-gray-50 text-gray-900; /* light background, dark text */
}
```

### Data Layer

```ts
// File: lib/posts.ts
// Centralized data helpers used across the app.
export type Post = {
  id: number;
  title: string;
  body: string;
};

// Fetch all posts (home page, at build time).
export async function getAllPosts(): Promise<Post[]> {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  if (!res.ok) throw new Error("Failed to fetch posts");
  const posts: Post[] = await res.json();
  return posts.slice(0, 9); // limit to 9 for the demo
}

// Fetch one post by id (post page, at build time).
export async function getPost(id: string): Promise<Post> {
  const res = await fetch(`https://jsonplaceholder.typicode.com/posts/${id}`);
  if (!res.ok) throw new Error(`Failed to fetch post ${id}`);
  return res.json();
}
```

### Components

```tsx
// File: components/Navbar.tsx
import Link from "next/link";

export default function Navbar() {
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
        {links.map((link) => (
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

```tsx
// File: components/PostCard.tsx
import Image from "next/image";
import Link from "next/link";
import type { Post } from "@/lib/posts";

export default function PostCard({ post }: { post: Post }) {
  return (
    <article className="border rounded-lg overflow-hidden bg-white shadow-sm">
      <Image
        src={`https://picsum.photos/seed/${post.id}/400/200`}
        alt={post.title}
        width={400}
        height={200}
        className="w-full h-40 object-cover"
      />
      <div className="p-4">
        <h2 className="font-semibold text-lg capitalize">{post.title}</h2>
        <p className="text-gray-600 text-sm mt-2 line-clamp-2">{post.body}</p>
        <Link
          href={`/blog/${post.id}`}
          className="text-blue-600 text-sm mt-3 inline-block"
        >
          Read more →
        </Link>
      </div>
    </article>
  );
}
```

### Layout

```tsx
// File: app/layout.tsx
import type { Metadata } from "next";
import { Inter } from "next/font/google";
import Navbar from "@/components/Navbar";
import "./globals.css";

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: "DevBlog",
  description: "A blog built with Next.js",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className={inter.className}>
      <body className="min-h-screen flex flex-col">
        <Navbar />
        <main className="flex-1 max-w-4xl mx-auto w-full p-6">{children}</main>
        <footer className="text-center text-gray-500 p-4 border-t">
          © 2026 DevBlog. Built with Next.js.
        </footer>
      </body>
    </html>
  );
}
```

### Pages

```tsx
// File: app/page.tsx  (home — SSG list)
import { getAllPosts } from "@/lib/posts";
import PostCard from "@/components/PostCard";

export default async function HomePage() {
  const posts = await getAllPosts();
  return (
    <section>
      <h1 className="text-3xl font-bold mb-6">Latest Posts</h1>
      <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {posts.map((post) => (
          <PostCard key={post.id} post={post} />
        ))}
      </div>
    </section>
  );
}
```

```tsx
// File: app/blog/page.tsx  (blog index — same SSG list, reachable at /blog)
import { getAllPosts } from "@/lib/posts";
import PostCard from "@/components/PostCard";

export default async function BlogIndex() {
  const posts = await getAllPosts();
  return (
    <section>
      <h1 className="text-3xl font-bold mb-6">All Posts</h1>
      <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {posts.map((post) => (
          <PostCard key={post.id} post={post} />
        ))}
      </div>
    </section>
  );
}
```

```tsx
// File: app/blog/[slug]/page.tsx  (post — SSG + generateStaticParams)
import { getAllPosts, getPost } from "@/lib/posts";
import Image from "next/image";

export async function generateStaticParams() {
  const posts = await getAllPosts();
  return posts.map((post) => ({ slug: String(post.id) }));
}

export default async function PostPage({
  params,
}: {
  params: { slug: string };
}) {
  const post = await getPost(params.slug);
  return (
    <article>
      <Image
        src={`https://picsum.photos/seed/${post.id}/800/300`}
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

```tsx
// File: app/blog/[slug]/loading.tsx
export default function Loading() {
  return (
    <div className="animate-pulse">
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
        onClick={() => reset()}
        className="bg-blue-600 text-white px-4 py-2 rounded"
      >
        Try again
      </button>
    </div>
  );
}
```

```tsx
// File: app/about/page.tsx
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

```tsx
// File: app/contact/page.tsx  (client component)
"use client";
import { useState } from "react";

export default function ContactPage() {
  const [name, setName] = useState("");
  const [message, setMessage] = useState("");
  const [status, setStatus] = useState("");

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setStatus("Sending...");
    const res = await fetch("/api/contact", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name, message }),
    });
    if (res.ok) {
      setStatus("✅ Thanks! Your message was received.");
      setName("");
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
      {status && <p className="mt-3">{status}</p>}
    </section>
  );
}
```

### API Route

```ts
// File: app/api/contact/route.ts
export async function POST(request: Request) {
  const body = await request.json();

  if (!body.name || !body.message) {
    return Response.json(
      { error: "Name and message are required" },
      { status: 400 }
    );
  }

  // Demo: log to the server console. In production, email or save to a DB.
  console.log("📨 New contact submission:", body);

  return Response.json({ success: true });
}
```

### 🖥️ What You Will See

With all files in place and `npm run dev` running: a styled blog with a persistent Navbar and footer; a home page and `/blog` index showing a responsive grid of optimized post cards; individual posts at `/blog/<id>` with a hero image, a loading skeleton, and an error fallback; a static About page; and a working Contact form that logs submissions to your terminal. Running `npm run build` shows the home, blog index, about, and each `/blog/<id>` page marked as statically generated, ready to deploy to Vercel.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Copying files to the wrong paths (e.g., `pages/` instead of `app/`).
✅ **Fix:** Use the exact `app/`-based paths shown on each file's first line.
💡 **Why:** The App Router only recognizes these conventions under `app/`; wrong paths silently fail to route.

❌ **Mistake:** Skipping the `next.config.js` image host and getting image errors.
✅ **Fix:** Include the `next.config.js` with `picsum.photos` allowed.
💡 **Why:** `next/image` blocks unlisted remote hosts, so the thumbnails and hero images will error without it.

❌ **Mistake:** Using the wrong file extensions (`.js` where `.tsx`/`.ts` is expected in a TS project).
✅ **Fix:** Match the extensions shown — `.tsx` for components/pages, `.ts` for non-JSX modules.
💡 **Why:** In a TypeScript project, JSX must live in `.tsx` files; mismatched extensions cause compile errors.

---

## 🎯 Interview Questions & Answers

**Q1: How is this project organized, and why that structure?**
🏢 *Asked at: commonly asked in mid interviews (Razorpay, Freshworks)*
✅ Answer: Routes live in `app/` using App Router conventions (`page`, `layout`, `loading`, `error`, and `route` for the API), reusable UI lives in `components/`, and data access lives in `lib/`. This separation keeps route files focused on rendering, centralizes fetch logic and types, and makes UI reusable across pages. The structure scales cleanly and is immediately recognizable to anyone familiar with Next.js conventions. Configuration like the image host sits in `next.config.js` at the root.
💡 Bonus point to mention: Colocating `loading.tsx` and `error.tsx` with the `[slug]` route keeps that route's UX behavior discoverable right beside its `page.tsx`.

**Q2: Which pages are statically generated and how can you verify it?**
🏢 *Asked at: Vercel*
✅ Answer: The home page, the `/blog` index, the about page, and each `/blog/[slug]` post are statically generated — the posts via `generateStaticParams`. You can verify by running `npm run build` and reading the output, where statically-generated routes are marked (often with a circle/SSG indicator) and dynamic post pages are listed individually. You can also inspect "View Page Source" in production to confirm the content is present in the HTML. The build report is the authoritative confirmation.
💡 Bonus point to mention: The build output's "First Load JS" column also reveals each route's client bundle size, useful for spotting accidental client-component bloat.

**Q3: How would you add a new field (like an author) to posts end to end?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: I would add `author` to the `Post` type in `lib/posts.ts`, update the data helpers to include it (or map it from the source), then render it in `PostCard` and the post page. Because the type is centralized, TypeScript would flag every place that needs updating, making the change safe and complete. This demonstrates the value of a single typed data layer — one change propagates with compiler guidance. No route files need structural changes.
💡 Bonus point to mention: The centralized `Post` type turns the compiler into a checklist, so you cannot forget a render site — a concrete benefit of TypeScript here.

**Q4: How would you take this codebase from demo to production-ready?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would swap JSONPlaceholder for a real CMS or database behind `lib/posts.ts`, add ISR or on-demand revalidation so new posts appear without full rebuilds, replace the console-logging contact route with a validated, rate-limited email/DB integration, and add per-post SEO metadata. I would set environment variables per environment on Vercel, add tests and error monitoring, and audit bundle sizes. The architecture stays the same; I am hardening the data source, the write path, and observability. The clean separation makes these swaps localized.
💡 Bonus point to mention: Because data access is isolated in `lib/`, switching the backend is a single-module change that the rest of the app is insulated from.

**Q5: What are the limitations of this final code at scale, and how do you address them?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: It is limited by pure SSG (content frozen until rebuild, build time grows with post count), a non-durable contact handler, and a hard dependency on a third-party API for builds. At scale I would introduce ISR with sensible revalidation or on-demand revalidation, pre-render only popular posts with fallback generation for the rest, move to a resilient data source and a production-grade form backend, and add caching and monitoring. The read path scales well statically; the write path and data freshness are what require deliberate production engineering. These are additive changes, not rewrites.
💡 Bonus point to mention: The architectural lesson is matching rendering strategy to each route's freshness and traffic profile, which is exactly the per-route flexibility Next.js is designed to provide.

---

## 🔗 Navigation

⬅️ Previous: [03 — Building Step by Step](./03-building-step-by-step.md)
➡️ Next: [Course Home](../README.md)
🏠 Module Home: [11 — Capstone Project](./README.md)

---

## 🎉 Congratulations!

You have completed **The Complete Next.js Course: From Zero to Interview-Ready**. You built a full blog application using routing, static generation, dynamic routes, layouts, an API route, optimized images and fonts, Tailwind styling, loading and error states, and deployment. You are now ready to build real Next.js apps — and to confidently answer Next.js interview questions. 🚀
