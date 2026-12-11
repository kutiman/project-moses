---
title: Build the next beat: the Name
kind: Build
area: The game
subject: Game Design / Chapter design; Writing / Scripture on screen; Code / Gameplay code
size: Medium
files: game/chapters/burning_bush/chapter.gd, game/tests/route_test.gd
depends: Nothing. Easier after job 0001
state: withdrawn
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# Build the next beat: the Name

**Withdrawn on 2026-12-11.** This job builds the next scene of scripture on the screen. Since [decision record 9](../decisions/0009-the-story-serves-the-game.md) the game is not bound to the text, and text and script come after the look of the world. The job is kept here as it was written.

## The goal

The first slice of The Burning Bush ends at Exodus 3:12. Carry it on through Exodus 3:13 to 3:15: Moses asks what he shall say when the people ask the name of the one who sent him, and is answered.

## What to build

- New story beats in `chapters/burning_bush/chapter.gd`, after "the sending", in the style of the beats already there.
- Moses' question is the player's action: a prompt, then the line.
- The route test extended to expect the new beats, in order.

## The rules

- Every line shown is scripture, quoted and not rewritten, with its verse. The wording is the King James Version, the placeholder in use.
- God is a voice and a light, never a figure. Use the fire, as the chapter already does.
- Anything invented, because the text is silent, is added to the list of inventions at the top of the file.
- This is the most weighty line in the chapter. Do not decorate it. If you are unsure how it should be shown, say so in the pull request and leave it plain.

## It is done when

- The route test passes with the new beats.
- The chapter can still play itself to the end.
- The pull request has pictures of the new beats, taken with `godot --path game -- --shots=<folder>`.

This job touches the canon, so it needs the creative director's sign-off whatever the reviewers say.

Credit: not set. Credit numbers do not exist yet.
