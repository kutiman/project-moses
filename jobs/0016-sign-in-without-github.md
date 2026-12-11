---
title: Signing in without GitHub: Google and the others, and what they cost
kind: Research
area: The Hub
subject: Community and Governance / The Hub; Infrastructure / Security and secrets; Production / Budget and tools
size: Large
files: reports/
depends: Nothing
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# Signing in without GitHub: Google and the others, and what they cost

## The goal

Today a person signs in on the Hub with a GitHub account, and nothing else ([decision record 11](../decisions/0011-acting-on-the-hub.md)). Artists, musicians and players often have none. The creative director chose to keep GitHub for now and asked for this job:

> let's open also a job to add all the other Google and all that, and we should also talk in that about the pricing and how much it will cost and do research on it and everything. Should be a full job.

The job is to find out how anyone can sign in on the Hub, with Google and other common accounts, what it would cost as the project grows, and what it changes in how the Hub works. It prepares a decision; it does not build anything.

## What to find out

**Which ways to sign in.** At least Google, Apple, Discord, Microsoft and a link sent by email. Which ones the people the project wants (artists, musicians, players, people who run agents) already have. Which ones need the project to register as a company, pass a review or pay a fee.

**How it would be built.** The Hub is plain pages, with one small helper on Cloudflare's free plan that swaps a code for a key. Compare at least:

- extending that helper to speak to each provider itself;
- a ready service such as Firebase Authentication, Supabase Auth, Auth0, Clerk or Cloudflare Access;
- any other way that keeps the Hub as plain pages.

For each, say what it needs: a server, a database, secrets, and who can see what.

**What it costs.** For each way: the price today, at 100, 1,000, 10,000 and 100,000 people signed in in a month, and what happens past each free amount. Name the page each price comes from and the date it was read. Prices change: say so where they do.

**Where the work of a person without GitHub goes.** Every vote, proposal, comment and joining is written to GitHub today, under the person's own GitHub name, and the Hub reads it back from there. A person who signs in with Google has no GitHub name. Say where their joining, votes, proposals and comments would be kept, how the Hub would show them, how a vote would be counted once and only once, and whether the record would still be open for anyone to read. Sending work stays on GitHub; say whether that is acceptable or not.

**One person, one voter.** How to keep a person from voting twice with two accounts. Relate it to the open question of how strong identity checks should be.

**Privacy and law.** What is stored about a person, where, for how long, and what the law asks of the project for it (Europe's GDPR and the like). What the Hub would need to say to people.

## It is done when

`reports/sign-in-without-github.md` is in, with:

- a table of the ways, what each needs, and what each costs at each size, with sources and dates;
- the answer to where the work of a person without GitHub goes;
- a recommendation, and what was tried to reach it.

The choice becomes a decision record; this job only prepares it.

Credit: not set. Credit numbers do not exist yet.
