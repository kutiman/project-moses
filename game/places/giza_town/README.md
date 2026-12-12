---
title: The town below Giza
summary: An invented town of about 1250 BC on the valley floor below Giza, on the Sphinx road, built at its true size on the real ground, with the pyramids where they really stand. The first milestone's place (decision record 24).
jobs: 29, 30, 31, 32, 33, 34, 35, 36, 37, 38
---
# The town below Giza

The town of [job 27's plan](../../../world/giza-town/kit-list.md), on the real ground of [job 25](../../../world/giza-town/ground.md), with the pyramids, the Sphinx and the temples where they stand. Everything here is built from plain grey shapes at true size, to find out whether the town works before anything is made beautiful ([job 29](../../../jobs/0029-the-town-below-giza-in-grey.md)). It does not touch the pyramid plain or the first slice.

```
godot --path game -- --place=giza_town                              walk it (W A S D, the mouse; Shift to hurry)
godot --path game -- --place=giza_town --view                       stand at the landing, looking up the street
godot --path game -- --place=giza_town --shots=DIR                  save eleven pictures and the numbers
godot --path game -- --place=giza_town --cost                       time a frame at four spots
godot --headless --path game -- --place=giza_town --walk-test       walk the whole way and test the edges
```

![The main street, looking west to Khafre's pyramid](../../../art/giza-town-grey/the-main-street.jpg)

## What it is built from

Nothing in `place.gd` is placed by hand. It reads three files in [world/giza-town/](../../../world/giza-town/), so a correction there moves the thing here:

- **`height.png`**, job 25's ground: 8 m a pixel, heights above the sea. It is used as it is for the plateau and the desert. The valley floor in it is already at its ancient level, 15.5 m.
- **`monuments.json`**, job 25's monuments. The three pyramids and the queens' pyramids are plain four-sided pyramids, at their size, height and turn. The temples are boxes at their size; where the file gives no height, they are 6 m (a guess). The causeways are raised ways 3 m high. The Sphinx is three boxes (body, head and paws) in a hollow cut 8 m round it. The size of that hollow is a guess: job 25 leaves it to this job.
- **`plan.json`**, job 27's plan: the mound, the canal, the ditches and the road on its dyke, the 402 houses, the courts and the things of the street. Each house is a box at its true height above the street, with a parapet round its roof and a dark slab for its door. The house the plan marks `climb: true` has a stair of 30 steps of 0.2 m up to its roof, and a gap in its parapet where the stair arrives. The things are plain shapes at their size: wells, ovens, granary bins, kilns, stalls, troughs, boats and trees.

Moses is the shared shepherd figure (job 14's figure is not in the game yet), scaled to 1.8 m. He walks at 1.3 m a second, a walking pace, and hurries at 4 with Shift. The town has its own walker, [walker.gd](walker.gd), so that the shared player stays as it is for the first slice. The walker keeps Moses on the mound, the road and the forecourt. He cannot climb more than a 0.45 m step, so the houses, the canal, the ditches and the fields' edge all stop him. The camera follows over his shoulder and pulls in so it is never inside a wall.

The light is plain: a sun at 108 degrees and 5 degrees up, which job 25 gives for early February, about 25 minutes after sunrise, with an even light in the shade so the shapes read. [Job 30](../../../jobs/0030-first-light-over-the-town.md) makes the real light.

It builds in about 0.7 seconds.

## The pictures

The pictures are in [art/giza-town-grey/](../../../art/giza-town-grey/). Each is level, 60 degrees across at 16:9, from a person's eye, 1.6 m up. They look along the main street (bearing 273) unless the caption says otherwise.

## How high the pyramids stand

At each spot, how many degrees of each pyramid show above whatever is in front of it, and how much of a 60-degree picture's height that is, as if you turned to face it. The game finds this by tracing lines from the eye to the pyramid's near face, over the ground, the houses and the monuments.

| Spot | Khufu | Khafre | Menkaure |
|---|---|---|---|
| 1. The landing, where Moses starts | hidden | 4.5° (13%) | hidden |
| 2. The main street, east part | hidden | 4.7° (13%) | hidden |
| 3. The well square, where the view opens | 5.2° (15%) | 0.9° (3%) | hidden |
| 4. On the roof that can be climbed | 6.3° (18%) | 5.1° (14%) | 1.9° (5%) |
| 5. The west edge of the town | 6.1° (17%) | 5.5° (15%) | 2.0° (6%) |
| 6. Halfway along the road | 7.6° (22%) | 6.8° (19%) | 2.4° (7%) |
| 7. The temple forecourt, where the walk ends | 9.9° (29%) | hidden | hidden |

These agree with job 27's plan to within half a degree, with two exceptions:

- **The square:** the game sees a sliver of Khafre over the houses, 0.9°, where the plan saw none.
- **The forecourt:** the plan saw Khafre at 8.8° and Menkaure at 2.6°, but the game finds both hidden. The plan's check counted the ground and the houses, not the monuments. In the game, the forecourt is closed by Amenhotep II's temple 11 m to the west and the Sphinx temple 10 m to the south, and they hide both pyramids.

## The walk

The way from the landing up the main street, out along the road and into the forecourt is **907 m, 11.6 minutes at a walking pace** (1.3 m a second). 318 m of it is in the town. The walk test walks it at that pace, a thirtieth of a second at a time, with the game's own movement:

```
walk test: PASSED
  the way: 907 m in 11.6 minutes; highest point 17.5 m above the sea
  the roof: 23 m in 0.3 minutes; highest point 23.5 m above the sea
  walking north down the cross street, off the mound: held at a -80, b 96, on dry ground
  walking south down the cross street, off the mound: held at a 50, b -96, on dry ground
  walking east into the canal: held at a -186, b -1, on dry ground
  walking west off the mound, beside the road: held at a 156, b 11, on dry ground
  walking north off the road: held at a 400, b 5, on dry ground
  walking south off the road: held at a 400, b -5, on dry ground
  walking north out of the forecourt: held at a 735, b 22, on dry ground
```

Here, a is metres west along the main street and b metres north of it, in job 27's frame. Moses never left the ground, never got stuck, and was held out of the water at every edge.

## What it costs

These figures are for 1600 by 900 on an Apple M1 Max, averaged over 240 frames:

| Where | Shadows | Time a frame | Objects | Triangles | Draw calls |
|---|---|---|---|---|---|
| Behind Moses at the start | on | 3.7 ms | 226 | 3.17 million | 221 |
| | off | 3.8 ms | 64 | 0.64 million | 63 |
| The main street | on | 3.8 ms | 217 | 3.13 million | 214 |
| | off | 3.8 ms | 52 | 0.62 million | 52 |
| The roof | on | 3.8 ms | 218 | 3.14 million | 215 |
| | off | 3.8 ms | 45 | 0.62 million | 45 |
| The west edge | on | 3.8 ms | 205 | 3.11 million | 203 |
| | off | 3.9 ms | 33 | 0.59 million | 33 |

- **The town is cheap.** The 402 houses, their parapets, doors and courts are drawn as five MultiMeshes, so each kind costs one object, however many there are.
- **The ground carries most of the weight:** about 0.6 million triangles, most of them the town's ground at 1 m a vertex and the desert out to the horizon at 8 m.
- **Shadows** multiply what is drawn by about five: the sun's four shadow maps draw it all again. The frame time does not change with them, so this machine is not working hard at about 260 frames a second. A weaker machine needs measuring before shadows are called cheap.

## What does not work yet

- **The forecourt is a dead end to the eye.** The walk ends in front of the door of Amenhotep II's temple, as job 27 planned. But with the temples at their true places and guessed heights, the forecourt is a box of blank walls, and Khafre is hidden. [Job 33](../../../jobs/0033-the-pyramids-and-the-sphinx-in-the-time-of-ramesses.md) has to settle the temples' real heights and how open the forecourt was. If they stand as high as guessed, the walk should end a few metres south, where the Sphinx shows.
- **The temples are blank boxes 6 m high.** That is a guess wherever job 25 gives no height, which is true of the Sphinx temple and Khafre's and Menkaure's upper temples.
- **The Sphinx is three boxes,** and its hollow is a guess.
- **Doorways are drawn, not open.** Each door is a dark slab on a solid house. No house can be entered, and only one roof can be climbed.
- **The stair is outside.** The plan says the climbable house has its stair inside. Here it climbs against the house's east wall in the square, because the house has no inside yet.
- **The fields cannot be walked.** Moses is kept to the mound, the road and the forecourt. The water stops him because the ground he may walk ends at its edge, not because it is water.
- **The ditch round the mound shows small steps.** The town's 1 m ground grid is turned 3 degrees to the street, and the 2 m ditch catches it. The canal, on the 8 m desert ground, is jagged from above.
- **The camera** pulls in hard in the 1.2 m lanes, so Moses fills the picture there. [Job 36](../../../jobs/0036-walking-him-through-the-streets.md) makes the camera.
- **The trees** are a trunk and a ball, and the palms look like lollipops.
- **It runs from a checkout of the repository only.** It reads its files from `world/giza-town/`, outside the game's folder, so it is not in a web or exported build. Copying the three files into the game, or a step that does it at export, would fix that.

## How it was made

`place.gd` reads the files, builds the ground in three meshes, and lays out the monuments, the houses and the things. The finest mesh covers the town at 1 m a vertex, a second the road, and the coarsest runs from the desert to the horizon at 8 m. One function, `solid_top`, gives the top of whatever stands at a point: the ground, a house, a temple or a pyramid. The walker stands on it, the camera keeps above it, and the pyramid measures trace over it, so what Moses walks on, what the camera avoids and what the numbers count are the same thing.

One correction to job 27's plan came out of building it. A market stall stood exactly where Moses starts. The stalls now leave the middle of the landing clear (`make_plan.py`; nothing else in the plan moved).
