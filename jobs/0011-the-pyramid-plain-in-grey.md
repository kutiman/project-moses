---
title: The pyramid plain in grey
kind: Build
area: The world
subject: World and Level Design / Level layout and blockouts
size: Medium
files: game/places/pyramid_plain/
depends: Job 6, a key picture chosen. Job 7 helps but need not be finished
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# The pyramid plain in grey

**Set aside on 2026-12-12.** Since [decision record 24](../decisions/0024-moses-in-the-streets-below-giza.md) the first milestone is a town below Giza at true scale, not the pyramid plain. The place this job built stays in the game, and can still be walked, as a study. The town is built in grey by [job 29](0029-the-town-below-giza-in-grey.md).

## The goal

Before anything is made beautiful, find out whether the place works at its true size. Build the place of the key picture ([job 6](0006-the-key-picture-moses-before-the-pyramid.md)) out of plain grey shapes, with no textures at all, and stand in it.

## What to do

- A new scene in Godot under `game/places/pyramid_plain/`. It does not touch the first slice.
- The ground: the high ledge, the drop, the plain, the bed of the river. Rough shapes are enough.
- The pyramid at a real size. The largest of the old pyramids is about 230 metres along each side and about 146 metres high. Try that, and try larger.
- Grey boxes for the city and for whatever the chosen picture puts on the plain.
- A grey figure the height of a man on the ledge, and the existing player to walk with.
- A camera fixed where the key picture's eye is, so that the grey view and the picture can be laid side by side.

## What to find out

- How far away the pyramid must stand, and how large it must be, to look as it does in the picture. A painting cheats with distance; the engine cannot.
- How long it takes to walk from the ledge to the foot of the pyramid, and whether that is a journey or a chore.
- What the player can see from the ledge, and what hides what.

## It is done when

The scene runs, a picture from the fixed camera is laid beside the key picture, and a short note, `game/places/pyramid_plain/README.md`, gives the sizes and distances that worked. Those numbers are what every later job builds to.

Credit: not set. Credit numbers do not exist yet.
