# The Complete Next.js Course: From Zero to Interview-Ready

> A beginner-friendly, analogy-driven, interview-focused course that takes you from "I only know basic JavaScript" to "I can build and explain a full Next.js application in an interview."

---

## 📖 Course Description

Welcome to the most beginner-friendly Next.js course you will ever read. This course assumes you know **basic JavaScript** (variables, functions, arrays, objects) and absolutely nothing else. You do not need to know React. You do not need to know what "server" or "rendering" means. Every single technical term is defined the first time it appears, using plain English and real-world analogies like restaurants, libraries, and newspapers.

Next.js is the most popular framework [a framework is a pre-built toolbox that gives you a structure and ready-made tools so you do not have to build everything from scratch] for building websites with React. Companies like Netflix, TikTok, Notion, and Twitch use it because it makes websites fast, search-engine friendly, and easy to scale. By learning Next.js, you are learning the exact skill that thousands of frontend and full-stack job postings ask for right now.

This course is also an **interview preparation track**. Every concept file ends with 5 real interview questions — the kind actually asked at companies like Google, Meta, Vercel, Razorpay, Swiggy, and Freshworks — along with complete, senior-level answers. By the end, you will not only be able to build a Next.js app, you will be able to confidently explain *why* it works the way it does.

---

## 👤 Who This Is For

- **Absolute beginners** who know basic JavaScript and want to build real websites.
- **React developers** who want to level up to a full framework.
- **Job seekers** preparing for frontend or full-stack interviews.
- **Students and self-taught developers** who want a clear, structured path with zero gaps.

---

## ✅ Prerequisites

You only need:

1. **Basic JavaScript** — variables (`let`, `const`), functions, arrays, objects, and `if`/`else`.
2. **Basic HTML** — what a `<div>`, `<p>`, and `<a>` tag are.
3. **A computer** with internet access.
4. **Node.js installed** — we will walk you through this in Module 00.

You do **not** need to know React, TypeScript, servers, databases, or any "advanced" topic. We teach everything from zero.

---

## 🗂️ Full Module List

| Module # | Module Name | Topics Covered | Files |
|----------|-------------|----------------|-------|
| 00 | Setup | What Next.js is, Next.js vs React, installation, project structure | 5 |
| 01 | Routing | File-based routing, Pages vs App Router, dynamic/nested/catch-all routes | 6 |
| 02 | Rendering | CSR vs SSR vs SSG, server-side rendering, static generation, ISR, server vs client components | 6 |
| 03 | Data Fetching | Fetch in server components, getStaticProps, getServerSideProps, getStaticPaths, client-side fetching | 6 |
| 04 | App Router | App directory, layouts, loading UI, error handling, route groups | 6 |
| 05 | API Routes | What API routes are, creating them, dynamic API routes, middleware | 5 |
| 06 | Styling | CSS Modules, Tailwind CSS, global styles | 4 |
| 07 | Navigation | Link component, useRouter hook, programmatic navigation | 4 |
| 08 | Images & Fonts | next/image, next/font | 3 |
| 09 | Authentication | Auth concepts, NextAuth setup, protected routes | 4 |
| 10 | Deployment | Vercel deployment, environment variables, build optimization | 4 |
| 11 | Capstone Project | Full blog app: overview, setup, step-by-step build, final code | 5 |

**Total: 12 modules, 58 files.**

---

## 🧭 How to Navigate This Course

1. **Go in order.** Each module builds on the previous one. Module 02 assumes you understood Module 01.
2. **Start with each module's `README.md`.** It tells you what you will learn, the prerequisites, and the difficulty of each file.
3. **Read each concept file top to bottom.** Every file follows the same structure: a plain-English analogy first, then a deeper explanation, then code, a diagram, common mistakes, and interview questions.
4. **Type the code yourself.** Do not just read it. Copy-paste-run, then change something and see what breaks. That is how you actually learn.
5. **Use the navigation links** at the bottom of every file to move to the next topic.

---

## 💻 Local Setup Instructions

To read this course on your own computer:

```bash
# Step 1: Clone the repository (download all the course files to your machine)
git clone https://github.com/yourusername/nextjs-course.git

# Step 2: Move into the course folder
cd nextjs-course

# Step 3: Open the folder in your code editor (e.g., VS Code)
code .

# Step 4: Start reading from the root README, then go module by module:
#   00-setup/README.md  →  01-routing/README.md  →  ... and so on
```

Each `.md` (Markdown) file renders nicely on GitHub or in VS Code's Markdown preview (press `Ctrl+Shift+V` / `Cmd+Shift+V` in VS Code). The Mermaid diagrams render automatically on GitHub.

---

## 🎯 Interview Prep Track

Short on time and prepping for an interview? Read these high-impact files in this order. They contain the questions asked most often.

| Priority | File | Why It Matters |
|----------|------|----------------|
| 🔥 1 | [02-rendering/01-csr-vs-ssr-vs-ssg.md](./02-rendering/01-csr-vs-ssr-vs-ssg.md) | The #1 most-asked Next.js topic. Know CSR/SSR/SSG/ISR cold. |
| 🔥 2 | [02-rendering/05-server-vs-client-components.md](./02-rendering/05-server-vs-client-components.md) | App Router's biggest concept. Asked at every modern interview. |
| 🔥 3 | [01-routing/02-pages-vs-app-router.md](./01-routing/02-pages-vs-app-router.md) | "What's the difference between Pages and App Router?" — guaranteed question. |
| 🔥 4 | [03-data-fetching/01-fetch-in-server-components.md](./03-data-fetching/01-fetch-in-server-components.md) | How data fetching changed in Next.js 13+. |
| 🔥 5 | [00-setup/02-nextjs-vs-react.md](./00-setup/02-nextjs-vs-react.md) | "Why use Next.js over React?" — the warm-up question. |
| ⭐ 6 | [04-app-router/02-layouts.md](./04-app-router/02-layouts.md) | Layouts, partial rendering, and the component tree. |
| ⭐ 7 | [05-api-routes/04-middleware.md](./05-api-routes/04-middleware.md) | Edge middleware and request interception. |
| ⭐ 8 | [08-images-and-fonts/01-next-image.md](./08-images-and-fonts/01-next-image.md) | Performance and Core Web Vitals questions. |
| ⭐ 9 | [09-authentication/03-protected-routes.md](./09-authentication/03-protected-routes.md) | Full-stack auth flow questions. |
| ⭐ 10 | [10-deployment/03-build-optimization.md](./10-deployment/03-build-optimization.md) | Production and performance trade-offs. |

> 💡 **Tip:** Every concept file has exactly 5 interview questions tiered from beginner (Q1) to staff-level (Q5). Read the Q1–Q3 of every file for breadth, then deep-dive Q4–Q5 of the priority files above.

---

## 🏁 Ready?

Start here 👉 [**00-setup/README.md**](./00-setup/README.md)

Happy learning! 🎓
