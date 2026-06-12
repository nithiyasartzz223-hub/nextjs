# CSS Modules

## 🤔 What is this? (Plain English First)

A CSS Module is like giving each room in a house its **own private light switch** instead of one switch that controls every room. You name a class `.title` in a component's module, and it only affects *that* component — even if another component also has a `.title`, they never clash.

---

## 🧠 The Simple Explanation

1. **Plain CSS is global by default.** [Global means it applies everywhere.] If two files both define `.button`, they fight, and one overrides the other — a common source of styling bugs.

2. **CSS Modules make class names local.** [Local means scoped to one component only.] You write a file ending in `.module.css`, and Next.js automatically renames your classes behind the scenes to be unique, so they cannot collide.

3. **You import the styles as an object.** `import styles from "./Card.module.css"` gives you a `styles` object where `styles.title` is the (uniquely-renamed) class name.

4. **You apply them with `className={styles.x}`.** Instead of a plain string, you reference the imported object's property, which Next.js maps to the real unique class.

5. **Next.js supports them with zero config.** Just create a `.module.css` file and import it — no setup needed.

---

## ⚛️ React Way vs Next.js Way

CSS Modules work in both, but Next.js supports them with zero configuration. The more useful comparison is **global CSS vs CSS Modules**.

| Dimension | Plain global CSS | CSS Modules |
|-----------|------------------|-------------|
| Scope | Global (whole app) | Local (one component) |
| Name collisions | Likely | Impossible (auto-renamed) |
| How you apply | `className="title"` | `className={styles.title}` |
| File naming | `styles.css` | `Card.module.css` |
| Best for | Site-wide base styles | Component-specific styles |

```jsx
// ❌ GLOBAL CSS WAY
// File: styles.css  (imported once, applies everywhere)
// .title here will collide with ANY other .title in the app.
/* .title { color: red; } */

// File: Card.jsx
import "./styles.css";                          // global import
export default function Card() {
  return <h2 className="title">Hello</h2>;       // plain string; risk of collision
}
```

```jsx
// ✅ CSS MODULES WAY
// File: app/components/Card.module.css
// .title is scoped to this module — Next.js renames it to something unique.
// .title { color: red; }

// File: app/components/Card.js
import styles from "./Card.module.css";          // import as an object
export default function Card() {
  return <h2 className={styles.title}>Hello</h2>; // unique, collision-proof class
}
```

**Why CSS Modules win here:** Plain global CSS means any two `.title` rules in your project can silently override each other, causing maddening bugs as the app grows. CSS Modules scope each class to its component and auto-generate unique names, so collisions become impossible. You keep writing normal CSS, but it is safely isolated — ideal for component-specific styling.

---

## 💻 Running Code Example

A styled product card using a CSS Module.

```css
/* File: app/components/ProductCard.module.css */
/* These class names are scoped to ProductCard only. */
.card {
  border: 1px solid #e5e7eb;        /* light grey border */
  border-radius: 8px;               /* rounded corners */
  padding: 16px;                    /* inner spacing */
  max-width: 280px;                 /* limit width */
}
.title {
  font-size: 1.25rem;               /* larger title */
  margin: 0 0 8px;                  /* spacing below */
  color: #111827;                   /* near-black */
}
.price {
  color: #059669;                   /* green price */
  font-weight: bold;                /* emphasize */
}
```

```jsx
// File: app/components/ProductCard.js
// A component that uses the scoped styles above.
import styles from "./ProductCard.module.css"; // import the scoped classes

export default function ProductCard({ name, price }) {
  return (
    <div className={styles.card}>             {/* uses the scoped .card */}
      <h2 className={styles.title}>{name}</h2> {/* uses the scoped .title */}
      <p className={styles.price}>${price}</p> {/* uses the scoped .price */}
    </div>
  );
}
```

```jsx
// File: app/shop/page.js
// Render a couple of product cards.
import ProductCard from "../components/ProductCard";

export default function Shop() {
  return (
    <main>
      <h1>Shop</h1>
      <ProductCard name="Running Shoes" price={79} />  {/* reusable card */}
      <ProductCard name="Yoga Mat" price={29} />
    </main>
  );
}
```

### 🖥️ What You Will See

On `/shop`, you see two bordered, rounded cards. Each shows a product name in dark, slightly-large text and a price in bold green. If you inspect the elements in browser dev tools, the class names will look like `ProductCard_card__a1b2c` — proof that Next.js renamed them to be unique, so no other component's `.card` or `.title` can interfere.

---

## 🔄 Flow Diagram

```mermaid
flowchart LR
    A["ProductCard.module.css with .card, .title"] --> B["Next.js build step"]
    B --> C["Classes renamed to unique names e.g. ProductCard_card__a1b2c"]
    C --> D["styles object maps styles.card -> unique name"]
    D --> E["className={styles.card} applies the unique class"]
    E --> F["Styles affect ONLY this component"]
```

**Reading this diagram:** You write normal class names in a `.module.css` file. During the build, Next.js transforms each class name into a globally-unique string. The imported `styles` object maps your friendly names (`styles.card`) to those unique strings. When you apply `className={styles.card}`, the unique class is used in the HTML, guaranteeing the styles affect only this component and never collide with another component's identically-named class.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Naming the file `Card.css` instead of `Card.module.css`.
✅ **Fix:** Use the `.module.css` extension to enable scoping.
💡 **Why:** Next.js only applies CSS Module scoping to files ending in `.module.css`; a plain `.css` import is treated as global.

❌ **Mistake:** Writing `className="title"` instead of `className={styles.title}`.
✅ **Fix:** Reference the imported `styles` object's property.
💡 **Why:** The real class name is the auto-generated unique one stored in `styles.title`; the literal string `"title"` does not exist in the output.

❌ **Mistake:** Using hyphenated class names and then accessing them with dot notation.
✅ **Fix:** Use camelCase class names or bracket access: `styles["my-class"]`.
💡 **Why:** `styles.my-class` is invalid JavaScript, so hyphenated names must be accessed with brackets or renamed to camelCase.

---

## 🎯 Interview Questions & Answers

**Q1: What are CSS Modules and what problem do they solve?**
🏢 *Asked at: commonly asked in junior/mid frontend interviews (Freshworks, Zoho)*
✅ Answer: CSS Modules are CSS files with a `.module.css` extension whose class names are scoped locally to the component that imports them. At build time the class names are transformed into unique strings, so two components can both use a class like `.title` without conflicting. This solves the global-namespace problem of plain CSS, where styles unintentionally override each other as a codebase grows. You import the file as an object and apply classes via `styles.className`.
💡 Bonus point to mention: Next.js supports CSS Modules with zero configuration, and they are bundled and code-split per route, so only the CSS a page needs is loaded.

**Q2: How does the class-name scoping work under the hood?**
🏢 *Asked at: Vercel*
✅ Answer: During the build, the CSS Modules tooling rewrites each local class name to a unique identifier, typically combining the filename, the original name, and a hash, producing something like `ProductCard_title__a1b2c`. It generates a mapping object exporting the original names to the hashed ones, which you import and reference. The HTML then uses the hashed class, guaranteeing uniqueness across the app. This compile-time transformation is what makes collisions impossible.
💡 Bonus point to mention: Because the mapping is static and known at build time, there is no runtime cost to the scoping — it is purely a compile-time rename.

**Q3: When would you choose CSS Modules over Tailwind or global CSS?**
🏢 *Asked at: Razorpay, Meesho*
✅ Answer: Choose CSS Modules when you want component-scoped, conflict-free styles written as familiar CSS, especially for complex component-specific styling that benefits from real CSS features like nesting or media queries kept local. Use global CSS for site-wide base styles and resets, and Tailwind when you prefer rapid utility-class styling and a design-system constraint. The decision balances scoping needs, team preference, and how much custom CSS a component requires.
💡 Bonus point to mention: CSS Modules and Tailwind are not mutually exclusive — many teams use Tailwind for layout and utilities while using CSS Modules for a few complex components.

**Q4: How would you organize styling in a large Next.js codebase to avoid conflicts and bloat?**
🏢 *Asked at: Stripe, Shopify (senior)*
✅ Answer: I would use global CSS only for resets and design tokens, colocate component styles as CSS Modules next to their components so they are scoped and code-split per route, and adopt consistent naming conventions. I would lean on Next.js's automatic per-route CSS splitting so pages only ship the CSS they use, and audit for unused styles. For shared design primitives I would centralize variables. This keeps styles isolated, discoverable, and lean.
💡 Bonus point to mention: Next.js automatically splits and loads only the CSS needed per route, so colocating CSS Modules with components directly improves bundle size without manual effort.

**Q5: What are the limitations of CSS Modules and how do you address them?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: CSS Modules scope class names but do not scope global element selectors, so styling raw tags can still leak; sharing values across modules requires CSS variables or a preprocessor; and dynamic, runtime-computed styles are awkward since class names are static. They also do not enforce a design system on their own. Mitigations include using `:global` sparingly and deliberately, centralizing tokens as CSS custom properties, and combining with inline styles or a utility framework for dynamic cases. They excel at scoping but are not a complete styling architecture alone.
💡 Bonus point to mention: For truly dynamic styles (computed at runtime), inline styles or CSS variables set via the `style` prop complement CSS Modules, since the module's class names are fixed at build time.

---

## 🔗 Navigation

⬅️ Previous: [Module Home](./README.md)
➡️ Next: [02 — Tailwind CSS](./02-tailwind-css.md)
🏠 Module Home: [06 — Styling](./README.md)
