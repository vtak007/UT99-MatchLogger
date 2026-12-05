# UT99 MatchLogger — Open Items

## Status

| #   | Item                                              | Status                                          |
| --- | ------------------------------------------------- | ----------------------------------------------- |
| 1   | UTF-8 + Starship theme build live test            | Open — waiting on a completed player match      |
| 2   | Rev 14 duration fix live check                    | Ready — waiting on (1), then deploy             |
| 3   | CSV as UTF-8 with BOM                             | Waiting on your choice                          |
| 4   | Update docs after tests pass                      | Waiting on tests (1–2) and your approval        |
| 5   | Native `OpenLog()` failure undetectable           | Accepted                                        |
| 6   | Duplicate `"Gibbed"` mapping (Telefrag)           | Accepted                                        |
| 7–8 | Merge three branches, push                        | Waiting on tests (1–2) and your go-ahead        |
| 9   | Delete merged feature branches                    | Waiting on 7                                    |

## VERIFY

1. Theme build `MatchLogger.u` (49,739 bytes, md5 `7e9cac749602711b61b1e0ab6cba16b1`, from `8da70d0`) went live with the server restart at 2026-12-04 23:06:32. On the first completed match after that, open the new `.html`: it must render in the Starship theme. Check `server.log` for `MatchLogger: ERROR`, `write INCOMPLETE`, `Error moving file`.
2. After (1) passes, deploy Rev 14 (`C:\UnrealTournament\System\MatchLogger.u`, md5 `740607f8894b6cb19bdc0b4b0732632c`, from `3e503be`) and restart. On the next match, the HTML Duration must read whole seconds (e.g. `16m 50s`).

## WATCH

None.

## DECIDE

3. Write CSV as `FILE_ENCODING_UTF8_BOM` only if Excel garbles accented names; recent CSVs are plain ASCII.
4. "Update docs": README, CLAUDE.md (Key Files: `tools/`), MEMORY.md (Rev 7 root cause, ucc v436 prompt, theme, Rev 14 `%` float-only), Workspace Map.

## BLOCKED

None.

## ACCEPTED

5. UnrealScript cannot detect a native `OpenLog()` failure; it surfaces only as an engine `Warning: Error moving file` line in server.log.
6. `"Gibbed"` is mapped twice in `InitWeaponNames` (Flak Cannon Alt and Telefrag; the first wins). No action: Telefrag is not used on the server.

## Git Actions Outstanding

7. Merge into `main` in order: `fix/utf8-output` (`9a170cd`), `feature/scifi-theme` (`285714d`), `fix/duration-format` (`3e503be`); each is stacked on the previous.
8. Push `main` to `origin`.
9. Delete branches `fix/utf8-output`, `feature/scifi-theme` and `fix/duration-format` after merge.
