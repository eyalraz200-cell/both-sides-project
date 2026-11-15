# Data to-do (pinned 2026-10-03)

The running list of data work agreed with the user. Strike items as they land and note the
date; the rules behind each one live in [Data](Data.md).

## Pinned (2026-10-13)
- [x] **First Fortress-track run on real data** (2026-10-13): 438 Tiud rows deduped against
      ACLED (201 hidden as `dup of row-N`, 6 `unsure` left live), the rest through 01–07 and
      shipped.
- [x] **Fortress 2023 backfill, 2023-01-01 → 2023-10-06** (2026-10-13): two Tiud runs (the
      aborted $7 one plus a $4.26 Aug–Oct run) left 180 main-list events for Jan–Oct 2023,
      all exported, deduped and shipped. 56 unverified 2023 candidates sit in Tiud's `pending`
      list; they enter only if a later run verifies them.
- [x] **ACLED's latest week** (2026-10-13): fetched to 2026-10-09 (317 new rows, 93 text
      edits applied — 14 rows redone, 79 wording-only), shipped. The Wednesday job carries on.
- [ ] **Short EN/AR still blank** on 7 rows step 07 judges too long on every pass
      (`row-4636`, `4642`, `7087`, `20169`, `20308`, `21179`, `21954`): English falls back to
      ACLED's text, Arabic shows Hebrew until a hand pass.
- [ ] **Hebrew re-translation**: 121 rows the two gpt-6-astra fidelity checks of 2026-10-13
      flagged were re-translated with the fidelity rules added to the step 03 prompt the same
      day; the other ~13,800 shipped rows keep their earlier Hebrew (a full re-run ≈ $10, not
      ordered).

## Schedule
- [ ] **Three dead weeks, 2026-10-21 → 2026-11-15:** the 10-21 refresh (180 events to 10-16) sat
      unapproved on issue #18; 10-29 runs hit `Operation not permitted` on Python again (cause
      unknown, did not recur after the move); the folder then moved to
      `~/Documents/Work/Projects/…`, so the 11-04 / 11-11 weekly and 11-10 monthly jobs could not
      start (plists repointed 2026-11-15); and ACLED retired the `page` parameter (cursor paging
      since 2026-11-15). The hourly catch-up re-runs the weekly refresh by itself now that
      `last-fetch.json` is overdue; ~706 new ACLED rows are waiting.
- [x] **launchd could not read the project folder** (2026-10-15): macOS privacy protection.
      Fixed the same day — Full Disk Access granted to zsh, Python.app, git, gh and node, and
      the plists now start `/bin/zsh <script>` rather than the script file (see
      [Data](Data.md#refresh-automation)). The first Wednesday run (2026-10-14) was lost;
      the next is 2026-10-21 09:00.

## In flight
- [x] Second split pass (70 rows → 84 children): classified, translated, crowds corrected, shipped (2026-10-03).
- [x] ACLED refresh automation (2026-10-07): `00_fetch_acled.py` (API pull + the five-actor
      fetch filter + append/flag/hide by `acled_id`) and `run_pipeline.py` (all seven steps
      unattended, then `server.py --sync-only`). See [Data](Data.md#refresh-automation).
- [x] First real run of the automation (2026-10-07): fetch → 08 dedupe → 01–07 → json, site
      now runs to 2026-10-02. Left for the user: 33 `unsure` Fortress twins (live;
      `acled_match = unsure`, listed in `_acled-filter/dedupe-2026-10-07.log`), 13 new rows
      flagged `needs_review`, 356 ACLED text edits to old rows in
      `_acled-filter/changes-2026-10-07.csv` (sheet untouched); 6 new rows still without
      `description_en_short`/`description_ar` (step 07 judges them too long on every pass —
      English falls back to ACLED's text, Arabic shows Hebrew until a hand pass). Audit
      2026-10-07 also left 4 `not relevant` calls for the user to confirm against past rulings:
      row-20085 (Druze protest asking the government to help Syria's Druze — 37 older Druze
      protests are `protesters against government`), row-21914 (Standing Together at Lapid's
      home urging an opposition alliance), row-21210 (Damon Prison vigil for Palestinian
      prisoners), row-21090 (left-wing protest at a chief rabbi's installation).
- [ ] **ACLED Partner-tier trial ends 2027-04-06** — renew or the fetch stops.
- [ ] `08_dedupe_fortress.py` (OpenAI, same rules as `_dedupe/INSTRUCTIONS.md`), run **right
      after the fetch, before step 01**: new ACLED rows vs Fortress rows within ±1 day; a `sure`
      match hides the Fortress row as `dup of row-N`. **Decided 2026-10-07: PLO-only ACLED rows
      are not dedupe candidates** — they never ship, so a Fortress row matching one stays live
      and no new `corroborated_by` is written (the existing 230 stay as they are). Unsure pairs
      go to the review email. Built and run 2026-10-07.
- [x] Fortress updates (2026-10-13): המבצר handed over Tiud, their gatherer; it runs here monthly — `refresh_monthly.sh` (collect → `00_fetch_tiud.py` → `08 --direction fortress` → pipeline). See [Data](Data.md#the-fortress-track--tiud-runs-here-monthly). The `fortress-log` GitHub repo and `Fortress-Feed-Brief.md` / `Fortress-Handover-Prompt.md` are obsolete.
- [ ] 2023 backfill for the Fortress (Jan–Sep 2023, Tiud's own range starts 2023-10-06): `TIUD_RANGE_START=2023-01-01 … --from=2023-01 --to=2023-09 --skip-classify`, cap $45, 3–4 h. Started by mistake on 2026-10-13 and killed after a minute — a few January 2023 events are in Tiud's database from it. Run only when the user says.

## Tail cut (temporary)
- [ ] `server.py` drops every row dated after ACLED's last day (`last_acled`, 2026-10-02 since
      the 2026-10-07 refresh) — the Fortress tail past it is off the site **for now only**. Every pipeline step (actor, split,
      type, Hebrew, English, Arabic, crowd) still runs over them so they are ready the day the
      cut is lifted. Lifting it = removing the `last_acled` check, not re-processing.

## Completeness
- [x] **Every shipped event must carry actor, date, Hebrew description, event type and a crowd
      field** — crowd may be "unknown", but the field exists and is deliberate, never an
      accident of a missing column. Today: actor/date/type/desc complete; crowd known on
      ~3,000 of ~12,400.
- [x] Crowd for the rest — `05_extract_crowd.py`, 2026-10-03: 4,697 rows sent, 817 new figures (479 ACLED, 338 Fortress), 3,880 `no report`, 9,439 cue-less ACLED blanks marked `no report` by rule. Every live row now has a deliberate crowd value.
- [x] **Fortress Hebrew** is the log's terse line ("בתים הותקפו"). Rewrite every Fortress row in
      the ACLED-derived Hebrew register: past tense, the actor named explicitly ("מתנחלים תקפו
      בתים ב…"), place kept, same length as the ACLED Hebrew rows.
      → `06_rewrite_fortress_desc.py`, queued 2026-10-03 behind the crowd run (2,352 rows); writes
      the English line in the same call. Then: sample review, restart, commit.
- [x] **English is far too long** — step 07 done 2026-10-04: every shipping row has `description_en_short` (median 1.35× its Hebrew, max 380 chars). Shorten every English description to the
      Hebrew length — same facts as the Hebrew, nothing more.
- [x] **Fortress → English**: the English page shows Hebrew tooltips for Fortress rows — covered by step 06 above.
- [x] **Arabic for every event** — `description_ar` on every shipping row (step 07, 2026-10-04); server writes `events-ar.json`, page7 loads it on ar/.
- [x] Hebrew terminology pass (2026-10-03, user's calls): משתמטים/השתמטות → עריקים/עריקות everywhere; ASCII `"` → ״; המהפכה המשפטית → הרפורמה המשפטית (both translated ACLED's "overhaul"); כיכר אל־קודס (Tamra) kept — a place name. ערבים־ישראלים → ערבים ישראלים.

## Classification
- [x] Aimed-at rule (2026-10-13, reader report): a person the source calls "a demonstrator" who acts AGAINST the main actor's crowd is a counter-protester, never the main actor; his act never raises the category. Row 826 (Edelstein's house, 26 Mar 2023, pepper spray at the protesters) → הפגנה לא אלימה by hand, he/en/ar lines reworded to «אדם נוסף». In the 02 prompt.
- [x] Fire-at-people rule tightened (2026-10-13, reader report): fireworks are נשק חם only when the text names a human target; fireworks fired during a block/riot/clash with no stated target are הפרות סדר (reverses the round-3 'during a clash counts' note). Row 1714 (Ayalon, 5 Jul 2023, 25,000) set by hand → הפרות סדר. The other round-3 rows re-read: 948, 954, 955, 2245, 6317, 19195, 19391 name a target and stay חם; 940 (Umm el-Fahm, stones and fireworks thrown while clashing with police, no target for the fireworks) → תקיפה בנשק קר by hand — stones in that sentence are read as aimed at the police.
- [ ] **ACLED self-dedupe (pinned 2026-10-13)** — ACLED codes one multi-site attack as one record per location ("coded separately" in the notes); step 08 only compares ACLED to the Fortress, so the 2026-06-07 spree shipped as four dots (reader report; rows 6648, 6649, 15024 hidden by hand as `dup of row-6647`). To build: a same-actor, same-day pre-filter in 08 ("coded separately" or a shared opening sentence → keep the row with the casualties, hide the rest), model check only for clusters it can't resolve.
- [x] **244 Fortress rows un-hidden (2026-10-04)** — resolved 2026-10-05 the other way round (the ACLED twins ship via `corroborated_by`; see the 2026-10-05 item below): they were hidden as `dup of row-N`, but row-N is an ACLED row that never ships (PLO-only or hidden), so the event vanished from both sources. Rule now: a Fortress duplicate is hidden only when its ACLED match ships. The note is in `dedupe_note` («kept 2026-10-04»); backup in `_xlsx-archive/`. They need step 02 (164 rows), 05 (164), 06 (all 244) and 07 (all 244); `server.py` holds back any row with no `event_type` or an un-rewritten Fortress line, so they ship by themselves once processed. Restart + commit `events.json` after.
- [x] Commit `events.json` / `events-en.json` / `events-ar.json` + today's scripts, server and wiki (site is stale).
- [x] Prompt check before the rerun (2026-10-04): 190 stratified ACLED rows run live; user ruled on block+clash, police clashes, counter-protesters, abduction vs in-place detention, road paving — all in the 02 prompt.
- [x] Dot flagging round 1 (2026-10-04): pogrom crowd threshold raised to 30+ (a stated 15/20 or no size is not a crowd); 5 live pogroms reclassified by hand (rows 8668, 9523, 11015, 13442, 18628). 20 pogroms remain.
- [x] Dot flagging round 2 (2026-10-04): עימותים / confrontations / scuffles without a described assault are הפרות סדר, not תקיפה פיזית; protesters who were attacked keep their own conduct; one participant's act ≠ the crowd's. 7 rows set by hand (13, 42, 1253, 1707, 3253, 4630, 4667).
- [x] Dot flagging round 3 (2026-10-04): fireworks, firecrackers, flares, torches or Molotovs launched/thrown AT A PERSON are תקיפה בנשק חם (were קר); rows 19276, 19391 set by hand; fireworks fired during a riot/clash with police count as at them — rows 940, 948, 954, 955, 2245, 6317, 19195 → חם; 4773 (set off while chasing people) stays קר.
- [x] Abduction wording (2026-10-04): in החזקה בכפייה events, detained → החזיקו בכפייה (never עיכבו); abducted → חטפו only when the place or manner is given, else לקחו בכפייה. 36 of 40 Hebrew + Arabic lines updated; rule in 03, 06 and 07 prompts.
- [x] Pogrom standard (2026-10-04): big crowd with stated size + Palestinians hurt/killed by the main actor + named fire + concrete detail, all four; 22 pogroms reclassified by hand, 16 kept and stamped. In the 02 prompt.
- [x] House takeovers (2026-10-06): "seized a house" is ניכוס שטח; החזקה בכפייה only when people are stated to be held inside. 10 rows moved by hand; rule in the 02 prompt and all three methodology pages.
- [x] 244 un-hidden Fortress rows whose ACLED twin was PLO-only (2026-10-05): switched to the ACLED rows instead — 230 ACLED rows marked `corroborated_by`, now ship and went through steps 02, 05 and 07; the 244 Fortress copies are hidden again as their duplicates. Site 12,053 → 12,283; methodology counts updated.
- [x] **Second pass of step 02** (2026-10-04, `RERUN_ALL=1`): 12,332 rows re-sent; old value kept in `event_type_prev` where it changed. Review: bulldozing without a road is פגיעה ברכוש, Molotovs at inhabited houses / fire on an occupied car are תקיפה בנשק חם — prompt fixed, 116 rows re-run, 3 set by hand.
- [x] The 342 `unsure` Fortress↔ACLED pairs — second reading 2026-10-03 (`_dedupe/pass2/`): 298 sure (hidden `dup of row-N`), 44 distinct (stay live); the last 11 decided by the user.
- [x] Internal Fortress duplicates (2026-10-04, `_dedupe/fint/`): live Fortress rows grouped by place ±1 day (273 groups), read by 6 readers — 63 duplicate sets, 87 rows hidden as `fortress dup of row-N` (most detailed row kept).
- [x] Flagged Fortress rows (2026-10-03): 55 settled by the existing rules, 15 by the user. User rule: an act done by soldiers, a regional-defence (גמ״ר) soldier or a settlement guard — even with settlers along or at their request — is `not relevant` (army act, off the site); a רבש״ץ who shoots stays `settlers`. Refined the same day: settlers WITH soldiers, settlers-then-soldiers, and a guard alone stay `settlers`; "soldiers known as settlers" are `not relevant` (10 rows).

## Methodology copy (its own task)
- [x] `methodology.html` — the full write-up, prompts injected by `build_methodology.py`; linked from the legend note and the @fold16 credits (2026-10-04).
- [x] Methodology copy at all four tiers (@fold6 card, legend note, @fold16 credits, methodology pages) names ACLED and HaMivtzar, the editing/translation and the project-owned analysis — he/en/ar (2026-10-05).
