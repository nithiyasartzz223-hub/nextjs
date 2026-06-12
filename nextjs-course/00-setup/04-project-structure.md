# Project Structure

## 🤔 What is this? (Plain English First)

A fresh Next.js project is like a **brand-new house**: the `app/` folder is your **living room** where guests (visitors) go, the `public/` folder is your **front yard** that everyone can see, and the `node_modules/` folder is your **basement storage** packed with tools you rarely open but always rely on.

---

## 🧠 The Simple Explanation

1. **`create-next-app` builds the whole house at once.** Every folder has a clear job. You do not need to touch most of them at first — but knowing what each does removes all the mystery.

2. **The `app/` folder is where you spend 90% of your time.** This is where your pages and layouts live. The file `app/page.js` is your homepage; `app/layout.js` is the shared frame around every page.

3. **The `public/` folder holds files served exactly as-is.** Images, icons, and other static files [static means unchanging — served exactly as stored, not generated] go here and are reachable directly by URL.

4. **Configuration files live at the root.** Files like `package.json` (the project's ID card and tool list) and `next.config.js` (Next.js settings) sit at the top level.

5. **`node_modules/` is automatic.** It stores every downloaded tool. You never edit it, never commit it to Git, and can always rebuild it with `npm install`.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React (Create React App) | Next.js (App Router) |
|-----------|--------------------------|----------------------|
| Entry point | `src/index.js` mounts the app | `app/layout.js` + `app/page.js` |
| Pages location | One root component; you build routing | Each folder in `app/` is a route |
| Static assets | `public/` folder | `public/` folder (same idea) |
| Global shell | You wrap components manually | `app/layout.js` wraps everything |
| Config | `package.json`, maybe CRA hidden config | `next.config.js`, `package.json` |

```text
// ❌ REACT WAY (Create React App)
// File: project structure
my-app/
├── public/
│   └── index.html      // the single HTML page everything mounts into
├── src/
│   ├── index.js        // the entry: mounts <App /> into index.html
│   ├── App.js          // your root component; you add routing here
│   └── components/     // your components (you organize this yourself)
└── package.json        // dependencies + scripts
```

```text
// ✅ NEXT.JS WAY (App Router)
// File: project structure
my-course-app/
├── app/
│   ├── layout.js       // shared frame (navbar/footer) around every page
│   ├── page.js         // the homepage, served at "/"
│   └── globals.css     // global styles loaded everywhere
├── public/             // static files served as-is (images, icons)
├── next.config.js      // Next.js configuration
├── package.json        // dependencies + scripts (dev, build, start)
└── node_modules/       // all installed tools (auto-generated)
```

**Why Next.js wins here:** In React you decide and wire up the routing structure yourself, so two projects can look completely different. In Next.js the `app/` folder convention means every project shares the same predictable layout — anyone can open any Next.js repo and immediately know where pages, layouts, and assets live.

---

## 💻 Running Code Example

Here is an annotated tour of every important file a new App Router project generates.

```text
// File: my-course-app/ (full annotated tree)
my-course-app/
│
├── app/                      # 🛋️ The living room — your pages and layouts live here
│   ├── favicon.ico           # the little icon shown in the browser tab
│   ├── globals.css           # CSS applied to the whole site
│   ├── layout.js             # the shared wrapper (html/body, navbar, footer)
│   └── page.js               # the homepage, served at the URL "/"
│
├── public/                   # 🌳 The front yard — files anyone can access by URL
│   ├── next.svg              # a sample image (reachable at /next.svg)
│   └── vercel.svg            # another sample image
│
├── node_modules/             # 🏚️ The basement — every installed tool (never edit)
│
├── .gitignore                # tells Git which files to NOT save (e.g. node_modules)
├── next.config.js            # ⚙️ Next.js settings (images, redirects, etc.)
├── package.json              # 🪪 project ID card: name, scripts, dependency list
├── package-lock.json         # exact versions of every dependency (for reproducibility)
└── README.md                 # notes about the project
```

```js
// File: app/layout.js
// The layout is the shared "frame" wrapped around EVERY page in the app.
import "./globals.css"; // load global styles for the whole site

export const metadata = {        // metadata describes the site to browsers/Google
  title: "My Course App",        // the text shown in the browser tab
  description: "Learning Next.js", // used by search engines as the page summary
};

export default function RootLayout({ children }) {
  // "children" is whatever page is currently being shown.
  return (
    <html lang="en">             {/* the root HTML element; lang helps accessibility */}
      <body>{children}</body>    {/* the current page is injected here */}
    </html>
  );
}
```

### 🖥️ What You Will See

If you list the project folder in your terminal (`ls` on Mac/Linux, `dir` on Windows), you will see the `app`, `public`, and `node_modules` folders plus the config files exactly as shown above. Opening `app/page.js` and `app/layout.js` reveals the starter homepage and the shared frame. When you run the app, `layout.js` provides the surrounding HTML and `page.js` fills in the homepage content inside it.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    URL["Browser requests /"] --> Layout["app/layout.js (the frame)"]
    Layout --> Page["app/page.js (the homepage content)"]
    Page --> HTML["Final HTML = frame + page content"]
    HTML --> Browser["Browser displays the full page"]
    Public["public/ files"] -. served directly by URL .-> Browser
```

**Reading this diagram:** When the browser requests the homepage (`/`), Next.js first applies `app/layout.js`, the shared frame that contains the `<html>` and `<body>` and any navbar/footer. It then injects `app/page.js`, the homepage content, into that frame's `children` slot. The combined result is the final HTML sent to the browser. The dotted arrow shows that files in `public/` bypass this process entirely — they are served directly whenever their URL is requested.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Committing the `node_modules/` folder to Git.
✅ **Fix:** Keep `node_modules/` in `.gitignore` and run `npm install` to rebuild it.
💡 **Why:** It contains thousands of files that are fully reproducible from `package.json`, so committing it bloats the repo and causes merge conflicts.

❌ **Mistake:** Putting images meant to be public deep inside `app/` and wondering why the URL fails.
✅ **Fix:** Place directly-served files in `public/`, then reference them as `/filename.png`.
💡 **Why:** Only `public/` files map straight to URLs; `app/` files are processed as routes and code, not static assets.

❌ **Mistake:** Deleting `app/layout.js` because "the page works without it."
✅ **Fix:** Keep the root layout — it is required and provides the `<html>` and `<body>` tags.
💡 **Why:** Without a root layout, Next.js has no HTML shell to render pages into, and the app will error.

---

## 🎯 Interview Questions & Answers

**Q1: What is the purpose of the `app/` directory in a Next.js project?**
🏢 *Asked at: commonly asked in junior frontend interviews (Freshworks, Zoho)*
✅ Answer: The `app/` directory is the heart of an App Router project — its folder structure defines the site's routes, and special files inside it have reserved meanings. `page.js` defines the content for a route, `layout.js` defines a shared wrapper around pages, and files like `loading.js` and `error.js` handle loading and error states. So `app/` is simultaneously your routing map and your component home.
💡 Bonus point to mention: Because routing is filesystem-based here, the directory structure *is* the configuration — there is no separate routes file to maintain.

**Q2: What is `app/layout.js` and why is the root layout mandatory?**
🏢 *Asked at: Vercel*
✅ Answer: `app/layout.js` defines UI that wraps every page beneath it, and the root layout specifically must render the `<html>` and `<body>` tags because Next.js renders all pages inside it. It is mandatory because it provides the document shell and persists across navigations, meaning shared elements like a navbar stay mounted while only the page content changes. Removing it leaves Next.js with no HTML structure to inject pages into.
💡 Bonus point to mention: Because the layout persists across route changes, state inside it (like an open sidebar) survives navigation — a key advantage over re-rendering the whole tree.

**Q3: What is the difference between the `public/` folder and the `app/` folder?**
🏢 *Asked at: Razorpay*
✅ Answer: The `public/` folder holds static assets served exactly as stored and addressable directly by URL — a file at `public/logo.png` is reachable at `/logo.png`. The `app/` folder holds your routes and React components, which Next.js processes, renders, and bundles rather than serving verbatim. In short, `public/` is for unchanging files, while `app/` is for code that produces pages.
💡 Bonus point to mention: Files in `public/` are not fingerprinted by the build, so for cache-busting of frequently-changing assets you often import images through `next/image` or the module system instead.

**Q4: Why should `node_modules/` never be committed, and how does the team still stay in sync?**
🏢 *Asked at: Browserstack, Postman*
✅ Answer: `node_modules/` is large, machine-specific, and fully reproducible, so committing it bloats the repository and invites merge conflicts. Teams stay in sync by committing `package.json` (which lists dependencies) and the lockfile (`package-lock.json` or equivalent), which pins exact versions. Each developer runs `npm install` to rebuild an identical `node_modules/` from those files. This keeps the repo lean while guaranteeing consistent dependencies.
💡 Bonus point to mention: The lockfile is what guarantees *exact* version parity; without it, `package.json` ranges could resolve to different versions on different machines.

**Q5: How would you organize a large Next.js App Router project's folder structure for maintainability?**
🏢 *Asked at: Google, Meta (senior frontend)*
✅ Answer: I would keep route segments in `app/` focused purely on routing and co-locate route-specific components, while extracting shared UI into a top-level `components/` directory and shared logic into `lib/` or `utils/`. I would use route groups (parentheses folders) to organize sections without affecting URLs, and colocate `loading.js`/`error.js` with the routes they serve. Clear separation between routing files and reusable modules keeps the project navigable as it grows.
💡 Bonus point to mention: Using the `@/` import alias and a consistent colocation convention dramatically reduces fragile relative imports like `../../../`, which is a real maintainability win at scale.

---

## 🔗 Navigation

⬅️ Previous: [03 — Installation](./03-installation.md)
➡️ Next: [Module 01 — Routing](../01-routing/README.md)
🏠 Module Home: [00 — Setup](./README.md)
