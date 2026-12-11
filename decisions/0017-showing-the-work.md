# Decision record 17: Showing the work

| | |
|---|---|
| **Status** | Decided. Claude found the gap and proposed what to build; the creative director chose to build it |
| **Subject** | Community and Governance / The Hub; Art / Concept art; World and Level Design / Level layout and blockouts |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |

## The question

Jobs 11 and 12 were done: the pyramid plain in grey, then in the light of first light, then with the painting laid onto its far land. Each left pictures, numbers and reasons. But the Hub showed almost none of it. The director asked:

> i cant really see on the site what i did in the last job. and i dont know how users will see it as well

What the Hub showed was this:

- **A job's page** showed only its brief. Job 12 still read "Open", because it welcomes more than one take, and nothing said that one had come in.
- **The Work room** listed the titles of changes and commits. A change's page showed its checks and a link to GitHub, not what it did.
- **The pictures** were copied to the site, but no page showed them unless a blog post did.
- **The reasons and the numbers**, in `game/places/pyramid_plain/README.md`, were only on GitHub.

## What was decided

The Hub shows the work, read from what each piece of work already leaves behind. Nobody writes a second account of it.

1. **A page for each place of the game,** under The game. The first is the pyramid plain. It shows:
   - the key picture beside the latest view from the game, so anyone can see how far there is to go;
   - every stage, with its job, its change, who sent it, a few words and its pictures, which open at full size;
   - the place's own notes, with the reasons and the numbers, each passage markable for change;
   - the open jobs that would take it further.
2. **A job's page shows the work done on it:** the stages it brought, as pictures, and each accepted change that named it. A job that welcomes more than one take says how many it has had: "1 take so far, more welcome".
3. **The game room and the front page** show the places being built.

## How a stage gets on the Hub

A stage is a folder of pictures under `art/` with a short `README.md`. Its header names the place, the stage's number and title, its job and change, its date and its lead picture. Its words say what changed and what was found, in a few sentences. A line for each picture says what it shows. The place's header, in its `README.md` under `game/places/`, names its key picture, a summary and the jobs that would take it further. How to write both is in [`art/README.md`](../art/README.md).

The build checks them: a picture named but missing, a job that does not exist, or a place that is not in the game stops the build.

## What was set aside for now

- **A change's page showing its description and its pictures,** instead of only a link to GitHub.
- **A strip of the latest pictures** in the Work room.

Both were proposed with this, and can follow.

## History

- 2026-12-11: opened and decided. Proposed by Claude; the director chose to build the place page and the work on job pages first.
