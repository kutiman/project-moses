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
godot --path game -- --place=giza_town --shots=DIR                  save the pictures and the numbers
godot --path game -- --place=giza_town --cost                       time a frame at five spots, each part of the light on and off
godot --path game -- --place=giza_town --cost --cost-scale=2        the same at four times the pixels: a stand-in for a weaker card
godot --headless --path game -- --place=giza_town --walk-test       walk the whole way and test the edges

--light=first      job 30's first light (the default)          --light=plain   job 29's plain light
--bounce=ssil      how the shade in the streets is lit: none, ssil (the default), sdfgi, voxelgi or fill
```

![Take A beside the town from a roof, at first light](../../../art/giza-town-first-light/beside-take-a-from-the-roof.jpg)

## What it is built from

Nothing in `place.gd` is placed by hand. It reads three files in [world/giza-town/](../../../world/giza-town/), so a correction there moves the thing here:

- **`height.png`**, job 25's ground: 8 m a pixel, heights above the sea. It is used as it is for the plateau and the desert. The valley floor in it is already at its ancient level, 15.5 m.
- **`monuments.json`**, job 25's monuments. The three pyramids and the queens' pyramids are plain four-sided pyramids, at their size, height and turn. The temples are boxes at their size; where the file gives no height, they are 6 m (a guess). The causeways are raised ways 3 m high. The Sphinx is three boxes (body, head and paws) in a hollow cut 8 m round it. The size of that hollow is a guess: job 25 leaves it to this job.
- **`plan.json`**, job 27's plan: the mound, the canal, the ditches and the road on its dyke, the 402 houses, the courts and the things of the street. Each house is a box at its true height above the street, with a parapet round its roof and a dark slab for its door. The house the plan marks `climb: true` has a stair of 30 steps of 0.2 m up to its roof, and a gap in its parapet where the stair arrives. The things are plain shapes at their size: wells, ovens, granary bins, kilns, stalls, troughs, boats and trees.

Moses is the shared shepherd figure (job 14's figure is not in the game yet), scaled to 1.8 m. He walks at 1.3 m a second, a walking pace, and hurries at 4 with Shift. The town has its own walker, [walker.gd](walker.gd), so that the shared player stays as it is for the first slice. The walker keeps Moses on the mound, the road and the forecourt. He cannot climb more than a 0.45 m step, so the houses, the canal, the ditches and the fields' edge all stop him. The camera follows over his shoulder and pulls in so it is never inside a wall.

The light is [job 30's first light](#first-light-job-30). Job 29's plain light is still there with `--light=plain`: a sun at 108 degrees and 5 degrees up, with an even light in the shade so the shapes read. The numbers in job 29's sections below were measured in that light.

It builds in about 0.7 seconds.

## The pictures

Job 29's pictures, in the plain light, are in [art/giza-town-grey/](../../../art/giza-town-grey/); job 30's, at first light, are in [art/giza-town-first-light/](../../../art/giza-town-first-light/). Each is level, 60 degrees across at 16:9, from a person's eye, 1.6 m up. They look along the main street (bearing 273) unless the caption says otherwise.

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

## What it costs (job 29, plain light)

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

## First light (job 30)

The town in the light of the milestone's hour ([job 30](../../../jobs/0030-first-light-over-the-town.md)), while it is still grey. The light is [light_first.gd](light_first.gd); the pictures are in [art/giza-town-first-light/](../../../art/giza-town-first-light/), four of them beside take A.

![The main street at first light](../../../art/giza-town-first-light/the-main-street.jpg)

**The hour.** The sun is at 108 degrees and 4 degrees up: early February, about twenty minutes after sunrise (job 25). The town lies east of the pyramids, so the sun is behind the player. Its light runs almost straight along the main street, 15 degrees off its line. The street floor is in shade from wall to wall, and only the top metre or two of the north side's fronts catch the sun. On the roofs and out on the road everything is lit, and the pyramids stand in full sun.

**What makes it.** It starts from the pyramid plain's light (job 12) and changes copies, not the originals:

- **The sky** is `shaders/town_first_light_sky.gdshader`, a copy of `first_light_sky.gdshader`. The gold burn is behind the player now. The half the player looks into is paler and pinker: a pink band over the earth's blue shadow, lower and wider than before. The sky overhead is a deep blue, not night, and only a few stars remain. The painted plate of take A is gone.
- **The sun's light** is warm gold, (1.0, 0.74, 0.5) at 2.3. Its shadows reach 2.6 km, past the pyramids. The shadow maps are 4096 pixels with a medium filter, not the project's 8192 with an ultra one: on a card a quarter as strong, that saves about 2 ms a frame, and the shadows in the pictures are still sharp.
- **The shade** is lit by the sky. The sky shader is painted night blue overhead, as take A is, but twenty minutes after sunrise the real sky is bright. So 70% of the shade's light is a plain cool blue-grey, (0.46, 0.46, 0.55), and 30% comes from the painted sky.
- **Haze** takes about two fifths of the light by 1.5 km and more than half by 2.5 km. It is a pale warm grey, mixed a third of the way toward the sky behind each thing, so the pyramids sit back in the air and turn neither grey nor mauve. There is a little more of it low over the fields.
- **Dust** in the nearest 300 m catches the sun above the roofs.
- **Bloom** on the brightest faces, and **ambient occlusion** in the corners.
- **Smoke** rises from the three shared ovens and the two potters' kilns. Each plume is 140 to 180 soft puffs that grow as they rise and lean south on a breath of north wind. The puffs are lit like everything else, so they are dark in the street's shade and turn gold where they climb into the sun.

It keeps to the first-light points of the look guide's draft ([job 8](../../../jobs/0008-the-look-bible-first-pages.md), in [its open change](https://github.com/kutiman/project-moses/pull/44)): the street still in cool shade, the first warm light only on the wall tops with a strip of shaded wall below, a thin plume of oven smoke, and dust softening the plateau against the sky. The street's own concept art ([job 28](../../../jobs/0028-a-picture-of-the-street-below-giza.md)) is not painted yet, so the pictures are laid beside take A.

**Light in the narrow streets.** The job asked which of Godot's ways of bouncing light looks right in a street two or three metres wide, and what each costs. All five were tried in the main street, the north street (4 m) and a lane (1.2 m); see [the five side by side](../../../art/giza-town-first-light/streets-lit-five-ways.jpg).

- **The sky alone.** Cool, even shade. It reads well.
- **SSIL**, screen-space indirect light (the default). It is almost the same, with a faint warmth on walls that face a lit wall.
- **SDFGI**: far darker. It blocks the sky over the street as well as bouncing light, and at this hour there is too little sunlight in the street to make up for it. The lanes go black.
- **VoxelGI**, baked over the town when the place is built (about 1.5 s). It made no visible difference. It bakes ordinary meshes only, and the houses are MultiMeshes, so the bake is given a merged copy of them; even so, it found next to nothing to bounce.
- **A cheat**: a second soft warm light from high on the far side, with no shadows. It warms the street floor, which looks wrong at sunrise: a pink floor under blue walls.

The finding: with the sun 4 degrees up, the only sunlit surfaces near a street are the tops of its walls, so there is almost nothing to bounce. What lights the shade at this hour is the sky. SSIL stays: it costs about 1.3 ms a frame, and it will matter later in the morning, when the sun reaches the street floor. SDFGI and VoxelGI cost up to 2 ms more than SSIL and are not worth it here.

**What it costs.** These are times per frame at 1920 by 1080 on an Apple M1 Max, with vsync off. Each is the average of 120 frames after the view settles (90, for SDFGI). A part's cost is what turning it off saves. Godot cannot time the graphics card alone on Metal, so these are whole frames.

| | the main street | the north street | the roof | the west edge |
|---|---|---|---|---|
| **Everything** (ms a frame) | **5.8** | **5.8** | **5.6** | **5.7** |
| frames a second | 173 | 173 | 179 | 174 |
| what the shadows cost | +0.8 | +0.4 | +0.5 | +0.6 |
| what the haze cost | +0.1 | +0.0 | +0.2 | +0.0 |
| what the dust cost | +1.1 | +1.3 | +1.2 | +1.3 |
| what the glow cost | +0.2 | +0.3 | +0.6 | +0.2 |
| what the ssao cost | +0.2 | +0.3 | +0.7 | +0.1 |
| what the smoke cost | -0.3 | -0.2 | +0.3 | +0.0 |
| with none of the six | stalled* | 3.9 | 3.7 | 3.9 |
| streets lit by none instead of SSIL | -1.0 | -1.6 | -1.5 | -1.2 |
| streets lit by sdfgi instead of SSIL | +2.0 | +1.0 | +0.7 | +1.0 |
| streets lit by voxelgi instead of SSIL | +2.2 | +0.8 | +0.1 | +0.5 |
| streets lit by fill instead of SSIL | -0.8 | -1.3 | -1.1 | -0.8 |
| triangles drawn, millions | 3.13 | 3.11 | 3.10 | 3.08 |
| draw calls | 186 | 189 | 185 | 163 |

\* The machine paused during that measurement (120 frames took 23 seconds); the other three spots give 3.7 to 3.9 ms. The smoke's cost is within the noise, about 0.3 ms either way. The view behind Moses is left out of both tables: it was measured with a figure and camera that are not part of this change.

The target is 60 frames a second at 1080p on a mid-range computer of the last five years: a gaming PC around an RTX 2060, or an Apple M1 Mac ([decision record 16](../../../decisions/0016-building-the-vista.md)). An M1 has about a quarter of the M1 Max's graphics power, and there was no M1 to try. As a stand-in, the same views were drawn at twice the width and height, four times the pixels, on the M1 Max (`--cost-scale=2`):

| At four times the pixels | the main street | the north street | the roof | the west edge |
|---|---|---|---|---|
| **Everything** (ms a frame) | **16.4** | **15.2** | **14.7** | **15.2** |
| frames a second | 61 | 66 | 68 | 66 |
| what the shadows cost | +2.0 | +1.5 | +1.5 | +1.5 |
| what the dust costs | +1.5 | +0.7 | +1.5 | +1.4 |

So on an M1 the town should hold 60 frames a second, but only just: the main street takes 16.4 ms against the 16.7 ms that 60 frames a second allows. The shadow maps do not grow with the pixels, so the stand-in flatters the shadows a little. An RTX 2060 has about three fifths of the M1 Max's power and should be comfortable. Neither has been tried on the machine itself. If a weaker card falls short, turn off the dust first: it saves 0.7 to 1.5 ms there, and the view barely changes.

**What it does not do yet.**

- **The pyramids are pale gold, not blazing.** They are as grey as the town, and the haze pales them further. Take A's white casing and gilded tips belong to [job 33](../../../jobs/0033-the-pyramids-and-the-sphinx-in-the-time-of-ramesses.md). The light is ready for them.
- **No shafts of light.** The sun along the main street would cut rays through the dust over the roofs, as take A has over its town. At this thickness the dust shows the light but not the rays.
- **The doors are black.** A door is a dark slab, not an opening, so nothing inside catches light.
- **The lanes are as bright as the main street.** In a real 1.2 m lane, less sky reaches the floor. The ambient occlusion here works in screen space and does not see that. SDFGI does, but too strongly.
- **It is untested in a browser.** There, Godot's simpler renderer has no volumetric dust, no SSIL and no ambient occlusion.

## How it was made

`place.gd` reads the files, builds the ground in three meshes, and lays out the monuments, the houses and the things. The finest mesh covers the town at 1 m a vertex, a second the road, and the coarsest runs from the desert to the horizon at 8 m. One function, `solid_top`, gives the top of whatever stands at a point: the ground, a house, a temple or a pyramid. The walker stands on it, the camera keeps above it, and the pyramid measures trace over it, so what Moses walks on, what the camera avoids and what the numbers count are the same thing.

One correction to job 27's plan came out of building it. A market stall stood exactly where Moses starts. The stalls now leave the middle of the landing clear (`make_plan.py`; nothing else in the plan moved).
