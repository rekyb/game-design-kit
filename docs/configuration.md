# Configuration

Each game keeps its settings in `.claude/game-design.md` in the project root. `design-init` creates it. Run init again to change it.

The file has three parts: YAML settings, a design status table, and a change log.

```markdown
---
kit_version: 0.2.0
game: "Lantern Keeper"
design_dir: design/
main_doc: design/gdd.md
build_check: ""
new_page_rule: ""
strictness: standard
addons: [economy]
---
# Design status

Status values: Not started | Partial | Mostly done | Done | Ahead of stages

| Stage | Status | Evidence | Next step |
|---|---|---|---|
| 1. Concept | Done | design/gdd.md, Concept | |
| 2. Pillars | Partial | design/gdd.md, Draft pillars: no rejected features yet | Run design-pillars |
...

# Change log

- 2026-12-08: Project set up with game-design-kit.
```

## Settings

| Key | Meaning |
|---|---|
| `kit_version` | The kit version that wrote the file. |
| `game` | The game's name. |
| `design_dir` | The folder for design files. It ends with `/`. Every file the kit writes goes here. |
| `main_doc` | The main design document, usually a GDD. It's protected: the kit changes it only after you approve a before/after. |
| `build_check` | An optional command to run after a new page is written, such as a docs build. If empty, nothing runs. |
| `new_page_rule` | An optional rule to apply when a page is added, such as "add the page to nav: in mkdocs.yml". If empty, nothing happens. |
| `strictness` | `light`, `standard` or `strict`. See below. |
| `addons` | The optional frameworks to switch on. See below. |

## Status table

Each row shows a stage's status, the **evidence** (a file and section), and the next step. Commands propose row updates after they write a deliverable, and `design-status` proposes them when the files and the table disagree. You approve every change.

Status values stay in English because commands look them up by name. You can add a translation in brackets.

## Change log

One dated line for each settings change or stage change. It's a quick way to see how the design moved.

## Strictness

| Level | Questions | Gate checks | Ahead-of-stage work |
|---|---|---|---|
| `light` | at most 1 per message | none | allowed silently |
| `standard` | key questions, at most 3 per message | the current stage | flagged once, then allowed |
| `strict` | at most 3 per message | every stage, item by item | blocked until you confirm |

Start with `standard`:

- Choose `light` when you know design well and want a fast second opinion.
- Choose `strict` when you're learning, or when you want the discipline.

## Add-ons

Core frameworks are always on: MDA, the 9 stages, RITE playtesting, Self-Determination Theory, and Flow. Add-ons add more lenses, and the kit mentions an add-on's frameworks only when that add-on is switched on.

| Add-on | Brings | Switch on when |
|---|---|---|
| `story-art` | DDE, Schell's Tetrad and lenses | story or art carry the experience |
| `multiplayer` | Bartle's player types, Lazzaro's Four Keys | the game is multiplayer or social |
| `economy` | Machinations-style resource flows, simulation | resources are earned, stored and spent |
| `f2p` | Fogg's behaviour model, Kahneman's biases, a dark-pattern check | the game is free-to-play or a live service |
| `mastery` | Koster's Theory of Fun | long-term replay or deep mastery is a goal |

Enabled add-ons show up in `design-mechanic` (one check per add-on), `design-pillars`, `design-playtest` and `design-spec`. For example, `design-spec` runs the economy questions on any feature that moves resources.

## The design and code boundary

Init can add this section to your project's `CLAUDE.md`. It's read in every session, including build sessions where no kit command is running, and it's how design decisions get logged while you build:

````markdown
## Design and code

1. The main design document (`design/gdd.md`) is the source of truth for game rules. Code implements it.
2. Code never silently changes a design rule. If the code cannot follow a rule, or a rule turns out wrong, record it as an open item in the main design document and tell the user.
3. Design method rules live in the game-design-kit plugin, not in this file.

### Decision log

4. When a request changes a design rule, append a row to `design/decisions.md` with status Pending, then tell the user in one line. Do not stop or ask first.
   - A design rule is anything the player meets as a rule: numbers, costs, win or lose conditions, resources, timers, chances, new or removed mechanics or actions, how rules interact.
   - Do not log refactors, a bug fix that restores intended behaviour, performance work, or art and UI polish that changes no rule.
5. Row format, newest at the bottom. Create the file with this header if it does not exist:

   ```
   # Decision log

   Statuses: Pending | Accepted | Dropped | In GDD

   | Date | Decision | Status | Source | Pillars |
   |---|---|---|---|---|
   | 2026-01-31 | Refill costs 2 oil instead of 1 | Pending | build session | Every turn is a hard choice ✓ |
   ```

6. Pillars: read `design/pillars.md`, or else the pillars in `design/gdd.md`. For each pillar the change touches, mark ✓, or ✗ with a reason of 6 words or fewer. On any ✗, add one sentence to your reply naming the pillar, and keep working.
7. Do not edit `design/gdd.md` for these changes. Once per session, mention that `/game-design-kit:design-sync` folds the log into it. Write the Decision text in the user's language; keep status words in English.
````

Accept it if code and design share a project. It's the main guard against the docs drifting from the build.

## The decision log file

`<design_dir>decisions.md` is created the first time something is logged. It has no config key. See [Concepts](concepts.md#decision-log) for the statuses, and [The workflow](workflow.md#when-you-start-building) for how it's used.

## Upgrading from 0.1.0

Run `/game-design-kit:design-init` in the project. It offers to set `kit_version: 0.2.0` and to replace the old "Design and code" section in `CLAUDE.md` with the new one, or to add it if you turned it down before. Until you upgrade, `design-status` reports "build sessions aren't logging decisions" as P1.
