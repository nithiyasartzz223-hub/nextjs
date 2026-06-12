# Creating API Routes (GET, POST, PUT, DELETE)

## 🤔 What is this? (Plain English First)

Think of an API route as a **front desk with different service windows**. One window is for *picking up* items (GET), one for *dropping off* new items (POST), one for *updating* your order (PUT), and one for *cancelling* (DELETE). You export one function per window, and each handles its own kind of request.

---

## 🧠 The Simple Explanation

1. **Each HTTP method maps to an exported function.** In `route.js`, you export a function named exactly `GET`, `POST`, `PUT`, or `DELETE`. Next.js calls the right one based on the request type.

2. **GET reads data.** It returns information without changing anything — like fetching a list of products.

3. **POST creates data.** It takes a body (the new data) and creates something — like submitting a contact form or adding a product. [A request body is the data sent along with the request, usually JSON.]

4. **PUT updates data.** It replaces or modifies an existing item, identified usually by an ID.

5. **DELETE removes data.** It deletes an item. You read which item from the URL or body, then remove it and confirm.

6. **You read input and return a `Response`.** You read the body with `await request.json()`, read query strings from `request.url`, and return data with `Response.json(...)`, optionally setting a status code.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React + Express | Next.js route handlers |
|-----------|------------------------|------------------------|
| Define a GET | `app.get("/x", handler)` | `export async function GET()` |
| Define a POST | `app.post("/x", handler)` | `export async function POST(request)` |
| Read JSON body | `req.body` (with middleware) | `await request.json()` |
| Send JSON | `res.json(data)` | `return Response.json(data)` |
| Where it lives | Separate server file | `app/api/.../route.js` |

```js
// ❌ REACT WAY (Express backend)
// File: server/products.js
const express = require("express");
const router = express.Router();

router.get("/products", (req, res) => {       // GET
  res.json([{ id: 1, name: "Shoes" }]);
});
router.post("/products", (req, res) => {      // POST
  const newProduct = req.body;                // needs body-parser middleware
  res.status(201).json({ created: newProduct });
});
module.exports = router;
```

```js
// ✅ NEXT.JS WAY (one file, method-named exports)
// File: app/api/products/route.js
// GET -> list products
export async function GET() {
  return Response.json([{ id: 1, name: "Shoes" }]); // 200 OK by default
}

// POST -> create a product
export async function POST(request) {
  const body = await request.json();               // read the JSON body
  // (In a real app you'd save to a database here.)
  return Response.json({ created: body }, { status: 201 }); // 201 Created
}
```

**Why Next.js wins here:** With Express you set up a separate server, register routes imperatively, and add body-parsing middleware. In Next.js, a single `route.js` file holds one clearly-named function per method, body parsing is built in via `request.json()`, and responses use the Web-standard `Response` object. It is colocated, declarative, and requires no separate server.

---

## 💻 Running Code Example

A complete in-memory "tasks" API supporting all four methods, plus a client page that uses POST.

```js
// File: app/api/tasks/route.js
// A simple in-memory task list (resets when the server restarts — demo only).
let tasks = [                                        // module-level "database"
  { id: 1, title: "Learn API routes", done: false },
];
let nextId = 2;                                       // id counter for new tasks

// GET /api/tasks -> return all tasks
export async function GET() {
  return Response.json(tasks);                        // 200 OK with the list
}

// POST /api/tasks -> create a new task from the request body
export async function POST(request) {
  const body = await request.json();                  // { title: "..." }
  if (!body.title) {                                  // basic validation
    return Response.json({ error: "title is required" }, { status: 400 });
  }
  const task = { id: nextId++, title: body.title, done: false };
  tasks.push(task);                                   // add to the list
  return Response.json(task, { status: 201 });        // 201 Created
}

// PUT /api/tasks -> toggle a task's "done" status by id
export async function PUT(request) {
  const body = await request.json();                  // { id: number }
  const task = tasks.find((t) => t.id === body.id);   // find the task
  if (!task) {
    return Response.json({ error: "not found" }, { status: 404 });
  }
  task.done = !task.done;                              // flip done/undone
  return Response.json(task);                          // 200 OK with updated task
}

// DELETE /api/tasks -> remove a task by id (id read from the query string)
export async function DELETE(request) {
  const { searchParams } = new URL(request.url);      // parse the URL
  const id = Number(searchParams.get("id"));          // ?id=1
  tasks = tasks.filter((t) => t.id !== id);           // remove it
  return Response.json({ deleted: id });              // confirm deletion
}
```

```jsx
// File: app/tasks/page.js
// A client page that adds a task via POST and shows the result.
"use client";                                          // needs interactivity
import { useState } from "react";

export default function TasksPage() {
  const [title, setTitle] = useState("");              // input value
  const [result, setResult] = useState(null);          // server response

  async function addTask() {
    const res = await fetch("/api/tasks", {            // call our POST handler
      method: "POST",                                  // specify the method
      headers: { "Content-Type": "application/json" }, // sending JSON
      body: JSON.stringify({ title }),                 // the request body
    });
    setResult(await res.json());                        // store the created task
  }

  return (
    <main>
      <h1>✅ Add a Task</h1>
      <input value={title} onChange={(e) => setTitle(e.target.value)} />
      <button onClick={addTask}>Add</button>
      {result && <pre>{JSON.stringify(result, null, 2)}</pre>} {/* show response */}
    </main>
  );
}
```

### 🖥️ What You Will See

- Visiting `/api/tasks` in the browser (a GET) shows the JSON array of tasks.
- On `/tasks`, typing a title and clicking "Add" sends a POST; the new task (with an `id` and `done: false`) appears as formatted JSON below the button.
- Sending an empty title returns a 400 error JSON `{"error":"title is required"}`.
- Using a tool like `curl` to PUT toggles a task's `done`, and DELETE with `?id=1` returns `{"deleted":1}`.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    Req["Incoming request to /api/tasks"] --> Method{"Which HTTP method?"}
    Method -->|GET| G["GET() returns all tasks"]
    Method -->|POST| P["POST() reads body, creates task (201)"]
    Method -->|PUT| U["PUT() finds + updates task"]
    Method -->|DELETE| D["DELETE() reads id, removes task"]
    G --> Resp["Response.json(...)"]
    P --> Resp
    U --> Resp
    D --> Resp
```

**Reading this diagram:** A request arrives at the `/api/tasks` endpoint. Next.js inspects the HTTP method (the diamond) and routes it to the matching exported function: GET lists tasks, POST creates one, PUT updates one, DELETE removes one. Each handler does its work and returns a `Response.json(...)`. The single file cleanly separates behavior by method, and unhandled methods automatically receive a 405 "Method Not Allowed" response.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Forgetting `await` when reading the request body.
✅ **Fix:** Use `const body = await request.json();`.
💡 **Why:** `request.json()` returns a promise, so without `await` you get a pending promise instead of the data.

❌ **Mistake:** Not setting a status code for errors, returning 200 even on failure.
✅ **Fix:** Return appropriate codes: 400 for bad input, 404 for not found, 201 for created.
💡 **Why:** Clients and tools rely on status codes to detect success or failure; always-200 hides errors and breaks integrations.

❌ **Mistake:** Lowercasing the export name (`get`, `post`).
✅ **Fix:** Export exactly uppercase `GET`, `POST`, `PUT`, `DELETE`.
💡 **Why:** Next.js matches handlers by the exact uppercase method name, so lowercased exports are never called.

---

## 🎯 Interview Questions & Answers

**Q1: How do you handle different HTTP methods in a Next.js App Router API route?**
🏢 *Asked at: commonly asked in mid full-stack interviews (Freshworks, Razorpay)*
✅ Answer: In the App Router you create a `route.js` file and export an async function for each method, named exactly `GET`, `POST`, `PUT`, `DELETE`, etc. Next.js dispatches incoming requests to the matching function based on the method, and any method without an exported handler automatically returns 405. You read input via the `request` object — `await request.json()` for the body and the URL for query params — and return a Web-standard `Response`, often with `Response.json(data, { status })`. This keeps all methods for an endpoint colocated in one file.
💡 Bonus point to mention: Because handlers use the Web `Request`/`Response` APIs, the same patterns work across Node and Edge runtimes, making the code portable.

**Q2: How do you read the request body and query parameters in a route handler?**
🏢 *Asked at: Vercel*
✅ Answer: You read a JSON body with `const body = await request.json()`, which parses the incoming payload, or `request.formData()` for form submissions. For query parameters you construct a URL object with `new URL(request.url)` and use `searchParams.get("key")`. Headers are available via `request.headers.get(...)` and cookies via the `cookies()` helper. These are standard Web Request APIs, so the patterns are familiar and runtime-agnostic.
💡 Bonus point to mention: Always validate parsed input before using it, since the body is untrusted client data — a missing validation step is a common security and reliability bug.

**Q3: When would you use POST versus PUT versus PATCH?**
🏢 *Asked at: Swiggy, Meesho*
✅ Answer: POST is for creating a new resource or triggering an action and is not idempotent — repeating it creates multiple resources. PUT replaces an entire existing resource and is idempotent — repeating it yields the same result. PATCH applies a partial update to specific fields. Choosing correctly communicates intent, enables safe retries for idempotent methods, and aligns with REST conventions that clients and caches rely on. The distinction is create/action (POST) vs full replace (PUT) vs partial update (PATCH).
💡 Bonus point to mention: Idempotency matters for reliability — clients can safely retry PUT/DELETE after a network failure, but retrying POST risks duplicate creation unless you add an idempotency key.

**Q4: How would you build a production-grade POST endpoint for a form submission?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would parse and strictly validate the body (using a schema validator like Zod), return 400 with clear errors on invalid input, and sanitize data before persistence to prevent injection. I would add rate limiting and possibly CSRF/auth checks, handle the database write with proper error handling returning correct status codes, and avoid leaking internal errors in the response. I would also make it idempotent where feasible and log failures for observability. This covers validation, security, correctness, and resilience.
💡 Bonus point to mention: Returning structured, field-level validation errors lets the client render precise form feedback, which is a UX detail senior interviewers appreciate.

**Q5: What are the runtime and scaling considerations for API route handlers?**
🏢 *Asked at: Google, Meta (staff/full-stack)*
✅ Answer: Route handlers can run on the Node.js runtime (full APIs, but heavier cold starts) or the Edge runtime (fast, globally distributed, but a limited API surface and no full Node modules). In serverless deployments they are stateless and have execution-time limits, so long-running work, persistent connections, or in-memory state across requests are unreliable. You scale by keeping handlers stateless, offloading heavy/async work to queues, caching responses, and choosing the runtime to match the APIs and latency needs. These choices directly affect performance and cost.
💡 Bonus point to mention: In-memory state (like the demo task array) does not persist across serverless instances or restarts, so production endpoints must use a real datastore — a subtle but critical correctness point.

---

## 🔗 Navigation

⬅️ Previous: [01 — What Are API Routes](./01-what-are-api-routes.md)
➡️ Next: [03 — Dynamic API Routes](./03-dynamic-api-routes.md)
🏠 Module Home: [05 — API Routes](./README.md)
