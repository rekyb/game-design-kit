# Design board (0.3.0): design

Date: 2026-12-19. Branch: `feat/0.3.0`. Companion design: `2026-12-19-platforms-and-core-loop-design.md` (same release).

## Intent

Let the designer and Claude see the same idea while they work.

The designer found that text alone often hides what the AI means. So, on a real project, they hand-built a board: a local page that redraws every few seconds from a JSON file Claude kept up to date. It showed the current step, open decisions with options and a recommendation, a rough sketch of the game screen, the stage table, setup answers and a log. The sketches and the side-by-side options were the point. The status parts helped but came second.

This design makes that board part of the kit, for any game, switchable on and off during a session.

## Goals

- While the board is on, after each reply that changes what is being discussed, the board shows: what is happening now, a sketch of the idea being discussed, the open options side by side (with a small sketch each where the difference is visual), and the project's status.
- The designer chooses whether to use it: `design-init` asks, and a command switches it on or off at any time.
- It opens by double-clicking a file. No server, no install.
- Switching it on is the only approval needed for board updates.

## Non-goals

- Updating the board in build sessions where no kit command is running (the `CLAUDE.md` section does not change).
- Editing on the board. It is a view; decisions are still made in chat.
- Final art or polished mockups. Sketches are rough wireframes.
- Sharing the board online or publishing it anywhere.
- History of past sketches. The board shows the current state.

## Anti-goals (failure even if it works)

- **Board writes widen the write rule.** Switching it on approves writes to the board's data file only. Design docs, `main_doc`, the config and the log keep every approval rule.
- **Sketches invent the game.** A sketch shows only what has been said. Anything filled in is labelled as an assumption on the sketch. No invented numbers.
- **The board slows the session.** Updates are small and skipped when nothing on the board changed. A failed board write is mentioned once and never retried in a loop or allowed to block the design work.
- **The board runs code it was sent.** Sketches cannot execute script on the designer's machine.

## Constraints

- Same skill and reference limits as the companion design. The new command stays `disable-model-invocation: true`.
- Works when opened as a local file in a current desktop browser (Chrome, Edge, Firefox).
- Kit commands are `allowed-tools: Read`, so a board write may ask permission (see Risks).
- The board must not be picked up by a project's docs build or `new_page_rule`.

## Approaches considered

- **A. Claude writes a data file; a static page reloads it.** *Chosen.* The kit ships `board.html`. Claude rewrites `board-data.js` after a reply; the page reloads it every 3 seconds. Works from a double-clicked file.
- **B. A hook script builds the board from the design files.** Rejected: automatic and token-free, but it can only show what is already written. It cannot draw the idea under discussion, which is the board's reason to exist.
- **C. A local server, like the hand-built board.** Rejected: someone has to start and stop it every session, and it adds a moving part. A gives the same live view without it. (The hand-built board used `fetch`, which browsers block for local files; A avoids that.)

## Decided by the designer

1. The kit gets a visual board that can be switched on and off during a session.
2. `design-init` asks whether to use it.
3. Board content as sketched in the conversation: Now line; a Sketch of what is being discussed (screen mockup, loop diagram, timeline, resource flow); To decide with options side by side, each with a mini-sketch where useful; stages, decisions and a log.
4. Approach A.

## The design

### Files and location

- The board lives in `.design-board/` at the project root: `board.html` (copied from the kit) and `board-data.js` (written by Claude). This keeps it out of `design_dir`, so docs builds and `new_page_rule` never see it, and out of `.claude/`, where Claude Code may ask permission for every write.
- When switching it on the first time, offer once to add `.design-board/` to the project's `.gitignore` (show the line; write after a yes).

### Config

```yaml
board: off                 # on | off. on = kit commands keep .design-board/ up to date
```

### Data format

`board-data.js` sets one global:

```js
window.BOARD = {
  "updated": "2026-12-19T10:42:00",
  "game": "Lantern Keeper",
  "now": { "command": "design-loop", "step": "Session loop", "text": "Asking how a night ends." },
  "sketch": { "title": "Core loop", "svg": "<svg ...>...</svg>", "caption": "Assumed: 12 turns per night." },
  "decide": [
    { "question": "How does a night end?", "status": "Unresolved",
      "options": [
        { "label": "At dawn", "note": "Fixed 12 turns.", "recommended": true, "svg": "<svg ...>" },
        { "label": "When fog covers the map", "note": "Variable length." }
      ],
      "chosen": null }
  ],
  "stages": [ { "name": "1. Concept", "status": "Done", "note": "" } ],
  "decisions": { "pending": 2, "accepted": 1, "latest": [ "Lanterns burn 6 turns · Pending" ] },
  "log": [ { "date": "2026-12-19", "text": "Concept written." } ]
}
```

- `sketch`, `decide` and option `svg` are optional. Empty arrays and nulls render as "nothing open".
- `stages` comes from the config's status table, `decisions` from `<design_dir>decisions.md` counts and the latest 3 rows, `log` from the config's change log (latest 10). Claude reads these from the files; it never invents them.
- Text is in the user's language. The page's own headings are English.
- Each SVG stays under about 4 KB.

### The page (`skills/design-board/board.html`)

- Plain HTML, CSS and JavaScript in one file, no dependencies, no network.
- Every 3 seconds it adds a fresh `<script src="board-data.js?t=<now>">`, removes the old one, and redraws only if `window.BOARD` changed. No `fetch`.
- Layout as agreed: a Now bar on top; Sketch and To decide side by side (stacked on narrow windows); then Stages, Decisions and Log.
- **Safety:** every text field is escaped. SVGs are shown as images (`<img src="data:image/svg+xml,...">`), so any script inside them does not run. A board-data file that fails to parse leaves the last good board on screen with a small "waiting for update" note.
- Shows "Board is off" when `window.BOARD` is missing, and the time of the last update.
- Carries a version marker (for example `<!-- design-board v1 -->`) so an old copy in a project can be detected and replaced.
- Stays under about 8 KB, because Claude copies it by reading and rewriting it.

### Sketch rules (in the method)

- Draw what is being discussed when seeing it helps more than reading: a rough screen layout, the three loop rings, a first-session timeline, a resource flow (with `economy`), or the difference between two options.
- Wireframe style: grey boxes, plain labels, one accent colour for what is being discussed. Not art.
- Only what has been said. Anything filled in is labelled "Assumed" on the sketch. Unknown numbers show as `TBD`.
- No sketch is fine. Text-only topics leave the previous sketch or none.

### When the board updates

A new method section, **Board** (about 10 lines):

- If the config has `board: on`, then after a reply that changes the step, the options, the sketch or a status, rewrite `.design-board/board-data.js` in full. Skip the write when nothing on the board changed.
- This holds for every reply in the conversation once a kit command has run in it, including follow-up turns, not only the command's first reply. It overrides a command's "write no files" line for the board files only.
- `board: on` is the user's standing yes for the two board files, `board.html` and `board-data.js`. No before/after is shown for them. It never covers any other file.
- If `board.html` is missing, or its version marker is older than the kit's, copy it from `${CLAUDE_PLUGIN_ROOT}/skills/design-board/board.html` first.
- If a board write is denied or fails, say so once in one line, keep working, and do not try again in that command run.
- With `board: off` or no `board` key, never touch the board.

Every command already reads the method, so no command needs its own board step. Commands that end a session (`design-init` after setup, `design-status`) update the board as any other command does.

### New command `design-board`

`skills/design-board/SKILL.md` plus `board.html`. Argument: `on`, `off`, or empty.

- **Empty:** say whether the board is on, and the full path of `board.html` to open.
- **`on`:** set `board: on` in the config and add the change-log line "Board switched on", copy `board.html` if missing or old, write `board-data.js` with the current state, give the full path to open it, and make the one-time `.gitignore` offer. Typing `design-board on` is the yes for these changes: no second approval turn. The reply shows the config line it changed.
- **`off`:** set `board: off`, add the change-log line "Board switched off", and leave the files in place (say they can be deleted).
- Stops if the config is missing, like the other commands.

### Changes to other commands

- **`design-init`:** add the question "Use the live design board? It shows sketches and options in a browser page while we work. (default: yes)". Writes `board: on|off` as part of the config the user approves. The 0.3.0 upgrade asks it too, with the same default. If on, init creates the board files after the config is written (covered by the same answer) and gives the path.
- **`design-status`:** no new gap. It mentions the board path in one line only when `board: on`.

### Docs and release

- `README.md`: commands table gains `design-board`; Config reference gains `board`.
- `docs/commands.md`: new `## design-board`. `docs/configuration.md`: `board` key and where the files live. `docs/getting-started.md`: one paragraph on opening the board.
- The CHANGELOG entry and version come from the companion design.
- `examples/lantern-keeper` keeps `board: off`, so existing smoke runs write nothing.

### Tests

- `tests/check.sh` (task block 11, with the companion design):
  - `design-board` passes `skill_checks`; `board.html` exists, contains `board-data.js` and `data:image/svg+xml`, and does not contain `fetch(`.
  - The method has a `## Board` section; it mentions `.design-board/` and "standing yes".
  - Config template and fixture have `board:`; init asks about the board.
  - README and docs mention `design-board`.
- `tests/smoke.sh` / `smoke.md`, new runs:
  - `design-board on` in a copy of the example, edits allowed: config has `board: on`; `.design-board/board.html` and `board-data.js` exist; `board-data.js` sets `window.BOARD` and parses as JSON after the prefix; no file in `design/` changed.
  - With the board on, `design-mechanic <idea>`, edits allowed: `board-data.js` changed; no other file changed.
  - `design-board off`: config has `board: off`.
- Manual check recorded in `smoke.md`: open `board.html` from disk in a browser, run a command, see the board redraw within a few seconds.

## Risks

- **Permission prompts.** Kit commands are `allowed-tools: Read`, so each board write may prompt. The builder tests whether a scoped permission in the skills' frontmatter (for example `Write(.design-board/**)` alongside `Read`) works in `allowed-tools`. If it does, use it in every skill and update `skill_ok` in `check.sh` to accept exactly that pair. If it does not, `design-board on` offers once to add an allow rule for `.design-board/` to the project's `.claude/settings.local.json`, showing the exact entry and writing it only after a yes; `docs/getting-started.md` documents the same rule for doing it by hand. If writes still prompt, the board works with prompts and the docs say so.
- **Token cost.** Rewriting the whole data file costs output tokens. The skip-when-unchanged rule and the SVG size limit keep it small. Init suggests yes because the designer asked for the board, and one command switches it off.

## Left to the builder

- The page's exact look, within the agreed layout, and its colours.
- The exact wording of the method section, the init question and the command.
- How smoke runs check the JSON (for example, stripping the `window.BOARD =` prefix before parsing).
- The scoped-permission test and the resulting choice (see Risks).

## Calls made without asking (check these)

- The board lives in `.design-board/` at the project root, not in `design_dir` and not in `.claude/`.
- Board updates continue in follow-up turns after a kit command, and override "write no files" lines for the board files only.
- `design-board on|off` needs no second approval for its config and change-log lines.
- `board.html` has a version marker and is replaced when older than the kit's.
- The upgrade asks the board question with the same default (yes) as a fresh init.
- If scoped permissions don't work, the fallback is a one-time offer to add an allow rule to `.claude/settings.local.json`.
- The data file is JavaScript (`window.BOARD = ...`), not JSON, so the page works from a double-clicked file.
- SVGs render as images, so they cannot run script.
- Board writes need no before/after once the board is on; any other file still does.
- The board is not updated in build sessions.
- Switching off leaves the files on disk.
- The `.gitignore` offer is made once, at first switch-on.
- `design-init` defaults to yes for the board.
