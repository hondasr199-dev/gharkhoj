# GharKhoj — Flutter App (demo-data build)

India-first real estate marketplace (buy + rent, balanced marketplace) — mobile-only
Flutter app built to match **`../wireframes.md`** (27 screens) and the product spec
(Supabase + Riverpod + go_router, feature-first clean architecture, spec §3).

**Runs immediately with a full in-memory demo dataset** — no backend, no keys,
no codegen. The whole product loop works end to end:

> **inquire as a buyer → lead lands in the agent CRM → book a viewing → it appears
> on Today + the calendar → confirm it → convert the lead to a deal → accept /
> counter offers → close the deal → commission box (fee + 18% GST) → mark paid.**

Try it: sign in as **Agent** (bottom nav reshapes to Today · Leads · + · Chats ·
Profile), or sign in as **Buyer**, open any listing, tap **Inquire** or **Book
viewing** — then flip your role in Profile → Role switcher and watch the lead and
viewing you just created sitting in the agent workspace. All state is in-memory
and resets on restart.

---

## 1. Quickstart

```bash
cd gharkhoj

# One-time: generate android/ios platform folders (lib/ and pubspec.yaml are untouched)
flutter create . --platforms=android,ios --org com.gharkhoj --project-name gharkhoj

flutter pub get
flutter run        # demo mode: seeded CRM/chats/deals/notifications + 10 listings
flutter test       # formatter + property-card widget tests
```

Requires Flutter ≥ 3.22 (Dart ≥ 3.4). Sign in with any 10-digit number starting
6–9 — no SMS is sent; the button signs straight in (wireframes S02+S03 stub).
Pick any role at sign-in, or switch roles later in Profile.

## 2. The demo dataset (what's seeded)

All seeds live in `lib/core/data/demo_seeds.dart`, with timestamps **relative to
"now"** so Today lists always have content. Sprint 2 replaces every seed with a
Supabase-backed repository behind the same controller APIs.

| Domain | Seeds | Notes |
|--------|-------|-------|
| Listings | `p1`–`p10` | Ahmedabad (Bodakdev, Bopal, Thaltej, Satellite, Maninagar, Shela…), sale + rent |
| Leads | `l1`–`l7` | one per pipeline status (New → Lost), linked to listings |
| Viewings | `v1`–`v4` | 2 scheduled **today**, 1 tomorrow, 1 past |
| Deals | `d1`–`d5` | incl. a 3-offer counter chain (₹1.75 Cr → ₹1.78 Cr → ₹1.80 Cr), one closed + commission paid |
| Chats | `c1`–`c4` | unread badges on 2 threads; sending a message triggers a canned auto-reply (~1.1 s typing, ~2.8 s reply) |
| Notifications | `n1`–`n6` | deep-link routes to lead / chat / calendar / deal / saved |
| Saved searches | `ss1`–`ss3` | with new-match counts |
| Admin queue | `q1`–`q4`, `vf1`–`vf2`, `rp1`–`rp3`, `u1`–`u5` | flagged listings, RERA verifications, reports, users (1 suspended) |

## 3. Screen coverage (wireframes index)

**Working screens:** S02–S03 sign-in (role picker + mock OTP) · S05 home feed ·
S06/S08 search (debounce, filters, sort-by chips) · S09 property detail ·
**S10 favorites & saved searches** · **S11 inquiry sheet** · **S12 book-viewing
sheet** · **S17 agent Today dashboard** · **S17 leads list** · **S18 lead detail**
(status pipeline, timeline, notes, follow-up, convert-to-deal) · **S19 deals
pipeline** · **S20 deal detail** (offer chain w/ accept·counter·reject, stage
rail, commission box with **GST 18% line**, mark-paid) · **S21 viewing calendar**
(week strip + agenda, confirm/complete/no-show/cancel) · **S22 chats inbox** ·
**S23 chat thread** (quick replies, typing indicator, canned auto-reply) ·
**S24 notifications** (channel filter chips, mark read/all, deep links) ·
**S25 profile & preferences** (role switcher, theme, language, admin entry) ·
**S26 admin console** (listings queue, verifications, reports, users, audit).

**Still stubbed (labeled):** S07 map mode · S13–S16 listing create/edit stepper
(the `+` tab) · S27 delete account · telephony/WhatsApp deep links · share sheet.

## 4. Architecture

```
lib/
├─ main.dart · app/ (bootstrap · router · app)
├─ core/
│  ├─ data/       demo_seeds.dart (all seed data) · favorites_provider (global hearts)
│  ├─ theme/      tokens · app_theme · app_settings (themeMode + locale controllers)
│  ├─ utils/      formatters (₹ L/Cr, sq ft) · time_ago (relative timestamps)
│  └─ widgets/    C1–C10 component library
└─ features/<feature>/
   ├─ domain/         mutable demo models (field names match spec §4 columns 1:1)
   ├─ application/    Notifier controllers — mutate → re-emit list → every screen updates
   └─ presentation/   screens + bottom sheets
```

- **State:** Riverpod 2 `NotifierProvider`s; chat auto-reply uses cancelable
  timers cleaned up via `ref.onDispose`.
- **Navigation:** one `StatefulShellRoute` with five branches; branches 0/1 render
  buyer **or** agent screens based on the signed-in role (`RoleBranch`), so the
  bottom nav is role-shaped per wireframes §3.1 without duplicate route trees.
  Detail screens (property, chat thread, lead, deal, calendar, notifications,
  saved, admin) are pushed full-screen over the shell.
- **Global favorites:** one `favoritesProvider` — hearts on home/search/detail
  and the S10 tab stay in sync.
- **Backend seam:** `propertyRepositoryProvider` (mock now, `SupabasePropertyRepository`
  in sprint 2). Controller APIs stay identical; only `build()` changes.

## 5. Decisions carried over from the wireframes

1. **₹ formatting** — `Formatters.inrShort`: ₹1.85 Cr / ₹85 L shorthand, Indian
   grouping (₹45,000), `/mo` rent lines, sq ft areas.
2. **RERA-ready** — `Property` carries `areaSqft` (carpet, mandatory), `reraId`,
   `depositMonths`, `maintenance`, `furnishing`, `facing`; agent cards +
   verification queue show RERA numbers.
3. **Commission box** — brokerage % (uncapped, India norm) with **GST 18% shown
   as a separate line** (wireframes S20), mark-paid toggle on closed deals.
4. **Contrast fix** — coral CTA carries deep-navy label (~4.5:1, AA-passing).
5. **No discriminatory filters** — none exist anywhere in the search model.
6. **No codegen** — plain mutable demo models + hand-written controllers; adopting
   `freezed` (spec §2) is a drop-in swap later.

## 6. Sprint alignment (spec §13)

The demo build deliberately pulls **S3–S6 UI forward** on in-memory data so the
product can be walked end-to-end. What remains before production:

- **S1** — real phone OTP (MSG91/WhatsApp), session persistence, ARB i18n (en/hi/gu)
- **S2** — Supabase schema + RLS, real repositories behind the controller seam,
  listing CRUD + image upload pipeline
- **S4** — map mode + `search_map` RPC, Supabase Realtime chat (replaces the
  canned auto-reply), offline outbox
- **S5** — push notifications (FCM + channels per spec §8.5), deep links
- **S6** — payments (Razorpay), telephony/WhatsApp integration, Play Store release

## 7. Known limitations (deliberate, demo scope)

- All data is in-memory — **resets on app restart**; no persistence yet (Drift
  local-first store lands in S2–S3, spec §8.3)
- Chat replies are canned; no read receipts/presence yet (S4)
- Language switcher is cosmetic until ARB files land (S1)
- Images are gradient placeholders until the upload pipeline lands (S2)
- Admin actions write to an in-memory audit trail, not `audit_log` (S2)
