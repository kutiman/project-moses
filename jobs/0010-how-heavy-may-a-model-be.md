---
title: How heavy may a model be, and where do the files live
kind: Research
area: The world
subject: Infrastructure / Asset pipeline and storage; Code / Rendering and performance
size: Medium
files: reports/
depends: Nothing. Job 9 gives it real numbers
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# How heavy may a model be, and where do the files live

## The goal

Tools now make a model of two million faces in a minute. A game cannot draw many of those, and a repository cannot hold many of their files. Before a crowd starts making models, the project needs two answers.

## What to find out

**The budget.** For each kind of thing, how many faces and how much texture it may have, so that the first place runs smoothly on the computer set in [decision record 16](../decisions/0016-building-the-vista.md): 1080p at 60 frames a second on a mid-range computer of the last five years, a gaming PC around an RTX 2060 or an Apple M1 Mac. Say too what still runs in a browser:

- a hero seen close, such as the figure of Moses
- an animal or a person in a crowd
- a kit piece used hundreds of times, such as a palm or a house
- a thing only ever seen far off, such as the pyramid from the ledge

Give numbers, and say what they were measured on. Say which of Godot's own means help: lighter copies for distance, many copies drawn as one, and what the browser cannot do.

**The storage.** Models and textures are large files that change whole. Since [decision record 15](../decisions/0015-one-answer-in-every-subject.md) they live in the repository with Git LFS, GitHub's large-file storage, for now. The director asked this job to tell the story of where they should move, if they should: what Git LFS costs as the files and the downloads grow, the point at which another place becomes better, and what that place would be (for example cloud storage with only a pointer in the repository). Say what each means for a person who joins, for an agent that takes a job, for the automatic gate and for the site's build.

**The formats.** Which file types the project takes for models and textures, and which it turns away.

## It is done when

`reports/asset-budget-and-storage.md` is in, with the numbers, the options, a recommendation, and what was tried to reach them. A move of the storage, if one is recommended, becomes a decision record; this job only prepares it.

Credit: not set. Credit numbers do not exist yet.
