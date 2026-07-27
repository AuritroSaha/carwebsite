# CarScope — used car search & buying assistant

## Project summary

Buying a new car is easy: configurators let you pick exact features, and inventory search
across dealers is robust and standardized. Buying a used car is comparatively broken —
feature data is inconsistent, incomplete, or missing entirely, trim naming varies wildly
between listings, and there's no way to search by "cars that actually have feature X"
with any confidence in the results.

CarScope aims to fix this in two phases:

1. **A structured, AI-verified feature database + powerful search UI** — the foundation.
   Instead of relying on whatever a human lister typed into a description box, feature
   data is derived from authoritative sources (VIN decode, manufacturer trim/build data,
   listing photos, window sticker documents) and normalized into a consistent schema.
2. **An AI car-buying assistant** — a conversational layer on top of the search system
   that acts like a knowledgeable, unbiased salesperson: asking the right questions to
   understand a buyer's actual needs (commute, climate, household, budget, lifestyle),
   surfacing non-obvious but relevant features (e.g. brake hold for stop-and-go traffic
   commutes), and helping people who don't know what they want narrow down to what
   will actually suit them.

**Current focus: Phase 1, specifically the feature database and search system.**
The chatbot assistant is a later phase and intentionally not scoped in detail yet.

---

## Problem being solved

- Used car listings rarely have complete or accurate feature lists — it depends on
  whoever wrote the listing remembering to mention things.
- Trim names are inconsistent across sources ("EX-L" vs "EX L" vs "EXL"), making
  comparison and search unreliable.
- There is no existing consumer product that lets someone search "used cars with
  adaptive cruise control AND heated seats AND all-wheel drive under $35k within 25
  miles" and trust the results are complete/accurate.
- Good feature data *does* exist (manufacturer build data, VIN-decodable option codes,
  window stickers) but it isn't standardized or exposed to buyers in a searchable way.

## Core idea

Remove the human-listing bottleneck. Derive features from ground-truth sources instead:
- VIN decode (manufacturer-specific option/package codes where available)
- Manufacturer trim/build specification data (what's standard vs. optional per trim/year)
- AI extraction from listing photos (visible features: sunroof, wheel style, badges)
- AI extraction from uploaded documents (window stickers, Monroney labels, build sheets)

Store the result in a normalized schema (one row per exact year+make+model+trim) so
every vehicle of the same trim inherits the same verified feature set, and listings
just need to reference the correct trim to get accurate, complete feature data.

---

## Phase 1 — Feature database & search (current focus)

### Data model

`model_feature_catalog` — one row per exact (year, make, model, trim) combination.
Each feature is tri-state, matching how automakers actually configure trims:

- `included` — standard on this trim
- `available` — optional package/add-on on this trim
- `not included` — not offered on this trim at all

This is deliberately *not* a simple boolean, because "available as an option" and
"not offered" are both meaningfully different from "standard," and used car buyers
need to know which bucket a given listing actually falls into (which requires
cross-referencing the specific VIN/build, not just the trim, for options that are
truly optional).

See `db/schema.sql` for the full CREATE TABLE statement. Current feature columns
(expand over time):

**Safety & driver assist**: adaptive_cruise, adaptive_cruise_stop_and_go, lane_centering,
blind_spot_monitoring, rear_cross_traffic_alert, front_parking_sensors,
rear_parking_sensors, surround_view_camera, brake_hold

**Technology**: head_up_display, premium_audio, wireless_carplay, wired_carplay,
android_auto

**Comfort & convenience**: ventilated_front_seats, heated_front_seats,
heated_rear_seats, memory_driver_seat, panoramic_roof, hands_free_liftgate

### Known data-modeling challenges to address in Claude Code

1. **Trim name normalization** — need a `trim_aliases` table mapping variant spellings
   ("EX-L", "EXL", "EX L") to the canonical trim key in `model_feature_catalog`.
2. **Individual VIN vs. trim-level truth** — a feature marked `available` at the trim
   level means a *specific* car (VIN) may or may not have it. Need a second table for
   per-VIN confirmed options (from window sticker/build sheet) that overrides the
   trim-level "available" down to a definite yes/no for that specific vehicle.
3. **Listings table** — not yet built. Will reference `model_feature_catalog` by
   (year, make, model, trim) foreign key, plus per-VIN fields: price, mileage, color,
   location, photos, listing source/URL, and confirmed options where known.
4. **Data ingestion pipeline** — how new trims get added to the catalog. Options
   discussed: VIN decoder APIs, manufacturer build-and-price data scraping/licensing,
   AI extraction from window sticker photos/PDFs uploaded by users or scraped from
   listings.

### Search requirements

- Filter by any combination of feature columns (must support "included" and
  "available" both counting as a match, or included-only, depending on user intent)
- Filter by year range, price range, mileage, make/model, distance/location
- Sort by price, mileage, year, distance
- Full-text-ish search across make/model/trim/color/location
- "AI verified" indicator distinguishing catalog-backed listings from unverified
  human-entered listings
- A working front-end prototype of this search UI already exists (interactive HTML
  mockup, built during ideation) — Claude Code should treat that as a UX reference,
  not final code, when building the real front end.

---

## Phase 2 — AI car-buying assistant (future, not yet scoped in detail)

Rough direction, to inform architecture decisions now even though not being built yet:

- Conversational assistant that behaves like a good, unbiased salesperson rather than
  a search-parameter form.
- Should ask clarifying questions when a buyer doesn't know what they want:
  household type (house vs. apartment — relevant for home EV charging), commute
  pattern, climate/region, family size, budget flexibility.
- Should apply location-aware, niche knowledge — e.g. a Bay Area stop-and-go commuter
  benefits a lot from brake hold; this kind of insight should come from a knowledge
  layer the assistant can draw on, not be hardcoded per-region in the UI.
- Should be able to pivot a buyer toward a different vehicle type than what they
  initially asked for, if their stated needs suggest a better fit.
- Implication for Phase 1 architecture: keep the feature schema and search API clean
  and queryable, since the assistant will eventually call into it programmatically
  (e.g. as a tool) rather than duplicating search logic conversationally.

---

## Tech stack (to be finalized in Claude Code)

Not fully decided yet — this section should be filled in / adjusted as real decisions
are made in the coding project. Starting point based on discussion so far:

- **Database**: PostgreSQL (already set up locally on macOS via EnterpriseDB installer,
  version 18.4). Database name so far: `car_info`. Table so far: `car_main_info`
  (note: naming should likely be reconciled with `model_feature_catalog` from this
  spec — decide canonical names early in the Claude Code session).
- **Backend**: not yet chosen (Node/Express, Python/FastAPI, etc. all reasonable —
  decide based on where the AI feature-extraction logic will live).
- **Frontend**: not yet chosen. An HTML/CSS/JS prototype of the search UI exists as a
  reference for UX/interaction patterns (filters sidebar, feature checkboxes, card
  grid, VIN decode panel).
- **AI/VIN decoding**: prior prototyping attempted calling the Anthropic API directly
  from client-side JS for VIN decoding — this does not work for a real product
  (no API key exposed client-side, and a browser sandbox blocked the request in the
  prototype). Real implementation needs a backend endpoint that holds the API key
  server-side and proxies the request.

---

## Open questions for the Claude Code session

1. Finalize database/table naming and reconcile with what's already been manually
   created (`car_info` / `car_main_info`) vs. this spec's proposed naming
   (`model_feature_catalog`).
2. Decide backend framework and project structure.
3. Decide on a real VIN decoding data source — options to evaluate: NHTSA's free VIN
   decoder API (basic year/make/model/trim, US vehicles only, no option-level detail),
   manufacturer-specific decoders, or commercial VIN data providers, combined with AI
   to fill gaps and normalize into the feature schema above.
4. Design the `listings` table and its relationship to `model_feature_catalog`.
5. Design the trim-alias normalization approach.
6. Decide hosting/deployment target once there's a working local version.

---

## Non-goals (for now)

- Payment processing / transaction handling
- Dealer-side tooling or listing management
- Mobile app (web first)
- The full buying-assistant chatbot (Phase 2 — architecture-aware, not implementation-ready)
