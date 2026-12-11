# Decision record 6: Subjects, the backbone of the Hub

| | |
|---|---|
| **Status** | Partly decided. The creative director decided that the Hub shows the list of subjects and that everything on it is filed under them, and named eight of the subjects. The other subjects, the parts, and how filing works are Claude's proposals |
| **Subject** | Production / Jobs and task breakdown; Community and Governance / The Hub |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time. The list itself changes only by a change to the subjects file |

## The question

Making a game is many kinds of work: code, art, sound, writing, testing, and a dozen more. A person who arrives wants to find the work in their own field. A person who decides wants to see everything that bears on one field in one place.

How is all of the project's work divided, and how does the Hub show that division?

## What the creative director decided

The director made a list of the subjects that making a game is divided into, and then said of it:

> i want the work on the site to show it, and to have all the data somehow correlate to that. think big, as all the tasks, decisions, etc, will be related to it

So, decided:

- **The Hub shows the list.**
- **Everything is related to it:** tasks, decisions, and the rest.
- **Eight subjects are the director's own:** Production, Code, Game Mechanics, Art, Sound, Content, Infrastructure and Marketing.
- **Level design stands as its own subject,** not under Art.

## What Claude proposed, and is not confirmed

- **Six more subjects:** Source and Research, Interface and Experience, Testing and Quality, Community and Governance, Legal, and Writing as the new name for Content.
- **New names for three of the director's:** Game Mechanics became Game Design, Content became Writing, Marketing became Marketing and Publishing. The old names are still understood.
- **The parts under each subject,** 91 in all.
- **How filing works,** below.
- **Who answers for a subject,** below.

On the Hub each subject carries a mark, Decided or Proposed, so nobody mistakes the one for the other.

## How it works

The list lives in one file, [`site-src/content/subjects.json`](../site-src/content/subjects.json). Everything else points at it.

**Everything is filed under at least one subject,** and where it helps, under one part, written as `Art / Concept art`. A thing that belongs to two subjects is filed under both.

| What | How it is filed |
|---|---|
| A job | A `subject` line in the job's header. A job with no subject cannot be posted |
| A decision record | A Subject row at the top of the record |
| An open question, a hard problem | A subject beside it, where it is written |
| A blog post, a law | A `subject` line in its header |
| A proposal, a discussion thread | The form asks for it |
| A piece of submitted work | The subject of the job it is for. Or a line its sender writes, `Subject: Sound / Music`. Failing both, the files it touches |
| A change in the history | The files it touches |

**The files rule** is a short list of folders and the subject each belongs to, in [`site-src/content/subject_paths.json`](../site-src/content/subject_paths.json). Papers that go along with work, such as the plan, the blog and the decision records, do not count when a change touched anything else.

**Mistakes stop the build.** If any of the project's own files names a subject or a part that is not on the list, the site is not built and the error says where. The forms on GitHub are checked the same way: they must offer exactly the subjects on the list.

**What the Hub shows:**

- A Subjects room: the map, with every subject, its parts, and what is open in each.
- A page for each subject, with every job, piece of work, open question, decision record, proposal, thread, law, hard problem, post and change filed under it, who answers for it, and who has worked in it.
- The subject beside every item in every other room.
- On each person's page, the subjects they have worked in.
- A data twin of all of it, so an agent can ask "what is open in Sound?" and read one file.

**Who answers for a subject.** Production is the creative director's. Art belongs to the office of the Art Director, and Source and Research to the Council; nobody holds either office yet. Any subject can be given a steward by writing "Steward of" and the subject's name beside a person on the roster. Until then the creative director decides.

## Other ways it could have been done

| Option | What it is | Why not, for now |
|---|---|---|
| **A. A label on everything, read when the site is built** (in use) | Each thing says where it belongs; the Hub gathers them | |
| **B. A board for each subject** | A separate task board per subject on GitHub | Fourteen boards to keep by hand. Decisions, questions and threads would still live elsewhere |
| **C. A folder for each subject** | The repository itself is arranged by subject | A game engine expects its own folder layout. One piece of work often touches several subjects |

## What it does not do

- **The story is a second way to divide the work, and is not joined to this one.** A job belongs to a subject and also to a chapter of the game. Today only the subject is filed.
- **Filing by files is a guess.** It is right for most changes and wrong for some. A sender's own line, or a job's subject, always comes first.
- **Nobody answers for twelve of the fourteen subjects.** There are no stewards.
- **Discord is not filed.** Only threads kept on the record are.
- **Renaming a subject breaks every label that names it,** and the build says so until they are fixed. That is on purpose, but it makes renaming a real piece of work.
- **The thread forms have never been used.** No thread exists yet.

## Where this can go

These are Claude's suggestions, not decisions.

- **Standing by subject.** A person's rank could be kept per subject: a Builder in Sound, a Citizen in Code. Votes on a proposal in a subject could count by standing in that subject.
- **A steward and a style guide for every subject,** starting with the ones where one look or one voice matters most: Art, Sound, Writing.
- **A feed per subject,** so a composer follows only Sound.
- **Subject and chapter together:** "everything open in Sound for chapter 4".
- **Health at a glance:** which subjects have open jobs and nobody working, which have questions blocking them.

## History

- 2026-12-11: The creative director began the list in another session, with Claude, and asked here for the Hub to show it and for everything to be related to it. Claude filed every existing job, decision record, open question, hard problem and blog post, and built the Subjects room, a page per subject, and the checks.
