---
title: UT99 MatchLogger — Workspace Map
type: workspace-map
project: UT99 MatchLogger
path: D:\Dropbox\Computing1\BatchFiles_Scripts\Claude Projects\UT99\UT99 MatchLogger
repo: vtak007/UT99-MatchLogger (public)
tags: [workspace-map, ut99, matchlogger]
---

# 🗺️ UT99 MatchLogger — Workspace Map

> [!NOTE]
> **What this is** — a server-side UT99 mutator that tracks each match and, when the map ends,
> writes the scoreboard with per-weapon kills to an `.html` and a `.csv` file on the server.

Files: see the **Key Files** table in `CLAUDE.md`. Build/deploy rules: `CLAUDE.md`. Features,
install and config keys: `README.md`. Root causes and history: `MEMORY.md`.

> [!WARNING]
> The repo is **public**. `MatchLogger.ini`, `*.log` and `*.u` are git-ignored; keep server
> logs and configs out of commits.

## Layout

```
UT99 MatchLogger/
├── Source/            the three .uc classes (source of truth)
├── tools/             PowerShell helpers for already-written match .html files
├── build.ps1          guarded build (mirror → ucc make → copy back)
├── MatchLogger.int    package descriptor, deployed with the .u
├── MatchLogger_built.u  last build output (ignored)
└── *.md               README, CLAUDE, MEMORY, open-items, Development Log, this map
```

## Module map

| Class (file) | Role | Key symbols |
|---|---|---|
| `MatchLogger` (`Source/MatchLogger.uc`) | The mutator: tracks kills, detects map end, drives export | `PostBeginPlay`, `Timer`, `SafeInitialize`, `ScoreKill`, `PreventDeath`, `HandleEndGame`, `Destroyed`, `LogMatchResults` |
| | Filtering (bots/spectators/`LogMode`) | `ShouldTrackPRI`, `ShouldIncludeStats` |
| | Damage type → weapon name table | `InitWeaponNames`, `AddWeaponName`, `GetWeaponDisplayName` |
| | HTML output (inline CSS theme lives here) | `ExportHTML`, `WritePlayerHTMLRow`, `WriteWeaponStatsHTMLRow`, `EscapeHTML` |
| | CSV output | `ExportCSV`, `EscapeCSV` |
| | Helpers | `GenerateTimestamp`, `SortPlayersByScore`, `GetKDRatio`, `FormatFloat`, `ReplaceString` |
| `MLPlayerStats` (`Source/MLPlayerStats.uc`) | One per tracked player: score, deaths, ping, team, per-damage-type kills (`WeaponKills[24]`) | `AddDamageTypeKill`, `GetTotalKills`, `GetKillsForWeapon` |
| `MLFileWriter` (`Source/MLFileWriter.uc`) | `StatLogFile` subclass that writes one file: temp name → final name, UTF-8 | `OpenFile`, `WriteLine`, `WriteText`, `CloseFile` |

### Flow

```mermaid
flowchart LR
  K[Kill events] -->|ScoreKill / PreventDeath| S[MLPlayerStats]
  E1[HandleEndGame<br/>natural end] --> L[LogMatchResults]
  E2[Timer: Level.NextURL set<br/>mapvote / admin switch] --> L
  E3[Destroyed<br/>last resort] --> L
  S --> L
  L --> H[ExportHTML] --> W[MLFileWriter]
  L --> C[ExportCSV] --> W
  W -->|name.tmp → name| O[(Logs/MatchResults/)]
```

`bMatchLogged` makes the three triggers fire the export only once per map.

## Data stores & persistence

| Piece | Where | Note |
|---|---|---|
| Config | `MatchLogger.ini` in the server's `System\` (`[MatchLogger.MatchLogger]`) | Untracked; local copy mirrors the live server. Keys: see `README.md` |
| Match output | `LogPath` on the server (live: `../Logs/MatchResults/`) | `MapName_YYYY-MM-DD_HH-MM-SS.html` / `.csv`. Folder must pre-exist with game-process ownership (`MEMORY.md`) |
| File finalize | `MLFileWriter.OpenFile` sets `StatLogFile` (temp) and `StatLogFinal` (final) | The two names **must differ**, or the engine's move deletes its own source |
| Encoding | `MLFileWriter.OpenFile` sets `Encoding` before `OpenLog()` | 469-only property; triggers ucc's v436 prompt at build |

## External pieces (outside the repo)

| Piece | Location |
|---|---|
| Build mirror | `C:\UnrealTournament\MatchLogger\Classes` (wiped and re-copied by `build.ps1`; never edit) |
| Build output | `C:\UnrealTournament\System\MatchLogger.u` (the file to deploy) |
| Build ini | `C:\UnrealTournament\System\UnrealTournament.ini`: `EditPackages=MatchLogger` must be the last entry under `[Editor.EditorEngine]` |
| Game server | NFO managed host, FTP/WinSCP only. Needs `MatchLogger.u` + `.int` in `System\`, `MatchLogger` in `ServerPackages`, the `?mutator=` line, and Nexgen's "Mutators Used" list |
| Match archive | `D:\Dropbox\Gaming\UTLogs\MatchResults\HTML` and `\CSV`: files copied manually from the server |
| Server logs | `server.log` on the server; look for `MatchLogger:` lines and `Error moving file` |

## tools/

| Script | Use |
|---|---|
| `tools/restyle-html.ps1` | Replace the `<style>` block of existing `.html` files with `tools/starship.css`; writes copies to `-Dst` |
| `tools/starship.css` | Same CSS that `ExportHTML` writes; keep the two in sync |
| `tools/convert-html-utf8.ps1` | Copy pre-Rev 7 UTF-16LE `.html` files to UTF-8 |

## Git

`origin` = `github.com/vtak007/UT99-MatchLogger`. Feature branches off `main`; merge and push
only after the live test and docs update (global `CLAUDE.md`). History before 2026-08-21 lives
in `MatchLogger Development Log.md` and the `MEMORY.md` change log, not in git.

## Working notes

Build: `pwsh ./build.ps1` (refuses uncommitted `Source/`; `-DryRun` to preview). Close the UT
client first. Test: deploy, play a match, open the new `.html`, check `server.log`.

| I want to… | Go to |
|---|---|
| Change the page look | `ExportHTML` CSS lines, then mirror into `tools/starship.css` |
| Add or rename a weapon | `InitWeaponNames` |
| Change who appears in the table | `ShouldTrackPRI`, `ShouldIncludeStats`, `LogMode` |
| Change CSV columns | `ExportCSV` |
| Change when a match is logged | `HandleEndGame`, `Timer`, `Destroyed` |
| Fix a write failure | `MLFileWriter.OpenFile` / `CloseFile`, and `MEMORY.md` root causes |
