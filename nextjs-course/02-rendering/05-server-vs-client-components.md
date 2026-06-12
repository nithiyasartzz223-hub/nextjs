# Server Components vs Client Components

## 🤔 What is this? (Plain English First)

Imagine a restaurant kitchen and the dining tables. The **kitchen** (server) does heavy prep work guests never see — chopping, cooking, talking to suppliers. The **table** (browser) is where guests actually interact — they pick up forks, press the call button. Server components do the kitchen work; client components handle the table interactions. Most things can happen in the kitchen; only what needs the guest's hands belongs at the table.

---

## 🧠 The Simple Explanation

1. **In the App Router, components are server components by default.** [A server component runs on the server, produces HTML, and sends almost no JavaScript to the browser.] This keeps your page light and fast.

2. **Server components are great for data and content.** They can `await` data directly, read from a database, and keep secrets (like API keys) on the server. But they cannot use interactivity hooks or browser features.

3. **Client components handle interactivity.** [A client component runs in the browser and can respond to clicks, typing, and other events.] You opt in by writing `"use client"` at the very top of the file. They can use `useState`, `useEffect`, and access `window`.

4. **The rule of thumb:** keep components on the server unless they need interactivity (state, effects, event handlers) or browser-only APIs. Then mark just those as client components.

5. **They compose together.** A server component can render a client component inside it. This lets you keep most of the page on the server (fast, secure) and sprinkle interactivity only where needed (a "like" button, a search box).

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React (all client) | Next.js App Router |
|-----------|--------------------------|--------------------|
| Default execution | Everything in the browser | Server by default |
| Data fetching | `useEffect` + state | `await` directly in component |
| JavaScript shipped | Whole app | Only client components |
| Secrets (API keys) | Risky in browser | Safe on server components |
| Interactivity | Everywhere | Only in `"use client"` files |

```jsx
// ❌ REACT WAY (everything is a client component)
// File: src/Profile.jsx
// Even pure data display ships JS and fetches in the browser.
import { useEffect, useState } from "react";

export default function Profile() {
  const [user, setUser] = useState(null);            // state, runs in browser
  useEffect(() => {                                   // effect, runs in browser
    fetch("https://jsonplaceholder.typicode.com/users/1")
      .then((r) => r.json())
      .then(setUser);
  }, []);
  if (!user) return <p>Loading...</p>;
  return <h1>{user.name}</h1>;                         // simple display, but client-side
}
```

```jsx
// ✅ NEXT.JS WAY (server component for data, client only where needed)
// File: app/profile/page.js  (NO "use client" -> server component)
export default async function Profile() {
  const res = await fetch("https://jsonplaceholder.typicode.com/users/1"); // on server
  const user = await res.json();                       // data ready before HTML
  return (
    <main>
      <h1>{user.name}</h1>                              {/* rendered on server, zero JS */}
      <LikeButton />                                    {/* interactivity isolated below */}
    </main>
  );
}

// File: app/profile/LikeButton.js  (client component for the interactive part)
"use client";                                          // this file runs in the browser
import { useState } from "react";

export default function LikeButton() {
  const [likes, setLikes] = useState(0);               // state allowed here
  return (
    <button onClick={() => setLikes(likes + 1)}>       {/* click handler allowed here */}
      👍 {likes}
    </button>
  );
}
```

**Why Next.js wins here:** In plain React, even a component that just displays a name ships JavaScript and fetches in the browser, bloating the bundle and delaying content. In the App Router, the data display runs on the server (zero client JS, instant content, hidden API keys), and only the genuinely interactive "Like" button ships JavaScript. You pay the cost of interactivity *only where you actually use it*.

---

## 💻 Running Code Example

A product page: server-rendered details (fast, SEO) plus an interactive "add to cart" button (client).

```jsx
// File: app/product/[id]/page.js  (Server Component — default)
import AddToCart from "./AddToCart"; // import the interactive client component

export default async function ProductPage({ params }) {
  const res = await fetch(                              // runs on the server
    `https://jsonplaceholder.typicode.com/posts/${params.id}`
  );
  const product = await res.json();                    // data ready before HTML
  return (
    <main>
      <h1>{product.title}</h1>                          {/* server-rendered, SEO-friendly */}
      <p>{product.body}</p>                              {/* server-rendered */}
      <AddToCart productId={params.id} />               {/* interactive island */}
    </main>
  );
}
```

```jsx
// File: app/product/[id]/AddToCart.js  (Client Component)
"use client";                                          // opt into browser execution
import { useState } from "react";

export default function AddToCart({ productId }) {
  const [count, setCount] = useState(0);               // local interactive state
  return (
    <div>
      <button onClick={() => setCount(count + 1)}>     {/* runs in the browser */}
        🛒 Add to cart
      </button>
      <p>In cart: {count}</p>                            {/* updates on each click */}
    </div>
  );
}
```

### 🖥️ What You Will See

The product title and body appear instantly and are present in the page source (server-rendered, good for SEO). Below them is an "🛒 Add to cart" button with "In cart: 0". Clicking it increments the count to 1, 2, 3, and so on — that interactivity comes from the small client component. The page demonstrates the pattern: heavy content on the server, a tiny interactive island in the browser.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Request /product/5"] --> B["Server runs ProductPage (server component)"]
    B --> C["Fetch product data on server"]
    C --> D["Render title + body to HTML"]
    D --> E["Mark AddToCart as a client island"]
    E --> F["Send HTML + minimal JS for AddToCart only"]
    F --> G["Browser shows content instantly"]
    G --> H["Hydrate just the AddToCart button"]
    H --> I["Button becomes clickable"]
```

**Reading this diagram:** The request triggers the server component, which fetches data and renders the product details to HTML on the server. It marks the `AddToCart` component as a client island — the only part that needs browser JavaScript. The server sends the full HTML plus a small JS bundle for just that button. The browser displays the content immediately, then hydrates only the button, making it interactive. The big idea: server work produces the visible content; the browser only downloads JS for the interactive island.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Adding `"use client"` to every component out of habit.
✅ **Fix:** Default to server components; add `"use client"` only when you need interactivity or browser APIs.
💡 **Why:** Overusing client components ships unnecessary JavaScript and loses the performance and SEO benefits of server rendering.

❌ **Mistake:** Using `useState` or `useEffect` in a server component.
✅ **Fix:** Move that logic into a client component marked `"use client"`.
💡 **Why:** Hooks require the browser runtime, so using them in a server component causes a build/runtime error.

❌ **Mistake:** Importing a server-only resource (like a database client) into a client component.
✅ **Fix:** Keep server-only code in server components and pass data down as props.
💡 **Why:** Client component code is shipped to the browser, so server secrets and modules would leak or fail to run.

---

## 🎯 Interview Questions & Answers

**Q1: What is the difference between server components and client components?**
🏢 *Asked at: extremely common — Vercel, Razorpay, Freshworks*
✅ Answer: Server components run on the server, render to HTML, can fetch data directly, and ship little or no JavaScript to the browser, but they cannot use state, effects, or browser APIs. Client components run in the browser, can use hooks like `useState` and `useEffect`, and handle events, but they add to the JavaScript bundle. In the App Router, components are server components by default, and you opt into client behavior by adding `"use client"` at the top of a file. The goal is to keep most of the tree on the server and isolate interactivity.
💡 Bonus point to mention: A server component can render client components, but not the reverse in the import sense — data flows from server to client via props, which keeps secrets server-side.

**Q2: How do server and client components work together internally during a render?**
🏢 *Asked at: Vercel, Airbnb*
✅ Answer: Next.js renders the server component tree on the server, producing HTML and a special serialized description of where client components sit and what props they receive. The browser receives the HTML for immediate display, plus only the JavaScript needed for the client components. React then hydrates those client islands, attaching interactivity. Server components themselves are never sent as JavaScript, which is why they reduce bundle size while still composing seamlessly with interactive client parts.
💡 Bonus point to mention: Props passed from a server to a client component must be serializable, so you cannot pass functions or class instances across that boundary — a common source of confusion.

**Q3: When should a component be a client component versus a server component?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: Make a component a client component when it needs interactivity (event handlers), local state, lifecycle effects, or browser-only APIs like `window` or `localStorage`. Keep it a server component when it only fetches and displays data, renders static markup, or uses server-only resources. The default should be server components for performance and SEO, with client components used sparingly as interactive islands. This minimizes shipped JavaScript while preserving rich interactivity where it matters.
💡 Bonus point to mention: A good pattern is to push `"use client"` as far down the tree as possible, keeping parents on the server so only small leaf components become client bundles.

**Q4: How would you architect a page that has both heavy static content and rich interactive widgets?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would render the static content — headings, text, images, server-fetched data — as server components for fast first paint and SEO, then extract each interactive widget (a cart button, a filter, a comment box) into its own client component marked `"use client"`. The server component passes any needed data down as serializable props. This "islands" approach keeps the JavaScript bundle small because only the widgets ship JS, while the bulk of the page is server-rendered HTML.
💡 Bonus point to mention: For data the client widget needs to mutate, I would use server actions or an API route rather than exposing data-layer access in the client, keeping the trust boundary clean.

**Q5: What are the limitations and gotchas of the server/client component model?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Key limitations include: server components cannot use state, effects, or browser APIs; props crossing the server-to-client boundary must be serializable, so functions and class instances cannot be passed; context providers that rely on client features must live in client components; and accidentally importing server-only modules into client components causes leaks or errors. There is also a learning curve in reasoning about where code runs. Mitigations are disciplined boundaries, pushing `"use client"` to leaves, and passing only plain data across the boundary.
💡 Bonus point to mention: A subtle gotcha is that adding `"use client"` to a component makes its entire import subtree client-side too, so a single misplaced directive can unexpectedly bloat the bundle.

---

## 🔗 Navigation

⬅️ Previous: [04 — Incremental Static Regeneration](./04-incremental-static-regeneration.md)
➡️ Next: [Module 03 — Data Fetching](../03-data-fetching/README.md)
🏠 Module Home: [02 — Rendering](./README.md)
