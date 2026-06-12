# Vercel Deployment

## 🤔 What is this? (Plain English First)

Deploying to Vercel is like **handing your finished recipe to a restaurant chain that instantly opens locations worldwide**. You give them the recipe (your code via GitHub), and they cook and serve it from kitchens close to every customer — automatically, every time you update the recipe.

---

## 🧠 The Simple Explanation

1. **Deploying means putting your app on the public internet.** On your computer, only you can see `localhost:3000`. Deployment makes it available at a real URL anyone can visit.

2. **Vercel is the company behind Next.js.** [Vercel is a hosting platform built specifically for Next.js.] Because they make Next.js, deploying there requires almost zero configuration — every Next.js feature "just works."

3. **It deploys from your Git repository.** You connect your GitHub repo to Vercel. Every time you `git push`, Vercel automatically builds and deploys the new version. [This is called continuous deployment — ship on every push.]

4. **It builds and serves globally.** Vercel runs `next build`, then serves static pages from a global CDN and runs server code in serverless functions close to users. You do not manage servers.

5. **Preview deployments for every branch.** Each Git branch or pull request gets its own preview URL, so you can test changes live before merging to production.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Manual hosting (DIY) | Vercel + Next.js |
|-----------|----------------------|------------------|
| Build step | You run and configure it | Automatic on push |
| Servers | You provision and maintain | Managed (serverless) |
| Global delivery | You set up a CDN | Built-in global CDN |
| SSR/ISR support | You configure infrastructure | Works out of the box |
| Preview environments | You build them | Automatic per branch/PR |

```bash
# ❌ DIY WAY (manual server)
# File: terminal (conceptual)
npm run build                 # build the app yourself
# provision a Linux server, install Node, copy files...
scp -r .next user@myserver:/var/www/app   # copy build to a server
ssh user@myserver "pm2 start npm -- start" # run + keep it alive yourself
# ...then configure NGINX, a CDN, SSL certificates, scaling... (a lot of work)
```

```bash
# ✅ VERCEL WAY
# File: terminal
# Option A (CLI): from your project folder
npm i -g vercel               # install the Vercel CLI once
vercel                        # follow prompts -> instant deploy + URL

# Option B (Git, recommended): no terminal needed after setup
#   1) Push your repo to GitHub
#   2) Import the repo at vercel.com
#   3) Every "git push" auto-builds and deploys
```

**Why Vercel wins here:** The DIY route means provisioning servers, configuring NGINX, SSL, a CDN, process managers, and scaling — all yourself, and SSR/ISR add even more setup. Vercel, made by the Next.js team, detects your project automatically, runs the build, serves static assets from a global CDN, runs server code as serverless functions, and redeploys on every push — with preview URLs for each branch. You ship in minutes instead of days.

---

## 💻 Running Code Example

The full step-by-step deployment, plus a small config to verify it works.

```bash
# File: terminal — Step-by-step Vercel deployment via Git

# Step 1: Make sure your app builds locally (catch errors before deploying).
npm run build
# You should see a successful build with a list of routes.

# Step 2: Commit and push your code to GitHub.
git add .
git commit -m "Ready to deploy"
git push origin main

# Step 3: Go to https://vercel.com, sign in with GitHub.

# Step 4: Click "Add New... > Project", import your GitHub repo.

# Step 5: Vercel auto-detects Next.js. Confirm settings:
#   - Framework Preset: Next.js (auto-detected)
#   - Build Command: next build (default)
#   - Output: handled automatically
#   - Add any Environment Variables here (see next lesson).

# Step 6: Click "Deploy". Wait ~1-2 minutes.

# Step 7: Vercel gives you a live URL like https://your-app.vercel.app
```

```js
// File: app/page.js
// A simple homepage to confirm the deployment is live.
export default function Home() {
  return (
    <main>
      <h1>🚀 Deployed on Vercel!</h1>           {/* visible at your live URL */}
      <p>Every git push redeploys this automatically.</p>
    </main>
  );
}
```

### 🖥️ What You Will See

After clicking Deploy, Vercel shows a build log streaming the `next build` output. On success, you get a confetti animation and a live URL like `https://your-app.vercel.app`. Visiting it shows "🚀 Deployed on Vercel!". From then on, every `git push` to your main branch triggers an automatic rebuild and redeploy, and each pull request gets its own preview URL for testing before merge.

---

## 🔄 Flow Diagram

```mermaid
flowchart LR
    A["git push to GitHub"] --> B["Vercel detects the push"]
    B --> C["Runs next build"]
    C --> D{"Build OK?"}
    D -->|No| E["Show build error log (not deployed)"]
    D -->|Yes| F["Deploy: static -> CDN, server code -> serverless"]
    F --> G["Live at your-app.vercel.app"]
    H["Push to a branch / PR"] --> I["Separate preview URL"]
```

**Reading this diagram:** Pushing to GitHub triggers Vercel, which runs `next build`. If the build fails, Vercel shows the error log and does *not* deploy, keeping your live site safe. If it succeeds, Vercel deploys static pages to its global CDN and server code to serverless functions, and your app goes live. The bottom path shows that pushes to non-production branches or pull requests get their own isolated preview URLs, so you can test changes before they reach production.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Pushing code that fails `next build` and being surprised the deploy fails.
✅ **Fix:** Run `npm run build` locally before pushing to catch errors early.
💡 **Why:** Vercel runs the same build; if it fails locally it will fail on Vercel, so local verification saves a failed deploy.

❌ **Mistake:** Forgetting to add environment variables in the Vercel dashboard.
✅ **Fix:** Add all required env vars in Project Settings → Environment Variables.
💡 **Why:** `.env.local` is not deployed (it is gitignored), so the live app lacks those secrets and breaks unless you set them in Vercel.

❌ **Mistake:** Assuming `localhost` URLs will work in production.
✅ **Fix:** Use environment-based URLs (e.g., `NEXTAUTH_URL`) set to the live domain.
💡 **Why:** Hardcoded `http://localhost:3000` references fail in production because the deployed app runs on a different domain.

---

## 🎯 Interview Questions & Answers

**Q1: How do you deploy a Next.js app to Vercel?**
🏢 *Asked at: commonly asked in junior/mid frontend interviews (Freshworks, Razorpay)*
✅ Answer: The simplest path is connecting your GitHub repository to Vercel: you push your code, import the repo at vercel.com, and Vercel auto-detects Next.js, runs `next build`, and deploys — serving static assets from its global CDN and server code as serverless functions. After that, every push triggers an automatic redeploy, and each branch or pull request gets a preview URL. You can also deploy via the Vercel CLI with the `vercel` command. Environment variables are configured in the project settings.
💡 Bonus point to mention: Because Vercel builds Next.js, features like SSR, ISR, image optimization, and middleware map directly to its infrastructure with zero extra configuration.

**Q2: What happens during a Vercel deployment, and how are different Next.js features served?**
🏢 *Asked at: Vercel*
✅ Answer: Vercel runs `next build`, which produces static pages, server-rendered routes, and serverless/edge functions. Static and ISR pages are served from the global CDN for speed; SSR routes and API routes run as serverless functions invoked per request; and middleware runs on the Edge network close to users. ISR pages are cached and regenerated per their revalidation settings. This mapping is automatic because Vercel is purpose-built for Next.js, so each rendering strategy lands on the appropriate infrastructure.
💡 Bonus point to mention: This is why choosing SSG/ISR vs SSR per route has direct cost and latency implications on Vercel — static hits the CDN cheaply, while SSR invokes a function each time.

**Q3: What are preview deployments and why are they useful?**
🏢 *Asked at: Netlify, Vercel*
✅ Answer: Preview deployments are isolated, fully-functional deployments automatically created for each branch or pull request, each with its own unique URL. They let you and reviewers test changes in a production-like environment before merging to the main branch, catching issues that local testing might miss. They enable safer collaboration, stakeholder review, and automated checks against a real deployment. Production is only updated when changes merge to the production branch.
💡 Bonus point to mention: Preview URLs are great for sharing work-in-progress with non-technical stakeholders and for running end-to-end tests against a real deployment in CI.

**Q4: How would you set up a safe, automated deployment workflow for a team?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would use Git-based deployment with a protected production branch, so changes flow through pull requests that each get a preview deployment for review and automated tests. I would configure environment variables per environment (development, preview, production) in Vercel, require passing CI checks before merge, and keep the production branch deployable at all times. Rollbacks would rely on Vercel's instant redeploy of a previous build. This gives continuous deployment with guardrails.
💡 Bonus point to mention: Per-environment environment variables prevent staging secrets from leaking into production and let preview deployments safely point at non-production services.

**Q5: What deployment platform considerations matter for a Next.js app, and when might you not use Vercel?**
🏢 *Asked at: Google, Meta (staff/full-stack)*
✅ Answer: Key considerations are support for SSR/ISR (needs a Node or compatible runtime), edge middleware, image optimization, and serverless function limits like execution time and cold starts. Vercel supports all natively, but you might choose alternatives — self-hosting via a Node server or Docker, or platforms like AWS or Cloudflare — for cost control at scale, specific compliance/data-residency needs, or to consolidate with existing infrastructure. The trade-off is Vercel's zero-config convenience versus the control and potential cost savings of self-managed infrastructure. Self-hosting requires replicating ISR caching and image optimization yourself.
💡 Bonus point to mention: Self-hosting Next.js is fully supported via `next start` or a standalone output, but you must recreate the CDN caching, ISR persistence, and image optimizer that Vercel provides automatically.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — Environment Variables](./02-environment-variables.md)
🏠 Module Home: [10 — Deployment](./README.md)
