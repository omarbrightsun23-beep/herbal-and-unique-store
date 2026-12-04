# Store 1 (Herbal & Unique) — Supabase setup notes

Prepared 2026-12-04. **Nothing is deployed.** The live `index.html` is untouched;
all work is in `index-supabase-staging.html` + `supabase-schema.sql` in this folder.

## Why

Dashboard orders were saved only in one browser's localStorage, so orders
"vanished" whenever the dashboard was opened on another phone/browser.
With Supabase, orders, the product Enable/Disable switches and the dashboard
password hash live in a real database — the same on every device.

## What the owner must do (about 5 minutes, free)

1. Go to https://supabase.com and sign up / sign in (use the store's Google
   account, omarbrightsun23@gmail.com, so everything stays in one place).
2. **New project** → name it e.g. `herbal-and-unique` → set a database
   password (save it in your password manager; the site never needs it) →
   region: pick the closest (e.g. Singapore) → Create. Wait ~2 minutes.
3. Left menu → **SQL Editor** → New query → paste the **whole** of
   `supabase-schema.sql` → **Run**. It creates the 3 tables, seeds the two
   product switches (Prolan on, Max Power off) and opens access.
4. Left menu → **Settings → API**. Copy two values:
   - **Project URL** (looks like `https://abcdefgh.supabase.co`)
   - **anon public** key (a long `eyJ…` string)
   Send both to Muse — they get typed into the site's config block.
   (The anon key is safe to share with Muse and safe in page source —
   see "Known limits". Never send the `service_role` key or the
   database password.)

## What happens after the keys are inserted

1. Muse fills `SUPABASE_URL` / `SUPABASE_ANON_KEY` at the top of the
   Supabase block in the staging file, re-runs the syntax checks, and
   reviews the final diff with the owner.
2. Only on the owner's word: staging replaces `index.html`, gets committed
   and pushed — Vercel auto-deploys, same as every previous fix.
3. First visit after deploy: the site loads orders from the database;
   any real orders that exist only in that browser (order #1009 and up)
   are pushed up automatically once, so nothing already recorded is lost.
   The 9 closed sample orders (#1000–#1008) are not pushed.
4. From then on: every new order (product form, cart, manual entry) is
   saved to the database the moment it is placed; every status change,
   Enable/Disable flip and password change syncs too. FormSubmit order
   emails work exactly as before — untouched.
5. If Supabase is ever unreachable, the site silently falls back to the
   localStorage copy on that device — the shop never breaks.

**Safety switch:** blanking the two config values in the deployed file
returns the site to today's exact localStorage behaviour.

## Known limits (v1, deliberate)

- **Open access:** the tables use the public anon key with permissive
  policies — anyone who views the site's source could read or write
  orders (names, phones, addresses). No passwords (only a hash), no
  payment data is stored. If the store grows, the upgrade path is
  Supabase Auth for the dashboard + locked-down policies.
- **Fulfilment extras don't sync yet:** courier name, tracking number,
  shipped/delivered stamps, return details and per-order cost overrides
  have no database columns in this schema — they still save in the
  localStorage cache on the device where they were entered. Core order
  data (customer, phone, address, items, total, status, source, note)
  syncs fully. Adding an `extra` column later is a 5-minute change.
- **Products:** only the Enable/Disable state syncs. A brand-new product
  created in the dashboard on one device does not appear on other
  devices (its name/price/photo are not in the database).
- **Order numbers** come from the device that placed the order
  (next number = highest known + 1). Two devices ordering in the same
  minute while offline could collide; the second save would overwrite
  the first. Unlikely at this store's volume; a database sequence is
  the future fix.
- The visitor counter still runs on Abacus, not Supabase — unchanged.
