# Decision record 3: The seed chapter and its working defaults

| | |
|---|---|
| **Status** | Proposed, and in use. The creative director asked for the seed chapter to be started in Godot; which chapter it is, and the working defaults below, are Claude's choices and have not been confirmed. |
| **Subject** | Production / Roadmap and milestones; Game Design / Chapter design |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time; once decided, by a community vote confirmed by the creative director |

## The question

The plan calls for a seed chapter: a short piece of the real game, built by the founders, that sets the standard for everything contributors build later. Which chapter is it, and what does it assume about questions the project has not answered yet?

Building anything playable forces answers to open questions: how Moses is shown, how God is shown, which words are on the screen. This record lists the answers the first slice uses, so that none of them becomes a decision by accident.

## What exists

A first playable slice of Chapter 4, The Burning Bush, in the `game` folder. It covers Exodus 3:1 to 3:12: the shepherd walks about 120 metres to the fire, is called by name, is told to come no nearer, takes off his sandals, hides his face, and is sent. It ends there. The Name (3:13 to 3:22) and the signs (4:1 to 4:17) are not built.

## The choices in use

Since [decision record 9](0009-the-story-serves-the-game.md) the game is not bound to the text. The two defaults about words below, scripture only and invention only where the text is silent, are no longer rules. The slice still does both, because it has not been rebuilt.

| Question | Working default | Why | Mark |
|---|---|---|---|
| Which chapter is the seed | Chapter 4, The Burning Bush | Its world already existed as the engine look test. It needs one place and one figure, with no crowds and no faces. It is the moment the story turns | Proposed |
| How Moses is shown | From behind, in the third person. No face is modelled | It is the most cautious of the options in the plan, and the easiest to change later. It does not settle the open question | Proposed |
| How God is shown | A voice and a light, never a figure. When the voice speaks, the fire rises | It follows the plan's rules of reverence | Proposed |
| The words on screen | Scripture only, quoted and not rewritten, each line with its verse. Speech frames such as "And he said" are left out | The plan says the game is faithful to the text. Showing the verse lets anyone check | Proposed |
| Translation | King James Version, as a placeholder | It is in the public domain in most countries, and widely known. Its English is four hundred years old, which may not suit players | Proposed |
| What the player does | Walks, and answers with one key: answer the call, put off the shoes, hide the face, speak | The text gives Moses few actions here. Each one in the slice is an action in the text | Proposed |
| Where the text is silent | The length of the walk, the hour (dusk), and the flock grazing below are invented, and listed as invention in the chapter's source file | The plan allows invention only where the text is silent, and says to mark it | Proposed |
| How it is tested | The game can play itself with no screen. The test fails if a story beat is missed or out of order, if the sandals stay on, if the face is not hidden, or if the holy ground is entered | The plan's automatic gate needs tests of this kind. This is the first | Proposed |

## Evidence

- The route test passes: `godot --headless --path game -- --route-test`.
- Pictures from a run of the game are in `blog/img`, and in [the blog post](../blog/0004-the-seed-chapter-begins.md).
- Speed, measured while the game played itself at 1920 by 1080 on an Apple M1 Max: 55 to 60 frames a second on average over three runs.

## What went wrong

- **The first starting point hid the fire.** The verse "behold, the bush burned with fire" appeared while a ridge hid the bush. The start was moved to a place where the fire is in view for almost the whole walk, found by testing lines of sight.
- **Boulders stood on the way.** The look test kept only the camera's view clear. The way from the start to the bush is now kept clear of large rocks.

## Limits

- **It is short.** One walk and ten verses. The plan asks for about ten minutes.
- **It is not at target quality.** The shepherd is made of cylinders and the sheep of spheres. There is no sound and no music.
- **It has run on one machine.** No other computer, and no player other than the test, has tried it.
- **There is no build to download.** It runs from source in Godot 4.7.
- **The foundations are not finished.** There is no canon outline, no art bible and no module contracts yet. The slice was built ahead of them and may have to change when they exist.
- **The King James Version is under Crown letters patent in the United Kingdom.** That needs checking before a release there.
- **The opening of Exodus 3:2 is not shown.** The slice shows "and he looked, and, behold, the bush burned with fire" and leaves out "the angel of the LORD appeared unto him in a flame of fire out of the midst of a bush". How to show that clause is part of the question of how God is shown.

## Claude's recommendation

Keep Chapter 4 as the seed, and keep each default until the question behind it is decided. The two that most need the creative director's answer are how Moses is shown and which translation is used, because every later chapter depends on them.

## History

- 2026-12-11: The creative director asked for the seed chapter to be started in Godot. The first slice was built the same day, and this record was opened.
- 2026-12-11: decision record 9 replaced "faithful to the Book of Exodus". The defaults about words on screen stopped being rules.
