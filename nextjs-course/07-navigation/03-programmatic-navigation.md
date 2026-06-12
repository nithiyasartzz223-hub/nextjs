# Programmatic Navigation

## 🤔 What is this? (Plain English First)

Programmatic navigation is like a **GPS automatically rerouting you** after an event — you finish refueling (submit a form) and the GPS instantly sends you to the next destination without you tapping anything. The code decides to move you when something happens, instead of waiting for a click on a visible link.

---

## 🧠 The Simple Explanation

1. **Navigation can be triggered by events, not just clicks.** After logging in, after submitting a form, after a countdown, or after a successful purchase — your code moves the user automatically.

2. **In client components, you use the router.** Call `router.push("/somewhere")` (or `replace`) from `next/navigation` inside an event handler to navigate from code.

3. **In server components and server actions, you use `redirect()`.** [`redirect` is a function from `next/navigation` that sends the user to another URL during server work.] It is the server-side way to navigate, useful inside server actions or when guarding a page.

4. **Choose `push` vs `replace` deliberately.** `push` lets the user go Back to the prior page; `replace` removes it from history (ideal after login or submission to prevent resubmits).

5. **Always navigate after the work succeeds.** Await your API call or action, confirm success, *then* navigate — so you do not move the user before the operation finished or if it failed.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React Router | Next.js App Router |
|-----------|--------------|--------------------|
| Client navigation | `useNavigate()` then `navigate()` | `useRouter()` then `router.push()` |
| Server-side redirect | Not applicable (client only) | `redirect()` from `next/navigation` |
| After form submit | `navigate("/done")` | `router.push("/done")` or `redirect()` |
| Guard a route | Conditional render / loader | `redirect()` in server component |
| Import | `react-router-dom` | `next/navigation` |

```jsx
// ❌ REACT WAY (client only)
// File: src/Checkout.jsx
import { useNavigate } from "react-router-dom";

export default function Checkout() {
  const navigate = useNavigate();
  async function pay() {
    await fakePay();                 // do the payment
    navigate("/success");            // then navigate
  }
  return <button onClick={pay}>Pay</button>;
}
```

```jsx
// ✅ NEXT.JS WAY (client component)
// File: app/checkout/page.js
"use client";
import { useRouter } from "next/navigation";

export default function Checkout() {
  const router = useRouter();
  async function pay() {
    const res = await fetch("/api/pay", { method: "POST" }); // do the payment
    if (res.ok) {
      router.push("/success");        // navigate only on success
    }
  }
  return <button onClick={pay}>Pay</button>;
}
```

```jsx
// ✅ NEXT.JS WAY (server action / server component)
// File: app/actions.js
"use server";                         // server action
import { redirect } from "next/navigation";

export async function createPost(formData) {
  // ...save the post to the database...
  redirect("/blog");                  // server-side navigation after the work
}
```

**Why Next.js gives you both:** Because Next.js runs code on both the server and the client, it offers two navigation tools: `useRouter().push()` for client-side, event-driven moves, and `redirect()` for server-side moves inside server components and server actions. React Router only navigates on the client. Having a server-side `redirect()` lets you, for example, guard a protected page or redirect right after a server action completes — without shipping that logic to the browser.

---

## 💻 Running Code Example

A contact form that submits to an API route, then navigates to a thank-you page on success.

```jsx
// File: app/contact/page.js
"use client";                                        // form interactivity = client
import { useState } from "react";
import { useRouter } from "next/navigation";          // for programmatic navigation

export default function ContactPage() {
  const router = useRouter();                         // router object
  const [email, setEmail] = useState("");             // form field
  const [submitting, setSubmitting] = useState(false); // prevent double submit

  async function handleSubmit(e) {
    e.preventDefault();                                // stop the default page reload
    setSubmitting(true);                               // disable the button
    const res = await fetch("/api/contact", {          // call our API route
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email }),
    });
    if (res.ok) {
      // Use replace so the user can't go Back into the submitted form.
      router.replace("/thank-you");                    // navigate on success
    } else {
      setSubmitting(false);                            // re-enable on failure
      alert("Something went wrong. Please try again.");
    }
  }

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}     // controlled input
        placeholder="you@example.com"
        required
      />
      <button type="submit" disabled={submitting}>     {/* disabled while sending */}
        {submitting ? "Sending..." : "Send"}
      </button>
    </form>
  );
}
```

```jsx
// File: app/thank-you/page.js
// The destination after a successful submit.
export default function ThankYou() {
  return <h1>🙏 Thanks! We'll be in touch.</h1>;
}
```

### 🖥️ What You Will See

On `/contact`, entering an email and clicking "Send" disables the button (showing "Sending...") while the request is in flight. On success, the app navigates to `/thank-you` showing "🙏 Thanks! We'll be in touch." Because `replace` was used, pressing the browser Back button does *not* return to the filled-out form — preventing accidental resubmission. On failure, the button re-enables and an alert appears.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["User submits contact form"] --> B["e.preventDefault() stops reload"]
    B --> C["Disable button, POST to /api/contact"]
    C --> D{"res.ok?"}
    D -->|Yes| E["router.replace('/thank-you')"]
    D -->|No| F["Re-enable button + show error"]
    E --> G["Thank-you page shown, no Back to form"]
```

**Reading this diagram:** When the user submits, the handler prevents the default full-page reload, disables the button, and POSTs the data to the API route. The diamond checks whether the response was OK. On success, `router.replace('/thank-you')` navigates to the thank-you page *without* a history entry for the form, so Back will not return to it. On failure, the button is re-enabled and an error is shown so the user can retry. The flow shows navigating only after confirmed success and choosing `replace` for correct history behavior.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Navigating before the async operation finishes.
✅ **Fix:** `await` the operation and navigate only after confirming success.
💡 **Why:** Navigating early can move the user away before data is saved or while it is still failing, causing lost work or wrong state.

❌ **Mistake:** Forgetting `e.preventDefault()` in a form submit handler.
✅ **Fix:** Call `e.preventDefault()` at the top of the handler.
💡 **Why:** Without it, the browser performs its default full-page form submission, undoing your client-side navigation.

❌ **Mistake:** Using `redirect()` inside a client component event handler.
✅ **Fix:** Use `router.push`/`replace` on the client; reserve `redirect()` for server components and server actions.
💡 **Why:** `redirect()` is designed for server execution; the client-side router methods are the correct tool for browser events.

---

## 🎯 Interview Questions & Answers

**Q1: How do you navigate programmatically in Next.js?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Razorpay)*
✅ Answer: On the client, you use the `useRouter` hook from `next/navigation` inside a client component and call `router.push(url)` or `router.replace(url)` from an event handler — for example after a successful form submit. On the server, inside server components or server actions, you use the `redirect(url)` function from `next/navigation`. So Next.js provides both client-side and server-side programmatic navigation, and you pick based on where the code runs. You should navigate only after the relevant work succeeds.
💡 Bonus point to mention: Choosing `replace` over `push` after submissions prevents the user from navigating Back into a completed form, avoiding accidental resubmission.

**Q2: What is the difference between client-side `router.push` and server-side `redirect`?**
🏢 *Asked at: Vercel*
✅ Answer: `router.push` runs in the browser within a client component, performing client-side navigation in response to an event, and updates history without a full reload. `redirect` runs on the server inside server components or server actions and instructs the server to send the user to another URL during the request, before or instead of rendering. Use `router.push` for interactive, event-driven navigation and `redirect` for server-side flows like guarding a page or finishing a server action. The runtime location determines which to use.
💡 Bonus point to mention: `redirect` throws a special signal internally to halt rendering and perform the navigation, so code after it does not run — a detail that surprises people debugging server actions.

**Q3: When would you choose `redirect` in a server component over a client-side navigation?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: I would use `redirect` in a server component to guard access — for example, checking authentication on the server and redirecting unauthenticated users to `/login` before any protected content renders, so the protected UI never reaches the browser. It is also ideal at the end of a server action after a mutation. Client-side navigation is better for interactions that originate from user events in the browser. The choice is server-side gating/flows (redirect) versus browser event handling (router methods).
💡 Bonus point to mention: Server-side `redirect` for auth is more secure than client-side redirects because the protected content is never sent to the client at all, avoiding flash-of-protected-content.

**Q4: How would you implement a robust "submit then navigate" flow that avoids double submissions?**
🏢 *Asked at: Stripe, Razorpay (senior)*
✅ Answer: I would prevent the default form submission, disable the submit button and show a pending state to block repeat clicks, perform the request, and only on confirmed success navigate with `router.replace` so the form is not in history. On failure I would re-enable the button and surface a clear error. For extra safety against duplicate server-side writes, I would add an idempotency key so retries do not create duplicates. This combines UI guards with server-side idempotency for reliability.
💡 Bonus point to mention: UI disabling alone is not bulletproof against network retries, so an idempotency key on the server is the robust guarantee against duplicate creation.

**Q5: What are the edge cases and pitfalls of programmatic navigation in a server-rendered app?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Pitfalls include navigating before async work completes (lost state), using the wrong tool for the runtime (`redirect` on the client or `router` on the server), history mismanagement causing confusing Back behavior, race conditions when multiple navigations fire, and accessibility gaps where focus is not moved on programmatic route change. Mitigations are awaiting operations, choosing `push`/`replace`/`redirect` per context, guarding against duplicate triggers, and managing focus for screen readers after navigation. Server-rendered apps also must ensure redirects happen before content streams to avoid leaking protected UI.
💡 Bonus point to mention: Focus management after programmatic navigation is the most overlooked accessibility issue, since unlike a link click, code-driven moves give no inherent focus cue to assistive technology.

---

## 🔗 Navigation

⬅️ Previous: [02 — useRouter Hook](./02-useRouter-hook.md)
➡️ Next: [Module 08 — Images & Fonts](../08-images-and-fonts/README.md)
🏠 Module Home: [07 — Navigation](./README.md)
