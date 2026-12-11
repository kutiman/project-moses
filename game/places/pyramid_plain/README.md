---
title: The pyramid plain
vision: art/key-pictures/moses-before-the-pyramid-a-first-light.jpg
summary: The place of take A, *First light*: a rock above the river plain at sunrise, a ford, and the pyramid two kilometres away. The first place of the game to be built, traced from the painting. Set aside by decision record 24 for a town below Giza at true scale; kept as a study.
jobs: 7, 11, 12, 15, 19, 20
---
# The pyramid plain

**Set aside on 2026-12-12.** Since [decision record 24](../../../decisions/0024-moses-in-the-streets-below-giza.md) the first milestone is a town below Giza, at true scale, built from the real ground. This place stays in the game and can still be walked, as a study: what it found about light, haze, dust and their cost carries over to the town ([job 30](../../../jobs/0030-first-light-over-the-town.md)). It is not built further.

The place of the key picture, take A, *First light*, built from plain grey shapes to find out whether it works at its true size ([job 11](../../../jobs/0011-the-pyramid-plain-in-grey.md)). It does not touch the first slice.

```
godot --path game -- --place=pyramid_plain                 walk it
godot --path game -- --place=pyramid_plain --view          the picture's view
godot --path game -- --place=pyramid_plain --shots=DIR     save six pictures and the numbers
godot --path game -- --place=pyramid_plain --pyramid=146   another pyramid height, in metres
godot --path game -- --place=pyramid_plain --cost          time each part of the light
```

![Take A beside the grey place, with a 230-metre pyramid](../../../art/pyramid-plain-grey/take-a-beside-grey-230.jpg)

## How it was made

The place was not drawn by eye. A camera was matched to take A: 60 degrees across, tilted 3.6 degrees down so the horizon falls where the painting's does, standing 2.1 metres above the rock. Each thing in the painting (the river's bends, the towns, the boats, the sun, Moses' feet, the tip and base of the pyramid) is written in `place.gd` as the pixel where the painting shows it, and is traced back from the camera onto the ground. So the grey view lines up with the painting by construction, and what we learn is how big the world has to be for the painting to look the way it does.

The one free choice is the height of the rock: 90 metres above the river plain. A higher rock spreads the whole plain out; a lower one pulls it in.

## The numbers that worked

The default is a pyramid 230 metres high. The question was to try the real size, and larger.

| Pyramid height | Side | Distance from the eye | Its plateau above the river | Walk from Moses to its foot |
|---|---|---|---|---|
| 146 m (Giza's largest) | 229 m | 804 m | 67 m | 1,664 m: 9 minutes walking, 5 running |
| **230 m** | **361 m** | **1,266 m** | **52 m** | **2,042 m: 11 minutes walking, 6 running** |
| 300 m | 471 m | 1,652 m | 40 m | 2,363 m: 13 minutes walking, 7 running |

All three fit the painting exactly, because a pyramid twice as tall and twice as far looks the same. What changes is everything around it:

- **At 146 m**, the true size, the pyramid stands only 800 metres away, and its plateau has to rise 67 metres above the river to sit where the painting puts its base. Its desert then spreads across the river plain and swallows the near town: the land the painting shows below the cliff is not there.
- **At 230 m** the plateau is a gentle 52 metres, the river and both towns have room, and the walk comes to about two kilometres, the length record 14 asked for. This is the one to build to.
- **At 300 m** the pyramid drifts into the haze and the walk starts to feel like a chore.

Other measures, the same at every size:

- Moses stands 8 metres in front of the eye, at the edge of the rock.
- The river is about 550 metres away where it is broad, and the ford is 640 metres away.
- The sun is 1.7 degrees above the horizon, just to the right of the pyramid, so the near faces are lit from behind. That is the painting's light, and it is what job 12 has to make beautiful.

## What can be seen from the rock, and what hides what

- From the rock, the whole way to the pyramid can be seen: down the spur, across the plain, over the ford, up onto the plateau. Nothing on the way is hidden, which is good for a first goal.
- The near town lies right under the cliff, so from the rock you look down onto its roofs, as in the painting.
- From the ford, the plateau's lip hides the pyramid's base, so it rises out of the land as you climb. That is also worth keeping.
- The painting's far town at the river's bend is about 3 km away and reads only as a smudge. It could move closer.

## What is rough

- The way down from the rock is a plain ramp on its left side. It needs to become a path.
- The cliff is a sheer wall with noise on it, not rock.
- The palms are lollipops, the houses are boxes, and Moses is the placeholder shepherd.

## The light (job 12)

![Take A beside the grey place in the light of first light](../../../art/pyramid-plain-light/take-a-beside-first-light.jpg)

The place stays grey. The light comes from:

- **A new sky**, `game/shaders/first_light_sky.gdshader`. It is a sibling of the first slice's dusk sky (`sky.gdshader`), which it leaves untouched, because that sky's sun has already set and this one's has just risen. The colours were read off take A's pixels. Going up from the horizon it runs from dusty mauve to lavender to night blue. It has a tight cream-and-gold burn around the sun, long low clouds that are gold only near the sun, the last stars overhead, and opposite the sun a pink band over the earth's blue shadow.
- **The sun's light**, raised 4 degrees above the sun's disc (`LIGHT_LIFT`). The disc stays where the painting has it, 1.7 degrees up. At that height its light would only graze the plain, and the 52-metre rise the pyramid stands on would throw everything in front of it into shadow. The painting cheats the same way.
- **Shadows** across the whole plain, out to 6 km. The pyramid's shadow is now the strongest shape in the view: a long wedge that reaches the ford, so the player crosses the river in shade and climbs out into the sun.
- **Haze**: far things take the colour of the sky behind them, warm towards the sun and mauve away from it, with extra haze low over the river plain.
- **Dust**: volumetric fog in the nearest 900 metres, lit by the sun and cut by shadows.
- **Bloom** around the sun.
- **The river** is a grey mirror, so it carries the sky's colour.

To measure the match, `compare.js` (not kept in the repository) reads the brightness of 48 points in the painting and in the render. The mean difference fell from 0.22 at the first try to 0.11.

What still differs:

- **The pyramid's face.** The painting lights the face we see from our own side, as if the sun were behind us, while it also puts the sun behind the pyramid. The engine can't do both, so in the engine the face is lit only by the sky and the haze. Gold on the capstone, a later job, can give some of it back.
- **Shafts of light.** The painting has rays falling through the dust onto the town. At this thickness the dust shows the light but not the rays. Thicker dust shows rays but washes out the view.
- **The river's glitter.** The painting's river is a band of gold. Here the river is a dull mirror. A water shader can fix that.

What it costs, from `godot --path game -- --place=pyramid_plain --cost`. These are times per frame at the painting's view, with vsync off, on an M1 Max laptop:

| | 1600×900 | 1920×1080 |
|---|---|---|
| everything | 4.7 ms (213 fps) | 5.5 ms (181 fps) |
| without shadows | 3.7 ms | 3.8 ms |
| without dust | 3.8 ms | 4.3 ms |
| without bloom | 4.5 ms | 5.2 ms |
| without ambient occlusion | 4.3 ms | 5.0 ms |
| without haze | 4.6 ms | 5.4 ms |
| none of them | 3.9 ms | 3.7 ms |

Shadows and dust cost the most, and all of it is cheap on this machine. A slower computer from the last five years should still run well above 60 frames a second, but that is untested. In a browser, Godot uses its simpler Compatibility renderer, which has no volumetric fog and no ambient occlusion: the dust would be lost, and the sky, haze, shadows and probably the bloom would stay. That has not been tried yet.

![Six views](../../../art/pyramid-plain-grey/behind-moses-230.jpg)

More views are in [`art/pyramid-plain-grey/`](../../../art/pyramid-plain-grey/): the painting's view at each of the three sizes, at the ford, at the foot of the pyramid, and looking back to the rock.

## The painted far land

Light alone did not make the place look like take A. So the game now lays the painting itself onto its land, as a projector would, from the exact spot it was painted from: 2.1 metres above the rock, looking 3.6 degrees down, 60 degrees across.

- **The matte** (`shaders/matte.gdshader`). Beyond 150 metres from the eye, fully from 260, the land, the river and the pyramid show the painting instead of their own colour. A surface the eye could not see in the painting (the back of a dune, the far side of the pyramid) keeps its own colour: a march through a height map of the land finds those, and the pyramid is tested as a shape.
- **Colours that arrive unchanged** (`shaders/painted.gdshaderinc`). The engine's tone-mapping would change the painting's colours, so the shader undoes it first, exactly to within one step in 255.
- **The pyramid fitted to the painting.** Its position, base, size and turn were solved from the painting's tip and three corners: 230 m high, 331 m a side, turned 51 degrees, 1,257 m from the rock, 5 pixels off.
- **The sky** shows the painting within its frame, by direction, so it holds from anywhere on the plain.
- **The plate** is `assets/matte/take-a-wide.jpg`: take A with Moses painted out, widened to 72 degrees across. Both by Nano Banana 3; the words are in [`art/key-pictures/`](../../../art/key-pictures/README.md).

`--no-matte` gives the place without the painting.

![Take A's clean plate, and the game's view from the rock](../../../art/pyramid-plain-matte/clean-plate-beside-the-game.jpg)

From the rock the view differs from the painting by 0.025 in mean brightness, against 0.11 with light alone. More views are in [`art/pyramid-plain-matte/`](../../../art/pyramid-plain-matte/).

What it cannot do:

- **It holds only from the rock.** One step back and you see past the painting's edges; it hangs in the air like a picture in a frame. Down on the plain the painting smears across the land at the ford and at the pyramid's foot.
- **The near half is still grey.** Nothing within 150 metres is painted. Jobs 13 and 14 make the surfaces and the figure.
- **More painting is wanted**, from someone with a strong picture tool: take A wider on every side ([job 19](../../../jobs/0019-take-a-wider-on-every-side.md)) and the sky all round ([job 20](../../../jobs/0020-the-sky-all-round-from-take-a.md)). A 360-degree sky made from words alone was tried and set aside: its warm clouds climbed where take A is night blue, and the join showed.
