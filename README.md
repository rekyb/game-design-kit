# game-design-kit

A Claude Code plugin that guides a solo designer through designing any game, from first concept to ready for development.

## What it is

The kit structures design work around the MDA framework (Mechanics, Dynamics, Aesthetics) and a 9-stage process: Concept, Pillars, Research, Core loop, Prototype, Playtest, Specs, Scope and Handoff. Each stage has a question, a deliverable and a short gate checklist.

It is a design partner, not an autopilot:

- It asks at most 3 questions at a time, each with a suggested default.
- It offers options with a recommendation, and you decide.
- It shows every draft before writing, and never changes your main design document without showing a before/after.
- It replies and writes in your language. Command names, file names and config keys stay in English.

The kit is game-agnostic. Everything specific to a game lives in that project's own `.claude/game-design.md`. The example project in `examples/lantern-keeper/` uses an invented game.

## Documentation

The full guide is in [`docs/`](docs/README.md): [getting started](docs/getting-started.md), [the workflow](docs/workflow.md), [commands](docs/commands.md), [configuration](docs/configuration.md) and [concepts](docs/concepts.md).

## Install

From the project where you design your game:

```bash
claude plugin marketplace add <path-to-game-design-kit> --scope project
claude plugin install game-design-kit@game-design-kit-local --scope project
```

`<path-to-game-design-kit>` is the folder you cloned this repository into. Then run `/game-design-kit:design-init` in that project.

## Commands

All commands run only when you type them. Typical order: init, concept, pillars, loop, mechanic (whenever you have an idea), playtest, spec, then sync whenever decisions pile up during building. Run status at any time.

| Command | What it does |
|---|---|
| `/game-design-kit:design-init` | Sets up the project: where design docs live, add-ons, strictness, stage status |
| `/game-design-kit:design-status` | Checks each stage's gate and names the next step |
| `/game-design-kit:design-concept` | Writes the concept: hook, player, who it is not for, intended feeling |
| `/game-design-kit:design-pillars` | Writes 3-5 testable pillars, primary aesthetics and anti-goals |
| `/game-design-kit:design-loop` | Writes the core loop at three levels and plans the first session |
| `/game-design-kit:design-mechanic` | Analyzes one mechanic idea through MDA, the pillars and enabled add-ons |
| `/game-design-kit:design-playtest` | Turns raw playtest notes into a report with ranked issues and single-change fixes |
| `/game-design-kit:design-spec` | Writes a feature spec and checks whether it is ready for development |
| `/game-design-kit:design-sync` | Reviews the decision log and folds accepted decisions into the main design document in one batch |
| `/game-design-kit:design-board` | Switches the live design board on or off, or says where it is |

Stages 3 (Research), 8 (Scope) and 9 (Handoff) have no command yet. `design-status` gives guiding questions for them.

## Config reference

`design-init` writes `.claude/game-design.md` in your project. Settings sit in its YAML frontmatter; the body holds the stage-status table and a change log.

| Key | Meaning |
|---|---|
| `kit_version` | The kit version that wrote the config |
| `game` | The game's name |
| `design_dir` | Folder for design files, e.g. `design/`. Files the kit writes go here |
| `main_doc` | The main design document. Protected: changed only after you approve a before/after |
| `build_check` | Optional command to run after a page is written, e.g. a docs build. Empty means none |
| `new_page_rule` | Optional rule to apply when a page is added, e.g. adding it to a docs navigation file. Empty means none |
| `strictness` | `light` (direct answers, no gate checks), `standard` (default), or `strict` (full gates, ahead-of-stage work blocked until you confirm) |
| `platforms` | `mobile`, `desktop` or both. Brings platform advice (first session, input, feedback). Empty means none |
| `board` | `on` or `off`. On: kit commands keep the live board in `.design-board/` up to date |
| `addons` | Optional frameworks to switch on: any of `story-art`, `multiplayer`, `economy`, `f2p`, `premium`, `mastery` |

## Frameworks

Core, always on:

- MDA and the eight kinds of fun
- The 9 stages and their gates
- RITE playtesting
- Self-Determination Theory (competence, autonomy, relatedness)
- Flow (challenge matched to skill)

Platforms, switched on per project with `platforms`: `mobile` and `desktop` each bring advice on the first session, sessions, and input and feedback. Targets are suggested defaults, never gate failures.

Add-ons, switched on per project:

| Add-on | Frameworks | Use when |
|---|---|---|
| `story-art` | DDE, Schell's Tetrad and lenses | Story or art carry the experience |
| `multiplayer` | Bartle's player types, Lazzaro's Four Keys | The game is multiplayer or social |
| `economy` | Machinations, simulation | Resources are earned, stored and spent |
| `f2p` | Fogg's behaviour model, Kahneman's biases, plus a dark-pattern check | Free-to-play or live service |
| `premium` | A fair-value check (refunds, first hour, content and price honesty) | Paid up front. Can be combined with `f2p` |
| `mastery` | Koster's Theory of Fun | Long-term replay or deep mastery is a goal |

## Development

- `tests/check.sh` runs the structural checks.
- `tests/smoke.sh <scratch-dir>` runs the behaviour checks with real Claude runs; `tests/smoke.md` explains them.
