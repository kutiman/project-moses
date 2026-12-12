# A New Kingdom town, street by street

| | |
|---|---|
| **Job** | [26](../../jobs/0026-a-new-kingdom-town-street-by-street.md) |
| **Prepared by** | Claude, an agent working with the creative director |
| **Date** | 2026-12-12 |
| **For** | [Decision record 24](../../decisions/0024-moses-in-the-streets-below-giza.md): Moses in the streets below Giza, at true scale, about 1250 BC. The town stands on the Sphinx road ([ground.md](ground.md)). |
| **The files** | This note; [`street-plan.svg`](street-plan.svg) and [`street-section.svg`](street-section.svg), a street from above and across, to scale; [`draw_street.py`](draw_street.py), which draws both from the sizes in the table below; the pictures, linked in [`art/reference/a-new-kingdom-town.md`](../../art/reference/a-new-kingdom-town.md) |

## What this is

No town of the time of Ramesses II has been dug below Giza, so the game invents one. This note says what a New Kingdom town was like, from the places where one can still be measured, and turns that into sizes to build to. [Job 31](../../jobs/0031-a-kit-of-mud-brick-houses.md), the kit of houses, and [job 27](../../jobs/0027-the-towns-plan-and-everything-the-street-holds.md), the town's plan, start from [the table of sizes](#the-sizes-to-build-to). They should not need to read anything else.

There is no story here and no script ([decision record 9](../../decisions/0009-the-story-serves-the-game.md)). Every claim names a source; the keys, such as (Bru p.54), are listed [at the end](#sources). Where sources disagree, both are given. A number nobody has measured is marked **guess**.

## Where the evidence comes from

Four places can still be measured:

- **Deir el-Medina**, the village of the royal tomb builders at Thebes. It is the right date: its houses as dug are those of the Ramesside age, the time of Ramesses II. Its excavator, Bernard Bruyère, measured it room by room (Bru). It was a special place, walled and planned for one trade, and its houses are those of craftsmen, not of the poor.
- **Amarna**, the city of Akhenaten, about a century earlier: the only whole New Kingdom city, from hovels to great estates (BAD, PEN, PET, BOR, SPE, UEE-Amarna). It was built fast on open desert, and was never as crowded as Thebes or Memphis (UEE-Amarna).
- **The town in Medinet Habu**, the houses that Ramesses III, a lifetime after Ramesses II, built inside his temple's wall, and the town that grew there after him (Höl IV, Höl V).
- **Kahun**, the town at Lahun, about 700 years older, from the Middle Kingdom (Pet90, Pet91). Under the working rules of [job 23](../../reports/which-ancient-egypt.md) it can be used only as something old.

Memphis itself, the great city 15 km south of Giza, is poorly known. Humble New Kingdom houses were dug at Kom Rabia near the temple of Ptah, but I could not read their publication (EES-Memphis). Tomb paintings show town houses of two and three storeys, which none of the four places above has kept (Davies 1929; UEE-tower).

**So the rule for the game:** build the houses of Deir el-Medina and Amarna, and lay them out more densely, as a town near Memphis was. Two-storey houses on the main street; one-storey houses in the lanes.

## The sizes to build to

The value in **Build to** is what job 31 and job 27 should use. The **Found** column gives the range in the sources, so a piece can vary within it. Sizes are in metres.

### Bricks and the grid

| Thing | Build to | Found | Sources |
|---|---|---|---|
| Mud brick, length × width × height | 0.36 × 0.18 × 0.10 | 0.32–0.40 × 0.15–0.20 × 0.08–0.13 | Bru p.250 (0.32–0.33 × 0.16 × 0.08–0.10); PEN p.65 (0.33–0.37 × 0.15–0.16 × 0.09–0.10); Höl IV (0.37 × 0.18 × 0.11); Höl V (0.36–0.38 × 0.18 × 0.09–0.11); a stair at Deir el-Medina 0.40 × 0.20 × 0.13 (Bru) |
| Mortar | between courses only, about 0.01 (**guess** for its thickness) | no mortar between bricks in a course, no regular bond | PEN |
| Floor slabs of brick | 0.40 × 0.40 × 0.07 | 0.30–0.43 square, 0.05–0.07 thick | Höl IV, Höl V, PEN |
| Grid for the kit | 0.5 (**suggestion**) | Houses were laid out in whole cubits of about 0.52 | Pet90 §39; Amarna village frontage 9 cubits 2 palms (BAD) |

A grid of 0.5 m is within 5% of the cubit, and nobody will see the difference. Job 31 may choose the cubit instead.

### Streets

| Thing | Build to | Found | Sources |
|---|---|---|---|
| Main street | 6 | 4–10 | Medinet Habu's Ramesside street about 6.5 (Höl IV); Amarna's cross streets 1.5–10 (BOR p.447) |
| Lane | 1.2 | 1.0–1.6 | Deir el-Medina about 1, too narrow for two people side by side or a donkey with two jars (Bru pp.18, 32); Medinet Habu's alley 1.6 (Höl IV); its later streets at most 1.5, crooked, with steps (Höl V) |
| Square | about 12 across | | the open place before Medinet Habu's temple (Höl IV); a small square inside Deir el-Medina's gate (Bru p.32) |
| Surface | beaten earth, swept of stones | | BAD p.78; Bru; never paved at Amarna (AP-central) |
| Drains | none | | Bru; BAD. Kahun had a stone gutter 0.56 wide down the middle of its streets (Pet91 p.7), but that is 700 years older |
| Steps in a lane | single steps where the ground climbs, rise about 0.2 | | Bru p.33; Höl V |
| Recess for a water jar | by the front door | | Bru p.33 |

### Walls

| Thing | Build to | Found | Sources |
|---|---|---|---|
| House outer wall, thickness | 0.36 (one brick's length) | 0.17–0.50 | Amarna village 0.35 (BAD p.113); Deir el-Medina rarely more than 0.5 (Bru p.19); New Kingdom house walls one half to one brick (UEE-tower) |
| Partition, thickness | 0.18 (one brick's width) | 0.13–0.18 | Amarna village 0.13 (BAD p.113) |
| Wall round a large house's court, height × thickness | 3.0 × 0.36 | 3.0–3.3 high | PEN; BAD (Hatiay 3.05, O49.23 3.33); thickness **guess** |
| Stone footing | rough stone up to 1.0, then brick (**choice**) | 0 to 2.5 | Ramesside Deir el-Medina houses are rough stone up to 2.5, often much less (Bru p.28). Deir el-Medina stands on stone desert; below Giza the town stands on silt, so less stone |
| One-storey house, height of the street front | 4.2 from the street to the parapet's top | outside walls 3–5 | Bru pp.18, 28 |
| Two-storey house, height of the street front | 6.6 | | made up from the storey heights below |
| Dado (a white band low on the walls inside) | 1.1 high, with a black line on top | 0.8–1.35 | Bru p.55; BAD p.67 |

### Storeys and roofs

| Thing | Build to | Found | Sources |
|---|---|---|---|
| Ceiling of an ordinary room | 2.5 | 1.8–2.5 | Deir el-Medina front room about 2.5, small rooms 1.8 (Bru pp.54, 58, 250) |
| Ceiling of the main room | 3.6 (**guess**) | the tallest room in the house | Bru p.65; Amarna's central hall rose above the rooms round it (BAD; PEN; SPE). Not measured anywhere |
| Upper storey | 2.5 (**guess**) | | shown in paintings (Davies 1929); never measured |
| Roof, total thickness | 0.35 | beams about 0.2, plus 0.10–0.25 of matting and mud | Bru p.28; BAD p.115 |
| Longest beam without a column | 2.7 | 2.4–2.7 | Pet91 p.6, at Kahun. A wider room needs a column carrying a beam |
| Parapet round the roof | 0.6 (**guess**) | | No source gives a height. Amarna's roofs "perhaps" had one (PEN). Old clay house models show a lip round the roof (MAA-414671) |
| Stair, width | 0.7 small house, 1.0 large house | 0.64–1.30 | Kahun 0.64–0.71 (Pet91); Medinet Habu G12 1.30 (Höl V) |
| Stair, rise × tread | 0.20 × 0.30 | | Amarna village (BAD) |

### Doors and windows

| Thing | Build to | Found | Sources |
|---|---|---|---|
| Front door, width × height | 0.85 × 1.9 | 0.70–1.07 wide | Hatiay at Amarna 1.88 × 0.70 (BAD p.108); "a man's height" (BOR); a foreman's house at Deir el-Medina about 1.0 wide (Bru p.42); Medinet Habu 0.82 (Höl IV) |
| Inner door, width × height | 0.70 × 1.8 | 0.67–0.75 wide | Höl IV; height **guess** |
| Door shape | rectangular | | Bru p.54. Kahun's arched doorways are Middle Kingdom (Pet90 §39) |
| Door leaf | one leaf of planks with cross-battens, 0.05 thick, on pivots top and bottom, opening inward | | THEBAN-doors; pivot sockets in a stone threshold (PEN) |
| Threshold | a stone slab with a pivot hole and a bolt socket | | PEN |
| Small house floor | 0.3 below the street, down two steps | 0.10–0.50 below | Deir el-Medina (Bru pp.54, 246–250); Medinet Habu's floors also step down inward (Höl V) |
| Large house floor | 0.3 above the street, up two steps | "a foot or two" up | Amarna houses on a podium (PET; PEN) |
| Window in a house | 0.40 wide × 0.50 high, wooden bars, no glass | | the one surviving at Deir el-Medina is 0.37 × 0.50 (Bru pp.70–71); small and high (BOR; SPE) |
| Window height in the wall | its top 0.3 under the ceiling (**guess**) | "near the ceiling" | BOR; SPE; Bru. Never measured |
| Stone window grille in a grand house | 1.0 × 1.0 × 0.15 | 1.03 × 1.03, 1.30 × 0.81 | palace of Ramesses III (MET-544719); palace of Merenptah at Memphis (PENN-window) |

### Inside

| Thing | Build to | Found | Sources |
|---|---|---|---|
| Column, shaft across × base across | 0.28 × 0.55 | shafts 0.23–0.30, bases 0.50–0.61 and 0.10–0.25 thick | Bru p.69; Höl IV (0.28 octagonal, 2.25 high); a palm trunk plastered and painted red (Bru p.69) |
| Grand column (large house hall) | 0.5 × 1.2 | | base 1.22 across at Amarna; the base is "rather more than twice" the shaft (PEN pp.68, 115) |
| Divan, a low platform in the main room | 0.20 high | 0.10–0.25 | Bru pp.65–66; BAD; Höl V |
| Lit clos, the raised and boxed platform in the front room | 1.70 × 0.80 × 0.75 high, with 3–5 steps | 1.70–2.10 × 0.80–1.20 × 0.75–1.00 | Bru p.56; Koltsida p.167. Only about half the houses had one |
| Wall niche | for a lamp at about 1.0 up | | BAD |
| Bread oven | 0.80 across, 0.75 high | 0.5–1.0 across | Bru pp.72–73; Samuel 2013 |
| Cellar under the main room | 3–4 deep, through a trapdoor | | Bru p.65 |

### House plans

| House | Build to | Found | Sources |
|---|---|---|---|
| Small | 5 × 12, one storey and a roof terrace, about 4 rooms | 4.5–6 wide × 7.5–20 deep; about 70 m² at Deir el-Medina | Bru p.18 (5–6 wide); BAD p.65 (5 × 15); Snape (13–27 long, average 20); Amarna village about 5 × 10 (BAD) |
| Middling | 10 × 12 core, two storeys, 6–10 rooms | 8–10 square on the ground; 100–170 m² | Amarna clerks' houses 8.75 × 6 and 8 × 8, the "typical villa core" about 10 square (BAD pp.93, 117); Amarna's houses split at about 100 m² (CAM) |
| Large | a house of 25–35 a side in a walled court of 50–60 a side | | Nakht's house 35 × 26 with 30 ground-floor rooms (BAD p.100); Hatiay's estate about 54 square (BAD p.108); T36.11 about 64 × 46 (PEN p.102) |

## The streets

**Width.** Two kinds of street were found in every place. A few wide ones carry the traffic. Medinet Habu's street, under Ramesses III, was about 6.5 m (Höl IV). Amarna's cross streets were anything from 1.5 to 10 m, and Borchardt wrote "(!)" after the 1.5 (BOR p.447). Nobody has measured the great Royal Road at Amarna; figures of 40 m and 48 m have no good source (the Amarna researcher's note). Between them run lanes about a metre wide: at Deir el-Medina a donkey with two water jars squeezed through with difficulty (Bru p.18). Lanes bent at right angles, ran into dead ends, and opened into small squares (AP-main; SPE; BAD p.63).

**Surface.** Beaten earth, the desert's stones swept off (BAD p.78). Nobody paved a street. In Amarna's central city the horse dung lies up to 15 cm deep (AP-central).

**Drains.** There were none at Amarna or Deir el-Medina (BAD; Bru). Bathrooms drained into the ground (BAD). Kahun's gutters are 700 years older and belong to a different age.

**Rubbish.** It went to dumps outside the houses: pits over 3 m deep (PEN), dumps outside the walls (AP-WV; Bru p.5), heaps behind the roadside houses (PEN), and old silos filled with rubbish (YALE-Edfu). Rubbish was burnt outside the town (BAD). The poorest houses at Amarna were built on top of old rubbish pits (PEN pp.43–44).

**Shade.** Bruyère thought it "almost certain" that Deir el-Medina's lanes were roofed with palm fronds that let the light through in spots (Bru pp.27–28, 32). His evidence was that house fronts were whitewashed while the inner corridors were left grey. It is his reading, not something dug (Wikipedia says only "may have been covered"). For the game: palm-frond covers over some lanes, never over the main street.

**The light.** On the Sphinx road the main street runs east to west. In Peret the sun rises 26–41° off the street's line in its first two hours in midwinter, and 8–22° by March. With houses about 5 m high on each side of a 6 m street, the street floor stays in shade for the first hour or more in midwinter, and about 40 minutes by March. The house fronts on the north side, which face south, are lit first, from the top down. Worked out from the sun in [ground.md](ground.md). This corrects ground.md, which said that east–west streets fill with light along their length at once. They do later in the morning. The lanes, running north to south, stay in shade all morning.

## The houses

### The small house: Deir el-Medina's order of rooms

The Ramesside house at Deir el-Medina is a narrow strip, 5 to 6 m wide, sharing its side walls with its neighbours (Bru p.18; Koltsida p.165). Badawy gives 5 × 15 m (BAD p.65). Snape gives lengths of 13 to 27 m, averaging 20 m. These two disagree; the drawing uses 12 m, nearer Amarna's 10 m village houses (BAD), to fit a town. From the street inward (Bru pp.50–51, 65):

1. **The front room.** You step down two or three steps from the street into it: its floor is 0.4 to 0.5 m below the street (Bru p.54). Individual houses go from 0.1 to 0.45 m (Bru pp.246–250). Its ceiling is about 2.5 m, of palm trunks left showing, with a small vent in the roof for light (Bru pp.54, 58). Its walls are white to about 1.1 m, with a black line on top, and grey mud plaster above (Bru p.55). In about half the houses, against one wall, stands the **lit clos**: a brick platform 1.70 × 0.80 m and 0.75 m high, climbed by three to five steps, sometimes boxed in up to the ceiling with a little doorway, and painted with Bes (Bru pp.56–58; Koltsida; Weiss). What it was for is argued over. Whether this room even had a roof is argued too: Koltsida thinks it was an open court, and Weiss points to the stone columns found in it (Weiss n.25).
2. **The main room.** One step up, about 0.25 m (Bru p.65). Bruyère's summary puts it at street level (Bru p.50), and Snape says two or three steps up. It is the largest room and the tallest, with one column, sometimes two (Bru p.69). Along one wall runs the **divan**, a low platform 0.2 m high with arm walls 0.6–0.7 m high (Bru pp.65–66). Windows with wooden bars sit high in its walls (Bru pp.70–71). False doors are painted on the walls in 18 houses (Bru p.67). Under it a trapdoor leads down to a cellar 3 to 4 m deep (Bru p.65).
3. **One or two small rooms,** grey, with low ceilings of 1.8 m (Bru pp.71, 250).
4. **A corridor.**
5. **The kitchen,** at the back, its walls of rough stone and never whitewashed, open to the sky or roofed with branches and palm leaves so the smoke can get out (Bru p.72). In it stand an oven, mortars sunk in the floor, a kneading trough and water jars, and the stair to the roof (Bru pp.72–73).

The doors go through in alternating corners, so that from the street you can see through the house to the back (Bru pp.50–51).

**Storeys.** At Deir el-Medina, one. Bruyère says the walls were too thin to carry more, and the roof was a terrace (Bru pp.18, 28), and Snape agrees. A Memphis University page says "two stories" (MEMPHIS), which goes against the excavator. The new survey found that only 21 houses can be shown to have had a stair to the roof (Gobeil pp.178–179). It also found that Bruyère's plan shows walls and stairs that are not there on the ground, so details from that plan need care.

### The middling house: Amarna's plan

The Amarna house is square, not long, and has its own way in (PET; PEN; BAD; SPE):

1. Steps or a ramp up to the door. Many houses stand on a brick podium "a foot or two" high (PET; PEN).
2. A small dark porch.
3. A broad hall across the front, about twice as wide as it is deep, lit by high windows (SPE; BAD). It faces north or west, to the cool wind (SPE).
4. The square **central hall**, with one column in a small house and four in a larger one (PET; PEN). Its walls rise above the rooms round it, with windows under its roof (BAD; PEN; SPE). Petrie disagreed: he found no such windows and thought the hall was lit through its wide door (PET §38). In it stand a low divan, a hearth in front of it, a stone slab for washing, and niches.
5. The stair to the roof, found in most houses (UEE-Amarna). On the roof over the front hall stood a light loggia with columns (PEN; BAD).
6. Behind, the private rooms: a bedroom with a raised niche for the bed, and a bathroom and latrine (BAD p.95; PEN).

At Amarna the houses spread out. In a town near Memphis they would be pressed together and built upward. Tomb paintings show New Kingdom town houses of two and three storeys (UEE-tower). The painting in the tomb of Djehutynefer, about 1420 BC, shows three levels, with weavers in a room below ground and the master upstairs (TT104; Galczynski 2024; Davies 1929). Some scholars doubt that it is a true section through a house. Walls stayed thin, one half to one brick, until after the New Kingdom (UEE-tower). For the game: middling houses have two storeys on the main street, and the richest have three.

### The large house

A great Amarna house stands inside its own wall, 3 to 3.3 m high (PEN; BAD), with a gate between two small towers. A path lined with trees leads past a little open-air chapel and turns to the house. East of the house are the services: a kitchen, servants' rooms, a bakery with its ovens, stables with mangers and tethering stones, granaries and a well (PEN; BAD). Nakht's house is 35 × 26 m with 30 rooms on the ground floor (BAD p.100); its compound is larger. Pendlebury writes of "the inevitable pond", but Badawy says the "ponds" were damp ground round the wells (BAD p.97). One or two such houses might stand at the edge of the town, where there is room.

### Walls, bricks and stairs

Bricks are of Nile mud mixed with sand, the good ones on the faces and the seconds inside (AP-MB). They were laid with mortar between the courses only, with no regular bond (PEN). The sizes are in the table. At Deir el-Medina the Ramesside houses stand on rough stone up to 2.5 m high, then brick (Bru p.28). Stairs rise 0.2 m a step on a 0.3 m tread (BAD). At Kahun they run in two flights with a turn, each flight 0.64–0.71 m wide (Pet91). At Deir el-Medina the steps are limestone slabs, often under a pointed brick vault, with a cupboard under the flight (Bru pp.29, 71).

## Roofs

**How they were made.** Beams of palm trunk, or forked tamarisk, run from wall to wall, or to a beam carried on a column (UEE-mud; Bru p.28). On them lie palm fronds, reeds, rush and durra stalks in crossed layers bedded in mud, 0.10 to 0.20 m thick (Bru p.28). At Amarna the roof was poles, then sticks, then twigs, then mud, 0.1 to 0.25 m (BAD p.115). Where people walked, the roof was topped with mortar and broken pottery and then sanded; other parts got limestone chips (Bru p.28). From below, the beams showed, and at Deir el-Medina the ceilings were never painted (Bru p.28). At Amarna the rich painted theirs: white with pink rafters, beams in chequers, and in Nakht's house a rich blue (PEN; BAD). Storerooms could have brick vaults (UEE-mud; Höl IV).

**What stood on them.**

- **Light shelters** of brushwood and reeds (Bru p.72).
- **Ovens.** Pieces of an oven were found in the fallen roof of a house at Amarna's village, and the excavators think other ovens were on roofs too (Samuel 2013).
- **A loggia** of light columns over the front hall in Amarna's houses (PEN; BAD).
- **Granaries.** Davies's painting of Djehutynefer's house is read by some as showing granaries on the roof. I could not confirm it, so this is **weak**. In the game, small round bins on some roofs.
- **Sleeping, storing and cooking** in the warm months (ENC, a secondary source). Herodotus says people slept on roofs to escape the mosquitoes, but he wrote 800 years later (UEE-tower). Peret is the cool season, so in the game people do not sleep on the roofs.
- **Wind catchers** (malqaf), sloping hoods that turn the north wind down into the house. They are known from Middle Kingdom clay house models (MET-544249; MAA-556453). They are said to appear in the house drawn in the Book of the Dead of Nakht, about 1300 BC, and in a painting in the British Museum; I could not confirm either, so this is **weak**. Under the working rules a thing from the Middle Kingdom belongs as old. In the game, a few wind catchers on the larger houses.
- **A parapet.** No height is known (see the table).

## Doors, windows and thresholds

**Doors.** Doorways at Deir el-Medina are rectangular (Bru p.54). The front door has one wooden leaf, turning on pivots between a stone or wooden threshold and lintel (Bru p.54). No door leaf from a house survives. Those from tombs are planks of sycomore fig or cedar joined with dowels and cross-battens, about 5 cm thick. They open inward and are fastened with bolts that were tied and sealed (THEBAN-doors; MFA-bolt). Thresholds are stone, with a hole for the pivot and a socket for the bolt (PEN). Sizes are in the table.

**What was painted on them.** At Deir el-Medina every door and doorframe, inside and out, was painted red ochre in Ramesside times, over older carving (Bru pp.33, 41–42). Snape says only "sometimes", and a popular site says "red doors" (WEAK). At Amarna, lesser houses had red-painted brick jambs (PEN), Hatiay's thresholds were red (BAD p.108), and Ramose's frames were red-brown with yellow hieroglyphs and yellow door leaves (BOR). The jambs often carried the family's names (Bru p.4). Rich houses had limestone frames carved with the owner's name and titles, and on the lintel the owner adored the king's names (PEN). From the 18th Dynasty on, doorframes and lintels also carried scenes of worship (UEE-religion).

One lintel at Deir el-Medina, from house NE XIII, painted red, names a man called Mesu, the name Moses (Bru p.42). Bruyère wondered in a footnote whether red lintels had to do with the blood on the doorposts of Exodus 12. That is his guess and no more. It is a fact the game may use; this note does not.

**Windows.** Small and high, close under the ceiling, with no glass (BOR; SPE; PEN; Bru). They had wooden bars or a stone grille (Bru pp.70–71; BAD p.35). Some grilles were only painted on, for symmetry (PEN; BAD). Few windows look onto the street: the light comes in from above.

## Colour

What survives:

- **Outside.** At Deir el-Medina the house fronts were whitewashed and the lanes were white, and the village wall was plastered white (Bru pp.29, 32). At Medinet Habu walls were "always plastered with mud and whitewashed both inside and outside" (Höl IV). At Amarna the outsides were mud brick with a mud render, the fronts often whitewashed (PEN). Small houses and huts were usually left bare (AP-MB). These disagree only in degree.
- **Doors** were red, as above.
- **Inside.** A white dado to about 1.1 m, then a black line, then grey mud plaster (Bru p.55). At Amarna's village, painted panels start about 0.2 m above the floor (BAD). Ramose's hall at Amarna had greenish-brown walls, red-brown columns on white bases, and red-brown frames (BOR). Floors were beaten earth, and in better rooms plastered white or red (Bru p.29).
- **Painting** of Bes and Taweret, lotus friezes and ducks (BAD; PEN; Bru pp.57–58; UEE-religion).

**For the game:** the fronts on the main street are whitewashed, and the white is worn and dusty at the foot of the walls. Back walls, lane walls and the poorest houses are grey-brown mud, with bare brick where the render has fallen. Doors and frames are red ochre. Inside, a white band low on the walls with grey above. The main street is the brightest place in town; the lanes are dark.

## What else stands in a town

- **Bread ovens.** A cylinder of clay with thick walls, like the tannour of the Near East: a fire is kept in it to embers, and the dough is slapped onto the inside wall (Samuel 2013). They were 0.5 m across in Amarna's village and about 1 m in a temple bakery (Samuel 2013). Deir el-Medina's are 0.8 m across and 0.75 m high (Bru pp.72–73). Only about half of Amarna's village houses had one, some of them on the roof (Samuel 2013). At Amarna, poorer neighbours shared ovens by the well (UEE-water). There were bakeries with rows of ovens, one with seven (BAD).
- **Grinding.** Grain was pounded in a limestone mortar sunk in the floor, built up with a rim of mud, and then ground on a saddle quern of granite or sandstone, one person to a quern (Samuel 2013). Most houses at Amarna's village had a mortar.
- **Granaries.** Paired beehive bins of mud brick, filled from the top by a stair between them and emptied through a little door at the foot (BAD; PEN). A large house had several, up to 11 or 16 (AP-north; PEN). Household bin sizes were not found: build them about 2 m across and 3 m high (**guess**). At Edfu, a town's granaries were up to 6.5 m across (YALE-Edfu).
- **Wells.** By the time of Ramesses II, plain shaft wells, rarely more than 2 m across, had mostly replaced Amarna's older wells with stairs down into them (UEE-water). Water was drawn up by jar and rope. Large houses had a well in the court; poorer neighbours shared one in an open space, often next to shared ovens and bins (UEE-water). Below Giza the water lies only a few metres down, in the valley floor.
- **Water carriers.** Deir el-Medina had no well. About 70 water carriers are named in about 200 ostraca; under Ramesses II one carrier with donkeys served four or five households, about 95 litres a day for each (UEE-water). A jar 1.5 m across stood by the gate, with a guard (UEE-water). Houses kept water in big jars (zir) on stands at their fronts (AP-WV; BAD).
- **The shaduf**, a pole with a weight that lifts a bucket 1 to 3 m. It is New Kingdom, from the 18th Dynasty, and is shown only in gardens and vegetable plots, never in the fields of grain (UEE-cereals). In Ipuy's tomb, of the time of Ramesses II, it draws from a canal (MET-ipuy).
- **Shrines.** Most houses had no built shrine. They had niches for small figures and portable offering tables (UEE-religion). "Nearly all" Deir el-Medina houses had niches (Wikipedia-DeM). Some had a small stepped altar of brick (BAD p.68; UEE-religion). The gods of the house were Bes, Taweret and Hathor, and the family's ancestors, as small busts (UEE-religion). Outside Amarna's village stood about 23 small chapels (AP-WV).
- **A market.** The word for a river bank, *mryt*, also meant market, and tomb paintings put the market at the water (UEE-econ). There were stalls under awnings, men and women selling, women selling what their house had too much of, especially cloth (UEE-econ). Kenamun's tomb shows ships from the Levant at a quay, stalls selling cloth, sandals and food, and scales (ULB-Kenamun). There were no coins: things were valued in grain, copper, silver and linen, with the deben, about 90 g, as the unit (UEE-econ). For the game, the market is where the town meets the water, on the canal or harbour to its east. Where that is belongs to job 27.
- **Workshops.** At Amarna, workshops gathered in clusters, especially the sculptors' at the north end of the main city (UEE-Amarna). The sculptor Thutmose's estate had his house, granaries, stables, an open yard under light roofs, a plaster studio, and a row of workers' houses (LAB). Every larger house wove its own cloth (Galczynski 2024).
- **Animal pens.** Outside Amarna's village stood low pens of brick and stone, with a curved enclosure in one corner and stone troughs, for pigs fed on grain. Goats were kept apart, and there were mangers in the main street (AP-WV). Inside, a manger and tethers stood in the front hall of each village house (BAD). Large houses had stables (PEN).
- **Animals in the street.** Donkeys carried water, wood and dung (UEE-water; EXARC). There were dogs, buried in two cemeteries at Amarna (AP-fauna). People kept cattle, sheep, goats, pigs, ducks and geese (Wikipedia-cuisine). There were **no chickens** before Greek times (Wikipedia-cuisine), and **no camels** (job 23's rules).
- **Gardens and trees.** Nebamun's garden painting has a pool with fish and birds, and sycomore figs, date palms and dom palms round it (BM-Nebamun). Tamarisk was planted for shade (UEE-tamarisk). Trees were planted in pockets of river mud (PEN). Amarna's villagers kept garden plots outside their wall (AP-WV).
- **Fuel, smoke and light.** Fires burned dung cakes, straw and acacia wood, with tamarisk second (EXARC; UEE-tamarisk). Donkey-loads of dung and of wood are written down in the ostraca (EXARC). Lamps were bowls of oil with a linen wick (ENC). In winter a jar of embers stood in the main room (ENC). In Peret mornings are cool, so there is smoke over every roof.
- **The town's edge.** Deir el-Medina and Amarna's village were walled, but they were planned villages for one trade. Deir el-Medina's first wall was 1.25 m thick and perhaps 6 to 7 m high (Bru p.29); Amarna's village wall was 0.75–0.8 m thick (WIKI-WV). Ordinary towns came to be walled "from the end of the New Kingdom onward" (UEE-tower). So in 1250 BC a town below Giza could well be open. It would end where the houses end, then the dumps, the pens, the gardens and the fields. This is my inference. Job 27 decides.

## The first hour of the day

This is the thinnest evidence of all. What is known:

- People woke with the sun and went to work with it. "When you have dawned they live" (Great Hymn to the Aten, about 1350 BC; Wikipedia-Aten).
- In every temple the day's rite began at sunrise. The priest opened the shrine, cleaned and dressed the god's image, and set its meal before it (Wikipedia-temple). At the end of the Sphinx road stood the Sphinx, worshipped as Horemakhet, with the small temples of Amenhotep II and Thutmose I beside it ([ground.md](ground.md)).
- Water and supplies came every day by donkey (UEE-water). Firewood may have come daily too, by a rota (**weak**).
- Bread was made every day, by the women of the house, with servants to grind at Deir el-Medina (Wikipedia-DeM; Samuel 2013).

That these things were done in the first hour is a reasonable guess, not a fact. For the game, in the first hour of a Peret morning: smoke from dung fires over the roofs; the sound of pounding and grinding; women at the ovens; water carriers and their donkeys coming up from the well with jars; goats and pigs let out; men going out to the fields and the quarries; and, at the end of the street, the pyramids lit while the street is still in shade.

## What is not known, and how the game invents it

| Not known | The game's choice |
|---|---|
| What a town below Giza looked like | Deir el-Medina's houses and Amarna's plans, packed as densely as a town near Memphis and built upward on the main street |
| Exact storey and ceiling heights | 2.5 m rooms, a 3.6 m main room, upper floors of 2.5 m |
| Parapet height | 0.6 m |
| Window sizes, except one at Deir el-Medina | 0.40 × 0.50 m, high in the wall |
| Door heights | 1.9 m front doors, 1.8 m inner doors |
| Widths of Amarna's great roads | The main street is 6 m, after Medinet Habu |
| Household granary sizes | About 2 m across and 3 m high |
| Whether the town had a wall | Open, ending in dumps, pens and gardens (job 27 decides) |
| What was on Djehutynefer's roof | Small round bins on some roofs, a few wind catchers on the larger houses |
| What happened at dawn | As above |

Where a number has to be invented, it is invented in mud brick and from the Amarna plan, as the job 23 report says.

## The drawings

[`street-plan.svg`](street-plan.svg) shows 40 m of the main street from above. On the north side is a row of small houses in Deir el-Medina's order of rooms, with a lane between them. On the south side is a middling house in its walled court, and more small houses.

[`street-section.svg`](street-section.svg) cuts across the street looking west, toward the Sphinx and the pyramids. On the south side is a one-storey house with its floor below the street; on the north side, a two-storey house with a granary on its roof. A man and a donkey give the scale.

Both are made by [`draw_street.py`](draw_street.py) from the same sizes as the table, so a change in one is a change in both. Run it with `python3 draw_street.py`. These are a study of sizes, not the town's plan, which is job 27's.

![A stretch of the main street from above, to scale](street-plan.svg)

![Across the main street, looking west, to scale](street-section.svg)

## Sources

**Excavation reports and books**

- **Bru**: B. Bruyère, *Rapport sur les fouilles de Deir el Médineh (1934–35) III: Le village*, FIFAO 16, Cairo 1939. Printed page numbers. [archive.org](https://archive.org/download/FIFAO16/FIFAO%2016%20Bruy%C3%A8re%2C%20Bernard%20-%20Le%20village%2C%20les%20d%C3%A9charges%20publiques%2C%20la%20station%20de%20repos%20du%20col%20de%20la%20vall%C3%A9e%20des%20rois%20%281939%29%20LR.pdf)
- **BAD**: A. Badawy, *A History of Egyptian Architecture* III, *The Empire*, 1968. [archive.org](https://archive.org/details/Badawy1968)
- **PEN**: J. D. S. Pendlebury, *Tell el-Amarna*, 1935. [archive.org](https://archive.org/details/Pendlebury1935)
- **PET**: W. M. F. Petrie, *Tell el Amarna*, 1894. [archive.org](https://archive.org/details/tellelamarna00petr)
- **BOR**: L. Borchardt, "Excavations at Tell el-Amarna, Egypt, in 1913–1914", Smithsonian Report for 1915. [archive.org](https://archive.org/details/excavationsattel00borc)
- **Höl IV**: U. Hölscher, *The Excavation of Medinet Habu* IV, OIP 55, 1951. [ISAC](https://isac-assets.s3.amazonaws.com/isac-publications/oip55.pdf)
- **Höl V**: U. Hölscher, *The Excavation of Medinet Habu* V, OIP 66, 1954. [ISAC](https://isac-assets.s3.amazonaws.com/isac-publications/oip66.pdf)
- **Pet90**: W. M. F. Petrie, *Kahun, Gurob and Hawara*, 1890. [archive.org](https://archive.org/details/kahungurobhawara00petr)
- **Pet91**: W. M. F. Petrie, *Illahun, Kahun and Gurob*, 1891. [archive.org](https://archive.org/details/cu31924086199514)
- **Davies 1929**: N. de G. Davies, "The town house in ancient Egypt", *Metropolitan Museum Studies* 1 (1929), 233–255. Not read; known through Galczynski 2024 and Wikipedia's [TT104](https://en.wikipedia.org/wiki/TT104).
- **Snape**: S. Snape, *The Complete Cities of Ancient Egypt*, 2014. Read through a secondary copy; cite the book.

**Articles**

- **SPE**: K. Spence, "Settlement structure and social interaction at el-Amarna", 2010. [PDF](https://www.austriaca.at/0xc1aa5572%200x00238951.pdf)
- **CAM**: A. Stevens, "Death and the City", *Cambridge Archaeological Journal* 2017, citing Kemp's survey of 793 houses.
- **LAB**: D. Laboury, on the workshop of Thutmose, 2025. [ORBi](https://orbi.uliege.be/bitstream/2268/316950/1/Laboury_D_Workshop%20Thutmose_Proceedings%20British%20Academy%20274%202025.pdf)
- **Koltsida**: A. Koltsida, a study of the so-called elevated bed in Deir el-Medina houses, *SAK* 35 (2006). [PDF](https://mqtrinh.github.io/other/egyptian/deir-el-medina/koltsida_study-of-the-so-called-elevated-bed-in-deir-el-medina-houses.pdf)
- **Weiss**: L. Weiss, "Personal religious practice: house altars at Deir el-Medina", *JEA* 95 (2009). [PDF](https://mqtrinh.github.io/other/egyptian/deir-el-medina/weiss_personal-religious-practice-house-altars-at-deir-el-medina.pdf)
- **Gobeil**: C. Gobeil et al., the new survey of the village, *BIFAO* 123 (2023). [IFAO](https://www.ifao.egnet.net/bifao/123/7/)
- **Samuel 2013**: D. Samuel, on bread and ovens at Amarna, *The Sun* 19.2 (2013). [PDF](https://www.theamarnaresearchfoundation.org/Articles/Sun2013%20Fall%20Vol%2019%20No%202.pdf)
- **Galczynski 2024**: *Arts* 13(6):171, on weaving and the Djehutynefer painting. [MDPI](https://www.mdpi.com/2076-0752/13/6/171)
- **EXARC**: on fuel in New Kingdom Egypt. [EXARC](https://exarc.net/ark:/88735/10398)

**UCLA Encyclopedia of Egyptology (UEE)**

- **UEE-Amarna**: A. Stevens, "Tell el-Amarna", 2016. [eScholarship](https://escholarship.org/uc/item/1k66566f)
- **UEE-DeM**: J. Toivari-Viitala, "Deir el-Medina (Development)", 2011. [eScholarship](https://escholarship.org/uc/item/6kt9m29r)
- **UEE-mud**: V. L. Emery, "Mud-Brick Architecture", 2011. [eScholarship](https://escholarship.org/uc/item/4983w678)
- **UEE-tower**: M. Lehmann, "Tower Houses", 2021. [eScholarship](https://escholarship.org/uc/item/6c57f675)
- **UEE-water**: D. Driaux, "Community Water Supply". [eScholarship](https://escholarship.org/uc/item/6js6t0wh)
- **UEE-religion**: A. Stevens, "Domestic Religious Practices", 2009. [eScholarship](https://escholarship.org/uc/item/7s07628w)
- **UEE-econ**: B. Haring, "Economy", 2009. [eScholarship](https://escholarship.org/uc/item/2t01s4qj)
- **UEE-cereals**: C. Malleson, "Cereals". [eScholarship](https://escholarship.org/uc/item/9430w91s)
- **UEE-tamarisk**: "Tamarisk". [eScholarship](https://escholarship.org/uc/item/5643w0c3)

**The Amarna Project**

- **AP-main**, **AP-central**, **AP-north**, **AP-WV**: the pages on the [main city](https://www.amarnaproject.com/amarna-the-place/main-city/), the central city, the north suburb and the [Workmen's Village](https://www.amarnaproject.com/amarna-the-place/workmens-village/).
- **AP-MB**: [Mud brick and termites](https://www.amarnaproject.com/mud-brick-and-termites-in-amarna/).
- **AP-fauna**: [Faunal remains](https://www.amarnaproject.com/our-work/biological-remains/faunal-remains/).

**Museums**

- **MET-544719**: window grille from a palace of Ramesses III. [Met](https://www.metmuseum.org/art/collection/search/544719)
- **MET-544249**: a soul house, Middle Kingdom. [Met](https://www.metmuseum.org/art/collection/search/544249) Known from a search summary only.
- **MET-ipuy**: Ipuy's garden scene, facsimile 30.4.115. [Met](https://www.metmuseum.org/art/collection/search/557816)
- **MAA-414671**, **MAA-556453**: soul houses in Cambridge. [414671](https://collections.maa.cam.ac.uk/objects/414671), [556453](https://collections.maa.cam.ac.uk/objects/556453)
- **MFA-bolt**: a wooden door bolt from Thebes. [MFA](https://mfaboston6.emuseum.com/objects/130294/door-bolt)
- **PENN-window**: the limestone window from Merenptah's palace at Memphis. [Penn](https://web.sas.upenn.edu/discentes/2019/03/31/artifact-analysis-a-windows-view-into-egyptian-society)
- **BM-Nebamun**: Nebamun's garden. [Smarthistory](https://human.libretexts.org/Bookshelves/Art/SmartHistory_of_Art_2e/02%3A_SmartHistory_of_Art_II-_Ancient_Mediterranean/08%3A_Ancient_Egypt/8.03%3A_Middle_and_New_Kingdom/8.3.06%3A_Paintings_from_the_Tomb-chapel_of_Nebamun)
- **THEBAN-doors**: the Theban Mortuary Temples Project on door leaves. [thebanproject.com](https://thebanproject.com/on-the-threshold-of-the-house-of-eternity-door-leaves-and-tomb-doors/)

**Others**

- **YALE-Edfu**: the granaries at Tell Edfu. [Yale](https://egyptology.yale.edu/expeditions/current-expeditions/tell-edfu-project/governors-residence-zone-1)
- **EES-Memphis**: the Survey of Memphis. [EES](https://www.ees.ac.uk/resource/the-survey-of-memphis.html)
- **ULB-Kenamun**: the market in Kenamun's tomb. [ULB](https://ancmed.ulb.be/details.php?row=2)
- **ENC**: *World Eras*, "Housing and lighting", a secondary source. [encyclopedia.com](https://encyclopedia.com/history/news-wires-white-papers-and-books/housing-and-lighting-amarna-house-and-villa)
- **MEMPHIS**: University of Memphis, Deir el-Medina. [memphis.edu](https://memphis.edu/egypt/resources/colortour/westbank5.php)
- **WIKI-WV**, **Wikipedia-DeM**, **Wikipedia-Aten**, **Wikipedia-temple**, **Wikipedia-cuisine**: the Wikipedia articles [Workmen's Village, Amarna](https://en.wikipedia.org/wiki/Workmen%27s_Village,_Amarna), [Deir el-Medina](https://en.wikipedia.org/wiki/Deir_el-Medina), [Great Hymn to the Aten](https://en.wikipedia.org/wiki/Great_Hymn_to_the_Aten), [Egyptian temple](https://en.wikipedia.org/wiki/Egyptian_temple), [Ancient Egyptian cuisine](https://en.wikipedia.org/wiki/Ancient_Egyptian_cuisine).

Some sources could not be read and are worth reading next: Davies 1929; Spence 2004, "The three-dimensional form of the Amarna house" (*JEA* 90); Jeffreys 2006, the New Kingdom houses at Kom Rabia, Memphis; and Kemp and Garfi 1993, the survey of Amarna, which may give the widths of its great roads.
