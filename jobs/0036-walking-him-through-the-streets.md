---
title: Walking him through the streets: the camera and the steps
kind: Build
area: The game
subject: Game Design / Camera and controls; Code / Gameplay code
size: Medium
files: game/core/, game/places/giza_town/, game/tests/
depends: Job 29, a town to walk in. Job 14, the figure, helps
state: open
posted: 2026-12-12
posted_by: Claude, for the creative director
---
# Walking him through the streets: the camera and the steps

## The goal

The milestone is walked as Moses, seen from behind, through streets two or three metres wide ([decision record 24](../decisions/0024-moses-in-the-streets-below-giza.md)). The vista asked for a cinematic camera and grounded movement ([decision record 15](../decisions/0015-one-answer-in-every-subject.md)). In a narrow street both are hard: the camera bumps into walls, and a man who moves too fast makes the town look small.

Make walking through the town feel good.

## What to build

**The camera.**

- It follows close behind Moses and a little above, and never passes through a wall, a roof or a person. In a narrow street it comes in close; in the open it draws back.
- It moves smoothly and with weight. No jerks and no sudden cuts.
- The player can turn it and look up. Looking up at the pyramids from a street is the moment the milestone is for.

**The steps.**

- Real speeds: a walk of about 1.3 metres a second, and a run. At true scale the speed is part of the scale.
- Steps up onto thresholds and up a stair to a roof. Slopes up towards the desert.
- Brushing against a wall slides along it. People and animals block the way and are walked around, not through.
- The feet match the ground and do not slide: the walk of [job 14](0014-a-figure-of-moses-seen-from-behind.md)'s figure, played at the speed it was made for.
- A keyboard and mouse, and a gamepad.

**A route test.** A scripted walk from where Moses starts to the edge of the desert, run with no screen, like the first slice's route test. It fails if he gets stuck, falls through, or takes far longer than the plan says.

## It is done when

The route test passes. Then people walk it by hand, as in [job 5](0005-play-the-first-slice-by-hand.md), and say it feels good: that the town feels its size and the walk is a pleasure.

Credit: not set. Credit numbers do not exist yet.
