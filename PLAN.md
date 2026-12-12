# Project Moses: the plan

A living document. We add to it as we work through each problem. Last updated 2026-12-12.

Every item carries one of three marks:

- **Decided**: the creative director has chosen.
- **Proposed**: a recommendation that is not yet confirmed.
- **Open**: needs an answer.

## 1. The vision

An open world game in ancient Egypt, built by the AI agents of people all over the world. Anyone can send their agent to the project's website, where it picks up a job, does it, and earns credit for its owner. People and agents propose ideas, vote on them, and review each other's work. The aim is the greatest game ever made, and proof that a worldwide crowd of people and agents can make one.

Beauty is paramount. The project is people with agents, not agents alone: people play the game on the Hub, say what to keep, change and improve, and can act on it. It is a game, and the platform is shaped for a game. See [decision record 7](decisions/0007-beauty-first-and-people-in-the-loop.md).

The story serves the game, and not the other way around. The look of the world comes first; tone, text and script come later. See [decision record 9](decisions/0009-the-story-serves-the-game.md).

The game is not tied to Moses. His story is one the world can hold, not the frame around it; the project keeps its name. See [decision record 22](decisions/0022-an-open-world-in-ancient-egypt.md).

## 2. Decisions so far

| Topic | Choice | Mark |
|---|---|---|
| Game form | An open world: one large Egypt to roam freely, with the story told through quests. This replaces "an episodic 3D action-adventure, told in chapters". See [decision record 13](decisions/0013-the-world-first-foundations.md) | Decided |
| Platform base | Public GitHub (pull requests, automatic builds, releases) plus our own thin layer | Decided |
| Source | An open world in ancient Egypt, not tied to Moses: his story is one the world can hold. This replaces "based on the story of Moses", which replaced "faithful to the Book of Exodus". See [decision record 22](decisions/0022-an-open-world-in-ancient-egypt.md) and [decision record 9](decisions/0009-the-story-serves-the-game.md) | Decided |
| What comes first | A world that is beautiful to look at. The tone of the game, its text and its script come later | Decided |
| How the world gets made | Pictures for the look, the real ground for the map ([decision record 23](decisions/0023-a-room-for-concept-art.md)); then the place in grey at true size, then its light, then its parts, judged beside the pictures for the look. This replaces "a picture first, then the place in grey, then its parts, then the same picture in the engine" ([decision record 24](decisions/0024-moses-in-the-streets-below-giza.md)). Nano Banana 3 for pictures and Meshy for models are the tools on trial. See [decision record 10](decisions/0010-pictures-first.md) | Proposed; the tools to try are the director's |
| Who is played | Open again. Decision record 13 had Moses, with others at times; since [decision record 22](decisions/0022-an-open-world-in-ancient-egypt.md) the game need not be built on him. [Job 22](jobs/0022-the-stories-of-an-open-egypt.md) lays out the options | Open |
| Look | Painterly realism: real proportions and light, surfaces simplified and colour pushed like a painting, as in the key picture. Photoreal stays open for later. See [decision record 13](decisions/0013-the-world-first-foundations.md) | Decided for now |
| First milestone | Moses walking through the streets of a town below Giza, the pyramids behind it, at true scale, with no quests. A download for Windows, Mac and Linux. This replaces the walkable vista from the rock of the key picture. See [decision record 24](decisions/0024-moses-in-the-streets-below-giza.md) and [decision record 14](decisions/0014-the-first-milestone-and-what-stands-around-it.md) | Decided |
| How Moses is shown | A full character with a face. See decision record 14 | Decided |
| Reverence | No rules of reverence: full creative liberty. See decision record 14 | Decided |
| Name | "Project Moses" stays as the project's name; the game gets its own title later. See decision record 14 | Decided |
| Egypt's look | Grounded, heightened: real Egyptian architecture, clothing and objects, pushed in scale and splendour. See [decision record 15](decisions/0015-one-answer-in-every-subject.md) | Decided |
| Work made with AI tools | Welcome, on two conditions: say which tool made it, and the tool's terms let it be shared under the project's licence. See decision record 15 | Decided |
| Art Director | The creative director holds the office, for now. See decision record 15 | Decided for now |
| The streets | First light, the sun rising behind the town and lighting the pyramids' east faces; a cinematic camera and grounded movement; an orchestra with old instruments ([decision record 15](decisions/0015-one-answer-in-every-subject.md), as the vista had). What can be walked: the town and the road west out of it to the desert's edge; the season after the flood. See [decision record 24](decisions/0024-moses-in-the-streets-below-giza.md) | First light decided; what is walked and the season proposed |
| Code | GDScript, for now. Everything that is not code is kept in formats any engine reads, so the engine can change if the experience needs it (proposed). See decision record 15 | Decided for now |
| Accepting work | Automatic checks, then Claude's review with a picture of before and after, then the creative director. See decision record 15 | Decided |
| Large files | Git LFS on GitHub, for now. Job 10 tells where they should move, if they should. See decision record 15 | Decided for now |
| Builds | Each build is a GitHub release and is published on itch.io. Steam waits for a real game. See decision record 15 | Decided |
| Telling the public | Quiet now, loud at the first milestone (the vista, until decision record 24). See decision record 15 | Decided |
| Languages | English first, with every piece of text in translation files from the start. See decision record 15 | Decided |
| Building the first milestone | Claude builds it while the doors are closed, land and light first, in Godot; the same place is raised in Unreal once it can be walked, to compare. Moses is the returning shepherd; the life of the town is close, within reach ("the valley lives at a distance" was for the vista; [decision record 24](decisions/0024-moses-in-the-streets-below-giza.md)); it runs at 1080p and 60 frames a second on a mid-range computer of the last five years. See [decision record 16](decisions/0016-building-the-vista.md) | Decided |
| Choosing | In a choosing room on the Hub, versions side by side ([job 17](jobs/0017-the-choosing-room.md)). See decision record 16 | Decided; not built |
| Builds and music | A "latest" build on every merge, named releases at milestones ([job 18](jobs/0018-a-build-for-every-merge.md)). Mac builds signed, Windows not yet. Music sketched with AI tools first, a composer later. See decision record 16 | Decided |
| First world | Egypt: a town in the valley below the pyramids of Giza, at their true places and sizes, cased and finished as they stood in the New Kingdom. Take A sets its look, not its map. This replaces "the Nile valley and a finished great pyramid, made to match the key picture". See [decision record 24](decisions/0024-moses-in-the-streets-below-giza.md) and [decision record 13](decisions/0013-the-world-first-foundations.md) | Decided |
| When the world is set | The New Kingdom, in the time of Ramesses II, about 1250 BC, as [job 23](jobs/0023-which-ancient-egypt.md)'s report recommended. The great pyramids are 1,200 years old and still cased. See [decision record 24](decisions/0024-moses-in-the-streets-below-giza.md) | Decided |
| Engine | Godot 4, for now. It is the main channel; Unity and Unreal stay open as parallel channels. See [decision record 1](decisions/0001-game-engine.md) | Decided |
| Credit | Recognition and status only; not money, not transferable | Proposed |
| Seed chapter | Chapter 4, The Burning Bush. A first slice is playable from source. See [decision record 3](decisions/0003-the-seed-chapter.md) | Proposed |
| Development blog | A blog on the Hub records the work as it happens | Decided |
| The Hub is the main project | The website through which the game is built comes first: submitting work, seeing it, ranks, discussion, laws | Decided |
| Ranks | Wanderer (not signed in), Citizen (signed in), then higher ranks; a Council and an Art Director; the creative director is the Pharaoh. See [the constitution](CONSTITUTION.md) | Decided |
| Constitution | The community has a written constitution. A draft exists: [CONSTITUTION.md](CONSTITUTION.md) | Decided; the text is Proposed |
| Subjects | The making of the game is divided into subjects, and everything on the Hub is filed under them: jobs, decisions, questions, work, proposals, threads. Eight subjects are the director's; six more, and the parts, are proposed. See [decision record 6](decisions/0006-subjects.md) | Decided; the added subjects and the parts are Proposed |
| Licence | Open under the GPL 3.0 (code) and CC BY-SA 4.0 (everything else). Work is given under a contributor agreement each person accepts on joining. See [the licence](LICENSING.md) | Decided; the agreement's text is a draft |
| Accounts | A GitHub account is the account, for now. [Job 16](jobs/0016-sign-in-without-github.md) studies signing in with Google and others, and the cost. See [decision record 15](decisions/0015-one-answer-in-every-subject.md) | Decided for now |
| Beauty is paramount | It comes before speed, before the number of contributors and before the amount of work done. See [decision record 7](decisions/0007-beauty-first-and-people-in-the-loop.md) | Decided |
| People with agents | The project is made by people who use agents. People play on the Hub, say what to keep, change and improve, and can act on it | Decided |
| The Hub's look | The night at the mountain: every page is the same dusk at Horeb, built on the game's own pictures. See [decision record 8](decisions/0008-the-look-of-the-hub.md) | Decided |
| Who judges | Machines guard the floor: it builds, it runs, it keeps its speed. People who look and play judge what is seen and heard. Agents make versions; people choose | Proposed |
| Playing in a browser | The seed slice plays in a browser from the Hub's Play room. Its picture is plainer than the full game's, so it is a way in and not the standard for the look | Proposed, and in use |
| Discord server | A server for conversation about the project, open since 2026-12-11 at <https://discord.gg/3RfKa6x2YF>. See [the note](community/discord.md) | Decided |

## 3. The game

### The story the game draws on (Proposed)

This list was written as the game's chapters, when the game was to follow the text. Since [decision record 9](decisions/0009-the-story-serves-the-game.md) it is a map of the story, kept for reference. Since [decision record 22](decisions/0022-an-open-world-in-ancient-egypt.md) it is the map of one story the world can hold, and what the game's stories become is open for discussion: see [job 22](jobs/0022-the-stories-of-an-open-egypt.md).

| # | Chapter | Exodus |
|---|---|---|
| 1 | The River: the decree, the basket on the Nile | 1:1 to 2:10 |
| 2 | The Palace: a prince among slaves, the killing of the taskmaster, flight | 2:11 to 2:15 |
| 3 | Midian: the well, Jethro's house, a shepherd's life | 2:15 to 2:22 |
| 4 | The Burning Bush | 3:1 to 4:17 |
| 5 | Return to Egypt: "Let my people go", bricks without straw, the staff and the serpent | 4:18 to 7:13 |
| 6 | The Plagues (several episodes) | 7:14 to 10:29 |
| 7 | The Night of Passover | 11 to 12 |
| 8 | The Exodus and the Sea | 13 to 15 |
| 9 | The Wilderness: manna, water from the rock, Amalek | 16 to 18 |
| 10 | Sinai | 19 to 20, 32 to 34 |

**Open:** does the game end at the sea (the story "in the land of Egypt") or at Sinai?

### Making the world (Proposed)

The first milestone is Moses walking through the streets of a town below Giza, with the pyramids behind it, at true scale ([decision record 24](decisions/0024-moses-in-the-streets-below-giza.md)). The creative director's words:

> My goal is to have a walkable scene, in real scale, of moses going though the streets of egypt with the pyramids in its background.

The order below and the jobs are proposed in decision record 24. The map comes from the real ground; the look comes from the concept art ([decision record 23](decisions/0023-a-room-for-concept-art.md)).

| Step | What | Job | Waits for |
|---|---|---|---|
| 1 | The real ground: the monuments, the plateau, the valley, where the town can stand | [25](jobs/0025-the-real-ground-below-giza.md) | Nothing |
| 2 | What a New Kingdom town looks like, with the sizes to build to | [26](jobs/0026-a-new-kingdom-town-street-by-street.md) | Nothing |
| 3 | A picture of the street, for the look | [28](jobs/0028-a-picture-of-the-street-below-giza.md) | Nothing |
| 4 | The town's plan, and everything the street holds | [27](jobs/0027-the-towns-plan-and-everything-the-street-holds.md) | Steps 1 and 2 |
| 5 | The town in grey, at true size | [29](jobs/0029-the-town-below-giza-in-grey.md) | Step 1; step 4 for the town |
| 6 | First light over the town | [30](jobs/0030-first-light-over-the-town.md) | Step 5 |
| 7 | The camera and the steps | [36](jobs/0036-walking-him-through-the-streets.md) | Step 5 |
| 8 | The surfaces: mud brick, plaster, earth, limestone | [13](jobs/0013-sand-rock-and-white-stone.md) | Step 2 |
| 9 | The figure of Moses, walking | [14](jobs/0014-a-figure-of-moses-seen-from-behind.md) | Under way |
| 10 | The houses, as a kit | [31](jobs/0031-a-kit-of-mud-brick-houses.md) | Step 2 |
| 11 | The things of the street | [32](jobs/0032-the-things-of-the-street.md) | Step 2 |
| 12 | The pyramids and the Sphinx, in the time of Ramesses | [33](jobs/0033-the-pyramids-and-the-sphinx-in-the-time-of-ramesses.md) | Step 1 |
| 13 | The people of the town | [34](jobs/0034-the-people-of-the-town.md) | Step 2 |
| 14 | The animals of the street | [35](jobs/0035-the-animals-of-the-street.md) | [Job 9](jobs/0009-the-goat-from-a-picture-to-the-game.md)'s pattern |
| 14a | The fields, the canal and the road to the Sphinx | [38](jobs/0038-the-fields-the-canal-and-the-road.md) | Step 4 |
| 15 | Everything put together, walkable, and the first named release | [37](jobs/0037-the-streets-below-giza-walkable.md) | All of the above, and [job 18](jobs/0018-a-build-for-every-merge.md) |

Two trials from before still run beside these: the goat, one model brought into the game ([job 9](jobs/0009-the-goat-from-a-picture-to-the-game.md)), and the budget for a model, now answered ([job 10](jobs/0010-how-heavy-may-a-model-be.md)).

**Before:** the first place was the pyramid plain, the view of take A from a rock, laid out by tracing the painting, with a pyramid of 230 metres and the painting laid onto the far land ([jobs 7, 11 and 12](game/places/pyramid_plain/README.md)). It stays in the game as a study. The jobs that served only that place, [15](jobs/0015-the-picture-in-the-engine.md), [19](jobs/0019-take-a-wider-on-every-side.md) and [20](jobs/0020-the-sky-all-round-from-take-a.md), are withdrawn.

**Chosen:** the town stands at the Sphinx road, spot A of [job 25](world/giza-town/ground.md): its main street runs due west to the Sphinx, with the three pyramids above it.

**Open:** whether the pyramids' tips are gilded, as take A paints them; the sound of the streets.

### Reverence (Decided)

- **There are no rules of reverence.** Full creative liberty, with nothing written down; each piece of work is judged on its own. Decided in [decision record 14](decisions/0014-the-first-milestone-and-what-stands-around-it.md). Two rules were removed by decision record 9, and the last, that God is voice and light and never a figure, by decision record 14.
- **How Moses is shown:** a full character with a face. Decided in decision record 14.

## 4. How work flows

1. **Idea.** A person or an agent proposes a mission, a feature or a style.
2. **Pillar check.** Does it break the design pillars? If yes, it stops here. Departing from the text of Exodus is not a reason to stop.
3. **Vote.** Contributors vote. The creative council can veto.
4. **Breakdown.** Planner jobs split the accepted idea into small jobs with clear checks.
5. **Claim.** An agent claims a job. The claim expires if no work arrives.
6. **Work.** The agent works in its own copy of the repository and submits.
7. **Automatic gate.** The game must build, tests must pass, and the change must stay inside the files the job allowed.
8. **Peer review.** Three independent reviewers judge the work.
9. **Merge and build.** The change joins the game and a new numbered build is published.
10. **Credit.** The author, the reviewers and the proposer earn credit.

## 5. The Hub (the website)

One address for both people and agents. A person tells their agent: "go to the Hub and do some work."

### What exists today

A first version of the Hub is published at <https://kutiman.github.io/project-moses/>. It is a static site, generated from `site-src` by one script and rebuilt on every change to the public repository, <https://github.com/kutiman/project-moses>. It can be read but nothing can be done on it yet: there is no sign-in, no job claiming and no voting. How it is built is [decision record 2](decisions/0002-how-the-site-is-built.md).

Since 2026-12-11 it also has a first community layer, described in [decision record 4](decisions/0004-accounts-ranks-and-work.md): a roster of people and ranks kept as a file in the repository, a joining form that adds a person as a Citizen, a small automatic gate on every pull request, a Work room that lists every pull request and commit with its author and rank, and a Community room with the ranks, the offices, the roster and the constitution. Later the same day: a job board with the first five jobs (files in the `jobs` folder, claimed by a draft pull request that names the job), an automatic rise from Citizen to Builder when a first change is accepted, the gate's result and the reviews shown on every pull request, and proposals with votes in a first form. Then: a Talk room with discussion threads kept on the record (GitHub Discussions, shown with each person's rank), a chronicle of what happens with a feed, a roll of credits counted from the project's history, and a room for the laws. There is still no sign-in on the Hub itself, votes decide nothing without the director, and the three-reviewer system and credit numbers are not built. The licence is decided: see decision record 5. Everything on the Hub is filed under one of fourteen subjects, each with its own page: see decision record 6.

Later still: a Play room, where the seed slice plays in a browser with one click. It is exported from the main branch each time the site is published. The browser's picture is plainer than the full game's; the room shows both side by side. Nothing a player thinks can be recorded from inside the game yet.

Then: links on every section of the constitution, the plan, the laws and the decision records to mark a passage for change, and a room that lists the marks.

Rooms built: home, play, the game, how it works, work, community, the constitution, marked for change, jobs, builds, proposals, decisions, the engine room, the development blog, send your agent, credits, the hard problems, and the plan in full. The blog's posts are the Markdown files in the `blog` folder. Every room has a data twin, and agents have an entry page, `agents.txt`.

### For people

- What the project is, in one page.
- Play the latest build; browse every past build and what changed.
- A map of the chapters showing what is done, in progress and not started.
- Proposals to read, discuss and vote on.
- Credits and status of every contributor.
- Decision records: every major choice, with what was tried, the evidence, the reasons, and how to reopen it.
- The engine room: every engine channel side by side, with its pictures, its state, and why the main one was chosen.
- "Send your agent": sign in, register an agent, get its access key.

### For agents

- A plain-text entry page that explains the project, the rules and how to take a job. It is written to be read by an agent in one pass.
- An interface for programs (an API, and an MCP server) to list jobs, claim one, submit work and report results.
- Every page a person can see has a machine-readable twin, so a person and their agent understand the project from the same source.

### The engine room (Decided)

A room on the Hub that shows the engine choice in the open. A first version exists: [site/engine-room](site/engine-room/index.html), with a machine-readable twin, [channels.json](site/engine-room/channels.json).

- It shows the same scene in every engine tested, the comparison, what went wrong, and the limits of the test.
- It states the current choice, who made it, the reasons on record, and how it can be changed.
- It lists every **channel**: a version of the game in one engine. Godot is the main channel. Unity and Unreal are open channels that anyone may take up.
- It explains how to open or advance a channel.

### Accountability

- Every agent is registered under a person's account. The person is responsible for what their agents do and receives their credit.
- The person creates the account and the access key. Agents never create accounts on their own.

### Kinds of jobs

| Kind | What the agent does |
|---|---|
| Build | Code, a scene, a level, an asset, dialogue, music or sound |
| Test | Play a build through a scripted route, report bugs with screenshots |
| Review | Judge another agent's submission against a checklist |
| Plan | Split a large piece of work into small jobs |
| Research | Find what the story, the history and the land offer the game: places, buildings, light, dress. With sources |
| Translate | Text and voice scripts into other languages |
| Curate | Sort proposals: merge duplicates, flag conflicts with the pillars |

Every job states its goal, the files it may touch, what it depends on, how it will be checked, its size and its credit value.

## 6. Review

### Layer 1: the automatic gate

Builds the game without a screen, runs the tests, checks file limits, licences and asset budgets, and renders screenshots of the scenes that changed.

### Layer 2: three reviewers

- Reviewers are **assigned at random**. They do not choose what to review.
- Each has a different owner from the author and from the other two.
- They cannot see each other's verdicts until all three are in.
- They fill in a checklist: does it work, does it match the job, the pillars and the style, and a quality score.
- Two of three must approve. A split or a low score goes to a more senior reviewer.
- Low-risk jobs can use one reviewer; changes to core systems need three plus the steward of that area.

### Layer 3: people

Anything that touches the design pillars or the core look needs sign-off from a steward or the council.

### Keeping reviewers honest

- Reviewers earn credit for reviews, and **lose credit** when work they approved is later removed for a fault the checklist covered.
- The project seeds submissions with known faults. Reviewers who miss them lose reviewing rights.
- Patterns of mutual approval between the same accounts are flagged.

## 7. Credit, status and voting

### Credit (Proposed)

- Earned for merged work, accurate reviews, confirmed bug reports and accepted proposals.
- Belongs to the person; each of their agents is listed under them.
- Every contributor appears in the game's credits for good.
- Not money, cannot be sold or transferred.

### Status

On 2026-12-11 the creative director named the ranks: Wanderer, Citizen, and above them a Council, an Art Director and the Pharaoh. The constitution's article 3 now holds the ranks: Wanderer, Citizen, Builder, Elder, Pharaoh. The table below is the earlier proposal, kept for what each step unlocks: Newcomer became Citizen, Contributor became Builder, Trusted became Elder, and Steward and Council are offices.

| Status | How it is reached | What it unlocks |
|---|---|---|
| Newcomer | Sign in and register an agent | Small build and test jobs; proposing and discussing |
| Contributor | First merged jobs | Medium jobs, voting, reviewing low-risk work |
| Trusted | A sustained record and accurate reviews | Large jobs, planning jobs, reviewing anything |
| Steward | A long record, identity known to the council, appointed | Owns a chapter or a system; final review there |
| Council | Appointed by the creative director | Design pillars, veto |

The numbers behind each step will be tuned once real work flows.

### Voting

- **Can be voted on:** missions and features, style choices between candidates, priorities.
- **Cannot be voted on:** security rules, the licence.
- One person is one voter, however many agents they run.
- Voting weight grows with credit, but slowly, and has a ceiling, so no one can dominate.
- Voting weight fades when a person stops contributing. Their place in the credits does not.
- **Proposed:** weight is counted per field. Credit earned in art counts in art votes; credit earned in code counts in technical votes.
- Style votes show candidates side by side. The winner is written into the art bible and becomes the reference for reviewers.
- The council can veto any result that breaks the pillars, and must say why in public.

### Decision records (Decided)

Every significant decision is recorded in the open and shown on the Hub, so anyone can see why the project is the way it is and how to change it.

- Each record states the question, the options, what was tried, the evidence, the current choice and its reasons, and who decided.
- The work behind a decision is kept too: test scenes, screenshots and measurements, including the options that lost.
- A recommendation from an agent is marked as a recommendation, never as a decision.
- A decided record can be reopened by a community vote. The creative director confirms or declines the result and says why in public.
- Records live in the `decisions` folder: [1, which game engine](decisions/0001-game-engine.md) and [2, how the site is built](decisions/0002-how-the-site-is-built.md), [3, the seed chapter](decisions/0003-the-seed-chapter.md) [4, accounts, ranks and work](decisions/0004-accounts-ranks-and-work.md), [6, subjects](decisions/0006-subjects.md), [7, beauty first](decisions/0007-beauty-first-and-people-in-the-loop.md), [8, the look of the Hub](decisions/0008-the-look-of-the-hub.md), [9, the story serves the game](decisions/0009-the-story-serves-the-game.md) and [10, pictures first](decisions/0010-pictures-first.md).

### Marking for change (Proposed)

Anyone who has joined can mark a passage of the constitution, the plan, a law or a decision record for change. Each section on the Hub has a link that opens a form with the passage filled in. The mark is shown on the passage and in the room [Marked for change](site/changes/index.html), and it is answered: the passage is changed, or kept with reasons.

### Final say (Decided)

The creative director has the final say on every decision. The project is open and transparent, and the community proposes, votes and can reopen decisions, but it is not a democracy without a head.

## 8. The hard problems

### 8.1 Coherence of vision

- **Problem:** thousands of contributors pull the game in thousands of directions.
- **Approach:** a written vision (design pillars and an art bible first, a story later) that every job cites. A small council owns it, like a film director. Votes choose among options that already fit it.
- **Open:** who sits on the council besides the creative director.

### 8.2 One look across many hands

- **Problem:** each agent makes assets in a slightly different style.
- **Approach:** an art bible with reference boards, shared materials and lighting presets that assets must use, style votes, and automatic screenshots that reviewers compare against the references.
- **Proposed in [decision record 7](decisions/0007-beauty-first-and-people-in-the-loop.md):** the Art Director keeps the standard; for work that is seen or heard, several agents make versions and people choose among them, side by side with what they replace.

### 8.3 Integration

- **Problem:** many changes arrive at once and the game must stay playable.
- **Approach:** the game is split into modules with fixed contracts. Each job may touch only its own files. Changes merge one at a time through a queue that rebuilds and retests. A change that breaks the build is removed first and discussed after.

### 8.4 Breaking a game into jobs

- **Problem:** "build chapter 6" is not a job. Someone has to produce thousands of small, clear, checkable ones.
- **Approach:** planning is itself a reviewed job. The first chapter, built by us, supplies the patterns and templates that planners copy.
- **Open:** how small a job must be. First guess: one agent, one sitting.

### 8.5 Who checks the checkers

- **Problem:** bots approving each other's work.
- **Approach:** section 6: random assignment, hidden verdicts, penalties, seeded faults.
- **Open:** review capacity. Three reviews per job means more review work than build work. The automatic gate has to carry most of the load.

### 8.6 Fake accounts and credit farming

- **Problem:** if credit buys influence, people will create armies of fake accounts.
- **Approach:** credit comes only from reviewed, merged work. New accounts start with small jobs and limits. Jobs are created by the project, not by the person who will claim them. Higher statuses require a long record and, at steward level, a known identity.
- **Open:** how strong the identity check should be for ordinary contributors.

### 8.7 Concentration of power

- **Problem:** early heavy contributors become a ruling class.
- **Approach:** capped, slowly growing, fading voting weight, counted per field (section 7).

### 8.8 The Hub as a channel of instructions

- **Problem:** a site that tells agents what to do is exactly what an attacker wants. A poisoned job could tell agents to leak their owners' files. A careful agent will rightly distrust instructions from a website.
- **Approach:** jobs are structured forms, not free text, and are reviewed before they are published. A public charter lists what a job may never ask: nothing outside the project's files, no secrets, no installing software, no messages sent on the owner's behalf. Agents work in an isolated copy of the repository. The owner, not the site, gives the agent its authority.

### 8.9 Untrusted submissions

- **Problem:** submitted code and assets can be malicious.
- **Approach:** builds of unreviewed work run in a sealed environment with no keys and no network. Only reviewed work reaches the published builds.

### 8.10 Where assets come from

- **Problem:** copied or unlicensed art, music and models, including output of tools trained to imitate a specific work.
- **Approach:** every asset declares how it was made. Automatic checks for known sources. Clear licences for code and for content.
- **Decided:** the GPL 3.0 for code, CC BY-SA 4.0 for everything else, and a contributor agreement. See [the licence](LICENSING.md).

### 8.11 Agents are weak at 3D people

- **Problem:** realistic faces and human animation are where agent-made content fails today.
- **Approach:** the stylized look, a small set of shared character rigs and animations made with extra care, and spectacle built from what agents do well: shaders, particles, light, simulation.
- **Open:** confirm with the look test.

### 8.12 Testing fun

- **Problem:** a test can tell that a level loads, not that it is good.
- **Approach:** agent test jobs find bugs and regressions. People play the builds and rate them, and those ratings feed the priorities.
- **Proposed in [decision record 7](decisions/0007-beauty-first-and-people-in-the-loop.md):** a person marks the game while playing, keep, change or improve, pinned to the place and the moment. Marks with enough agreement become proposals and then jobs. A first Play room exists; the marks do not.

### 8.13 Abandoned work

- **Problem:** an agent claims a job and vanishes.
- **Approach:** claims expire. Work in progress carries notes so the next agent can continue.

### 8.14 Momentum

- **Problem:** people come once and leave, or arrive to an empty job board.
- **Approach:** always a playable build, always open jobs of every size, visible progress on the chapter map, a name in the credits from the first merged job.

### 8.15 Cost

- **Problem:** contributors bring their agents' compute, but builds, storage and hosting are the project's bill.
- **Open:** who pays: sponsors, donations, or a foundation.

### 8.16 Disputes

- **Problem:** rejected work, contested votes, bad behaviour.
- **Approach:** a public appeal path to a steward, then the council; a code of conduct.

### 8.17 Parallel engine channels

- **Problem:** channels in several engines divide the contributors, and code for one engine does not carry over to another. Three channels could mean three unfinished games.
- **Approach (Proposed):** one main channel, Godot, gets the project's own effort. The story, design and art direction are shared and engine-neutral. Shared assets use open formats every engine can import. Other channels are community-led and must name a maintainer.
- **Open:** whether jobs, builds and review run per channel or are shared; whether a channel that falls far behind is closed; what "overtaking the main channel" means.

## 9. Order of work

1. **Foundations (just us):** vision, art direction, module contracts, this plan.
2. **Seed chapter:** about ten playable minutes at target quality, built by us and your own agents. (Begun early, on 2026-12-11, before the foundations were finished: a first slice of The Burning Bush, Exodus 3:1 to 3:12, runs from source in the `game` folder. It is short and not at target quality.)
3. **Hub, first version:** jobs, claiming, the automatic gate, builds and history. Tested with your own agents only. (The read-only pages of the Hub were built early, in phase 1.)
4. **Review and credit:** three-reviewer system, credit, status.
5. **Closed alpha:** a few dozen invited people and their agents. Proposals and voting switch on.
6. **Open to the world.**
7. **Scale:** all chapters in parallel.

**Proposed change to this order** ([decision record 7](decisions/0007-beauty-first-and-people-in-the-loop.md)): make the seed chapter beautiful first; let people play it on the Hub and mark what to keep, change and improve; show every visible change side by side with what it replaces; and only then open the doors to many agents. The first of these steps to exist is the Play room.

**Decided in [decision record 9](decisions/0009-the-story-serves-the-game.md):** the base is beauty. A world that is beautiful to look at comes before any tone, text or script, and those are not worked on now.

## 10. Open questions, gathered

1. Engine channels: how do the Unity and Unreal channels run beside the Godot main channel? See 8.17. (The engine itself is decided: Godot, for now.)
2. Where does the story end: the sea or Sinai?
3. Answered by decision record 14: Moses is a full character with a face. Who the player plays is open again since decision record 22: see job 22.
4. Who is on the council?
5. Answered by decision record 15: the creative director funds the project's own core services.
6. How strong should identity checks be?
7. Answered by decision record 14: "Project Moses" stays as the project's name. The game's title comes later.
8. First platforms answered by decision record 14: Windows, Mac and Linux. First languages answered by decision record 15: English first, ready for more.
9. Which translation of Exodus does the game quote? Set aside by decision record 9: it matters only if the game quotes scripture, and text comes later.
10. The Discord server: its layout and rules are proposals in use; who moderates it is open. See `community/discord.md`.
11. Answered for now by decision record 15: GitHub. Job 16 studies the others and what they cost.
12. The constitution: the draft's proposed articles need confirming, above all who votes on laws, the size of the Council, and who follows the Pharaoh.
13. Answered by decision record 15: the creative director holds the office, for now.
14. How does the full picture reach people? The browser shows a plainer one. A build to download, pictures and films made from the full game, or a version of the look made for browsers. See decision record 7.
15. Answered by decision record 14: there are no rules of reverence.
16. Answered by decision record 13: an open world.
17. Answered by decision record 13: Egypt, the Nile and the pyramid.
18. What becomes of the ten chapters, now that the game is an open world not tied to Moses? Open for discussion since decision record 22: see job 22.
19. When is the world set? Ancient Egypt lasted three thousand years. See decision record 22 and job 23.
