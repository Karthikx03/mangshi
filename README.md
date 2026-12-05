<div align="center">

# Mangshi 盲食

**Rescuing surplus harvest from Taiwanese farms and serving it as sealed, blind Hakka heritage meals**

React 19 · TanStack Start · TypeScript · Tailwind CSS v4 · Supabase (Postgres + RLS) · Vercel

### [▶ Visit the live site: mangshi.vercel.app](https://mangshi.vercel.app)

No sign-in needed. Every page, including the working supply and matching system, is open to try.

![Home](docs/screenshots/01-home.png)

</div>

---

## Table of contents

1. [Abstract](#1-abstract)
2. [Problem statement](#2-problem-statement)
3. [Objectives](#3-objectives)
4. [Features](#4-features)
5. [Screenshots](#5-screenshots)
6. [System architecture](#6-system-architecture)
7. [The matching engine](#7-the-matching-engine)
8. [Database design](#8-database-design)
9. [Security](#9-security)
10. [Technology stack](#10-technology-stack)
11. [Testing and verification](#11-testing-and-verification)
12. [Installation and running](#12-installation-and-running)
13. [Deployment](#13-deployment)
14. [Project structure](#14-project-structure)
15. [What changed in this version](#15-what-changed-in-this-version)
16. [Limitations and future scope](#16-limitations-and-future-scope)
17. [Conclusion](#17-conclusion)

---

## 1. Abstract

Mangshi (盲食, "blind eating") is a student-led food initiative and the web platform behind it. Farms in Taoyuan, Hsinchu and Miaoli log vegetables they can't sell; campuses log how many meals they want; a deterministic matching engine turns that supply and demand into a kitchen production plan built only from a validated library of Hakka recipes. The meals reach students as sealed "blind boxes": no name, no photo, only the ingredients and nutrition inside the lid.

The project has two halves. The public site tells the story in Traditional Chinese first, with an English toggle. The operational system under `/system` runs the logistics against a real Postgres database.

## 2. Problem statement

- Taiwan's vegetable markets regularly glut. Cabbage, broccoli and daikon prices collapse in winter, and farmers plough unsold crops back into the soil.
- Students eat cheap, repetitive takeaway and rarely meet the Hakka home cooking of the hills around their campuses.
- A kitchen that wants to use surplus produce has to decide, every week, which dishes to cook and in what quantities. It must also stay within what was actually ordered and what the kitchen can produce in one batch.

## 3. Objectives

1. Give farmers a ten-second way to log a surplus batch and campuses a way to place preorders.
2. Turn the week's supply and orders into a concrete menu automatically, using only tested recipes and never inventing dishes.
3. Show the effect openly: kilograms rescued, meals served, money returned to farmers and CO₂ avoided.
4. Present the culture behind the food in a calm, image-led site that works in Chinese and English, on phones and desktops.

## 4. Features

### Public site

| Route | What it shows |
|---|---|
| `/` | Hero, the rescue story, and the system behind the box |
| `/culture` | Hakka food culture and preservation traditions (pickling, drying, braising) |
| `/box` | The blind box as an interactive card: tap to break the seal and see the batch, origin, ingredients and nutrition |
| `/mission` | The rescue-and-serve mission in numbers |
| `/seasons` | A month-by-month Taiwan surplus calendar. Pick a month to see which vegetables glut, the recipes that use them, the portions possible, and nutrition per serving |
| `/join` | Sign-up for students, international students, farms, schools and volunteers, saved to the database. The "for farmers" and "for universities" notes jump straight into the form with the right role picked |

### Operational system (`/system`)

| Route | What it does |
|---|---|
| `/system/supply` | Farmers log surplus batches (vegetable, kg, pickup window); campuses log preorders. Visitors can edit or delete their own entries |
| `/system/match` | Runs the matching engine on everything logged and shows the menu, portions and the kilograms drawn from surplus |
| `/system/kitchen` | The resulting production plan, one card per dish, with prep and cook times and a done / not-done toggle for the shift |
| `/system/impact` | Live totals: kg available and used, meals planned and ordered, farmers involved, NT$ returned to farms, CO₂e avoided |
| `/system/recipes` | The read-only recipe library the matcher draws from, with ingredients per 100 portions, allergens and nutrition |

### Across the site

- Traditional Chinese by default with a one-tap English switch. The choice is remembered across pages.
- Server-side rendering with data hydrated into TanStack Query, so pages arrive complete and stay in sync after edits.
- Loading skeletons for data pages, scroll-reveal animations that respect `prefers-reduced-motion`, and a branded error page.
- Responsive from 390 px phones to wide desktops, with no horizontal scrolling on any page.

## 5. Screenshots

All screenshots are taken from the live deployment.

| | |
|---|---|
| ![Home, story section](docs/screenshots/02-home-story.png) | ![Culture](docs/screenshots/03-culture.png) |
| **Home**: the rescue story | **Culture**: Hakka preservation traditions |
| ![Blind box revealed](docs/screenshots/04-box.png) | ![Mission](docs/screenshots/05-mission.png) |
| **The box**, opened: batch, ingredients, nutrition | **Mission** in numbers |
| ![Surplus calendar](docs/screenshots/06-seasons.png) | ![Join](docs/screenshots/07-join.png) |
| **Surplus calendar** for December | **Join** form |
| ![System overview](docs/screenshots/08-system.png) | ![Supply and preorders](docs/screenshots/09-supply.png) |
| **System** overview | **Supply and preorders**; demo rows are tagged 示範 |
| ![Menu matching](docs/screenshots/10-match.png) | ![Kitchen plan](docs/screenshots/11-kitchen.png) |
| **Menu matching** result | **Kitchen** production plan |
| ![Impact](docs/screenshots/12-impact.png) | ![Recipe library](docs/screenshots/13-recipes.png) |
| **Impact** dashboard | **Recipe library** |
| ![English](docs/screenshots/14-home-english.png) | <img src="docs/screenshots/15-mobile-home.png" width="200"> <img src="docs/screenshots/16-mobile-supply.png" width="200"> |
| **English** version | **Mobile**: home and supply |

## 6. System architecture

```mermaid
flowchart LR
  subgraph Browser
    UI["React 19 pages<br/>TanStack Router + Query"]
  end
  subgraph Vercel["Vercel Function (Nitro)"]
    SSR["TanStack Start<br/>server render"]
    SF["Server functions<br/>getSystemData · addSupply · addPreorder<br/>update/delete · submitJoinRequest"]
  end
  subgraph Supabase["Supabase (Postgres)"]
    RLS{{"Row Level Security"}}
    DB[("recipes · recipe_ingredients<br/>seasonal_surplus · farm_supply<br/>preorders · join_requests")]
  end
  UI -- "first request" --> SSR
  UI -- "RPC (fetch)" --> SF
  SSR --> SF
  SF -- "publishable key" --> RLS --> DB
```

- **Rendering:** TanStack Start renders every page on the server, and the data each page needs is fetched once and handed to the browser's query cache. After that, the app behaves like a single-page app.
- **Server functions:** reads and writes go through typed server functions (`src/lib/*.functions.ts`). They validate input before the database sees it.
- **Matching:** the matching engine (`src/lib/matching.ts`) is a pure function. The match, kitchen and impact pages all call it on the same data, so they always agree.
- **Database access:** the server talks to Supabase with the publishable key only. What anyone can read or write is decided by Postgres Row Level Security, not by hiding the key.

## 7. The matching engine

`matchMenus(supply, preorders, recipes)` turns one snapshot of supply and demand into a menu. It's deterministic: the same inputs always give the same plan, with no randomness and no generated dishes.

1. **Pool the stock.** Sum kilograms per vegetable across all batches.
2. **Pick candidates.** A recipe qualifies only if at least one of its *core* ingredients is in surplus. Candidates are ranked by how much surplus they can absorb (Σ stock × kg per 100 portions).
3. **Size each dish.** For each candidate, in order (up to 4 dishes), compute the most portions that fit within all of these limits:
   - the meals still unordered (never cook more than was ordered);
   - the recipe's kitchen batch limit (`max_batch`);
   - the remaining stock of every surplus ingredient;
   - a fairness cap: one dish may take at most **50 %** of any vegetable, so a single recipe can't swallow the whole glut.
   Support ingredients that aren't in surplus (onion in a stir-fry, say) are marked as bought normally.
4. **Round to batches** of 10 portions, deduct the stock used, and move on.
5. **Report:** kg available and used, utilization %, meals planned and ordered, and order coverage %.

The impact page builds on the same result. It estimates farmer income at NT$18 per rescued kg and avoided emissions at 2.0 kg CO₂e per kg of food not wasted. Both factors are shown on the page.

## 8. Database design

```mermaid
erDiagram
  recipes ||--o{ recipe_ingredients : "made of"
  recipes ||--o{ plan_items : "planned as"
  production_plans ||--o{ plan_items : contains

  recipes {
    uuid id PK
    text code UK
    text name_zh
    text name_en
    int prep_min
    int cook_min
    numeric cost_ntd
    int kcal
    numeric protein_g
    numeric carbs_g
    numeric fat_g
    numeric fiber_g
    bool vegetarian
    text[] allergens
    int max_batch
  }
  recipe_ingredients {
    uuid id PK
    uuid recipe_id FK
    text veg_key
    numeric kg_per_100
    bool is_core
  }
  seasonal_surplus {
    uuid id PK
    int month "1-12"
    text veg_key
    numeric typical_surplus_kg
    text severity "low | medium | high"
  }
  farm_supply {
    uuid id PK
    text farmer_name
    text veg_key
    numeric kg "0 < kg <= 100000"
    date available_from
    date available_to ">= available_from"
    text status
    bool locked "demo row"
  }
  preorders {
    uuid id PK
    date order_date
    text campus
    int portions "> 0"
    bool locked "demo row"
  }
  join_requests {
    uuid id PK
    text name
    text email
    text role
    text note
  }
  production_plans {
    uuid id PK
    date plan_date
    numeric utilization
  }
  plan_items {
    uuid id PK
    uuid plan_id FK
    uuid recipe_id FK
    int portions
  }
```

The whole schema is reproducible from the repo:

| File | Purpose |
|---|---|
| `supabase/migrations/20260820000000_base_schema.sql` | All tables, indexes and base RLS policies |
| `supabase/migrations/20260824155413_…sql` | Nutrition columns on `recipes` |
| `supabase/migrations/20260901031442_add_join_requests.sql` | The `/join` table: insert-only for the public |
| `supabase/migrations/20261206000000_protect_demo_data.sql` | Locked demo rows, value checks and edit/delete policies |
| `supabase/seed.sql` | 12 recipes, 25 recipe ingredients, 36 surplus-calendar entries, 5 farm batches and 3 campus preorders |

## 9. Security

The site is public and has no accounts, so the database protects itself:

| Table | Public can… |
|---|---|
| `recipes`, `recipe_ingredients`, `seasonal_surplus`, `production_plans`, `plan_items` | read only |
| `farm_supply`, `preorders` | read, add, and edit or delete **unlocked** rows. The seeded demo rows are `locked`, so no visitor can empty the demo, and new rows can never be created already locked |
| `join_requests` | add only. Names and emails can't be read back with the public key; they're visible in the Supabase dashboard |

- **Validation:** inputs are checked twice. Server functions validate first (kg and portions 1–5,000, ISO dates, a pickup window that ends on or after it starts, length limits). Postgres `CHECK` constraints then enforce the same rules even if someone calls the API directly.
- **Feedback:** if an edit or delete hits a locked row, the server reports "part of the demo data" instead of silently claiming success, and the page shows a 示範 / Demo tag in place of the edit menu on those rows.
- **Dependencies:** TanStack Start is pinned to 1.168.61, which fixes CVE-2026-102989 (cross-site scripting in earlier releases).
- **Advisors:** Supabase's security advisor reports no open issues for this project.

## 10. Technology stack

| Layer | Technology |
|---|---|
| UI | React 19, TanStack Router (file-based routes), Tailwind CSS v4, shadcn/ui primitives, lucide icons |
| Data | TanStack Query with SSR hydration (`@tanstack/react-router-ssr-query`) |
| Server | TanStack Start server functions; Nitro packages them as a Vercel Function |
| Database | Supabase Postgres with Row Level Security, accessed with `@supabase/supabase-js` |
| Tooling | Vite 7, TypeScript 5 (strict), ESLint 9 + Prettier |
| Hosting | Vercel (production). The original Cloudflare Workers build still works |

## 11. Testing and verification

The live site was checked end to end with a headless Chrome script, on desktop (1440 px) and mobile (390 px):

- **Pages:** every route returns 200 with no console or page errors and no horizontal overflow, and unknown routes return a proper 404 page.
- **Supply:** logging a batch saves it and lists it. Editing and deleting your own batch works. Demo rows show the 示範 tag instead of the edit menu, and a pickup window that ends before it starts is refused.
- **Preorders:** a valid preorder saves; an oversized one (9,999 meals) is refused with a clear message.
- **Matching:** the engine produces a plan (179 kg available, 430 meals ordered, 100 % coverage on the demo data), and the kitchen and impact pages show the same numbers.
- **Box:** the card flips open and reveals its contents.
- **Language:** switching to English applies everywhere and stays switched across pages.
- **Join:** the form submits and saves to the database, and the farmer shortcut pre-selects the farm role.
- **Database rules** were tested directly against the API with the public key:
  - deleting a locked demo row affects nothing;
  - inserting a pre-locked row is rejected by RLS;
  - `join_requests` can't be read.

Static checks: `npx tsc --noEmit` passes, `npm run lint` reports 0 errors, and both the Vercel and Cloudflare builds succeed.

## 12. Installation and running

**Prerequisites:** Node.js 22+ and npm.

```bash
git clone https://github.com/Karthikx03/mangshi.git
cd mangshi
npm install
npm run dev                # http://localhost:8080 (Vite prints the exact URL)
```

`.env` is committed with this project's Supabase URL and **publishable** key. That's intentional: the key is meant to be public, and Row Level Security is what protects the data. So `npm run dev` works out of the box against the live database.

**Using your own Supabase project instead:**

1. Create a project at [supabase.com](https://supabase.com) (the free tier is enough).
2. Apply the migrations in order and load the demo data. Either run `supabase db push` and then run `supabase/seed.sql`, or paste each file from `supabase/migrations/` and then `supabase/seed.sql` into the SQL editor.
3. Put your project's URL and publishable key in `.env` (all six variables) and in `wrangler.jsonc` if you deploy to Cloudflare.

| Command | Does |
|---|---|
| `npm run dev` | Dev server with hot reload |
| `npm run build` | Production build (Cloudflare Workers output; Vercel output when `VERCEL=1`) |
| `npm run lint` | ESLint + Prettier |
| `npx tsc --noEmit` | Type-check |

## 13. Deployment

### Vercel (live)

The site runs at **https://mangshi.vercel.app**. Vercel sets `VERCEL=1` during its builds; `vite.config.ts` then turns off the Cloudflare plugin and adds Nitro's `vercel` preset, which writes the [Build Output API](https://vercel.com/docs/build-output-api) to `.vercel/output`. The Vercel project needs two environment variables, read by the server at runtime:

| Variable | Value |
|---|---|
| `SUPABASE_URL` | `https://<project-ref>.supabase.co` |
| `SUPABASE_PUBLISHABLE_KEY` | The project's `sb_publishable_…` key |

```bash
npx vercel link
npx vercel env add SUPABASE_URL production
npx vercel env add SUPABASE_PUBLISHABLE_KEY production
npx vercel deploy --prod
```

The project is connected to this GitHub repository, so every push to `main` redeploys automatically.

### Cloudflare Workers (alternative)

```bash
npm run build
npx wrangler deploy
```

## 14. Project structure

```
mangshi/
├── src/
│   ├── routes/                 # One file per page (file-based routing)
│   │   ├── index.tsx           # /
│   │   ├── culture.tsx, box.tsx, mission.tsx, seasons.tsx, join.tsx
│   │   ├── system.tsx          # /system layout + sub-navigation
│   │   └── system.*.tsx        # supply, match, kitchen, impact, recipes, overview
│   ├── lib/
│   │   ├── matching.ts         # The matching engine (pure function)
│   │   ├── system.functions.ts # Server functions: read/write supply and preorders
│   │   ├── seasons.functions.ts# Server function: surplus calendar + recipes
│   │   ├── join.functions.ts   # Server function: /join submissions
│   │   ├── db.server.ts        # Supabase client (publishable key, server only)
│   │   ├── i18n.tsx, translations.ts  # 中 / EN
│   │   └── systemQuery.ts      # Shared query options + optimistic local overrides
│   ├── components/             # Nav, footer, reveal animations, skeletons, shadcn/ui
│   ├── integrations/supabase/  # Generated database types and clients
│   └── assets/                 # Photography and logo
├── supabase/
│   ├── migrations/             # Full schema, in order
│   └── seed.sql                # Demo data
├── public/                     # favicon, apple-touch-icon
├── docs/screenshots/           # Images used in this README
├── vite.config.ts              # Cloudflare by default, Nitro/Vercel when VERCEL=1
├── vercel.json, wrangler.jsonc
└── .env                        # Public Supabase URL + publishable key
```

## 15. What changed in this version

| Area | Before | Now |
|---|---|---|
| Hosting | Cloudflare Workers only, not deployed | Live on Vercel at mangshi.vercel.app, auto-deploying from GitHub; Cloudflare still supported |
| Database | Owned by the original Lovable workspace; most of the schema not in the repo | Owned by this project; the whole schema and seed data are in `supabase/` and can be rebuilt from scratch |
| `/join` | Failed on every submit: the `join_requests` table didn't exist in the database | Works; submissions are saved and kept private |
| Demo data | Mixed with leftover test entries ("QA Test Farm", "NTU Test Campus", "Audit Test") and editable by anyone | Clean seed data, locked against edits and deletion; visitors manage only their own rows |
| Supply and preorder forms | A rejected entry left the button stuck on "saving…" with no explanation | Clear error message; bad amounts and date windows are refused by both server and database |
| Contact | `farm@` and `campus@hakkabox.tw`: that domain has no mail server, so mail bounced | Buttons that open the sign-up form with the farm or school role selected |
| Security | TanStack Start version with a known XSS vulnerability (CVE-2026-102989) | Upgraded to the fixed release; router packages de-duplicated |
| Polish | Missing favicon (404 on every page); tab titles mixed "Hakka Blind Box" and "Mangshi" | Favicon and home-screen icon from the logo; consistent "Mangshi 盲食" titles |
| Code quality | 465 lint errors; a stale `bun.lock` that disagreed with `package-lock.json` | 0 lint errors; one lockfile |

## 16. Limitations and future scope

- **No accounts.** Anyone can add supply or preorders, and only the seeded rows are protected. A real rollout would add sign-in for farms, campuses and kitchen staff, with each role seeing only its own data.
- **Snapshot matching.** The engine plans from everything currently logged and ignores pickup dates. Next steps: filter by date window, plan day by day, and save plans to the already-scaffolded `production_plans` / `plan_items` tables.
- **Kitchen checklist is per device.** The done / not-done state is kept in the browser's local storage, not shared with other staff.
- **Unverified footer copy.** The footer's award and partnership lines (2025 社會創新佳作獎, 與桃園農民合作社合作) are placeholder content carried over from the design and should be confirmed or removed before this represents a real organisation.
- **Estimated impact.** NT$18 per kg and 2.0 kg CO₂e per kg are fixed planning estimates, not measured values.

## 17. Conclusion

Mangshi pairs a story people want to read with a system that actually runs. Farmers' surplus and students' orders go in; a transparent, rule-based plan comes out, built only from recipes a kitchen has already proven. The live site shows the whole loop, from logging a crate of cabbage to the meals it becomes and the farmers it pays.

---

<sub>Originally built by [Chirag Jindal](https://github.com/chiragjindal123/mangshi) with [Lovable](https://lovable.dev). This repository is the audited, deployed version.</sub>
