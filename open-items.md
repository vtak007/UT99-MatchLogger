# UT99 MatchLogger — Open Items

## Status

| #   | Item                                              | Status                                          |
| --- | ------------------------------------------------- | ----------------------------------------------- |
| 1   | UTF-8 + Starship theme build live test            | Open — waiting on a completed player match      |
| 2   | Optional follow-up fixes (duration, Telefrag, CSV BOM) | Waiting on your choice                     |
| 3   | Update docs after test passes                     | Waiting on test (1) and your approval           |
| 4   | Native `OpenLog()` failure undetectable           | Accepted                                        |
| 5–6 | Merge both branches, push                         | Waiting on test (1) and your go-ahead           |
| 7   | Delete merged feature branches                    | Waiting on 5                                    |

## VERIFY

1. Theme build `MatchLogger.u` (49,739 bytes, md5 `7e9cac749602711b61b1e0ab6cba16b1`, from `8da70d0`) went live with the server restart at 2026-12-04 23:06:32; no match had finished on it by then. Matches before that came from the earlier Rev 7 build (UTF-8 confirmed, old theme). On the first completed match after the restart, open the new `.html`: it must render in the Starship theme. Check `server.log` for `MatchLogger: ERROR`, `write INCOMPLETE`, `Error moving file`.

## WATCH

None.

## DECIDE

2. Optional fixes, not yet made: (a) duration shows `16m 50.000000s` (UnrealScript `%` is float-only; confirmed in output); (b) `"Gibbed"` mapped twice in `InitWeaponNames` (Telefrag likely reported as Flak Cannon Alt; confirm damage type names first); (c) CSV as `FILE_ENCODING_UTF8_BOM` only if Excel garbles accents. If approved, build on a new branch but deploy only after test (1) passes.
3. "Update docs": README, CLAUDE.md (Key Files: `tools/`), MEMORY.md (Rev 7 root cause, ucc v436 prompt, theme), Workspace Map.

## BLOCKED

None.

## ACCEPTED

4. UnrealScript cannot detect a native `OpenLog()` failure; it surfaces only as an engine `Warning: Error moving file` line in server.log.

## Git Actions Outstanding

5. Merge `fix/utf8-output` (`9a170cd`) into `main`, then `feature/scifi-theme` (stacked on it).
6. Push `main` to `origin`.
7. Delete branches `fix/utf8-output` and `feature/scifi-theme` after merge.
