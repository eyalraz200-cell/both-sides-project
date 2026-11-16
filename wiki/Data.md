# Data

## `events.json`

Fetched once by `initPage7()` (`page7.js`) and used by page7, page8 and page9 alike.
One object per event:

| Field | Meaning |
|---|---|
| `rowId` | The xlsx's own stable `row_id` (`"row-11"`). Lets JS pin to specific events by id — all 8 @fold5–@fold6 sample squares are addressed this way (`FOLD6_SQUARE_ROW_IDS` → `p7OccurrenceOfRowId`) |
| `date` | `YYYY-MM-DD`. Sorted lexicographically = chronologically |
| `side` | `"left"` or `"right"` — which camp column the dot lives in |
| `actor` | Join key into `GROUPS`' `actor` field → the dot's color (`p7ActorColor`) |
| `category` | Hebrew category string (the xlsx's `event_type`) → `CATEGORY_TO_IDX` (`page9.js`) |
| `descHeMedium` | Per-event Hebrew description, shown in the hover tooltip |
| `crowd` | Integer crowd estimate or `null` — from the workbook's `crowd` column via `parse_crowd`, see below. Drives the crowd tier (`p7BulgeTier`): the @fold8 hover bulge ([Timeline](Timeline.md#the-hover-bulge--p7bulgetick--p7bulgelist--p7bulgeshift-page7js)) and @fold9's size grid ([Timeline](Timeline.md#the-size-grid--p7sizegridset-page7js)) |

Committed dataset (`events.json` at the repo root, `crowd` field included): **14,300
events — 5,801 left, 8,499 right** (2026-10-13 refresh: ACLED to 2026-10-09 plus the first
Fortress-track run and the 2023 Fortress backfill), from **2023-01-01** to **2026-10-09** —
the sheet's 21,403 rows (17,181 ACLED, 4,216 Fortress, 6 manual) minus
the 2,345 marked in the `hidden` column, the rows whose only source is in
`SOLE_SOURCE_EXCLUDE`, the few still waiting on the pipeline (no `event_type`, or a Fortress
line not yet rewritten), the live `not relevant` rows, and anything dated after the last
ACLED event (`CUT_AFTER_LAST_ACLED`, all below) — counted in `load_events()`'s order. The
2026-10-07 refresh added 2,718 ACLED rows (`row-19440`…, July–October 2026; 800 PLO-only,
36 `not relevant`, 13 flagged for review) and 23 split children; 1,536 events are dated after
the old 2026-07-03 end. Shipped settler events run ~410/month from July against ~240 before —
ACLED's own Palestine settler-actor count rose from 455 (June) to 565–586 (Aug–Sep), and
the old hand+AI filter trimmed more than the five-actor rule does.

**The timeline stops where ACLED stops, for now.** `load_events()` finds the latest date
among rows whose `data_source` is `acled` (2026-10-02 today) and drops every row dated after
it, whatever its source — The Fortress keeps posting weeks past ACLED's last export, and
those fortress-only dots would trail alone at the axis's end. `CUT_AFTER_LAST_ACLED = False`
in `server.py` ships the full tail again; a newer ACLED export moves the cut forward by itself.
`peace movements` (תומכי עסקת חטופים ומתנגדי המלחמה) has **no event before 2023-10-07** —
its first is 2023-10-14.

An unmatched `actor` falls back to `#888`. All six `GROUPS` actors — including `#31CE1C`
(גורמים ערבים ישראלים, `arab israelis`, 545 events) — are present in the data, so every
group appears on the timeline.

## `events-en.json` — English descriptions

`{ rowId: description }`: the workbook's `description_en_short` (step 07) where filled, else
the `Description` column (ACLED's original English text). `events-ar.json` is the same map
from `description_ar`. Both are written by `server.py` next to `events.json` on every start,
and fetched only by their own page (`p7LoadEnglishDescs`, page7.js, picks the file by
`isEnglish()` / `isArabic()`), which stores the line as `descEn` on each event;
`p7EventDesc(ev)` returns `descEn`, else `descHeMedium`. **Committed alongside
`events.json`**, so the deployed translated pages have them — after changing the xlsx,
restart the server and commit all three. It is ACLED content verbatim, under the same
pending-approval status as `events.json`. If the file is missing the English page falls
back to the Hebrew descriptions.

## Data licensing — the xlsx are local-only, never committed

Every workbook (`events.xlsx`, the retired copies in `_xlsx-archive/`,
`archive/combined_V1_hebrew_summaries.xlsx`) and the raw ACLED exports (`raw-*.csv`) contain
ACLED-licensed rows. ACLED forbids giving the public direct access to its content, so they
are **gitignored (`*.xlsx`, `raw-*.csv`) and exist only on local disks** — the public repo's
history was rewritten on 2026-09-22 to remove every past copy (along with
`map/event-points.json` and `_debug-misclassified.json`, which carried per-event data).
A clone without the workbooks still runs: `server.py` serves the committed JSON files
unchanged and skips `_sync_static_events()`.

The **committed derivatives** are exactly three, all written by `_sync_static_events()`
(server.py) and needed client-side by GitHub Pages: `events.json` (date, actor, side,
category, `descHeMedium`, crowd, rowId per event) and the two description maps
`events-en.json` / `events-ar.json` (above). ACLED's EULA
(acleddata.com/eula, read 2026-10-04) permits publishing "Derivative Materials" that are
transformative and cannot be reverse-engineered into the source, and needs no prior approval;
the attribution policy requires naming ACLED, disclosing the manipulation, not attributing the
analysis to ACLED, and the citation form `ACLED, accessed on 10 July 2026. www.acleddata.com`
(the raw exports' date), plus the dataset article reference (Raleigh, Kishi & Linke 2023,
doi.org/10.1057/s41599-023-01559-4). `methodology.html` carries all of that — the article
under its own `<h3>` right after the retrieval-date paragraph in «מקורות הנתונים», as an
English `.ref` paragraph (LTR, left-aligned, title linked to the DOI) on all three twins. Never add any other
event-level export to the repo beyond those three.

## The methodology page — `methodology.html`

**Twins: `en/methodology.html` and `ar/methodology.html`**, hand translations using each site's own group and category names (`I18N_EN` / `I18N_AR` — the Arabic פוגרום label is «أعمال شغب», with «بوغروم» named once in the definition). Each language's legend note links its own page (`FOLD6_NOTE_MORE_HREF`); the English credits link too. Hebrew edits must be mirrored by hand. `build_methodology.py` fills all three appendices.

The full public write-up of everything on this page, in Hebrew, served at the site root
(`/methodology.html`, linked from the legend note's last line — `FOLD6_NOTE_MORE_TEXT`,
js/groups.js, desktop and the mobile מקרא card alike — and from the @fold16 credits card).
It is the **fourth and longest** of the four methodology tiers (@fold6 card → legend note →
@fold16 credits → this page); each tier adds only what the one before left out. Self-contained
(own `<style>`, Discordia title + Assistant body, `dir="rtl"`) with one small inline script,
shared by all three language versions: on load and on `hashchange` it opens the `<details>`
a `#hash` link targets, so a «להנחיה המלאה» jump lands on the prompt text.

Its appendix quotes the seven `0N_*.py` prompts **verbatim**: `python3 build_methodology.py`
rewrites each `<!-- prompt:0N_name.py --><pre>…</pre><!-- /prompt -->` block from the script's
`INSTRUCTIONS` string. **Run it after every prompt edit** and commit the page with the script,
or the public appendix lies about what the model was told. The prose (counts, dates, review
rounds) is hand-written — update it when this page's facts change.

## Refresh automation — `00_fetch_acled.py` + `run_pipeline.py`

Two scripts at the repo root turn an ACLED refresh into two commands (added 2026-10-07):

1. **`python3 00_fetch_acled.py`** (`--dry-run` reports only; `--since YYYY-MM-DD`
   overrides the window). Logs in to ACLED's API with `ACLED_EMAIL` / `ACLED_PASSWORD` (from
   the env or the gitignored `.env`; the account is on a **Partner-tier trial until
   2027-04-06**, after which the account reverts to Open and this endpoint may stop
   answering — the script warns 30 days ahead and fails loudly after), reads only the Israel +
   Palestine events **added or edited since the last run** — ACLED's `timestamp` (last-edit
   time) past the value stored in `_acled-filter/last-fetch.json`; the first run starts from
   the July 2026 export's newest edit (`FIRST_RUN_TS`, 2026-07-10). ACLED corrects and merges
   old events too, and this picks those up without re-reading the table. Deletions come from
   ACLED's deleted-events endpoint (`/api/deleted/read`, by `deleted_timestamp`); if that
   endpoint fails the run says so and applies no deletions. Then:
   - **The fetch filter** keeps a row only when `actor1` is one of `Protesters (Israel)`,
     `Rioters (Israel)`, `Settlers (Israel)`, `Settlement Emergency Squad`,
     `Unidentified Armed Group (Israel)` (`KEEP_ACTORS`). This is the user's July 2026 hand
     filter reverse-engineered from `_acled-filter/` (gitignored: the raw exports and the two
     hand-filtered tables); measured against it the rule misses 13 of ~12,400 live events —
     accepted 2026-10-07. Checked the same day on ACLED's 2026-07-04 → 10-01 data (4,720
     rows, 1,985 kept): the dropped rows that name an Israeli group carry it only as target
     or companion (Palestinians stoning settlers; army escorting settlers; 39 Palestinian
     rioters clashing with settler rioters, coded Palestinian-side first) — all types the hand
     filter dropped too; the user chose to keep the rule as is. It is only the cheap net: step 01 still reads every row and marks
     `not relevant` (police demolitions, foreign actors…). Every `actor1` value the script
     has never seen (`_acled-filter/seen-actors.txt`) is printed with a count, so a renamed or
     new ACLED actor cannot slip past silently — add it to `KEEP_ACTORS` if it belongs.
   - Matches on `event_id_cnty` = `acled_id`: a **new id** is appended as a fresh `row-N`
     (`data_source = acled`, geodata, `crowd` prefilled from ACLED's `crowd size=` tag only when it is a figure — since 2026 ACLED mostly tags a category (small, medium…), which is left blank for step 05 to read from the text; every
     pipeline column blank); a **known id whose text changed** is applied in place: when the
     new text is wording-only (`difflib` ratio ≥ `SMALL_CHANGE` = 0.95) only `Description` is
     refreshed; a real change also blanks `description_he_medium`, `crowd`,
     `description_en_short`, `description_ar` and sets `reclassify = yes`, so the next pipeline
     run redoes the row (type too, unless `event_type_hand` is set). Split and hidden rows are
     never touched. Every changed text is listed with its action in
     `_acled-filter/changes-<date>.csv` (rows marked `by hand`, including a known id whose
     `actor1` ACLED recoded outside the filter, need a decision); `00_fetch_acled.py
     --apply-changes <csv>` replays such a file onto the sheet without the API. A known id
     **on the deleted list** gets `hidden = acled deleted
     <date>`. The workbook is backed up to `_xlsx-archive/events-before-fetch-<date>.xlsx`
     first.
   Only events dated from `DATASET_START` (2023-01-01) are read — the first run on 2026-10-07
   pulled 631 pre-2023 rows that ACLED had merely re-edited; they were deleted again.
2. **`python3 08_dedupe_fortress.py events.xlsx`** (`--dry-run` to only print) — the Fortress
   dedupe, run right after the fetch. Every live ACLED row with a blank `dedupe_note` (not
   hidden, not PLO-only — PLO-only rows never ship, so a Fortress twin of one just stays live,
   decided 2026-10-07) is sent with the live Fortress rows dated ±1 day, synchronous
   `gpt-5.6-terra` calls (8 threads, ~1 s each), same rules as `_dedupe/INSTRUCTIONS.md`.
   `sure` → the Fortress row gets `hidden = dup of row-N`, `acled_duplicate_of`,
   `acled_match = sure`, `dedupe_note` (`… | 08 <date>`), and the ACLED row's `dedupe_note`
   names the twin; `unsure` → the Fortress row keeps shipping but carries `acled_match =
   unsure` + the note, for review; `none` → ACLED `dedupe_note = no fortress twin`. ACLED
   rows checked from the Fortress side on 2026-10-03 carry `read from the Fortress side |
   2026-10-03`. So `dedupe_note` is on ACLED rows too now — it is the "already checked" stamp.
   First run 2026-10-07: 1,365 ACLED rows, 414 sure (335 Fortress rows hidden — some matched
   twice), 33 unsure left live, 846 none.
3. **`python3 run_pipeline.py`** (`--from 02`, `--only 07`, `--xlsx <copy>` to test on a copy
   without touching the json) runs the seven steps below in
   order with no hand copying: `submit events.xlsx` → polls `status` every 2 min (calls
   `retry_failed` on a failed chunk, gives up after 6 h with a resume hint) → `download` →
   moves `events - <suffix>.xlsx` over `events.xlsx` (the previous workbook goes to
   `_xlsx-archive/`). A step with nothing to send is skipped; a step whose state file shows a
   batch already submitted for this workbook and not yet downloaded is resumed, not
   resubmitted (so a crashed run never pays twice). Steps run from the workbook's folder —
   that is where they keep their `*_state.json` and `*_batches/`. At the end it runs
   `python3 server.py --sync-only` (rewrite the three json files and exit — the running dev
   server is never touched) and prints the json diff plus the live / still-pending /
   flagged-for-review counts, then **`notify.py`** opens the review issue.
4. **Review by GitHub issue** (`notify.py` → `approve_check.py`, added 2026-10-13). The run
   opens an issue labelled `refresh` in the project repo (title "Data refresh <date>: N new
   events"; body: counts, the flagged rows and unsure Fortress twins as row id + our own
   Hebrew line — the repo is public, so never ACLED's text), and GitHub e-mails the user's
   notification address (extremists.on.both.sides@gmail.com). `approve_check.py` runs
   hourly: the newest comment on the issue by the repo owner decides — **approve / אשר /
   go / publish / yes** commits the three json files, pushes, comments the commit and
   closes the issue; **no / hold / לא** closes it unpublished; anything else waits. The
   issue number sits in `_acled-filter/pending-issue.json`; a new run supersedes an open
   one. The rows a run appended are known from `new_rows` in `_acled-filter/last-fetch.json`.
5. **Schedule** (launchd; the plists live in `launchd/` and are loaded once by hand with `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/<name>.plist` after copying them there): `com.bothsides.refresh-weekly`
   runs `refresh_weekly.sh` (fetch → pipeline → issue) **Wednesdays 09:00**; `com.bothsides.refresh-monthly` runs `refresh_monthly.sh` (the Fortress track above) **the 10th at 09:00**;
   `com.bothsides.approve-hourly` runs `approve_hourly.sh` every hour — the approve check, plus a **catch-up**: if `_acled-filter/last-fetch.json` is older than 7 days, or if this month's 10th has passed and `_acled-filter/last-tiud.json`'s `run` is older than that 10th (the monthly Fortress refresh) (the Mac was shut down on Wednesday, so launchd skipped the calendar job — a sleeping Mac runs it on wake, a shut-down one does not) it runs `refresh_weekly.sh` itself. `_acled-filter/refresh.lock` (the running pid) stops two refreshes overlapping. Logs in
   `_acled-filter/launchd-*.log`. **macOS privacy protection blocks launchd jobs from `~/Documents`** (`can't open input file` / `Operation not permitted`) unless two things hold: `/bin/zsh`, the Python.app bundle (`/Library/Frameworks/Python.framework/Versions/3.14/Resources/Python.app`), `/opt/homebrew/bin/git`, `/opt/homebrew/bin/gh` and `/usr/local/bin/node` are in System Settings → Privacy & Security → Full Disk Access (granted 2026-10-15), AND each plist's `ProgramArguments` is `/bin/zsh <script>` — starting the script file directly makes macOS attribute the access to the script, which can never be granted. The Mac has to be awake; a missed slot runs at the next
   wake.

## The Fortress track — Tiud runs here, monthly

The Fortress log is no longer a file the user receives: its gatherer, **Tiud** (a Node/TypeScript
project handed over by המבצר on 2026-10-12, installed at `../Tiud`, database at
`~/Library/Application Support/tiud/data/tiud.sqlite`, its own `CLAUDE.md` + `docs/context/`
are its wiki), runs on this Mac. Monthly, `refresh_monthly.sh` (launchd
`com.bothsides.refresh-monthly`, the 10th at 09:00; `approve_hourly.sh` catches up after 35
days) does:

1. **Collect** — `node scripts/run-ts.mjs scripts/overnight-collect.ts 15 5 --from=<last month>
   --skip-classify` in `../Tiud`: GPT-5.6 Sol with web search over Tiud's 22 Israeli sources
   (NGOs, media; OCHA for discovery only), one Israeli source verifies, ~$5, an hour. Its
   prompt (`src/core/llm/prompts.ts`) got our rules on 2026-10-13: the full account
   (`description_long`) is mandatory; the short line keeps attacker count, means, victims,
   damage, soldiers; one place-name spelling; threats / trespass / herding / blocking access /
   outposts count as events. `--skip-classify` (added here) drops Tiud's own shortening +
   categories — our pipeline does that. `TIUD_RANGE_START=2023-01-01` with `--from=2023-01
   --to=2023-09` is the one-off 2023 backfill (Tiud's own range starts 2023-10-06).
2. **Export** — `00_fetch_tiud.py`: Tiud's main-list events keyed by Tiud's event `id` in
   the sheet column **`tiud_id`** (added 2026-10-13; the old rows were matched once by date +
   the log's line, 3,729 of 3,778; `fortress_id` is the legacy report-row number, unused for
   new rows). New → appended as `the fortress` rows with the FULL Hebrew account in
   `description_he_medium` (step 06 moves it to `description_he_original`), Tiud's place
   name, sources (` · `), links, killed. Left Tiud's main list → `hidden = tiud dropped
   <date>`. Text changed after we processed it → `_acled-filter/tiud-changes-<date>.csv`.
   Appended range in `_acled-filter/last-tiud.json` (notify.py reads it).
3. **Dedupe** — `08_dedupe_fortress.py events.xlsx --direction fortress`: new Fortress rows
   (blank `dedupe_note`) vs the SHIPPING ACLED rows ±1 day. Sure → the Fortress row is hidden
   `dup of row-N`; unsure → `acled_match = unsure`, stays live; none → `no acled twin`.
4. **Pipeline** — `run_pipeline.py` as on the weekly track: 01 actor (reads the Hebrew) → 02
   type → 05 crowd → **06 rewrite** (now told the original may be a multi-report account to
   condense; 70–110 chars, up to 160 when the facts need it) → 07 EN/AR → json → issue.

## Classification pipeline (`0N_*.py`, OpenAI Batch API)

Seven standalone scripts at the repo root, each `submit <xlsx>` → `status` → `download`
(writes `<name> - <step>.xlsx` next to the source; `run_pipeline.py` copies it back over
`events.xlsx`, or do it by hand when running a single step).
Run in this order on new rows (every step skips rows whose only source is in `SOLE_SOURCE_EXCLUDE` unless `corroborated_by` is filled — they never ship, so they are never paid for — and every step skips rows carrying its own hand stamp, so a rerun never overwrites a hand decision). The appendix numbers the prompts by file (01…07), not by this run order:

| Step | Writes | Rows it touches |
|---|---|---|
| `01_identify_main_actor.py` | `main_actor` (+ certainty / needs_review / reason) | rows with a BLANK `main_actor` and a `Description` (Fortress rows: their Hebrew line); never a row with a date in `main_actor_hand`, never a hidden row |
| `04_split_subactions.py` | rewrites `Description` + `crowd` on the parent (originals kept in `description_original` / `crowd_total`), APPENDS one child row per extra action (`split_from` = parent `row_id`, fresh `row-N`), blanks `event_type` / `description_he_medium` on both and sets `reclassify = yes` | ACLED/manual rows whose text holds a second action by a subset of the main actor (two crowd figures, or "some / a group / dozens of the protesters"); never Fortress rows, hidden rows, rows already split, or rows with a date in `event_type_hand` or `description_hand` (download would blank the hand-set type / Hebrew) |
| `02_classify_event_type_no_intimidation.py` | `event_type` (+ certainty / needs_review / reason) | rows with a BLANK `event_type`, or `reclassify = yes`. **Rows with a date in `event_type_hand` are skipped** unless `reclassify = yes` |
| `03_translate_hebrew_and_date.py` | `date`, `description_he_medium`; clears `reclassify` (02 runs first and leaves it set) | live rows (not hidden, actor set and not `not relevant`) with no Hebrew yet, or `reclassify = yes`; a date in `description_hand` skips the row |
| `05_extract_crowd.py` | `crowd` in the sheet's own vocabulary (`about 2,000`, `dozens`, `2`) or the explicit `no report`, plus `crowd_reason` | live rows with a BLANK `crowd`: Fortress rows, split halves and manual rows always; ACLED rows only when the text carries a size cue (`CUE` regex) — the pre-2026-10-02 crowd run saw every ACLED row, so a cue-less blank is a decided unknown and gets `no report` by rule on download. A non-blank `crowd` cell is never touched (that is the hand override) |
| `06_rewrite_fortress_desc.py` | Fortress rows only: `description_he_medium` rewritten in the ACLED register (actor named as subject, place from `location`, 70–110 chars, every fact kept; the log's own line moves to `description_he_original`) and a short English `Description` (80–140 chars, no date prefix — the length the English pass will later bring every ACLED row down to), plus `description_note` | live `the fortress` rows with a blank `description_he_original`; a date in `description_hand` skips the row |
| `07_short_english_and_arabic.py` | `description_en_short` (the shipped English: the Hebrew line's facts at about its length, no date prefix, ACLED spellings) and `description_ar` (MSA translation of the Hebrew, fixed glossary in the prompt), plus `description_note`. `Description` is never touched — the classifiers read it | live rows with Hebrew and a blank `description_ar`; Fortress rows only after step 06 has rewritten them; a date in `description_hand` skips the row. Maps results back by `row_id` |

The prompts in 01 and 02 carry the hand-review rules (see the `main_actor` and `event_type`
rows in the column table below). In 01: `peace movements` is used only from 7 October 2023
and covers hostage-deal / ceasefire / anti-war / anti-occupation protests (hostage-deal
protests are never `protesters against government`); anti-occupation and joint Jewish-Arab
protests dated before 7 October 2023 are `arab israelis`. In 02: arson of property with nobody
in it is פגיעה ברכוש, while fire set to an inhabited house or occupied vehicle, a Molotov at an
inhabited house, and fireworks / flares thrown at people (or fired during a clash with police)
are תקיפה בנשק חם; fireworks set off with no target and no clash count as הפרות סדר and the
event takes the main actor's other acts (row-4773: stones → תקיפה בנשק קר). פוגרום is ONE
four-part test, every element stated: a crowd of 30+ with its size given ("tens", which
`parse_crowd` reads as 30, does not count), Palestinians injured or killed by the main actor,
named fire, and concrete detail; missing any → the most serious act described.

`crowd` after step 04 is the size of the
group that performed THAT event's action ("dozens" for the roadblock, "about 40,000" for the
rally it split from); a subset described only as "some" / "a group" gets a blank crowd.

## Source of truth: the xlsx

### `events.xlsx` — the ONE workbook (`EVENTS_XLSX`)

Since 2026-10-02 there is a single workbook at the repo root, `events.xlsx` (sheet
`raw-israel`, 18,499 data rows: 14,715 ACLED rows — 14,451 from the export + 264 split
children from step 04 —, 6 manual rows — 5 hand-added events, `row-15392`…`row-15396`, that
carry no `acled_id`/geodata, + 1 split child — and 3,778 Fortress rows). It is the former `full_v4.xlsx`
with the `crowd` column merged in from the former `Events_with_description_he_medium.xlsx`
(joined once, on the first 80 characters of the English `Description`; 2,811 rows carry a
figure). Those two, `full_v3.xlsx` and the 2026-09-27 backup are parked in `_xlsx-archive/`
(gitignored) and **nothing reads them** — edit `events.xlsx` only, and never reintroduce a
second workbook as a live dependency.

`parse_crowd(raw)` turns the cell's free text (`crowd size=about 2,000`,
`…=tens of thousands`, `no report`) into ONE integer estimate: the larger of any number in
the text and the first word bucket in `CROWD_WORDS` (hundreds of thousands 300,000 · tens
of thousands 30,000 · thousands 3,000 · hundreds 300 · dozens 50 · tens 30); a range resolves to its larger end; blank → `null`. Distribution over the 3,604 shipped events with a figure (2026-10-05): < 100 — 1,414 · 100–999 — 1,166 · 1k–9,999 — 821 · ≥ 10k — 203.

Columns:

| Column | Used as |
|---|---|
| `main_actor` | `actor` — lowercase strings matched verbatim by `GROUPS`. **Hand overrides:** 7 pre-Oct-7 joint Arab-Jewish / left protests were moved `peace movements` → `arab israelis` on 2026-09-27 (the pink group starts 7 Oct 2023), and a 2026-10-03 review moved ~30 more (anti-aid / anti-deal rows out of `peace movements` into `right wing protesters`, October Council and anti-Iran-war rows into `protesters against government`, Jewish nationalist violence in Jerusalem out of `settlers`). The rules are in `01_identify_main_actor.py`'s prompt. Every hand-set row carries its date in `main_actor_hand`; a classifier rerun must skip those rows |
| `event_type` | `category` — Hebrew, 10 distinct values = `P9_CATEGORIES` one-to-one. **Hand overrides live only in this column** — the 2026-09-17 reclassification of 8 rows out of פוגרום (`row-7660`, `8108`, `8242`, `8717`, `9457`, `9715`, `12865`, `14679`; see commit `d43fcc3`) was lost once when the dataset moved to `full_v4.xlsx` and re-applied on 2026-10-03. A second hand pass on 2026-10-03 changed 63 more rows after an outlier review (stones at houses → נשק קר, "armed" without use → פיזית, eggs/smoke/objects → הפרות סדר, crowd of 30+ (raised from 20 on 2026-10-04) + violence + fire → פוגרום, tear-gas launchers → נשק חם, etc. — the rules now live in `02_classify_event_type_no_intimidation.py`'s prompt). **Every hand-set row carries the date in column `event_type_hand`**; a classifier rerun must skip those rows |
| `date` | `date` |
| `description_he_medium` | `descHeMedium` (every shipped row has one; an empty cell would ship as `null`) |
| `row_id` | `rowId` — the stable per-row handle JS pins to, and what a harness reports back for marking rows in the sheet |
| `actor_type` | unused by code (hidden column J). Sub-type filled for three groups of rows: `anti judicial reform demonstrators` (2,205) and `anti government protesters` (399) — both `main_actor` `protesters against government` — and `hostage deal protesters` (2,228; 2,222 of them `main_actor` `peace movements`, 4 `right wing protesters`, 2 `protesters against government`) (so תומכי עסקת חטופים ומתנגדי המלחמה = left activists + hostage-deal protesters; the sub-type column keeps them distinguishable) |
| `Description` | ACLED's original English text (hidden column in the sheet). **Read by `load_events()`** as the English fallback for `events-en.json` where `description_en_short` is blank, and an input to the classifier scripts |
| `location`, `fatalities` | unused; hidden in the sheet |
| `data_source` | Column Q. Which dataset the row came from: `acled` (14,715, split children included), `manual` (the 5 hand-added rows + 1 split child), `the fortress` (3,778 rows, `row-15397`…`row-19174`, appended 2026-10-02 from `_xlsx-archive/tiud-events-2026-09-29.xlsx` — a Hebrew settler-violence log, 2023-10-06 → 2026-09-28; `main_actor` was assigned by hand on 2026-10-02 and refined by the ARMY ACTS review — today 3,727 `settlers`, 22 `right wing protesters` (aid-convoy blockades, Flag March assaults, Old City / al-Aqsa incidents), 29 `not relevant` (army- or state-led rows); 46 judgment calls carry `yes` in `main_actor_needs_review`, column U. `event_type` was filled by `02_classify_event_type_no_intimidation.py` on 2026-10-03 for the 2,352 live rows (57 flagged `event_type_needs_review = yes`); the model's Hebrew reasoning sits in `event_type_reason`. A sample review the same day moved 172 grazing incursions ניכוס שטח → הפרות סדר (appropriation now needs a tent/caravan/fence/outpost — rule added to the 02 prompt, with a passive-voice rule and a displacement-outcome rule) and fixed 8 sampled misfires; all stamped in `event_type_hand`. **Deduped against ACLED on 2026-10-03** by reading every pair within ±1 day (see `_dedupe/`, gitignored): 1,416 rows were `sure` duplicates of an ACLED event, 342 `unsure`, 2,020 have no ACLED counterpart; a second reading of the 342 the same day (`_dedupe/pass2/`, 12 readers, ±1-day ACLED window, told to prefer `sure` when place and act line up and nothing contradicts) resolved 293 `sure`, 38 `distinct`, 11 `unsure`, and the user decided those 11 (5 sure, 6 distinct; note ends `| user 2026-10-03`) — so 1,714 `sure` in all and no `unsure` left. **ACLED wins — when the ACLED row ships:** every `sure` Fortress row carries `dup of row-N` in its `hidden` column, so `load_events()` drops it. Where row-N is a PLO-only ACLED row, that ACLED row carries `corroborated_by` and ships instead (230 rows, see `source` below), so the event is never erased from both sources. `load_events()` also holds back any row with a blank `event_type`, or a Fortress row whose `description_he_original` is blank (not yet rewritten by step 06); `distinct` and `unsure` rows stay live. `dedupe_note` holds both readers' reasons (`| pass2: …`). The log's own internal duplicates (same incident twice in the Fortress sheet) were read on 2026-10-04: 87 rows carry `fortress dup of row-N` in `hidden`.) Not read by the site yet; distinct from `source`, which is the news outlet |
| `acled_duplicate_of`, `acled_match`, `dedupe_note` | Columns V–X, Fortress rows only: the `row_id` of the ACLED row describing the same incident, `sure` / `unsure`, and the reader's one-line reason. The note also lists sibling Fortress rows that matched the same ACLED event — the Fortress sheet has ~145 internal duplicates (371 rows) |
| `fortress_id`, `fortress_categories`, `fortress_links` | Columns R–T, Fortress rows only: the log's own row number (never confuse with `row_id`), its `·`-separated tags (25 distinct, multi-label), and its source URLs |
| `corroborated_by` | ACLED rows only: the Fortress row id(s) that describe the same incident. A sole-source PLO row with this filled ships after all (`load_events()`), and every pipeline step processes it |
| `event_type_prev` | The category a row had before the 2026-10-04 second pass of step 02 (`RERUN_ALL=1`), filled only where it changed — for review and undo. Not read by the site |
| `crowd` | Column P. Free text (`about 2,000`, `tens of thousands`, `2`) or the explicit `no report` (= unknown, deliberate); **read by `load_events()`** via `parse_crowd` (`no report` → `null`). Filled by `05_extract_crowd.py`; the model's one-line quote sits in `crowd_reason` |
| `hidden` | Column O, optional. **Read by `load_events()`**: any non-empty cell keeps the row in the workbook but drops it from `events.json`. Marked rows are also filled yellow in the sheet. 1,804 rows: 2 hand-marked (`row-7707`, `row-2145`), 1,715 Fortress rows that duplicate an ACLED event (`dup of row-N`), 87 Fortress rows that duplicate another Fortress row (`fortress dup of row-N`) |
| `source` | `;`-separated outlet names, filled on every row (backfilled from the raw ACLED exports on 2026-09-23). **Read by `load_events()`**: a row whose *only* source(s) are in `SOLE_SOURCE_EXCLUDE` (`server.py`) is dropped. The set is `{plo negotiations affairs department}`: the sheet's largest source (5,061 rows, all settler events), and the rows that cite nothing else are excluded (3,806) — **unless column `corroborated_by` names a Fortress row describing the same incident** (230 rows, since 2026-10-05: the Fortress copies had been hidden as their duplicates, so the event had vanished from both sources; now the ACLED row ships and the Fortress row stays hidden as `dup of row-N (ACLED kept, corroborated)`). The 1,025 that cite another outlet too stay. Empty the set to ship every row. Origin split of the 96 outlets: `sources-by-origin.csv` (untracked) |

### The four geodata columns

`events.xlsx` carries four geodata columns: `acled_id` (ACLED
`event_id_cnty`, e.g. `ISR13526`), `latitude`, `longitude`, `geo_precision` (ACLED's 1 =
named settlement, 2 = nearby stand-in, 3 = region centre only; 11,576 / 3,108 / 31 rows —
step 04's split children inherit their parent's geodata and `acled_id`).
Each row was matched against the raw ACLED exports (`raw-israel.csv`, `raw-palestine .csv`,
repo root) on `(date, Description == notes, location)` — 14,451/14,451 matched, zero
unmatched. Coordinates are settlement centroids: 904 distinct points across all rows.
Two row pairs in the sheet are literal duplicates of one ACLED event and share an `acled_id`:
`row-4132`/`row-4134` (`ISR42882`), `row-8895`/`row-8896` (`PSE46925`). `server.py` reads this
file for events, but **nothing in the page consumes the geodata** (gitignored, see above).

> **Removed — don't reintroduce:** the @fold16 event map (`map.js`, `map/region.geojson`,
> `map/event-points.json`), snapshot at commit `834ee0d`; its geodata came from
> the workbook's `latitude`/`longitude` columns.

**There is no `side` column.** The camp split is derived from `main_actor` via
`ACTOR_SIDE` in `server.py`, which must stay in sync with `FOLD4_COALITION_ROWS` /
`FOLD4_CHANGE_ROWS` in `js/groups.js`. A row with an unmapped actor is skipped and reported
as a startup warning — today only `not relevant` (11 live rows), which is off the site by
design.

`server.py`'s `load_events()` rebuilds the JSON **in memory on every server start**, and
`/events.json` serves that — so local dev is always current with the xlsx.

**The committed static `events.json` is auto-written on server start** (`_sync_static_events()`)
whenever the generated content differs from the file on disk — same bytes as `/events.json`
(`ensure_ascii=False`, single line), so an unchanged xlsx leaves git clean. Deployments that
don't run `server.py` (GitHub Pages) read that file: after editing the xlsx, restart the
server and **commit the rewritten `events.json`** (and `events-en.json` / `events-ar.json`, which `_sync_static_events()` writes the same way). A stale copy with no `crowd` field makes
`p7BulgeTier` return 0 for every event, and @fold9's size grid then never resizes anything.

Note that `server.py`'s mtime watcher polls `.html`/`.css`/`.js` files only (at the root
and under `js/`) — it does **not** watch the xlsx. Editing the spreadsheet requires a server
restart, not just a reload.

## Category mapping

`CATEGORY_TO_IDX` (`page9.js`) maps an event's `category` to its `P9_CATEGORIES` index.
It is **derived** — `Object.fromEntries(P9_CATEGORIES.map((c, i) => [c, i]))` — because
the pill labels and the xlsx's `event_type` values are now the same Hebrew strings, so
the two lists can't drift. See [Drag-and-Drop](Drag-and-Drop.md) for the full table.

Two Hebrew label lists must stay in sync with each other:
`P9_CATEGORIES` (`page9.js`) and `FOLD6_SQUARE_LABELS` (`js/groups.js`).

## Design source

Figma file `QASHSt1u7b6m6ASgrUPswf` ("Design"). Screens are revised one at a time to
pixel parity — **only pages explicitly documented as revised should be treated as matching
Figma**; everything else is still an older placeholder layout.
