# Decision record 23: A room for concept art: the look, not the map

| | |
|---|---|
| **Status** | Decided. The creative director asked for the room, its thumbs, and a way for anyone to propose a picture that the director or someone eligible accepts. The director confirmed who may accept: the Pharaoh and the Art Director, and no one else. How the other parts work is Claude's proposal, built at once, and the director can change any of it |
| **Subject** | Art / Concept art; Art / Art direction; Community and Governance / The Hub |
| **Who decides** | The creative director |
| **Opened** | 2026-12-12 |
| **Decided** | 2026-12-12 |
| **How it can be reopened** | By the creative director at any time. Anyone who has joined can [mark it for change](../site/changes/index.html) |
| **Shown on the Hub** | [The concept art room](../site/concept-art/index.html), each picture's page, the Work room and the front page |

## The question

Since [decision record 12](0012-the-vision-on-the-front-page.md) the Hub has shown concept art as the vision the game is built to reach. The takes of the key picture sat on the Work room's wall beside the steps of building the game, and a vote on one asked "Should the game be built towards this picture?" That read as if a picture fixed the world: where the pyramid stands, how the river runs, what lies beside what.

The director said that is not what concept art is for here:

> There is now this notion that the concept art is something we strive for, which is correct, but it does not mean that it will determine exactly the layout of the world itself. it just mean this is the art style and look we are going for. So separate between that in your mind and in the hub.

They asked for a place to see the concept art and vote for or against each picture, as a grid of pictures with thumbs up and down. They also asked that anyone can make concept art and propose it, and that it joins once the director, or someone else eligible, confirms it.

## What was decided

1. **Concept art is the look, not the map.** It says how the game should look and feel: the light, the colour, the mood, the style of drawing, how grand things seem. It does not fix where things stand in the world, how far apart they are, or how the land is laid out. That comes from the real geography of Egypt ([decision record 22](0022-an-open-world-in-ancient-egypt.md)), worked out on its own. A picture can be right in its look and wrong in its map, as take A is, and still belong.
2. **Concept art has a room of its own,** [Concept art](../site/concept-art/index.html), under The world in the Hub's top menu. It opens on a strip with its counts and a button to propose a picture, then what concept art is here, then the gallery: a grid of every picture, grouped by what it shows, each with a thumb up and a thumb down. The Work room now shows only the steps of building the game.
3. **A thumb is a vote on the look.** Up says *this is the look*; down says *this is not the look*. As before, a thumb is a reaction on the picture's thread on GitHub ([decision record 18](0018-a-voice-on-the-work.md)). With the Hub's script, a citizen votes from the grid in one click, and a second click on the same thumb takes the vote back. Without it, a thumb leads to the thread. The counts on the grid are of everyone who has joined. Each picture's page splits them, as for all work, into votes counted (Builders, Elders, the Pharaoh) and citizens shown. The votes are a voice, not a verdict.
4. **The grid puts the liked pictures first.** Within each group, pictures still in the running come before takes not chosen, then the most liked, then the order of their notes.
5. **Anyone who has joined can propose a picture.** [A form on GitHub](https://github.com/kutiman/project-moses/issues/new?template=concept-art.yml) takes the picture, what it shows, what the game should take from it, and how it was made. The proposer confirms that the picture is theirs to give and that they give it to the project, as with all work ([the contributor agreement](../CONTRIBUTOR-AGREEMENT.md)). The Hub can't send files yet ([decision record 11](0011-acting-on-the-hub.md)), which is why the form is GitHub's.
6. **Proposals wait in the room, under "Waiting for a yes".** Each one shows its picture and its thumbs. People can vote before anyone answers, and the thumbs carry over.
7. **The Pharaoh or the Art Director answers.** The [Art Director](../site/community/index.html) is the office that "keeps the game one look across many hands", so it is the natural other one to say yes. The director confirmed that these two, and only these two, may accept. No one holds the office of Art Director yet. The answer is a comment on the proposal: `/accept`, or `/decline` with a reason. On the Hub, whoever may answer sees **Accept** and **Turn down** on each proposal, which post that comment for them.
8. **A yes puts the picture in the project.** A workflow (`.github/workflows/concept-art.yml`) checks who answered against the roster. It saves the picture into `art/concept/` as a JPEG no wider than 2,600 pixels and under 2 MB, and adds its row to [`art/concept/README.md`](../art/concept/README.md). It pushes that to the main branch with the proposer as the commit's author, so the credit is theirs. Work from someone who has not joined is not taken. The proposal stays open as the picture's thread, labelled `accepted`. A no closes it with the reason.
9. **Pages moved.** Each picture's page is now under `concept-art/`. Its old address under `work/` sends the reader on.

## What was set aside for now

- **Uploading from the Hub itself.** It would need the Hub to write files, which it can't yet. The GitHub form takes a picture by dragging it in.
- **Pictures from outside the form.** The key pictures still come in as pull requests into `art/key-pictures/`, as before, and are shown in the room with the rest.
- **Ranking across groups, or a single "chosen look".** The votes are shown; the director decides what the art direction becomes.
- **Who else may accept.** The director considered adding the Council and kept it to the Pharaoh and the Art Director. Elders, the Council, or a rule that enough votes accept a picture by themselves would each be a proposal of its own.

## What was checked and what was not

- The site builds, with the room, the moved pages and their old addresses, and the Work room without the concept art.
- The room was looked at in a browser, signed out, at a desktop's and a phone's width.
- The workflow's tool was tried on its own: it rejects a picture under 1,600 pixels wide and a file that isn't a picture, flattens a transparent picture, keeps a large picture under 2 MB, and adds rows to the right section of the README.
- **Not checked:** the workflow on GitHub itself, voting signed in, and the Accept and Turn down buttons. All three need the change on the main branch and a real proposal. Also not checked: whether a picture dragged into a GitHub form shows on another site. GitHub serves such pictures from its own address, and the room shows that address directly until the picture is accepted.

## History

- 2026-12-12: opened and decided, at the director's request. Proposed and built by Claude.
- 2026-12-12: the director confirmed that only the Pharaoh and the Art Director may accept concept art.
