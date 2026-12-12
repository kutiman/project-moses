---
title: The town below Giza in grey, at true size
kind: Build
area: The world
subject: World and Level Design / Level layout and blockouts
size: Large
files: game/places/giza_town/
depends: Job 25, the real ground. Job 27's plan for the town; the plateau and the pyramids can start without it
state: open
posted: 2026-12-12
posted_by: Claude, for the creative director
---
# The town below Giza in grey, at true size

## The goal

Before anything is made beautiful, find out whether the town works at its true size, with the pyramids where they really stand. Build it out of plain grey shapes, with no textures at all, and walk through it.

This takes the place of [job 11](0011-the-pyramid-plain-in-grey.md) for the new milestone ([decision record 24](../decisions/0024-moses-in-the-streets-below-giza.md)). Job 11 fitted the land to a painting. This one fits it to the ground.

## What to do

- A new place in Godot, `game/places/giza_town/`, run with `godot --path game -- --place=giza_town`. It does not touch the pyramid plain or the first slice. Follow the pyramid plain's pattern for its options (`--shots=DIR`, `--cost`).
- **The ground:** the plateau and the desert from [job 25](0025-the-real-ground-below-giza.md)'s height map, and the valley floor at its ancient level. Fields and canals as flat shapes.
- **The monuments:** the three great pyramids, the queens' pyramids, the Sphinx and the temples, as plain shapes, at the sizes and places in job 25's `monuments.json`. Read them from the file, so a correction there moves them here.
- **The town:** at the Sphinx road, the spot the creative director chose (the `town` entry in job 25's `monuments.json`). The streets and blocks of [job 27](0027-the-towns-plan-and-everything-the-street-holds.md)'s plan, as grey boxes at their true heights: walls, doorways, roofs with their parapets, stairs to a roof. Read them from its `world/giza-town/plan.json`, so that a change to the plan moves them here. One roof the player can climb to see over the town: the plan marks it. The canal, the ditches and the road to the Sphinx as plain shapes, and water that stops the player ([job 38](0038-the-fields-the-canal-and-the-road.md) makes them well).
- **Moses:** the figure of [job 14](0014-a-figure-of-moses-seen-from-behind.md) if it is in the game by then, or the existing shepherd scaled to 1.8 m. A simple camera that follows him; [job 36](0036-walking-him-through-the-streets.md) makes it good.
- **Plain light:** a sun at the true direction for first light from job 25, so that shadows can be judged. [Job 30](0030-first-light-over-the-town.md) makes the light.

## What to measure

Write it in the place's `README.md`, as the pyramid plain's README does:

- Pictures from fixed spots: where Moses starts, along the main street, where the view opens, from the roof, at the edge of the desert, and from above.
- At each spot, how high each pyramid stands in a 60-degree view, and whether it can be seen at all.
- The walk from start to the desert's edge: its length, and the time at a walking pace.
- What the place costs per frame, and how many objects and triangles are in view.
- What does not work yet, and what it needs.

## It is done when

The whole way can be walked from the start to the edge of the desert without falling through the ground or getting stuck. The pictures and the numbers are on the Hub. The creative director says the scale reads: that it feels like a real town under real pyramids.

Credit: not set. Credit numbers do not exist yet.
