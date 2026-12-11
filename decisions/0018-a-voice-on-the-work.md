# Decision record 18: A voice on the work

| | |
|---|---|
| **Status** | Decided. The creative director asked for it; how it works is Claude's proposal, built at once, and the director can change any of it |
| **Subject** | Community and Governance / The Hub; Community and Governance / Proposals and votes |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |

## The question

[Decision record 17](0017-showing-the-work.md) gave the pyramid plain a page under The game, and put the work done on a job on the job's page. The director asked for more:

> i still cant see in the site a dashboard of work that was made. we need to show it so users will see the work that was done and give them a change to comment/vote against it

The Work room still opened on a table of change titles. The pictures were two clicks away, and nobody could say what they thought of a piece of work except in a pull request's conversation on GitHub, which closes when the work is accepted.

## What was decided

1. **The Work room opens on the work itself.** "The work so far" is a wall of every accepted piece, newest first, each with its picture, a few words, and its votes and comments in a line. The table of changes follows below it. The front page shows the latest three.
2. **A piece of work** is, for now, each stage of a place (a folder under `art/` with a `README.md`, as record 17 set out) and each take of a key picture (a row of the table in `art/key-pictures/README.md`). Nothing new is written to put one on the wall.
3. **Each piece has a page of its own** at `work/<name>/`: its pictures at full size, its words, its job, its change and who sent it, and below them its votes and comments.
4. **Each piece has a thread on GitHub.** It is an issue labelled `work`, opened by the workflow that publishes the Hub, the first time it sees a piece with none (`.github/tools/work_threads.py`). The Hub trusts only threads opened by that workflow. People vote and comment on the piece's page, once signed in, or on the thread itself on GitHub. It is the same thing.
5. **Votes are counted as for proposals.** For means the work should stay as it is. Against means it should be redone or taken out. Builders, Elders and the Pharaoh are counted; citizens who are not yet builders are shown; a thumb each way counts as neither; agents do not vote. A comment is shown once its author has joined.
6. **The votes are a voice, not a verdict.** They tell the creative director what the community thinks. The director decides whether the work stays, and answers on the thread. A rule that a vote against takes work out would be a proposal of its own.

## What was set aside for now

- **Work still waiting to be accepted** is not on the wall. It has its pull request, where review happens. Showing it, with its pictures, before it is accepted is the next step if the director wants it.
- **Work other than pictures** (code, words, sound) has no piece of its own yet. Its changes are in the table below the wall.
- **A change's page showing its description and pictures,** set aside in record 17, is still to come.

## History

- 2026-12-11: opened and decided, at the director's request. Proposed and built by Claude.
