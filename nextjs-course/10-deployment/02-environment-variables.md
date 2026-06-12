# Environment Variables

## 🤔 What is this? (Plain English First)

Environment variables are like the **secret ingredients in a recipe that you never write on the public recipe card**. The card (your code) says "add the secret sauce," but the actual recipe for that sauce stays in a locked box (a `.env` file or your host's settings) that customers never see.

---

## 🧠 The Simple Explanation

1. **Some values must stay secret.** API keys, database passwords, and auth secrets must never appear in your code or be visible to users. If they leak, attackers can abuse your accounts.

2. **Environment variables store these outside your code.** [An environment variable is a named value set in the environment your app runs in, not hardcoded in the source.] Your code reads them via `process.env.NAME`.

3. **Local development uses `.env.local`.** You put `MY_SECRET=abc123` in a `.env.local` file, which is gitignored so it never reaches GitHub.

4. **The `NEXT_PUBLIC_` rule is critical.** By default, env vars are server-only and never sent to the browser. To expose one to the browser, you must prefix it with `NEXT_PUBLIC_`. Anything with that prefix is *public* — never put secrets there.

5. **Production sets them in the host.** On Vercel, you add env vars in Project Settings. The locked box moves from your laptop to the hosting platform; the code stays the same.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Create React App | Next.js |
|-----------|------------------|---------|
| Public prefix | `REACT_APP_` | `NEXT_PUBLIC_` |
| Server-only secrets | Not possible (all client) | Yes — unprefixed vars stay server-side |
| Local file | `.env` | `.env.local` |
| Access in code | `process.env.REACT_APP_X` | `process.env.X` / `process.env.NEXT_PUBLIC_X` |
| Risk of leaking secrets | High (everything is client) | Low (server vars never shipped) |

```jsx
// ❌ CREATE REACT APP WAY (everything is client — secrets WILL leak)
// File: src/api.js
// In CRA, all env vars end up in the browser bundle. A "secret" here is exposed.
const KEY = process.env.REACT_APP_API_KEY;     // visible in the shipped JS!
fetch(`https://api.example.com/data?key=${KEY}`); // anyone can read KEY
```

```jsx
// ✅ NEXT.JS WAY (server-only secret stays safe)
// File: app/api/data/route.js  (runs ONLY on the server)
export async function GET() {
  // No NEXT_PUBLIC_ prefix => this stays on the server, never sent to the browser.
  const KEY = process.env.API_KEY;             // safe: server-only
  const res = await fetch(`https://api.example.com/data?key=${KEY}`);
  const data = await res.json();
  return Response.json(data);                  // browser only sees the result
}

// File: app/page.js (client-safe value)
// Only NEXT_PUBLIC_ vars are available in the browser — never put secrets here.
export default function Home() {
  const siteName = process.env.NEXT_PUBLIC_SITE_NAME; // public, safe to expose
  return <h1>Welcome to {siteName}</h1>;
}
```

**Why Next.js wins here:** In Create React App, every environment variable is bundled into the browser, so a "secret" key is actually public — a real security hole. Next.js keeps unprefixed variables strictly server-side; they are only readable in server components, API routes, and server code, never shipped to the browser. You expose only what you explicitly mark `NEXT_PUBLIC_`. This server/client separation lets you safely use real secrets.

---

## 💻 Running Code Example

A `.env.local` file plus server and client usage showing the public/private distinction.

```bash
# File: .env.local  (gitignored — never committed)
# Server-only secrets (NO prefix): readable only on the server.
DATABASE_URL=postgres://user:password@localhost:5432/mydb
STRIPE_SECRET_KEY=sk_test_secret_value_here

# Public values (NEXT_PUBLIC_ prefix): safe to expose in the browser.
NEXT_PUBLIC_SITE_NAME=My Awesome Store
NEXT_PUBLIC_ANALYTICS_ID=UA-12345
```

```jsx
// File: app/api/checkout/route.js
// Server-side: uses the SECRET key. This code never reaches the browser.
export async function POST(request) {
  const secret = process.env.STRIPE_SECRET_KEY;   // server-only secret
  // (Imagine calling Stripe here with the secret key.)
  if (!secret) {
    return Response.json({ error: "Missing key" }, { status: 500 });
  }
  // The browser only ever sees the response, never the key itself.
  return Response.json({ status: "checkout-created" });
}
```

```jsx
// File: app/page.js
// Client-visible: only NEXT_PUBLIC_ vars are available here.
export default function Home() {
  const siteName = process.env.NEXT_PUBLIC_SITE_NAME;   // OK: public
  const analyticsId = process.env.NEXT_PUBLIC_ANALYTICS_ID; // OK: public
  // NOTE: process.env.STRIPE_SECRET_KEY would be undefined here (server-only) — good!
  return (
    <main>
      <h1>{siteName}</h1>                              {/* shows "My Awesome Store" */}
      <p>Analytics ID: {analyticsId}</p>              {/* shows the public id */}
    </main>
  );
}
```

### 🖥️ What You Will See

The homepage displays "My Awesome Store" and the public analytics ID, because those use the `NEXT_PUBLIC_` prefix. If you tried to read `process.env.STRIPE_SECRET_KEY` in the client component, it would be `undefined` — Next.js deliberately keeps it server-only. The checkout API route, running on the server, can read the secret key and use it without ever exposing it to the browser. Inspecting the browser's JavaScript bundle confirms the secret key is nowhere in it.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Define env vars"] --> B{"Has NEXT_PUBLIC_ prefix?"}
    B -->|Yes| C["Inlined into browser bundle (PUBLIC)"]
    B -->|No| D["Available only on the server (PRIVATE)"]
    C --> E["Use for non-secret values: site name, public ids"]
    D --> F["Use for secrets: API keys, DB passwords"]
    G[".env.local locally"] -.gitignored.-> H["Set the same vars in Vercel for production"]
```

**Reading this diagram:** When you define an environment variable, the prefix decides its visibility. If it starts with `NEXT_PUBLIC_`, Next.js inlines it into the browser bundle — so it is public and must contain no secrets. If it has no such prefix, it stays server-only and is safe for real secrets like API keys. The bottom path notes that `.env.local` is used locally and gitignored, so for production you must re-enter the same variables in your host (Vercel) settings.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Putting a secret in a `NEXT_PUBLIC_` variable.
✅ **Fix:** Only use `NEXT_PUBLIC_` for non-sensitive values; keep secrets unprefixed.
💡 **Why:** `NEXT_PUBLIC_` variables are inlined into the browser bundle and visible to everyone, so a secret there is fully exposed.

❌ **Mistake:** Committing `.env.local` to Git.
✅ **Fix:** Ensure `.env.local` is in `.gitignore` and never commit it.
💡 **Why:** Committing secrets to a repo (especially a public one) leaks them permanently in Git history, even if later deleted.

❌ **Mistake:** Forgetting to set the variables in the production host.
✅ **Fix:** Add all required env vars in Vercel's Project Settings for each environment.
💡 **Why:** `.env.local` is not deployed, so the production app will have undefined values and break unless the host provides them.

---

## 🎯 Interview Questions & Answers

**Q1: How do environment variables work in Next.js?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Razorpay)*
✅ Answer: Next.js reads environment variables from `.env.local` (and other `.env` files) in development and from the hosting platform's settings in production, accessed via `process.env`. By default, variables are server-only and never sent to the browser, which keeps secrets safe. To expose a variable to client-side code you must prefix it with `NEXT_PUBLIC_`, which inlines it into the browser bundle. So the prefix is the explicit, deliberate boundary between private and public values.
💡 Bonus point to mention: Because `NEXT_PUBLIC_` values are inlined at build time, changing one requires a rebuild to take effect — they are not read dynamically at runtime in the browser.

**Q2: What is the significance of the `NEXT_PUBLIC_` prefix?**
🏢 *Asked at: Vercel*
✅ Answer: The `NEXT_PUBLIC_` prefix tells Next.js to include that variable in the client-side JavaScript bundle, making it readable in the browser. Variables without the prefix remain server-only and are stripped from client code entirely. This distinction is a security feature: it ensures secrets are not accidentally shipped to users, while letting you intentionally expose safe, non-sensitive values like a public site name or analytics id. The rule is simple: never put a secret behind `NEXT_PUBLIC_`.
💡 Bonus point to mention: A subtle gotcha is that the inlining happens at build time, so the value is baked into the bundle — rotating a public value requires a redeploy.

**Q3: How would you manage environment variables across development, preview, and production?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: I would keep local values in a gitignored `.env.local`, and set environment-specific values in the host (e.g., Vercel) per environment — development, preview, and production — so each environment uses appropriate services and secrets. Preview deployments would point at non-production resources to avoid affecting real data, and production would hold the live secrets. I would document required variables (often via a committed `.env.example` with placeholder values) so teammates know what to set. This separates concerns and prevents cross-environment leakage.
💡 Bonus point to mention: A committed `.env.example` with key names but no real values is a best practice — it documents required variables without exposing secrets.

**Q4: How do you keep secrets out of the client while still using them in a Next.js app?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I keep secrets unprefixed so they stay server-side, and I use them only in server contexts — server components, API routes, server actions, and middleware. When the client needs a result that requires a secret, the client calls my server endpoint, which uses the secret and returns only the necessary data. This proxy pattern means the secret never enters the browser bundle. I also ensure secrets are stored in the host's environment settings and never committed to Git.
💡 Bonus point to mention: This is the same proxy pattern used for third-party APIs with secret keys — the client talks to your server, your server talks to the secret-protected service.

**Q5: What are the security risks around environment variables, and how do you mitigate them?**
🏢 *Asked at: Google, Meta (staff/security-minded)*
✅ Answer: Risks include leaking secrets by prefixing them `NEXT_PUBLIC_`, committing `.env` files to Git (leaking them in history), exposing secrets in client bundles or logs, and using the same secrets across environments so one breach compromises all. Mitigations are strict naming discipline, gitignoring env files, storing secrets in the host's secret manager, using distinct secrets per environment, rotating leaked secrets immediately, and auditing the client bundle to confirm no secrets are present. Treating secrets as never-in-code is the guiding principle.
💡 Bonus point to mention: Once a secret is committed to Git it must be rotated, not just deleted, because it persists in history and anyone with repo access (or a public mirror) can recover it.

---

## 🔗 Navigation

⬅️ Previous: [01 — Vercel Deployment](./01-vercel-deployment.md)
➡️ Next: [03 — Build Optimization](./03-build-optimization.md)
🏠 Module Home: [10 — Deployment](./README.md)
