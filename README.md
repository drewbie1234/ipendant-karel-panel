# ipendant-karel-panel

A small, generic framework for a custom operator screen on a FANUC R-30iA teach pendant (iPendant):
a web page shown in the pendant browser, a KAREL back end that does the work, and a short TP program
that the operator starts with SHIFT + FWD.

The example actions are **read only**: show the current position, read one register, read one digital
input or output, and write a marker line to the panel's own log (with a confirm step). There is no
motion, no output setting and no frame changes anywhere in this repository. Anyone who adds those does
so deliberately, in their own code, under their own risk assessment.

## Who it is for

Integrators and maintenance engineers who want a simple custom pendant screen on an R-30iA (and
probably later controllers, to be checked) without a PLC panel or an add-on HMI product, and who are
comfortable with KAREL and TP.

## Tested on

The patterns in this framework were developed and tested in ROBOGUIDE against R-30iA HandlingTool
V7.70 only. **This cleaned-up version has not yet been loaded into ROBOGUIDE or onto a controller**:
it has been checked offline only (see "Checks" below). Everything marked "to be checked in ROBOGUIDE"
in the source and the docs is exactly that.

## Safety

- No warranty of any kind (see LICENSE once a licence is chosen).
- You are responsible for your own risk assessment, and for any change you make.
- Never run untested code on a live cell. Load it into ROBOGUIDE first, then a robot in a safe state.
- A confirm step on a web page is not a safety function. Safety comes from the robot's own safety
  systems, the deadman and the mode selector, never from this panel.
- The panel runs under SHIFT + FWD in T1 / T2, so the deadman stays in charge of the launcher.

## How it works

```
 page (PNL.STM)           web server            KAREL                     TP
 --------------           ----------            -----                     --
 button press  --GET-->  /KAREL/PNL_REQ?req=N  PNL_REQ: checks N, writes R[140] if it is 0
                                                                      PNL_UI loop sees R[140] <> 0
                                                PNL_ACT('REQ') <--CALL--  and calls PNL_ACT
                                                reads R[140], does the action, sets R[142] (result),
                                                adds 1 to R[143] (sequence), logs one CSV line
                                                                      PNL_UI clears R[140]
 every 500 ms  --GET-->  /KAREL/PNL_STAT       PNL_STAT: KEY=value lines (read only)
 status line  <-------  RD:RESPONSE.HTM

 PNL_WDG (background task, started by PNL_ACT('START') with RUN_TASK):
   heartbeat R[144]; when PNL_UI is gone it tidies up (R[140] = 0, R[141] = 99) and ends.
```

Registers used by the example (change them to a free block on your controller, in every KAREL program
and in PNL_UI.ls; the checker's shared-constants check finds any you miss):

| Register | Name | Meaning |
|---|---|---|
| R[140] | R_REQ | request code from the page; 0 = free |
| R[141] | R_SCR | panel state: 0 starting, 1 running, 99 closed |
| R[142] | R_RES | result of the last command (0 done, else a code) |
| R[143] | R_SEQ | requests handled (the page waits for it to change) |
| R[144] | R_HB  | watchdog heartbeat |

Request code: `action * 100000 + argument`. Actions: 1 position, 2 register, 3 DI, 4 DO, 5 log marker
(needs a confirm), 7 close, 8 arm a confirm, 9 cancel.

Result codes (KAREL `E_` constants, and the page's `RT` table): 0 done, 11 not a known request, 12
number out of range, 13 not confirmed, 14 could not read, 15 watchdog did not start, 16 mismatched files.

## Quick start (ROBOGUIDE first)

1. Pick five free registers and change R_REQ ... R_HB in each `.kl` file and in `tp/PNL_UI.ls`.
2. Translate the four programs `PNL_ACT`, `PNL_STAT`, `PNL_REQ`, `PNL_WDG`. In ROBOGUIDE Build All,
   **untick the include files** `PNL_TSK.kl`, `PNL_UTL.kl` and `PNL_LOG.kl`: they are not programs.
   `kliotyps` is FANUC-shipped and is not included here.
3. Load `PNL_ACT.PC`, `PNL_STAT.PC`, `PNL_REQ.PC`, `PNL_WDG.PC`, then `PNL_UI.ls` (or its .TP), then
   copy `web/PNL.STM` to `FR:`.
4. In T1: select `PNL_UI`, hold SHIFT and press FWD. Keep SHIFT held.
5. Open the page in the pendant browser (`FR:PNL.STM`, or add it as a browser favourite).
6. Read a register, an input, the position; write a log marker; Close.

See `docs/LOAD_AND_BUILD.md` for the load order and the gotchas, and `docs/CHECKLIST.md` for what to
check in ROBOGUIDE.

## Structure

```
karel/PNL_ACT.kl    actions: the button -> KAREL dispatch, confirm step, VERSION and START
karel/PNL_STAT.kl   status for the page (web handler, read only)
karel/PNL_REQ.kl    request writer (web handler): checks the code, writes R_REQ only when free
karel/PNL_WDG.kl    background watchdog: heartbeat, tidies up when PNL_UI is gone
karel/PNL_TSK.kl    %INCLUDE: the one task-status rule (fail closed, never waits for ever)
karel/PNL_UTL.kl    %INCLUDE: text and register helpers
karel/PNL_LOG.kl    %INCLUDE: one CSV log line
tp/PNL_UI.ls        TP launcher (run with SHIFT + FWD)
web/PNL.STM         the page (ES3 JavaScript, 640 x 360)
docs/               architecture notes, page rules, load and build, adding an action, lessons
```

## Checks

The companion project **karel-checker** runs this repository offline: the real KAREL routines under a
small interpreter, the TP launcher loop, simulated button presses end to end through the page's own
JavaScript, writer / checker consistency, the screen fit in headless Chrome, and planted faults that
prove the checks catch what they should. It does not replace ROBOGUIDE.

## Limits

- R-30iA HandlingTool V7.70 in ROBOGUIDE is the only target the patterns were tried on.
- Several controller details are marked "to be checked in ROBOGUIDE": the web response file name, how
  URL parameters reach a KAREL program, the "no such task" status code, and the TP MESSAGE length.
- The page is drawn for a 640 x 360 screen with ES3-level JavaScript. Fonts and layout on the real
  pendant differ from a desktop browser; leave a margin.
- No security: anyone who can reach the controller's web server can send requests. Keep the robot
  network closed.

## Trademarks

FANUC, ROBOGUIDE, iPendant and KAREL are trademarks of FANUC. This project is not affiliated with or
endorsed by FANUC. No FANUC software, manuals or include files are part of it.
