## Design and code

1. The main design document (`<main_doc>`) is the source of truth for game rules. Code implements it.
2. Code never silently changes a design rule. If the code cannot follow a rule, or a rule turns out wrong, record it as an open item in the main design document and tell the user.
3. Design method rules live in the game-design-kit plugin, not in this file.
