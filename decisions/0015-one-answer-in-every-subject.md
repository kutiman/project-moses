# Decision record 15: One answer in every subject

| | |
|---|---|
| **Status** | Decided, several "for now". The creative director answered sixteen questions, one at a time, from options Claude laid out. The options, their descriptions and the order are Claude's. The answers are the director's |
| **Subject** | Production / Direction; Source and Research / Historical research; Legal / Third-party assets and attribution; Art / Art direction; World and Level Design / Lighting and time of day; Game Design / Camera and controls; Sound / Music; Code / Architecture; Testing and Quality / Acceptance of jobs; Infrastructure / Asset pipeline and storage; Marketing and Publishing / Store pages and distribution; Community and Governance / The Hub; Interface and Experience / Localisation |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |

## The question

Decision records [13](0013-the-world-first-foundations.md) and [14](0014-the-first-milestone-and-what-stands-around-it.md) gave the game its base: an open world, Egypt first, a walkable vista of the Nile valley as the first milestone. The director then asked for questions across all the subjects, in order of importance:

> Let's continue working with asking me questions about all subjects, in order of most important

Claude chose the most important open question in each subject and ordered them by how much other work waits on them.

## What the creative director decided

| | Subject | The question | The answer |
|---|---|---|---|
| 1 | Production | When do the doors open to contributors? | **Not yet.** Wait a day or two and see how the project is doing |
| 2 | Source and Research | How true to history is Egypt's look? | **Grounded, heightened.** Built on real Egyptian architecture, clothing and objects, then pushed in scale and splendour for awe, as in the key picture |
| 3 | Legal | What is the rule for work made with AI tools? | **Welcome, with two conditions.** Say which tool made it. The tool's terms must let the work be shared under the project's licence |
| 4 | Art | Who holds the standard of the look? | **The creative director holds the office of Art Director,** for now |
| 5 | Production | Who pays for tools and services? | **The creative director funds the project's own core services.** Contributors use their own tool accounts for their own work |
| 6 | World and Level Design | What time is it in the vista? | **Always first light,** the moment of the key picture |
| 7 | World and Level Design | How much can be walked? | **From the rock to the pyramid:** about 2 km, down through the palms, across the river, along the city's edge to the foot of the pyramid. The rest is scenery |
| 8 | Game Design | The camera, and how Moses moves | **Cinematic and grounded.** The camera hangs back and wide to show the scale. Moses walks, runs, climbs low ledges, wades or takes a boat: weighty, human movement |
| 9 | Sound | The direction of the music | **An orchestra with old instruments:** orchestra and choir, coloured by frame drums, oud, ney and a solo voice |
| 10 | Code | The programming language | **GDScript, for now.** It may change, and the project should be ready for that |
| 11 | Testing and Quality | How is work accepted? | **Checks, then review, then the director.** Automatic checks first, then Claude reviews and shows a picture of before and after, then the director accepts or turns it down |
| 12 | Infrastructure | Where do large files live? | **Git LFS on GitHub, for now.** [Job 10](../jobs/0010-how-heavy-may-a-model-be.md) stays, to tell where they should move, if they should |
| 13 | Infrastructure | Where are builds offered? | **itch.io and GitHub.** Each build is a GitHub release and is also published on itch.io. Steam waits for a real game |
| 14 | Marketing and Publishing | When does the project start telling the public? | **Quiet now, loud at the vista.** A light trail now; the big announcement, with a film from the vista, when it can be walked |
| 15 | Community and Governance | How do people sign in? | **GitHub, for now.** A full job is posted to add Google and other ways, with research into what they cost ([job 16](../jobs/0016-sign-in-without-github.md)) |
| 16 | Interface and Experience | The first languages | **English first, ready for more.** Every piece of text is kept in translation files from the start |

## In the director's words

On the doors: "Let's wait a couple of days and see how we're doing, or at least let's wait a day."

On the language of the code: "Let's pick the GDS script for now, but it may be changed in the future, so we need to get ready for it. Also, we may use Unity or in the end Unreal, because if it's Epic, then it must serve the experience."

On large files: "Let's do option 1 for now, but let's keep job 10 to tell the story of where it should move, if it should move."

On signing in: "GitHub for now, but let's open also a job to add all the other Google and all that, and we should also talk in that about the pricing and how much it will cost and do research on it and everything. Should be a full job."

## Getting ready for another engine

The director said the engine may change, to Unity or Unreal, if the experience needs it. This is Claude's proposal for being ready, and it is not confirmed:

- **Everything that is not code is kept in formats any engine reads.** Models as glTF, textures as plain image files, sound as WAV or OGG, the layout of the world as data (where each thing stands), not only as a Godot scene.
- **Code stays thin where it can.** Behaviour that is about the game, not the engine, lives in plain scripts with few calls into Godot, so it can be rewritten in another language by reading it.
- **The engine room keeps its channels.** The same vista can then be raised in another engine from the same files, and compared, as the first scene was ([decision record 1](0001-game-engine.md)).

## What it changes

- **The Art Director's office is held by the creative director** until someone is appointed.
- **Questions answered:** who pays for builds and hosting, sign-in (for now), who is the Art Director, and the first languages.
- **A new job:** [job 16](../jobs/0016-sign-in-without-github.md), signing in without GitHub, with research into cost.
- **Job 10 changes:** the storage is chosen for now; the job now tells where the files should move, and when, if they should.
- **The vista has a brief:** first light, about 2 km from the rock to the pyramid, a cinematic camera, grounded movement, an orchestra with old instruments.

## What the answers bring with them

These are Claude's notes. They were not put to the director as questions.

- **Git LFS is not set up yet.** Before the first model is added, the repository needs to be told which kinds of file go to large-file storage, and the automatic checks need to fetch them.
- **Storage and downloads through Git LFS cost money past GitHub's free amount.** The director funds it. Job 10 is where the cost is watched.
- **An itch.io page needs an account,** made by the director.
- **A quiet trail needs accounts on one or two networks,** made by the director.
- **One person holds the final say on look and on acceptance.** Each choice is made quick by pictures of before and after, but everything still passes through one person until there is a Council, stewards and builders to share it.

## What it leaves open

1. **The day the doors open.** Not before 2026-12-12 or 2026-12-13, when the director looks at how the project is doing.
2. **Where builds are signed** for each system, so they open without warnings.
3. **The questions left for later:** the Council, the constitution's open articles, identity checks, the engine channels, what becomes of the ten chapters, the game's title, where the story ends.

## History

- 2026-12-11: opened and decided. Sixteen questions put by Claude, one at a time; sixteen answered by the director.
