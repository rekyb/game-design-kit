# Concepts

The terms the kit uses, in plain words.

## MDA

The kit's backbone. A game has three layers:

- **Mechanics (M):** the rules, numbers and code. This is the only layer you edit directly.
- **Dynamics (D):** what happens when the rules meet a real player: strategies, habits, patterns of play.
- **Aesthetics (A):** the feelings the player has. In MDA, "aesthetics" means feelings, not art style.

You build M, then D follows, then A. The player experiences it the other way round: A, then D, then M. You can't write "make it tense" into the rules. You can only write rules that tend to create tension, and that's why playtesting is never optional.

When something feels wrong, the kit diagnoses backwards. Which feeling went wrong, which behaviour caused it, and which rule caused that behaviour?

## The eight kinds of fun

The words the kit uses for the feeling a game aims at. A good game picks 2–3.

| Kind | The player feels |
|---|---|
| Sensation | delight in look, sound and touch |
| Fantasy | like someone or somewhere else |
| Narrative | a need to know what happens next |
| Challenge | pride in mastering something hard |
| Fellowship | belonging, teamwork, rivalry |
| Discovery | curiosity and surprise |
| Expression | that something is their own |
| Submission | calm, switched off |

The kinds you pick for the concept become the **primary aesthetics** in your pillars.

## Pillars

Pillars are your feelings turned into a decision tool. A pillar is useful only if it rules something out, so the kit requires each one to name **a feature it would reject**. "The game is fun" rejects nothing. "Losing is my fault, never the game's" rejects random fog bursts.

Each pillar also has a **decision test**: a yes/no question to ask of any new feature.

**Anti-goals** are what the game deliberately is not.

## Core loop

What the player does again and again, at three scales: the moment (seconds), the session (one level or match), and the meta (between sessions). It's MDA's dynamics written down.

## Prototype and vertical slice

- A **prototype** is the cheapest thing that answers one question, and it gets thrown away. Paper, cards, a spreadsheet or a grey box all count.
- A **vertical slice** is one small part of the game finished to final quality. It belongs to Scope, not Prototype.

## Labels

Every design decision the kit records carries a **decision label**:

- **Hypothesis:** proposed and believed, not yet tested.
- **Unresolved:** open. Options exist, but no choice has been made.
- **Accepted:** you chose it.

Every claim about play carries an **evidence label**:

- **Observed:** seen in a playtest or in the actual rules.
- **Inferred:** reasoned from the rules, not seen.
- **Assumed:** a guess with no direct support.

Inferred and Assumed claims about feel are also marked **Needs playtest**.

## Priorities

Every issue or gap is ranked, and each comes with its smallest fix:

- **P1:** blocks the current stage or breaks a pillar.
- **P2:** weakens the experience. Fix it before the next stage.
- **P3:** polish. Fix it when convenient.

## RITE

Rapid Iterative Testing and Evaluation. When an issue's cause is clear and the fix is cheap, fix it before the next tester instead of waiting for the whole round. When the cause is unclear, test more before changing anything. `design-playtest` recommends one or the other for each issue.

## Players are right about the problem

Testers are usually right that something is wrong, and usually wrong about how to fix it. The kit treats their suggestions as clues to the problem, not as instructions.

## Spec status

A feature spec moves through Draft, Prototyped, Playtested and Ready for dev. `design-spec` sets the highest status the spec actually meets.

## Decision log

`design/decisions.md` has one dated row per design decision, with its source and how it fits each pillar (✓, or ✗ with a short reason). Rows move through four statuses:

- **Pending:** recorded during a build, not reviewed yet.
- **Accepted:** you said yes, but it isn't in the GDD yet.
- **Dropped:** rejected, and kept as history.
- **In GDD:** written into the main design doc.

The log keeps the GDD honest without filling it with maybes. Only `design-sync`, or an edit you explicitly ask for, moves decisions into the GDD.
