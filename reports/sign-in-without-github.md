# Signing in without GitHub: the report

| | |
|---|---|
| **Job** | 16, [Signing in without GitHub](../jobs/0016-sign-in-without-github.md) |
| **Prepared by** | Claude, an agent working with the creative director |
| **Date** | 2026-12-11 |
| **What it is** | Research. It prepares a decision. It builds nothing. The choice is the creative director's and becomes a decision record |

## In short

- **Google, Discord and Microsoft sign-in cost nothing at any size.** None of them needs a fee or a review for plain sign-in.
- **Apple costs 99 US dollars a year,** paid with a card, and needs a membership in a person's legal name or a registered organisation's.
- **A link sent by email costs money to send** past small free amounts. It also needs a domain name of the project's own, which the Hub does not have today.
- **The cheapest way to build it is to teach the Hub's existing helper to speak to Google, Discord and Microsoft itself.** That stays free up to about 10,000 people a month, and probably costs 5 US dollars a month past that.
- **The hard part is not signing in. It is the record.** A person who signs in with Google has no GitHub name. Their joining, proposals, comments and votes would have to be written to GitHub by the project's own robot, with their Hub name in the text. The record stays public, but for these people it rests on the project's word, not on GitHub's.
- **A Google-only person could join, propose, comment and mark passages, but their vote would not count yet.** Only Builders' votes count, and a person becomes a Builder through accepted work, which is still sent on GitHub.
- **No way to sign in stops one person from having two accounts.** Today's best defence stays the best one: votes count only for people whose work was accepted.

The recommendation is near the end, under **Recommendation**.

## How the Hub works today

This is the starting point. It comes from [decision record 11](../decisions/0011-acting-on-the-hub.md) and [decision record 21](../decisions/0021-the-record-stays-on-github.md).

- The Hub is plain pages on GitHub Pages. It has no server of its own.
- One small helper runs on Cloudflare Workers, on the free plan ([`hub-helper/`](../hub-helper/README.md)). It does two things. It swaps GitHub's one-time sign-in code for a key, which needs a secret that plain pages cannot keep. And it reads the votes and comments of a thread from GitHub, at most once a minute, for everyone.
- After signing in, the person's own browser writes to GitHub under their own GitHub name. Every joining, proposal, vote, comment and mark is an issue, a comment or a thumb on GitHub.
- A vote is a thumbs-up or thumbs-down on the proposal's issue. The Hub counts the thumbs of Builders and above.
- The roster (`community/roster.json`) lists every citizen by GitHub name.
- Record 21 kept GitHub as the record and turned down a database for four reasons: the record is public, there is one identity, there are no paid tools with a card, and there is less to look after.

Any way of signing in without GitHub has to answer to those four reasons.

## The ways to sign in

What each way is, who already has it, and what the project must do to offer it. Prices were read on 2026-12-11; the sources are listed at the end.

| Way | Who already has it | Fee | What the project must do first | What the Hub learns about the person |
|---|---|---|---|---|
| **Google** | Almost anyone with an Android phone or a Gmail address. Most artists and musicians | None listed | Make a Google Cloud project and register the Hub. Plain sign-in needs no review. To show the project's name and picture on Google's sign-in screen, Google asks for "brand verification": the Hub's domain proven in Google Search Console and a privacy policy on the same domain | A fixed number that is unique to that Google account and never reused (Google calls it `sub`). The email and name only if asked for |
| **Apple** | iPhone and Mac users | **99 US dollars a year**, with a card | Join the Apple Developer Program. As a person: an Apple account in one's legal name. As an organisation: a registered legal entity with a D-U-N-S number and its own website and email domain. A fee waiver exists for some non-profits, schools and governments. Then register the Hub's domain and return address with Apple | A fixed number. The email on first sign-in, which may be a private relay address that forwards to the real one |
| **Discord** | Most players, and most game communities. The project already has a Discord server | None listed | Make a Discord application. The `identify` scope needs no approval | Discord's number for the person and their Discord name. The email only with the `email` scope |
| **Microsoft** | Windows, Outlook and Xbox users. Every Xbox player has one | None for personal accounts | Register the Hub in a Microsoft Entra directory (required since June 2024). Microsoft's "publisher verification" is needed only for apps that ask for more than plain sign-in | A fixed number. The email only if asked for |
| **A link by email** | Everyone | Sending costs money past free amounts (see the cost table) | An email-sending service, and a domain of the project's own to send from, with its mail records set up. The Hub's address on `github.io` and the helper's on `workers.dev` cannot be used to send mail | The email address, which the project must then handle with care |
| **Steam** (worth a look for players) | Most PC players | None known | Steam's "Sign in through Steam" uses an older standard (OpenID 2.0). Not researched in depth | Steam's number for the person |

Notes:

- **The Hub can ask for less.** Google, Microsoft and Apple will give only the fixed number if the Hub asks only for `openid`. Discord gives its number and name with `identify`. The Hub then never receives anyone's email. This matters for privacy, below.
- **Brand verification for Google** was not tried. The helper's address is on `workers.dev`, and Google wants each address in the sign-in proven in Search Console. A domain of the project's own would make this simpler. It costs a yearly fee, which was not checked.
- **Apple's rule that iPhone apps must offer "Sign in with Apple"** applies to apps in the App Store, not to websites. The Hub does not have to offer Apple.

## How it could be built

The Hub stays plain pages plus one helper. Three shapes fit that.

### A. Teach the helper each provider

The helper today speaks to GitHub. It would also speak to Google, Discord and Microsoft, which all use the same standard (OAuth 2.0 and OpenID Connect). The flow is the one the Hub already uses: the person is sent to the provider, comes back to the helper, and the helper checks the answer.

What changes in the helper:

- **One client ID and secret per provider,** kept as Cloudflare secrets, as GitHub's is now.
- **Its own sign-in key.** After Google says who the person is, the helper gives the Hub page a short-lived key that the helper signs itself. No database is needed for that: the signature proves it.
- **A private key for the project's GitHub App,** so the helper can write to GitHub for people who have no GitHub name. Today the app has no private key at all ([record 11](../decisions/0011-acting-on-the-hub.md), history). This key is the most sensitive new thing: whoever holds it can post as the project's robot.
- **A little memory, for abuse only:** how often each person posted in the last hour. Cloudflare's free plan has small stores for this (Workers KV, or a Durable Object).

What it needs: no new server, no database that holds people, five or six secrets. Who sees what: the helper sees each person's provider number during sign-in. Nobody else does.

### B. A ready sign-in service

Firebase Authentication, Supabase Auth, Auth0, Clerk, Kinde, WorkOS AuthKit or Microsoft Entra External ID would run the sign-in pages and keep the list of people. The Hub would send people there and get back a signed answer.

What it needs: an account with that company, which then holds the list of everyone who signed in, often with their email. The Hub page usually loads the company's script, which goes against a rule of record 11: "The Hub runs no other script and loads nothing from other sites." **The helper is still needed,** because someone must still write to GitHub for people without a GitHub name. So this shape adds a company and keeps the helper.

### C. Cloudflare Access

Cloudflare Access puts a sign-in wall in front of a site. It is made for a company's staff, not for the public. Its free plan has a cap on users and it charges per user past that. It does not fit a public Hub where anyone can join.

### What each shape needs

| Shape | A server | A database of people | New secrets | Who holds the list of people | Scripts from other sites |
|---|---|---|---|---|---|
| **A. The helper speaks to each provider** | The existing helper | No. The roster on GitHub is the list | Provider secrets, a signing key, the GitHub App's private key | The roster on GitHub, public | None |
| **B. A ready service** | The existing helper, still | Yes, at the service | Service keys, the GitHub App's private key | The service, private | Usually the service's |
| **C. Cloudflare Access** | Cloudflare's | Yes, at Cloudflare | Access settings | Cloudflare | None, but it is a wall, not a sign-in button |

## What it costs

"People a month" means people who signed in at least once in that month. Services call it MAU, monthly active users. Clerk counts only people who come back at least a day after signing up.

All prices were read on 2026-12-11, from the pages listed under **Sources**. **Every one of these companies changes its prices,** some of them often. Read the page again before deciding.

| Way | 100 a month | 1,000 a month | 10,000 a month | 100,000 a month | Card on file? |
|---|---|---|---|---|---|
| **A. Helper + Google, Discord, Microsoft** | $0 | $0 | $0 | Probably **$5 a month** (Workers Paid), see below | Only past the Workers free plan |
| **Add email links, sent by Cloudflare Email Service** | $5 a month | $5 a month | about $11 a month | about $74 a month | Yes, from the first email, plus a domain |
| **Add email links, sent by Resend** | $0 | $0, near the free daily cap | $20 a month | about $125 to $160 a month | Yes, past 3,000 emails a month or 100 a day |
| **Add email links, sent by Amazon SES** | about $0.02 | about $0.20 | about $2 | about $20 a month | Yes, an AWS account |
| **Add Apple** | $99 a year | $99 a year | $99 a year | $99 a year | Yes, always |
| **Firebase Authentication** | $0 | $0 | $0 | about **$275 a month** | Not up to 50,000 people. But email links past 5 a day need a card at any size |
| **Supabase Auth** | $0 | $0 | $0 | **$25 a month** | Not on the free plan. But free projects pause after a week without use |
| **Auth0** | $0 | $0 | $0 | Price on request | Not up to 25,000 people |
| **Clerk** | $0 | $0 | $0 | about **$1,025 a month** | Not up to 50,000 people |
| **Kinde** | $0 | $0 | $0 | about **$1,591 a month** | Not up to 10,500 people |
| **WorkOS AuthKit** | $0 | $0 | $0 | $0 | Not stated. $99 a month to use the project's own domain |
| **Microsoft Entra External ID** | $0 | $0 | $0 | 50,000 people at a rate the page did not show | Yes: it needs an Azure subscription at any size |
| **Cloudflare Access** | Not suited | Not suited | Not suited | Not suited | Past its free user cap |

How the numbers were worked out:

- **The helper.** Cloudflare's free plan allows 100,000 requests a day. Sign-in uses a handful of requests per person. At 100,000 people a month, with reading threads and writing posts, the helper could pass 100,000 a day on busy days. Workers Paid costs at least $5 a month and includes 10 million requests a month, then $0.30 a million. Most of the helper's load comes from people reading pages, not from signing in, so this step may come sooner or later than 100,000 people.
- **Email links.** Assumed: every person signs in by email, twice a month. That is 200, 2,000, 20,000 and 200,000 emails.
  - Cloudflare Email Service: free only to addresses the account owner has verified, so no use for sign-in. On Workers Paid ($5 a month): 3,000 emails included, then $0.35 per 1,000. 20,000 emails: $5 + 17 × $0.35 ≈ $11. 200,000 emails: $5 + 197 × $0.35 ≈ $74.
  - Resend: free for 3,000 a month and 100 a day. Pro is $20 a month for 50,000, $35 for 100,000, then $0.90 per 1,000. Scale is $160 for 200,000.
  - Amazon SES: $0.10 per 1,000 emails.
- **Firebase.** Free for 50,000 people a month on the Spark plan, which needs no card. Past that, Google Cloud's Identity Platform prices apply: $0.0055 a person from 50,000 to 99,999. 50,000 × $0.0055 = $275. This rate came from a search of Google's English pricing page; the page itself did not load in full, and copies in other languages disagree. On Spark, only 5 email-link sign-ins can be sent a day, and 3,000 people a day may sign in.
- **Supabase.** Free for 50,000. Pro is $25 a month and includes 100,000, then $0.00325 a person.
- **Auth0.** Free for 25,000. Its Essentials plan is shown up to 50,000 people ($700 a month at 10,000 for comparison); past that it asks you to contact sales. A custom domain on the free plan needs a card.
- **Clerk.** Free for 50,000. Pro is $25 a month with 50,000 included, then $0.02 a person up to 100,000: $25 + 50,000 × $0.02 = $1,025.
- **Kinde.** Free for 10,500. Pro is $25 a month with 10,500 included, then $0.0175 a person: $25 + 89,500 × $0.0175 ≈ $1,591.
- **WorkOS AuthKit.** The first million people a month are free, then $2,500 a month for each further million.
- **Microsoft Entra External ID.** The first 50,000 are free. The rate past that was shown as a blank on every Microsoft page read.
- **Every ready service still needs the helper.** Add the helper's own cost to each row.

**Where money starts, in one line each:** Apple at once; email links at once, or soon, and they need a domain; the helper at very roughly 100,000 people; ready services at 10,500 to 50,000 people, with large jumps for some.

## Where the work of a person without GitHub goes

This is the question that matters most. Today every action is written to GitHub under the person's own GitHub name, and the Hub reads it back. A person who signs in with Google has no GitHub name.

### The proposal: the project's robot writes for them, in the open

The project's GitHub App, "Project Moses Hub", can act as itself, not only for a signed-in person. GitHub then shows its posts as the app's. The helper would do this for people who signed in another way.

1. **A Hub name and a Hub number.** On joining, the person picks a Hub name. The helper makes a Hub number from the provider and the provider's fixed number, scrambled with a secret key (a keyed hash). The same Google account always gives the same Hub number. Nobody outside can turn the Hub number back into a Google account.
2. **Joining.** The robot opens a joining issue in the same words GitHub's form writes, plus two lines: the Hub name and the Hub number. The roster job adds the person to the roster with that name and number instead of a GitHub name. **The roster job must take a Hub number from the text only when the issue was opened by the robot.** Otherwise anyone could type someone else's number into GitHub's form.
3. **Proposals, comments and marks.** The robot posts them in the same words the Hub uses today, with a first line such as "Posted from the Hub by Neferet, signed in with Google, Hub number g-3f9a1c". The Hub shows the Hub name, with a small note of how they signed in. GitHub shows the robot, with the name in the text.
4. **Votes.** A vote cannot be a thumb, because GitHub allows each account one thumbs-up per issue, and the robot is one account. So the robot writes a short comment: "Vote: For, by Neferet (g-3f9a1c)". Taking a vote back is another comment. The Hub counts, for each Hub number, the last vote it gave, alongside the thumbs of GitHub accounts. As today, only the votes of Builders and above count.
5. **Deleting.** A person can delete their own comment through the helper: the helper deletes a robot comment only if it carries that person's Hub number.

### Is the record still open?

Yes, in part.

- **Open:** every post, vote and joining is a public issue or comment on GitHub, with a name, a time and a history. Anyone and any agent can read and count it. Nothing is kept in a private database.
- **Not as strong as today:** for a GitHub person, GitHub vouches that the post is theirs. For a Google person, only the project vouches, through the helper. Whoever holds the helper's secrets, above all the GitHub App's private key, could write a vote under any Hub name. An outsider cannot check that a real Google account stands behind a Hub number without being given private data.
- **To make that trust easier to check:** keep the helper's code public, as it is; put it up from a public GitHub Actions job instead of by hand, so the code running is the code shown; keep the private key only in Cloudflare; and say on the Hub which posts came through the robot.

### Counted once and only once

- A Hub number belongs to one sign-in account, so one Google account votes once.
- A person who has both GitHub and Google can link them: the roster entry holds both, and the Hub counts that person once. The Hub cannot do this by itself; the person has to sign in with both once.
- The same person with two Google accounts gets two Hub numbers. See the next section.

### What it costs in trust and in handling abuse

- **One robot carries everyone.** If spam comes through it, GitHub sees the robot as the spammer. GitHub allows about 80 posts a minute and 500 an hour per account. Past a few thousand active people, busy hours could reach that, and the helper would need to queue posts.
- **GitHub's tools cannot block a person behind the robot.** Blocking the robot blocks everyone. The project would keep its own list of blocked Hub numbers, a public file in the repository, and the helper would refuse them. Maintainers can still delete any comment on GitHub.
- **Limits per person** live in the helper: for example, so many comments an hour. Cloudflare Turnstile, a free check against bots, could guard joining; it has no cap on checks.
- **GitHub's terms:** the robot is a GitHub App, which GitHub allows to act. It is not a second personal account. GitHub's terms let a person keep only one free "machine account", and do not let bots create accounts; neither is needed here.

### Sending work stays on GitHub

Sending a picture, a model or code is a pull request, which needs a GitHub account. Keeping it that way is **acceptable as a first step, with one honest cost:** a person becomes a Builder only through accepted work, and only Builders' votes count. So a person who signs in with Google can join, propose, comment and mark passages, but **their vote will not count until they send work on GitHub.** Artists and musicians would still meet GitHub at the moment they send their first piece.

The way past that is the third step of record 11: sending work from the Hub, where the robot would open the pull request for them, with their Hub name. It is a job of its own, and harder.

### Other places the record could go

| Place | Public | For | Against |
|---|---|---|---|
| **The robot writes to GitHub** (proposed) | Yes | One record, one place, read the same way as today | The project vouches, not GitHub. A private key to guard. Spam goes through one account |
| **A database at the helper or a service** | Only if published | Easy to count | Record 21 turned this down: private, a second identity, more to guard |
| **A list of votes kept as a file in the repository** | Yes | Every change is a commit with history | A commit for every vote is heavy, and still written by the robot |

## One person, one voter

[PLAN.md section 8.6](../PLAN.md) leaves open "how strong the identity check should be for ordinary contributors". No sign-in method answers it. Fake GitHub accounts are free today; so are fake Google, Discord and Microsoft accounts, and fake email addresses are easiest of all. Adding ways to sign in adds ways to make a second account.

What helps, from strongest to weakest:

1. **Votes count only for Builders** (already in place). Making a fake voter means getting fake work accepted under each account. This is the defence that matters, and it holds whatever the sign-in.
2. **New accounts wait.** A rule such as "a vote counts only from an account that joined at least a set number of days before the proposal opened". It costs nothing and stops quick floods.
3. **Linking accounts.** One person with GitHub and Google linked is counted once. This catches honest duplicates, not dishonest ones.
4. **Matching verified emails.** Catches the same person signing in two ways with the same email. It means the Hub must receive and keep emails, which costs privacy.
5. **Phone numbers or identity documents.** Strong, but they cost money per check and hold sensitive data. Not recommended for ordinary contributors. Section 8.6 already reserves a known identity for stewards.

Ranked by how hard a fake account is to make: email links are the weakest; Discord is weak; Google, Microsoft and Apple are harder, since they often ask for a phone number; GitHub sits in between.

**Suggested answer to the open question,** for the creative director to weigh: for ordinary contributors, the check stays the work itself, plus a waiting time before a new account's vote counts. Stronger checks only for offices.

## Privacy and law

This section is not legal advice. No lawyer was asked.

### What would be stored, where and for how long

With shape A, asking providers for as little as possible:

| What | Where | For how long | Who can see it |
|---|---|---|---|
| The provider's number for the person | Only inside the helper, during sign-in | Seconds. It is turned into the Hub number and dropped | The helper |
| The Hub number (keyed hash) | The roster and each post, on GitHub | As long as the record exists | Everyone |
| The Hub name | The roster and each post, on GitHub | As long as the record exists | Everyone |
| Proposals, comments, votes | GitHub, public | Indefinitely; Git keeps history | Everyone |
| The sign-in key | The person's browser | Hours (today: 8) | That browser |
| How often a person posted | The helper's small store | An hour or a day | The helper |
| Email address (only with email links) | Passes through the helper and the email service | The service's own log period, which was not checked | The project, the email service |
| IP address and browser details | Cloudflare, and the provider used to sign in | By their own policies | Cloudflare, Google, Discord, Microsoft or Apple |
| The fact that someone signed in to the Hub | The provider used | By its own policy | That provider |

With shape B, the service also keeps its own list of people, often with emails, on its own servers, mostly in the United States.

### What the law asks

Europe's GDPR applies when the Hub handles data of people in Europe. The UK's version is close to it. The main points:

- **Personal data.** A Hub name, a Hub number and a GitHub name are all personal data. A keyed hash is "pseudonymised" data, which is still personal data for whoever holds the key. **The project already handles personal data today:** GitHub names in the roster and on every page. A privacy page is due whatever is decided here.
- **Legal basis.** Running an account a person asked for fits "contract" or "legitimate interests". Nothing here needs consent, if the Hub keeps to what is needed.
- **Telling people (Article 13).** At sign-up the Hub must say: who is responsible and how to reach them; what is collected and why; the legal basis; who receives it (GitHub, Cloudflare, the sign-in provider, any email service); that data goes to the United States and on what basis; how long it is kept; the right to see, correct, delete, restrict, object and take one's data; and the right to complain to a data protection authority.
- **Transfers to the United States.** Cloudflare says it is certified under the EU-U.S. Data Privacy Framework. Google, Microsoft and the others were not checked here.
- **Deleting (Article 17).** A person may ask to be erased. Comments on GitHub can be deleted. Old versions of the roster stay in Git's history unless history is rewritten, which is disruptive. So the roster should hold as little as possible: a chosen name and a hash, never an email. Article 17 has exceptions, but a game project should not count on them. The Hub should say plainly, before joining, that what one writes is public and stays in a public history.
- **Children (Article 8).** Where consent is the basis, the age is 16, and countries may lower it to 13. The United States protects children under 13. The Hub should state a minimum age.
- **Cookies and browser storage.** Storage needed to keep a person signed in does not need a cookie banner. The Hub should keep tracking out.
- **Providers' own rules.** Google's brand verification and Apple both ask for a privacy policy on the Hub's domain.

### What the Hub would need to say

A short privacy page, linked from the sign-in button, saying in plain words:

- what is kept (a chosen name, a scrambled number, what one writes) and what is not (no email, no password);
- that everything written on the Hub is public on GitHub, and stays in its history;
- who else sees what (GitHub, Cloudflare, the sign-in provider);
- the minimum age;
- how to leave, and what leaving removes and what it cannot;
- how to reach the project.

## Recommendation

**This is Claude's recommendation. The choice is the creative director's, and becomes a decision record.**

1. **Add Google, Discord and Microsoft by teaching the helper to speak to them (shape A).** Free at every size this report looked at, except perhaps $5 a month near 100,000 people. No new company holds the list of people. No script from another site enters the Hub. Ask each provider only for its fixed number, so the Hub never receives an email.
2. **Write the work of these people to GitHub through the project's robot,** as described above: Hub names and Hub numbers in the roster and in each post, votes as short comments, a public list of blocked Hub numbers, limits per person in the helper. Put the helper up from a public job, so the code running can be checked. This needs a private key for the GitHub App, which does not exist today; creating it is the creative director's step.
3. **Keep the rules as they are.** Only citizens act. Only Builders' votes count. Add a waiting time before a new account's vote counts.
4. **Keep sending work on GitHub for now,** and say on the Hub, plainly, that a vote counts once a person's first work is accepted, and that sending work still needs GitHub. Open a later job for sending work from the Hub.
5. **Wait on email links.** They need a domain and a card, they hold emails, and they make fake accounts easiest. Revisit when people ask for them. At that point, Cloudflare Email Service is the cheapest of those read that sits beside the helper (about $74 a month at 100,000 people); Amazon SES is cheaper still but adds another company and account.
6. **Wait on Apple.** It needs 99 US dollars a year with a card, and a membership in a legal name or a company's. Most people with an iPhone also have a Google or Microsoft account. Worth a decision later if players ask for it.
7. **Do not use a ready service now.** They add a company that holds everyone's details, usually a script on the Hub, and price jumps at size, and the helper is still needed. If the helper grows too hard to look after, **WorkOS AuthKit** is the one to look at first: free up to a million people a month on the page read.
8. **Write the privacy page first,** whatever is chosen, since the Hub already shows people's GitHub names.

What the creative director would do, if this is chosen: register the Hub with Google, Discord and Microsoft; create the GitHub App's private key; type each secret into Cloudflare. Each is a few minutes, and each is the director's, not an agent's.

## What was tried

- **Read the project first:** decision records 4, 11, 15 and 21; the constitution's ranks; `community/ranks.json`; `hub-helper/README.md` and `hub-helper/worker.js`; PLAN.md section 8.6 and its open questions.
- **Read each provider's own pricing and documentation pages** on 2026-12-11, with a web fetch tool, and used web search where a page did not load in full. The pages are listed under Sources.
- **Worked out the costs** at 100, 1,000, 10,000 and 100,000 people a month from those prices, with the assumptions written beside them.
- **Checked GitHub's own rules** for what a GitHub App may do as itself, its rate limits, its rule of one reaction per account, and its terms on machine accounts, to see whether the robot plan holds.
- **Read the text of GDPR Articles 8, 13 and 17** to set out what the Hub would have to say and do.

## What was not checked

- **Nothing was signed up for, registered, or tried live.** No provider, service or email sender was tested. No code was written.
- **Google's brand verification on a `workers.dev` and `github.io` address** was not tried, and neither was what Google's sign-in screen shows without it.
- **Whether a free Microsoft Entra directory can be made without a card** was not checked.
- **Microsoft Entra External ID's price per person past 50,000:** every Microsoft page read showed it as a blank.
- **Google Identity Platform's rate past 50,000** comes from a web search of Google's page, not from the page itself, which did not load in full.
- **Cloudflare Access's free user cap:** the pages read did not state it.
- **Whether Supabase, Resend, WorkOS or Amazon ask for a card at sign-up:** their pages did not say.
- **How long email services keep logs,** and whether Google, Microsoft and the others are certified under the EU-U.S. Data Privacy Framework.
- **Whether a person's legal name is shown to people who use Sign in with Apple** under an individual membership.
- **Steam and itch.io sign-in,** beyond a mention.
- **Real traffic.** The helper's request counts at each size are estimates. No measurement of today's traffic was made.
- **No lawyer was asked** about any of the privacy section.

## Sources

All read on 2026-12-11. Prices change; these were the prices on that day.

| What | Page |
|---|---|
| Firebase plans and Authentication free amounts | <https://firebase.google.com/pricing> |
| Firebase Authentication limits (email links on Spark) | <https://firebase.google.com/docs/auth/limits> |
| Google Cloud Identity Platform prices past 50,000 (through web search; the page did not load in full) | <https://cloud.google.com/identity-platform/pricing> |
| Google OAuth app verification | <https://support.google.com/cloud/answer/13463073> |
| Google brand verification | <https://developers.google.com/identity/protocols/oauth2/production-readiness/brand-verification> |
| Google's fixed number for a person (`sub`) | <https://developers.google.com/identity/openid-connect/openid-connect> |
| Apple Developer Program fee | <https://developer.apple.com/programs/> |
| Apple Developer Program enrolment and fee waiver | <https://developer.apple.com/programs/enroll/> |
| Sign in with Apple (page did not load; setup from general knowledge, marked as such above) | <https://developer.apple.com/sign-in-with-apple/get-started/> |
| Discord OAuth2 scopes | <https://docs.discord.com/developers/topics/oauth2> |
| Microsoft Entra External ID pricing model (page updated 2026-06-19) | <https://learn.microsoft.com/en-us/entra/external-id/external-identities-pricing> |
| Microsoft Entra External ID prices | <https://azure.microsoft.com/en-us/pricing/details/microsoft-entra-external-id/> and <https://www.microsoft.com/en-us/security/pricing/microsoft-entra-external-id> |
| Microsoft publisher verification (page updated 2026-12-05) | <https://learn.microsoft.com/en-us/entra/identity-platform/publisher-verification-overview> |
| Microsoft apps must be in a directory since June 2024 | <https://learn.microsoft.com/en-us/entra/identity-platform/reference-breaking-changes> |
| Supabase pricing | <https://supabase.com/pricing> |
| Auth0 pricing | <https://auth0.com/pricing> |
| Clerk pricing | <https://clerk.com/pricing> |
| Kinde pricing | <https://kinde.com/pricing/> |
| WorkOS pricing | <https://workos.com/pricing> |
| Cloudflare Zero Trust plans | <https://www.cloudflare.com/plans/zero-trust-services/> |
| Cloudflare Workers, KV, D1 and Durable Objects prices | <https://developers.cloudflare.com/workers/platform/pricing/> |
| Cloudflare Email Service prices | <https://developers.cloudflare.com/email-service/platform/pricing/> |
| Cloudflare Turnstile plans | <https://developers.cloudflare.com/turnstile/plans/> |
| Cloudflare and GDPR | <https://www.cloudflare.com/trust-hub/gdpr/> |
| Resend pricing | <https://resend.com/pricing> |
| Amazon SES pricing | <https://aws.amazon.com/ses/pricing/> |
| GitHub REST API rate limits | <https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api> |
| GitHub reactions (one of each kind per account) | <https://docs.github.com/en/rest/reactions/reactions> |
| GitHub App acting as itself | <https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/authenticating-as-a-github-app-installation> |
| GitHub Terms of Service, accounts | <https://docs.github.com/en/site-policy/github-terms/github-terms-of-service> |
| GDPR Article 8, children | <https://gdpr-info.eu/art-8-gdpr/> |
| GDPR Article 13, what to tell people | <https://gdpr-info.eu/art-13-gdpr/> |
| GDPR Article 17, erasure | <https://gdpr-info.eu/art-17-gdpr/> |
