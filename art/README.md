# Art

Pictures made for the game before anything is built: what a place, a figure or a thing should look like. The game is built towards these.

- `key-pictures/`: the pictures a world is built towards. Every take is kept, chosen or not. How each was made is in `key-pictures/README.md`.
- `reference/`: pictures that show what a tool can do, or what a thing looks like. They are not part of the game.

Pictures here are JPEG, so that the Hub can show them. A picture goes on a page of the Hub by its path from the project's root, for example `art/key-pictures/name.jpg`.

Models, textures and sounds that go into the game do not live here. Where they live, and how heavy they may be, is the question of [job 10](../jobs/0010-how-heavy-may-a-model-be.md).

## A stage of a place

When work on a place of the game is accepted, its pictures go in a folder of their own, `art/<place>-<stage>/`, with a short `README.md`. The Hub reads it and shows the stage on the place's page and on its job's page ([decision record 17](../decisions/0017-showing-the-work.md)).

```
---
place: pyramid_plain          the folder's name under game/places/
stage: 3                      stages are numbered in the order they were accepted
title: The painted far land
job: 12                       the job it answers, if any
change: 7                     its pull request
date: 2026-12-11
lead: the-view.jpg            the game's view from where the key picture was painted
plain: The game now paints...  what this step did, in one or two plain sentences, for someone new
---
# The pyramid plain, with the painted far land

A few sentences: what changed, what was found, and what still falls short.

- `the-view.jpg`: what this picture shows, in one sentence.
- `behind-moses.jpg`: and so on, a line for each picture.
```

Write for someone who has never seen the project ([decision record 20](../decisions/0020-what-a-piece-of-work-is.md)). The Hub shows the `plain` line first, puts the key picture beside the lead and labels them "The goal" and "The game after this step", and shows where the stage sits among the place's others. Where a picture holds two pictures side by side, its line says which side is which.

Take the views from the same places each time, so stages can be compared: the key picture's own view, then a few places along the way.
