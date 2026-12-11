# Moses, the returning shepherd

A first figure of Moses for [job 14](../../../../jobs/0014-a-figure-of-moses-seen-from-behind.md): a tall man in a rough wool cloak and a striped head cloth, a long staff in his right hand, the cloak pulled toward his left by the wind. He is made to be seen from behind and from the side. His face is left plain, as the job asks.

Made by Claude, by hand in Blender 5.3, from code. No picture tool and no model tool was used. The drawing it follows is `art/reference/moses-figure-meshy-take-2.png`.

| File | What it is |
|---|---|
| `build_moses.py` | The script that builds him. Run it inside Blender to make him again, or change him |
| `moses.blend` | The Blender file: the figure, and a plain stage with a low sun to look at him in |
| `moses.glb` | The figure for the game, one file, Y up, 1.86 m tall, feet on the ground |

Renders from four sides are in `art/reference/`: `moses-figure-blender-sheet.jpg` shows all four, and there is one file for each side.

## What he is made of

The body is a skin-modifier skeleton. The tunic, sleeves, cloak and head cloth are sheets of cloth shaped by the script: the cloak's folds open from the shoulders and deepen toward the hem, and its free edge on his left is lifted by the wind. The staff is its own piece, with its origin at its foot, so that it can be put down.

In the game file he is about 29,000 triangles, with no subdivision on the cloth. In Blender's renders the cloth and the body are subdivided twice.

## What is not done yet

- **Colour in the game file is flat.** The cloth, skin and wood are coloured by noise in Blender, which glTF cannot carry, so the `.glb` gives each material one flat colour. Baking the colour into textures is the next step.
- **No skeleton, and no movement.** The job asks for standing, breathing and walking, and for the cloak and head cloth to move in the wind.
- **He has not stood on the ledge** of the grey place, beside the key picture.
- The face is plain and the beard is a simple shape.

Terms: as for the rest of the project's content, in `LICENSE-CONTENT` at the root.
