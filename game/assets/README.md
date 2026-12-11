# The game's assets

Models, textures and sounds for the game. Every picture, model and sound in this folder is stored in [Git LFS](https://git-lfs.com) ([decision record 15](../../decisions/0015-one-answer-in-every-subject.md)). Install it before you clone: `git lfs install`. How it works for a contributor is in [CONTRIBUTING.md](../../CONTRIBUTING.md#large-files).

## Formats

The engine may change one day, if the experience needs it (decision record 15). So everything here is kept in formats any engine reads:

| Kind | Format |
|---|---|
| Models | glTF, as one `.glb` file. Not `.blend` or `.fbx` alone: if those are kept, a `.glb` sits beside them |
| Textures | `.png`, or `.jpg` where there is no transparency. `.exr` for high-range light |
| Sound | `.wav` for the source, `.ogg` for what the game plays |

How heavy a model may be is the question of [job 10](../../jobs/0010-how-heavy-may-a-model-be.md). Until it has answered, keep each model as light as it can be while still looking right at the distance it is seen from.

## Where things go

This is Claude's proposal, and it can change as the folder fills.

| Folder | What goes there |
|---|---|
| `figures/` | People and animals, one folder each: `figures/moses/` |
| `world/` | The land and what stands on it: `world/pyramid/`, `world/palms/`, `world/houses/` |
| `sky/` | Skies and the light of the hour |
| `textures/` | Surfaces used by many things: sand, rock, white stone |
| `sound/` | Music, ambience and effects |

Each thing keeps its source, its textures and its notes in its own folder. A short `README.md` there says how it was made, with which tool, and under what terms.
