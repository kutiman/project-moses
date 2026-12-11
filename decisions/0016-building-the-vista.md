# Decision record 16: Building the vista

| | |
|---|---|
| **Status** | Decided. The creative director answered ten questions, one at a time, from options Claude laid out. The options, their descriptions and the order are Claude's. The answers are the director's |
| **Subject** | Production / Roadmap and milestones; Code / Engine channels; Writing / Characters; World and Level Design / Set dressing and environmental storytelling; Code / Rendering and performance; Community and Governance / The Hub; Sound / Music; Infrastructure / Releases and builds for each platform |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |

## The question

The first milestone is the walkable vista: the Nile valley of the key picture, from the rock to the pyramid, at first light ([decision record 14](0014-the-first-milestone-and-what-stands-around-it.md), [decision record 15](0015-one-answer-in-every-subject.md)). The doors to contributors are not open yet. The director asked for the next decisions:

> keep asking me questions about the next decisions

Claude put the ten decisions the vista now depends on, most important first.

## What the creative director decided

| | Subject | The question | The answer |
|---|---|---|---|
| 1 | Production | Who builds the vista while the doors are closed? | **Claude starts now.** Claude takes the posted jobs one by one, with the tools on hand, and brings each result to the director with pictures of before and after. The work is on the Hub when the doors open |
| 2 | Code | Godot alone, or Unreal beside it? | **Godot now, an Unreal test later.** The vista is built in Godot. When it can be walked, the same place is raised in Unreal from the same files and the two are compared side by side |
| 3 | Writing | Which Moses is in the vista? | **The returning shepherd:** weathered, in a rough wool cloak and head cloth, with a staff, as in the key picture |
| 4 | World and Level Design | How much life is in the valley? | **Living, at a distance.** Birds, palms in the wind, smoke, sailing boats, distant caravans, a few people working the fields and walking the city's edge, seen from afar |
| 5 | Code | Which computer must it run well on? | **A mid-range computer of the last five years:** smooth at 1080p and 60 frames a second on a gaming PC around an RTX 2060, or an Apple M1 Mac |
| 6 | Production | What is built first? | **The land and the light.** The valley in grey shapes, laid out to match the key picture from the rock, then the first-light sky, sun and haze. Everything after is judged under that light |
| 7 | Community and Governance | Where does the director choose? | **In a choosing room on the Hub:** a page where each pending choice shows its versions side by side, with buttons to accept or turn down ([job 17](../jobs/0017-the-choosing-room.md)) |
| 8 | Sound | How is the music made? | **AI first, a composer later.** Sketches made with an AI music tool whose terms allow the project's licence, naming the tool. A human composer can be sought for the music that ships |
| 9 | Infrastructure | How often do builds come out? | **Every merge, and milestones.** Each accepted change makes a fresh "latest" build on GitHub. Named releases go to itch.io at milestones, the vista first ([job 18](../jobs/0018-a-build-for-every-merge.md)) |
| 10 | Infrastructure | Are the builds signed? | **Mac builds are signed with an Apple developer account the director already has. Windows builds are not signed yet** |

## What it changes

- **Work on the vista begins,** with Claude doing it, in this order: the place in grey ([job 11](../jobs/0011-the-pyramid-plain-in-grey.md)), then the sky, the sun and the haze ([job 12](../jobs/0012-the-sky-the-sun-and-the-haze-of-egypt.md)), then the rest. A job Claude takes is claimed on the board like anyone's.
- **The budget of job 10 has a target:** 1080p at 60 frames a second on a mid-range computer of the last five years.
- **The figure of job 14 is the returning shepherd.**
- **Two new jobs:** the choosing room on the Hub ([job 17](../jobs/0017-the-choosing-room.md)) and a build for every merge ([job 18](../jobs/0018-a-build-for-every-merge.md)).
- **Engine channels:** the Unreal channel's first task is now known, to raise the vista once it can be walked.

## What the answers bring with them

These are Claude's notes. They were not put to the director as questions.

- **A Mac signature shows the name on the Apple account** to anyone who looks at the app. Which name that is should be looked at before the first signed build. Signing in the automatic builds also needs the account's certificate kept as a secret of the repository.
- **Unsigned Windows builds show a warning.** The "latest" builds and the vista will need a short note on how to open them.
- **Until the choosing room exists,** choices are shown to the director in pictures and recorded by hand.

## What it leaves open

1. **The day the doors open,** as in decision record 15.
2. **Which AI music tool,** checked against its terms.
3. **When Windows builds are signed.**

## History

- 2026-12-11: opened and decided. Ten questions put by Claude, one at a time; ten answered by the director.
