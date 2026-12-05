# UT99 MatchLogger — Open Items

## Status

| #   | Item                                              | Status                                          |
| --- | ------------------------------------------------- | ----------------------------------------------- |
| 1   | CSV as UTF-8 with BOM                             | Waiting on your choice                          |
| 2   | Native `OpenLog()` failure undetectable           | Accepted                                        |
| 3   | Duplicate `"Gibbed"` mapping (Telefrag)           | Accepted                                        |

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

None.
