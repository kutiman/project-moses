# Moses, the returning shepherd

A first figure of Moses for [job 14](../../../../jobs/0014-a-figure-of-moses-seen-from-behind.md): a tall man in a rough wool cloak and a striped head cloth, a long staff in his right hand, the cloak pulled toward his left by the wind. He is made to be seen from behind and from the side. His face is left plain, as the job asks.

Made by Claude, by hand in Blender 5.3, from code. No picture tool and no model tool was used. The drawing it follows is `art/reference/moses-figure-meshy-take-2.png`.

| File | What it is |
|---|---|
| `build_moses.py` | The script that builds him. Run it inside Blender to make him again, or change him |
| `moses.blend` | The Blender file: the figure, and a plain stage with a low sun to look at him in |
| `moses.glb` | The figure for the game, one file, Y up, 1.86 m tall, feet on the ground, with his skeleton and two animations |

Renders from four sides are in `art/reference/`: `moses-figure-blender-sheet.jpg` shows all four, and there is one file for each side. `moses-figure-blender-walk.jpg` shows eight moments of one step cycle, from the side.

## What he is made of

The body is a skin-modifier skeleton. The tunic, sleeves, cloak and head cloth are sheets of cloth shaped by the script: the cloak's folds open from the shoulders and deepen toward the hem, and its free edge on his left is lifted by the wind. The staff is its own piece, with its origin at its foot, so that it can be put down.

In the game file he is about 29,000 triangles, with no subdivision on the cloth. In Blender's renders the cloth and the body are subdivided twice.

## His skeleton and what he does

22 bones: hips, spine, chest, neck and head; shoulder, upper arm, forearm and hand on each side; thigh, shin, foot and toe on each side; and `staff`, held in the right hand, which carries the staff. To put the staff down, take it off that bone.

Each part is weighted by its distance to the bones that should move it (the table `WEIGHTS` in the script). The long cloth follows the legs only in part, and the hips carry the rest: the tunic at most three quarters, the cloak less than half, so it sways with the stride and does not tear between his legs.

| Animation | Length | What it is |
|---|---|---|
| `Moses stand` | 4 s, looping | Standing, one slow breath: the chest rises, the head turns a little |
| `Moses walk` | 1.17 s, looping, two steps | A slow shepherd's walk, in place. The game moves him forward at **0.71 m/s** so the feet do not slide. The staff is carried upright, its foot clear of the ground |

In Blender the legs are driven by IK to two foot controls, `foot_ik.L` and `foot_ik.R`, with the knees aimed at `knee_pole.L` and `knee_pole.R`. These controls are not in the game file: the export bakes their result into the leg bones.

## What is not done yet

- **Colour in the game file is flat.** The cloth, skin and wood are coloured by noise in Blender, which glTF cannot carry, so the `.glb` gives each material one flat colour. Baking the colour into textures is the next step.
- **The cloth does not move on its own.** The cloak and head cloth follow the body, but they do not yet move in the wind or swing after a step. The job says this is most of what makes the picture live.
- **The walk is a first pass:** in place, one speed, no turning, starting or stopping.
- **He has not stood on the ledge** of the grey place, beside the key picture.
- The face is plain and the beard is a simple shape.

Terms: as for the rest of the project's content, in `LICENSE-CONTENT` at the root.
