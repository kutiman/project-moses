# The pyramid plain, in grey

The place of the key picture, take A, *First light*, built from plain grey shapes to find out whether it works at its true size ([job 11](../../../jobs/0011-the-pyramid-plain-in-grey.md)). It does not touch the first slice.

```
godot --path game -- --place=pyramid_plain                 walk it
godot --path game -- --place=pyramid_plain --view          the picture's view
godot --path game -- --place=pyramid_plain --shots=DIR     save six pictures and the numbers
godot --path game -- --place=pyramid_plain --pyramid=146   another pyramid height, in metres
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
- The sky is Godot's built-in sky. Job 12 replaces it.

![Six views](../../../art/pyramid-plain-grey/behind-moses-230.jpg)

More views are in [`art/pyramid-plain-grey/`](../../../art/pyramid-plain-grey/): the painting's view at each of the three sizes, at the ford, at the foot of the pyramid, and looking back to the rock.
