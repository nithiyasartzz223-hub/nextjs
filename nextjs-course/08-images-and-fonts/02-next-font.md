# next/font

## 🤔 What is this? (Plain English First)

`next/font` is like **having your favorite font already framed and hanging on the wall** before guests arrive, instead of running to the store to buy it while they wait. It bundles the font with your site so it is instantly ready — no flash of the wrong font, no slow trip to an outside store (Google's servers).

---

## 🧠 The Simple Explanation

1. **Web fonts can slow pages and cause flicker.** Loading a font from an external server (like Google Fonts' CDN) adds a network request, and the text can briefly show a fallback font, then "jump" when the real font loads. [This jump is called FOUT/FOIT — flash of unstyled/invisible text.]

2. **`next/font` self-hosts the font automatically.** [Self-hosting means serving the font from your own site instead of a third party.] At build time it downloads the font files and serves them with your app — no runtime request to Google.

3. **It eliminates layout shift.** It automatically calculates the right size adjustments so the fallback and final fonts occupy the same space, preventing the text from jumping (zero CLS from fonts).

4. **It is privacy-friendly and fast.** Because the font is served from your domain, there is no external request to a third party, improving both speed and privacy.

5. **You import from `next/font/google` or `next/font/local`.** Pick a Google font by name, or load your own font file. Then apply its generated `className` (usually in the root layout).

---

## ⚛️ React Way vs Next.js Way

| Dimension | Traditional web font | `next/font` |
|-----------|----------------------|-------------|
| Font source | External CDN request | Self-hosted with your app |
| Layout shift | Possible (FOUT/FOIT) | Eliminated automatically |
| Extra network request | Yes (to font host) | No (same origin) |
| Privacy | Sends request to third party | No third-party request |
| Setup | `<link>` in HTML head | Import + apply className |

```jsx
// ❌ TRADITIONAL WAY
// File: app/layout.js (conceptual)
// A <link> to Google Fonts: extra request + possible flash/jump.
export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <head>
        {/* Loads the font from Google's servers at runtime (external request) */}
        <link
          href="https://fonts.googleapis.com/css2?family=Inter&display=swap"
          rel="stylesheet"
        />
      </head>
      <body style={{ fontFamily: "Inter, sans-serif" }}>{children}</body>
    </html>
  );
}
```

```jsx
// ✅ next/font WAY
// File: app/layout.js
import { Inter } from "next/font/google";  // pick a Google font, self-hosted at build

// Configure the font once. "subsets" trims it to the characters you need.
const inter = Inter({ subsets: ["latin"] });

export default function RootLayout({ children }) {
  return (
    // Apply the generated className to use the font everywhere — no external request.
    <html lang="en" className={inter.className}>
      <body>{children}</body>
    </html>
  );
}
```

**Why Next.js wins here:** The traditional `<link>` approach fetches the font from Google's servers at runtime, adding a network request, a privacy concern (a request to a third party), and a risk of the text flashing/jumping when the font swaps in. `next/font` downloads and self-hosts the font at build time, serves it from your own domain, and automatically adjusts metrics so there is zero layout shift — faster, more private, and flicker-free with a one-line setup.

---

## 💻 Running Code Example

Using one font globally and a second font for headings.

```jsx
// File: app/layout.js
import { Inter, Roboto_Mono } from "next/font/google"; // two Google fonts

// Body font: Inter, latin characters only.
const inter = Inter({ subsets: ["latin"] });

// Heading/code font: Roboto Mono, exposed as a CSS variable so we can target it.
const robotoMono = Roboto_Mono({
  subsets: ["latin"],
  variable: "--font-mono",      // makes it available as a CSS variable
});

export const metadata = { title: "Fonts Demo" };

export default function RootLayout({ children }) {
  return (
    // Apply Inter globally + expose the mono font variable on the same element.
    <html lang="en" className={`${inter.className} ${robotoMono.variable}`}>
      <body>{children}</body>
    </html>
  );
}
```

```jsx
// File: app/page.js
// Use the default (Inter) font for text and the mono font variable for code.
export default function Home() {
  return (
    <main style={{ padding: "2rem" }}>
      <h1>Beautiful, fast fonts</h1>          {/* uses Inter (global) */}
      <p>This paragraph is rendered in Inter.</p>
      <pre style={{ fontFamily: "var(--font-mono)" }}>
        {/* This block uses Roboto Mono via the CSS variable */}
        const greeting = "Hello, fonts!";
      </pre>
    </main>
  );
}
```

### 🖥️ What You Will See

The page renders all normal text in the Inter font immediately, with no flicker or font "swap" as it loads — because the font is served from your own site. The code block in `<pre>` uses the Roboto Mono font via the CSS variable. If you check the network tab, there is **no** request to `fonts.googleapis.com`; the font files are served from your own domain. The text never jumps as the page loads.

---

## 🔄 Flow Diagram

```mermaid
flowchart TD
    A["Import Inter from next/font/google"] --> B["At BUILD time: download font files"]
    B --> C["Self-host fonts with your app (same origin)"]
    C --> D["Generate a className + size-adjust metrics"]
    D --> E["Apply className in root layout"]
    E --> F["Text renders with correct font, zero layout shift"]
    G["Traditional <link>"] -.runtime request.-> H["External fetch + possible flicker"]
```

**Reading this diagram:** Importing a font from `next/font/google` triggers Next.js to download the font files at build time and serve them from your own origin. It generates a `className` plus size-adjustment metrics that match the fallback font's dimensions, which you apply in the root layout. The result is text that renders in the correct font with zero layout shift. The dotted bottom path shows the traditional `<link>` alternative, which makes a runtime request to an external host and risks flicker — exactly what `next/font` avoids.

---

## ⚠️ Common Mistakes Beginners Make

❌ **Mistake:** Calling the font function inside a component body that re-renders.
✅ **Fix:** Call it once at module scope (top of the file), not inside the component.
💡 **Why:** The font loader is meant to run once at build/module load; calling it per render is incorrect and can cause errors.

❌ **Mistake:** Forgetting to specify `subsets`, loading more glyphs than needed.
✅ **Fix:** Specify the subsets you need, e.g. `subsets: ["latin"]`.
💡 **Why:** Without subsetting you may ship unnecessary characters, increasing the font file size.

❌ **Mistake:** Still adding a Google Fonts `<link>` alongside `next/font`.
✅ **Fix:** Remove the manual `<link>`; `next/font` handles loading entirely.
💡 **Why:** Keeping both duplicates the font, makes an unnecessary external request, and defeats the optimization.

---

## 🎯 Interview Questions & Answers

**Q1: What is `next/font` and what problems does it solve?**
🏢 *Asked at: commonly asked in mid frontend interviews (Freshworks, Razorpay)*
✅ Answer: `next/font` is a built-in font optimization that self-hosts fonts (Google or local) with your application instead of fetching them from a third-party server at runtime. It solves three problems: it removes the extra network request to an external font host, it eliminates layout shift by automatically matching fallback-font metrics so text does not jump, and it improves privacy by avoiding requests to third parties. You import a font, configure subsets, and apply its generated `className`.
💡 Bonus point to mention: Self-hosting also helps comply with privacy regulations, since loading Google Fonts directly sends user IP addresses to Google, which `next/font` avoids.

**Q2: How does `next/font` eliminate layout shift from fonts?**
🏢 *Asked at: Vercel, Airbnb*
✅ Answer: It automatically computes a size-adjusted fallback font whose metrics (like x-height and width) match the target web font, so while the web font loads, the fallback occupies the same space. When the real font swaps in, there is no change in layout, giving zero Cumulative Layout Shift from font loading. This is done at build time using the font's metrics, so no manual `size-adjust` CSS tuning is required. It directly improves the CLS Core Web Vital.
💡 Bonus point to mention: This automatic metric matching replaces the tedious manual `@font-face` `size-adjust`/`ascent-override` tuning developers previously did by hand.

**Q3: Local fonts vs Google fonts with `next/font` — when would you use each?**
🏢 *Asked at: Shopify, Meesho*
✅ Answer: Use `next/font/google` when you want a popular Google-hosted font, since Next.js downloads and self-hosts it for you automatically. Use `next/font/local` when you have a licensed custom or brand font file, or need a typeface not on Google Fonts; you point it at your font files and get the same optimizations. Both self-host and prevent layout shift; the difference is simply the source of the font. Brand requirements and font availability drive the choice.
💡 Bonus point to mention: Even with Google fonts, `next/font` does not call Google at runtime — it fetches at build and self-hosts — so the performance and privacy benefits are identical to local fonts.

**Q4: How would you set up multiple fonts (e.g., a body and a heading font) efficiently?**
🏢 *Asked at: Stripe, Airbnb (senior)*
✅ Answer: I would load each font once at module scope, apply the primary font's `className` globally on the root layout, and expose secondary fonts via the `variable` option so they become CSS variables I can target on specific elements. I would subset each font to needed character sets and load only required weights to keep file sizes minimal. This gives a clean global default plus targeted use of additional fonts without extra requests or layout shift.
💡 Bonus point to mention: Using the `variable` approach lets you switch fonts in CSS (including in CSS Modules or Tailwind via the variable) without re-importing, which scales cleanly across a design system.

**Q5: What are the trade-offs and limitations of `next/font`?**
🏢 *Asked at: Google, Meta (staff frontend)*
✅ Answer: Self-hosting increases build-time work and bundles font files with your deployment, and you must be deliberate about weights and subsets to avoid shipping excessive font data. Very dynamic, runtime-chosen fonts are awkward since the loader is build-time oriented. There is also a small learning curve around the `className` vs `variable` patterns. The trade-offs are added build/bundle considerations versus large runtime performance, layout-stability, and privacy gains. For nearly all apps the benefits dominate, but font weight/subset discipline matters for bundle size.
💡 Bonus point to mention: Loading many weights and styles "just in case" is the main footgun — each variant adds bytes, so a senior answer emphasizes loading only the weights actually used.

---

## 🔗 Navigation

⬅️ Previous: [01 — next/image](./01-next-image.md)
➡️ Next: [Module 09 — Authentication](../09-authentication/README.md)
🏠 Module Home: [08 — Images & Fonts](./README.md)
