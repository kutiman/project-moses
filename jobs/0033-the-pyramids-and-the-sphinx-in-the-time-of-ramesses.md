---
title: The pyramids and the Sphinx in the time of Ramesses
kind: Build
area: The world
subject: Art / Models; Art / Textures and materials
size: Large
files: game/assets/giza/
depends: Job 25, the monuments' sizes and states
state: open
posted: 2026-12-12
posted_by: Claude, for the creative director
---
# The pyramids and the Sphinx in the time of Ramesses

## The goal

Above the roofs of the town stand the pyramids of Giza, as they stood around 1250 BC ([decision record 24](../decisions/0024-moses-in-the-streets-below-giza.md)): already 1,200 years old, still cased in white stone, at their true size. Make them, and the Sphinx below them.

## What to make

From the sizes, places and states in [job 25](0025-the-real-ground-below-giza.md)'s `monuments.json`:

- **The three great pyramids,** cased in white limestone, with the wear of twelve centuries: weathering, dark streaks where water ran, sand drifted against the bases, and whatever job 25 finds was missing or broken.
- **Their tips as pieces of their own.** Take A paints a gilded tip. Whether the game's pyramids have one is a question of the look, open in record 24. Make the tip separate so both can be shown.
- **The queens' pyramids, the causeways and the temples,** in simpler forms. From the town most of them are low shapes on the plateau's edge.
- **The forecourt at the end of the walk,** seen close. [Job 27](0027-the-towns-plan-and-everything-the-street-holds.md)'s road ends between the Sphinx temple and the temple of Thutmose I, before the door of Amenhotep II's temple, 60 m from the Sphinx. Their fronts, their shut doors and the Sphinx's enclosure wall of mud brick need the detail of things seen close (lines 66 to 69 of [its list](../world/giza-town/kit-list.md)).
- **The Sphinx,** in the state job 25 finds for the time: cleared of sand by Thutmose IV, with his stele between its paws and the mud-brick wall around its hollow. Traces of paint, if job 25 finds them.
- **The surface of the plateau** around them, if [job 13](0013-sand-rock-and-white-stone.md) has not made it by then.

## The rules

- True sizes and true places. Read them from `monuments.json`; do not move anything by eye. If a number seems wrong, correct it in job 25's files, with a source.
- The pyramids are seen from 1 to 2.5 km, so they need little geometry and a texture that holds up at that distance. [The report for job 10](../reports/asset-budget-and-storage.md) gives up to 20,000 triangles and textures of 2048 for a thing only seen far off. The Sphinx may be seen nearer, from the edge of the desert: give it a nearer level of detail.
- `.glb` for the game and the source files, with a note on how each was made and with which tool.

## It is done when

They stand in the grey town ([job 29](0029-the-town-below-giza-in-grey.md)) in first light ([job 30](0030-first-light-over-the-town.md)), seen from the street, from the roof and from the edge of the desert. People who look say they look like stone 1,200 years old, and choose them.

Credit: not set. Credit numbers do not exist yet.
