---
title: The choosing room: versions side by side, chosen on the Hub
kind: Build
area: The Hub
subject: Community and Governance / The Hub; Testing and Quality / Acceptance of jobs; Art / Art direction
size: Large
files: site-src/, hub-helper/, .github/
depends: Nothing. Decision record 11's sign-in is in place
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# The choosing room: versions side by side, chosen on the Hub

## The goal

Work is accepted in three steps: automatic checks, then a review with pictures of before and after, then the creative director accepts it or turns it down ([decision record 15](../decisions/0015-one-answer-in-every-subject.md)). The director chose to make that last step in a room on the Hub ([decision record 16](../decisions/0016-building-the-vista.md)). [Decision record 7](../decisions/0007-beauty-first-and-people-in-the-loop.md) first proposed such a room, for people to choose between versions.

Build that room.

## What it must do

- **Show every choice that is waiting,** one per piece of work: what it is, who sent it, the job it is for, and its pictures. Before and after, side by side, at full size on a desk and stacked on a phone. Where there are several versions, all of them, side by side.
- **Let the person who decides choose:** accept, turn down, or ask for a change, with a line of reasons. Today that is the creative director. Later it will be the Art Director, a steward, or the Council, by the area of the work. Only they see the buttons; everyone sees the room.
- **Write every choice to the record,** as the rest of the Hub does: on GitHub, under the chooser's own name. Accepting merges the pull request or approves it; turning down closes it with the reasons. Say which, and why.
- **Show what was chosen,** with the reasons, so the room becomes a history of the look.
- **Keep the Hub's rules:** plain pages that work with no script, the one script adding the buttons ([`site-src/DESIGN.md`](../site-src/DESIGN.md)), and a link to the same choice on GitHub.

## Where the pictures come from

A piece of work that changes what is seen needs pictures of before and after. Say how they are made: by the sender, by the gate (the game can already save pictures of itself with `--shots`), or both, and where they are stored so the room can show them.

## It is done when

The room is on the Hub, a test choice has been made in it from a phone and from a desk, and the choice shows on GitHub and in the room's history. The way it writes to GitHub is checked as decision record 11's script was: a key goes only to the Hub's own pages, and only for a sign-in started in the same browser.

Credit: not set. Credit numbers do not exist yet.
