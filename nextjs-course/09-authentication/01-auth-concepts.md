# Authentication Concepts

## 🤔 What is this? (Plain English First)

Think of a fancy club. **Authentication** is showing your ID at the door to prove *who you are* — the bouncer confirms you are really "Asha." **Authorization** is what your ID *lets you do* once inside — your wristband says "VIP," so you may enter the VIP room while others cannot. Authentication = who you are; authorization = what you are allowed to do.

---

## 🧠 The Simple Explanation

1. **Authentication answers "who are you?"** [Authentication is verifying identity — confirming the user is who they claim to be, usually via a password, a login with Google/GitHub, or a code.] If it fails, the user is a stranger.

2. **Authorization answers "what may you do?"** [Authorization is checking permissions — deciding which actions or pages an already-identified user is allowed to access.] An authenticated user might still be forbidden from the admin page.

3. **They happen in order.** First authenticate (prove identity), then authorize (check permissions). You cannot check what someone is allowed to do until you know who they are.

4. **Sessions and tokens carry identity.** [A session is a record that "this browser is logged in as Asha," usually tracked with a cookie. A token is a signed string that proves identity on each request.] After login, the app remembers you via one of these so you do not log in on every click.

5. **Both are server concerns.** Identity and permissions must be verified on the server, because anything checked only in the browser can be tampered with by the user.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React (client-only) | Next.js (server + client) |
|-----------|---------------------------|---------------------------|
| Where identity is verified | Often only in browser (unsafe) | On the server (safe) |
| Session storage | Manual (localStorage, risky) | HTTP-only cookies via libraries |
| Protecting a page | Client redirect (bypassable) | Server checks + middleware |
| Token handling | Exposed in client code | Kept server-side |
| Library | Roll your own / many choices | NextAuth.js (Auth.js) built for it |

```jsx
// ❌ REACT WAY (client-only check — INSECURE for real protection)
// File: src/AdminPage.jsx
import { useEffect, useState } from "react";

export default function AdminPage() {
  const [user, setUser] = useState(null);
  useEffect(() => {
    // Reading a token from localStorage in the browser — visible/editable by user.
    const token = localStorage.getItem("token");
    if (!token) window.location.href = "/login"; // a client redirect can be bypassed
    // ...decode token in the browser...
  }, []);
  return <h1>Admin Panel</h1>;                    // content was already sent to browser
}
```

```jsx
// ✅ NEXT.JS WAY (server-side verification — SECURE)
// File: app/admin/page.js
import { redirect } from "next/navigation";
import { getServerSession } from "next-auth";     // read the session on the server
import { authOptions } from "../api/auth/[...nextauth]/route";

export default async function AdminPage() {
  const session = await getServerSession(authOptions); // verified on the server
  if (!session) {
    redirect("/login");                            // protected content never sent
  }
  // Authorization check: only admins may view this.
  if (session.user.role !== "admin") {
    redirect("/");                                  // authenticated but not authorized
  }
  return <h1>Admin Panel</h1>;
}
```

**Why Next.js wins here:** A purely client-side check sends the protected page to the browser first and relies on a redirect the user can bypass, while storing tokens in `localStorage` exposes them to theft. Next.js verifies identity (authentication) and permissions (authorization) on the *server* before any protected content is sent, and stores sessions in secure HTTP-only cookies the browser's JavaScript cannot read. That is the difference between real security and a flimsy facade.

---

## 💻 Running Code Example

A page that demonstrates both checks: authenticate, then authorize by role.

```jsx
// File: app/dashboard/billing/page.js
// Server component: requires login (authN) AND an "admin" role (authZ).
import { redirect } from "next/navigation";
import { getServerSession } from "next-auth";
import { authOptions } from "../../api/auth/[...nextauth]/route";

export default async function BillingPage() {
  // 1) AUTHENTICATION: is anyone logged in?
  const session = await getServerSession(authOptions);
  if (!session) {
    // No identity proven -> send to login, remembering where they wanted to go.
    redirect("/login?from=/dashboard/billing");
  }

  // 2) AUTHORIZATION: is this user allowed to see billing?
  const role = session.user.role ?? "member";   // default role if none set
  if (role !== "admin") {
    // Identity proven, but not permitted -> show a forbidden message.
    return (
      <main>
        <h1>403 — Forbidden</h1>
        <p>You are signed in as {session.user.email}, but billing is admin-only.</p>
      </main>
    );
  }

  // Passed both checks: render the protected content.
  return (
    <main>
      <h1>💳 Billing</h1>
      <p>Welcome, admin {session.user.email}. Here are the invoices...</p>
    </main>
  );
}
```

### 🖥️ What You Will See

- A logged-out visitor to `/dashboard/billing` is redirected to `/login?from=/dashboard/billing`.
- A logged-in non-admin sees a "403 — Forbidden" message stating billing is admin-only, with their email shown.
- A logged-in admin sees the "💳 Billing" page with the invoices.

This single page demonstrates the two-step gate: first prove *who* you are, then prove *what* you may do.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Request a protected page"] --> B{"Authenticated? (who are you)"}
    B -->|No| C["Redirect to /login"]
    B -->|Yes| D{"Authorized? (what may you do)"}
    D -->|No| E["Show 403 Forbidden"]
    D -->|Yes| F["Render protected content"]
```

**Reading this diagram:** A request for a protected page first hits the authentication check — is the user logged in? If not, redirect to login. If yes, proceed to the authorization check — does this user have permission for this specific resource? If not, show a 403 Forbidden. Only when both checks pass is the protected content rendered. The two diamonds, in this exact order, represent the fundamental authentication-then-authorization sequence every secure app follows.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Treating authentication and authorization as the same thing.
✅ **Fix:** Authenticate first (verify identity), then authorize (check permissions) separately.
💡 **Why:** Conflating them leads to bugs like letting any logged-in user access admin features, since identity alone is not permission.

❌ **Mistake:** Storing tokens in `localStorage` and checking auth only in the browser.
✅ **Fix:** Use secure HTTP-only cookies and verify on the server.
💡 **Why:** `localStorage` is readable by any script (XSS risk), and client-only checks can be bypassed, so neither truly protects content.

❌ **Mistake:** Hiding a button in the UI and assuming the action is now secure.
✅ **Fix:** Enforce permissions on the server for every protected action and route.
💡 **Why:** Hiding UI is cosmetic; a user can still call the API directly, so the server must enforce the rule.

---

## 🎯 Interview Questions & Answers

**Q1: What is the difference between authentication and authorization?**
🏢 *Asked at: extremely common — Razorpay, Freshworks, Swiggy*
✅ Answer: Authentication verifies *who* a user is — confirming their identity through credentials like a password or an OAuth login. Authorization determines *what* an authenticated user is allowed to do — which pages, data, or actions their permissions grant. They happen in sequence: you authenticate first, then authorize, because you must know who someone is before deciding what they may access. A logged-in user (authenticated) can still be denied admin features (not authorized).
💡 Bonus point to mention: A clean way to phrase it: authentication is "proving your identity at the door," authorization is "what your wristband lets you do inside."

**Q2: How are sessions typically maintained after login, and why use HTTP-only cookies?**
🏢 *Asked at: Vercel, Stripe*
✅ Answer: After login, the server issues a session — often a signed token or a session id — stored in a cookie sent with each subsequent request, so the user stays logged in without re-entering credentials. HTTP-only cookies are preferred because JavaScript cannot read them, which protects against cross-site scripting (XSS) token theft; adding `Secure` and `SameSite` attributes further hardens them against interception and CSRF. Storing tokens in `localStorage`, by contrast, exposes them to any injected script. Cookies thus offer safer session transport.
💡 Bonus point to mention: `SameSite=Lax` or `Strict` mitigates CSRF, while HTTP-only mitigates XSS token theft — naming both shows you understand the distinct threats cookies defend against.

**Q3: Why must authorization be enforced on the server even if the UI hides options?**
🏢 *Asked at: Razorpay, CRED*
✅ Answer: Hiding a button or link in the UI is purely cosmetic — a determined user can still send the underlying HTTP request directly using browser dev tools or a tool like curl. Therefore every protected route and action must verify permissions on the server before performing the operation or returning data. Client-side hiding improves UX but provides no security; the server is the only trustworthy enforcement point. Defense must live where the user cannot tamper with it.
💡 Bonus point to mention: This is the basis of the "never trust the client" principle, and failing it causes broken-access-control vulnerabilities, consistently ranked among the top web security risks.

**Q4: How would you design role-based access control (RBAC) in a Next.js app?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would attach roles (or permissions) to the user's session, populated at login from the database, and check them on the server in each protected route or server action — for example verifying `session.user.role === "admin"` before rendering or mutating. I would centralize permission logic in reusable helpers, enforce it at the API/data layer (not just the page), and use middleware for coarse route-level gating. UI would conditionally hide unauthorized options for UX, but the server would always be the source of truth. This layers coarse and fine-grained checks.
💡 Bonus point to mention: For complex needs, permission-based (rather than role-based) checks scale better, since features map to granular permissions that roles aggregate, avoiding brittle role explosions.

**Q5: What are common authentication/authorization vulnerabilities and how do you prevent them?**
🏢 *Asked at: Google, Meta (staff/security-minded)*
✅ Answer: Common issues include broken access control (missing server-side authorization), insecure token storage enabling XSS theft, CSRF on state-changing requests, insecure direct object references where a user accesses another's resource by changing an id, and session fixation. Prevention includes enforcing authorization server-side on every protected action, using HTTP-only `Secure` `SameSite` cookies, validating ownership not just authentication, rotating and expiring sessions, and using vetted libraries rather than rolling your own crypto. Defense in depth across these layers is essential.
💡 Bonus point to mention: Insecure Direct Object Reference is especially common — checking that the logged-in user *owns* the resource (not merely that they are logged in) is the precise fix interviewers look for.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — NextAuth Setup](./02-nextauth-setup.md)
🏠 Module Home: [09 — Authentication](./README.md)
