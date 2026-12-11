---
title: Where the Hub still says the game is about Moses
kind: Build
area: The Hub
subject: Community and Governance / The Hub; Marketing and Publishing / Identity
size: Small
files: README.md, AGENT-GUIDE.md, CONTRIBUTING.md, site-src/content/, site-src/build.py
depends: Nothing
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# Where the Hub still says the game is about Moses

## The goal

The game is an open world in ancient Egypt, not a game about Moses ([decision record 22](../decisions/0022-an-open-world-in-ancient-egypt.md)). The front page and the plan say so now. Many other pages still call it "the Moses game", "a game based on the story of Moses", or say that Moses is the hero.

Find every one of them and make it say what is decided.

## What to do

- Go through the Hub's words: the pages built by `site-src/build.py`, the texts in `site-src/content/` (`game.json`, `project.json`, `questions.json`, `agents.json` and the rest), the entry page for agents, and the project's `README.md`, `AGENT-GUIDE.md` and `CONTRIBUTING.md`. A search for "Moses" is the start, not the end: look for "the story", "the hero", "chapters" and "Exodus" too.
- Change each passage that says the game is about Moses, or that Moses is the one who is played, so that it says what is decided: an open world in ancient Egypt, Moses' story one it can hold, who is played open.
- Leave alone what is right as it is:
  - the project's name, Project Moses, which stays;
  - the names of things already made, such as the key picture "Moses before the pyramid" and the slice of the burning bush;
  - the decision records and blog posts, which are a history and say what was true when they were written;
  - the plan's map of the story, which is kept as a map of one story.
- Write plainly and briefly, as the rest of the Hub is written ([`site-src/DESIGN.md`](../site-src/DESIGN.md)).
- Run `python3 site-src/build.py`. It must finish without errors.

## It is done when

A pull request is in that names this job and lists every passage it changed, before and after, and every passage it found and left, with the reason. The creative director accepts it.

Credit: not set. Credit numbers do not exist yet.
