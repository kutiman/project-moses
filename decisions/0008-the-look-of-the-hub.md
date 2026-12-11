# Decision record 8: The look of the Hub

| | |
|---|---|
| **Status** | Decided. The creative director chose the design called "The night at the mountain" for the Hub. The verse on the front page, the use of each device's own lettering and the rules as worded in the design document are Claude's choices inside that design, shown to the director with it and not confirmed one by one |
| **Subject** | Community and Governance / The Hub; Marketing and Publishing / Identity |
| **Who decides** | The creative director |
| **Opened** | 2026-12-11 |
| **Decided** | 2026-12-11 |
| **How it can be reopened** | By the creative director at any time |
| **Shown on the Hub** | Every page |

## The question

The Hub is the first thing a person sees of the project. Decision record 7 says beauty is paramount. Until now the Hub's look was whatever Claude wrote while building its rooms: a dark page with orange marks, made without a design.

What should the Hub look like?

## What the design must do

1. **Be beautiful, and be an experience.** The director's words are below.
2. **Look like the game.** A visitor should know from the page what kind of game this is.
3. **Keep the rules of decision record 2.** Tell the truth about the project's state, so an empty room looks empty and not broken. Need no packages. Stay light.
4. **Work without scripts.** A page must be whole for a person or an agent that runs none.
5. **Work on a phone,** and stop moving for a person who asks their device for less motion.

## The two directions

The director asked first for a design from Gemini, judging it better at beauty than Claude, and then for a second direction from Claude.

| | A. Basalt and Vellum | B. The night at the mountain |
|---|---|---|
| Made by | Gemini, in two rounds. Claude built each round into the site and described the result back in words | Claude |
| The idea | A master builder's drawing table: dark stone at the top and the foot, pale parchment for the rooms where work is done | Every page is the same night at Horeb: a dusk sky over a ridge at the top, stars behind the text, the fire's light at the foot |
| Ground | Light, with a dark opening and a dark foot | Dark throughout |
| Shape | Square corners, hairlines, double rules, no shadow and no glow | Soft glows, lettering in the colours of fire, light that crosses the top of a card when the pointer is on it |
| Motion | None, apart from colour on hover | The fire breathes and throws sparks on the front page. Sections rise into place as the page is scrolled |
| Lettering | Three families that have to be downloaded, four files | The lettering each device already has |
| The front page | The engine test picture behind the title | A picture from the game fills the window, with the title under the figure and a verse beneath |

![The front page in both directions: Gemini's on the left, Claude's on the right](../blog/img/0012-two-directions-home.jpg)

![The Community room in both directions](../blog/img/0012-two-directions-community.jpg)

## What the creative director decided

The director asked for the Hub to have "a great design". After seeing direction A, the director wrote:

> try another direction yourself. make it epic and beautiful. the design need to be enticing and an experience by itself

Both directions were then shown side by side, in pictures and as two working copies of the whole site. The director chose:

> B, the night

So, decided: **the Hub takes direction B, The night at the mountain.**

## What Claude chose inside it, and is not confirmed

These were shown to the director together with the design and named as Claude's choices. The director chose the design with them in it and has not ruled on each.

- **A verse on the front page.** Under the opening picture stood the second half of Exodus 3:2, until decision record 12 changed it to Exodus 3:10: "And he looked, and, behold, the bush burned with fire, and the bush was not consumed." The builder reads the verse from the game's canon file and stops if the words on the page are not in it.
- **No lettering is downloaded.** Headings use Iowan Old Style or Palatino where a device has them, and Georgia where it does not. The look differs a little between a Mac, a Windows machine and a phone.
- **The picture.** The front page used a picture from the seed chapter, the moment of the call. Since [decision record 12](0012-the-vision-on-the-front-page.md) it opens on concept art of Moses before the pyramid.
- **The rules of the design,** as worded in the design document. The second rule, that the game's pictures are the only pictures, was Claude's and not the director's. Decision record 12 rewrote it.

## What was built

- One stylesheet, [`site-src/static/assets/site.css`](../site-src/static/assets/site.css), 622 lines, in place of the old one of 323. No script was added and no file is downloaded.
- The design is written down in [`site-src/DESIGN.md`](../site-src/DESIGN.md): the idea, the colours, the lettering, the rules, and how to add a new part without breaking the look.
- The builder changed in one place, the front page: the opening picture, the fire, and the verse. Every other page has the markup it had.
- The motion that follows scrolling uses a feature that not every browser has. Where it is missing, the page simply stands still.

## What was checked, and what was not

Checked on 2026-12-11, on one Mac, in Chrome:

- **Every kind of part is styled.** A script compared the names used in the 63 built pages with the names in the stylesheet, and found none missing.
- **Looked at, at desktop width:** the front page, Community, the game, Play, the engine room, Jobs, one job, Subjects, one decision record and one blog post.
- **At a phone's width of 375:** the front page, Community, Jobs, Play, this record and one blog post do not spill sideways. The front page was also looked at in a narrow window.
- **At widths between a phone and a desk,** 928 and 1,040: the top bar at first pushed every page sideways, because the list of rooms did not fit. That was found after the director chose, and fixed: the rooms now slide sideways under the button.
- **Contrast.** The thirteen main pairs of text and ground were computed. The lowest is 6.1 to 1, for text on the brightest part of the sky. The usual minimum for body text is 4.5 to 1.

Not checked:

- **Any other browser,** and any real phone.
- **A screen reader.**
- **Speed.** The opening picture is 178 kB. Nothing was timed.
- **The other rooms at a phone's width,** beyond those named.

## The comparison was not even

- **Gemini never saw a picture of its own design.** Sending it a file needs a consent in its app that only the director can give, and the director was not asked to. Both of its rounds were judged by Claude and described back in words.
- **Direction A was seen without its lettering.** It calls for three downloaded families. They were not downloaded, so it was shown in fallback lettering. Its own document says it cannot be judged as intended without them.
- **Claude judged the result of its own work by looking at it,** round after round. Gemini could not.
- **Gemini was used through its app, on the app's automatic setting.**

Direction A is not in the repository. Its stylesheet and its design document are kept aside in case the director wants to return to it.

## What it does not do

- **It is not the look of the game.** The game's look belongs to the office of the Art Director and to the look bible proposed in decision record 7. The Hub borrows from the game, and not the other way round.
- **It is not a name or a mark for the project.** "Project Moses" is still a working name, and the small flame beside it is not a logo.
- **It has no light version.** The Hub is dark at every hour and on every device.
- **It does not make the opening picture sharper.** The picture is 1,600 points wide and comes from the game as it is today. On a very large screen it is soft.

## History

- 2026-12-11: opened. Direction A made by Gemini in two rounds. Direction B made by Claude. The creative director chose B.
- 2026-12-11: the front page's picture, its verse and the second rule of the design changed by [decision record 12](0012-the-vision-on-the-front-page.md).
