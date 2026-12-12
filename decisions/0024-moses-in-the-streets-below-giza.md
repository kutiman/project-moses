# Decision record 24: Moses in the streets below Giza, at true scale

| | |
|---|---|
| **Status** | Decided. The creative director set the goal in their own words and answered three questions from options Claude laid out: what the goal replaces, which Egypt, and where. The options and the order are Claude's; the answers are the director's. The director then chose the town's spot from the three that job 25 laid out: A, the Sphinx road. How the goal is split into jobs, and the points marked as Claude's proposal, are not confirmed point by point |
| **Subject** | Production / Roadmap and milestones; World and Level Design / World map and locations; Source and Research / Historical research; Production / Jobs and task breakdown |
| **Who decides** | The creative director |
| **Opened** | 2026-12-12 |
| **Decided** | 2026-12-12 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |
| **Shown on the Hub** | The plan, the job board and the jobs it gave rise to |

## The question

The first milestone was the walkable vista: the view of take A from the rock, walked down to the pyramid at first light ([decision record 14](0014-the-first-milestone-and-what-stands-around-it.md), [decision record 15](0015-one-answer-in-every-subject.md), [decision record 16](0016-building-the-vista.md)). The place was laid out by tracing take A ([the pyramid plain](../game/places/pyramid_plain/README.md)): a pyramid of 230 metres to fit the painting, and the painting itself laid onto the far land.

Two things since then pulled against it. Concept art sets the look, not the map ([decision record 23](0023-a-room-for-concept-art.md)). And take A puts the pyramid on the wrong bank of the Nile, which [job 23](../jobs/0023-which-ancient-egypt.md) found and [four new takes](../blog/0024-the-real-land-under-the-pyramids.md) tried to mend.

The director set a new goal:

> My goal is to have a walkable scene, in real scale, of moses going though the streets of egypt with the pyramids in its background.

## What was decided

1. **This goal is the first milestone, in place of the vista from the rock.** Moses walks through the streets of a town, and the pyramids stand behind it. It is still a download for Windows, Mac and Linux, with no quests ([decision record 14](0014-the-first-milestone-and-what-stands-around-it.md)).
2. **True scale.** The pyramids, the ground and the town are their real size, and stand at their real distances. The pyramid of 230 metres is not carried over.
3. **The New Kingdom.** The world is set in the New Kingdom, in the time of Ramesses II, about 1250 BC, as the report for job 23 recommended ([the report](../reports/which-ancient-egypt.md)). The great pyramids are then about 1,200 years old and still cased in white stone. This answers the open question of when the world is set ([decision record 22](0022-an-open-world-in-ancient-egypt.md)).
4. **A town below Giza.** The town stands in the valley at the foot of the Giza plateau, on its east side. The three great pyramids of Giza stand behind it, 1 to 2.5 kilometres away, at their true places and heights. No town of this time is known there, so the town itself is invented, in mud brick, from what is known of New Kingdom towns elsewhere: the report's fourth working rule.
5. **The Sphinx road.** The town stands at spot A of [job 25](../jobs/0025-the-real-ground-below-giza.md) ([the ground](../world/giza-town/ground.md)), about 1.1 km east and 0.44 km south of the Great Pyramid. Its ground, at about 15.5 m, flooded, so the town stands on a mound about 2 m high. Its main street runs due west to the Sphinx and Khafre's valley temple, 790 m off, with Khafre's pyramid above them, Khufu to the right and Menkaure to the left. Khufu's top rises 9.1 degrees above the eye. The director chose it from three spots Claude laid out, on Claude's recommendation, because at the street's end stands the one place at Giza that was alive in Ramesses II's time: the Sphinx and its temples.

## What it changes, in Claude's reading

These follow from the four answers. They are Claude's reading or Claude's proposal, and the director can correct any of them.

- **The map comes from the ground, the look from the pictures.** The plateau and the monuments are built from real measurements and open elevation data ([job 25](../jobs/0025-the-real-ground-below-giza.md)), the town from what is known of real towns ([job 26](../jobs/0026-a-new-kingdom-town-street-by-street.md)). Concept art, take A among it, judges the light, the colour and the mood. Nothing is traced from a painting, and no painting is laid onto the land.
- **The pyramids will look their true size.** From 1.5 km the Great Pyramid, standing on its plateau, rises about 7 degrees above the eye: about a fifth of the height of the picture on screen. That is big, but not the mountain take A paints. The town gives the view its drama, and it does so with the streets themselves: the main street points at the pyramids, and the view opens where the street does. A painting that makes them bigger is still fine as concept art. The game will not follow it.
- **First light stands** (Claude's reading of [decision record 15](0015-one-answer-in-every-subject.md)). On the real map it works better than before. The town lies east of the pyramids, so at sunrise the sun is behind the player: the streets are still in blue shadow while the east faces of the pyramids above the roofs catch the first gold. Take A had to cheat to light the face it shows ([the pyramid plain's notes](../game/places/pyramid_plain/README.md#the-light-job-12)); here the real sun does it.
- **The season (Claude's proposal):** Peret, the months after the flood, when the fields are green and the water has gone back to the canals. The flood stays possible for later: job 25 maps how far it came.
- **What can be walked (Claude's proposal):** the town, a few hundred metres across, and the road out of it west to where the green ends and the desert begins, under the plateau. The plateau and the pyramids are seen, not climbed, in this milestone. They stand at their true places, so a later milestone can walk up to them without moving anything.
- **The life is close.** [Decision record 16](0016-building-the-vista.md) set the valley's life "at a distance", seen from the rock. In a street the people, the donkeys and the dogs are within reach, so they are now jobs of their own ([job 34](../jobs/0034-the-people-of-the-town.md), [job 35](../jobs/0035-the-animals-of-the-street.md)).
- **The rest of decision record 16 stands:** Claude builds while the doors are closed, in Godot, land and light first. Moses is the returning shepherd. The target is 1080p at 60 frames a second on a mid-range computer of the last five years. The Unreal comparison waits until the streets can be walked.

## The jobs

The milestone is broken into thirteen new jobs and two rewritten ones. In order of need:

| | Job | Kind | Waits for |
|---|---|---|---|
| 1 | [25. The real ground below Giza](../jobs/0025-the-real-ground-below-giza.md): the monuments, the plateau, the valley, and where the town can stand | Research | Nothing |
| 2 | [26. A New Kingdom town, street by street](../jobs/0026-a-new-kingdom-town-street-by-street.md): what the town looks like, with the sizes to build to | Research | Nothing |
| 3 | [28. A picture of the street below Giza](../jobs/0028-a-picture-of-the-street-below-giza.md): concept art for the look | Build | Nothing |
| 4 | [27. The town's plan, and everything the street holds](../jobs/0027-the-towns-plan-and-everything-the-street-holds.md) | Plan | Jobs 25 and 26 |
| 5 | [29. The town below Giza in grey, at true size](../jobs/0029-the-town-below-giza-in-grey.md) | Build | Job 25; job 27 for the town |
| 6 | [30. First light over the town](../jobs/0030-first-light-over-the-town.md) | Build | Job 29 |
| 7 | [36. Walking him through the streets: the camera and the steps](../jobs/0036-walking-him-through-the-streets.md) | Build | Job 29 |
| 8 | [13. The town's surfaces: mud brick, plaster, earth and limestone](../jobs/0013-sand-rock-and-white-stone.md) (rewritten) | Build | Job 26 |
| 9 | [14. A figure of Moses, seen from behind](../jobs/0014-a-figure-of-moses-seen-from-behind.md) (changed: he walks the streets) | Build | Under way |
| 10 | [31. A kit of mud-brick houses](../jobs/0031-a-kit-of-mud-brick-houses.md) | Build | Job 26 |
| 11 | [32. The things of the street](../jobs/0032-the-things-of-the-street.md) | Build | Job 26 |
| 12 | [33. The pyramids and the Sphinx in the time of Ramesses](../jobs/0033-the-pyramids-and-the-sphinx-in-the-time-of-ramesses.md) | Build | Job 25 |
| 13 | [34. The people of the town](../jobs/0034-the-people-of-the-town.md) | Build | Job 26 |
| 14 | [35. The animals of the street](../jobs/0035-the-animals-of-the-street.md) | Build | Job 9's pattern |
| 14a | [38. The fields, the canal and the road to the Sphinx](../jobs/0038-the-fields-the-canal-and-the-road.md) (added by job 27) | Build | Job 27 |
| 15 | [37. The streets below Giza, walkable](../jobs/0037-the-streets-below-giza-walkable.md): everything put together, and the first named release | Build | All of the above, and [job 18](../jobs/0018-a-build-for-every-merge.md) |

Jobs 25, 26 and 28 can start today and run side by side. So can the figure (job 14), already under way.

## What was set aside

- **[Job 15](../jobs/0015-the-picture-in-the-engine.md), the key picture in the engine,** is withdrawn. It rebuilt a painting's view, which decision record 23 no longer asks for. Job 37 takes its place.
- **[Job 19](../jobs/0019-take-a-wider-on-every-side.md), take A wider, and [job 20](../jobs/0020-the-sky-all-round-from-take-a.md), the sky all round from take A,** are withdrawn. Both fed the painting laid onto the land from the rock.
- **[Job 13](../jobs/0013-sand-rock-and-white-stone.md)** asked for sand, red rock and white stone for the plain. There is no red rock at Giza. It is rewritten for the town's surfaces. No work for it had been accepted.
- **[Job 14](../jobs/0014-a-figure-of-moses-seen-from-behind.md)** asked for the figure standing on the ledge. It now asks for him walking the streets. The figure is the same, and the work under way for it ([pull request 33](https://github.com/kutiman/project-moses/pull/33)) still fits.
- **[Job 6](../jobs/0006-the-key-picture-moses-before-the-pyramid.md) and [job 8](../jobs/0008-the-look-bible-first-pages.md)** said the key picture sets the scale. They now say it sets the look, and that scale comes from the real ground.
- **The pyramid plain** ([`game/places/pyramid_plain/`](../game/places/pyramid_plain/README.md)) stays in the game and can still be walked, as a study. Its jobs, [7](../jobs/0007-what-the-first-place-holds.md), [11](../jobs/0011-the-pyramid-plain-in-grey.md) and [12](../jobs/0012-the-sky-the-sun-and-the-haze-of-egypt.md), are done and stand as they were. What they found carries over: the first-light sky, the haze and the dust, the cost of each, and the budget of [job 10](../jobs/0010-how-heavy-may-a-model-be.md). Only the place is not built further.

## What stands

- **Take A** is still on the front page as the vision, and still the bar for beauty ([decision record 12](0012-the-vision-on-the-front-page.md)). As concept art it sets the look ([decision record 23](0023-a-room-for-concept-art.md)).
- **Painterly realism** ([decision record 13](0013-the-world-first-foundations.md)), and Egypt **grounded, heightened** ([decision record 15](0015-one-answer-in-every-subject.md)). With the New Kingdom, "grounded" now has a time. The heightening is in colour and splendour, not in size: the monuments keep their true size.
- **The returning shepherd** ([decision record 16](0016-building-the-vista.md)). Who is played in the whole game is still open ([decision record 22](0022-an-open-world-in-ancient-egypt.md)).
- **No rules of reverence**, and the story serves the game.

## What is left open

1. **Which spot below Giza.** Answered on 2026-12-12: A, the Sphinx road (point 5 above).
2. **Whether the pyramids' tips are gilded,** as take A paints them. That is a question of the look, for the concept art. Job 33 makes each tip a piece of its own so either can be shown.
3. **Sound.** The orchestra of decision record 15, and the sound of a street at first light, are not in these jobs yet.
4. **The season,** if the director would rather have the flood.

## History

- 2026-12-12: opened and decided. The goal is the director's. Three questions put by Claude and answered by the director. The jobs and the points marked as Claude's are Claude's.
- 2026-12-12: job 25 laid out three spots for the town. The director chose A, the Sphinx road.
- 2026-12-12: job 27's plan put the town on a mound with water round it and a dyke road to the Sphinx, and added job 38 for the fields, the canal and the road.
