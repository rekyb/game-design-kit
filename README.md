# game-design-kit

A Claude Code plugin that guides a solo designer through designing any game, from first concept to ready for development.

## What it does

The kit structures design work around the MDA framework (Mechanics, Dynamics, Aesthetics) and a 9-stage process:

1. Concept
2. Pillars
3. Research
4. Core loop
5. Prototype
6. Playtest
7. Specs
8. Scope
9. Handoff

It is game-agnostic. Everything specific to a game lives in that project's own `.claude/game-design.md` config, not in the plugin.

## Commands

All commands run only when you type them.

| Command | Purpose |
|---|---|
| `/game-design-kit:design-init` | Set up a project: where design docs live, add-ons, strictness |
| `/game-design-kit:design-status` | Check which stage you are at and what is missing |
| `/game-design-kit:design-concept` | Write the game concept |
| `/game-design-kit:design-pillars` | Define design pillars and anti-goals |
| `/game-design-kit:design-mechanic` | Analyze a mechanic idea through MDA |
| `/game-design-kit:design-spec` | Write a feature spec ready for development |
| `/game-design-kit:design-playtest` | Turn playtest notes into ranked issues and fixes |

## Frameworks

- Core: MDA, the 9 stages, RITE playtesting, Self-Determination Theory, Flow.
- Optional add-ons, switched on per project: `story-art`, `multiplayer`, `economy`, `f2p`, `mastery`.

## Status

In development. The implementation plan is in `docs/plans/`.
