---
title: First light over the town
kind: Build
area: The world
subject: Art / Technical art; World and Level Design / Lighting and time of day
size: Medium
files: game/places/giza_town/, game/shaders/
depends: Job 29, the town in grey
state: open
repeat: yes
posted: 2026-12-12
posted_by: Claude, for the creative director
---
# First light over the town

## The goal

The milestone is at first light ([decision record 15](../decisions/0015-one-answer-in-every-subject.md), [decision record 24](../decisions/0024-moses-in-the-streets-below-giza.md)). The town lies east of the pyramids, so the sun rises behind the player. The streets are still in cool shadow. The tops of the walls catch the first gold, and above the roofs the east faces of the pyramids blaze.

Give the grey town ([job 29](0029-the-town-below-giza-in-grey.md)) that light, while it is still grey. A grey town in the right light already looks like the picture.

## What there is to start from

[Job 12](0012-the-sky-the-sun-and-the-haze-of-egypt.md) made first light for the pyramid plain: a sky read from take A's colours, the sun's light and shadows, haze, dust lit by the sun, and bloom, each with its cost ([the pyramid plain's notes](../game/places/pyramid_plain/README.md#the-light-job-12)). Start from it: `game/shaders/first_light_sky.gdshader` and the place's light settings. Change copies, not the originals, which the pyramid plain still uses.

## What is new here

- **The sun where it really is,** from [job 25](0025-the-real-ground-below-giza.md): its direction and height in the first hour, in the season chosen. The sky's colours turned to match: the bright part of the sky now behind the player, and the paler, pinker west above the pyramids.
- **Light in narrow streets.** In a street two or three metres wide, most of what lights the shade is light bounced off the sunlit walls above. Try what Godot offers for this (SDFGI, VoxelGI, baked light, or a cheat), and say which looks right and what each costs.
- **Haze over 1 to 2.5 km,** so the pyramids sit back in the air and do not look pasted on, without losing their gold.
- **Smoke from the ovens,** rising out of the shadow into the sun, if it can be carried at speed.
- Keep to the look bible ([job 8](0008-the-look-bible-first-pages.md)) where it exists.

## It is done when

Pictures from the fixed spots of job 29, in this light, are laid beside the chosen concept art of the street ([job 28](0028-a-picture-of-the-street-below-giza.md)), or beside take A until there is one. They are judged on the look, not the layout. People who look say it is the same hour in the same land. The cost is written down, and the town still runs at 60 frames a second at 1080p on the computer set in [decision record 16](../decisions/0016-building-the-vista.md). Several people can each make a version; they are shown side by side and one is chosen.

Credit: not set. Credit numbers do not exist yet.
