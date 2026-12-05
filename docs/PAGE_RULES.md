# Page rules (iPendant, R-30iA)

- **Screen**: the page is drawn for 640 x 360. Top bar 0-30, title 32-54, body 56-279 (620 wide),
  status line 280-304, button bar 306-360. Every screen must fit inside its region with no scrolling.
- **JavaScript is ES3 level**: no `let` / `const`, no arrow functions, no template strings, no
  `Array.indexOf`, `forEach`, `map`, `JSON`, `addEventListener`, `querySelector`, `classList`,
  `textContent`, `Date.now`, trailing commas, or reserved words as property names. String `indexOf`
  is fine on a value that is certainly a string: write `('' + x).indexOf(...)`.
- **No inline-block**: lay things out side by side with tables. The screen-fit check sets every
  inline-block to block before it measures.
- **Tables do not inherit text colour or font** in the page's quirks mode: set them on `td`.
- **One writer**: the page writes only through `/KAREL/PNL_REQ`. It never writes registers or
  variables directly.
- **Never send while busy**: the page sends only when it is connected, nothing is pending, the
  request register reads 0, `PNL_UI` is running and the panel is not closed.
- **Fail visibly**: no answer, mismatched files, `PNL_UI` paused or gone, a stopped heartbeat, a
  timed-out request: each has its own status line text. The most important wins.
- **Keep logic in plain functions** (`enc`, `parseStat`, `msgLine`, `resText`, `builds`) that need no
  DOM, so they can be tested outside a browser.
- **Demo mode**: `PNL.STM?demo=1&scr=...&st=KEY:value;...` draws a screen from given values and sends
  nothing. The screen-fit check uses it for every screen with the longest texts.
- **One table per meaning**: `CMD` (actions and which need a confirm) must agree with `needs_arm` in
  `PNL_ACT`; `RT` (result texts) must have exactly the `E_` codes of the KAREL programs.
