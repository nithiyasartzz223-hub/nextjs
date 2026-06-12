# Installing Next.js

## 🤔 What is this? (Plain English First)

Installing Next.js is like using a **meal-kit delivery service**: instead of buying every ingredient separately, you run one command and a complete, ready-to-cook project box arrives at your door — all the folders, files, and tools pre-measured and labeled.

---

## 🧠 The Simple Explanation

1. **You need Node.js first.** [Node.js is a program that lets your computer run JavaScript outside the browser — it is the "stove" everything else cooks on.] Next.js is built with JavaScript tools that run on Node.js, so it must be installed first. Get it from [nodejs.org](https://nodejs.org) and choose the LTS [Long-Term Support: the stable, well-tested version] release.

2. **You use a single command.** The command `npx create-next-app@latest` downloads and runs an official tool that builds a complete Next.js project for you. [`npx` is a helper that runs a tool once without permanently installing it — like renting a tool instead of buying it.]

3. **It asks you questions.** The tool asks a few setup questions (TypeScript? Tailwind? App Router?). Each answer customizes your project. We will explain every single prompt below so none of them are scary.

4. **It creates a folder.** When it finishes, you have a new folder containing everything: your code, the tools, and a ready-to-run website. You then start it with `npm run dev`.

---

## ⚛️ React Way vs Next.js Way

| Dimension | React (Create React App / Vite) | Next.js (create-next-app) |
|-----------|---------------------------------|---------------------------|
| Install command | `npx create-react-app my-app` | `npx create-next-app@latest my-app` |
| Routing included? | No — add React Router after | Yes — file-based, ready immediately |
| Server rendering ready? | No | Yes, out of the box |
| Setup prompts | Few or none | Guided prompts (TypeScript, Tailwind, etc.) |
| Dev server command | `npm start` | `npm run dev` |

```bash
# ❌ REACT WAY
# File: terminal
npx create-react-app my-app   # creates a client-only React app
cd my-app                     # enter the folder
npm install react-router-dom  # you must ADD routing yourself
npm start                     # start the dev server (client-rendered only)
```

```bash
# ✅ NEXT.JS WAY
# File: terminal
npx create-next-app@latest my-course-app  # creates a full Next.js app with routing built in
cd my-course-app                          # enter the folder
npm run dev                               # start the dev server (server + client ready)
```

**Why Next.js wins here:** With Create React App you finish setup and *still* have to install and wire routing before building a multi-page site. `create-next-app` hands you routing, rendering, and optimization already configured, so you go from "command" to "building real pages" in one step.

---

## 💻 Running Code Example

Below is the exact terminal session, with every prompt explained.

```bash
# File: terminal
# Step 1: Run the official Next.js project creator.
npx create-next-app@latest my-course-app

# The tool then asks you a series of questions. Here is each one explained:

# ✔ Would you like to use TypeScript? › No / Yes
#   TypeScript [a version of JavaScript that catches type mistakes before you run code].
#   Beginners can choose "No" to keep it simple; choose "Yes" if a job posting wants it.

# ✔ Would you like to use ESLint? › No / Yes
#   ESLint [a tool that warns you about likely bugs and bad code style].
#   Choose "Yes" — it gently keeps your code clean.

# ✔ Would you like to use Tailwind CSS? › No / Yes
#   Tailwind CSS [a styling toolkit where you add ready-made classes like "text-blue-500"
#   directly in your HTML instead of writing separate CSS files].
#   Choose "Yes" if you want fast styling (we use it later in this course).

# ✔ Would you like to use `src/` directory? › No / Yes
#   This puts your code inside a "src" folder to keep the root tidy.
#   Either is fine; "No" keeps paths shorter for beginners.

# ✔ Would you like to use App Router? (recommended) › No / Yes
#   App Router [the modern Next.js routing system using an "app/" folder].
#   Choose "Yes" — it is the current standard this course teaches.

# ✔ Would you like to customize the default import alias? › No / Yes
#   This lets you write "@/components" instead of long "../../../" paths.
#   Choose "No" to accept the sensible default.
```

```bash
# File: terminal
# Step 2: Move into your new project folder.
cd my-course-app

# Step 3: Start the development server (a live preview that auto-refreshes).
npm run dev
```

### 🖥️ What You Will See

After answering the prompts, the tool prints progress lines like "Installing dependencies" and finishes with "Success! Created my-course-app". When you run `npm run dev`, the terminal shows:

```
  ▲ Next.js 14.x.x
  - Local:        http://localhost:3000
 ✓ Ready in 1.2s
```

Open `http://localhost:3000` in your browser and you will see the default Next.js welcome page with the Next.js logo and starter links. Editing `app/page.js` and saving will instantly update the page in the browser — no manual refresh needed.

---

## 🔄 Flow Diagram

```mermaid
flowchart LR
    A[Install Node.js] --> B[Run npx create-next-app@latest]
    B --> C{Answer setup prompts}
    C --> D[Tool downloads tools and builds project folder]
    D --> E[cd into project folder]
    E --> F[Run npm run dev]
    F --> G[Open localhost:3000]
    G --> H[See your live Next.js app]
```

**Reading this diagram:** Each box is one action, and the arrows show the required order. You must install Node.js before anything else (left). Running `create-next-app` triggers the setup prompts (the diamond), after which the tool builds your project folder. You then enter that folder, start the dev server, open the local address in your browser, and see your running app. Skipping or reordering steps — for example running `npm run dev` before entering the folder — will fail.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Running `npm run dev` from the wrong folder (outside the project).
✅ **Fix:** Always `cd my-course-app` into the created folder first.
💡 **Why:** The dev command reads configuration that only exists inside the project folder, so running it elsewhere throws "missing script: dev."

❌ **Mistake:** Installing an outdated Node.js version.
✅ **Fix:** Install the current LTS version from nodejs.org and verify with `node -v`.
💡 **Why:** Modern Next.js requires a recent Node.js; an old version causes cryptic install or runtime errors.

❌ **Mistake:** Forgetting `@latest` and getting an old project template.
✅ **Fix:** Always run `npx create-next-app@latest`.
💡 **Why:** Without `@latest`, npx may reuse a cached old version, giving you outdated defaults and missing features.

---

## 🎯 Interview Questions & Answers

**Q1: What command creates a new Next.js project and what does it set up for you?**
🏢 *Asked at: commonly asked in junior frontend interviews (Zoho, Freshworks)*
✅ Answer: The command is `npx create-next-app@latest`, which runs Next.js's official scaffolding tool. It generates a complete project: the routing structure (App Router by default), a sample page, configuration files, and your chosen options like TypeScript, ESLint, and Tailwind. It also installs all dependencies, so right after it finishes you can run `npm run dev` and have a working app. This saves the manual wiring you would do with a plain React setup.
💡 Bonus point to mention: `npx` runs the creator without a permanent global install, and `@latest` guarantees you get the newest template rather than a cached older one.

**Q2: What does the App Router prompt do, and why is it recommended?**
🏢 *Asked at: Vercel*
✅ Answer: Choosing "Yes" to App Router scaffolds your project using the `app/` directory, which is Next.js's modern routing system built around React Server Components, nested layouts, and conventions like `loading.tsx` and `error.tsx`. It is recommended because it is the actively-developed standard with better performance and data-fetching ergonomics than the older Pages Router. Selecting it means new features and documentation will apply directly to your project.
💡 Bonus point to mention: The Pages Router still works and is supported, and the two can even coexist, but new projects should start with App Router unless a specific dependency forces otherwise.

**Q3: TypeScript vs JavaScript at project creation — how would you decide?**
🏢 *Asked at: Razorpay, CRED*
✅ Answer: Choose TypeScript when the project is non-trivial, has multiple contributors, or when job requirements demand it, because TypeScript catches type errors before runtime and improves editor autocompletion and refactoring safety. Choose plain JavaScript for quick learning exercises or tiny prototypes where setup speed matters more than type safety. For a real production app, TypeScript is usually the better default despite the small upfront learning cost.
💡 Bonus point to mention: You can adopt TypeScript incrementally later — Next.js supports mixing `.js` and `.ts` files — so the choice is not permanently binding.

**Q4: A teammate's `npm run dev` fails with "missing script: dev." How do you debug it?**
🏢 *Asked at: Browserstack, Postman*
✅ Answer: I would first confirm they are inside the project directory, because the `dev` script lives in that project's `package.json`; running it elsewhere produces exactly that error. Next I would open `package.json` and verify the `scripts` section actually contains a `dev` entry. I would also check that `npm install` completed so dependencies exist. This methodical check — right folder, correct script, installed dependencies — resolves the vast majority of these cases.
💡 Bonus point to mention: If the project was created with a different package manager (yarn or pnpm), mixing managers can also cause script or lockfile issues, so aligning on one manager prevents it.

**Q5: How would you set up a reproducible, team-wide Next.js project bootstrap to avoid "works on my machine" issues?**
🏢 *Asked at: Google, Stripe (senior)*
✅ Answer: I would pin the Node.js version (for example with an `.nvmrc` file), commit the lockfile so everyone installs identical dependency versions, and standardize on a single package manager. I would document the exact `create-next-app` options used and capture shared config like ESLint and TypeScript settings in the repository. For full reproducibility I might add a containerized dev environment so the runtime is identical across machines and CI.
💡 Bonus point to mention: Committing the lockfile is the single highest-impact step, because it eliminates dependency-version drift that causes the most "works on my machine" bugs.

---

## 🔗 Navigation

⬅️ Previous: [02 — Next.js vs React](./02-nextjs-vs-react.md)
➡️ Next: [04 — Project Structure](./04-project-structure.md)
🏠 Module Home: [00 — Setup](./README.md)
