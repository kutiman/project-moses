# Decision record 20: A piece of work says what it is

| | |
|---|---|
| **Status** | Decided. The creative director asked for the work pages to become clearer, and for the fix to be built and published. How it is done is Claude's proposal, and the director can change any of it |
| **Subject** | Community and Governance / The Hub |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |
| **Shown on the Hub** | Every piece of work's page, the Work room, the front page's "Look and vote", and each piece's thread on GitHub |

## The question

[Decision record 18](0018-a-voice-on-the-work.md) gave every piece of work a page and a thread on GitHub, where people vote and comment. The first comment on one came from the creative director, on [the pyramid plain, stage 2: First light](../site/work/pyramid-plain-light/index.html):

> I don't understand this. What does it relate to? If it is concept art, then it is bad, because it looks much worse than the original image. It is not clear what will happen with it if approved. This need to change and become clearer

The director was right on each count. The page opened on two pictures side by side with no label: the concept art the game is built towards, and a screenshot of the game in grey blocks after this step. It read as a worse copy of the painting. The words were written for whoever did the work ("take A", "the grey place", "0.22 to 0.11 in mean brightness"). Nothing said that a later stage had already built on it. And a vote asked whether the work "should stay as it is", when it was already in the game and only one step of many.

The comment also did not reach the Hub. The site was rebuilt when an issue was opened or closed, but not when someone commented, so comments waited up to an hour.

## What was decided

**Every piece of work says what it is, first, in plain words.** A box at the top of its page:

- For a step of a place: *a step in building the game, not concept art*, which place, what step of how many, that the pictures are screenshots from the game, what this step did in one or two plain sentences, and that the game will look rougher than the painting until the place is finished.
- For a take of a key picture: *concept art, not the game*, who made it and with what, and whether it was chosen.

**The goal beside the game, labelled.** A step's page shows the place's key picture beside the game's view after the step, captioned "The goal: the concept art" and "The game after this step". Pictures made of two pictures side by side say in their caption which side is which.

**Where it sits.** The box shows every step of the place, this one marked, and the open jobs that come next. A step that a later step built on says so and links to it. The Work room marks it "Earlier step", and a take that was not chosen "Not chosen". The front page's "Look and vote" and its count list only the work to judge now.

**What a vote asks.** A step asks *is this step going the right way?* For: the next steps build on it as it is. Against: it should be redone another way. A take of a key picture asks *should the game be built towards this picture?* Either way a vote changes nothing by itself: the director decides and answers on the thread, as record 18 says.

**The thread says the same.** The opening words of each work thread on GitHub are written the same way, and the publishing workflow keeps them in step with the Hub, so a thread opened before this change is rewritten. Only the workflow's own opening post is touched, never a comment.

**Plain words at the source.** A stage's `README.md` under `art/` has a `plain:` line, which the Hub shows first. Its lead picture is the game's view, and the key picture is set beside it by the Hub. How to write one is in [`art/README.md`](../art/README.md).

**Comments show within minutes.** The Hub is rebuilt whenever someone comments on an issue (a proposal or a piece of work), as well as at the hour. Comments on pull requests rebuild nothing. A publish takes about a minute and a half. One runs at a time, and one more may wait behind it: a publish under way is no longer cancelled by a newer one, and many comments during one publish come together in the next. So a comment a minute means about one publish every two minutes, never one per comment, and the site keeps updating while people talk. Builds run on GitHub's free minutes for public projects.

## What was checked and what was not

Built locally and looked at on a desktop and a phone: the stage 2 page, the stage 3 page, the takes of the key picture (chosen and not chosen), the Work room and the front page. The director's comment shows on the stage 2 page once built. The new opening words of thread 12 were printed from the built data, not posted. They are posted by the publishing workflow when this change reaches the main branch.

Not checked before publishing: the comment trigger and the queueing, which only GitHub can run. They are checked after the first comment once this is live.
