# Instructions for Claude Code

This file is read automatically when you start a Claude Code session in this
directory. Read `PROJECT_SPEC.md` in full before doing any work — it has the
complete project context, rationale, and open questions.

## Environment state (as of project handoff)

- macOS, PostgreSQL 18.4 installed via the EnterpriseDB installer
  (`/Library/PostgreSQL/18/`)
- A database called `car_info` already exists locally with one table,
  `car_main_info`, created from `db/schema.sql` in this project
- One example row has been manually inserted (2021 Audi Q5 Prestige)
- No backend or frontend code has been written yet — this is a fresh build
- An HTML/JS interactive prototype of the search UI was built during ideation
  (not part of this repo) — ask the user to describe it or paste it in if you
  need the UX reference; don't assume its implementation details

## First things to do in a new session

1. Read `PROJECT_SPEC.md` fully.
2. Confirm current PostgreSQL connection details with the user (host/port are
   almost certainly localhost:5432, user `postgres`, database `car_info` —
   but confirm password handling; do not hardcode a password into any file
   that gets committed to version control).
3. Resolve the naming question in the spec's open questions section before
   writing new code against the table — either keep `car_main_info` or
   migrate to `model_feature_catalog`, but don't let both names coexist in
   the codebase.
4. Propose a project structure and tech stack based on the "Tech stack" section
   of the spec, and get explicit sign-off before scaffolding, since none of
   those decisions are final yet.

## Constraints to respect

- The user is following along on macOS Terminal and is relatively new to
  command-line database work — explain psql/terminal commands when they come
  up, don't assume familiarity.
- Never put API keys or database passwords in files that would be committed
  to git. Use a `.env` file and make sure `.gitignore` excludes it.
- The AI VIN-decoding feature must go through a backend endpoint, not a
  client-side API call — a client-side prototype attempt during ideation
  confirmed this doesn't work (no secure place for the API key, and browser
  sandboxing blocked direct calls anyway).
