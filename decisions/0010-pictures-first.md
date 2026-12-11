# Decision record 10: Pictures first: how the world gets made

| | |
|---|---|
| **Status** | Proposed. The creative director put forward the tools to try, Nano Banana 3 and Meshy, asked for the making of the world to be broken into jobs, and asked for one picture: Moses standing and looking at the pyramid. The order of work, the ten jobs and the reading that the first place is in Egypt are Claude's proposals |
| **Subject** | Art / Concept art; Art / Models; World and Level Design / World map and locations; Production / Jobs and task breakdown |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |

## The question

[Decision record 9](0009-the-story-serves-the-game.md) said the world comes first and must be beautiful. It did not say how a world gets made, or by whom, or with what.

The first slice shows the limit of the way used so far. Its mountain, its flock and its shepherd are all written as code: shapes, noise and light. That makes a mood. It does not make a goat that looks like a goat, or a city, or a man in a cloak.

## What the creative director said

> i believe nano banana 3 is the answer for our issues, or maybe something like meshy, which i already created a goat in.

> lets start breaking down the jobs for making the world. I will want a rendering of moses standing and looking at the pyramid in the background. it should be epic

So, from the director:

- **The tools to try.** Nano Banana 3, which makes pictures, and Meshy, which makes 3D models. A goat made in Meshy already exists.
- **Break the making of the world into jobs.**
- **One picture comes first:** Moses standing and looking at the pyramid, and it is epic.

## What Claude proposed, and is not confirmed

### The order: a picture, then the place in grey, then the parts, then the picture again

1. **A key picture.** One picture of the place, made with a picture tool. It is cheap, it is fast, and people can choose between takes before anything is built. Everything after is built towards it.
2. **A standard drawn from it.** The look bible: the colours, the light and the scale of the chosen picture, written down so that many hands make one world.
3. **A list of what the place holds.** Every thing in the picture, sorted by how near the player comes to it. Each line becomes a job.
4. **The place in grey.** The whole place at its true size in the engine, in plain shapes. It answers what a painting cannot: how big, how far, how long a walk.
5. **Light before things.** The sky, the sun and the haze, on the grey place. A grey world in the right light already looks like the picture.
6. **The parts.** Surfaces from a picture tool. Models from a model tool, made light enough for a game. The figure.
7. **The picture again, in the engine.** The same view, running, beside the picture it was built towards.

### What each tool is for

| Tool | Makes | Proposed use | What is not known |
|---|---|---|---|
| Nano Banana 3 | Pictures, from words or from other pictures | Key pictures, drawings of a thing from front, side and back, surfaces such as sand and stone | Whether a surface it makes repeats cleanly over a hillside |
| Meshy | 3D models, from a picture or from words | Animals, props, buildings, perhaps figures | Whether a model survives being made light enough. The goat has 2,453,654 faces as made; a game can carry a few thousand for one of a herd. Whether it can give a model working legs |
| Godot | The game | The ground, the sky, the light, wind, dust and water, and putting it all together | What the browser version loses |

Both tools are tried on one real thing each before anyone leans on them: the goat ([job 9](../jobs/0009-the-goat-from-a-picture-to-the-game.md)) and three surfaces ([job 13](../jobs/0013-sand-rock-and-white-stone.md)).

### The ten jobs

| Job | What | Waits for |
|---|---|---|
| [6](../jobs/0006-the-key-picture-moses-before-the-pyramid.md) | The key picture: Moses before the pyramid | Nothing. Two takes exist |
| [7](../jobs/0007-what-the-first-place-holds.md) | List everything the first place holds | A picture chosen |
| [8](../jobs/0008-the-look-bible-first-pages.md) | The look bible, first pages | A picture chosen |
| [9](../jobs/0009-the-goat-from-a-picture-to-the-game.md) | The goat: one model from Meshy into the game | The goat's file |
| [10](../jobs/0010-how-heavy-may-a-model-be.md) | How heavy may a model be, and where do the files live | Nothing |
| [11](../jobs/0011-the-pyramid-plain-in-grey.md) | The pyramid plain in grey | A picture chosen |
| [12](../jobs/0012-the-sky-the-sun-and-the-haze-of-egypt.md) | The sky, the sun and the haze | Job 11 |
| [13](../jobs/0013-sand-rock-and-white-stone.md) | Sand, red rock and white stone | Job 8 |
| [14](../jobs/0014-a-figure-of-moses-seen-from-behind.md) | A figure of Moses, seen from behind | Jobs 9 and 10 |
| [15](../jobs/0015-the-picture-in-the-engine.md) | The key picture, in the engine | Jobs 11 to 14 |

Three can start today: the picture, the goat and the budget. The rest wait for the director to choose a picture.

## What exists

Two takes of the key picture, drawn by Nano Banana 3 on 2026-12-11 from a written brief. The words given to the tool are kept beside them in `art/key-pictures/README.md`.

**A. First light.** The pyramid finished and white, its gold tip in the sun.

![Moses on a ledge of red rock, seen from behind, looking across the Nile valley at a white pyramid with a gold tip at sunrise](../art/key-pictures/moses-before-the-pyramid-a-first-light.jpg)

**B. The building.** The pyramid going up, the plain full of workers.

![Moses on a ledge of red rock, seen from behind, looking at a huge pyramid under construction with ramps, scaffolds and crowds of workers](../art/key-pictures/moses-before-the-pyramid-b-the-building.jpg)

And the goat, as it looks in Meshy. Only this picture is in the project. The model's file has not been saved out of the tool.

![A white goat with curved horns, a leather collar and a bell, shown in the viewer of the Meshy tool](../art/reference/meshy-goat.jpg)

## What it leaves open

1. **Which picture.** A, B, or neither. More takes can be made by anyone ([job 6](../jobs/0006-the-key-picture-moses-before-the-pyramid.md)). Take A opens the Hub's front page as the vision since [decision record 12](0012-the-vision-on-the-front-page.md), which does not name it the key picture.
2. **Is the pyramid finished or being built?** The great pyramids were old in the age the story is usually set in. The game is free with the story, so either can be true in it. A pyramid going up gives the player something to do there.
3. **Is Egypt the first world?** [Decision record 9](0009-the-story-serves-the-game.md) asked whether the first world to be made beautiful is the mountain that exists or Egypt. The picture the director asked for is in Egypt, and the jobs assume it. The director has not said it in so many words.
4. **Whether the tools hold up.** Jobs 9 and 13 are the tests. If a tool fails its test, the order above stands and the tool is changed.
5. **Where large files live.** Models and textures do not fit well in a repository. [Job 10](../jobs/0010-how-heavy-may-a-model-be.md) prepares that choice.
6. **Who chooses when the director is not looking.** [Decision record 7](0007-beauty-first-and-people-in-the-loop.md) proposed that people choose between versions and an Art Director keeps the standard. There is no Art Director yet, and no room on the Hub where versions are shown side by side and chosen.

## Other ways it could have been done

| Option | What it is | Why not, for now |
|---|---|---|
| **A. Keep writing the world as code** | Shapes, noise and light, as in the first slice | It made a mood and no more. It cannot make a creature or a city that stands close looking |
| **B. Build in the engine first, with no picture** | Start placing things and see what comes | Slow to try, slow to change, and nothing to choose between until much work is spent |
| **C. Buy or borrow finished models** | Use libraries of ready-made models | Not ruled out for small things. A world made of other people's pieces rarely has one look |
| **D. A picture first, then tools that make from pictures** (proposed) | As above | |

## What it does not do

- **It does not choose the key picture.** Two takes are shown. Neither is the choice.
- **It does not say how Moses is shown.** He is seen from behind in every take, and the figure of job 14 has no face.
- **It does not say what the player does in the place.** That question comes when the place exists.
- **It does not change the first slice.** The mountain plays as it did.
- **It does not bind the project to a tool.** The tools are on trial. The order of work does not depend on them.

## History

- 2026-12-11: opened. The director named the tools and asked for the jobs and for the picture. Two takes of the picture were made, the goat's picture was brought in, and jobs 6 to 15 were posted.
