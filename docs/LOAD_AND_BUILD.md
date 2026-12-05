# Load and build

## Translate

- Translate only the programs: `PNL_ACT`, `PNL_STAT`, `PNL_REQ`, `PNL_WDG`.
- `PNL_TSK.kl`, `PNL_UTL.kl` and `PNL_LOG.kl` are `%INCLUDE` files. They have no `PROGRAM` line and are
  translated as part of each program that includes them. **In ROBOGUIDE Build All, untick them**, or
  the build stops on them.
- `kliotyps` is a FANUC-shipped include file (task status and I/O type names). It is not part of this
  repository. If the translator does not find it by name, use the form your KAREL documentation gives.
- Keep every KAREL line under 200 characters (the translator was seen to read only about 254), ASCII
  only, CRLF line ends. The checker's strict check enforces this.

## Load order

1. The KAREL programs: `PNL_ACT`, `PNL_STAT`, `PNL_REQ`, `PNL_WDG` (any order among themselves; none
   calls another's routines, they meet only through registers, `GET_VAR` and `RUN_TASK`).
2. The TP launcher `PNL_UI`. It calls `PNL_ACT`, so load that first.
3. The page `PNL.STM` to `FR:`.

When you change a program's variables, the old `.VR` may no longer match. Delete that program (and its
variables) before loading the new `.PC`, then load. Do this only for the programs that changed.

## One build number

`BUILD_NO` is the same integer in every KAREL program, in the `CALL PNL_ACT('VERSION',n)` line of
`PNL_UI`, and as `PB` in the page. A mismatch stops the start-up (result 16) or shows "Mismatched files"
on the page, so a half-loaded update is found at once. Change all of them together.

## Starting

T1 or T2: select `PNL_UI`, hold SHIFT, press FWD, keep SHIFT held. Letting go pauses `PNL_UI`; the page
says so and sends nothing until it runs again. Abort `PNL_UI` (FCTN > ABORT) to end; the watchdog sees
it has gone, tidies up and ends by itself within about a second.
