# ipendant-karel-panel

A small, generic framework for a custom operator screen on a FANUC R-30iA teach pendant (iPendant): a web page in the pendant browser, a KAREL back end that does the work, and a short TP program the operator starts with SHIFT + FWD.

<p align="center">
  <img src="docs/img/home.png" alt="Main panel in demo mode: four tiles (Position, Register, I/O, Log marker), status line Ready, RUNNING chip" width="720">
</p>

The example actions are **read only**: show the current position, read one register, read one digital input or output, and write a marker line to the panel's own log (with a confirm step). There is no motion, no output setting and no frame changes anywhere in this repository. Anyone who adds those does so deliberately, in their own code, under their own risk assessment.

<p align="center">
  <img src="docs/img/position.png" alt="Position screen with made-up example values" width="360">
  <img src="docs/img/register.png" alt="Register screen showing example R[5] = 12.50" width="360">
</p>
<p align="center">
  <img src="docs/img/confirm.png" alt="Confirm step: write a marker line in the panel log?" width="360">
  <img src="docs/img/refused.png" alt="Status line in red: Not confirmed, press the button again" width="360">
</p>

Screenshots are from the page in **demo mode** at the pendant size (640 × 360, captured at 2×). The numbers are made-up examples, not from a real robot. The paused status line is in [`docs/img/paused.png`](docs/img/paused.png).

## Why it exists

Integrators and maintenance engineers often want a simple custom pendant screen without a PLC panel or an add-on HMI product. This repository is a cleaned-up, generic starting point: the page layout and styling rules, button-to-KAREL dispatch, the status line, a SHIFT + FWD launcher with a background watchdog, a fail-closed task-status helper, a confirm pattern, and CSV logging.

It is for people who are comfortable with KAREL and TP, and who will prove their own changes in ROBOGUIDE before they go near a live cell.

The companion project **[karel-checker](https://github.com/drewbie1234/karel-checker)** runs this repository offline: it executes the real KAREL routines, simulates button presses, checks that writers and checkers agree, checks that every screen fits, and plants faults to prove the tests catch what they should. It does not replace ROBOGUIDE.

## Features

- **Read-only example actions** — position, register, digital input or output, and a log marker.
- **One writer** — the page sends only through `/KAREL/PNL_REQ`. It never writes registers itself.
- **Status line that fails visibly** — Ready, paused, gone, no link, mismatched files, refused requests. The most important message wins.
- **Confirm step** — actions that change anything (in the example, only the log marker) must be armed and confirmed, and the arm lasts for one request only.
- **Watchdog** — a background task heartbeats and tidies up when the launcher is gone. A task counts as alive only when it is running or paused (the "never-run" lesson). The watchdog is not made unabortable.
- **One build number** — the same integer in every KAREL program, the TP launcher and the page, so a half-loaded update is found at once.

## Quick start (ROBOGUIDE first)

1. Pick five free registers and change `R_REQ` … `R_HB` in each `.kl` file and in `tp/PNL_UI.ls`.
2. Translate the four programs `PNL_ACT`, `PNL_STAT`, `PNL_REQ`, `PNL_WDG`. In ROBOGUIDE Build All, **untick the include files** `PNL_TSK.kl`, `PNL_UTL.kl` and `PNL_LOG.kl`: they are not programs. `kliotyps` is FANUC-shipped and is not included here.
3. Load the four `.PC` files, then `PNL_UI.ls` (or its `.TP`), then copy `web/PNL.STM` to `FR:`.
4. In T1: select `PNL_UI`, hold SHIFT and press FWD. Keep SHIFT held.
5. Open the page in the pendant browser (`FR:PNL.STM`, or add it as a browser favourite).
6. Read a register, an input, the position; write a log marker; Close.

See [`docs/LOAD_AND_BUILD.md`](docs/LOAD_AND_BUILD.md) for the load order and the gotchas, and [`docs/CHECKLIST.md`](docs/CHECKLIST.md) for what to check in ROBOGUIDE.

To look at the page on a desktop (no controller, nothing is sent), copy `web/PNL.STM` to a temporary `.html` file — a desktop browser shows `.STM` as text — and open it with `?demo=1`. The [karel-checker](https://github.com/drewbie1234/karel-checker) fit command does the same thing and measures every screen.

## How it works

```mermaid
sequenceDiagram
    participant Page as Page (PNL.STM)
    participant Req as PNL_REQ
    participant UI as PNL_UI
    participant Act as PNL_ACT
    participant Stat as PNL_STAT

    Page->>Req: GET /KAREL/PNL_REQ?req=N
    Note over Req: Check N; write R[140] only if it is free
    UI->>Act: CALL PNL_ACT('REQ') when R[140] is not 0
    Note over Act: Do the action, set the result, log one CSV line
    UI->>UI: Clear R[140]
    loop every 500 ms
        Page->>Stat: GET /KAREL/PNL_STAT
        Stat-->>Page: KEY=value (read only)
    end
```

`PNL_WDG` is a background task, started by `PNL_ACT('START')` with `RUN_TASK`. It writes a heartbeat to `R[144]`. When `PNL_UI` is gone it tidies up (`R[140] = 0`, `R[141] = 99`) and ends.

Registers used by the example (change them to a free block on your controller, in every KAREL program and in `PNL_UI.ls`; the checker's shared-constants check finds any you miss):

| Register | Name | Meaning |
|---|---|---|
| R[140] | R_REQ | request code from the page; 0 = free |
| R[141] | R_SCR | panel state: 0 starting, 1 running, 99 closed |
| R[142] | R_RES | result of the last command (0 done, else a code) |
| R[143] | R_SEQ | requests handled (the page waits for it to change) |
| R[144] | R_HB  | watchdog heartbeat |

Request code: `action * 100000 + argument`. Actions: 1 position, 2 register, 3 DI, 4 DO, 5 log marker (needs a confirm), 7 close, 8 arm a confirm, 9 cancel.

Result codes (KAREL `E_` constants, and the page's `RT` table): 0 done, 11 not a known request, 12 number out of range, 13 not confirmed, 14 could not read, 15 watchdog did not start, 16 mismatched files.

A confirm on the web page is **not a safety function**. Safety comes from the robot's own safety systems, the deadman and the mode selector.

## Structure

```
karel/PNL_ACT.kl    actions: button-to-KAREL dispatch, confirm step, VERSION and START
karel/PNL_STAT.kl   status for the page (web handler, read only)
karel/PNL_REQ.kl    request writer (web handler): checks the code, writes R_REQ only when free
karel/PNL_WDG.kl    background watchdog: heartbeat, tidies up when PNL_UI is gone
karel/PNL_TSK.kl    %INCLUDE: the one task-status rule (fail closed, never waits for ever)
karel/PNL_UTL.kl    %INCLUDE: text and register helpers
karel/PNL_LOG.kl    %INCLUDE: one CSV log line
tp/PNL_UI.ls        TP launcher (run with SHIFT + FWD)
web/PNL.STM         the page (ES3 JavaScript, 640 × 360)
docs/               load and build, page rules, adding an action, lessons, checklist
docs/img/           screenshots (demo mode)
```

## Tested on

The patterns in this framework were developed and tested in ROBOGUIDE against R-30iA HandlingTool V7.70 only. **These exact files have not yet been loaded into ROBOGUIDE or onto a controller**: they have been checked offline only, with [karel-checker](https://github.com/drewbie1234/karel-checker). Everything marked "to be checked in ROBOGUIDE" in the source and the docs is exactly that. See [`docs/CHECKLIST.md`](docs/CHECKLIST.md).

## Limits

- R-30iA HandlingTool V7.70 in ROBOGUIDE is the only target the patterns were tried on.
- Several controller details are marked "to be checked in ROBOGUIDE": the web response file name, how URL parameters reach a KAREL program, the "no such task" status code, and the TP MESSAGE length.
- The page is drawn for a 640 × 360 screen with ES3-level JavaScript. Fonts and layout on the real pendant differ from a desktop browser; leave a margin.
- No security: anyone who can reach the controller's web server can send requests. Keep the robot network closed.

## Safety

- No warranty of any kind (see LICENSE once a licence is chosen).
- You are responsible for your own risk assessment, and for any change you make.
- Never run untested code on a live cell. Load it into ROBOGUIDE first, then a robot in a safe state.
- A confirm step on a web page is not a safety function. Safety comes from the robot's own safety systems, the deadman and the mode selector, never from this panel.
- The panel runs under SHIFT + FWD in T1 / T2, so the deadman stays in charge of the launcher.

## Licence

The licence is **to be confirmed**. Until one is chosen and `LICENSE` is replaced, no permission is granted to use, copy, modify or distribute this work, other than to read it.

## Trademarks

FANUC, ROBOGUIDE, iPendant and KAREL are trademarks of FANUC. This project is not affiliated with or endorsed by FANUC. No FANUC software, manuals or include files are part of it.
