# Adding an action

Example: "read one group input".

1. **Number**: pick an unused action number (6 is free in the example).
2. **PNL_REQ**: in `code_ok`, add the `CASE` with the exact argument range the page can send.
3. **PNL_ACT**: add a `CASE` in `do_req` that calls a new routine (`do_gin(n)`), returns an `E_` code
   and sets `ac_txt`. Read with a call that answers a status (`GET_PORT_VAL`), and return `E_READ` when
   it fails: never let a failed read look like a value.
4. **Confirm?** If the action changes anything, decide whether it needs a confirm. If it does, make
   `needs_arm` return TRUE for it, add it to `code_ok`'s `CASE (8)`, and set `arm: 1` in the page's
   `CMD`. The checker tests that both sides agree.
5. **Page**: add it to `CMD`, a button or tile that calls `press('NAME', arg)`, and a screen if needed.
   Keep the argument inside the range from step 2.
6. **Result codes**: any new `E_` code needs a text in the page's `RT`.
7. **Checks**: add the action to the checker's tests (a press test, the writer / checker range test,
   a fit case with its longest text) and a planted fault that the new tests must catch.
8. **Motion**: this framework has none. If you add motion, it belongs in a TP program called from
   `PNL_UI` under SHIFT + FWD, with its own risk assessment, speed limits and recovery that is never a
   dead end. Prove it in ROBOGUIDE first.
