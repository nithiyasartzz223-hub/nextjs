# Module 11 — Capstone Project: Full Blog Application

This is where everything comes together. You will build a complete, deployable blog application using every concept from this course — routing, SSG, dynamic routes, layouts, an API route, images, Tailwind styling, loading and error states, and deployment to Vercel.

---

## ✅ Prerequisites

Before starting this module, you should have completed **Modules 00–10**. You will use:

- File-based and dynamic routing (Module 01)
- SSG and `generateStaticParams` (Modules 02–03)
- Layouts, `loading.tsx`, `error.tsx` (Module 04)
- An API route for the contact form (Module 05)
- Tailwind CSS (Module 06)
- `next/link` navigation (Module 07)
- `next/image` thumbnails (Module 08)
- Vercel deployment (Module 10)

---

## 🏗️ What You Will Build

A blog application with:

1. **Home page** — list of all blog posts, fetched at build time (SSG).
2. **Post page** — dynamic route `[slug]` with full content (SSG + `generateStaticParams`).
3. **About page** — a static page.
4. **Contact API** — `POST /api/contact` that logs submissions to the console.
5. **Navigation** — a persistent layout with a Navbar using `next/link`.
6. **Images** — `next/image` for post thumbnails.
7. **Styling** — Tailwind CSS throughout.
8. **Loading states** — `loading.tsx` for the post pages.
9. **Error handling** — `error.tsx` for the post pages.
10. **Deployment** — step-by-step Vercel deployment.

---

## 📂 Files in This Module

| File | Topic | Est. Read Time | Difficulty |
|------|-------|----------------|------------|
| [01-project-overview.md](./01-project-overview.md) | Features, folder structure, architecture | 12 min | Intermediate |
| [02-project-setup.md](./02-project-setup.md) | Create the project and install dependencies | 12 min | Intermediate |
| [03-building-step-by-step.md](./03-building-step-by-step.md) | Build every feature in order | 25 min | Intermediate |
| [04-final-code.md](./04-final-code.md) | The complete final code of every file | 20 min | Intermediate |

---

## 🔑 Key Takeaways

After this module, you will be able to:

- Combine all course concepts into one real, working application.
- Structure a production-style Next.js App Router project.
- Make informed rendering choices (why SSG for a blog).
- Deploy a complete app to Vercel.
- Explain your architecture decisions in an interview.

---

## 🔗 Files

- [01 — Project Overview](./01-project-overview.md)
- [02 — Project Setup](./02-project-setup.md)
- [03 — Building Step by Step](./03-building-step-by-step.md)
- [04 — Final Code](./04-final-code.md)

---

⬅️ Previous: [Module 10 — Deployment](../10-deployment/README.md)
➡️ Next: [01 — Project Overview](./01-project-overview.md)
