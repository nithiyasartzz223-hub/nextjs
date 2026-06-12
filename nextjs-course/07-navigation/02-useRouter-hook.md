# The useRouter Hook

## 🤔 What is this? (Plain English First)

`useRouter` is like the **remote control for your TV**. The `<Link>` buttons on the wall are nice, but the remote lets you change channels from your code — go to a page, go back, refresh — whenever *you* decide, not only when the user clicks a visible link.

---

## 🧠 The Simple Explanation

1. **Sometimes you navigate from code, not a click.** After a successful login, you want to *automatically* send the user to their dashboard. There is no link to click — your code must trigger the move.

2. **`useRouter` gives you the router object.** [The router is the part of Next.js that controls which page is shown.] The hook returns an object with methods to navigate.

3. **In the App Router, it comes from `next/navigation`.** This is critical: the App Router uses `import { useRouter } from "next/navigation"`, NOT the old `next/router` (which is for the Pages Router).

4. **Key methods:** `push(url)` goes to a new page, `replace(url)` goes without adding to history, `back()` goes to the previous page, `forward()` goes forward, and `refresh()` re-fetches the current route's data.

5. **It only works in client components.** Because it controls navigation in response to events, `useRouter` must be used in a file marked `"use client"`.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React Router (`useNavigate`) | Next.js App Router (`useRouter`) |
|-----------|------------------------------|----------------------------------|
| Import from | `react-router-dom` | `next/navigation` |
| Go to a page | `navigate("/x")` | `router.push("/x")` |
| Replace history | `navigate("/x",{replace:true})` | `router.replace("/x")` |
| Go back | `navigate(-1)` | `router.back()` |
| Refresh data | Manual refetch | `router.refresh()` |

```jsx
// ❌ REACT ROUTER WAY
// File: src/LoginButton.jsx
import { useNavigate } from "react-router-dom";  // React Router hook

export default function LoginButton() {
  const navigate = useNavigate();                 // get the navigate function
  function handleLogin() {
    // ...do login...
    navigate("/dashboard");                       // go to dashboard from code
  }
  return <button onClick={handleLogin}>Log in</button>;
}
```

```jsx
// ✅ NEXT.JS APP ROUTER WAY
// File: app/components/LoginButton.js
"use client";                                      // required for useRouter
import { useRouter } from "next/navigation";       // App Router import (NOT next/router)

export default function LoginButton() {
  const router = useRouter();                       // get the router object
  function handleLogin() {
    // ...do login...
    router.push("/dashboard");                      // navigate from code
  }
  return <button onClick={handleLogin}>Log in</button>;
}
```

**Why this matters in Next.js:** The biggest gotcha is the import path. The App Router's `useRouter` lives in `next/navigation` and exposes `push`, `replace`, `back`, `forward`, and `refresh`. The Pages Router's older `useRouter` lives in `next/router` and has a different shape. Using the wrong import is the #1 navigation bug for beginners — `next/navigation` is correct for the `app/` directory.

---

## 💻 Running Code Example

A page with buttons demonstrating push, back, and refresh, plus reading the current path.

```jsx
// File: app/router-demo/page.js
"use client";                                        // client component for hooks
import { useRouter, usePathname } from "next/navigation"; // both from next/navigation

export default function RouterDemo() {
  const router = useRouter();                         // navigation controls
  const pathname = usePathname();                     // the current URL path

  return (
    <main>
      <h1>🎛️ Router Demo</h1>
      <p>Current path: <strong>{pathname}</strong></p> {/* shows e.g. /router-demo */}

      {/* Navigate to another page programmatically */}
      <button onClick={() => router.push("/about")}>Go to About</button>

      {/* Go back to the previous page in history */}
      <button onClick={() => router.back()}>Go Back</button>

      {/* Re-fetch the current route's server data without a full reload */}
      <button onClick={() => router.refresh()}>Refresh Data</button>

      {/* Replace the current entry (user can't "back" to it) */}
      <button onClick={() => router.replace("/")}>Replace with Home</button>
    </main>
  );
}
```

### 🖥️ What You Will See

On `/router-demo`, the page shows "Current path: /router-demo". Clicking "Go to About" navigates to `/about` instantly (and adds it to history, so Back works). "Go Back" returns to the previous page. "Refresh Data" re-runs the route's server data fetch without a full browser reload (useful after a mutation). "Replace with Home" goes to `/` but does *not* add a history entry, so pressing the browser Back button skips it.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Client component calls useRouter()"] --> B["Gets router object"]
    B --> C{"Which method?"}
    C -->|push(url)| D["Navigate + add to history"]
    C -->|replace(url)| E["Navigate without history entry"]
    C -->|back()| F["Go to previous page"]
    C -->|refresh()| G["Re-fetch current route data"]
    D --> H["UI updates client-side"]
    E --> H
    F --> H
    G --> H
```

**Reading this diagram:** A client component calls `useRouter()` to obtain the router object. Depending on which method you call, different things happen: `push` navigates and records history (so Back works), `replace` navigates without a new history entry, `back` returns to the previous page, and `refresh` re-fetches the current route's server data. All of these update the UI client-side without a full reload. The method you choose controls both the navigation and the browser history behavior.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Importing `useRouter` from `next/router` in the App Router.
✅ **Fix:** Import from `next/navigation` when using the `app/` directory.
💡 **Why:** `next/router` is the Pages Router API; in the App Router it does not work and the methods differ, causing runtime errors.

❌ **Mistake:** Using `useRouter` in a server component (no `"use client"`).
✅ **Fix:** Add `"use client"` to the file that uses the hook.
💡 **Why:** `useRouter` responds to client-side events and history, which only exist in the browser, so it requires a client component.

❌ **Mistake:** Using `push` when you should use `replace` (e.g., after login), creating a confusing Back button.
✅ **Fix:** Use `replace` for redirects where returning to the prior page makes no sense.
💡 **Why:** `push` adds a history entry, so the user can navigate Back to a page (like a login form) they should not return to.

---

## 🎯 Interview Questions & Answers

**Q1: What is `useRouter` and where do you import it from in the App Router?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Razorpay)*
✅ Answer: `useRouter` is a hook that returns the router object, letting you control navigation from code rather than only via clickable links. In the App Router you import it from `next/navigation`, and it exposes methods like `push`, `replace`, `back`, `forward`, and `refresh`. It must be used inside a client component because it depends on browser-side navigation and history. The import source is a common gotcha — `next/navigation` for App Router, `next/router` for the legacy Pages Router.
💡 Bonus point to mention: The App Router splits router concerns into multiple hooks — `useRouter` for actions, `usePathname` for the current path, and `useSearchParams` for query params — rather than one combined object.

**Q2: What is the difference between `router.push` and `router.replace`?**
🏢 *Asked at: Vercel*
✅ Answer: `push` navigates to a new URL and adds an entry to the browser history stack, so the user can press Back to return to the previous page. `replace` navigates but replaces the current history entry, so the previous page is removed from history and Back skips it. You use `push` for normal navigation and `replace` for redirects where returning would be wrong — like after a login or after submitting a form where re-visiting the form is undesirable. The difference is purely about history behavior.
💡 Bonus point to mention: Using `replace` after authentication prevents the user from pressing Back into the login page post-login, a common UX correctness detail.

**Q3: When would you use `router.refresh()` and what does it do?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: `router.refresh()` re-fetches the current route's server-rendered data and re-renders server components without a full page reload or losing client state. You use it after a mutation — say submitting a form via an API route or server action — to pull the updated data and reflect it in the UI. It is more efficient than a full reload because it keeps the client-side app and unaffected state intact while refreshing the server data. It bridges client actions and server data freshness.
💡 Bonus point to mention: With server actions, `revalidatePath`/`revalidateTag` often handle this server-side, but `router.refresh()` is the client-triggered equivalent when you control refresh from a client component.

**Q4: How would you implement a post-form-submit redirect with proper history behavior?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: In a client component I would call the API or server action to submit, await success, then call `router.replace` to the result page so the user cannot navigate Back into the just-submitted form and accidentally resubmit. If the new data should reflect on the current page instead, I would call `router.refresh()` to re-fetch server data. I would also handle the error path by keeping the user on the form with messages, and disable the submit button while pending to prevent double submits. This combines correct history semantics with resubmission protection.
💡 Bonus point to mention: Pairing `replace` with a disabled-while-pending button addresses the classic double-submission bug that plain `push` plus an enabled button leaves open.

**Q5: What are the architectural reasons the App Router split the router into multiple hooks, and what are the implications?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: The App Router separated concerns into `useRouter` (imperative navigation), `usePathname` (current path), and `useSearchParams` (query string) to align with React Server Components and to make subscriptions granular — a component that only needs the pathname does not re-render when unrelated router state changes. This reduces unnecessary re-renders and clarifies which client components depend on which routing data. The implication is more precise reactivity but also more imports and the requirement that these hooks live in client components. It reflects the architecture's emphasis on minimizing client work.
💡 Bonus point to mention: Because `useSearchParams` reads dynamic request data, components using it may opt routes out of static rendering, so wrapping them in Suspense or isolating them preserves static generation elsewhere — a subtle performance implication.

---

## 🔗 Navigation

⬅️ Previous: [01 — Link Component](./01-link-component.md)
➡️ Next: [03 — Programmatic Navigation](./03-programmatic-navigation.md)
🏠 Module Home: [07 — Navigation](./README.md)
