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

To check the install, start Claude Code in the game folder and type `/game-design-kit:`. All eight commands should be listed.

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
   - whether it's free-to-play
   - whether mastery matters
   - whether story or art carry it
   - whether it needs a build check or a new-page rule
   - which strictness level to use
3. **Turns your answers into add-ons.** For example, "it has an economy" switches on `economy`.
4. **Drafts the status table** by checking your existing docs against each stage's gate. A stage with no written evidence is marked Not started.
5. **Shows the whole config file**, then writes `.claude/game-design.md` once you say yes.
6. **Offers to create the main doc** with a skeleton if it doesn't exist yet.
7. **Offers a short "Design and code" section** for your project's `CLAUDE.md`. It tells Claude that the design doc is the source of truth, that code must never quietly change a design rule, and that design changes made while building go into the decision log. Accept it if code will live in the same project.

To change a setting later, run init again. It shows the current settings and changes only what you ask for. Your status table and change log stay as they are. On a project set up with an older kit, it first offers the upgrade to 0.2.0 (see [Configuration](configuration.md#upgrading-from-010)).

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

## What to expect from a session

- **You decide.** The kit offers 2–3 options with a recommendation, and nothing is recorded until you choose.
- **Nothing is written without a yes.** Every new file is shown as a draft first. Every change to an existing file is shown as before/after. The one exception is build sessions: a design-rule change is added to the decision log as Pending, and Claude tells you in one line.
- **Your main doc is protected.** Commands never edit it as a side effect.
- **Unknowns stay `TBD`.** The kit doesn't invent numbers, names or facts.
- **It works in your language.** Write in Indonesian and the replies and documents are in Indonesian. Command names, file names and template headings stay in English.
- **Commands run only when you type them.** The kit never starts on its own.

Next: [The workflow](workflow.md).
