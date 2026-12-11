---
title: The real ground below Giza: the monuments, the plateau, and where the town can stand
kind: Research
area: The world
subject: Source and Research / Historical research; World and Level Design / World map and locations
size: Medium
files: world/giza-town/
depends: Nothing
state: open
posted: 2026-12-12
posted_by: Claude, for the creative director
---
# The real ground below Giza: the monuments, the plateau, and where the town can stand

## The goal

The first milestone is Moses walking through the streets of a town below Giza, with the pyramids behind it, at true scale ([decision record 24](../decisions/0024-moses-in-the-streets-below-giza.md)). The time is the New Kingdom, about 1250 BC.

Before anything is built, gather the real ground: where each monument stands and how big it is, the shape of the plateau, the valley floor of that time, and where a town could have stood. Everything later is built from these numbers. Nothing is traced from a painting ([decision record 23](../decisions/0023-a-room-for-concept-art.md)).

## What to find out

**The monuments, as they stood around 1250 BC.** The three great pyramids, the queens' pyramids, the Sphinx and its temple, the causeways and the valley temples, the temple Amenhotep II built near the Sphinx, the stele Thutmose IV set between its paws, and the mastaba fields. For each:

- Where it stands, in metres east and north of one fixed point (the middle of the Great Pyramid's base is a good one), and which way it is turned.
- Its base, and its height when whole.
- The height of the ground it stands on.
- Its state in that time: cased or stripped, buried in sand or cleared, ruined or restored, painted or bare. Say what is known and what is guessed.

Figures to start from, to be checked: the Great Pyramid, Khufu's, about 146.6 m high and 230.3 m a side when whole. Khafre's about 143.5 m and 215.3 m, on ground about 10 m higher. Menkaure's about 65 m high and about 103 m a side. The Sphinx about 73 m long and 20 m high.

**The shape of the plateau.** A height map from open elevation data. SRTM is in the public domain. Copernicus GLO-30 has its own licence: check that it allows what the project needs before using it. These data measure the tops of things, so across the valley they show modern Giza and Cairo, not the ground. Use them for the plateau and the desert, and give the valley floor its ancient level from the literature.

**The valley floor in the New Kingdom.** Its height against the plateau. Where the river ran, and the canals. What is known about the old branch of the Nile and the harbour basins near the plateau, which core drilling has studied, and how much of them was left by 1250 BC. How far the flood came. Where the green ended and the desert began.

**Where the town can stand.** A band east of the Sphinx and the valley temples, on ground just above the flood, with the pyramids 1 to 2.5 km to the west. Name two or three spots. For each, give:

- the distance to each pyramid, and how many degrees each rises above the eye of a man standing in the street;
- which way the main streets would have to run to show the pyramids at their ends;
- whether the flood reached it, and what lies between it and the plateau.

**The sun.** Giza is at about 30 degrees north. In Peret, the months after the flood, the season record 24 proposes: where the sun rises, how high it is in the first hour, and which faces of the pyramids it lights.

## What to deliver

All in `world/giza-town/`:

- `ground.md`: what was found, with a source for each number.
- `monuments.json`: one entry for each monument, with its name, position (x east, y north, in metres), base, height, turn, ground height and state.
- `height.png`: a 16-bit height map at least 6 km by 6 km, with the valley set to its ancient level. Say the metres for each pixel, the lowest and highest heights, the source, and the source's licence.
- `map.svg`: the place from above, to scale: the plateau, the monuments, the valley, the water, the edge of the desert, and the spots where the town could stand.

## The rules

- Real where it is known. Where it is not, give the best guess and mark it as a guess.
- Data and pictures from elsewhere: name the source and its licence. Put in the repository only what is in the public domain or may be shared under CC BY-SA 4.0. For the rest, give links.
- No story here, no script ([decision record 9](../decisions/0009-the-story-serves-the-game.md)).

## It is done when

The four files exist, every number has a source or is marked as a guess, and [job 29](0029-the-town-below-giza-in-grey.md) can build the plateau and the pyramids from them without asking anything. The creative director chooses the town's spot from the ones named.

Credit: not set. Credit numbers do not exist yet.
