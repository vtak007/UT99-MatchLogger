# UT99 MatchLogger — Open Items

## Status

| #   | Item                                              | Status                                          |
| --- | ------------------------------------------------- | ----------------------------------------------- |
| 1   | CSV as UTF-8 with BOM                             | Waiting on your choice                          |
| 2   | Native `OpenLog()` failure undetectable           | Accepted                                        |
| 3   | Duplicate `"Gibbed"` mapping (Telefrag)           | Accepted                                        |
| 4–5 | Merge three branches, push                        | Waiting on your go-ahead                        |
| 6   | Delete merged feature branches                    | Waiting on 4                                    |

## VERIFY

None.

## WATCH

None.

## DECIDE

1. Write CSV as `FILE_ENCODING_UTF8_BOM` only if Excel garbles accented names; recent CSVs are plain ASCII.

## BLOCKED

None.

## ACCEPTED

2. UnrealScript cannot detect a native `OpenLog()` failure; it surfaces only as an engine `Warning: Error moving file` line in server.log.
3. `"Gibbed"` is mapped twice in `InitWeaponNames` (Flak Cannon Alt and Telefrag; the first wins). No action: Telefrag is not used on the server.

## Git Actions Outstanding

4. Merge into `main` in order: `fix/utf8-output`, `feature/scifi-theme`, `fix/duration-format`; each is stacked on the previous.
5. Push `main` to `origin`.
6. Delete branches `fix/utf8-output`, `feature/scifi-theme` and `fix/duration-format` after merge.
