# Capstone: Project Setup

## 🤔 What is this? (Plain English First)

Setup is like **laying the foundation and connecting the utilities before building a house**. Before we put up walls (features), we pour the concrete (create the project), connect the water and power (install dependencies), and lay out the rooms (folders). Skipping this means building on sand.

---

## 🧠 The Simple Explanation

1. **We scaffold the project with `create-next-app`.** This generates a complete Next.js App Router project with TypeScript and Tailwind already configured — saving us manual setup.

2. **We choose options deliberately.** TypeScript for safety, Tailwind for styling, App Router for the modern approach, ESLint for code quality.

3. **We create our folder structure.** We add `components/` for reusable UI and `lib/` for data helpers, keeping routes (`app/`) focused on routing.

4. **We allow the remote image host.** Since thumbnails come from a remote URL, we configure `next.config.js` so `next/image` can optimize them.

5. **We verify it runs.** A quick `npm run dev` confirms the foundation is solid before we build features.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Create React App + manual | create-next-app |
|-----------|---------------------------|-----------------|
| Routing | Install React Router | Built in |
| TypeScript | Manual config | Prompt during setup |
| Tailwind | Manual install + config | Prompt during setup |
| Build/deploy ready | Extra steps | Ready immediately |
| Time to first feature | Long | Minutes |

```bash
# ❌ REACT WAY (lots of manual setup)
# File: terminal
npx create-react-app devblog --template typescript  # base app
cd devblog
npm install react-router-dom                         # add routing
npm install -D tailwindcss postcss autoprefixer      # add Tailwind
npx tailwindcss init -p                              # configure Tailwind manually
# ...then wire up routes, configure content paths, etc.
```

```bash
# ✅ NEXT.JS WAY (one command, guided prompts)
# File: terminal
npx create-next-app@latest devblog
# Answer the prompts:
#   TypeScript? Yes   ESLint? Yes   Tailwind CSS? Yes
#   src/ directory? No   App Router? Yes   Import alias? No (default @/)
cd devblog
npm run dev   # already routable, typed, and styled
```

**Why Next.js wins here:** Create React App leaves you installing and configuring routing and Tailwind by hand before you can build anything. `create-next-app` asks a few questions and hands you a project with routing, TypeScript, Tailwind, and ESLint all wired together — so you go from one command to building features in minutes.

---

## 💻 Running Code Example

The complete setup commands and configuration files.

```bash
# File: terminal — Step 1: scaffold the project
npx create-next-app@latest devblog
# Select: TypeScript=Yes, ESLint=Yes, Tailwind=Yes, src/=No, App Router=Yes, alias=No

# Step 2: move into the project
cd devblog

# Step 3: create our extra folders for reusable code
mkdir components lib

# Step 4: start the dev server to confirm it works
npm run dev
```

```js
// File: next.config.js
// Allow next/image to optimize thumbnails from our remote image host.
/** @type {import('next').NextConfig} */
const nextConfig = {
  images: {
    remotePatterns: [
      {
        protocol: "https",
        hostname: "picsum.photos",   // our placeholder image source
      },
    ],
  },
};

module.exports = nextConfig;
```

```ts
// File: lib/posts.ts
// Centralized data helpers so pages don't repeat fetch logic.

// The shape of a post (TypeScript type for safety).
export type Post = {
  id: number;
  title: string;
  body: string;
};

// Fetch all posts (used by the home page at build time).
export async function getAllPosts(): Promise<Post[]> {
  const res = await fetch("https://jsonplaceholder.typicode.com/posts");
  if (!res.ok) throw new Error("Failed to fetch posts"); // surface errors
  const posts: Post[] = await res.json();
  return posts.slice(0, 9); // keep the demo to 9 posts
}

// Fetch a single post by id (used by the dynamic post page).
export async function getPost(id: string): Promise<Post> {
  const res = await fetch(`https://jsonplaceholder.typicode.com/posts/${id}`);
  if (!res.ok) throw new Error(`Failed to fetch post ${id}`);
  return res.json();
}
```

```css
/* File: app/globals.css */
/* Tailwind's three core directives, added by create-next-app. */
@tailwind base;
@tailwind components;
@tailwind utilities;

/* A couple of base tweaks for the blog. */
body {
  @apply bg-gray-50 text-gray-900; /* light background, dark text */
}
```

### 🖥️ What You Will See

After running `create-next-app` and answering the prompts, you get a `devblog/` folder with TypeScript, Tailwind, and the App Router configured. Creating the `components/` and `lib/` folders and adding `lib/posts.ts` sets up your data layer. Running `npm run dev` and visiting `http://localhost:3000` shows the default Next.js starter page styled with Tailwind — confirming the foundation works. The `next.config.js` change ensures remote thumbnails will load once we build the UI.

---

## 🔄 Flow Diagram

```mermaid
flowchart LR
    A["npx create-next-app devblog"] --> B["Answer prompts (TS, Tailwind, App Router)"]
    B --> C["cd devblog"]
    C --> D["mkdir components lib"]
    D --> E["Add next.config.js image host + lib/posts.ts"]
    E --> F["npm run dev -> verify foundation"]
    F --> G["Ready to build features"]
```

**Reading this diagram:** Each box is one setup step in order. You scaffold the project, answer the prompts to enable TypeScript, Tailwind, and the App Router, then enter the folder. You add your own `components/` and `lib/` folders, configure the remote image host and data helpers, and run the dev server to confirm everything works. Only after this foundation is verified do you move on to building features — the arrows enforce that order.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Skipping the `next.config.js` image host setup and hitting errors later.
✅ **Fix:** Add the remote host now, during setup.
💡 **Why:** `next/image` will throw for unlisted domains, and it is easier to configure upfront than to debug later.

❌ **Mistake:** Putting data-fetching logic directly in every page.
✅ **Fix:** Centralize it in `lib/posts.ts` and import it where needed.
💡 **Why:** Centralized helpers avoid duplication, keep types consistent, and make the fetch logic easy to change in one place.

❌ **Mistake:** Mixing package managers (npm, yarn, pnpm) in one project.
✅ **Fix:** Pick one (we use npm) and stick to it.
💡 **Why:** Multiple lockfiles cause inconsistent installs and confusing dependency errors.

---

## 🎯 Interview Questions & Answers

**Q1: What does `create-next-app` set up, and which options would you pick for a real project?**
🏢 *Asked at: commonly asked in junior/mid interviews (Freshworks, Zoho)*
✅ Answer: `create-next-app` scaffolds a complete project with the App Router, optional TypeScript, ESLint, Tailwind, and an import alias, installing all dependencies so you can build immediately. For a real project I would enable TypeScript for type safety, ESLint for code quality, Tailwind if the team uses utility CSS, and the App Router as the modern standard. These choices give a solid, maintainable foundation. The tool removes the manual wiring required with a plain React setup.
💡 Bonus point to mention: Enabling TypeScript and ESLint at creation is cheaper than retrofitting them later, since the config and types are integrated from the start.

**Q2: Why centralize data fetching in a `lib/` module instead of in pages?**
🏢 *Asked at: Razorpay, Vercel*
✅ Answer: Centralizing fetch logic in a `lib/` module avoids duplicating the same requests across pages, keeps TypeScript types for the data in one place, and makes it trivial to change the data source or add caching/error handling once. Pages then call typed helper functions like `getAllPosts()`, which keeps route files focused on rendering. This separation improves maintainability and testability as the app grows. It also makes swapping JSONPlaceholder for a real database a one-file change.
💡 Bonus point to mention: Because the App Router's `fetch` is deduplicated and cacheable, centralizing calls also makes it easy to apply consistent cache/revalidate settings across the app.

**Q3: How do you configure `next/image` to use remote images, and why is it required?**
🏢 *Asked at: Shopify, Airbnb*
✅ Answer: You add the image host under `images.remotePatterns` in `next.config.js`, specifying the protocol and hostname. It is required because Next.js's image optimizer will only process remote domains you explicitly allow, which is a security measure preventing your optimizer from being abused to fetch and serve arbitrary external images. Once allowed, `next/image` can resize and reformat those remote thumbnails. Without this config, the component throws an error for the unlisted host.
💡 Bonus point to mention: Restricting allowed hosts also prevents an open-image-proxy vulnerability, where attackers could route arbitrary URLs through your optimizer.

**Q4: How would you structure folders for a scalable Next.js project?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I keep `app/` focused purely on routing and route-specific files, extract reusable UI into a top-level `components/` directory, and put data access and business logic in `lib/`. I colocate route-specific components and `loading`/`error` files with their routes, use route groups to organize sections without affecting URLs, and centralize types. This separation keeps routing clean, promotes reuse, and makes the codebase navigable as it grows. Consistent conventions and the `@/` import alias reduce fragile relative paths.
💡 Bonus point to mention: Colocating `loading.tsx` and `error.tsx` with the routes they serve keeps loading and error behavior discoverable right next to the feature.

**Q5: What setup decisions affect long-term maintainability and team consistency?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Choosing TypeScript and ESLint upfront enforces type safety and consistent style; committing the lockfile and standardizing one package manager guarantees reproducible installs; centralizing data and types reduces duplication; and a clear folder convention plus import alias keeps the codebase navigable. Pinning the Node version and documenting required environment variables prevent "works on my machine" issues. These decisions, made at setup, compound into a maintainable, onboarding-friendly project. The cost is minor upfront discipline for large long-term gains.
💡 Bonus point to mention: Committing the lockfile is the single highest-impact reproducibility decision, since it eliminates dependency-version drift across machines and CI.

---

## 🔗 Navigation

⬅️ Previous: [01 — Project Overview](./01-project-overview.md)
➡️ Next: [03 — Building Step by Step](./03-building-step-by-step.md)
🏠 Module Home: [11 — Capstone Project](./README.md)
