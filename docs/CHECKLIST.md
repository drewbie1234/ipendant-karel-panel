# To be checked in ROBOGUIDE

Before anyone relies on this framework:

- [ ] All four programs translate with the include files unticked; `kliotyps` is found by name.
- [ ] `PNL_UI` starts with SHIFT + FWD, `R[142]` 0, the watchdog task runs, the heartbeat counts.
- [ ] The page loads from `FR:PNL.STM`, polls `/KAREL/PNL_STAT` and shows "Ready".
- [ ] The web server returns the file the handler writes (`RD:RESPONSE.HTM` assumed).
- [ ] `/KAREL/PNL_REQ?req=200001` sets the `req` variable and writes R[140] (URL parameter copy).
- [ ] Register, DI, DO and position reads match the pendant's own screens.
- [ ] Log marker: the confirm appears; Confirm writes one line in `FR:PNL_LOG.CSV`; Cancel does not.
- [ ] Letting go of SHIFT: the page says paused and sends nothing.
- [ ] FCTN > ABORT of `PNL_UI`: the watchdog ends within about a second; the page says closed.
- [ ] Load `PNL_WDG` but abort the launcher before it ever runs `PNL_UI`'s loop: nothing waits for ever.
- [ ] The "no such task" status (`ST_NOTSK`, 7073 assumed) and what a loaded, never-run program
      answers (the rule does not depend on it, but note it).
- [ ] TP `MESSAGE[]` length limit (24 assumed).
- [ ] Every screen on the real pendant: nothing cut, nothing scrolls.
- [ ] Mixed builds: change `BUILD_NO` in one program only; the start-up refuses with 16.
