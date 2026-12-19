# Getting started

This page takes you from nothing to a project that the kit knows about, with your first stage under way.

## What you need

- Claude Code.
- A folder for your game. It can be empty, or it can already hold design notes or code.
- A local copy of this repository.

## 1. Install the kit in your game project

Run these from your game's folder:

```bash
claude plugin marketplace add <path-to-game-design-kit> --scope project
claude plugin install game-design-kit@game-design-kit-local --scope project
```

`<path-to-game-design-kit>` is the folder you cloned this repository into. With `--scope project`, the kit is installed only for this game.

To check the install, start Claude Code in the game folder and type `/game-design-kit:`. All ten commands should be listed.

## 2. Set up the project

```
/game-design-kit:design-init
```

You can add the game's name: `/game-design-kit:design-init Lantern Keeper`.

Init does the following:

1. **Looks for existing design docs.** If it finds them, it suggests that folder as your design folder and the main document in it as your main doc. Otherwise it suggests `design/` and `design/gdd.md`.
2. **Asks about your game,** at most 3 questions at a time, each with a default you can accept with "ok":
   - name and genre
   - whether it's multiplayer
   - whether it has an economy
   - whether it's free-to-play or paid up front
   - which platforms it targets: mobile, desktop or both
   - whether mastery matters
   - whether story or art carry it
   - whether it needs a build check or a new-page rule
   - whether to use the live design board (default yes)
   - which strictness level to use
3. **Turns your answers into add-ons.** For example, "it has an economy" switches on `economy`.
4. **Drafts the status table** by checking your existing docs against each stage's gate. A stage with no written evidence is marked Not started.
5. **Shows the whole config file**, then writes `.claude/game-design.md` once you say yes.
6. **Offers to create the main doc** with a skeleton if it doesn't exist yet.
7. **Offers a short "Design and code" section** for your project's `CLAUDE.md`. It tells Claude that the design doc is the source of truth, that code must never quietly change a design rule, and that design changes made while building go into the decision log. Accept it if code will live in the same project.

To change a setting later, run init again. It shows the current settings and changes only what you ask for. Your status table and change log stay as they are. On a project set up with an older kit, it first offers the upgrades (see [Configuration](configuration.md#upgrading-from-010) and [Upgrading from 0.2.0](configuration.md#upgrading-from-020)).

## 3. Run your first stage

Init ends by naming the first stage that isn't done. For a new game that's the Concept:

```
/game-design-kit:design-concept a lighthouse keeper racing the fog
```

The kit asks about anything the idea doesn't answer yet: the hook, the player, who the game is not for, and the feeling. It shows you a draft, writes `design/concept.md` after you approve it, and offers to update the status table.

## 4. Check where you are, any time

```
/game-design-kit:design-status
```

It re-checks the stage gates against your files, then reports the current stage, the gaps ranked P1–P3, and one next step. It's a good first command for any session.

## 5. Open the board (optional)

If you said yes to the board, the kit keeps a small local page up to date while you work: what it is doing now, a rough sketch, open options with a recommendation, the stage status and the latest decisions. Open `.design-board/board.html` in your project folder by double-clicking it. It redraws by itself every few seconds. There is no server and nothing to install.

Switch it on or off any time with `/game-design-kit:design-board on` or `off`. Switching it on offers once to add `.design-board/` to your `.gitignore`. While a kit command runs, the kit's skills may edit the files in `.design-board/` without asking. In later replies of the same conversation, Claude Code may ask before each board update unless you have an allow rule: `design-init` and `design-board on` offer to add one, or add `Edit(.design-board/**)` to the `permissions.allow` list in `.claude/settings.local.json` yourself. Without it, follow-up replies may ask before updating the board. Any other write still needs your approval.

## What to expect from a session

- **You decide.** The kit offers 2–3 options with a recommendation, and nothing is recorded until you choose.
- **Nothing is written without a yes.** Every new file is shown as a draft first. Every change to an existing file is shown as before/after. There are two exceptions. In build sessions, a design-rule change is added to the decision log as Pending, and Claude tells you in one line. With the board on, the two files in `.design-board/` are updated without a draft.
- **Your main doc is protected.** Commands never edit it as a side effect.
- **Unknowns stay `TBD`.** The kit doesn't invent numbers, names or facts.
- **It works in your language.** Write in Indonesian and the replies and documents are in Indonesian. Command names, file names and template headings stay in English.
- **Commands run only when you type them.** The kit never starts on its own.

Next: [The workflow](workflow.md).
