# The real ground below Giza

| | |
|---|---|
| **Job** | [25](../../jobs/0025-the-real-ground-below-giza.md) |
| **Prepared by** | Claude, an agent working with the creative director |
| **Date** | 2026-12-12 |
| **For** | [Decision record 24](../../decisions/0024-moses-in-the-streets-below-giza.md): Moses in the streets below Giza, at true scale, about 1250 BC |
| **The files** | This note; [`monuments.json`](monuments.json); [`height.png`](height.png); [`map.svg`](map.svg); [`make_ground.py`](make_ground.py), which makes the height map and the map and prints every number in the tables below |

## What this is

Before anything is built, the ground: where each monument stands and how big it is, the shape of the plateau, the valley floor of the time of Ramesses II, and where an invented town could stand with the pyramids behind it. Everything later is built from these numbers. Nothing is traced from a painting ([decision record 23](../../decisions/0023-a-room-for-concept-art.md)).

Each number has a source, or is marked as a guess. Sources are listed at the end with their keys, such as (W-khafre), and in `monuments.json`.

There is no story here and no script ([decision record 9](../../decisions/0009-the-story-serves-the-game.md)).

![The ground below Giza around 1250 BC, from above, to scale](map.svg)

## In short

- **The three pyramids** are placed from Petrie's survey and Legon's plan, which agree to 0.3 m, and checked against their published coordinates. Each is good to about 5 m. They stand on rock 60 to 70 m above the sea. The valley below is about 15.5 m.
- **Around 1250 BC** they were about 1,300 years old, whole, and cased in white limestone. The Sphinx had been dug out of the sand about 150 years before and was worshipped. The old harbour at the foot of the plateau had gone low.
- **The town** can stand in three places, A, B and C, each 1.2 to 2 km from the pyramids. From all three, the Great Pyramid's top rises 7.5 to 9.5 degrees above the eye. The plateau's edge hides only the lowest few metres of the pyramids, except from B.
- **The valley floor flooded** in the season of the flood. A town on it needs a mound about 2 m high, as real towns in the valley had, or its west edge must reach the dry foot of the desert.
- **At sunrise in Peret** the sun comes up behind the town, a little south of east, 92 to 117 degrees. It lights the east faces of the pyramids five or six minutes before it reaches the valley floor.
- **The director chose** the town's spot: A, *the Sphinx road* ([decision record 24](../../decisions/0024-moses-in-the-streets-below-giza.md)). B and C stay here as the record of what else was looked at.

## The frame

All positions are in metres from one point: **the middle of the Great Pyramid's base**, at 29.979175° N, 31.134358° E (W-khufu).

- **x** is metres east, **y** metres north. North is true north.
- **Heights** are metres above the sea, as SRTM gives them (the EGM96 geoid).
- **From latitude and longitude:** x = (longitude − 31.134358) × 96,486; y = (latitude − 29.979175) × 110,852. These are the WGS84 lengths of a degree at 30° N. Over the 8 km of the height map the error is under a metre.
- **Turn** is how far a base is turned from true north, in degrees. Negative is anticlockwise.

## The monuments

`monuments.json` has every monument, with its position, base, height, turn, ground and state in 1250 BC, its sources and which of its fields are guesses. These are the ones the town will see:

| Monument | x | y | Base | Height when whole | Ground | Top above sea | Position good to |
|---|---|---|---|---|---|---|---|
| Khufu, the Great Pyramid | 0 | 0 | 230.33 m | 146.6 m | 60 m (guess) | 206.6 m | 2 m |
| Khafre | −333.3 | −354.9 | 215.25 m | 143.5 m | 70 m | 213.5 m | 5 m |
| Menkaure | −574.7 | −739.4 | 102.2 × 104.6 m | 65.5 m | 66 m (guess) | 131.5 m | 5 m |
| Queens' pyramids G1-a, b, c | 183 | −38, −97, −147 | 46 to 50 m | 30 m | about 60 m | about 90 m | 10 m |
| Queens' pyramids G3-a, b, c | −581 to −681 | −832 to −840 | 44, 31, 31 m | 28.4, about 21, 21.2 m | about 66 m | about 90 m | 20 m |
| The Great Sphinx, facing east | 311 | −434 | 73 × 19 m | 20 m | about 15.5 m (see below) | about 36 m | 15 m |
| Khafre's valley temple | 372 | −485 | about 45 m (guess) | about 13 m (guess) | about 15.5 m | | 20 m |
| Temple of Amenhotep II | 345 | −395 | about 20 × 15 m (guess) | | | | 20 m |
| Khentkawes I | 97 | −651 | 45.8 × 45.5 m | 17.5 m | about 19 m | about 37 m | 10 m |
| The Wall of the Crow | 260 | −800 | 200 × 10 m | 10 m | about 15.5 m | | 60 m |

**How the pyramids were placed.** Petrie measured the distances between the centres of the three pyramids: 19,168.4 inches from Khufu to Khafre, 36,857.7 to Menkaure, and 17,873.2 from Khafre to Menkaure (petrie). That is 486.9 m, 936.2 m and 454.0 m. Legon found that the three fit a rectangle 1,417.5 royal cubits east to west and 1,732 north to south (legon). At 0.5236 m to the cubit, that puts Menkaure's centre 574.7 m west and 739.4 m south of Khufu's. That is 936.5 m from centre to centre, 0.3 m from Petrie's measure. Khafre then sits where its two distances meet: 333.3 m west, 354.9 m south. Wikipedia's coordinates, rounded to the second, agree within 20 m. The smaller monuments come from their Wikipedia coordinates, which are given to a hundredth of a second for G1-a and G1-c and only to the second for most others. So they are good to 10 to 20 m.

**How they are turned.** Khufu's casing is turned 3′43″ west of north, about −0.06°, and Khafre's 5′26″, about −0.09° (petrie, orient-2013). Menkaure's figure was not found; it is set to 0. Across Khufu's base these turns move a corner by less than 25 cm. They matter for truth, not for the eye.

**The ground under them.** The plateau stands about 60 m above the sea (W-plateau), and Khafre stands on rock 10 m higher than Khufu (W-khafre). SRTM agrees once its blur is allowed for. Its ring of ground round each pyramid reads 67.2 m for Khufu and 76.5 m for Khafre, about 7 m high in both cases, because the 30 m data smear the pyramids' slopes into the ground beside them. The same ring for Menkaure reads 73.1 m, so its ground is set at 66 m. That is a guess, not a published figure.

### What stood in 1250 BC

Ramesses II reigned from about 1279 to 1213 BC. Giza was then already ancient: the pyramids were about 1,300 years old.

- **The pyramids were whole and cased.** Their white Tura limestone was taken for the buildings of Cairo after an earthquake loosened it in AD 1303 (W-khufu), more than 2,500 years after this time. Khafre's casing still crowns its top today. Menkaure's lowest courses were red Aswan granite, partly left rough, with white limestone above (W-menkaure). Whether the tips were gilded is a question for the look, not the ground ([decision record 24](../../decisions/0024-moses-in-the-streets-below-giza.md)).
- **The queens' pyramids were whole.** G1-a has since lost two-thirds of its height (W-G1a). Menkaure's two westernmost queens, G3-b and G3-c, were stepped and never cased. Khafre's satellite pyramid stood until about AD 1180 (W-G2a).
- **The Sphinx had been dug out.** Sand had buried it to the shoulders before Thutmose IV cleared it around 1400 BC (W-sphinx). He or his successors built mud-brick walls round its hollow to hold back the sand (hassan). He set the Dream Stele, a granite slab about 3.6 m high, between its paws (W-stele). In the New Kingdom it was worshipped as Horemakhet, "Horus in the horizon". Amenhotep II had built it a mud-brick temple that touches the north-west corner of the old Sphinx temple. Thutmose I had built another just north-east of that (harvard-a2). So the Sphinx of 1250 BC was a place people visited, with walls, small temples and stelae round it, and probably mostly clear of sand. Its nose was probably whole: its damage is recorded only from the 10th century AD (W-sphinx).
- **The temples of the Old Kingdom were old.** Khafre's valley temple, with its granite casing and pillared hall, still stands substantially today (W-khafre). In 1250 BC it stood, with sand against it. The unfinished Sphinx temple was probably half buried. The mud-brick valley temple of Menkaure was a low ruin. How much of the causeways and the pyramid temples still stood is not known. The notes in `monuments.json` give a guess for each.
- **The builders' town was long gone.** The 4th Dynasty town south of the Wall of the Crow was given up once Menkaure's pyramid was finished (aera-city). By 1250 BC it was a low field of buried walls. The Wall of the Crow itself, 200 m long and 10 m high with a gate 2.5 m wide (aera-crow), was an old wall with sand banked against it.
- **Left out because they are later:** the temple of Isis at G1-c (Third Intermediate Period), and everything after.

## The plateau and the height map

[`height.png`](height.png) is the ground as it was around 1250 BC.

| | |
|---|---|
| Size | 1,025 × 1,025 pixels, 16-bit greyscale |
| Covers | 8,192 m × 8,192 m, x from −2,500 to 5,692 and y from −4,096 to 4,096. Top of the picture is north |
| A pixel | 8.0 m. Pixel (0, 0), the top-left, is at x = −2,500, y = 4,096 |
| Heights | metres above the sea = pixel value ÷ 400, so 2.5 mm a step |
| Lowest, highest | 4.0 m (the bed of the river, a guess), 116.5 m (the desert to the south-west) |
| Source | SRTM 1 arc-second, about 30 m, from NASA and the USGS: **public domain**. The tiles N29E031 and N30E031 were taken from the AWS Open Data terrain tiles (srtm) |

**How it was made** (`make_ground.py`, which anyone can run again):

1. The two SRTM tiles are sampled onto the grid.
2. **The desert and the plateau** are kept as SRTM measured them, softened over about 40 m to take out the data's pixel-to-pixel noise of a few metres.
3. **The pyramids are taken out.** SRTM blurs them into hills, so the footprint of each of the three, plus 20 m, is flattened to the ground it stands on and blended back over the next 100 m. The queens' pyramids are too small for SRTM to see. Job 29 puts the pyramids back as models (job 33).
4. **The valley is replaced.** SRTM measures the tops of things, so across the valley it shows modern Giza, its blocks of flats, roads and hotels. Wherever the smoothed modern surface is below 27 m, the ground is set to the ancient valley floor. Between 27 and 40 m it blends from one to the other. Everything more than 2.4 km east, and the low ground north of the plateau, is valley.
5. **The valley floor** is set to 15.5 m at the Great Pyramid's latitude, falling 10 cm a kilometre to the north. It rises 1.5 m toward the river's bank, and the river is cut to a bed of 4 m. The next section explains these numbers. All of them are guesses.

**What it cannot do:**

- **The Sphinx and its hollow** are smaller than the data. The Sphinx stands right on the edge of the plateau, where step 4 blends the rock into the valley, so the height map has a slope there. The hollow cut round the Sphinx, the terrace of the valley temples and the rock to the Sphinx's west, north and south must be shaped by hand. Job 33 makes the Sphinx, and job 29 cuts its place.
- **The Main Wadi**, between the pyramids' rock and the Gebel el-Qibli to the south, is there, but its details are not. Modern quarries and roads on the plateau may show as small dents.
- **Cliffs come out as slopes.** At 30 m the scarp under the pyramids is smoothed into a slope. Where the town looks at it, job 29 may sharpen it by hand.
- **In Godot,** check that a 16-bit PNG keeps its 16 bits when it is loaded. If the engine's loader cuts it to 8 bits, which would give steps of 46 cm, read the samples directly or convert the file once. This was not checked here.

## The valley in the time of Ramesses II

**The valley floor: about 15.5 m (a guess).** The present floodplain east of the pyramids is 18 to 19 m above the sea: the two cores drilled into it for the Khufu harbour study begin at 18 m and 19 m (sheisha). The river lays down silt with every flood, and the floor has risen since antiquity. About a metre in a thousand years is the figure usually given for the Egyptian valley. It was not checked for Giza here. That puts the floor about 3 m lower in 1250 BC: 15.5 m. A good further source would be a dated ancient floor in the valley next to the plateau.

**The harbour and the Khufu branch.** In Khufu's time a branch of the Nile, the Khufu branch, ran along the west side of the floodplain, and a harbour basin lay at the foot of the plateau, where the cores were drilled (sheisha). The cores lie 1.7 km east, 0.6 km north and 2.6 km east, 0.2 km south of the Great Pyramid. That is where "the Khufu basin was connected to the Nile". The study finds the branch high under Khufu, Khafre and Menkaure, declining after about 1350 BC, and "extremely low during the New Kingdom". In 1250 BC, then, the old harbour was a silted, marshy low with a channel through it. It was wet after the flood and perhaps farmed. Its outline is not known, so the map draws it as a dashed guess. A second study traces a long-lost branch running along the foot of the desert past all the pyramid fields (Ghoneim and others, 2024). It could not be read for this note.

**The main Nile: about 5.3 km east (a guess).** The river now runs 7 to 8 km east of the pyramids (sheisha). Studies at Memphis find that the river's branches there have moved east over the centuries, but no distance was found for this note. The height map puts the main channel 5.3 km east, 520 m wide, with its bed at 4 m and a bank 1.5 m above the fields. It lies outside the map, behind the town, and is seen from the town only as a line of trees. The river's place matters little to the view of the pyramids.

**The flood.** In the flood season, August to October, the river rose by about 7 m (sheisha). Fields at 15.5 m were then under water, perhaps a metre or two deep at the height of the flood; with the low water at about 10 m, the flood would have stood at about 17 m. Both figures are guesses. The **edge of the desert**, where the green ended, is drawn at 17.5 m, the thick line on the map. Peret is the season after the flood, when the water has gone back to the river and the canals and the fields are green. The flood stays possible for later ([decision record 24](../../decisions/0024-moses-in-the-streets-below-giza.md)).

## Where the town can stand

Three spots, each a few hundred metres across, all in the band east and south-east of the Sphinx, 1.2 to 2 km from the pyramids. Their middles are in `make_ground.py`. "Rises" is the angle of the top of each pyramid above the eye of a man standing in the street, 1.6 m up. "Hidden" is how much of its foot is hidden behind the ground between, not counting houses. "Bearing" is the direction to it, in degrees clockwise from north. "Wide" is the angle its base fills.

### A. The Sphinx road (x 1,100, y −440)

| | Distance | Bearing | Rises | Hidden | Wide |
|---|---|---|---|---|---|
| Khufu | 1,185 m | 292° | 9.1° | 4 m | 11.1° |
| Khafre | 1,436 m | 273° | 7.8° | 2 m | 8.6° |
| Menkaure | 1,701 m | 260° | 3.8° | 3 m | 3.5° |

- **The main street runs due west** (bearing 273°). At its end, in a line, stand the Sphinx and Khafre's valley temple, 790 m off, and Khafre's causeway climbing to Khafre's pyramid. Khufu stands 18° to the right of the street's line. It appears when the street opens into a square, or from the roofs. Menkaure stands 13° to the left.
- **Between it and the plateau:** about 700 m of fields, then the Sphinx in its walled hollow, the small New Kingdom temples, the valley temples, and the scarp. This is the spot with the most to see, and the most New Kingdom life at its end: people going up to the Sphinx with offerings.
- **The flood:** the ground is 15.5 m, under the flood. The town stands on a mound about 2 m high.
- **The sun at first light** comes from behind the player as they look along the street, up to 25° off straight behind. The street's own shadows run along it toward the pyramids.

### B. Under the Great Pyramid (x 1,100, y 350)

| | Distance | Bearing | Rises | Hidden | Wide |
|---|---|---|---|---|---|
| Khufu | 1,154 m | 252° | 9.3° | 2 m | 11.4° |
| Khafre | 1,597 m | 244° | 7.0° | 11 m | 7.7° |
| Menkaure | 1,998 m | 237° | 3.3° | 24 m | 3.0° |

- **The main street runs west-south-west** (bearing 252°) to the Great Pyramid, the largest it can be from any spot here.
- **But the three crowd together.** They all lie within 15° of each other, so Khafre stands just off Khufu's left edge, almost touching it, Menkaure just left of Khafre, and the plateau's edge hides the foot of both.
- **Between it and the plateau:** Khufu's valley temple and causeway (their place is a guess) and the north end of the old harbour basin, which is wet ground.
- **The flood:** the ground is 15.5 m. The town stands on a mound.

### C. By the Wall of the Crow (x 1,000, y −1,000)

| | Distance | Bearing | Rises | Hidden | Wide |
|---|---|---|---|---|---|
| Khufu | 1,414 m | 315° | 7.6° | 5 m | 9.3° |
| Khafre | 1,481 m | 296° | 7.5° | 2 m | 8.3° |
| Menkaure | 1,596 m | 279° | 4.1° | 4 m | 3.8° |

- **All three stand apart, in a row,** spread over 36° of the view, Khufu and Khafre the same height to the eye. It is the view from the south-east that most people know.
- **The main street runs north-west** (bearing about 296°, to Khafre) or due west to Menkaure. A view of all three at once needs a square or a wide street.
- **Between it and the plateau:** the buried builders' town, the Wall of the Crow and its gate, the tomb of Khentkawes, and the mouth of the Main Wadi, the old way up to the pyramids. The Gebel el-Qibli rises to the south-west.
- **The flood:** its middle is at 15.6 m, but the dry foot of the desert is only 450 m to the west. A town here can grow from the desert edge out onto the fields, as the builders' town did.
- **Further south it fails.** From 300 m to the south-west of C (x 750, y −1,150), the Gebel el-Qibli hides Menkaure completely.

### Which

| | A. The Sphinx road | B. Under the Great Pyramid | C. By the Wall of the Crow |
|---|---|---|---|
| The pyramids | Three, Khufu largest, spread over 32° | Khufu very large, the others crowded behind it | Three in a row, equal, spread over 36° |
| At the end of the main street | The Sphinx, and Khafre above it | Khufu | Khafre, or Menkaure |
| New Kingdom life nearby | The Sphinx and its temples | Little | Little |
| Out of the flood | On a mound | On a mound | Partly on the desert edge |

**Claude's recommendation: A, the Sphinx road.** It does what record 24 asks of the town: "the main street points at the pyramids, and the view opens where the street does". At the street's end is the one thing at Giza that was alive in Ramesses II's time, the Sphinx and its temples, with all three pyramids above them. C is close behind: it is the better picture of the three pyramids, but its street has nothing of the New Kingdom at its end.

**The director chose A** on 2026-12-12 ([decision record 24](../../decisions/0024-moses-in-the-streets-below-giza.md)). Its middle, its main street's bearing and its mound are in the `town` entry of `monuments.json`.

## The sun

Giza is at 29.98° N. In 1250 BC the earth's axis was tilted about 23.86° (23.44° today; it has lessened by about 0.4° in the 3,300 years since), so the midwinter sun stood a little lower than now. Peret, the season of the fields, fell from about mid-November to mid-March. The sun's position depends only on its season, so it is given here by season, not by date.

| In Peret | When | Sun's height | Sun's direction | Day |
|---|---|---|---|---|
| Start, mid-November | sunrise | 0° | 111° | 10.7 h |
| | an hour later | 10.9° | 119° | |
| Midwinter | sunrise | 0° | 117° | 10.2 h |
| | an hour later | 10.3° | 125° | |
| Middle, early February | sunrise | 0° | 108° | 10.9 h |
| | an hour later | 11.2° | 116° | |
| End, mid-March | sunrise | 0° | 92° | 11.9 h |
| | an hour later | 12.1° | 100° | |

"Sunrise" is the moment the sun's top edge clears a flat horizon, which the tables show as a height of 0°. Directions are clockwise from north: 90° is due east, so the sun rises 2 to 27° south of east.

**Which faces it lights.** The sun from the east-south-east lights **the east faces** fully, from sunrise on: the light strikes them at 0.69 to 0.89 of full strength, by the cosine of its angle. It **grazes the south faces**: 0.02 of full strength at sunrise in March, 0.35 at midwinter, and up to 0.56 an hour later. The **north and west faces** are in shadow. From A and B the player sees mostly the east faces, lit. From C, to the south-east, the player also sees the south faces, dimmer, which shows the pyramids' form best.

**First light.** At sunrise the sun climbs about 0.21° a minute.

- The top of the Great Pyramid, 190 m above the fields, sees about 0.44° further over the curve of the earth. It catches the sun about 2 minutes before the fields do.
- The hills across the river, on the eastern horizon at 12 to 16 km, hold the sun back from the valley floor by about another 0.6 to 0.8°, or 3 to 4 minutes. This is a guess from their height of 150 to 200 m. They do not block the pyramids' tops.
- So for **five or six minutes** the tops of the pyramids, then their east faces from the top down, stand in gold over a town still in blue shadow.
- After that the low sun rakes the roofs and the east walls. Streets that run east to west catch it on their south-facing fronts first, from the top down. Their floors stay in shade a while longer: with houses about 5 m high either side of a 6 m street, for the first hour or more in midwinter and about 40 minutes by March, because the sun rises well south of the street's line ([the-town.md](the-town.md), corrected 2026-12-12). Streets that run north to south stay in shadow: with houses 6 m high either side of a 3 m street, the sun does not reach the ground there all morning in Peret.

This is what record 24 hoped for. On the real map, the real sun does it.

## What job 29 needs, in one list

1. Load `height.png`: 1,025 pixels square, 8 m a pixel, metres = value ÷ 400, x from −2,500 to 5,692, y from −4,096 to 4,096, north up. Check that the 16 bits survive.
2. Put the pyramids at the positions, sizes, heights and turns in `monuments.json`, on the ground heights it gives. The height map's footprints are already flat at those heights.
3. Shape the Sphinx's hollow, the valley temples' terrace and the scarp's edge by hand where the town sees them.
4. Raise the town's mound about 2 m above the 15.5 m fields, at the Sphinx road, spot A: the `town` entry in `monuments.json`.
5. Light the scene with the sun at about 108° and 0 to 11° up, which is the middle of Peret, between sunrise and an hour later.

## What is a guess

Every guess is marked in `monuments.json` under `guess`, and in `make_ground.py` under `GUESSES`. The ones that matter most:

- The valley floor, 15.5 m, and the flood, about 17 m.
- The ground under Khufu (60 m) and Menkaure (66 m). They are within a few metres; Khafre's 10 m above Khufu is published.
- The main Nile, 5.3 km east; the outline of the old harbour basin.
- The places of Khufu's valley temple and causeway, which lie under modern Nazlet el-Samman, and of Menkaure's valley temple, the Wall of the Crow and the builders' town (60 to 150 m).
- The sizes of the smaller temples, and the state in 1250 BC of everything but the pyramids and the Sphinx.

## What was not checked

- **Glen Dash's survey** of the pyramids' original corners and centres ([glendash.com](https://glendash.com/archaeology/survey.html)) is the best modern source for the pyramids, but its data file could not be read. A contributor with it could check Khafre and Menkaure to the centimetre, and give Menkaure's turn.
- **Ghoneim and others, 2024**, on the branch of the Nile along the pyramid fields: the page asked for a sign-in and was not read.
- **The rate at which the valley floor rose** at Giza, and a dated ancient floor beside the plateau.
- **The heights of the floors** of the Sphinx's hollow and the valley temples. The Sphinx project's maps (AERA) will have them.
- **Which kings after Thutmose IV left stelae at the Sphinx.** Ramesses II is often named, but no source was found here.
- **Whether Godot loads 16-bit PNGs** at full depth.

## Sources

Every source below was read for this note, unless it is marked as not read. The keys are the ones used above and in `monuments.json`. Pictures and data from these sources are not copied into the repository, except the SRTM heights, which are in the public domain.

- **petrie:** W. M. F. Petrie, *The Pyramids and Temples of Gizeh* (1883), out of copyright. His distances between the centres: [a table of his triangulation](https://home.hiwaay.net/~jalison/gpsp.html). His orientations: [chapter 13](https://www.rombergintegrali.org/gizapiramitleri/Pyramids_and_Temples_of_Gizeh/c13.html).
- **orient-2013:** [The orientations of the Giza pyramids and associated structures](https://arxiv.org/pdf/1302.5622) (2013), which confirms Petrie's −3.7′ for Khufu's casing.
- **legon:** J. Legon, "The plan of the Giza pyramids", *Discussions in Egyptology* 10 (1988), [PDF](https://gizamedia.rc.fas.harvard.edu/documents/legon_de_10_1988.pdf). Its rectangle of 1,417.5 by 1,732 cubits is quoted from memory of the paper and confirmed by Petrie's distance above, not read again for this note.
- **sheisha:** H. Sheisha and others, ["Nile waterscapes facilitated the construction of the Giza pyramids during the 3rd millennium BCE"](https://pmc.ncbi.nlm.nih.gov/articles/PMC9477388), *PNAS* (2022). It is under CC BY-NC-ND, so its figures and words are not copied here; only its facts are used.
- **hassan:** Selim Hassan, *The Great Sphinx and its Secrets* (1953), [PDF](https://gizapyramids.org/static/pdf%20library/hassan_sphinx.pdf).
- **harvard-a2:** The Giza Project at Harvard, [Temple of Amenhetep II](https://giza.fas.harvard.edu/sites/2082/full/).
- **aera-crow, aera-city:** AERA, [The Wall of the Crow](https://aeraweb.org/wall-of-the-crow/) and [The Lost City of the Pyramids](https://aeraweb.org/projects/lost-city/).
- **W-…:** English Wikipedia, read on 2026-12-12, CC BY-SA 4.0. Used for coordinates, sizes and dates: [Great Pyramid of Giza](https://en.wikipedia.org/wiki/Great_Pyramid_of_Giza), [Pyramid of Khafre](https://en.wikipedia.org/wiki/Pyramid_of_Khafre), [Pyramid of Menkaure](https://en.wikipedia.org/wiki/Pyramid_of_Menkaure), [Giza Plateau](https://en.wikipedia.org/wiki/Giza_Plateau), the queens' pyramids [G1-a](https://en.wikipedia.org/wiki/Pyramid_G1-a), [G1-b](https://en.wikipedia.org/wiki/Pyramid_G1-b), [G1-c](https://en.wikipedia.org/wiki/Pyramid_G1-c), [G2-a](https://en.wikipedia.org/wiki/Pyramid_G2-a), [G3-a](https://en.wikipedia.org/wiki/Pyramid_G3-a), [G3-b](https://en.wikipedia.org/wiki/Pyramid_G3-b) and [G3-c](https://en.wikipedia.org/wiki/Pyramid_G3-c), [Great Sphinx of Giza](https://en.wikipedia.org/wiki/Great_Sphinx_of_Giza), [Dream Stele](https://en.wikipedia.org/wiki/Dream_Stele), [Khufu ship](https://en.wikipedia.org/wiki/Khufu_ship), [Giza East Field](https://en.wikipedia.org/wiki/Giza_East_Field), [Giza West Field](https://en.wikipedia.org/wiki/Giza_West_Field), [Pyramid of Khentkaus I](https://en.wikipedia.org/wiki/Pyramid_of_Khentkaus_I).
- **srtm:** Shuttle Radar Topography Mission, 1 arc-second, NASA and USGS, **public domain**, through the [AWS Open Data terrain tiles](https://registry.opendata.aws/terrain-tiles/) (the "skadi" tiles N29E031 and N30E031). `height.png` is made from it and may be shared under the project's licence.
- **Not read:** Ghoneim and others, ["The Egyptian pyramid chain was built along the now abandoned Ahramat Nile Branch"](https://www.nature.com/articles/s43247-024-01379-7), *Communications Earth & Environment* (2024). Copernicus GLO-30 was not used, so its licence did not need checking.
