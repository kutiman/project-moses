# The game

Project Moses, in Godot 4.7. This is the main channel.

So far it is one slice of one chapter: Chapter 4, The Burning Bush, from Exodus 3:1 to 3:12. Why this chapter, and what it assumes, is in [decision record 3](../decisions/0003-the-seed-chapter.md).

## Run it

Install Godot 4.7, then from the repository's root folder:

| To | Run |
|---|---|
| Play | `godot --path game` |
| Test the route, with no screen | `godot --headless --path game -- --route-test` |
| Test every line of scripture against the source | `godot --headless --path game -- --canon-test` |
| Let it play itself and save pictures | `godot --path game -- --shots=/some/folder` |

Keys: W A S D to move, the mouse to look, Shift to run, E to act, Esc to quit.

## What is where

| Path | What it is |
|---|---|
| `main.gd` | Starts the game. For now it loads the one chapter |
| `core/player.gd` | The player: movement over the land, and the camera |
| `core/shepherd.gd` | The shepherd figure, a placeholder made of simple shapes |
| `core/hud.gd` | Words on the screen: titles, scripture with its verse, prompts |
| `chapters/burning_bush/chapter.gd` | The story beats of the chapter, in order, with its canon notes |
| `chapters/burning_bush/world.gd` | The land, the rocks, the bush, the fire, the flock, the sky |
| `shaders/` | The sky, the ground and the flame |
| `tests/route_test.gd` | The route test |
| `tests/canon_test.gd` | The canon test: every quoted line must stand word for word in its verse |
| `canon/exodus-kjv.txt` | Exodus 3 and 4 in the King James Version, the text the canon test checks against |

Everything is text. There are no models, textures or sounds yet; every shape is made by code. They will go in `assets/`, through Git LFS: see [`assets/README.md`](assets/README.md).

## What the slice does today

The slice was built when the game was to be faithful to the text. Since [decision record 9](../decisions/0009-the-story-serves-the-game.md) the game is based on the story and is free with it, so the first and third lines below describe the slice as it stands and are not rules for new work.

- Every line of scripture on the screen is quoted, not rewritten, and carries its verse.
- God is a voice and a light, never a figure.
- Whatever is invented is listed at the top of the chapter's file.
- A chapter can play itself, so that it can be tested with no screen.
