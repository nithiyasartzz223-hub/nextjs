# Module 03 — Data Fetching

This module shows how to get data (from APIs and databases) into your pages. You will learn the modern App Router way (`fetch` in server components) and the older Pages Router functions (`getStaticProps`, `getServerSideProps`, `getStaticPaths`), plus client-side fetching with `useEffect` and SWR.

---

## ✅ Prerequisites

Before starting this module, you should have completed:

- **Module 02** — you understand server vs client components and the rendering strategies.
- Basic JavaScript including `async`/`await` and what JSON is.

---

## 📂 Files in This Module

| File | Topic | Est. Read Time | Difficulty |
|------|-------|----------------|------------|
| [01-fetch-in-server-components.md](./01-fetch-in-server-components.md) | The modern App Router way | 12 min | Beginner |
| [02-getStaticProps.md](./02-getStaticProps.md) | Pages Router build-time data | 12 min | Intermediate |
| [03-getServerSideProps.md](./03-getServerSideProps.md) | Pages Router per-request data | 12 min | Intermediate |
| [04-getStaticPaths.md](./04-getStaticPaths.md) | Pre-building dynamic pages | 12 min | Intermediate |
| [05-client-side-fetching.md](./05-client-side-fetching.md) | useEffect + fetch, and SWR | 14 min | Intermediate |

---

## 🔑 Key Takeaways

After this module, you will be able to:

- Fetch data directly inside an async server component.
- Understand the older `getStaticProps`/`getServerSideProps`/`getStaticPaths` functions for interviews and legacy code.
- Decide when data should be fetched on the server vs the client.
- Use SWR for client-side fetching with caching and revalidation.
- Map each fetching method to a rendering strategy (SSG, SSR, CSR).

---

## 🔗 Files

- [01 — Fetch in Server Components](./01-fetch-in-server-components.md)
- [02 — getStaticProps](./02-getStaticProps.md)
- [03 — getServerSideProps](./03-getServerSideProps.md)
- [04 — getStaticPaths](./04-getStaticPaths.md)
- [05 — Client-Side Fetching](./05-client-side-fetching.md)

---

⬅️ Previous: [Module 02 — Rendering](../02-rendering/README.md)
➡️ Next: [01 — Fetch in Server Components](./01-fetch-in-server-components.md)
