# The Hub's design: The night at the mountain

**Status: decided.** The creative director chose this design on 2026-12-11. The choice, the other direction that was made, and what was and was not checked are in [decision record 8](../decisions/0008-the-look-of-the-hub.md). The rules below are Claude's wording of the design.

All of it lives in one file, [`static/assets/site.css`](static/assets/site.css). Nothing is downloaded from other sites. Since [decision record 11](../decisions/0011-acting-on-the-hub.md) there is one script, [`static/assets/hub.js`](static/assets/hub.js), sent only when the sign-in helper is switched on. It lets a person sign in and act. It adds to a page and takes nothing away, as rule 7 asks.

## The idea

Every page is the same night at Horeb.

- **At the top, the sky.** The front page opens on the vision: Moses before the pyramid at first light, a picture of the world the game is being built to reach ([decision record 12](../decisions/0012-the-vision-on-the-front-page.md)). It fills the window. Every other page opens on a band of dusk, violet above and ember below, that ends in the ridge of the mountain.
- **Right under it, what can be done.** The front page leads with the work that is open now: jobs to take, questions to decide, work to vote on, and what is happening, in tight lanes with small headings ([decision record 19](../decisions/0019-what-you-can-do-today.md)). The long reading waits further down, kept short.
- **Every piece of work says what it is.** Before its pictures, a box in plain words: a step in building the game or concept art, what it did, where it sits among the place's steps, and what a vote on it means. The goal and the game are side by side and labelled ([decision record 20](../decisions/0020-what-a-piece-of-work-is.md)). Write for someone who has never seen the project.
- **In the middle, the night.** The rooms where work is read are near black, with a few fixed stars behind the text. Text is the colour of sand.
- **At the foot, the fire's light on the ground.**

The fire is the only thing that is bright. Whatever is alive, current or the next thing to do is lit by it. Everything else waits in the dark.

## Colour

| Name | Value | Role |
|---|---|---|
| `--night` | `#08060c` | The ground of every page |
| `--night-2` | `#0f0b16` | Code and plain-text blocks |
| `--panel`, `--panel-2` | `#15101d`, `#1c1526` | Kept for parts that need a solid raised ground |
| `--line` | sand at 14% | Hairlines |
| `--line-strong` | sand at 30% | Borders of buttons, tabs and empty rooms |
| `--sand` | `#f2e8d8` | Text |
| `--dim` | `#b9ab9c` | Secondary text |
| `--gold` | `#f6c87a` | Small capitals, labels, table heads, the upper part of the fire |
| `--main` | `#ffc267` | Links, and the mark for what is decided |
| `--ember` | `#ff8f33` | The fire: section numbers, list markers, rules beside a quotation |
| `--ember-deep` | `#d9541a` | The base of the fire |
| `--coal` | `#1a0d04` | Text on a lit button |
| `--violet`, `--wine`, `--rose` | `#2a1a45`, `#4a1c33`, `#c9667a` | The sky. Used only in the band at the top of a page |
| `--open` | `#a9b6f5` | The mark for what is open |
| `--good` | `#9fd6a4` | The mark for what is done |

`--fire` is the gradient from pale flame through gold to ember. It fills the title on the front page, the large numerals, and the first letter of a blog post.

Every pair of text and ground in use has a contrast of at least 6 to 1.

## Lettering

| Used for | Family |
|---|---|
| Titles, headings, leads, large numerals, the text of records and posts | `--serif`: Iowan Old Style, then Palatino, then Georgia |
| Everything else: navigation, tables, labels, buttons, short text | `--sans`: the device's own |
| Code and file paths | `--mono`: the device's own |

Nothing is downloaded, so the look differs a little between devices. A family of the project's own would be a change to decision record 8.

- **Labels are small capitals:** 11 to 13 points, bold, widely spaced, gold. Dates, section numbers, table heads, the path at the top of a page.
- **Headings are serif, regular weight, large.** Size does the work that weight would.
- **Long reading is serif,** 19 points with generous line height, in a column no wider than 800 points.

## Shape

- **Corners** are 2 to 6 points. Nothing is a pill, apart from round numbers and points on a path.
- **Borders** are one hairline.
- **A raised part** is the night with a little sand in it, never a flat grey box.
- **Light, not shadow.** A lit thing glows in ember. Dark drop shadows are used only under pictures.

## Motion

- **The front page:** the picture settles, the light on the capstone breathes, and the title and buttons arrive in turn. A small light breathes beside the counts that change, and marks the newest event in "Happening now".
- **Other pages:** the title arrives once.
- **Scrolling:** sections rise into place, and a line of fire along the top bar grows with the distance read. This needs a browser feature that not all have. Without it the page stands still and loses nothing.
- **On hover,** a part that can be entered lifts slightly and takes light along its top edge.
- **All motion is off** for a visitor whose device asks for reduced motion.

## The rules

1. **The fire is rationed.** A filled ember button is the one next thing to do on a page. A burning point marks what is current: the present phase, the newest event. If everything glows, nothing does.
2. **Pictures are the game's own, or the vision of it.** A picture of what the game is to become says so where it is shown. No stock pictures and no drawn ornaments. The small flame beside the name, the ridge and the stars are the only drawn things, and they stay plain.
3. **Scripture is quoted, not written.** Any verse on the Hub is read by the builder from the game's canon file, and the build stops if the words differ.
4. **An empty room is an unlit lamp.** A dashed frame, a small empty ring, and a plain sentence. It must look deliberate and never broken.
5. **Marks say the state in a word.** Decided, proposed, open, done, now. Only "now" is filled.
6. **Sections are numbered like chapters,** in roman numerals, on pages made of sections.
7. **Every part works with no script and no motion.** Motion is added on top, and taken away without loss. The same holds for acting: where the script adds a form, the page already has a link to the same form on GitHub.
8. **Forms are the night with a gold label.** A field is a dark well with a hairline that turns gold when it is in use. Its label is in small gold capitals. The one button that sends the form is lit; nothing else on the form is.

## Adding a part

- Use the colours and families above by name. Do not write a new colour value into the builder or a page.
- A new kind of card takes the same ground, border and corner as `.card`. If it can be entered, add it to the rule that gives light on hover.
- A new large number takes `--fire` and the serif.
- Check it at a phone's width, and with motion turned off.
- The builder uses `--sand` by name, and the other names above are the ones the Hub has had from the start. Do not rename them.
