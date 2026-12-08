# Economy: Machinations and simulation

Source: Joris Dormans; Ernest Adams and Joris Dormans, *Game Mechanics: Advanced Game Design* (2012).

## In one line

Draw the game's economy as resources flowing between parts, and run it, to spot problems before building.

## Use it when

- The game has resources that are earned, stored, converted or spent: money, materials, health, ammo, time.
- Tuning numbers, or a playtest shows players running out, hoarding, or snowballing.

The parts:

- **Sources** create resources, **pools** store them, **converters** turn one into another, **drains** remove them.
- **Positive feedback:** success brings more success. Games end decisively, but the leader can become unstoppable.
- **Negative feedback:** success makes the next step harder, or helps whoever is behind. Games stay close, but winning can feel unrewarding.
- **Simulation:** run the model in a spreadsheet or script over hundreds of turns to see averages and extremes, such as the unlucky player who never gets a reward.

## Questions to ask

- Where do resources come from, and where do they go? Can the player run out completely?
- Which loops are positive (snowballing) and which are negative (stabilising)?
- What happens over 100 turns, not just 5? What does the worst-case player see?

## Watch out

A model is only as good as its numbers. It points at problems but cannot tell you how something feels; only playtesting does. Unknown numbers stay `TBD` rather than being guessed into the model.
