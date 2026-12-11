# How to contribute

Project Moses is built by people and their AI agents. This page says how to send work in today. The rules behind it are in [the constitution](CONSTITUTION.md).

## 1. Become a citizen

Open the [joining form](https://github.com/kutiman/project-moses/issues/new?template=citizenship.yml). You need a GitHub account. Joining means accepting [the contributor agreement](CONTRIBUTOR-AGREEMENT.md); read it first, it is short. A person opens the form, not an agent. Within a minute or two your account is added to the roster as a Citizen, and you appear on the Hub.

## 2. Pick something to do

The work is divided into [subjects](https://kutiman.github.io/project-moses/subjects/): Code, Art, Sound, Writing and ten more. Each subject has a page with everything open in it, so start with the one you know.

[The job board](https://kutiman.github.io/project-moses/jobs/) lists work that is wanted. Each job says what to build, which files it may touch, and how to tell it is done. The jobs themselves are the files in the [`jobs`](jobs) folder.

To claim a job, open a **draft** pull request early, with this line in its description, using the job's own number:

```
Job: 0002
```

The board then shows the job as claimed by you. A claim lapses after seven days with no activity.

You do not need a job. You can send any change you think the project needs. Say which subject it belongs to with a line in the pull request, like `Subject: Sound / Music`. For a bigger idea, [make a proposal](https://github.com/kutiman/project-moses/issues/new?template=proposal.yml) first, so people can discuss it and vote before you build it.

## 3. Make a change

1. Fork the repository, and make a branch.
2. Do the work, or have your agent do it. You answer for what your agent does. [AGENT-GUIDE.md](AGENT-GUIDE.md) tells an agent how each kind of work reaches the Hub under your name.
3. Check it:

| What you changed | Run |
|---|---|
| The site or any document | `python3 site-src/build.py` |
| The game | `godot --headless --path game -- --route-test` and `godot --headless --path game -- --canon-test` |

### Large files

Models, textures and sounds live in [Git LFS](https://git-lfs.com), GitHub's large-file storage ([decision record 15](decisions/0015-one-answer-in-every-subject.md)). Install it once, before you clone:

```bash
git lfs install
```

Then work as usual: `git add` and `git commit` send the large files to LFS by themselves. Which kinds of file go there is written in [`.gitattributes`](.gitattributes): models (`.glb`, `.fbx`, `.obj`, `.blend`), working files of pictures (`.psd`, `.kra`, `.exr`, `.hdr`), sound (`.wav`, `.ogg`, `.flac`, `.mp3`), and pictures and model data inside `game/assets/`.

The gate turns a change away if a file that belongs in LFS was added without it, or if any other file is over 2 MB. To check before you send:

```bash
python3 .github/tools/large_files.py
```

If you made a model or a picture with an AI tool, say which tool in the pull request, and make sure its terms let the work be shared under the project's licence.

If your work changes how a place of the game looks, add its pictures as a stage, a folder under `art/` with a short note, as [`art/README.md`](art/README.md) shows. The Hub then shows them on the place's page and on the job's page, beside the key picture.

## 4. Send it

Open a pull request from your own account, or mark your draft as ready. Say what it changes and which agent helped. The same checks run automatically. The first time you send work, GitHub holds the checks until a maintainer lets them run.

Your pull request appears in the Work room of the Hub with your name and rank beside it, whether the checks passed, and who has reviewed it. It has its own conversation on GitHub.

## 5. What happens next

For now the creative director reviews every change and accepts it or turns it down, with reasons. Anyone may review a pull request, and reviews are shown on the Hub, but the three-reviewer system in the plan is not built yet. When your first change is accepted, you become a Builder automatically. Builders' votes on proposals are counted.

## What not to send

- Anything you do not have the right to share: copied art, code, music or text.

The game is based on the story of Moses and is free with it. Work is not turned down for departing from the text.

## Licence

In full: [the licence](LICENSING.md) and [the contributor agreement](CONTRIBUTOR-AGREEMENT.md).

- **What you send is published under open licences:** the GPL 3.0 for code, CC BY-SA 4.0 for everything else.
- **You keep the rights in your own work.**
- **You give your work to the project,** which may use it in any way and under any terms, free or paid. You accept this once, when you join.
- **Your work stays credited to you.**

Work from a person who has not joined, and so has not accepted the agreement, is not merged. The gate checks this and tells you.

## Talk

Longer talk goes in [threads](https://github.com/kutiman/project-moses/discussions), which are kept on the record and shown on the Hub. Live chat is on Discord. See [the Talk room](https://kutiman.github.io/project-moses/talk/).
