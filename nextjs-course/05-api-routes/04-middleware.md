# Middleware

## 🤔 What is this? (Plain English First)

Middleware is like a **security guard at a building's main entrance**. Before anyone reaches any floor or office, the guard checks their badge. If the badge is valid, the guard waves them through; if not, the guard redirects them to the front desk. Middleware checks every request *before* it reaches your pages or API routes.

---

## 🧠 The Simple Explanation

1. **Middleware runs before the request reaches its destination.** Every matching request passes through your middleware function first, giving you a chance to inspect, redirect, rewrite, or allow it.

2. **It lives in one file at the project root.** You create `middleware.js` (or `.ts`) at the root, export a function named `middleware`, and optionally a `config` to choose which paths it applies to.

3. **Common jobs:** checking authentication (is the user logged in?), redirecting (send `/old` to `/new`), rewriting (show different content for the same URL), and setting headers or cookies.

4. **It runs on the Edge.** [The Edge is a network of servers close to users worldwide, so middleware runs fast and globally — but with a limited set of APIs, no full Node.js.]

5. **It returns a response decision.** Call `NextResponse.next()` to let the request continue, `NextResponse.redirect(url)` to send the user elsewhere, or `NextResponse.rewrite(url)` to serve different content without changing the URL.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React + Express | Next.js middleware |
|-----------|------------------------|--------------------|
| Where it runs | On your Node server | On the Edge, globally |
| Setup | `app.use(fn)` per server | One `middleware.js` at root |
| Scope control | Mount paths manually | `config.matcher` patterns |
| Runs before | Your route handlers | Pages AND API routes |
| Typical use | Auth, logging | Auth, redirects, rewrites, headers |

```js
// ❌ REACT WAY (Express middleware)
// File: server/index.js
const express = require("express");
const app = express();

// This middleware runs before route handlers on this server.
app.use((req, res, next) => {
  const token = req.headers.authorization;     // check a token
  if (!token) {
    return res.redirect("/login");             // block unauthenticated
  }
  next();                                       // allow the request to continue
});
```

```js
// ✅ NEXT.JS WAY
// File: middleware.js  (at the project root)
import { NextResponse } from "next/server";    // helper for responses

export function middleware(request) {
  // Read a cookie to check if the user is logged in.
  const isLoggedIn = request.cookies.get("session");
  if (!isLoggedIn) {
    // Redirect unauthenticated users to /login.
    return NextResponse.redirect(new URL("/login", request.url));
  }
  // Otherwise, let the request continue to its destination.
  return NextResponse.next();
}

// Only run this middleware for dashboard routes.
export const config = {
  matcher: ["/dashboard/:path*"],              // protect everything under /dashboard
};
```

**Why Next.js wins here:** Express middleware runs only on your single server and you wire path scoping by hand. Next.js middleware lives in one root file, runs globally on the Edge (low latency for users everywhere), automatically applies to both pages and API routes, and uses a declarative `matcher` to target exactly the paths you want. It is centralized, fast, and easy to scope.

---

## 💻 Running Code Example

Middleware that protects the dashboard, redirects an old URL, and adds a custom header.

```js
// File: middleware.js  (project root)
import { NextResponse } from "next/server";

export function middleware(request) {
  const { pathname } = request.nextUrl;          // the requested path

  // 1) Redirect an old marketing URL to the new one.
  if (pathname === "/old-pricing") {
    return NextResponse.redirect(new URL("/pricing", request.url));
  }

  // 2) Protect the dashboard: require a "session" cookie.
  if (pathname.startsWith("/dashboard")) {
    const session = request.cookies.get("session");
    if (!session) {
      // Send unauthenticated users to login, remembering where they wanted to go.
      const loginUrl = new URL("/login", request.url);
      loginUrl.searchParams.set("from", pathname); // so we can return them later
      return NextResponse.redirect(loginUrl);
    }
  }

  // 3) For all allowed requests, continue and add a custom header.
  const response = NextResponse.next();          // let the request proceed
  response.headers.set("x-powered-by", "Next.js Course"); // demo header
  return response;
}

// Apply middleware only to these paths (skip static files for performance).
export const config = {
  matcher: ["/old-pricing", "/dashboard/:path*"],
};
```

### 🖥️ What You Will See

- Visiting `/old-pricing` instantly redirects the browser to `/pricing`.
- Visiting `/dashboard` (or any sub-path) without a `session` cookie redirects to `/login?from=/dashboard`. With the cookie present, the dashboard loads normally.
- For allowed requests, inspecting the network response headers (in browser dev tools) shows the custom `x-powered-by: Next.js Course` header added by the middleware.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    Req["Incoming request"] --> MW["middleware.js runs first"]
    MW --> Check{"Decision"}
    Check -->|Not allowed| Redirect["NextResponse.redirect(/login)"]
    Check -->|Rewrite| Rewrite["NextResponse.rewrite(otherUrl)"]
    Check -->|Allowed| Next["NextResponse.next() -> reach page/API"]
    Next --> Dest["Page or API route handles it"]
```

**Reading this diagram:** Every matching request hits `middleware.js` *before* anything else. The middleware makes a decision: if the request is not allowed (e.g., not logged in), it redirects; if it should show different content, it rewrites; if it is allowed, it calls `next()` and the request proceeds to the actual page or API route. The middleware is the gatekeeper — nothing reaches the destination without passing through it first.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Putting `middleware.js` in a subfolder instead of the project root.
✅ **Fix:** Place it at the root of the project (next to `app/` or `src/`).
💡 **Why:** Next.js only recognizes a single middleware file at the root; elsewhere it is ignored entirely.

❌ **Mistake:** Running heavy logic or using full Node APIs in middleware.
✅ **Fix:** Keep middleware lightweight; use the Edge-compatible APIs only.
💡 **Why:** Middleware runs on every matching request at the Edge, so slow code or unsupported Node modules degrade performance or fail.

❌ **Mistake:** Forgetting the `matcher`, so middleware runs on every request including static assets.
✅ **Fix:** Define `config.matcher` to scope middleware to the paths that need it.
💡 **Why:** Running on every asset wastes Edge invocations and slows the whole site for no benefit.

---

## 🎯 Interview Questions & Answers

**Q1: What is middleware in Next.js and what is it used for?**
🏢 *Asked at: commonly asked in mid full-stack interviews (Razorpay, Freshworks)*
✅ Answer: Middleware is code that runs before a request reaches a page or API route, defined in a single `middleware.js` file at the project root. It can inspect the request and then redirect, rewrite, allow it through with `NextResponse.next()`, or modify headers and cookies. Common uses are authentication checks, redirects for moved URLs, A/B testing rewrites, localization, and adding security headers. A `config.matcher` controls which paths it applies to. It runs on the Edge for low latency.
💡 Bonus point to mention: Because it runs at the Edge before rendering, middleware is ideal for fast auth gating and geo-based routing without invoking your full application.

**Q2: How does middleware execute, and what runtime constraints does it have?**
🏢 *Asked at: Vercel*
✅ Answer: Middleware runs on the Edge runtime, geographically close to the user, on every request matching the `matcher` configuration, before routing to the page or API handler. Because it is Edge-based, it has a limited API surface — no full Node.js modules, no filesystem access, and it must be fast since it is in the critical request path. It returns a `NextResponse` indicating whether to continue, redirect, or rewrite. These constraints keep it lightweight and globally performant.
💡 Bonus point to mention: Edge execution means you cannot use heavy libraries or long-running operations there, so token verification should use Edge-compatible crypto rather than Node-only modules.

**Q3: What is the difference between redirect and rewrite in middleware?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: A redirect changes the URL the browser sees — it sends an HTTP redirect so the user's address bar updates to the new location, used for moved pages or auth gating. A rewrite keeps the URL the same but serves content from a different path internally — the user sees the original URL while different content is returned, used for A/B tests, localization, or proxying. The key difference is visibility: redirect changes the URL, rewrite is invisible to the user.
💡 Bonus point to mention: Rewrites are great for masking internal structure (e.g., serving `/blog/post` from a CMS-backed route) without exposing implementation in the URL.

**Q4: How would you implement authentication gating for a protected section using middleware?**
🏢 *Asked at: Stripe, Razorpay (senior)*
✅ Answer: I would add `middleware.js` with a `matcher` targeting the protected paths (e.g., `/dashboard/:path*`), read the session token from cookies, and verify it using Edge-compatible logic. If invalid or missing, I would redirect to `/login` with a `from` query param to return the user after login; if valid, I would call `NextResponse.next()`. I would keep verification lightweight, avoid heavy DB calls in the Edge path, and treat middleware as a first gate complemented by server-side checks in the protected handlers. This gives fast, centralized protection.
💡 Bonus point to mention: Middleware should be a first line of defense, not the only one — sensitive operations must still re-verify authorization server-side, since middleware can be bypassed if misconfigured.

**Q5: What are the limitations and risks of relying on middleware, and how do you mitigate them?**
🏢 *Asked at: Google, Meta (staff/full-stack)*
✅ Answer: Middleware runs on every matched request, so poor matcher scoping or heavy logic adds latency to the whole site; the Edge runtime lacks full Node APIs, limiting what you can do; and treating middleware as the sole security layer is risky because it can be misconfigured or bypassed. Mitigations are precise `matcher` patterns, keeping middleware fast and Edge-compatible, caching verification where possible, and enforcing authorization again at the data/handler layer. The trade-off is global speed and centralization versus runtime limits and the danger of over-reliance.
💡 Bonus point to mention: A common production pitfall is doing token revocation checks against a database in middleware; since that is slow and Edge-limited, teams often use short-lived signed tokens verified statelessly at the Edge and revalidated less frequently server-side.

---

## 🔗 Navigation

⬅️ Previous: [03 — Dynamic API Routes](./03-dynamic-api-routes.md)
➡️ Next: [Module 06 — Styling](../06-styling/README.md)
🏠 Module Home: [05 — API Routes](./README.md)
