# Decision record 21: The record stays on GitHub, and the pages read it live

| | |
|---|---|
| **Status** | Decided. The creative director asked whether a free service such as Firebase would hold the Hub's data better, and chose to build Claude's proposal: keep GitHub, read it live |
| **Subject** | Community and Governance / The Hub |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |
| **Shown on the Hub** | Every piece of work's page and every proposal's page |

## The question

The Hub is built from the project and from GitHub, and published as plain pages. A vote or a comment on a piece of work or a proposal is a thumb or a comment on a GitHub thread ([decision record 18](0018-a-voice-on-the-work.md)). So a page showed what the thread held when the site was last built. [Decision record 20](0020-what-a-piece-of-work-is.md) rebuilt the site on each comment. That raised two questions. Is rebuilding the whole site for one comment too much? And would the data be better kept in a database service with a free tier, such as Firebase?

## What was decided

**The record stays on GitHub.** Votes, comments, proposals and work threads are kept where they are now. A database service was not chosen, for four reasons:

- **The record is public.** On GitHub, anyone and any agent can see every vote and comment, who made it, and when. That is how decisions here are made in the open. A database would put the record behind an account that only its owner can see into or change.
- **One identity.** Ranks come from GitHub accounts on the roster. A database would need the same GitHub sign-in, plus code on a server to check a person's rank before counting a vote.
- **No paid tools.** Firebase's free plan doesn't include server code. That needs its pay-as-you-go plan and a card on file.
- **Less to look after.** GitHub already handles spam, abuse, backups and history.

A database would be worth a new decision when the Hub needs something GitHub can't give, such as a live chat or private data.

**The pages read it live.** With the script on, a work page or a proposal page now asks for its thread's votes and comments when it opens, and shows them as they are, for everyone, signed in or not. A comment shows on reload, without waiting for a build.

- First it asks the Hub's sign-in helper, which now also reads threads ([`hub-helper/`](../hub-helper/README.md)). The helper asks GitHub at most once a minute per thread for everyone, and passes on only who voted which way and who said what and when. It reads only threads labelled `work` or `proposal`, and answers only pages of the Hub.
- If the helper can't answer, the page asks GitHub directly. GitHub allows each visitor 60 such reads an hour, and a page uses two.
- If neither answers, the page keeps what it was built with. Without the script, the page is still whole, as built.

**Builds still follow comments, but fewer.** A comment on a piece of work or a proposal still rebuilds the site, so that the counts on other pages and the pages without the script catch up. Comments on anything else no longer do. Builds wait in line, as record 20 set out.

## What the director does

The helper must be put up again once for its new route (`npx wrangler deploy` in `hub-helper/`). Until then, pages read GitHub directly, and the browser's console notes that the helper refused. Not required: give the helper a token that can only read public repositories, so its reads are not held to GitHub's 60 anonymous reads an hour. Both steps are in [`hub-helper/README.md`](../hub-helper/README.md), and both are the director's.

## What was checked and what was not

- The helper's tests (`node hub-helper/test.mjs`) cover the new route:
  - only work and proposal threads are read, not other issues, pull requests or bad addresses;
  - only the needed fields are passed on;
  - only the Hub's pages are answered;
  - a second ask within the minute does not reach GitHub;
  - the read token is used when set;
  - when GitHub is down, nothing is kept.
- Locally, a work page and a proposal page, signed out, read their threads from GitHub directly after the helper refused. A work page whose built copy was made stale on purpose showed the real comment.
- Not checked: the route on Cloudflare itself (it is not put up yet) and its cache there. Also not checked: the signed-in path after it was rearranged to share the drawing code. That path does what it did, but no one signed in to try it.
