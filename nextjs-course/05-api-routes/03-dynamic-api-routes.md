# Dynamic API Routes

## 🤔 What is this? (Plain English First)

A dynamic API route is like a **locker room with numbered lockers**. You do not build a separate door for each locker — there is one design, and the *number* you ask for decides which locker opens. One API file handles `/api/users/1`, `/api/users/2`, and so on, using the number from the URL.

---

## 🧠 The Simple Explanation

1. **API endpoints often need an identifier.** To get *one specific* user you call `/api/users/5`; to update product 12 you call `/api/products/12`. The number is part of the URL.

2. **Square-bracket folders make API routes dynamic too.** Just like pages, an API route folder named `[id]` captures whatever value is in that URL position.

3. **You read the value from the second argument.** A dynamic route handler receives `(request, { params })`. The captured value is on `params`, e.g. `params.id`.

4. **One file serves every id.** `app/api/users/[id]/route.js` handles `/api/users/1`, `/api/users/42`, etc. You use `params.id` to look up, update, or delete the right item.

5. **Combine with methods.** You can export `GET`, `PUT`, and `DELETE` in the same dynamic file so the endpoint fully manages a single resource by id.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React + Express | Next.js dynamic API route |
|-----------|------------------------|---------------------------|
| Declare param | `app.get("/users/:id", ...)` | Folder `[id]` |
| Read param | `req.params.id` | `params.id` (2nd arg) |
| Multiple methods | Register each separately | Export `GET`/`PUT`/`DELETE` in one file |
| Where it lives | Separate server | `app/api/users/[id]/route.js` |
| Query string | `req.query` | `new URL(request.url).searchParams` |

```js
// ❌ REACT WAY (Express)
// File: server/users.js
const express = require("express");
const router = express.Router();

router.get("/users/:id", (req, res) => {      // ":id" is the dynamic part
  const id = req.params.id;                   // read it from params
  res.json({ id, name: `User ${id}` });
});
module.exports = router;
```

```js
// ✅ NEXT.JS WAY
// File: app/api/users/[id]/route.js
// The [id] folder captures the value; it arrives in the second argument.
export async function GET(request, { params }) {
  const { id } = params;                       // read the dynamic id
  return Response.json({ id, name: `User ${id}` });
}
```

**Why Next.js wins here:** Express requires a separate server and string-based path patterns like `/users/:id`. Next.js uses the filesystem — a `[id]` folder — and hands you the value via the destructured `params` argument. You can also place multiple method handlers in the same file to fully manage one resource, all colocated and without a separate backend.

---

## 💻 Running Code Example

A full single-resource API that gets, updates, and deletes a specific post by id, backed by a public API.

```js
// File: app/api/posts/[id]/route.js
// Handles GET, PUT, and DELETE for ONE post identified by [id].

const BASE = "https://jsonplaceholder.typicode.com/posts";

// GET /api/posts/5 -> fetch a single post by id
export async function GET(request, { params }) {
  const res = await fetch(`${BASE}/${params.id}`);   // fetch that post
  if (!res.ok) {                                      // handle not found
    return Response.json({ error: "Post not found" }, { status: 404 });
  }
  const post = await res.json();
  return Response.json(post);                         // 200 OK with the post
}

// PUT /api/posts/5 -> update a post by id
export async function PUT(request, { params }) {
  const body = await request.json();                  // new fields, e.g. { title }
  const res = await fetch(`${BASE}/${params.id}`, {
    method: "PUT",                                    // forward as PUT
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  const updated = await res.json();
  return Response.json({ updated });                  // confirm the update
}

// DELETE /api/posts/5 -> delete a post by id
export async function DELETE(request, { params }) {
  await fetch(`${BASE}/${params.id}`, { method: "DELETE" }); // forward delete
  return Response.json({ deleted: params.id });       // confirm deletion
}
```

```jsx
// File: app/post-viewer/[id]/page.js
// A page that calls our dynamic API route to show a single post.
export default async function PostViewer({ params }) {
  const res = await fetch(
    `http://localhost:3000/api/posts/${params.id}`,   // call our own dynamic API
    { cache: "no-store" }
  );
  const post = await res.json();
  return (
    <article>
      <h1>{post.title || "Not found"}</h1>            {/* show title or fallback */}
      <p>{post.body}</p>
    </article>
  );
}
```

### 🖥️ What You Will See

- Visiting `/api/posts/3` returns the JSON for post 3.
- Visiting `/api/posts/99999` returns `{"error":"Post not found"}` with a 404 status.
- Visiting `/post-viewer/3` shows post 3's title and body, fetched through your own dynamic API route.
- A `PUT` to `/api/posts/3` with a new title returns the updated object; a `DELETE` to `/api/posts/3` returns `{"deleted":"3"}`.

---

## 🔄 Flow Diagram

```mermaid
flowchart LR
    A["Request /api/posts/5"] --> B["Match app/api/posts/[id]/route.js"]
    B --> C["params.id = '5'"]
    C --> D{"Which method?"}
    D -->|GET| E["Fetch + return post 5"]
    D -->|PUT| F["Update post 5"]
    D -->|DELETE| G["Delete post 5"]
```

**Reading this diagram:** A request to `/api/posts/5` matches the dynamic file `app/api/posts/[id]/route.js`, and Next.js sets `params.id` to `"5"`. The method determines which exported handler runs: GET fetches and returns the post, PUT updates it, DELETE removes it — all using the same captured id. The single dynamic file thus provides full create-read-update-delete-style control over one resource identified by the URL.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Trying to read `params` from the first argument (`request.params`).
✅ **Fix:** Destructure it from the second argument: `(request, { params })`.
💡 **Why:** In route handlers the dynamic params come in the second argument's `params` property, not on the request object.

❌ **Mistake:** Assuming `params.id` is a number.
✅ **Fix:** Convert with `Number(params.id)` when you need numeric comparison.
💡 **Why:** URL params are always strings, so numeric logic can fail silently without conversion.

❌ **Mistake:** Not handling the case where the requested id does not exist.
✅ **Fix:** Check the lookup result and return a 404 when nothing matches.
💡 **Why:** Dynamic routes accept any id, so invalid ids will hit your handler and must be handled to avoid returning broken or empty data.

---

## 🎯 Interview Questions & Answers

**Q1: How do you create a dynamic API route in Next.js and read its parameter?**
🏢 *Asked at: commonly asked in mid full-stack interviews (Razorpay, Freshworks)*
✅ Answer: You create a folder with a bracketed name like `app/api/users/[id]/route.js`, which makes the `id` segment dynamic. In each method handler, the parameter arrives in the second argument: `export async function GET(request, { params })`, and you read it via `params.id`. One file then serves every value of that segment, so you use the param to look up, update, or delete the specific resource. This mirrors dynamic page routes but for API endpoints.
💡 Bonus point to mention: You can colocate `GET`, `PUT`, and `DELETE` in the same dynamic file to fully manage a single resource, which maps cleanly to RESTful resource design.

**Q2: How does Next.js extract and pass dynamic params to an API handler?**
🏢 *Asked at: Vercel*
✅ Answer: When a request matches a dynamic segment, Next.js parses the URL, captures the value at the bracketed position, and passes it to the handler as the `params` object in the second argument, with keys matching the folder names. So `[id]` produces `params.id`. This happens on the server before your handler logic runs, so the value is immediately available to query a database or call another API. Values are always strings.
💡 Bonus point to mention: For catch-all API routes like `[...slug]`, the param becomes an array of segments, exactly as with catch-all page routes.

**Q3: How would you design RESTful endpoints for a resource using dynamic API routes?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: I would use a collection route `app/api/posts/route.js` exporting `GET` (list) and `POST` (create), and a dynamic item route `app/api/posts/[id]/route.js` exporting `GET` (read one), `PUT`/`PATCH` (update), and `DELETE` (remove). This maps URLs and methods to REST conventions: the collection handles many, the dynamic route handles one by id. It keeps the API predictable, cache-friendly, and easy for clients to consume.
💡 Bonus point to mention: Following REST conventions also lets HTTP caching and idempotency rules apply correctly — GETs are cacheable and PUT/DELETE are safely retryable.

**Q4: How would you secure and validate a dynamic API route that mutates data?**
🏢 *Asked at: Stripe, Razorpay (senior)*
✅ Answer: I would authenticate the request (session or token), authorize that the user may act on that specific resource id, and validate both the param and the body against a schema before any mutation. I would sanitize the id before using it in a database query to prevent injection, return correct status codes (401/403/404/400), and avoid leaking whether a resource exists to unauthorized users. Adding rate limiting protects against abuse. This layers authentication, authorization, validation, and safe data access.
💡 Bonus point to mention: Checking ownership (not just authentication) prevents the classic Insecure Direct Object Reference bug, where a logged-in user accesses another user's resource by changing the id.

**Q5: What are the limitations and edge cases of dynamic API routes at scale?**
🏢 *Asked at: Google, Meta (staff/full-stack)*
✅ Answer: Dynamic API routes accept arbitrary values, so they can be probed with invalid or malicious ids, hit with high-cardinality traffic that defeats caching, and abused for enumeration attacks. They are also stateless in serverless environments, so per-request setup like database connections needs pooling to avoid exhaustion. Mitigations include strict validation, authorization checks, caching where appropriate, connection pooling, and rate limiting. The flexibility of matching any id is powerful but requires deliberate safeguards.
💡 Bonus point to mention: Resource enumeration (guessing sequential ids to harvest data) is a real risk, often mitigated by using non-sequential identifiers like UUIDs alongside proper authorization.

---

## 🔗 Navigation

⬅️ Previous: [02 — Creating API Routes](./02-creating-api-routes.md)
➡️ Next: [04 — Middleware](./04-middleware.md)
🏠 Module Home: [05 — API Routes](./README.md)
