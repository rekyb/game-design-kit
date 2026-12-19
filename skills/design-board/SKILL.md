---
name: design-board
description: "Switch the live design board on or off, or say where it is. The board is a local page that shows sketches, open options and status while we work."
argument-hint: "[on | off, or empty to see where the board is]"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Design board

Argument (may be empty): $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`. Its Board section holds the update rules; follow it, don't restate it.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. Reply in the user's language. The page's own headings stay English.

The board lives in `.design-board/` at the project root: `board.html` (copied from the kit) and `board-data.js` (written by Claude). Give paths as full absolute paths, so the user can open `board.html` by double-clicking or pasting it into a browser. No server, no install.

## 2. Empty argument

Say whether the board is on (`board: on` in the config; a missing key means off) and give the full path of `.design-board/board.html`. If it is on but the file is missing, say the next board update will create it. Write nothing.

## 3. `on`

Typing `design-board on` is the user's yes for every change in this step except the `.gitignore` line and the allow rule, which each need their own yes: no second approval turn for the rest.

If the config already has `board: on`, skip the config and change-log lines: do steps 2–6 (refresh the board files, give the path, and make the `.gitignore` and allow-rule offers if still due).

1. In the config, set `board: on` (add the key after `platforms:` if it is missing, or after `strictness:` if there is no `platforms:` line) and add a change-log line with today's date: `YYYY-MM-DD: Board switched on.` Change nothing else in the config. In the reply, show the config line you changed and the log line.
2. If `.design-board/board.html` is missing, or its version marker (`<!-- design-board vN -->`) is older than the kit's, copy `${CLAUDE_PLUGIN_ROOT}/skills/design-board/board.html` there unchanged: Read that exact path (also for the version marker; no Glob or Grep on the kit folder) and Write the identical text (no shell `cp`; only Write/Edit on `.design-board/` is pre-approved).
3. Write `.design-board/board-data.js` with the current state (section 5).
4. Give the full path of `board.html` to open. Say it redraws by itself every few seconds while it is open.
5. **One-time `.gitignore` offer.** Only the first time: skip it if the project's `.gitignore` already lists `.design-board/`, or the change log has a "Board .gitignore declined" line. Otherwise offer to add this line to `.gitignore`:

   ```
   .design-board/
   ```

   Write it only after a yes. If declined, add the change-log line `YYYY-MM-DD: Board .gitignore declined.` so it is never offered again.

6. **One-time allow-rule offer.** The skills' own `Edit(.design-board/**)` permission holds only while a kit command runs, so board writes in later turns of the conversation may prompt. Make a one-time offer to add an allow rule for `.design-board/` to the project's `.claude/settings.local.json`: show the exact entry `{ "permissions": { "allow": ["Edit(.design-board/**)"] } }` (merged into any existing file) and write it only after a separate yes; if declined, add the change-log line "Board allow rule declined" and do not offer again. Skip it if that file already has the rule or the change log has that line.

If a board write is denied or fails, say so once in one line and carry on: the config change still stands, and the board can be written later (the method's Board section). Board files are the only files the standing yes covers.

## 4. `off`

Typing `design-board off` is the user's yes for these changes.

1. Set `board: off` in the config and add the change-log line `YYYY-MM-DD: Board switched off.` Show both lines in the reply.
2. Leave `.design-board/` in place. Say the folder can be deleted by hand, or kept for next time.
3. From now on, never touch the board files (method, Board section).

If the argument is anything else, say the command takes `on`, `off` or nothing, and stop.

## 5. The data file

`board-data.js` sets one global, `window.BOARD`, with exactly these keys:

```js
window.BOARD = {
  "updated": "2026-12-19T10:42:00",
  "game": "<game from the config>",
  "now": { "command": "design-board", "step": "Board on", "text": "<one line on what is happening>" },
  "sketch": { "title": "...", "svg": "<svg ...>...</svg>", "caption": "..." },
  "decide": [
    { "question": "...", "status": "Unresolved",
      "options": [ { "label": "...", "note": "...", "recommended": true, "svg": "<svg ...>" } ],
      "chosen": null }
  ],
  "stages": [ { "name": "1. Concept", "status": "Done", "note": "" } ],
  "decisions": { "pending": 0, "accepted": 0, "latest": [ "<rule> · <status>" ] },
  "log": [ { "date": "YYYY-MM-DD", "text": "..." } ]
}
```

- The value after `window.BOARD = ` is valid JSON: double quotes, no trailing commas, no comments.
- `stages` comes from the config's status table, `decisions` from `<design_dir>decisions.md` (Pending and Accepted counts, latest 3 rows), `log` from the config's change log (latest 10, newest first). Read them from the files; never invent them. A missing file gives zeros or an empty list.
- `sketch`, `decide` and option `svg` are optional: use `null` or `[]` when nothing is open. When switching on, there is usually nothing to decide yet.
- Each SVG starts with `<svg xmlns="http://www.w3.org/2000/svg" viewBox="...">`, stays under about 4 KB and follows the method's sketch rules. The page shows SVGs as images, so scripts in them never run.
- Text is in the user's language.

## 6. Reply

Keep it short: the config line changed (for `on`/`off`), the board path, the `.gitignore` and allow-rule offers if due, and one line on what the board will show next. Nothing else.
