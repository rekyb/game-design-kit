# The workflow

The kit organizes design into 9 stages. Each stage asks one question, produces one deliverable, and has a 3-item gate: the checklist `design-status` uses to decide whether the stage is done.

The stages are not a one-way line. A playtest that sends you back to your pillars is the process working, not failing.

## The map

| # | Stage | Question | Command | Deliverable |
|---|---|---|---|---|
| 1 | Concept | What is this game, in one breath? | `design-concept` | `design/concept.md` |
| 2 | Pillars | What experience do we promise, and not promise? | `design-pillars` | `design/pillars.md` |
| 3 | Research | What exists, and what do we borrow or avoid? | conversation | `design/research.md` |
| 4 | Core loop | What does the player do again and again? | conversation, plus `design-mechanic` | `design/core-loop.md` |
| 5 | Prototype | Do these rules create the play we want? | conversation, plus `design-mechanic` | `design/prototypes/<date>-<topic>.md` |
| 6 | Playtest | Do players feel what we intended? | `design-playtest` | `design/playtests/<date>-<topic>.md` |
| 7 | Specs | Exactly how does each rule work? | `design-spec` | `design/specs/<feature>.md` |
| 8 | Scope | What do we build first, and what do we cut? | conversation | `design/scope.md` |
| 9 | Handoff | Can the team build without guessing? | conversation | `design/handoff.md` |

Paths assume the default `design_dir` of `design/`. All commands start with `/game-design-kit:`.

`design-status` runs alongside every stage. Run it at the start of a session, and again whenever you're unsure what comes next.

## Stage by stage

### 1. Concept

Run `design-concept`, with or without a one-line idea. It fills four parts: the **hook** (one or two sentences), the **player**, who it is **not for**, and the **feeling**, named as 1–3 kinds of fun (see [Concepts](concepts.md)).

Gate: the hook fits in one or two sentences, the target player and who it's not for are both named, and the feeling uses 1–3 kinds of fun.

### 2. Pillars

Run `design-pillars`. You choose 2–3 primary aesthetics, then write 3–5 pillars. Each pillar must name **a feature it would reject**, meaning something a team might want that this pillar rules out. If no such feature exists, the pillar is too vague to steer decisions, and the kit offers a sharper version. Each pillar also gets a yes/no **decision test** to ask of any new feature, and you finish with a list of anti-goals.

Pillars are the most important thing the kit produces, because every later command checks against them. Run `design-pillars review` to re-check them after a playtest.

Gate: 3–5 pillars, each pillar names a feature it rejects, and anti-goals are written down.

### 3. Research (conversation)

There's no command for this stage yet. Talk it through with Claude, then ask `design-status` to save the result to `design/research.md`, since status is the one command that can write a conversation stage's file.

Cover at least 3 reference games. For each, note what to borrow or avoid and which pillar that note serves. Finish by stating how your game differs from all of them.

### 4. Core loop (conversation)

Describe what the player does at three scales:

- **Moment:** seconds. In Lantern Keeper: move, refill a lantern, watch the fog advance.
- **Session:** one level or match. Survive one night.
- **Meta:** between sessions. What carries over from night to night.

Each loop must end in a reward or a change of state, and each must serve at least one pillar. Check every candidate mechanic with `design-mechanic` as it comes up. Save the result to `design/core-loop.md` through `design-status`.

### 5. Prototype (conversation)

A prototype is the cheapest thing that answers **one written question**, and you throw it away afterwards. `design-mechanic` ends every analysis with a "cheapest test", which makes a good starting point.

Write the question down before you build, and write the answer down afterwards, even when the answer is "no". Save it to `design/prototypes/YYYY-MM-DD-<topic>.md` through `design-status`. A prototype with no recorded answer doesn't pass the gate.

### 6. Playtest

Run `design-playtest` with your raw notes, or with a path to a notes file. The kit:

- splits what testers **did** from what they **said**
- ranks the issues P1–P3
- traces each issue backwards, from the feeling to the behaviour to the rule that caused it
- proposes at most 3 single-rule fixes
- compares the result with the feeling you intended

You'll get the most out of it if you write notes as you watch, with timestamps, and quote testers word for word.

Gate: what testers did is recorded apart from what they said, issues are ranked P1–P3, and the result is compared with the intended feeling.

### 7. Specs

Run `design-spec <feature>` once for each core feature. Every number goes in a table with a baseline, a tuning range and a source. Unknown values stay `TBD`. Edge cases are asked about one by one. The kit then tells you whether the spec is **Ready for dev**, and if not, what's missing.

Gate: every core feature has a spec, every number has a tuning range, and open questions are listed rather than hidden.

### 8. Scope and 9. Handoff (conversation)

- **Scope:** rank features as must, should or could. Define a vertical slice (one small part finished to final quality), and record what you cut and why.
- **Handoff:** write tasks that each link to a spec and have acceptance criteria a tester can check. Nothing marked ready may still contain `TBD`.

For both stages, `design-status` gives you guiding questions and can save the result.

## When you start building

This is where projects most often lose the thread. Once a prototype turns into real code, the work shifts to building, fixing and tweaking, and the design docs quietly stop describing the game. Four habits keep them in step:

1. **Every new mechanic goes through `design-mechanic` before it's built.** A new resource, a win condition, a timed bonus, an upgrade tier: each is a mechanic. The analysis takes a minute, and it's the only point where the idea gets checked against your pillars. If the verdict is "keep" but it pulls against a pillar, record the exception on purpose.
2. **A day of "play it, fix it" is a playtest.** When you've been playing your own build and sending fixes all day, collect the notes and run `design-playtest` once at the end. Your fixes become findings, and the pattern behind them becomes visible.
3. **Record the prototype's answer.** When a throwaway prototype grows into the real build, write down the answer to its question before moving on. The Prototype gate needs that answer.
4. **Fold decisions back into the main doc.** Implementation plans, task lists and code comments are not the design. When a number or rule settles (a price, a capacity, a goal), propose it into the main doc. The kit shows the change as before/after.

If you use another planning or build workflow next to the kit, give it your pillars and the relevant spec as input. That way every build plan points back to the design.

Run `design-status` at the start of each build session. It flags stages whose evidence no longer matches the files.

## Going back is normal

- A P1 playtest issue that "breaks a pillar" can mean the pillar is wrong rather than the build. Run `design-pillars review`.
- A spec that can't settle its numbers needs a prototype first.
- When results send you back, `design-playtest` and `design-status` propose the status-table change, and you approve it.

## Strictness changes the feel, not the stages

| Level | Feels like |
|---|---|
| `light` | A quick advisor. Direct answers, at most 1 question, no gate checks. |
| `standard` | The default. Key questions, plus a check of the current stage's gate. |
| `strict` | A firm process. Full gate checks, and work ahead of its stage stops until you confirm. |

Change it any time with `design-init`. See [Configuration](configuration.md).
