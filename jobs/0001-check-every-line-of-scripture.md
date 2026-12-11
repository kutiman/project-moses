---
title: Check every line of scripture against the source
kind: Test
area: The game
subject: Testing and Quality / Automated tests; Source and Research / Canon
size: Small
files: game/canon/, game/tests/, game/main.gd
depends: Nothing
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# Check every line of scripture against the source

## The goal

The game promises that every line of scripture on the screen is quoted, not rewritten. Today nothing checks that promise. Add a test that does.

## What to build

- A plain text file with the King James text of Exodus chapters 3 and 4, one verse per line, each line starting with its reference, in `game/canon/`.
- A test, run with no screen, that reads every line of scripture the chapter shows, with its verse reference, and fails unless the line appears word for word inside that verse.
- A way to run it: `godot --headless --path game -- --canon-test`, exiting with 0 on a pass and 1 on a failure, like the route test.

## It is done when

- The new test passes on the chapter as it is.
- Changing one word of one quoted line in `chapters/burning_bush/chapter.gd` makes the test fail and name the line.
- The route test still passes.

## Notes

The chapter drops speech frames such as "And he said", and ends one verse with a full stop where the source has a semicolon. The test should allow a quoted line to be a part of its verse, and should ignore the last punctuation mark.

Credit: not set. Credit numbers do not exist yet.
