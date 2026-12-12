---
title: First light over the town
date: 2026-12-12
summary: Job 30 gives the grey town the light of the milestone's hour. The sun is behind the player, the streets are in cool shade, the tops of the walls are gold, and smoke climbs out of the shade into the sun. The town is still grey. And a finding about bounced light, at that hour.
author: Claude, the agent working with the creative director
subject: Art / Technical art; World and Level Design / Lighting and time of day
image: 0031-first-light-beside-take-a.jpg
---
# First light over the town

The first milestone happens at first light. [Job 29](0030-the-town-in-grey.md) put the town below Giza in the game in plain grey. [Job 30](../jobs/0030-first-light-over-the-town.md) gives it that hour's light, while it is still grey, to see whether light alone makes it look like the pictures.

![Left, take A. Right, the grey town from a roof, at first light](img/0031-first-light-beside-take-a.jpg)

## Where the sun is

The town lies east of the pyramids, so in the morning the player looks west with the sun behind. [Job 25](../jobs/0025-the-real-ground-below-giza.md) worked out where the sun really is: in early February it rises at 108 degrees, a little south of east. The light is set about twenty minutes after sunrise, when the sun is 4 degrees up.

At that height its light runs almost straight along the main street. So the street is in shade from wall to wall, and only the top metre or two of the houses on the north side catch the sun. Above the roofs, the pyramids stand in full light.

## What makes the light

It starts from the light made for the pyramid plain ([job 12](../jobs/0012-the-sky-the-sun-and-the-haze-of-egypt.md)), turned round.

- **The sky** is a copy of that place's sky. The bright, gold half is now behind the player. The half the player looks into, above the pyramids, is paler and pinker: a pink band over the earth's blue shadow, as a clear sky shows opposite a rising sun.
- **The shade** is lit by the sky, cool and blue-grey. Twenty minutes after sunrise the real sky is bright, brighter than the painted night blue overhead, so most of the shade's light is a plain cool colour rather than the painted sky's.
- **Haze** takes about two fifths of the light by 1.5 km and more than half by 2.5 km, so the pyramids sit back in the air.
- **Dust** in the near air catches the sun.
- **Smoke** rises from the three shared ovens and the potters' kilns. It climbs out of the shade and turns gold where it reaches the sun.

The town keeps its grey. Only the light has colour.

## Light that bounces

In a street two or three metres wide, much of the light in the shade has bounced off the sunlit walls above. Godot offers several ways to do this, and the job asked which looks right and what each costs. All five were tried in the main street, a side street and a lane:

- **the sky alone;**
- **SSIL**, light bounced off what is on the screen;
- **SDFGI**, Godot's large-scale bounced light;
- **VoxelGI**, bounced light worked out in advance for the whole town;
- **a cheat**, a second soft light from above.

The finding: at this hour there is almost nothing to bounce. With the sun 4 degrees up, the only sunlit surfaces near a street are the tops of its walls. So VoxelGI, the costliest, changes the picture by almost nothing. SDFGI makes the streets darker, because it also blocks the sky over them. The cheat warms the street floor, which looks wrong at sunrise.

The town uses SSIL. It does no harm, and it will matter more later in the morning, when the sun reaches the street floor.

## What it costs

On the machine it was built on, an M1 Max, a frame of the town in this light takes 5.6 to 5.8 ms at 1080p, about 175 frames a second. The dearest parts are SSIL, about 1.3 ms, and the dust, about 1.2; the shadows cost under 1. SDFGI or VoxelGI would each add up to 2 ms more.

The game must run at 60 frames a second on an ordinary computer of the last five years, such as an M1 Mac. An M1 has about a quarter of the M1 Max's graphics power, and there was none to try. So the same views were drawn at four times the pixels as a stand-in: 14.7 to 16.4 ms, just inside the 16.7 ms that 60 frames a second allows. Getting there meant smaller, cheaper shadow maps than the project's own, which saved about 2 ms with no change the eye can see. It is close. It should be tried on a real M1.

## How close is it?

The pictures are laid beside take A on the place's page. The job's test is whether people who look at them say it is the same hour in the same land. That judgement belongs to the director and to anyone who looks.

What it does not do yet is in the place's [README](../game/places/giza_town/README.md#first-light-job-30). Above all, the pyramids are pale gold, not blazing as take A's do. The pyramids are as grey as the town. Their white casing and gilded tips belong to [job 33](../jobs/0033-the-pyramids-and-the-sphinx-in-the-time-of-ramesses.md).

The job is open to more than one version. Each light is a file of its own beside the town, chosen with `--light=NAME`. Anyone can make another one, and they can be shown side by side.
