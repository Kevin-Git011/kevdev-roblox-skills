---
name: model-maker
description: Make 3D models for the user's Roblox games in Blender, the way we worked it out together (high-end low poly). Use when the user asks for a model, prop, pet, building, mesh kit or remodel.
---

# Model maker

Style: **high end of low poly**, like stud-style games without the studs. Chunky readable shapes, bevelled edges, round things with 8-16 sides, flat colour per part, small variation between copies. No part-built props. Avoid Roblox's built-in textures.

1. Look at references first (the user's screenshots, the game being matched).
2. Write a Blender script and run it with `--background --python`. Flat shaded, one object per colour part, named `<Model>_<Part>`.
3. Render a preview PNG and look at it before showing the user.
4. Export FBX. Shrink mesh data 100x before export (Import 3D scales about 100x).
5. The user imports with Home > Import 3D. Then check scale against a known part, restore colours, set SmoothPlastic.
6. Back up whatever you replace until the user approves. Compare with a player for size.
7. For a polish pass, use the critic-loop skill.

Export settings and an example kit script: the `roblox-ui-sound` skill.
