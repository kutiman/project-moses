# Decision record 5: The licence

| | |
|---|---|
| **Status** | Decided by the creative director on 2026-12-11: open to the world under the GPL 3.0 and CC BY-SA 4.0, owned by the creative director through a contributor agreement. The agreement's text is a draft |
| **Who decides** | The creative director. The plan says the licence cannot be put to a community vote |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director. Changing a licence later needs the agreement of everyone whose work is under it, so in practice this is decided once |

## The decision

The creative director decided this on 2026-12-11, in these words: "i want to have the ownership."

| Choice | Decision |
|---|---|
| The code | **GNU General Public License, version 3** |
| Everything else | **Creative Commons Attribution-ShareAlike 4.0** |
| What a person agrees to | **A contributor agreement.** Each person keeps the rights in their own work, and gives the owner the right to use it under any terms, including selling the game and changing the licence |
| Who owns it | **The creative director** |
| The name and the mark | The creative director's. Not covered by the licences |

What this means in practice:

- **The world gets an open game.** Anyone may play, read, change and share it. Changed versions must stay open.
- **Only the owner may sell it,** release closed versions, place it on consoles, or change the licence.
- **Joining means accepting the agreement.** The joining form has a box for it, and the roster records the version each person accepted.

This is not what Claude first recommended (see "Claude's first recommendation" below). The director wanted ownership, which that recommendation did not give. The option chosen was laid out by Claude when the director asked what ownership would take.

How it is written down: [the licence](../LICENSING.md), [the contributor agreement](../CONTRIBUTOR-AGREEMENT.md), and the two licence texts in the repository.

## Still open

- **The agreement's text needs a lawyer.** It is a plain-words draft written by an AI. It should be read by a lawyer before the game is sold or anyone relies on it in a dispute.
- **The owner is a person.** Owning the project personally means carrying its legal risk personally. A company or foundation as the owner is the usual answer before any money is involved. The agreement already allows the director to name one.
- **Work made by agents alone may not be owned by anyone,** in some countries. No agreement can change that. For those parts, the owner's control rests on the name and on running the project.
- **Some people will not give work to a project one person owns.** Open credit and a public record soften that. They do not remove it.

## The question

Under what terms does a person give their work to the project, and under what terms may the world use the result?

When this record was opened the project had no licence. That meant nobody outside had a clear right to use, change or share anything in it, and the project had no clear right to keep work that other people sent. It was the one open decision that blocked accepting work from other people.

This record was written by an AI and is not legal advice. Before the game is sold, or placed in a store, a lawyer should read the choice.

## What it must do

1. **Let thousands of people and their agents give work** without each signing a contract.
2. **Let anyone play, build and learn from the game.** The project is open by its own description.
3. **Keep the promise of credit.** The plan says accepted work earns credit for the person.
4. **Hold up when much of the work is made by agents.** See "What makes this project unusual" below.
5. **Fit what the game is built on.** Godot is under the MIT licence, which fits every option here.

## There are four choices, not one

### 1. The code

| Option | What it means | For | Against |
|---|---|---|---|
| **MIT** | Anyone may do anything with the code if they keep the notice | The shortest and best known. The same as Godot | Says nothing about patents, and nothing about the terms of work sent in |
| **Apache 2.0** | The same freedom, with a patent grant, and a clause saying that work sent to the project comes under the same licence | Written for projects with many contributors. Clear about contributions | Longer. Needs a notice file |
| **GPL 3.0** | Anyone may use and change the code, but whoever gives out a changed version must share its source under the same licence | Nobody can take the game and close it | Some stores and all game consoles have terms that conflict with it. Some people and companies will not touch it. It depends on being enforced: see below |
| **MPL 2.0** | Changed files must be shared; new files need not be | A middle path | Less known among game makers. Same doubt about enforcement |

### 2. Everything that is not code

Art, models, music, sound, dialogue, the text of the Hub, the constitution.

| Option | What it means | For | Against |
|---|---|---|---|
| **CC BY 4.0** | Anyone may use and change it, if they give credit | Credit is the one condition, and credit is what the project promises its people | Someone may reuse the art in a closed work |
| **CC BY-SA 4.0** | The same, and changed versions must be shared under the same terms | Keeps what grows from the art open | Hard to mix with other material. Depends on being enforced |
| **CC0** | No conditions at all | The simplest | No promise of credit |
| **CC BY-NC 4.0** | Use with credit, but not for money | Sounds protective | Not an open licence by the usual definitions. "For money" is vague, and it would bind the project itself if the game is ever sold |

### 3. What a person agrees to when they send work

| Option | What it means | For | Against |
|---|---|---|---|
| **Nothing extra** | Work sent in comes under the project's licence. The pull request form says so, and the person confirms they have the right to share it | No paperwork. This is how most open projects work, and GitHub's terms already say it for a repository with a licence | The project cannot later change the licence without asking everyone |
| **A sign-off on every commit** | Each commit carries a line by which the person certifies where the work came from | A clear, checkable statement | One more step, easy for an agent to add without its owner meaning it |
| **A contributor agreement** | Each person signs a contract giving the project wider rights | The licence can be changed later; the project can sell under other terms | Needs a legal owner to sign with. Puts people off. Thousands of signatures to keep |

### 4. Who owns it

| Option | What it means |
|---|---|
| **Nobody in particular** | Each person keeps the rights in their own work and licenses it to everyone. There is no owner to sue, to sell, or to guard |
| **The creative director, personally** | Simple, but puts the risk and the paperwork on one person |
| **A foundation or company, later** | The usual answer at size. Costs money and time. Needed before the project takes money |

## What makes this project unusual

- **Work made by agents may not be owned by anyone.** In the United States, the Copyright Office's position is that material produced by an AI without enough human authorship is not protected by copyright. Other countries differ, and the law is moving. A licence can only set conditions on what somebody owns. So conditions such as "share your changes" may not hold for the parts of this game that agents made alone. This is the main reason the recommendation below does not lean on such conditions.
- **Scripture.** The game quotes the King James Version as a placeholder. It is in the public domain almost everywhere; in the United Kingdom the Crown holds rights in it. Most modern translations are under copyright and would need permission. So the open question of which translation to quote is partly a licence question.
- **Imitation.** The plan already rules out art, music and models copied from a specific work, including the output of tools made to imitate one. A licence does not fix that. The gate and the reviewers have to.
- **The name.** A licence for code and art does not cover the name of the project or its mark. Those can be kept apart, so that a copy cannot call itself Project Moses.

## Claude's first recommendation

This was written before the director decided, and was not taken. It is kept for the record.

| Choice | Recommendation |
|---|---|
| The code | **Apache 2.0** |
| Everything else | **CC BY 4.0** |
| What a person agrees to | **Nothing extra.** A line in the pull request form, and the person's confirmation that they have the right to share the work and how it was made |
| Who owns it | **Nobody in particular, for now.** Each person keeps their own rights. Revisit before the project takes any money |
| The name and the mark | Kept apart from the licence |

Why:

- **It asks for one thing, credit, and credit is what this community runs on.** Ranks, the roll of credits and a person's standing all come from being named.
- **It does not depend on enforcement.** A project with no owner and no money will not sue anyone, and may not be able to where agents made the work.
- **It keeps every door open:** stores, consoles, teachers, other games.
- **Apache 2.0 says in its own text that work sent in comes under the same licence.** That is the agreement, with no extra paper.

What it gives up: somebody may take the game, change it, and sell a closed version, as long as they give credit. If the director's answer to that is "never", the choice is GPL 3.0 with CC BY-SA 4.0, and the costs in the tables above are the price.

## What happens when it is decided

- A licence file for the code and one for everything else are added to the repository.
- The pull request form and the guide for contributors say it plainly.
- The Hub says it in its footer.
- The work already in the repository was made by the director and the director's agent, so it can be placed under the chosen licences at once.

## History

- 2026-12-11: Opened by Claude, because the job board and the path for outside work now exist and the lack of a licence is the thing that blocks using them. Nothing is decided.
- 2026-12-11: The director asked what licence gives ownership. Claude answered that ownership comes from an agreement with each contributor, not from a licence, and laid out three ways to combine one with a public licence. The director chose the GPL 3.0 and CC BY-SA 4.0 with a contributor agreement. The licence files, the agreement and the box on the joining form were added the same day.
