---
title: The fields, the canal and the road to the Sphinx
kind: Build
area: The world
subject: World and Level Design / World map and locations; Art / Models; Art / Textures and materials
size: Medium
files: game/assets/town/land/
depends: Job 27, the plan. Job 13 for the surfaces; flat colour will do until then
state: open
posted: 2026-12-12
posted_by: Claude, for the creative director
---
# The fields, the canal and the road to the Sphinx

## The goal

The town below Giza stands on a mound in the green valley, with water all round it ([decision record 24](../decisions/0024-moses-in-the-streets-below-giza.md)). Moses walks out of it on a raised road across the fields to the Sphinx. Make the land between: what he walks on, and what stops him leaving the road.

## What to make

From [job 27's plan](../world/giza-town/kit-list.md) and its `plan.json`, lines 59 to 65 of its list:

- **The canal** east of the town, 14 m wide: water, earth banks, and the landing's quay with steps down to the water.
- **The ditches:** one round the foot of the mound, and one along each foot of the road. Each is 2 m wide and 1 m deep, with water. They are what stop the player, so they must read clearly as water that he does not walk into.
- **The dyke road:** an earth bank 1.5 m high and 4 m wide on top, 589 m long, worn by feet and hooves.
- **The fields of Peret:** squares of green barley, emmer and flax, with wet dark earth between them and small channels. They are seen from the road and never walked on. They are seen close at its edges and out to a kilometre.
- **Palm groves and lone palms** in the fields. Use the date palm from [job 32](0032-the-things-of-the-street.md).
- **Soon after (B):** boats at the quay, sails furled, with no triangular sails ([the report for job 23](../reports/which-ancient-egypt.md)). The valley to the east, behind Moses, with the river and the far hills, seen when he turns round.

## The rules

- True sizes and places, from `plan.json`. The water is real water, not a painting.
- Inside the budget in [the report for job 10](../reports/asset-budget-and-storage.md). The fields are ground, made of tiling surfaces and scattered plants. The palms are kit pieces, drawn as MultiMesh.
- Make the files `.glb` for the game, with the source files and a note on how each was made and with which tool.

## It is done when

The road can be walked from the town to the temples in [job 29](0029-the-town-below-giza-in-grey.md)'s grey town, between green fields and water. The player cannot leave it, and nothing that stops him looks like a wall of air.

Credit: not set. Credit numbers do not exist yet.
