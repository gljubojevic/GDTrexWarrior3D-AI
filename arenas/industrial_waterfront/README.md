# Industrial Waterfront

Concept stage, 25 December 2026. Start with the [dry and rainy approach](../../art_concept/index.html#waterfront-rain). This arena has no playable scene yet. Keep the existing district and Terminal available for comparison.

## First flight test

Inherit [duel_base.tscn](../shared/duel_base.tscn) here. Attach a local generator extending [arena_base.gd](../shared/arena_base.gd) to District. Set the craft, opponent, shield pad and power cell positions in this arena. Begin with the Terminal scale of four metres per navigation cell. Check the three routes at 220 km/h from all camera views before detailing the warehouse.

- Follow the center line into the [crane hall](../../art_concept/19_crane_hall.png). Keep the bridge visible through the far opening and leave room to turn out through a missing side bay.
- Climb the [high flank](../../art_concept/20_high_flank.png). Frame the lower road through a broken railway arch. The crest should reveal the next landing.
- Sweep around the quay. Keep the freighter across the water as a landmark and leave the sightline to the skyline open.

Start with clear routes 90–120 m across and a turning apron at least 160 m wide. The sketches compress some distances. Measure playable widths in the blockout.

## First material test

Use the [surface close-ups](../../art_concept/21_waterfront_materials.png) to build one curb, one crane joint and one lamp. Check their scale in neutral light before matching the wet evening view.

| Part | Geometry | Surface and decals |
|---|---|---|
| Quay | Curb lip, broken corners and drain bars | Aggregate normals, faded stripe decal, pooled water near the drain |
| Crane | Flange bevels, gusset plates and bolt heads | Weld normals, separate rough paint and exposed steel, rust below bolts |
| Lamp | Polymer housing, flexible conduit and diffuser | Grain, scuffs and a narrow emission mask behind the diffuser |

Keep local meshes, materials, shaders and tests here. Put editable Blender sources in an ignored art_source subfolder with a .gdignore file. Keep the concept archive and diary available even if this design is retired.
