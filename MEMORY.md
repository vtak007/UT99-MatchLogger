# MatchLogger — MEMORY

Project-specific findings for the UT99 MatchLogger mutator (all-weapons DM server:
UT469e, IG+, ACE v14e, Nexgen 112N, NFO managed host, FTP/WinSCP only — no SSH).

## CONFIRMED ROOT CAUSES

- **StatLogFile finalize is a move-to-self when temp == final.** `MLFileWriter extends
  StatLogFile`. On `CloseLog()` the engine finalizes by moving `StatLogFile` (working
  file) → `StatLogFinal` (destination), and that move **deletes the destination first**.
  If `StatLogFile == StatLogFinal`, it deletes its own source and the move fails with:
  `Warning: Error moving file 'X' to 'X' (The system cannot find the file specified.)`
  and no output file is produced. **Fix: the two names MUST differ** — write to
  `<name>.tmp`, finalize to `<name>`. This is the Rev 4 / Rev 6 design in
  `MLFileWriter.OpenFile()`. Evidence: server.20260815_0240.log lines 635–637 (Rev 5,
  same-name) vs. the older working `.html`/`.csv` files produced by Rev 4.

- **Target directory must already exist and be writable by the game-server process.**
  StatLogFile does NOT create directories. A folder created over FTP can be owned by the
  FTP login rather than the game process. Fix: duplicate an existing server-created Logs
  subfolder (e.g. `Logs/NSC`) and rename it, so it inherits the correct owner/permissions.

- **`.html` showed as raw markup in browsers: UTF-16 output.** `StatLogFile` writes
  UTF-16LE without a BOM by default, while the page declares `charset="UTF-8"`. Fix
  (MLFileWriter Rev 7): set `Encoding = FILE_ENCODING_UTF8` before `OpenLog()` in
  `MLFileWriter.OpenFile`. Confirmed live 2026-12-04: output is UTF-8 from the first match
  on the Rev 7 build. Existing UTF-16 pages were converted with `tools/convert-html-utf8.ps1`.

- **`ucc make` aborted with nothing saved after Rev 7.** `Encoding` is 469-only, so ucc asks
  "will not work on UT v436 ... Are you sure you want to continue?". With no stdin it
  aborted. `build.ps1` now pipes `Y`. Safe because the server enforces
  `MinClientVersion=469` (server ini, `[Engine.GameEngine]`); the local client ini's value
  is irrelevant.

- **Duration showed `16m 50.000000s`.** UnrealScript's `%` operator is float-only, so
  `int % int` returns a float. Fix (MatchLogger Rev 14): integer remainder
  `n - (n / 60) * 60` in `ExportHTML`. Do not use `%` for integer formatting.

## RULED-OUT THEORIES (do not re-try)

- **`ucc make -All` in the build script** — WRONG. `-All` forces a rebuild of every
  `EditPackages` entry, which on this box also recompiles and overwrites `SmartSB124.u`,
  `PersistentMute.u` and `DynamicBotBalancer.u` (the other entries with sources present;
  the stock packages and the source-less dependency entries `Nexgen112N` / `IACEv14` have
  no `.uc` and would just churn). This set GROWS as projects are added — re-check
  `EditPackages` rather than trusting this list. `build.ps1` deletes `MatchLogger.u` at
  step 2 and plain `ucc make` only builds packages whose `.u` is missing — so plain
  `make` already builds exactly this one package. Verified 2026-08-21: after a real run,
  `SmartSB124.u`,
  `PersistentMute.u` and `Botpack.u` md5s were byte-identical before and after (that run
  predates `DynamicBotBalancer`, added 2026-09-03, so it was not part of that check).
  NOTE: `UT99 SmartSB`'s own `build.ps1` also runs plain `ucc make`, with the same NOTE in
  its step 3 — there is no latent `-All` trap there. Verified 2026-10-31; an earlier
  version of this line claimed SmartSB still carried `-All`, which was wrong.
- **Mutator name wrong / not loading** — No. `MatchLogger.MatchLogger` is correct in the
  `.int`, ServerPackages, and the `?mutator=` line; log shows one `Add mutator` per map.
- **Nexgen "Mutators Used" double-loading it** — No. Single load per map confirmed in logs.
  NOTE: that box IS functional (Nexgen re-applies its mutator list on map switches), so
  MatchLogger must stay listed there or it gets dropped after a Nexgen-controlled switch.
- **469 file-write sandbox blocking `.html`/`.csv`** — No. Other loggers write to `../Logs`
  fine, and Rev 4 wrote `.html`/`.csv` successfully.
- **Subdirectory path handling in StatLogFile** — No. Writing to `../Logs` (no subdir)
  also failed under the broken same-name scheme.
- **"Write directly to the final file" (StatLogFile == StatLogFinal)** — WRONG FIX. This
  is what *causes* the move-to-self failure (was Rev 5). Never reintroduce it.

## PROJECT CONVENTIONS

- Source of truth is the repo: `Source/*.uc` in the Dropbox project folder (git,
  `vtak007/UT99-MatchLogger`). Build with `pwsh ./build.ps1`, which wipes and re-copies the
  mirror at `C:\UnrealTournament\MatchLogger\Classes` from `Source/` and runs `ucc make`.
  Never edit the mirror directly — the next build overwrites it.
- Deploy the freshly built `C:\UnrealTournament\System\MatchLogger.u` to the server —
  NOT the stale copy in the Dropbox project folder.
- After a deploy, restart the server and judge the build only on a match that ended after the
  restart (the first `Log file open` time in `server.log`). On 2026-12-04, three old-theme
  pages turned out to predate the restart, not to come from the new build.
- The HTML theme CSS lives in `ExportHTML` and is duplicated in `tools/starship.css` (used
  by `tools/restyle-html.ps1`). Change both together.
- Match pages are archived by hand in `D:\Dropbox\Gaming\UTLogs\MatchResults\HTML` and
  `\CSV`. All archived pages are UTF-8 with the Starship theme.
- `MatchLogger.ini` is untracked (global `*.ini` rule). The live VPS config uses
  `LogPath=../Logs/MatchResults/` (**with** trailing slash, relative to `System`) and
  `LogMode=2` (HumansOnly).
- As of Rev 13, output is written at a natural end-of-game (`HandleEndGame`) **and** on
  mapvote/admin map changes (`Level.NextURL` watchdog + `Destroyed()` fallback). The older
  note that mapvote-ended maps do not log is obsolete.
- Write validation (as of Rev 13): `OpenFile()` now rejects empty names and the temp==final
  case with a logged error; `ExportHTML`/`ExportCSV` return real success and
  `LogMatchResults` logs `write INCOMPLETE` on failure. Remaining limitation: UnrealScript
  cannot detect a native `OpenLog()` failure directly — a finalize failure only shows as an
  engine `Warning: Error moving file` line, so watch for that in server.log.

## CHANGE LOG

- 2026-12-05 — Live-tested and approved: Starship theme (first completed match after the
  23:06 restart) and Rev 14 duration (whole seconds). Docs updated; `Workspace Map.md` and
  `open-items.md` added.
- 2026-12-04 — MatchLogger Rev 14 (`fix/duration-format`): integer seconds in the HTML
  duration (`%` is float-only).
- 2026-12-04 — Starship console theme in `ExportHTML` (CSS only) plus `tools/starship.css`
  and `tools/restyle-html.ps1` (`feature/scifi-theme`). All archived pages restyled.
- 2026-12-04 — MLFileWriter Rev 7: UTF-8 output (`fix/utf8-output`); `build.ps1` answers
  ucc's v436 prompt and shows ucc output on failure; `tools/convert-html-utf8.ps1` added.

- 2026-10-31 — Docs: the `-All` warning in `MEMORY.md` and `README.md` named only
  `SmartSB124.u` and `PersistentMute.u` as the collateral packages. `DynamicBotBalancer`
  (`EditPackages` line 477, source dated 2026-09-03) is a third, added after the
  2026-08-21 verification run. Corrected both, noted that the set grows as projects are
  added, and recorded that `Nexgen112N` / `IACEv14` are source-less dependency entries
  (needed for compiling against Nexgen/ACE — do not remove them). No behaviour change:
  `build.ps1` still runs plain `ucc make`.
- 2026-10-31 — `MEMORY.md`: corrected the RULED-OUT THEORIES note that claimed `UT99
  SmartSB`'s `build.ps1` still carried `-All` — it runs plain `ucc make` too, with the same
  NOTE in its step 3. No build-script change was needed anywhere. Also cleared the stray
  untracked `MatchLogger.u` / `MatchLogger_built.u` copies from the project root (the live
  VPS copy and the build output remain in their own locations).
- 2026-08-21 — `build.ps1`: dropped the `-All` flag from `ucc make` (branch
  `fix/build-drop-all-flag`). First real run of the script verified: `Success - 0 error(s),
  0 warnings`, mirror repopulated from `Source/`, `MatchLogger.u` rebuilt, and no other
  package touched. Note: a rebuilt `.u` will not md5-match the previous one even from
  identical source — `ucc` output is not byte-reproducible.
- 2026-08-21 — Set up as a git repo (`vtak007/UT99-MatchLogger`, public). Source moved from
  `C:\UnrealTournament\MatchLogger\Classes` to `Source/`; `Build_MatchLogger.bat` replaced by
  the guarded `build.ps1` (mirror re-sync + commit-before-deploy check, SmartSB pattern);
  added `README.md`, `CLAUDE.md`, `.gitignore`; superseded rev11/rev12/rev13 snapshots, zips
  and summary .txt files dropped from tracking (git is the history now).
- 2026-08-15 — Hardening (MatchLogger Rev 13 / MLFileWriter Rev 6+): (a) capture mid-game
  map changes that bypass HandleEndGame (mapvote / admin switch) via a `Level.NextURL`
  watchdog on the repeating timer + a `Destroyed()` fallback; (b) `ExportHTML`/`ExportCSV`
  now return real success, `LogMatchResults` logs an ERROR line instead of always claiming
  success; (c) `OpenFile` hard-guards against temp==final and empty names; (d) `FileFlush()`
  before `CloseLog()`. NOTE: script still cannot directly detect a native `OpenLog()`
  failure — the engine surfaces a finalize failure as a `Warning: Error moving file` line.
  Rebuilt and deployed 2026-08-15.
- 2026-08-15 — VERIFIED FIXED. Rev 6 deployed; a bot test match at natural end-of-game
  produced both `.html` and `.csv` in `Logs/MatchResults/` with no `Error moving file`
  warning. Restored temp-file design (MLFileWriter **Rev 6** = Rev 4 logic:
  `StatLogFile = <name>.tmp`, `StatLogFinal = <name>`). Root cause was the move-to-self
  from the same-name scheme (`Error moving file 'X' to 'X'` in server.20260815_0240.log).
- 2026-08-14 — Mistakenly reverted MLFileWriter to same-name scheme (Rev 5); broke logging
  (move-to-self). Root-caused and reverted the revert.
- 2026-08-14 — Folder/permissions troubleshooting: duplicated `Logs/NSC` to give
  `Logs/MatchResults` the correct ownership; ruled out permissions as the active cause.
