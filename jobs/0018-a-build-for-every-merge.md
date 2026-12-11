---
title: A build for every merge, for Windows, Mac and Linux
kind: Build
area: The game
subject: Infrastructure / Releases and builds for each platform; Infrastructure / Build pipeline and checks
size: Medium
files: .github/workflows/, game/export_presets.cfg
depends: Nothing
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# A build for every merge, for Windows, Mac and Linux

## The goal

Each accepted change should make a fresh build of the game that anyone can download, and milestones should become named releases ([decision record 16](../decisions/0016-building-the-vista.md)). The first platforms are Windows, Mac and Linux ([decision record 14](../decisions/0014-the-first-milestone-and-what-stands-around-it.md)). Builds are kept as GitHub releases and, at milestones, published on itch.io ([decision record 15](../decisions/0015-one-answer-in-every-subject.md)).

## What to build

- **On every change to the main branch:** export the game for Windows, Mac and Linux with Godot, and put the three files on one GitHub release called "latest", replacing the last ones. Fetch the large files from Git LFS, as the gate does.
- **On a milestone:** a named release, made by hand or by a tag, with the same three files and a note of what changed.
- **On the Hub:** the Play room links to the latest build for each system, with the date and the change it was made from.
- **A note on opening them.** Builds are not signed yet. Say plainly how to open an unsigned game on Windows and on a Mac.

## Signing, later

Mac builds are to be signed and notarised with an Apple developer account the creative director has; Windows builds are not signed yet. Prepare for it, and do not do it: say which secrets the workflow will need, where they are kept, and what the creative director must do once. Signing is switched on by the creative director, not by this job.

## It is done when

A change merged to the main branch produces the three builds on the "latest" release within the hour, each one has been opened on its own system, and the Play room links to them.

Credit: not set. Credit numbers do not exist yet.
