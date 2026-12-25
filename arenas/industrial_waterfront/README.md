# Industrial Waterfront

Playable blockout, 25 December 2026. Open [waterfront.tscn](waterfront.tscn) and press **F6**. Compare the [first flights](../../progress_diary/index.html#waterfront-flight) with the [weather studies](../../art_concept/index.html#waterfront-rain).

## First flight test

The [local generator](waterfront.gd) uses the [shared duel](../shared/duel_base.tscn) with four metres per navigation cell. The playable strip is 392 × 1,152 m. The three lanes are 104 m wide between walls, with 320 m of turning room beyond either end of the hall.

- Fly straight into the [crane hall](../../art_concept/19_crane_hall.png). Pass over the shield pad on the left. The central 176 m opening on the right leads to the quay and power cell.
- Line up 144 m left of spawn for the [high flank](../../art_concept/20_high_flank.png). Tap Shift just before the arch to jump the 24 m crest. Without a jump the craft follows the slope. The fixed-height drone must go around.
- Line up 144 m right of spawn to follow the freighter along the quay. Turn left past the last pier and follow the curved stripe toward the hall.

The [route test](tests/waterfront_test.gd) enters each lane at 220 km/h in all three views and checks for wall strikes, camera retraction, landing and pursuit after braking. The arch supports narrow the ridge to 96 m at the summit.

## First material test

Use the [surface close-ups](../../art_concept/21_waterfront_materials.png) to build one curb, one crane joint and one lamp. Check their scale in neutral light before matching the wet evening view.

| Part | Geometry | Surface and decals |
|---|---|---|
| Quay | Curb lip, broken corners and drain bars | Aggregate normals, faded stripe decal, pooled water near the drain |
| Crane | Flange bevels, gusset plates and bolt heads | Weld normals, separate rough paint and exposed steel, rust below bolts |
| Lamp | Polymer housing, flexible conduit and diffuser | Grain, scuffs and a narrow emission mask behind the diffuser |

Keep local meshes, materials, shaders and tests here. Put editable Blender sources in an ignored art_source subfolder with a .gdignore file. Keep the concept archive and diary available even if this design is retired.
