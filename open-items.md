# UT99 MatchLogger — Open Items

## Status

| #   | Item                                              | Status                                          |
| --- | ------------------------------------------------- | ----------------------------------------------- |
| 1   | Native `OpenLog()` failure undetectable           | Accepted                                        |
| 2   | Duplicate `"Gibbed"` mapping (Telefrag)           | Accepted                                        |

## VERIFY

None.

## WATCH

None.

## DECIDE

None.

## BLOCKED

None.

## ACCEPTED

1. UnrealScript cannot detect a native `OpenLog()` failure; it surfaces only as an engine `Warning: Error moving file` line in server.log.
2. `"Gibbed"` is mapped twice in `InitWeaponNames` (Flak Cannon Alt and Telefrag; the first wins). No action: Telefrag is not used on the server.

## Git Actions Outstanding

None.
