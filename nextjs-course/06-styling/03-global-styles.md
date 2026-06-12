# Global Styles

## 🤔 What is this? (Plain English First)

Global styles are like the **house rules posted at the front door** — they apply to everyone in every room. Things like "the default text font is Arial" or "links are blue" are decided once, globally, so you do not repeat them in every room (component).

---

## 🧠 The Simple Explanation

1. **Some styles should apply everywhere.** The base font, default text color, background, and CSS resets [a reset removes the browser's inconsistent default styles so you start from a clean slate] belong to the whole site, not one component.

2. **Global CSS lives in one file, imported once.** Typically `app/globals.css`. You import it in the root layout (`app/layout.js`), and it applies to every page.

3. **Import global CSS only in the root layout.** In the App Router, a plain (non-module) CSS file can only be imported in `app/layout.js`. This keeps global styles predictable and in one place.

4. **CSS variables shine here.** [A CSS variable stores a reusable value, like a brand color.] Define them globally (e.g. `--brand: #2563eb`) and use them anywhere, making theme changes a one-line edit.

5. **Use global styles sparingly.** Reserve them for true site-wide concerns (resets, fonts, variables, base element styles). Component-specific styling belongs in CSS Modules or Tailwind to avoid collisions.

---

## ⚛️ React Way vs Next.js Way

| Dimension | Plain React (CRA) | Next.js App Router |
|-----------|-------------------|--------------------|
| Global CSS file | `src/index.css` | `app/globals.css` |
| Where imported | `src/index.js` | `app/layout.js` (root only) |
| Applies to | Whole app | Whole app |
| Restriction | None | Non-module global CSS only in root layout |
| Best for | Resets, base styles | Resets, base styles, variables |

```jsx
// ❌ REACT WAY (Create React App)
// File: src/index.js
import "./index.css";                 // global CSS imported at the app entry point
import App from "./App";
// index.css applies to the whole app.
```

```jsx
// ✅ NEXT.JS WAY
// File: app/layout.js
import "./globals.css";               // global CSS imported in the ROOT layout only

export const metadata = { title: "My Site" };

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>          {/* global styles apply to everything inside */}
    </html>
  );
}
```

**Why the Next.js approach helps here:** Next.js intentionally restricts plain global CSS imports to the root layout. This prevents the chaos of global styles being imported from random components (where they could surprise other pages) and keeps all truly-global styling in one predictable place. Component-level styles are then handled by CSS Modules or Tailwind, giving a clean separation between "site-wide rules" and "component rules."

---

## 💻 Running Code Example

A global stylesheet with a reset, base styles, and CSS variables, used across the app.

```css
/* File: app/globals.css */
/* 1) A tiny reset: remove default margins and use border-box sizing. */
* {
  margin: 0;                          /* clear default margins everywhere */
  box-sizing: border-box;             /* padding/borders included in width */
}

/* 2) Define reusable theme variables on the root element. */
:root {
  --brand: #2563eb;                   /* brand blue */
  --text: #111827;                    /* default text color */
  --bg: #ffffff;                      /* page background */
  --font: system-ui, sans-serif;      /* default font stack */
}

/* 3) Base styles applied site-wide. */
body {
  color: var(--text);                 /* use the text variable */
  background: var(--bg);              /* use the background variable */
  font-family: var(--font);           /* use the font variable */
  line-height: 1.6;                   /* comfortable reading spacing */
}

/* 4) A global rule for all links, using the brand variable. */
a {
  color: var(--brand);                /* links use the brand color */
  text-decoration: none;              /* no underline by default */
}
```

```jsx
// File: app/layout.js
// Import the global stylesheet so it applies to every page.
import "./globals.css";

export const metadata = { title: "Global Styles Demo" };

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>          {/* every page inherits the global styles */}
    </html>
  );
}
```

```jsx
// File: app/page.js
// A page that inherits the global font, colors, and link styles automatically.
export default function Home() {
  return (
    <main style={{ padding: "2rem" }}>
      <h1>Welcome</h1>                  {/* uses global font + text color */}
      <p>
        This text uses the global styles. <a href="/about">Learn more</a>
      </p>                              {/* the link uses --brand color */}
    </main>
  );
}
```

### 🖥️ What You Will See

Every page renders with the system font, dark text on a white background, and comfortable line spacing — all from `globals.css`. Links appear in brand blue with no underline. Because the variables are defined globally, changing `--brand` to a different color in `globals.css` instantly recolors every link across the entire site, demonstrating the power of global CSS variables.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["app/globals.css (reset + variables + base styles)"] --> B["Imported in app/layout.js"]
    B --> C["Root layout wraps every page"]
    C --> D["Every page inherits the global styles"]
    E["Change --brand variable once"] --> F["All links/elements using it update everywhere"]
```

**Reading this diagram:** The global stylesheet defines resets, CSS variables, and base styles. It is imported once in the root layout, which wraps every page in the app — so every page inherits those styles automatically. The bottom path shows the variable advantage: editing a single variable like `--brand` propagates the change to every element that references it, sitewide, without touching any other file.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Importing a plain global CSS file inside a regular component instead of the root layout.
✅ **Fix:** Import non-module global CSS only in `app/layout.js`.
💡 **Why:** Next.js restricts global (non-module) CSS imports to the root layout; importing elsewhere causes a build error.

❌ **Mistake:** Putting component-specific styles in `globals.css`.
✅ **Fix:** Keep only truly site-wide rules global; use CSS Modules/Tailwind for components.
💡 **Why:** Component styles in the global file can unintentionally affect other components, recreating the collision problem global scope causes.

❌ **Mistake:** Hardcoding the same color in many places instead of a variable.
✅ **Fix:** Define a CSS variable once and reference it everywhere.
💡 **Why:** A variable makes theme changes a single edit, while hardcoded values require hunting down every occurrence.

---

## 🎯 Interview Questions & Answers

**Q1: How do you apply global styles in the Next.js App Router?**
🏢 *Asked at: commonly asked in junior frontend interviews (Zoho, Freshworks)*
✅ Answer: You create a stylesheet such as `app/globals.css` and import it in the root layout, `app/layout.js`. Because the root layout wraps every page, the styles apply site-wide. In the App Router, plain global (non-module) CSS can only be imported in the root layout, which centralizes all global styling in one predictable place. Global CSS is best used for resets, base element styles, fonts, and CSS variables.
💡 Bonus point to mention: This restriction is intentional — it prevents global styles from being scattered across components where they could unexpectedly affect unrelated pages.

**Q2: Why does Next.js restrict where global CSS can be imported?**
🏢 *Asked at: Vercel*
✅ Answer: Because global CSS affects the entire app, allowing it to be imported anywhere would make styling unpredictable — a component deep in the tree could inject rules that alter unrelated pages, and import order could change the cascade. By restricting plain global imports to the root layout, Next.js ensures global styles are centralized, loaded consistently, and easy to reason about. Component-specific styles are instead handled by CSS Modules or Tailwind, which are safely scoped.
💡 Bonus point to mention: CSS Modules (`.module.css`), by contrast, can be imported anywhere precisely because they are scoped and cannot leak globally.

**Q3: When should styles be global versus scoped?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: Make styles global when they are genuinely site-wide: CSS resets, default typography, background, and design tokens like color variables. Make styles scoped (CSS Modules or Tailwind) when they belong to a specific component, so they cannot collide with or override other components. The guiding principle is scope-by-default and globalize-only-the-universal, which keeps the codebase predictable and prevents the cascade bugs that plague large global stylesheets.
💡 Bonus point to mention: Even within global CSS, limiting it to variables and base element selectors (rather than class-based component rules) keeps the global surface area minimal and safe.

**Q4: How would you implement theming (e.g., light/dark mode) using global styles?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would define theme values as CSS variables on `:root` for the default theme and override them under a selector like `[data-theme="dark"]` or a media query for `prefers-color-scheme`. Components reference the variables rather than hardcoded values, so toggling a `data-theme` attribute on the root element instantly switches the entire UI. This keeps theming centralized, avoids prop-drilling colors, and works without re-rendering components since it is pure CSS. I would persist the user's choice and apply it early to avoid a flash.
💡 Bonus point to mention: Applying the theme attribute before hydration (e.g., via an inline script in the layout) prevents the flash of incorrect theme, a common dark-mode pitfall.

**Q5: What are the risks of global styles at scale, and how do you mitigate them?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: At scale, global styles risk specificity wars, accidental overrides, dead/unused rules accumulating, and difficulty tracing which rule affects an element. Mitigations include keeping global CSS minimal (resets, variables, base elements only), scoping everything else with CSS Modules or utilities, enforcing conventions, and auditing for unused styles. Centralizing design tokens as variables reduces duplication, and per-route CSS splitting in Next.js limits what each page loads. The principle is to shrink the global surface area to the truly universal.
💡 Bonus point to mention: The deepest risk is the cascade and specificity becoming unpredictable; constraining global CSS to low-specificity base rules and variables is what keeps it maintainable in a large codebase.

---

## 🔗 Navigation

⬅️ Previous: [02 — Tailwind CSS](./02-tailwind-css.md)
➡️ Next: [Module 07 — Navigation](../07-navigation/README.md)
🏠 Module Home: [06 — Styling](./README.md)
