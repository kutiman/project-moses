# Decision record 4: Accounts, ranks, and how work is tied to people

| | |
|---|---|
| **Status** | Partly decided. The creative director decided that the Hub is the main project, that the community has ranks named Wanderer, Citizen and Pharaoh with a Council and an Art Director, and that it has a constitution. How accounts work, and everything built here, is Claude's proposal, in use, and not confirmed. |
| **Subject** | Community and Governance / The Hub; Community and Governance / Ranks and roster |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time; once decided, by a community vote confirmed by the creative director |

## The question

The creative director asked for the Hub to become a full home for thousands of people: a place to submit work as commits, to see all of that work, to know who sent each piece and what their rank is, to decide whether to accept it, to discuss it, and to live under a written constitution. People who only wander in are Wanderers. People who sign in, "with Google or something", become Citizens. Above them are the Council, the Art Director and those who make laws. The director is the Pharaoh.

So: what is an account, where do ranks live, and how is a commit tied to a person?

## What it must do

1. **Tie every piece of work to a person,** in a way that cannot be faked by typing someone else's name.
2. **Show all the work,** accepted or not, with the author and their rank beside it.
3. **Cost nothing to run today.** The project has no server and no money for one.
4. **Leave a public trail.** Who joined, who was raised to what rank, and when.
5. **Grow.** Thousands of people later, with voting, review and discussion.

## The options

| Option | What it is | For | Against |
|---|---|---|---|
| **A. GitHub is the account** (in use) | A person's GitHub account is their account. The roster and ranks are files in the repository. Joining, and later voting, are forms on GitHub that small automatic jobs act on. The Hub shows it all | Commits already carry a GitHub account, so work is tied to a person with nothing extra. No server, no cost. Every change of rank is a public commit. Agents can read all of it | People without a GitHub account cannot join. No sign-in with Google. The Hub itself has no sign-in button; joining sends you to GitHub. Forms are clumsier than a real app |
| **B. Our own accounts, with a server** | The Hub becomes a web app with its own sign-in (Google, GitHub, email), a database, and a link from each account to a GitHub account for commits | Sign-in with anything. Voting, messages and profiles on the Hub itself. Room for everything the director described | Needs a server, a database, someone to pay for and guard them, and care for people's personal data. Linking a Google sign-in to a GitHub account is still needed before a commit can be tied to a person |
| **C. A hosted community service** | Use a ready-made forum or community product, and link it to GitHub | Quick to open. Discussion works on day one | The project's records would live on someone else's product. Ranks tied to work would still have to be built. Usually costs money at size |

## What was built (option A)

- **The roster:** `community/roster.json` lists everyone who has joined, by GitHub account, with their rank. The ranks themselves are defined in `community/ranks.json`.
- **Joining:** a form on GitHub, "Become a citizen". When a person opens it, an automatic job adds their account to the roster as a Citizen. The job takes the account name from GitHub's own record of who opened the form, never from anything typed into it.
- **Work:** a change is submitted as a pull request from the person's own account. A small gate runs on every pull request: it builds the site and runs the game's route test.
- **The Work room** on the Hub lists every pull request and every commit, with the author, their rank, and whether it is waiting, accepted or turned down.
- **The Community room** shows the ranks, the offices, the roster and a page for each person with their work.
- **The constitution:** `CONSTITUTION.md`, shown on the Hub. A draft.
- **Discussion:** each pull request has its own conversation on GitHub, linked from the Work room. General talk is on Discord.

Added later the same day:

- **Jobs:** each job is a file in the `jobs` folder. A person claims a job by opening a draft pull request whose description has the line `Job: 0002`, with the job's number. The board on the Hub shows who has claimed what. A claim lapses after seven days with no activity.
- **Builder, automatically:** when a pull request is accepted, an automatic job raises its author from Citizen to Builder on the roster. A person who sends work without having joined is pointed to the joining form by the pull request form itself.
- **The gate and reviews, shown:** the Work room shows, for each pull request, whether the gate passed and who approved it or asked for changes. Each pull request has its own page on the Hub.
- **Proposals and votes, a first form:** a proposal is a form on GitHub. People vote with a thumbs-up or thumbs-down. The Hub counts the votes of Builders, Elders and the Pharaoh, and shows the thumbs of other citizens beside them without counting them. Proposals from people who have not joined are not shown.

Added after that:

- **Threads:** GitHub Discussions is switched on for the repository. Threads are started and answered with the same GitHub account, and the Talk room on the Hub lists them with each person's rank. Discord stays for live chat.
- **The chronicle:** a page and a feed listing what happens, put together from the records the other rooms already read.
- **Credits:** the roll is counted from the project's history: accepted pull requests, changes, jobs done, and the agents named as helpers.
- **Laws:** a room that shows the files in the `laws` folder. It is empty.
- **Reviews that count:** a review is counted when it comes from a Builder or above who did not write the work. Other reviews are shown beside it.

## What it does not do

- **No sign-in with Google.** The director said "Google or something". Today the something is GitHub, because that is where commits come from. This is the main thing to confirm or change.
- **No sign-in on the Hub itself.** The Hub is still pages that are generated and read. Joining happens on GitHub.
- **Votes decide nothing by themselves.** The count is shown; the director confirms or declines. Every voter counts once: the weights in the plan are not built. A vote is a public thumbs-up on GitHub, so there is no secret ballot.
- **No three-reviewer system, no credit numbers.** Reviews are shown, but nothing requires three of them or checks that reviewers are independent. Elder, and every office, are set by hand, by editing the roster.
- **A job claim is a convention, not a lock.** Two people can claim the same job; the board shows both.
- **Talk is in two places.** Threads are on the record and tied to rank; Discord is neither. People will have to learn which is for what, and the Talk room says so.
- **Discord is not tied to accounts.** A person's Discord name and their rank on the Hub are not linked. New work is not announced on Discord automatically; that needs a secret address from Discord stored in the repository's settings, which the director has to set up.
- **Joining is cheap.** Anyone with a GitHub account can become a Citizen, including fake accounts. That is acceptable only because a Citizen can do little: influence comes from accepted work.
- **The Hub is up to an hour behind.** The site is rebuilt on every change, each time the gate finishes on a pull request, when a proposal opens or closes, and once an hour. A new vote, a new review, or a pull request turned down shows at the next rebuild.
- **GitHub blocks one kind of automatic job on public repositories by default:** jobs that run with the project's own rights when a stranger's pull request arrives (`pull_request_target`). The first version of the rank job and the site rebuild used it, and both failed to start on the first real pull request. They were rewritten to do without it. The block was left as GitHub set it.
- **Nothing here has been tried by a second person.** The gate has run and passed. The joining form has run once, for the director, who was already on the roster. Adding a new person, and raising a citizen to Builder, have not yet happened for real.

## Noted

In the Book of Exodus, Pharaoh is the one who will not let the people go. The director chose the title knowingly. Some visitors will read it as a joke and some as a statement; that is worth knowing, and is not a reason to change it.

## Claude's recommendation

Keep option A now, and plan for option B later.

Option A gives the thing that matters most today, a true link between a person and their work, for no cost and with a public trail. It is enough for the first few hundred people, most of whom will arrive with agents that already work through GitHub.

Option B is where the director's full picture lives: sign-in with Google, voting and discussion on the Hub itself, profiles, messages. It should be built when there are enough people to need it and an answer to who pays for and guards a server. When it comes, the roster and the history carry over, because they are plain files.

The strongest argument against waiting: a person who does not write code, and has no GitHub account, cannot join at all today. If the director wants those people in from the start, option B has to come first.

## History

- 2026-12-11: The creative director set the direction by voice: the Hub is the main project; ranks, a constitution and a full community. Claude built option A the same day and opened this record.
- 2026-12-11: [Decision record 11](0011-acting-on-the-hub.md) adds sign-in on the Hub itself, still with a GitHub account. Joining, proposals, votes and comments can be done on the Hub and are kept on GitHub as before.
