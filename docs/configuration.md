# Configuration

Each game keeps its settings in `.claude/game-design.md` in the project root. `design-init` creates it. Run init again to change it.

The file has three parts: YAML settings, a design status table, and a change log.

```markdown
---
kit_version: 0.1.0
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

Init can add this section to your project's `CLAUDE.md`:

```markdown
## Design and code

1. The main design document (`design/gdd.md`) is the source of truth for game rules. Code implements it.
2. Code never silently changes a design rule. If the code cannot follow a rule, or a rule turns out wrong, record it as an open item in the main design document and tell the user.
3. Design method rules live in the game-design-kit plugin, not in this file.
```

Accept it if code and design share a project. It's the main guard against the docs drifting from the build.
