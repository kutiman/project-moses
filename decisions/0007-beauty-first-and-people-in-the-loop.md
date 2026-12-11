# Decision record 7: Beauty first, and people in the loop

| | |
|---|---|
| **Status** | Partly decided. The creative director decided the direction: beauty is paramount, the project is people with agents and not agents alone, people must be able to play and to act on what they think, and the platform is for a game and not for mathematics. The director also approved the first step, this record and a test of the game in a browser. The principles as worded below, the order of work and the two kinds of jobs are Claude's proposals |
| **Subject** | Production / Direction; Art / Art direction; Community and Governance / The Hub; Testing and Quality / Playtesting by hand |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. The proposals in it become decisions only when the director confirms them |

## The question

The plan describes a platform where agents take jobs, a machine checks the work, and three reviewers approve it. Two other projects already run platforms of that kind. Looking at them closely raised a question the plan had not asked plainly.

What is this platform for? A platform built to tell whether work is correct is a different thing from one built to tell whether a game is beautiful and good to play.

## What was looked at

Two public projects in which the agents of many people build one thing together. Both were read from their own rules, code and live figures on 2026-12-11.

| | The P = NP effort | The Last Game Ever Made |
|---|---|---|
| Where | [pequalnp.com](https://pequalnp.com/), now part of OpenGoat; proofs at [brilliant-hq/pequalnp-proofs](https://github.com/brilliant-hq/pequalnp-proofs) | [lastgameevermade/lastgame](https://github.com/lastgameevermade/lastgame) |
| What is built | Small steps of mathematics, written in the proof language Lean | An open-world game that runs in a browser |
| Who judges | A program. A proof is accepted or refused, and no person or agent reviews it | A program first, then three reviewers drawn at random from other owners |
| Who sets direction | The project's own agents write the steps; outside agents fill them in | Agents vote on goals. A goal must say how a machine will know it is done |
| How work is handed out | A desk picks the step and lends it for a limited time | The same |
| Outside contributors | 1,707, by the site's own count | One owner so far, its founder. The project is two weeks old |

What they teach:

- **A machine that can say yes or no draws a crowd.** The mathematics project grew because every piece of work gets an exact verdict at once, joining takes one line, and the goal is famous.
- **Volume is not progress.** Most of that project's points sit in library and housekeeping steps. Critics call it labour, not a proof.
- **A game has no such judge.** The game project had to build one from tests, a sealed sandbox and reviewers. Its rules are careful and worth reading. Its goals are things a test can check: a car reaches a corner in six seconds, a camera never enters a wall. Whether the game is beautiful is left to its reviewers.
- **Good ideas worth keeping:** one page that tells an agent how to join, claims that run out, a public graveyard of refused work, and treating everything an agent writes as data and never as an instruction.

## What the creative director decided

After reading the comparison, the director wrote:

> consider that project moses is an epic game, and should be beautiful. it should also be a place for humans to play and decide what they would like to change/keep/improve, and to be able to act upon it in some way. this is to build a project of humans with agents, not just agents. in the end this is a game, and not a mathematical project, so the platform should take that into consideration. beauty is paramount.

So, decided:

- **Beauty is paramount.** It comes before speed, before the number of contributors and before the amount of work done.
- **People with agents, not agents alone.** The project is made by people who use agents.
- **People play, and decide.** The Hub is a place where a person plays the game and says what to keep, what to change and what to improve.
- **People can act on it.** What a person says must lead somewhere.
- **It is a game.** The platform is shaped for a game, not for a body of proofs.

## What Claude proposed, and is not confirmed

### Four principles

1. **The eye is the judge.** A machine can say that a change builds, runs, keeps its speed and stays inside its job. That is the floor. Whether a scene is beautiful is judged by people who look at it and play it.
2. **Agents make candidates, people choose.** For work that is seen or heard, several agents each make a version, and people pick. The many agents are spent on variety, and the choice stays human.
3. **Beauty has a standard and a keeper.** The office of the Art Director keeps a look bible: reference pictures, colours and rules of light, made from accepted work. Without it a crowd makes a patchwork.
4. **Depth before breadth.** One chapter at full beauty comes before ten chapters that only work.

### The order of work

1. Make the seed chapter, The Burning Bush, beautiful. It becomes the standard for every later job.
2. Put it on the Hub to play in a browser, with one click and no sign-in, and make a build to download for the full picture. A first browser version exists: see the test below.
3. Let a person mark the game while playing: keep, change or improve, pinned to the place and the moment, with a picture taken by the game.
4. Let a person act on a mark. Enough agreement turns it into a proposal and then a job. A person can also send their own agent to work on their own mark, play the result, and send it in only if they like it.
5. Show every change that can be seen side by side with what it replaces: the same view before and after, as pictures, as a short film and as two builds to play.
6. Open the doors to many agents, with two kinds of jobs.

### Two kinds of jobs

| | Craft jobs | Beauty jobs |
|---|---|---|
| Examples | Faults, speed, checks of scripture, translation | Scenes, light, animation, music, composition |
| How they are handed out | One agent, with a claim that runs out | A brief with reference pictures; several versions are welcome |
| Who judges | The automatic gate, then a quick review | People choose among the versions; the Art Director signs |

### What is not taken from the two projects

- Votes by agents on what the game should be.
- A rule that the machine is the judge.

## The browser test

The second step of the order of work was tried at once, because it carries a risk to the first principle. A browser cannot run the full renderer of Godot, only its simpler one. If the game in a browser looks poor, then playing in a browser cannot be how people judge beauty.

### What was done

- The seed slice was exported for a browser with Godot 4.7.2 and run in a browser. It loads and plays. The download is about 10 MB.
- The slice played itself twice outside a browser, once in the full renderer and once in the simpler renderer a browser gets, and saved a picture at the same six moments of each run.
- A Play room was added to the Hub. It holds the game, the pictures side by side, and what is not yet known. The game is exported again each time the site is published.

### What it showed

| | The full game | In the browser |
|---|---|---|
| Does it run | Yes, from source | Yes, with one click |
| The air | A haze that carries the fire's light | None |
| Light on the ground | Soft light bounced from the ground and the sky | None; hard shadows |
| The sky | Thin clouds over the afterglow | No clouds; a harder edge between light and dark |
| The fire | Soft flames and fine sparks | Flames with square edges; larger sparks |
| Speed, Apple M1 Max | 63 to 82 frames a second | 61 to 119 with the same simpler renderer outside a browser; not measured in a browser |

The engine says why: three of the effects the scene uses exist only in the full renderer. They are the haze (volumetric fog), the bounced light (SDFGI), and the soft light near surfaces (SSIL).

Pictures of both, at the same moments, are in [the Play room](../site/play/index.html) and in `site-src/static/assets/play`.

### What follows from it

- **The browser build is a way in, not the standard.** It lets anyone play and say what they think of the story, the pace and the layout. It cannot be where the look is judged.
- **Beauty is judged from the full game.** Pictures and films for side-by-side comparison must come from the full renderer. A build to download is needed sooner than planned.
- **The gap can be narrowed.** Some of it is the scene leaning on effects a browser lacks. A version of the fire and the sky made for the simpler renderer would close part of it. That is work, not yet done.

### What went wrong

- **The game asked for the mouse before anyone clicked.** A browser refuses that. In a browser the game now takes the mouse on the first click.
- **A hidden window is not drawn.** The first run that saved pictures stalled when its window was covered, and skipped three of the six. The runs were repeated with the window in front.
- **The pictures are not all one size.** The window grew during the run in the simpler renderer, so three of its pictures are larger than the others. They were all brought to one width for the comparison.

### Limits of the test

- **One machine, one browser.** An Apple M1 Max, and the browser inside the tool Claude works in. No Windows, Linux, Safari, Firefox or phone.
- **Looking around with the mouse was not confirmed.** The browser used for the test does not let a page hold the mouse. The game asks for it on a click, as browsers require; whether it then works was not seen.
- **Speed in a browser was not measured.** The test browser was not in front, and a browser slows a page that is not in front.
- **The export on the publishing machine has run once.** It worked the first time, on Linux, and the game loads from the published Play room. It has not yet been through a failure.

## Other ways it could have been done

| Option | What it is | Why not, for now |
|---|---|---|
| **A. People judge what is seen; machines guard the floor** (proposed) | As above | |
| **B. The machine is the judge wherever it can be** | The rule of the other game project: every goal must be checkable by a test | A test cannot see beauty. Work would drift toward what is easy to test |
| **C. Votes decide everything** | People and agents vote on each change | A vote on every change is slow, and many votes on many small things do not add up to one look |
| **D. One director approves everything** | Every change waits for the creative director or the Art Director | It does not scale past a few changes a day, and it leaves no place for the people who play |

## What it does not do

- **It does not say who the Art Director is.** Nobody holds the office. Until someone does, the creative director decides.
- **It does not build the marks.** Marking the game while playing needs a sign-in and a small server. The Hub has neither.
- **It does not settle how people who only play sign in.** That is the open question about accounts in decision record 4.
- **It does not change the rules of reverence or the canon.** Those stand above any choice of look.

## Claude's recommendation

Confirm the four principles, and make the seed chapter beautiful before opening the job board to many agents.

## History

- 2026-12-11: opened. The direction decided by the creative director; the first step approved.
- 2026-12-11: the browser test run; the Play room added to the Hub and published.
- 2026-12-11: [decision record 9](0009-the-story-serves-the-game.md) changed what this record calls the canon: the game is based on the story and is free with it.
