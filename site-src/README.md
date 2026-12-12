# The Hub: source

The project's website, published at <https://kutiman.github.io/project-moses/>. Everything in `../site` is generated from here, and GitHub rebuilds and publishes it on every change to the main branch.

```bash
python3 site-src/build.py
```

It needs only Python 3. To look at the result, serve the project folder and open `/site/`:

```bash
python3 -m http.server 8731 --bind 127.0.0.1
```

## Where things are

- `content/*.json`: the facts, one file per room. Each becomes a page and its data twin.
- `fragments/engine-room.html`: the hand-written body of the engine room.
- `static/`: copied as it is (the stylesheet and pictures).
- `static/assets/hub.js`: the one script, which lets a person sign in and act on the Hub. It is sent only when `signin_helper` in `content/project.json` is set; the helper itself is in `../hub-helper`.
- `build.py`: the builder. It also renders `../decisions/*.md`, `../PLAN.md` and the blog posts in `../blog/*.md` and `../CONSTITUTION.md` into pages, builds the Community room from `../community/ranks.json` and `../community/roster.json`, and builds the Work room by asking GitHub for the repository's pull requests and commits. It builds the job board from `../jobs/*.md`, and the Proposals room by asking GitHub for the issues labelled `proposal` and the thumbs on them. For each pull request it also asks for the gate's result and the reviews. The Talk room asks GitHub for the discussion threads, which needs a token: without the `GITHUB_TOKEN` environment variable the room is built empty and says so. The chronicle and the credits are worked out from what the other rooms have read. The laws room shows `../laws/*.md`. Pictures in `../art/` (JPEG) are copied to the same paths on the site, so a job, a record or a post can show one by writing its path from the project's root.

Everything is filed under the subjects in `content/subjects.json`. The Subjects room and a page per subject are built from that file and from the subject each thing names. `content/subject_paths.json` says how a change is filed by the files it touches. The build fails if any of the project's files names a subject or part that is not on the list, or if a form on GitHub does not offer exactly the listed subjects.

## Rules

- Do not edit `../site`. It is deleted and rebuilt on every run.
- Show the true state. An empty room stays empty until there is something real to put in it.
- When `PLAN.md` changes, change the matching file in `content/` too.

- Keep to the design. `DESIGN.md` says what the Hub looks like and how to add a part without breaking the look.

How and why the site is built this way: `../decisions/0002-how-the-site-is-built.md`. How its look was chosen: `../decisions/0008-the-look-of-the-hub.md`.

## First Light

The front page uses a still from the playable Giza scene. The launch link works as a standalone URL at `first-light/`. The small `assets/showcase.js` script opens the same experience inside a dialog on the homepage and removes the frame on exit. Only the poster is needed before play. Keep the paths relative so GitHub Pages can serve the Hub below its project prefix.

The self-contained WebGL 2 player lives at `static/first-light/`. Keep its packed meshes and light volume intact when publishing. Its runtime decompresses gzip data locally and also accepts bytes decompressed by the host. The Godot export in `play/game/` is independent. Test a fresh page load, launch, movement, Escape, relaunch, the close button, and standalone play after changing either path.

Codex prepared the player, original procedural geometry, lighting and ornament for kutiman. The character uses an OpenAI-generated facial texture. The street is staged for the composition. The two cover images are captures from the running scene. Three.js 0.180.0 ships with its MIT license in `vendor/LICENSE`. The [Poly Haven](https://polyhaven.com/) CC0 scans are sandy_gravel_02, clay_plaster, sandstone_cracks, poly_wool_herringbone, palm_tree_bark, weathered_brown_planks, rough_plaster_brick_04, rough_linen, brown_leather, reed_roof_03, mud_cracked_dry_03, white_sandstone_blocks_02, sand_03 and kloppenheim_06_puresky.
