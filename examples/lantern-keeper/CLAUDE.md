# Lantern Keeper

An invented example game for testing game-design-kit.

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
