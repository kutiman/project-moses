# How heavy may a model be, and where the files live: the report

Job: 10
Prepared by: Claude, an agent working with the creative director
Date: 2026-12-11
Measured on: a laptop with an Apple M1 Max (32-core GPU), Godot 4.7.2.stable.official (ed1daf0bf), the same version the gate and the site use

## In short

- **The target computer is the hard part, not the file.** An Apple M1 (8-core GPU) has about a quarter of the graphics power of the machine these numbers were measured on. An RTX 2060 sits in between. All budgets below are set for the M1.
- **Measured here:** with the game's renderer and shadows on, each million triangles in view cost about 0.73 ms of frame time on the M1 Max. Without shadows they cost 0.24 ms. Shadows are the biggest multiplier. Automatic LOD (lighter copies for distance) took a heavy test scene from 58 to 274 frames a second, in the desktop game and in the browser alike.
- **Recommended budget for one view of the vista:** about 2 million triangles after LOD, and no more than about 1,500 separate objects with their own material. In the browser: about 1 million triangles and 1,000 draw calls.
- **Per thing (desktop):** a hero seen close, 40,000 to 80,000 triangles. A crowd animal or person, 5,000 to 10,000. A kit piece used hundreds of times, 500 to 3,000. A thing seen only far off, up to 20,000. Every one of them must have lighter copies for distance.
- **Storage:** Git LFS on GitHub is free up to 10 GiB stored and 10 GiB downloaded a month. Downloads run out first. Past that, GitHub charges $0.0875 per GiB downloaded and $0.07 per GiB stored a month. Files in LFS can't be deleted without deleting the repository, which holds every vote and proposal.
- **Recommendation:** stay on Git LFS for now, as decided. Keep only game-ready files in it, and set a spending limit of $0 so nothing is ever charged. When downloads near the free 10 GiB in a month, move the same Git LFS to a server of the project's own (a Cloudflare Worker with R2 storage). Nobody's commands change. That would be a decision record. R2 is free up to 10 GB, and past that **it costs money** (about $0.0185 per GB a month).
- **Formats:** models as glTF binary (`.glb`). Textures as PNG, JPEG or WebP, or KTX2 with Basis. FBX, OBJ, `.blend` and USDZ are turned away as the only copy. Draco- and meshopt-compressed glTF are turned away too: Godot 4.7.2 can't read them.

## Contents

1. What the target computer can draw (measured)
2. The budget for each kind of thing
3. Godot's own means: what helps, and what the browser can't do
4. Where the files live: Git LFS and the other places
5. The formats
6. Recommendation
7. What was tried
8. What was not checked
9. Sources

---

## 1. What the target computer can draw

### The machines

| Machine | Graphics power on paper (FP32) | Compared with the machine measured |
|---|---|---|
| Apple M1 Max, 32-core GPU (measured here) | 10.4 TFLOPS | 1 |
| NVIDIA RTX 2060 (target) | about 6.5 TFLOPS (1,920 cores at 1.68 GHz) | about 0.6 |
| Apple M1, 8-core GPU (target) | 2.6 TFLOPS | about 0.25 |

Paper power is a rough guide, not a measurement. Real games can differ from it by a factor of two either way. So everything measured here is divided by four to reach the M1, the weaker of the two targets.

The CPU matters for the number of objects (draw calls). The M1 and the M1 Max use the same kind of fast core, and Godot does most of its draw-call work on one core. So draw-call figures should carry over to an M1 roughly as they are. A gaming PC with an RTX 2060 will have a CPU of the same class or better.

### How it was measured

A throwaway Godot project, outside the repository, drew test scenes into a 1920×1080 picture. It used the game's own settings: the Forward+ renderer, 2× MSAA, and a sun with four shadow cascades on an 8192 shadow map. It also had a sky and filmic tone-mapping, but none of the game's haze, dust, bloom or ambient occlusion. Vsync was off. Each case ran 40 frames to settle and then 120 timed frames.

The GPU-time counter of Godot returned 0 on this Mac's Metal driver, so the figures are full frame times, measured by the clock. An empty scene already takes about 3.5 ms a frame (about 280 frames a second). That floor is not geometry.

The same tests were then run with Godot's Compatibility renderer, outside a browser. Last, they were exported for the web exactly as the Play room is (single-threaded, Godot 4.7.2) and run in a Chromium-based browser on the same Mac, over WebGL 2. The browser can't switch vsync off, so it never shows more than 120 frames a second, the refresh of this screen.

### Triangles: how many in view

Copies of a sphere of 10,200 triangles, drawn as one MultiMesh, 6 to 120 metres in front of the camera:

| Triangles in view | Forward+, no shadows | Forward+, with shadows | Compatibility, with shadows | Browser (WebGL 2), with shadows |
|---|---|---|---|---|
| 1 million | 3.5 ms (285 fps) | 3.6 ms (276 fps) | 2.4 ms (420 fps) | 120 fps (the cap) |
| 2 million | 3.7 ms | 3.8 ms (266 fps) | 3.1 ms | 120 fps |
| 4 million | 3.8 ms | 4.7 ms (211 fps) | 4.7 ms | 120 fps |
| 8 million | 3.8 ms | 8.0 ms (126 fps) | 7.9 ms | 118 fps |
| 16 million | 5.6 ms (180 fps) | 13.4 ms (74 fps) | 13.8 ms | 66 fps |
| 32 million | 9.4 ms (106 fps) | 23.6 ms (42 fps) | 25.4 ms | not run |

What this says:

- **Shadows cost about three times the geometry.** With four cascades, each triangle is drawn up to five times: once for the picture, once for each cascade. Godot's own count of "primitives" showed five times the triangles in view.
- **On the M1 Max, each million triangles in view costs about 0.73 ms with shadows and 0.24 ms without.**
- **On an M1, scaled by four:** about 2.9 ms per million with shadows. A frame at 60 frames a second has 16.7 ms. The vista's light (haze, dust, bloom, ambient occlusion) cost 1.8 ms on the M1 Max ([the pyramid plain's README](../game/places/pyramid_plain/README.md), `--cost`). That is about 7 ms on an M1. Leaving room for the CPU, the player and the animals, **about 6 ms is left for geometry: about 2 million triangles in view, with shadows.**
- These spheres had very small triangles, a few pixels each. Small triangles are the slowest kind to draw, so the figures lean to the careful side. They are also exactly what a heavy model seen from far off becomes.

### Objects: how many separate things

Boxes of 12 triangles each, as separate nodes. "Own material" means each box had its own colour, so nothing could be merged:

| Separate objects | Forward+, shared material | Forward+, own material each | Compatibility, shared material | Browser, shared material, with shadows |
|---|---|---|---|---|
| 1,000 | 3.9 ms (1 draw call) | 4.4 ms (226 fps) | 3.3 ms (307 fps) | 120 fps (4,353 calls) |
| 2,000 to 2,500 | 3.8 ms (1 call) | 6.3 ms (158 fps) | 6.8 ms (147 fps) | 120 fps (2,000 objects, 8,721 calls) |
| 4,000 to 5,000 | 3.6 ms (1 call) | 18.6 ms (54 fps) | 11.7 ms (85 fps) | 78 fps (4,000 objects, 17,409 calls) |
| 10,000 | 3.7 ms (1 call) | 68.7 ms (15 fps) | 21.1 ms (47 fps) | not run |
| 20,000 | 3.7 ms (1 call) | 264 ms (4 fps) | 40.2 ms (25 fps) | not run |

(The Forward+ and Compatibility columns here are without shadows. With shadows, Compatibility at 1,000 objects fell to 114 fps and at 2,500 to 52 fps.)

What this says:

- **Godot's Forward+ renderer merges copies of the same mesh with the same material by itself.** 20,000 boxes sharing one material were one draw call and cost nothing. 5,000 boxes with a material each fell below 60 frames a second.
- **The Compatibility renderer, and so the browser, does not merge them.** Every object is a draw call, and each shadow cascade adds more. In the browser, 4,000 objects with shadows made 17,409 draw calls and ran at 78 frames a second on this fast machine.
- **So kit pieces must share their materials and be drawn as MultiMesh,** which is one draw call for many copies in every renderer. The grey pyramid plain already draws its 1,700 houses this way.

### Lighter copies for distance (automatic LOD)

300 separate copies of a sphere of 100,488 triangles, from 15 m to 1,500 m away, with shadows. Godot made the lighter copies itself (9 levels, down to 196 triangles) in 63 ms.

| | Forward+ | Compatibility | Browser |
|---|---|---|---|
| LOD off | 17.2 ms (58 fps), 114 million primitives | 19.3 ms (52 fps) | 20.4 ms (49 fps) |
| LOD on (Godot's default) | 3.7 ms (274 fps), 0.84 million primitives | 3.9 ms (254 fps) | 120 fps (the cap) |

**Automatic LOD works in all three, the browser included, and it is the single largest saving.** A heavy model is not a problem as long as it has lighter copies and is seldom seen close. A heavy model without them is.

## 2. The budget for each kind of thing

### How big things look

At 1920 pixels across and the key picture's 60 degrees across, a thing of size S at distance D covers about 1,833 × S ÷ D pixels.

| Thing | Distance | Size on screen |
|---|---|---|
| Moses, 1.8 m tall | 8 m (the key picture) | about 410 px tall |
| A goat, 0.8 m tall | 10 paces (8 m) | about 180 px |
| A person, 1.8 m | 100 m | about 33 px |
| A person at the ford, seen from the rock | 640 m | about 5 px |
| A palm, 15 m | 500 m | about 55 px |
| A house, 10 m | 640 m | about 29 px |
| The pyramid, 331 m wide, 230 m high | 1,257 m (from the rock) | about 480 × 335 px |

A triangle smaller than a few pixels adds cost and no detail. A rough rule is that a thing needs no more triangles than about a tenth of the pixels it covers.

### The budget table (recommendation)

"Triangles" means the full-detail copy (LOD 0). Every model must also have lighter copies. Godot makes them on import from glTF, or the maker can supply them. Texture sizes are per map. A model has up to three maps: colour, normal, and a combined roughness, metal and occlusion map.

| Kind of thing | Example | Desktop: triangles | Desktop: textures | Browser: triangles | Browser: textures | How many in one view |
|---|---|---|---|---|---|---|
| Hero seen close | Moses, the returning shepherd | 40,000 to 80,000 (body, cloak, staff together) | 2048 for the body and cloak, 2048 for the head; up to two sets | 15,000 to 25,000 | 1024 | 1 to 3 |
| Crowd animal or person | a goat of the herd; people at the city's edge | 5,000 to 10,000, with copies at about 1,500 and 500 | one set at 1024 (512 for those only seen far) | 2,000 to 3,000 | 512 | up to 100 close enough to matter; more as far copies |
| The animal beside the hero | the close goat of job 9 | up to 20,000 | 1024 to 2048 | 5,000 | 1024 | 1 to 5 |
| Kit piece used hundreds of times | a palm, a house, a boat | 500 to 3,000, with a far copy of 100 to 300 | shared by the whole kit: one 2048 atlas for many pieces | 300 to 1,500 | the atlas at 1024 | hundreds, drawn as MultiMesh in blocks |
| Thing only ever seen far off | the far town 3 km away; the cliffs across the valley | up to 20,000 | 2048 at most (1024 is often enough) | up to 10,000 | 1024 | a few |
| The whole view | the busiest view of the vista | **about 2 million after LOD** (Godot's "primitives" count about 10 million, with shadows) | **about 1.5 GB of textures in memory** | **about 1 million** | **about 500 MB**, nothing over 4096 | **at most about 1,500 separate objects with their own material** (desktop); **about 1,000 draw calls counting shadows** (browser) |

Notes on the table:

- **The goat of job 9.** The made model has 2,453,654 faces. Saved as `.glb`, a mesh of that size is about 88 MB before textures (measured: 2,450,790 triangles came to 88.3 MB). That is 120 to 500 times the budget. Job 9's three weights fit this table: 20,000 for the close goat, 5,000 for the herd, 1,000 for far off.
- **The pyramid is not far-only.** It is seen from the rock, but the walk ends at its foot. Its shape is a few dozen triangles. Its detail (casing stones, the broken corners, the ramps) belongs in a far shell of up to 20,000 triangles, plus kit pieces near the foot that appear only up close (see visibility ranges below). From the rock it covers about 480 by 335 pixels, so one 2048 texture holds more detail than the screen can show there.
- **Animated figures.** Godot can't draw skinned (animated) models with MultiMesh. Each animated figure is at least one draw call, plus its shadows. Herds and crowds past a few dozen need cheap far copies: still poses, or simple shapes that sway in the shader.
- **Foliage.** Palm crowns made of see-through leaf cards cost more than their triangle count says, because the same pixels are drawn many times. Keep cards few and large.
- **Texture memory, per map, with mipmaps:** 2048² colour without alpha (S3TC/BC1) is 2.7 MB. With alpha, or BC7, it is 5.3 MB. Uncompressed it would be 21 MB. A 4096 map is four times these, a 1024 map a quarter. A hero with two full sets of 2048 maps is about 30 MB.
- **Memory on the target.** An RTX 2060 has 6 GB of graphics memory. An M1 shares its 8 GB (on the smallest model) between the system, the game and the graphics. 1.5 GB of textures leaves room for both.

### Download size

| | Measured or set |
|---|---|
| A `.glb` mesh without textures | about 30 to 36 bytes per triangle (measured). 20,000 triangles is about 0.6 MB; 100,000 is 3 MB |
| A 2048² texture | 4.4 MB as PNG, 0.8 MB as JPEG at quality 90 (measured on a smooth painted picture; detailed textures are larger) |
| The engine in the browser | 39.5 MB, about 10 MB compressed (measured, `index.wasm` of Godot 4.7.2) |
| Recommended for the browser build | **the whole Play room download under about 150 MB** |

The browser limit comes from GitHub Pages, which serves the Play room. A published site may be at most 1 GB, and the soft limit on downloads is 100 GB a month. At 100 MB a visit, that is about 1,000 plays a month.

## 3. Godot's own means

| Means | What it does | Measured here | In the browser |
|---|---|---|---|
| **Automatic mesh LOD** | Godot makes lighter copies when it imports a glTF and switches between them by size on screen. The default threshold is 1 pixel, "perceptually lossless" in Godot's words | 58 → 274 fps in the test above; made in 63 ms for 100,000 triangles | Works (measured) |
| **Visibility ranges (HLOD)** | Show or hide a thing by distance. A far stand-in (the whole far town as one mesh) can replace many near pieces. Alpha fading forces transparency; dithered fading avoids it | Not measured | Not checked, but it is a simple distance test with no special graphics |
| **MultiMesh** | Many copies of one mesh in one draw call. LOD is chosen per MultiMesh node, not per copy, so split big fields of copies into blocks (say 100 to 200 m across) | 20,000 copies in one call; the grey plain's 1,700 houses already use it | Works, and matters most there, because the browser does not merge objects itself |
| **Forward+ merging** | Same mesh plus same material are merged automatically | 20,000 objects became 1 call | **Not in the browser.** Compatibility does not do it |
| **Occlusion culling** | The CPU draws big blockers into a small picture and skips what is fully hidden behind them | Not measured | Not checked. It helps most indoors; in an open valley it helps little and costs CPU time |
| **Texture compression** | "VRAM Compressed" cuts graphics memory 4 to 6 times: S3TC (or BPTC for high quality) on desktop. Basis Universal makes much smaller files at some loss in quality | Not measured | The Play room's export sends S3TC only (`for_desktop=true`, `for_mobile=false`). The high-quality BPTC option is ignored by the Compatibility renderer |
| **Shadow settings** | Shadow distance, number of cascades, and turning shadows off for small far things | Shadows tripled the cost of geometry | Shadows work in the browser |

What the browser can't do (Godot 4's web export runs only the Compatibility renderer on WebGL 2; WebGPU is not supported):

- no volumetric fog, so the vista's dust is lost;
- no screen-space indirect light, reflections, SDFGI or VoxelGI;
- no automatic merging of objects;
- 8 omni and 8 spot lights per mesh;
- colour stored with 8 bits per channel;
- no compute shaders;
- single-threaded, as the Play room exports it;
- textures over 4096 are often not shown on web and mobile.

The browser keeps automatic LOD, MultiMesh, shadows, the sky, haze made with ordinary fog, and glow.

## 4. Where the files live

### What is there today

Today the repository holds one file in Git LFS: the matte plate `game/assets/matte/take-a-wide.jpg` (0.8 MB). The rest of the repository's history is about 20 MB. How things work now:

- **The gate.** Its large-file check reads git's own records and never downloads an LFS file. Its game job downloads the LFS files and keeps them in the Actions cache between runs.
- **The site build.** It runs on every push, every hour, and on comments on work and proposals. It also downloads the LFS files, with the same cache, because the Play room exports the game.

### Git LFS on GitHub: the rules (read 2026-12-11 on GitHub's own pages)

| | |
|---|---|
| Free each month (GitHub Free, Pro, free organisations) | 10 GiB stored, 10 GiB downloaded |
| Free on GitHub Team or Enterprise (paid plans) | 250 GiB and 250 GiB |
| Price past the free amount | $0.07 per GiB stored a month (charged by the hour); $0.0875 per GiB downloaded |
| What counts as storage | every version of every LFS file ever pushed. Uploads do not count as downloads |
| What counts as download | every clone or pull that fetches the files, **including GitHub Actions** ("a 500 MB file will use 500 MB of the repository owner's bandwidth") and **including forks**: "forking and pulling a repository counts against the parent repository's bandwidth" |
| Largest file | 2 GB on Free and Pro |
| With no payment method, over the limit | storage: no new files can be pushed. Downloads: "Git LFS support is disabled on your account until the next month" |
| With a spending limit of $0 | nothing is charged; LFS is blocked for the rest of the month |
| Deleting files | not possible: "To remove Git LFS objects from a repository, delete and recreate the repository" (or ask GitHub support). Here the repository holds every vote, proposal and comment, so this is not an option |
| Alerts | by e-mail at 90% and 100% of the free amount |
| GitHub Pages | can't serve LFS files directly; the site build fetches them first, as it does now |
| Actions cache | 10 GB per repository; entries unused for 7 days are dropped; beyond 10 GB it is billed |

### How it grows

Downloads run out before storage. Every person or agent who clones with Git LFS downloads every current large file. Old versions are not downloaded.

| | Now | The vista, made carefully | Doors open, sources kept too |
|---|---|---|---|
| Large files stored (all versions) | 0.8 MB | 3 GB (about 300 game-ready models at 3 MB, each changed about three times) | 30 GB (adds 100 MB originals from AI tools, `.blend` files, sound) |
| Current files (one clone) | 0.8 MB | 1 GB | 8 GB |
| Full clones a month (people, agents, missed caches) | a few | 40 | 150 |
| Downloaded a month | under 0.1 GB | about 45 GB | about 1,200 GB |
| **Git LFS on GitHub, per month** | **$0** | **about $3** (35 GiB over) | **about $105** ($104 downloads + $1.40 storage) |
| Own LFS server on Cloudflare R2 | $0 | $0 (under 10 GB) | **about $0.40** (20 GB over at $0.0185; downloads free). Costs money |
| Backblaze B2 behind Cloudflare | $0 | $0 | **about $0.15** (20 GB over at $6.95 per TB). Costs money |

**A cliff hides in the automatic runs.** Today the gate and the site build keep the large files in the Actions cache, so they cost almost nothing. That cache holds 10 GB per repository, shared with Godot's own kit and with the caches of pull requests. If the current files pass a few GB, the cache starts to miss. Then every site build downloads everything again, and the site builds at least once an hour. At 8 GB of current files that is about 190 GB a day, roughly $500 a month on GitHub. **The size of the current files must stay well under the cache, or the automatic runs must stop downloading them.**

### The other places

| Option | What it is | Free amount | When money starts |
|---|---|---|---|
| **A. Git LFS on GitHub** (now) | as today | 10 GiB stored, 10 GiB down a month | past either; or a paid GitHub Team plan, which includes 250 GiB of each (its price was not read for this report) |
| **B. Git LFS with the project's own server: a Cloudflare Worker and R2 storage** | the same `git lfs` commands; a file `.lfsconfig` in the repository points LFS at the Worker. The Worker checks who may upload, then hands out direct links to R2. Open-source versions exist (for example git-lfs-hub, which signs people in with GitHub). The Hub already runs one Worker (`hub-helper/`) | R2: 10 GB stored a month, 1 million writes and 10 million reads a month, downloads always free. Workers: 100,000 requests a day | storage past 10 GB at $0.0185 per GB a month (subscriptions started before 2027-01-01 stay at $0.015 until 2027-03-15). Cloudflare's guide has a checkout step to turn R2 on, and a payment method is probably needed even for the free amount (not confirmed) |
| **C. The same, with Backblaze B2 as the store** | as B, with B2 behind Cloudflare | 10 GB stored; downloads free up to three times what is stored, and free through Cloudflare | $6.95 per TB a month; $0.01 per GB of downloads past the free amount |
| **D. A pointer scheme of the project's own** | the repository keeps a small list of each file's name and fingerprint; a script fetches the files from a public bucket (R2 or B2); uploads go through the Hub | as B or C | as B or C |
| **E. git-annex** | a long-standing tool that keeps pointers in git and the files in "special remotes" (S3, B2, and many more) | depends on the store | depends on the store. GitHub does not hold annex files, it is hard for newcomers, and it is weak on Windows |
| **F. DVC** | a Python tool built for machine-learning data: `.dvc` pointer files in git, files in an S3-like store such as R2 or B2 | depends on the store | depends on the store. One more tool and one more set of commands for everyone |
| **G. GitHub release files** | files attached to a GitHub release | "There is no limit on the total size of a release, nor bandwidth usage"; each file under 2 GiB | free. But only people with write access can attach files, and a release is a frozen set, not a working folder. Good for frozen packs (builds, the 2-million-face originals), not for daily work |

### What each means for the people and the machines

| | A person who joins | An agent that takes a job | The automatic gate | The site's build |
|---|---|---|---|---|
| **A. Git LFS on GitHub** (now) | Installs Git LFS once (`git lfs install`). The clone brings every current large file | The same. A job that touches no assets can clone with `GIT_LFS_SKIP_SMUDGE=1` and download none | The large-file check needs no download. The game job downloads through the cache. Fork pull requests spend the project's allowance | Downloads through the cache for the Play room's export. Fine while the cache holds |
| **B / C. Own LFS server** | Same commands. The first upload asks them to sign in with GitHub at the Worker. Downloads may be open to all | Same. Needs a token to upload, like a person | Downloads from R2 at no cost; the cache becomes optional. The large-file check stays as it is | The same, with no allowance to watch |
| **D. Own pointer scheme** | No Git LFS. Runs the project's fetch script after cloning; uploads through a Hub form or a script | Must learn the script | The check is rewritten to read the list | Runs the fetch script before the export |
| **E. git-annex / F. DVC** | Installs and learns another tool; `git annex get` or `dvc pull` | The same, harder for an agent to get right without help | Needs the tool on the runners | Needs the tool on the runners |
| **G. Release files** | Downloads a pack by hand or by script when needed | The same | Downloads from the release at no cost | The same |

## 5. The formats

| Take | Turn away (as the only copy) | Why |
|---|---|---|
| **glTF 2.0 binary, `.glb`** | | An open standard every engine reads (Godot, Unity, Unreal, Blender, the web). Godot makes automatic LOD from it. One file, so it can't come apart |
| | `.gltf` with separate or embedded data | Text glTF with embedded data is not in LFS, so the gate turns it away over 2 MB. With separate `.bin` files it can come apart. Use `.glb` |
| | glTF compressed with Draco or meshopt | Godot 4.7.2 can't read them. Its list of glTF extensions, read from the engine here, has neither `KHR_draco_mesh_compression` nor `EXT_meshopt_compression` |
| | `.fbx` | Closed format. Godot can import it, but it is kept only beside a `.glb` ([decision record 15](../decisions/0015-one-answer-in-every-subject.md)) |
| | `.obj` | No skeleton, no animation, weak materials. Godot makes LOD from it only if it is imported as a scene |
| | `.blend`, `.usdz` | Kept only beside a `.glb`, as a source. Sources over 50 MB should not go in LFS at all (see the recommendation) |
| | Godot's own `.res`, `.scn`, `.mesh` | Only Godot reads them. Scenes as `.tscn` text may refer to `.glb` files |
| **PNG** | | Lossless. For normal maps, masks, and anything with alpha |
| **JPEG** | | Colour maps without alpha; much smaller (0.8 MB against 4.4 MB at 2048²) |
| **WebP** | | Godot reads it, and glTF can carry it (`EXT_texture_webp`, which Godot supports) |
| **KTX2 with Basis Universal** | | Godot reads it inside glTF (`KHR_texture_basisu`, supported). Small to download, transcoded on the graphics card. Lower quality; best for the browser build |
| **EXR, HDR** | | High-range light: skies and light probes only |
| | `.tga`, `.bmp`, `.dds`, `.psd`, `.kra` as game textures | Old, closed or working formats. `.psd` and `.kra` working files may be kept beside the exported PNG |

Two rules go with the formats: no texture larger than 4096 (2048 is the normal size), and every `.glb` keeps the triangle budget of its kind.

## 6. Recommendation

This is a recommendation, not a decision. A move of the storage would be its own decision record. This job only prepares it.

**The budget**

1. **Take the budget table of section 2 as the rule for the vista,** and check it again when the first real models are in (job 9's goat, job 14's figure). Every model must have lighter copies; nothing goes in at full weight from an AI tool.
2. **Kit pieces share materials and are drawn as MultiMesh in blocks.** This is needed for the browser, where nothing is merged by itself.
3. **The gate can check the budget.** A later job could read each new `.glb`'s header and turn away one over its kind's triangle count, or with a texture over 4096. Each kind is known by its folder in `game/assets/`. Not built here.
4. **The `--cost` flag of the pyramid plain could also print the triangles and draw calls in view,** so each piece of work can show it stays inside the whole-view budget. Not built here.

**The storage**

5. **Stay on Git LFS on GitHub for now,** as [decision record 15](../decisions/0015-one-answer-in-every-subject.md) chose. Today it costs nothing and needs no new tool.
6. **Keep only game-ready files in LFS.** The heavy originals from AI tools (a 2.4-million-face goat is about 90 MB) and large working files should not go into the repository. Nothing in LFS can ever be deleted. They can stay with their maker, or be attached to a GitHub release, which is free, with their fingerprint written in the asset's README.
7. **Set the Git LFS spending limit to $0 and turn on the alerts.** Then GitHub never charges. Going over the free amount blocks LFS until the next month, which would stop the gate's game test and the Play room's export. That moment is the signal to move. Setting the limit is the creative director's step, in GitHub's billing settings.
8. **Spend fewer downloads.** Agents and people on jobs that touch no assets clone with `GIT_LFS_SKIP_SMUDGE=1`. CONTRIBUTING and the agent guide could say so. Keep the gate's and the site build's LFS cache, and keep the current large files well under 5 GB so the cache holds.
9. **When to move.** Move at the first of these:
   - LFS downloads pass 90% of the free 10 GiB in a month;
   - storage passes about 8 GiB;
   - the current large files pass about 4 GB.
10. **Where to move: option B.** Use Git LFS with the project's own server, a Cloudflare Worker with R2 storage. Everyone's commands stay the same: a new `.lfsconfig` points LFS elsewhere. Downloads are free, so forks, clones and automatic runs stop costing anything. The Worker can allow uploads only from people on the roster who have accepted the agreement.
    - **What it costs:** free up to 10 GB stored. Past that, **R2 costs money**, about $0.0185 per GB a month (around $0.40 a month at 30 GB). Turning R2 on probably needs a payment method, even for the free amount.
    - **If no payment method may be used:** Backblaze B2 behind Cloudflare is the other choice. Its first 10 GB are also free, and it too costs money past that.
    - **The old files:** the files already in GitHub's LFS stay there and keep counting as storage, but under 10 GiB that is free.
11. **Keep the browser build small.** The Play room is served by GitHub Pages: 1 GB per site and a soft limit of 100 GB of downloads a month. Keep the browser download under about 150 MB, use Basis Universal or smaller textures for it, and leave the dust and other full-renderer effects to the downloaded game.

## 7. What was tried

- The job, decision records 14, 15, 16 and 21, the pyramid plain's README and `place.gd`, job 9, `game/assets/README.md`, `.gitattributes`, the gate's large-file check, the gate and site workflows, the web export preset and the Play room's notes were read.
- The machine's chip and memory were read with `sysctl` and `system_profiler`, and Godot's version with `godot --version`.
- A throwaway Godot 4.7.2 project, kept outside the repository, measured:
  - triangles in view (1 to 32 million, with and without shadows);
  - separate objects (1,000 to 20,000, shared and own materials, with and without shadows);
  - automatic LOD (300 copies of a 100,000-triangle mesh, LOD off and on).

  It ran in Forward+ and in Compatibility on the desktop. It was also exported for the web like the Play room and run in a Chromium-based browser on the same machine, served from this computer only.
- Godot made automatic LOD at run time through `ImporterMesh.generate_lods`, the same code its glTF import uses.
- Godot itself was asked which glTF extensions it supports.
- Godot wrote `.glb` files of 1,000 to 2.45 million triangles, and their sizes were measured. A 2048² texture was saved as PNG and JPEG and measured.
- GitHub's own pages were read on 2026-12-11: Git LFS billing, the pricing calculator, LFS file limits, removing LFS files, release limits, Pages limits, the Actions cache. So were Cloudflare's R2 pricing, R2 public buckets and Workers pricing, Backblaze B2's pricing, and Godot's documentation on mesh LOD, visibility ranges, occlusion culling, renderers, web export and importing images.
- Published triangle counts for characters were looked for. They are mostly forum figures and differ widely: a hero "near 80k" on Polycount; NPCs at "20-40k" on Unreal's forum; bosses at 25,000 to 45,000 in CryEngine's documentation. The budgets above lean on the measurements and the pixel arithmetic more than on them.

## 8. What was not checked

- **No RTX 2060 and no plain M1 were used.** Every figure for them is scaled from the M1 Max by graphics power on paper (about 0.6 and 0.25). That is a rough guide. The budget should be checked on a real M1 and a real RTX 2060 PC before the vista ships.
- **GPU time alone was not measured.** Godot's GPU timer returned 0 on this Mac, so all figures are whole frame times.
- **The test scenes were spheres and boxes, not real models.** Real models with textures, alpha leaves and skinning cost more per triangle. Job 9's goat should be measured against this table.
- **The vista itself was not measured with models in it.** None exist yet. The effects' cost comes from the pyramid plain's README, measured on the same M1 Max.
- **The browser was one Chromium-based browser on one fast Mac,** capped at 120 frames a second. Safari, Firefox, Windows, Linux, laptops with built-in graphics and phones were not tried. Neither was whether Safari on a Mac shows S3TC textures.
- **Visibility ranges, occlusion culling and Basis Universal textures were not measured.** Whether occlusion culling works in Godot's web build was not checked.
- **Godot's web build and memory:** whether the whole game pack is held in the page's memory, and the browser's memory ceiling, were not checked.
- **Whether GitHub Pages compresses the game pack** (`.pck`) when it sends it was not checked. It compresses the engine file.
- **Whether R2 needs a payment method for its free amount** was not confirmed. Cloudflare's product page says no card is needed; its guide has a checkout step.
- **No Git LFS server on Cloudflare was set up or tried.** The open-source ones named were found, not tested.
- **The cost scenarios are made-up examples** to show how the costs grow, not forecasts.
- **The Actions cache's real headroom** depends on what else the repository caches; it was not read from GitHub.
- **GitHub's terms on using release files to hold large art** were not read.

## 9. Sources

Read on 2026-12-11.

- GitHub, Git LFS billing: <https://docs.github.com/en/billing/concepts/product-billing/git-lfs>
- GitHub pricing calculator, Git LFS ($0.07 per GiB stored, $0.0875 per GiB downloaded): <https://github.com/pricing/calculator?feature=lfs>
- GitHub, about Git LFS (file size limits): <https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-git-large-file-storage>
- GitHub, removing files from Git LFS: <https://docs.github.com/en/repositories/working-with-files/managing-large-files/removing-files-from-git-large-file-storage>
- GitHub, about releases: <https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases>
- GitHub Pages limits: <https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits>
- GitHub Actions dependency caching: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching>
- Cloudflare R2 pricing: <https://developers.cloudflare.com/r2/pricing/>
- Cloudflare R2 public buckets: <https://developers.cloudflare.com/r2/buckets/public-buckets/>
- Cloudflare Workers pricing: <https://developers.cloudflare.com/workers/platform/pricing/>
- Backblaze B2 pricing: <https://www.backblaze.com/cloud-storage/pricing>
- FlyByWire, a study of Git LFS hosts that proposes a Worker with R2: <https://devops.flybywiresim.com/projects/git-lfs/02_storage-solution/>
- git-lfs-hub (an LFS server on a Cloudflare Worker and R2, with GitHub sign-in): <https://github.com/git-lfs-hub/deploy>
- Godot, mesh LOD: <https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html>
- Godot, visibility ranges: <https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html>
- Godot, occlusion culling: <https://docs.godotengine.org/en/stable/tutorials/3d/occlusion_culling.html>
- Godot, renderers: <https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html>
- Godot, exporting for the web: <https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html>
- Godot, importing images: <https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html>
- GPU power of the M1 and M1 Max (2.6 and 10.4 TFLOPS): <https://appleinsider.com/articles/21/10/19/m1-pro-and-m1-max-gpu-performance-versus-nvidia-and-amd>, <https://www.notebookcheck.net/Apple-M1-Max-32-Core-GPU-Benchmarks-and-Specs.579797.0.html>
- Character triangle counts: CryEngine character budgets <https://www.cryengine.com/docs/static/engines/cryengine-5/categories/23756816/pages/23307976>; Polycount <https://polycount.com/discussion/comment/1961642>; Unreal forums <https://forums.unrealengine.com/t/recommended-polycount-for-character/45715>
