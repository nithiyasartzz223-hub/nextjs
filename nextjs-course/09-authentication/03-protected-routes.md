# Protected Routes

## 🤔 What is this? (Plain English First)

Protecting a route is like having **two layers of building security**: a guard at the main lobby who checks everyone entering a whole wing (middleware), and a second check at the specific locked office door (component-level check). You use the lobby guard for broad gating and the door lock for precise, per-room control.

---

## 🧠 The Simple Explanation

1. **A protected route requires login (and maybe a role).** Pages like `/dashboard` should only be reachable by authenticated users. Unauthenticated visitors must be redirected to login.

2. **Method 1: Middleware (the lobby guard).** Middleware runs *before* a request reaches the page and can redirect unauthenticated users. It is great for protecting a whole section by URL prefix (e.g., everything under `/dashboard`).

3. **Method 2: Component-level check (the office door).** Inside a server component you read the session and `redirect()` if it is missing. This gives precise, per-page control and access to the actual user object for authorization (role checks).

4. **They complement each other.** Middleware is a fast, broad first gate; component checks are precise and can enforce fine-grained permissions and fetch user-specific data. Real apps often use both.

5. **Always enforce on the server.** Whichever method, the check must run server-side so it cannot be bypassed by the user.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js |
|-----------|-------------|---------|
| Broad section protection | Client wrapper (bypassable) | Middleware (server, by URL) |
| Per-page protection | Client redirect in effect | Server component `redirect()` |
| Access to verified user | Client token (unsafe) | `getServerSession` (safe) |
| When the check runs | After page loads | Before content is sent |
| Role/permission checks | Client logic | Server-side, authoritative |

```jsx
// ❌ REACT WAY (client wrapper — bypassable)
// File: src/RequireAuth.jsx
import { useEffect } from "react";

export default function RequireAuth({ children }) {
  useEffect(() => {
    const token = localStorage.getItem("token");
    if (!token) window.location.href = "/login"; // runs AFTER the page renders
  }, []);
  return children;                                // protected UI already in the browser
}
```

```js
// ✅ NEXT.JS WAY (middleware — server, before the page)
// File: middleware.js
import { NextResponse } from "next/server";

export function middleware(request) {
  const session = request.cookies.get("next-auth.session-token") // session cookie
    || request.cookies.get("__Secure-next-auth.session-token");  // secure cookie name
  if (!session) {
    // Redirect to login before the protected page is ever rendered.
    const url = new URL("/login", request.url);
    url.searchParams.set("from", request.nextUrl.pathname);
    return NextResponse.redirect(url);
  }
  return NextResponse.next();                       // allow authenticated users
}

export const config = { matcher: ["/dashboard/:path*"] }; // protect the whole section
```

**Why Next.js wins here:** The React wrapper checks auth only after the protected page has already loaded in the browser, and the redirect can be bypassed. Next.js middleware runs on the server *before* the page is generated, so unauthenticated users never receive the protected content at all. Combined with server-component checks for fine-grained role logic, you get protection that is both broad and precise — and impossible to bypass from the client.

---

## 💻 Running Code Example

Both layers together: middleware guards the whole `/dashboard`, and a page adds a role check.

```js
// File: middleware.js
// LAYER 1: broad gate — require a session for everything under /dashboard.
import { NextResponse } from "next/server";

export function middleware(request) {
  // Check for a NextAuth session cookie (name differs in dev vs https prod).
  const hasSession =
    request.cookies.has("next-auth.session-token") ||
    request.cookies.has("__Secure-next-auth.session-token");

  if (!hasSession) {
    const loginUrl = new URL("/login", request.url);
    loginUrl.searchParams.set("from", request.nextUrl.pathname); // return after login
    return NextResponse.redirect(loginUrl);
  }
  return NextResponse.next(); // session present -> continue
}

// Only run middleware for dashboard routes (skip everything else for speed).
export const config = { matcher: ["/dashboard/:path*"] };
```

```jsx
// File: app/dashboard/admin/page.js
// LAYER 2: precise gate — require login AND an "admin" role.
import { redirect } from "next/navigation";
import { getServerSession } from "next-auth";
import { authOptions } from "../../api/auth/[...nextauth]/route";

export default async function AdminPage() {
  // Read the verified session on the server.
  const session = await getServerSession(authOptions);

  // Authentication: middleware already gated this, but we double-check here too.
  if (!session) {
    redirect("/login?from=/dashboard/admin");
  }

  // Authorization: only admins may proceed.
  if (session.user.role !== "admin") {
    return (
      <main>
        <h1>403 — Admins only</h1>
        <p>You are signed in, but this page requires the admin role.</p>
      </main>
    );
  }

  return (
    <main>
      <h1>🛡️ Admin Dashboard</h1>
      <p>Welcome, {session.user.email}.</p>
    </main>
  );
}
```

```jsx
// File: app/dashboard/page.js
// A normal dashboard page — middleware already ensured the user is logged in.
import { getServerSession } from "next-auth";
import { authOptions } from "../api/auth/[...nextauth]/route";

export default async function Dashboard() {
  const session = await getServerSession(authOptions); // safe to use here
  return <h1>📊 Welcome to your dashboard, {session?.user?.email}!</h1>;
}
```

### 🖥️ What You Will See

- A logged-out user visiting any `/dashboard` URL is redirected to `/login?from=...` by the middleware — the protected page never renders.
- A logged-in non-admin can see `/dashboard` normally but gets "403 — Admins only" at `/dashboard/admin`.
- A logged-in admin sees the "🛡️ Admin Dashboard" with their email.

The middleware provides the broad gate; the component-level check adds precise role-based authorization.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Request /dashboard/admin"] --> M["Middleware runs first"]
    M --> M1{"Has session cookie?"}
    M1 -->|No| L["Redirect to /login"]
    M1 -->|Yes| P["Page server component runs"]
    P --> P1{"session.user.role == admin?"}
    P1 -->|No| F["Show 403 Forbidden"]
    P1 -->|Yes| C["Render admin content"]
```

**Reading this diagram:** A request for `/dashboard/admin` first passes through middleware (the broad gate), which checks for a session cookie and redirects to login if absent. If a session exists, the request reaches the page's server component, which performs the precise authorization check — is the user an admin? If not, it shows a 403; if so, it renders the admin content. The two stacked checks (middleware then component) show the layered defense: coarse gating first, fine-grained permission second.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Relying only on middleware and skipping authorization (role) checks in the page.
✅ **Fix:** Use middleware for authentication gating and component/server checks for fine-grained authorization.
💡 **Why:** Middleware typically verifies "logged in," not "allowed"; role checks need the actual user object available in the server component.

❌ **Mistake:** Protecting routes only with a client-side check.
✅ **Fix:** Always verify the session on the server (middleware or `getServerSession`).
💡 **Why:** Client checks run after content is sent and can be bypassed, so they cannot truly protect anything.

❌ **Mistake:** Forgetting to also protect the API routes/data, only protecting the page UI.
✅ **Fix:** Enforce auth on every protected API route and data fetch too.
💡 **Why:** A user can call the API directly; protecting only the page leaves the underlying data exposed.

---

## 🎯 Interview Questions & Answers

**Q1: What are the ways to protect routes in Next.js, and how do they differ?**
🏢 *Asked at: commonly asked in mid full-stack interviews (Razorpay, Freshworks)*
✅ Answer: The two main approaches are middleware and component-level (server) checks. Middleware runs before a request reaches a route and is ideal for broad, URL-prefix-based gating like protecting all of `/dashboard`, redirecting unauthenticated users before any content is generated. Component-level checks use `getServerSession` inside a server component and `redirect()` when unauthorized, giving precise per-page control and access to the user object for role-based authorization. Middleware is the coarse first gate; component checks are the fine-grained second gate, and robust apps use both.
💡 Bonus point to mention: Whichever approach, the check must be server-side and protected data/APIs must be guarded too, since protecting only the page UI leaves the underlying endpoints exposed.

**Q2: Why is middleware a good place for authentication but not always for authorization?**
🏢 *Asked at: Vercel*
✅ Answer: Middleware runs at the edge before rendering, so it efficiently performs a fast, coarse check like "is there a valid session?" and redirects early, which is perfect for authentication gating across a section. However, fine-grained authorization often needs the full user object, database lookups, or per-resource ownership checks that are heavy or unavailable in the limited Edge runtime. So authentication (presence of a session) fits middleware, while authorization (specific permissions) is better enforced in server components or the data layer where richer context exists. It is about runtime capability and the granularity of the check.
💡 Bonus point to mention: Doing database role lookups in middleware also adds latency to every matched request, so pushing authorization to the page/data layer keeps the Edge gate fast.

**Q3: How do you protect both a page and its underlying data/API?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: I would verify the session in the page (server component) to gate the UI, and independently verify it in every API route or server action that serves or mutates the data, because the API can be called directly regardless of the UI. Centralizing the check in a reusable helper ensures consistency. This way, even if someone bypasses the page and hits the endpoint directly, the data remains protected. Protection must live at the data boundary, not just the presentation layer.
💡 Bonus point to mention: This prevents the broken-access-control class of bugs, where the page hides data but the API still returns it to anyone who requests it.

**Q4: How would you implement "redirect to originally requested page after login"?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: When middleware or a server check redirects an unauthenticated user to `/login`, I would append the originally requested path as a query parameter, e.g. `/login?from=/dashboard/admin`. After a successful login, I would read that `from` value and redirect the user there, validating it is a safe internal path to avoid open-redirect vulnerabilities. This preserves the user's intent and gives a smooth experience. The key security detail is validating the redirect target.
💡 Bonus point to mention: Validating the `from` parameter against allowed internal routes prevents open-redirect attacks, where a crafted `from` could send users to a malicious external site after login.

**Q5: What are the security pitfalls of route protection, and how do you mitigate them?**
🏢 *Asked at: Google, Meta (staff/security-minded)*
✅ Answer: Pitfalls include protecting only the UI while leaving APIs open (broken access control), relying on client-side checks that can be bypassed, open redirects via unvalidated return URLs, missing per-resource ownership checks (IDOR), and stale permissions in long-lived tokens. Mitigations are enforcing auth/authorization server-side on every route and data access, validating redirect targets, checking ownership not just authentication, using secure cookies, and keeping sessions revocable or short-lived. Layered, server-enforced defense in depth is the principle. No single client check is ever sufficient.
💡 Bonus point to mention: Combining middleware (coarse, fast) with server-component and data-layer checks (fine, authoritative) is the defense-in-depth pattern that withstands a single layer being misconfigured or bypassed.

---

## 🔗 Navigation

⬅️ Previous: [02 — NextAuth Setup](./02-nextauth-setup.md)
➡️ Next: [Module 10 — Deployment](../10-deployment/README.md)
🏠 Module Home: [09 — Authentication](./README.md)
