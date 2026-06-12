# What Are API Routes?

## 🤔 What is this? (Plain English First)

An API route is like having a **waiter and a chef in the same building**, but customers only ever see the waiter. The waiter (your page) takes the order to the kitchen (the API route / chef), who prepares the food (data) privately and hands it back. Customers never enter the kitchen — they just get the finished plate.

---

## 🧠 The Simple Explanation

1. **An API route is a mini backend built into your Next.js app.** [A backend is the part of an app that runs on a server: it talks to databases, hides secrets, and does work the browser should not.] Normally you would build a separate backend project; Next.js lets you put it right inside the same app.

2. **It responds to requests, not page views.** A page returns HTML to display. An API route returns *data* (usually JSON) or performs an action — like saving a form, charging a card, or sending an email.

3. **It runs only on the server.** The code never reaches the browser, so it is safe to use secret API keys, database passwords, and private logic there.

4. **In the App Router, you create a `route.js` file.** [An HTTP method is the type of request: GET to read, POST to create, etc.] Inside `route.js` you export functions named after HTTP methods (`GET`, `POST`, ...) that handle those request types.

5. **Your front end calls it like any API.** Your pages or client components `fetch("/api/...")` to talk to your own backend — same-origin, no separate server to deploy.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js API routes |
|-----------|-------------|--------------------|
| Backend | Separate server project | Built into the same app |
| Deployment | Two deployments (front + back) | One deployment |
| Secrets (API keys) | Need a backend to hide them | Safe in API routes |
| Calling it | Cross-origin to your server | Same-origin `/api/...` |
| Setup | Configure Express/Node separately | Create a `route.js` file |

```js
// ❌ REACT WAY (separate backend server)
// File: server/index.js  (a whole separate Express project you deploy on its own)
const express = require("express");          // a separate framework
const app = express();

app.get("/api/health", (req, res) => {       // define an endpoint
  res.json({ status: "ok" });                // return JSON
});

app.listen(4000);                             // runs on a different port/host
// Your React app must call http://localhost:4000/api/health (cross-origin).
```

```js
// ✅ NEXT.JS WAY (API route inside the same app)
// File: app/api/health/route.js
// Export a GET function — Next.js serves it at /api/health automatically.
export async function GET() {
  // Return JSON using the Web standard Response object.
  return Response.json({ status: "ok" });    // available at /api/health
}
// Your pages call /api/health (same origin) — no separate server to run.
```

**Why Next.js wins here:** With plain React you must build, run, and deploy a separate backend, then deal with cross-origin requests and two codebases. Next.js API routes live in the same project — create a `route.js`, export a method handler, and it is instantly available at a same-origin URL. One repo, one deployment, secrets stay safe, and no CORS headaches.

---

## 💻 Running Code Example

A simple "quote of the day" API route and a page that consumes it.

```js
// File: app/api/quote/route.js
// A GET handler that returns a random motivational quote as JSON.
export async function GET() {
  const quotes = [                                   // a small in-memory list
    "Ship early, ship often.",
    "Make it work, then make it fast.",
    "The best code is no code.",
  ];
  // Pick a random quote from the array.
  const quote = quotes[Math.floor(Math.random() * quotes.length)];
  // Respond with JSON. Status defaults to 200 (OK).
  return Response.json({ quote });                   // served at /api/quote
}
```

```jsx
// File: app/quote/page.js
// A server component that calls our own API route and shows the quote.
export default async function QuotePage() {
  // Use an absolute path; in a server component we can fetch our own route.
  const res = await fetch("http://localhost:3000/api/quote", {
    cache: "no-store",                               // always get a fresh quote
  });
  const data = await res.json();                     // { quote: "..." }
  return (
    <main>
      <h1>💬 Quote of the Day</h1>
      <blockquote>{data.quote}</blockquote>           {/* show the quote */}
    </main>
  );
}
```

### 🖥️ What You Will See

- Visiting `/api/quote` directly in the browser shows raw JSON like `{"quote":"Ship early, ship often."}`.
- Visiting `/quote` shows "💬 Quote of the Day" with a quote displayed in a styled blockquote.
- Reloading `/quote` shows a different random quote each time, because the page fetches the API route fresh on every request.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant Page as Page / Browser
    participant API as API Route (route.js)
    participant Secret as Secrets / DB

    Page->>API: fetch("/api/quote")
    API->>Secret: (optionally) read DB or use API key
    Secret-->>API: data
    API-->>Page: JSON response
    Note over API,Secret: This runs on the SERVER only — secrets never reach the browser
```

**Reading this diagram:** The page (or browser) calls the API route via `fetch`. The API route, running on the server, can optionally talk to a database or use secret keys, gets the data, and returns a JSON response to the page. The note emphasizes the security boundary: everything inside the API route runs server-side, so credentials and private logic never get exposed to the browser. The waiter (page) talks to the chef (API route); the customer never sees the kitchen.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Putting secret API keys directly in client components.
✅ **Fix:** Keep secrets in API routes (server-side) and call those routes from the client.
💡 **Why:** Client code ships to the browser, so any secret there is publicly visible; API route code stays on the server.

❌ **Mistake:** Naming the file `api.js` or `index.js` instead of `route.js`.
✅ **Fix:** Use the reserved name `route.js` in the App Router to define an API endpoint.
💡 **Why:** Next.js only treats `route.js` as an API handler; other names are not recognized as endpoints.

❌ **Mistake:** Having both a `page.js` and a `route.js` in the same folder.
✅ **Fix:** A single segment is either a page or an API route — separate them into different paths.
💡 **Why:** They conflict because both try to handle the same URL, so Next.js cannot decide what to serve.

---

## 🎯 Interview Questions & Answers

**Q1: What are API routes in Next.js?**
🏢 *Asked at: commonly asked in mid frontend/full-stack interviews (Razorpay, Freshworks)*
✅ Answer: API routes let you build backend HTTP endpoints inside your Next.js project without a separate server. In the App Router you create a `route.js` file and export functions named after HTTP methods like `GET` and `POST`; Next.js serves them at the corresponding URL. They run only on the server, so they can safely use secrets and talk to databases, and they return data (typically JSON) rather than HTML. This unifies frontend and backend into one codebase and one deployment.
💡 Bonus point to mention: Because they run server-side and share the project, API routes avoid CORS issues for same-origin calls and let you colocate backend logic with the features that use it.

**Q2: Where does API route code run, and why does that matter for security?**
🏢 *Asked at: Vercel*
✅ Answer: API route code runs exclusively on the server (Node.js or the Edge runtime), never in the browser, so it is never bundled into client JavaScript. This matters because it means you can safely store and use secret API keys, database credentials, and private business logic there without exposing them. The browser only ever sees the response the route chooses to return, not the code or secrets used to produce it. This server/client boundary is the core security guarantee.
💡 Bonus point to mention: This is why the recommended pattern for third-party APIs with secret keys is to proxy them through your own API route rather than calling them directly from the client.

**Q3: When should you use an API route versus fetching directly in a server component?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Fetch directly in a server component when you only need data to render a page, since that avoids an extra hop. Use an API route when you need a reusable endpoint callable from multiple clients (your pages, client components, mobile apps, webhooks), when handling mutations like form submissions, or when you must expose a stable HTTP contract. The rule of thumb is: data for rendering → server component fetch; reusable endpoint or actions → API route.
💡 Bonus point to mention: For mutations triggered by user interaction, server actions are now an alternative to API routes, though API routes remain the right choice for public or third-party-consumable endpoints.

**Q4: How would you safely integrate a third-party paid API (with a secret key) into a Next.js app?**
🏢 *Asked at: Stripe, Razorpay (senior)*
✅ Answer: I would create an API route that holds the secret key in a server-side environment variable and makes the third-party call from the server, returning only the needed data to the client. The browser calls my own `/api/...` endpoint, never the third party directly, so the key is never exposed. I would add input validation, rate limiting, and caching in the route to control cost and abuse. This proxy pattern protects the secret and gives me a control point for security and quotas.
💡 Bonus point to mention: Caching the third-party response in the route (or with ISR) reduces paid API calls and latency, which is both a cost and performance win.

**Q5: What are the limitations and considerations of using Next.js API routes as your backend?**
🏢 *Asked at: Google, Meta (staff/full-stack)*
✅ Answer: API routes are great for app-specific endpoints but are coupled to the Next.js deployment lifecycle and runtime, so for large, independently-scaled, or polyglot backends a dedicated service may be better. Serverless execution can impose cold starts, execution time limits, and statelessness, which complicates long-running jobs or persistent connections. You also need to consider runtime choice (Node vs Edge) based on the APIs you use. The trade-off is convenience and colocation versus the flexibility and scalability of a separate backend.
💡 Bonus point to mention: The Edge runtime is fast and globally distributed but lacks full Node APIs, so choosing between Edge and Node per route is a real architectural decision for production endpoints.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — Creating API Routes](./02-creating-api-routes.md)
🏠 Module Home: [05 — API Routes](./README.md)
