# CarScope

A used-car search platform with AI-verified feature data, built to fix what new-car
buying gets right and used-car buying gets wrong. See `PROJECT_SPEC.md` for full
context and `CLAUDE.md` for instructions aimed at Claude Code.

## Getting this running with Claude Code

1. Install Claude Code if you haven't already (see Anthropic's docs at
   https://docs.claude.com for current install instructions for macOS).
2. Move this whole `carscope-project` folder to wherever you want to keep your
   code, e.g.:
   ```bash
   mv ~/Downloads/carscope-project ~/Projects/carscope-project
   cd ~/Projects/carscope-project
   ```
3. Start Claude Code in this directory:
   ```bash
   claude
   ```
4. Claude Code will automatically read `CLAUDE.md` for project context. Tell it
   you want to continue building CarScope and it will read `PROJECT_SPEC.md` next.

## What already exists

- `PROJECT_SPEC.md` — full project specification, problem statement, data model
  rationale, and open questions
- `CLAUDE.md` — context and constraints for Claude Code specifically
- `db/schema.sql` — the PostgreSQL schema already applied to a local database
  (database `car_info`, table `car_main_info`)

## What doesn't exist yet

- Backend service
- Frontend application (a rough interactive HTML/JS prototype exists from
  ideation but isn't part of this repo — describe it to Claude Code or bring
  the file over if you want it used as a UX reference)
- VIN decoding integration
- `listings` table (individual vehicles for sale, referencing the feature catalog)
- Trim-name normalization / alias table

## Local database quick reference

```bash
# Connect to the existing database
psql -U postgres -d car_info

# Once connected:
\d car_main_info      -- view table structure
\dT                    -- view custom types (feature_status)
SELECT * FROM car_main_info \gx   -- view all rows, one field per line
```
