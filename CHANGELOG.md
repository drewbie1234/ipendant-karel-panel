# Changelog

## 0.1.1, 2026-12-05

- README rewritten for GitHub, with screenshots of the page in demo mode (made-up example values).

## 0.1.0 (build 1), 2026-12-05

First public-ready version, cleaned and generalised from a larger, site-specific pendant panel.

- KAREL: action dispatcher (`PNL_ACT`) with read-only example actions and a confirm step, status web
  handler (`PNL_STAT`), request web handler (`PNL_REQ`), background watchdog (`PNL_WDG`).
- Include files: the one task-status rule (`PNL_TSK`), text and register helpers (`PNL_UTL`), CSV log
  line (`PNL_LOG`).
- TP launcher `PNL_UI` (SHIFT + FWD), page `PNL.STM` (ES3, 640 x 360).
- Docs: load and build, page rules, adding an action, lessons, ROBOGUIDE checklist.
- Checked offline with karel-checker 0.1.0. Not yet loaded into ROBOGUIDE.
