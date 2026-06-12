# Error Handling

## 🤔 What is this? (Plain English First)

`error.js` is like the **"In case of fire, break glass" box** on a wall. Everything normally works fine, but if something goes wrong, this box provides a clear, calm response — a friendly message and a way to recover — instead of letting the whole building fill with smoke (a blank white crash screen).

---

## 🧠 The Simple Explanation

1. **Code can fail.** An API might be down, data might be malformed, or a calculation might throw. Without handling, a thrown error can crash the whole page into a blank screen.

2. **`error.js` is an automatic error boundary.** [An error boundary is a wrapper that catches errors from the components inside it and shows a fallback instead of crashing.] Drop an `error.js` in a route folder, and Next.js catches errors from that segment and renders your friendly fallback.

3. **It must be a client component.** Error files start with `"use client"` because they need interactivity — specifically a `reset()` function to retry rendering.

4. **It receives `error` and `reset`.** [`error` is the thrown error object; `reset` is a function that tries to re-render the segment.] You can show a message and offer a "Try again" button that calls `reset`.

5. **It is scoped.** An `error.js` catches errors only from its segment and below; parent layouts stay intact. This means one broken section does not take down the entire page.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React | Next.js `error.js` |
|-----------|-------------|--------------------|
| Error boundary | Write a class component | Drop an `error.js` file |
| Recovery | Manual state reset | Built-in `reset()` function |
| Scope | Wherever you wrap it | Per route segment |
| try/catch in render | Not possible for child errors | Boundary catches them |
| Boilerplate | High (class + lifecycle) | Low (one function) |

```jsx
// ❌ REACT WAY
// File: src/ErrorBoundary.jsx
// Error boundaries must be class components with special lifecycle methods.
import React from "react";

class ErrorBoundary extends React.Component {
  state = { hasError: false };                       // track whether an error occurred
  static getDerivedStateFromError() {                // called when a child throws
    return { hasError: true };
  }
  render() {
    if (this.state.hasError) {                       // show fallback on error
      return <p>Something went wrong.</p>;
    }
    return this.props.children;                      // otherwise render normally
  }
}
export default ErrorBoundary;
// You then wrap parts of your app: <ErrorBoundary><Page /></ErrorBoundary>
```

```jsx
// ✅ NEXT.JS WAY
// File: app/dashboard/error.js
// A simple client component automatically catches errors in this segment.
"use client";                                         // required for error files

export default function Error({ error, reset }) {
  return (
    <div>
      <h2>⚠️ Something went wrong</h2>                {/* friendly message */}
      <p>{error.message}</p>                           {/* the error detail */}
      <button onClick={() => reset()}>Try again</button> {/* retry rendering */}
    </div>
  );
}
```

**Why Next.js wins here:** React requires a class component with special lifecycle methods, and you must manually place it around the parts you want protected. Next.js turns this into a one-function file convention: `error.js` is automatically wired as the error boundary for its segment, comes with a built-in `reset()` to recover, and scopes the failure so the rest of the page survives. Far less code and a better recovery experience.

---

## 💻 Running Code Example

A page that fetches a post and may fail, with an `error.js` to handle it gracefully.

```jsx
// File: app/post/[id]/page.js
// Server component that throws if the post cannot be fetched.
export default async function PostPage({ params }) {
  const res = await fetch(
    `https://jsonplaceholder.typicode.com/posts/${params.id}`,
    { cache: "no-store" }
  );

  // fetch does NOT throw on 404, so we check and throw manually.
  if (!res.ok) {
    throw new Error(`Could not load post ${params.id} (status ${res.status})`);
  }

  const post = await res.json();
  return (
    <article>
      <h1>{post.title}</h1>                            {/* post title */}
      <p>{post.body}</p>                                 {/* post body */}
    </article>
  );
}
```

```jsx
// File: app/post/[id]/error.js
// Catches any error thrown while rendering the post page.
"use client";                                          // error boundaries are client
import { useEffect } from "react";

export default function PostError({ error, reset }) {
  // Log the error to the console (or a monitoring service) for debugging.
  useEffect(() => {
    console.error("Post page error:", error);          // observability
  }, [error]);

  return (
    <div>
      <h2>😕 We couldn't load this post.</h2>          {/* friendly fallback */}
      <p>{error.message}</p>                             {/* show the reason */}
      <button onClick={() => reset()}>Retry</button>    {/* attempt re-render */}
    </div>
  );
}
```

### 🖥️ What You Will See

- Visiting `/post/1` shows the post's title and body normally.
- Visiting `/post/99999` (a non-existent post) causes the page to throw; instead of a blank crash, the `error.js` fallback appears: "😕 We couldn't load this post." with the error message and a "Retry" button.
- Clicking "Retry" calls `reset()`, which re-attempts rendering the page. Any parent layout (navbar/footer) remains visible the whole time.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Render /post/99999"] --> B["page.js fetches post"]
    B --> C{"res.ok?"}
    C -->|Yes| D["Render post content"]
    C -->|No| E["throw new Error(...)"]
    E --> F["Nearest error.js catches it"]
    F --> G["Show fallback + Retry button"]
    G -->|click Retry| H["reset() re-renders the segment"]
    H --> B
```

**Reading this diagram:** Rendering begins and `page.js` fetches the post. The diamond checks whether the response was OK. If yes, the post content renders. If no, the page throws an error, which the nearest `error.js` boundary catches, showing the fallback UI with a Retry button. Clicking Retry calls `reset()`, which loops back to re-attempt the render. The key point: the thrown error is contained by the boundary instead of crashing the whole app.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Forgetting `"use client"` at the top of `error.js`.
✅ **Fix:** Always start `error.js` with `"use client"`.
💡 **Why:** Error boundaries need client-side interactivity (the reset button and state), so without the directive the file will not function as an error boundary.

❌ **Mistake:** Assuming `fetch` throws automatically on a 404 or 500 response.
✅ **Fix:** Check `res.ok` and `throw` (or call `notFound()`) yourself.
💡 **Why:** `fetch` only rejects on network failures, not HTTP error statuses, so bad responses silently produce undefined data unless you handle them.

❌ **Mistake:** Placing a single `error.js` at the root and losing granular recovery.
✅ **Fix:** Add `error.js` at the segment level where failures should be contained.
💡 **Why:** A root-only boundary replaces the whole UI on any error, whereas segment-level boundaries keep unrelated parts of the page working.

---

## 🎯 Interview Questions & Answers

**Q1: How does error handling work in the App Router?**
🏢 *Asked at: commonly asked in mid frontend interviews (Razorpay, Freshworks)*
✅ Answer: You add an `error.js` file to a route segment, and Next.js automatically wraps that segment in a React error boundary using your component as the fallback. When any component in that segment throws during rendering, the boundary catches it and shows your fallback instead of crashing the page. The component receives the `error` object and a `reset` function to retry rendering, and it must be a client component. Boundaries are scoped per segment, so failures are contained.
💡 Bonus point to mention: For errors in the root layout itself, you use `global-error.js`, which replaces the root and must render its own `<html>` and `<body>`.

**Q2: Why must `error.js` be a client component, and what do `error` and `reset` do?**
🏢 *Asked at: Vercel*
✅ Answer: `error.js` must be a client component because error boundaries rely on client-side React features — catching runtime errors and providing interactive recovery. It receives two props: `error`, the thrown error object (with a `message` and a `digest` for server errors), and `reset`, a function that attempts to re-render the boundary's contents so the user can recover without a full page reload. Calling `reset` is what powers a "Try again" button.
💡 Bonus point to mention: For security, detailed server error messages are hidden in production and replaced with a `digest` hash you can correlate with server logs, so you avoid leaking internals to users.

**Q3: When should you use `error.js` versus `not-found.js`?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Use `error.js` for unexpected runtime failures — a thrown exception, a failed fetch, a bug — where you want a recoverable fallback. Use `not-found.js` for the expected case of a resource that does not exist, triggered by calling `notFound()`, which renders a 404 UI with the correct status. The distinction is unexpected error (error boundary) versus expected missing resource (not-found). Using the right one gives correct HTTP semantics and clearer UX.
💡 Bonus point to mention: `not-found.js` returns a proper 404 status, which matters for SEO and crawlers, whereas an error boundary typically corresponds to a 500-class situation.

**Q4: How would you implement robust error handling and observability for a production route?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would place `error.js` boundaries at meaningful segment levels so failures are contained to the smallest reasonable area, log the error (including its `digest`) to a monitoring service via a `useEffect` in the boundary, and provide a `reset` action plus a path back to safety. I would validate responses and throw meaningful errors, use `not-found.js` for missing resources, and ensure production hides sensitive details. This combines graceful UX, recoverability, and traceable diagnostics.
💡 Bonus point to mention: Correlating the client-visible `digest` with server logs lets you debug production errors without exposing stack traces to users — a key production-safety practice.

**Q5: What are the limitations of `error.js` boundaries, and what errors do they not catch?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: An `error.js` boundary catches errors thrown during rendering of its child segment, but it does not catch errors in the layout at its own level (those bubble to the parent boundary), errors in event handlers (handle those with try/catch), or errors during the boundary component's own render. It also cannot recover state outside React's control. The workarounds are placing boundaries at the correct level, using `global-error.js` for root layout failures, and handling asynchronous/event errors explicitly. Understanding the boundary's scope is essential to reliable handling.
💡 Bonus point to mention: A subtle gotcha is that errors thrown in a `layout.js` are caught by the error boundary of the *parent* segment, not its own `error.js`, which surprises many developers.

---

## 🔗 Navigation

⬅️ Previous: [03 — Loading UI](./03-loading-ui.md)
➡️ Next: [05 — Route Groups](./05-route-groups.md)
🏠 Module Home: [04 — App Router](./README.md)
