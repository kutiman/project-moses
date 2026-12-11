# Decision record 11: Acting on the Hub

| | |
|---|---|
| **Status** | Decided in direction. The creative director asked for the work of the community to be done on the Hub itself, posted to GitHub or wherever the project is kept, and approved building the first step. The shape below, GitHub as the record with a sign-in helper and a script on the Hub, is Claude's proposal. It is built and switched on, and not confirmed |
| **Subject** | Community and Governance / The Hub; Infrastructure / Site build and hosting |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |

## The question

Until now the Hub could only be read. [Decision record 2](0002-how-the-site-is-built.md) said so in its limits: "Nothing on the site can be done yet, only read." Every button that does something, Join, Make a proposal, Vote, Mark for change, opened a form on GitHub. [Decision record 4](0004-accounts-ranks-and-work.md) named the cost: no sign-in on the Hub, and forms "clumsier than a real app."

The creative director made the first proposal on the Hub and found the way there hard to follow. How can the work be done on the Hub?

## What the creative director said

> how do i do this all from the site? i dont understand how to. do we need to create it into n app first? i see that everything takes you out to github, which is unconvenient. i wish that all this work can be done directly from the hub, and maybe just posted on github or wherever it is hosted.

Claude answered with the shape below. The director's answer:

> Yes, build it

So, from the director: **the work is done on the Hub, and kept where the project is kept.** The first step is to be built.

## What Claude proposed, and is not confirmed

### Act on the Hub, keep the record on GitHub

- **No app is needed.** A website can do all of it. What was missing is one small piece that runs on a server, which GitHub Pages cannot run.
- **Sign in once, on the Hub,** with a GitHub account. A small helper on Cloudflare's free plan finishes the sign-in. It is the only server, it stores nothing, and its whole job is to swap GitHub's one-time code for a token.
- **Then act on the page.** Join, propose, vote and comment without leaving the Hub. Each action is written to GitHub by the person's own browser, under their own name, exactly as GitHub's own forms write it. GitHub stays the record: the history, the openness and the free hosting stay as they were.
- **What you do shows at once.** The Hub's pages are rebuilt when a proposal opens or closes and once an hour, so a new vote can take up to an hour to show to someone who is not signed in. The parts a signed-in person acts on are read fresh from GitHub, so a vote shows to them when it is cast.
- **The key opens one door.** Signing in goes through a GitHub App that is installed on this project only, and may touch only its issues: proposals, joining and marks. It cannot touch the code, or anything else in a person's account.
- **Every page still works without the script.** The links to GitHub's forms stay where the script is not running.

### In three steps

1. **Sign in, join, propose, vote and comment.** Built, with this record. **Mark a passage for change:** added the same day.
2. **A room where versions are shown side by side and chosen,** the room [decision record 10](0010-pictures-first.md) found missing. The first use: the takes of the key picture.
3. **Sending pictures and other work from the Hub.** Harder, because a file has to arrive as a proposed change on GitHub. Until then it is sent on GitHub.

## What was built

| Part | What it is |
|---|---|
| [`hub-helper/`](../hub-helper/README.md) | The sign-in helper for Cloudflare Workers, its settings, its tests, and the steps to switch it on |
| `site-src/static/assets/hub.js` | The Hub's one script. It signs a person in, and adds joining, proposing, voting and commenting to the pages that have them |
| A page for each proposal | `proposals/<number>/`: what is proposed and why, who voted which way by name, and the comments. Built for everyone, with or without the script |
| `.github/workflows/hub-forms.yml` | GitHub drops the label of an issue opened by someone who may not write to the repository. This job puts back the label GitHub's own form would have put on, and rebuilds the Hub |
| `signin_helper` in `site-src/content/project.json` | The helper's address. While it is empty, the Hub is built as before, with no script |

Rules the script keeps:

- **Joining ticks the same boxes as GitHub's form,** read word for word from that form when the Hub is built. The build stops if the form does not ask for the current contributor agreement.
- **A proposal is written in the same words GitHub's form writes,** so the Hub reads one sent from the Hub and one sent from GitHub the same way.
- **One person, one vote.** For and Against are the thumbs-up and thumbs-down on GitHub. Choosing one takes back the other. A thumb each way still counts as neither.
- **Only citizens act.** A person who is signed in but not on the roster is shown the way to join. Comments, like proposals, are shown once their author is a citizen.
- **What people type is shown as typed.** Nothing in a proposal or a comment is run or turned into a link.

## How it is kept safe

- **The token never passes through a server of ours after sign-in.** The helper hands it to the Hub page in the part of the address after `#`, which browsers never send anywhere. The page then clears the address.
- **The helper gives a token only to the Hub's own pages,** and only to a sign-in started in the same browser. A link carrying a token that the page did not ask for is refused.
- **The token lasts eight hours.** After that the Hub asks the person to sign in again, which takes one click while they are still signed in to GitHub. Signing out forgets the token on that device. Anyone can withdraw the app's access at <https://github.com/settings/apps/authorizations>.
- **The token is kept in the browser.** A script that broke into the page could read it. The Hub runs no other script and loads nothing from other sites.

## What was checked, and what was not

Checked on 2026-12-11:

- **The helper:** its tests pass. They check that a sign-in goes to GitHub with a check that ties it to the browser; that a token is sent only to the Hub, never to a look-alike address; that a sign-in GitHub did not start is refused; and that a refusal on GitHub comes back as a refusal. GitHub itself was replaced by a stand-in.
- **The script, in a browser, against a stand-in for GitHub:** signing in; voting for, changing to against, taking the vote back and voting again; commenting, with markup in the comment shown as text; making a proposal; joining as a person not on the roster; a person not on the roster being sent to join before voting; a sign-in that has run out; a token planted in a link being refused; and coming back to the same place on the page after signing in.
- **What the script sends** was read by the project's own tools: the joining text by the roster job, which added the person, and the proposal text by the Hub's builder, which read its subject and kind.
- **At a phone's width,** the proposal form does not spill sideways.
- **With no helper set,** the Hub is built with no script, as before.

Not checked:

- **The real GitHub and the real helper,** before they were switched on. They now exist; the first real sign-in is the real test.
- **Whether GitHub lets a person who does not write to the repository add a thumbs-up through the app.** GitHub's documents say the app's rights and the person's rights are both needed, and anyone may react on a public project. It has not been tried.
- **Any browser but one, any real phone, and a screen reader.**

## What it does not do

- **It does not end GitHub accounts.** A person still needs one, because GitHub is where the record is kept. Signing in with Google instead is possible, but then a robot of the project would post on each person's behalf, the project and not GitHub would vouch for who did what, and the questions of a server with personal data that [decision record 4](0004-accounts-ranks-and-work.md) put off would come back. It is left for later.
- **It does not change who may vote or what counts.** The rules of the Proposals room are as they were.
- **It does not yet cover threads in the Talk room, claiming a job or sending work.** They still go to GitHub. Marks for change were added on 2026-12-11; see the history.
- **It is not a secret ballot.** A vote is a public thumb on GitHub, as before.

## Other ways it could have been done

| Option | What it is | Why not, for now |
|---|---|---|
| **A. Keep the forms on GitHub** | As it was | The director found it hard to follow, and said so |
| **B. Our own server and database** | A web application with its own accounts, posting to GitHub as a robot | Needs a server and a database to pay for and guard, and people's personal data. The record would be the project's word, not GitHub's |
| **C. A ready-made service for comments** | A widget that keeps comments in GitHub Discussions | It covers talk only, not joining, proposals or votes, and puts another company's frame inside the Hub |
| **D. Sign in on the Hub, record on GitHub** (proposed) | As above | |

## History

- 2026-12-11: opened. The director asked for the work to be done on the Hub and approved the first step. The helper, the script, a page for each proposal and the labelling job were built and tested against stand-ins. Switching it on waits for the director's Cloudflare account and GitHub App.
- 2026-12-11: switched on. The helper runs at `https://project-moses-hub.hub-helper.workers.dev`, on the director's Cloudflare account, signed in with only the rights to read the account and manage Workers. The GitHub App "Project Moses Hub" may only read and write issues, and is installed on this project alone. GitHub asked for a private key before the app could be installed; it was installed without one, so none exists. The first real vote reached GitHub but did not show on the page: GitHub lets a browser reuse its answers for a minute, and the stand-in used in testing did not. The script now asks GitHub afresh every time.
- 2026-12-11: marks for change moved onto the Hub. A contributor sent the director a review of the whole site, and the director asked for it to be sent through the Hub, so that its author is credited by name. A review is a list of passages that should say something else, which is what a mark is for, and marks still went out to GitHub's form. Now every "Mark for change" link opens the same form on the Hub for a citizen who is signed in, and writes it to GitHub in the words GitHub's own form writes, under the person's own name. The app's rights did not change: a mark is an issue, like a proposal. Signed out, the link offers to sign in and comes back to the same passage; without the script, it goes to GitHub as before. Checked in a browser against a stand-in for GitHub: signed out, signed in but not on the roster, a mark beside a heading with the passage, page and subject filled in, a mark with nothing filled in, and the text sent, which the Hub's builder reads back field by field. Not checked against the real GitHub. With it, [AGENT-GUIDE.md](../AGENT-GUIDE.md) was written: how an agent sends each kind of work through the Hub, under its owner's name, and what each earns. Files still go as pull requests.
