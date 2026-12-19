# The workflow

The kit organizes design into 9 stages. Each stage asks one question, produces one deliverable, and has a 3-item gate: the checklist `design-status` uses to decide whether the stage is done.

The stages are not a one-way line. A playtest that sends you back to your pillars is the process working, not failing.

## The map

| # | Stage | Question | Command | Deliverable |
|---|---|---|---|---|
| 1 | Concept | What is this game, in one breath? | `design-concept` | `design/concept.md` |
| 2 | Pillars | What experience do we promise, and not promise? | `design-pillars` | `design/pillars.md` |
| 3 | Research | What exists, and what do we borrow or avoid? | conversation | `design/research.md` |
| 4 | Core loop | What does the player do again and again? | `design-loop`, plus `design-mechanic` | `design/core-loop.md` |
| 5 | Prototype | Do these rules create the play we want? | conversation, plus `design-mechanic` | `design/prototypes/<date>-<topic>.md` |
| 6 | Playtest | Do players feel what we intended? | `design-playtest` | `design/playtests/<date>-<topic>.md` |
| 7 | Specs | Exactly how does each rule work? | `design-spec` | `design/specs/<feature>.md` |
| 8 | Scope | What do we build first, and what do we cut? | conversation | `design/scope.md` |
| 9 | Handoff | Can the team build without guessing? | conversation | `design/handoff.md` |
| any | Building | Does the GDD still describe the game? | `design-sync` | `design/decisions.md`, then the GDD |

Paths assume the default `design_dir` of `design/`. All commands start with `/game-design-kit:`.

`design-status` runs alongside every stage. Run it at the start of a session, and again whenever you're unsure what comes next.

With `board: on`, a live board shows each step, sketches and open options. See [Getting started](getting-started.md#5-open-the-board-optional).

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

### 4. Core loop

Run `design-loop`, with or without a focus (`first session`, `meta` or a loop idea). It describes what the player does at three scales:

- **Moment:** seconds. In Lantern Keeper: move, refill a lantern, watch the fog advance.
- **Session:** one level or match. Survive one night.
- **Meta:** between sessions. What carries over from night to night.

Each loop must end in a reward or a change of state, and each must serve at least one pillar.

It also plans the **first session**: when play starts, the order mechanics are taught (one at a time), what is held back until later, the first win, and where players are likely to quit. The start time comes from each platform in your config, as a suggested default (a Hypothesis, never a gate failure): on mobile, about 10 seconds to first play; on desktop, a minute or two. With `f2p` or `premium` on, it also asks when money first appears or what the first hour gives, and runs that add-on's check. Check each candidate mechanic with `design-mechanic` as it comes up.

Gate: all three loop levels are described, each ending in a reward or change of state; each loop serves at least one pillar; the first session is planned (when play starts, one new mechanic at a time, the first win).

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

You'll get the most out of it if you write notes as you watch, with timestamps, and quote testers word for word. Analytics data (funnels, drop-off) can go in too: it counts as Observed, marked `(data)`, and shows where players stop, not why.

Gate: what testers did is recorded apart from what they said, issues are ranked P1–P3, and the result is compared with the intended feeling.

### 7. Specs

Run `design-spec <feature>` once for each core feature. Every number goes in a table with a baseline, a tuning range and a source. Unknown values stay `TBD`. Edge cases are asked about one by one. Each rule gets a Feedback row (what the player sees, hears and feels) and the spec names the analytics events and one success metric. The kit then tells you whether the spec is **Ready for dev**, and if not, what's missing.

Gate: every core feature has a spec, every number has a tuning range, and open questions are listed rather than hidden.

### 8. Scope and 9. Handoff (conversation)

- **Scope:** rank features as must, should or could. Define a vertical slice (one small part finished to final quality), and record what you cut and why.
- **Handoff:** write tasks that each link to a spec and have acceptance criteria a tester can check. Nothing marked ready may still contain `TBD`.

For both stages, `design-status` gives you guiding questions and can save the result.

## When you start building

This is where projects most often lose the thread. Once a prototype turns into real code, the work shifts to building, fixing and tweaking, and the design docs quietly stop describing the game. The kit keeps them in step with a **decision log**, `design/decisions.md`.

### What happens during a build

You don't need a kit command running. The "Design and code" section that `design-init` adds to your project's `CLAUDE.md` tells Claude:

- When a request changes a design rule (a number, a cost, a win condition, a resource, a timer, a chance, a new mechanic), add a row to `design/decisions.md` with status **Pending**, and say so in one line. It doesn't stop to ask.
- Check the change against your pillars. If it breaks one, mark it ✗ and warn you in one sentence. You keep working.
- Don't touch the GDD.

Refactors, bug fixes and polish that change no rule aren't logged.

A build session might go like this:

```
You:    Make lanterns burn for 6 turns instead of 4.
Claude: Done. Logged as Pending in design/decisions.md.

You:    Add a 20% chance each turn that a random lantern goes out.
Claude: Done. Logged as Pending. Heads-up: this pulls against
        "Losing is my fault, never the game's".
```

### Folding decisions into the GDD

When the log has built up (after a playtest round, at a milestone, or when `design-status` says so), run `/game-design-kit:design-sync`:

1. It goes through the Pending rows a few at a time. You accept, change or drop each one. A row that breaks a pillar can also be accepted as a deliberate exception, or left Pending while you review the pillar.
2. It drafts **one** before/after for the GDD covering every accepted decision.
3. After you approve, it writes the GDD and marks those rows **In GDD**.

`design-mechanic`, `design-playtest` and `design-spec` feed the same log. When you accept something in them, it's logged as **Accepted** and reaches the GDD at the next sync.

### Habits that still matter

1. **Run new mechanics through `design-mechanic` before building them** when you have a minute. The log catches what you skip, but the full analysis catches more, such as degenerate strategies and clashes.
2. **A day of "play it, fix it" is a playtest.** Collect the notes and run `design-playtest` once at the end. Your fixes become findings.
3. **Record the prototype's answer.** When a throwaway prototype grows into the real build, write down the answer to its question. The Prototype gate needs it.

If you use another planning or build workflow next to the kit, give it your pillars and the relevant spec as input, so every build plan points back to the design.

Run `design-status` at the start of each build session. It reports how far the GDD lags behind the log, and it warns when build sessions aren't logging at all.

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
