# NextAuth.js Setup

## 🤔 What is this? (Plain English First)

NextAuth.js (now called Auth.js) is like hiring a **professional doorman and a trusted ID-checking service** instead of building your own from scratch. Rather than writing risky password and login code yourself, you let a battle-tested library handle "Log in with GitHub/Google" and manage the session securely.

---

## 🧠 The Simple Explanation

1. **Authentication is hard and dangerous to build yourself.** Passwords, sessions, OAuth flows, and security edge cases are easy to get wrong. NextAuth.js handles all of it for you.

2. **It supports "social login" providers.** [A provider is a service that vouches for a user's identity, like GitHub or Google.] The user clicks "Log in with GitHub," approves on GitHub, and comes back authenticated — you never touch their password.

3. **OAuth in plain terms.** [OAuth is a standard where a user lets one app (yours) confirm their identity through another they trust (GitHub), without sharing their password with you.] GitHub gives your app a confirmation, and NextAuth turns that into a session.

4. **You configure it in one route file.** In the App Router, you create `app/api/auth/[...nextauth]/route.js`, list your providers, and export the handlers. NextAuth wires up all the login/logout/callback URLs.

5. **You read the session anywhere.** On the server use `getServerSession`; in client components use the `useSession` hook (wrapped in a `SessionProvider`). The session tells you who is logged in.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Roll-your-own (plain React) | NextAuth.js in Next.js |
|-----------|------------------------------|------------------------|
| OAuth flow | Build it yourself (risky) | Built in per provider |
| Session management | Manual cookies/tokens | Secure cookies handled for you |
| Provider support | Manual integration each | Dozens built in (GitHub, Google...) |
| Server session access | Build an endpoint | `getServerSession()` |
| Security maintenance | You own all the risk | Library maintained + audited |

```jsx
// ❌ ROLL-YOUR-OWN WAY (conceptual — error-prone)
// File: src/auth.js
// You'd manually implement the OAuth redirect, exchange codes for tokens,
// verify them, create a session cookie, handle expiry, CSRF, etc.
// Hundreds of lines of security-critical code that is easy to get wrong.
export async function login() {
  // window.location = "https://github.com/login/oauth/authorize?..."; // step 1
  // ...handle callback, exchange code, store token safely, manage session...
}
```

```js
// ✅ NEXTAUTH WAY
// File: app/api/auth/[...nextauth]/route.js
import NextAuth from "next-auth";
import GitHubProvider from "next-auth/providers/github";

// Configure providers and options in one place.
export const authOptions = {
  providers: [
    GitHubProvider({
      clientId: process.env.GITHUB_ID,         // from your GitHub OAuth app (secret)
      clientSecret: process.env.GITHUB_SECRET, // kept server-side in env vars
    }),
  ],
};

// NextAuth creates all the login/logout/callback API routes for you.
const handler = NextAuth(authOptions);
export { handler as GET, handler as POST };   // expose GET and POST handlers
```

**Why Next.js + NextAuth wins here:** Building OAuth, secure sessions, CSRF protection, and token handling by hand is hundreds of lines of security-critical code that is dangerously easy to get wrong. NextAuth gives you a vetted, maintained solution: list a provider, set two environment secrets, and you have a complete, secure "Log in with GitHub" flow plus session management — all wired into Next.js routes automatically.

---

## 💻 Running Code Example

A complete minimal GitHub login: config, provider wrapper, and a login/logout button.

```js
// File: app/api/auth/[...nextauth]/route.js
// 1) Configure NextAuth with the GitHub provider.
import NextAuth from "next-auth";
import GitHubProvider from "next-auth/providers/github";

export const authOptions = {
  providers: [
    GitHubProvider({
      clientId: process.env.GITHUB_ID,          // set in .env.local
      clientSecret: process.env.GITHUB_SECRET,  // set in .env.local
    }),
  ],
  // Optional: add the user's id to the session via callbacks.
  callbacks: {
    async session({ session, token }) {
      session.user.id = token.sub;              // expose the user id
      return session;
    },
  },
};

const handler = NextAuth(authOptions);
export { handler as GET, handler as POST };     // App Router needs both
```

```jsx
// File: app/providers.js
// 2) Wrap the app in SessionProvider so client components can read the session.
"use client";                                    // SessionProvider is client-side
import { SessionProvider } from "next-auth/react";

export default function Providers({ children }) {
  return <SessionProvider>{children}</SessionProvider>;
}
```

```jsx
// File: app/layout.js
// 3) Use the Providers wrapper in the root layout.
import Providers from "./providers";

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        <Providers>{children}</Providers>        {/* session available everywhere */}
      </body>
    </html>
  );
}
```

```jsx
// File: app/components/AuthButton.js
// 4) A button that logs in/out and shows the current user.
"use client";                                    // uses client-side hooks
import { useSession, signIn, signOut } from "next-auth/react";

export default function AuthButton() {
  const { data: session, status } = useSession(); // current session + loading status

  if (status === "loading") return <p>Checking login...</p>;

  if (session) {
    // Logged in: greet the user and offer logout.
    return (
      <div>
        <p>Signed in as {session.user.email}</p>
        <button onClick={() => signOut()}>Sign out</button>
      </div>
    );
  }
  // Logged out: offer GitHub login.
  return <button onClick={() => signIn("github")}>Sign in with GitHub</button>;
}
```

```bash
# File: .env.local
# 5) Secrets for NextAuth + GitHub OAuth (never commit this file).
GITHUB_ID=your_github_oauth_client_id
GITHUB_SECRET=your_github_oauth_client_secret
NEXTAUTH_SECRET=a_long_random_string_for_signing_sessions
NEXTAUTH_URL=http://localhost:3000
```

### 🖥️ What You Will See

When logged out, the `AuthButton` shows "Sign in with GitHub". Clicking it redirects to GitHub's authorization screen; after you approve, you return to the app authenticated, and the button now shows "Signed in as your@email.com" with a "Sign out" button. The session persists across page reloads (via a secure cookie). Clicking "Sign out" clears the session and returns the button to its logged-out state.

---

## 🔄 Flow Diagram

```mermaid
sequenceDiagram
    participant U as User
    participant App as Next.js App
    participant GH as GitHub (provider)

    U->>App: Click "Sign in with GitHub"
    App->>GH: Redirect to GitHub authorize
    U->>GH: Approve access
    GH-->>App: Redirect back with auth code
    App->>GH: Exchange code for user info (server-side)
    GH-->>App: Verified user profile
    App->>U: Set secure session cookie (logged in)
```

**Reading this diagram:** The user clicks the login button, and the app redirects them to GitHub's authorization page. The user approves, and GitHub redirects back to the app with a temporary code. The app's server exchanges that code with GitHub for the verified user profile (this happens server-side, using the secret). NextAuth then creates a secure session cookie, and the user is logged in. The user's GitHub password is never seen by your app — that is the OAuth guarantee.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Committing `.env.local` with the client secret to Git.
✅ **Fix:** Keep secrets in `.env.local` and ensure it is in `.gitignore`.
💡 **Why:** A leaked client secret lets attackers impersonate your app; secrets must never enter version control.

❌ **Mistake:** Forgetting to set `NEXTAUTH_SECRET` (or `NEXTAUTH_URL`) in production.
✅ **Fix:** Set both environment variables in your deployment platform.
💡 **Why:** `NEXTAUTH_SECRET` signs/encrypts sessions; without it (or with a wrong URL) login breaks or is insecure in production.

❌ **Mistake:** Using `useSession` without wrapping the app in `SessionProvider`.
✅ **Fix:** Wrap the app in `SessionProvider` (usually in a client `Providers` component).
💡 **Why:** `useSession` reads context provided by `SessionProvider`; without it the hook has no session data.

---

## 🎯 Interview Questions & Answers

**Q1: What is NextAuth.js (Auth.js) and why use it?**
🏢 *Asked at: commonly asked in mid full-stack interviews (Razorpay, Freshworks)*
✅ Answer: NextAuth.js is an authentication library for Next.js that handles OAuth social logins, credential logins, secure session management, and CSRF protection out of the box. You use it because building authentication yourself is security-critical and error-prone; NextAuth provides a vetted, maintained solution with dozens of providers like GitHub and Google. In the App Router you configure it in a single catch-all route file and read the session via `getServerSession` on the server or `useSession` on the client. It dramatically reduces both code and risk.
💡 Bonus point to mention: It supports multiple session strategies — JWT (stateless) and database sessions (stateful) — letting you choose based on scalability and revocation needs.

**Q2: How does the OAuth login flow work with a provider like GitHub?**
🏢 *Asked at: Vercel, Stripe*
✅ Answer: The user clicks login and is redirected to GitHub's authorization page; after they approve, GitHub redirects back to the app with a temporary authorization code. The app's server exchanges that code, using its client secret, for the user's verified profile and an access token — all server-side. NextAuth then creates a secure session (cookie) representing the logged-in user. Crucially, the user's GitHub password is never shared with your app; GitHub vouches for their identity instead.
💡 Bonus point to mention: The code-exchange step happens server-side specifically so the client secret is never exposed to the browser, which is the core security property of the OAuth authorization-code flow.

**Q3: How do you read the current user on the server versus the client?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: On the server — in server components, route handlers, or server actions — you call `getServerSession(authOptions)` to get the verified session without any client involvement, which is ideal for protecting pages and data. On the client, you wrap the app in `SessionProvider` and use the `useSession` hook to reactively read the session for UI purposes like showing a username or a logout button. Use server-side reads for security decisions and client-side reads for UX, never relying on the client check alone for protection.
💡 Bonus point to mention: Server-side session reads avoid a flash of unauthenticated content and cannot be tampered with, which is why protection logic belongs there rather than in `useSession`.

**Q4: How would you store additional user data (like roles) in the session?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would use NextAuth's `callbacks` — in the `jwt` callback I would attach custom fields (like a role fetched from the database) to the token, and in the `session` callback I would copy those fields onto the session object so they are available wherever the session is read. This lets me implement role-based authorization by checking `session.user.role`. For data that changes often, I would use a database session strategy or refresh the token so the session stays accurate. The callbacks are the extension point for enriching identity.
💡 Bonus point to mention: With the JWT strategy the token is only updated on sign-in or refresh, so stale roles are a known pitfall — database sessions or forced token refresh address timely permission changes.

**Q5: JWT sessions vs database sessions — what are the trade-offs?**
🏢 *Asked at: Google, Meta (staff/full-stack)*
✅ Answer: JWT (stateless) sessions store the session data in a signed cookie, so they scale easily with no session store and no per-request database lookup, but they are hard to revoke before expiry and can grow stale. Database (stateful) sessions store a session record server-side, enabling instant revocation and always-fresh data, at the cost of a datastore and a lookup per request. The choice balances scalability and simplicity (JWT) against revocation and freshness (database). High-security apps often prefer database sessions for revocation control.
💡 Bonus point to mention: A hybrid approach uses short-lived JWTs with refresh tokens, getting most of the scalability of stateless tokens while bounding the revocation window — a common production compromise.

---

## 🔗 Navigation

⬅️ Previous: [01 — Auth Concepts](./01-auth-concepts.md)
➡️ Next: [03 — Protected Routes](./03-protected-routes.md)
🏠 Module Home: [09 — Authentication](./README.md)
