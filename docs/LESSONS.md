# Lessons behind the patterns

These come from building a much larger panel of this kind and are why the framework looks as it does.

- **A watchdog must decide "gone" from "not running or paused", never from "aborted".** A program that
  is loaded but has never run answers with some other status. A watchdog that waited for "aborted" or
  "no such task" waited for ever, and because it could not be aborted either, only a cold start ended
  it. `PNL_TSK` has one rule for every caller: alive only when read as running or paused; a status that
  cannot be read counts as alive for at most `TS_MAXU` passes, then as gone. So the exact code a
  never-run program gives does not need to be known.
- **Do not make a background task unabortable** unless it can always decide to end by itself.
- **Run the writer and the checker together.** A value written by one routine and checked by another
  once went wrong because the tests used a stand-in for one side. The checker's consistency tests run
  both real sides on the same values (page encoder, request checker, action decoder; token writer and
  token checker; page confirm table and `needs_arm`).
- **KAREL variables start uninitialised**, and reading one stops the program. Give every program
  variable a value before anything reads it (`init_vars`), including a web handler's URL parameter.
- **A STRING too short for its value is cut without an error.** Size strings for the longest value.
- **Long source lines break the translator** in confusing ways. Keep lines under 200 characters.
- **Include files must be unticked in Build All.**
- **KAREL ignores case**: `ac_txt` and `AC_TXT` are the same name. The semantic check finds clashes.
- **A failed read must never look like a value.** Every read answers a status; the page shows "not
  read", not 0.
- **The page must never send while the launcher is paused**, or requests queue up and run later when
  nobody expects them.
- **A log write that fails must not stop the panel.**
