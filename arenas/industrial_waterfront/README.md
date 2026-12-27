# Industrial Waterfront

Playable blockout, 26 December 2026. Open [waterfront.tscn](waterfront.tscn) and press **F6**. Compare the [first flights](../../progress_diary/index.html#waterfront-flight) with the [weather studies](../../art_concept/index.html#waterfront-rain).

## Rain and shelter

Start dry and press **T** to toggle rain. Compare the [entrance and south dip](../../progress_diary/index.html#wetness) before and after a shower. Exposed pavement takes 4 seconds to wet fully. The two approach depressions and the west drain take 8 seconds to fill. After a full shower the surface film dries in 16 seconds and retained water takes 40 seconds. Restarting a round preserves the weather.

The [water model](wetness.gd) maps one square metre per pixel. The hall roof and railway viaduct block direct rain. A 32 × 20 m roof opening above X = 0, Z = 16 m exposes the center lane. Runoff reaches the curb near Bay 01 while the shield pad stays dry. The map approximates retention and runoff without simulating water flow. The [surface shader](../shared/wetness.gdshaderinc) varies the sheen with grain.

The [rain sequence](../../progress_diary/index.html#ripples) shows the wet dip, jump and cockpit pass. The [pavement shader](waterfront.gdshader) animates impacts and expanding rings where wet asphalt receives direct rain. It fades distant rings to limit shimmer. The rings are procedural and independent of individual falling particles.

Spray depends on speed and the water beneath the exhaust. A downward ray measures clearance above the local surface, including slopes. Spray fades between 2.6 and 5 m and returns on descent. Rain on the windshield follows the existing overhead shelter check. Fly through the center in cockpit view to see the drops appear under the opening and clear beneath the next roof panel.

## Camera effects

Press **M** to cycle Off → Low → High. The [flight effect](flight_blur.gd) starts off and remembers the level across round resets. It fades in above 18 m/s (65 km/h) and reaches full strength at 48 m/s (173 km/h). The [shader](flight_blur.gdshader) estimates motion from craft velocity and scene depth. It caps the trail at 14 pixels and draws before the windshield and instruments. It excludes the center of the view, nearby hull and scenery behind the visible radar sector. It does not track individual moving objects or camera rotation.

Compare the [focus and motion captures](../../progress_diary/index.html#focus). The [inspection script](tests/focus_study.gd) uses a separate camera for two sharp and two shallow-focus stills. Run this from the project root with a new absolute output folder outside the project.

```sh
godot --path . --resolution 1920x1080 --fixed-fps 60 --script arenas/industrial_waterfront/tests/focus_study.gd -- /tmp/waterfront-focus
```

## Lighting and reflections

The [matched entrance replays](../../progress_diary/index.html#hall-lighting) compare the dry threshold and wet approach. Blue lights mark both ends of the hall. Warmer lights pick out the crane girders. The cyan pool at Bay 04 follows the pad charge and disappears during cooldown. The teal frame stays lit as a landmark.

Waterfront uses its own copy of the environment with 64 screen-space reflection steps, slightly higher contrast, reduced saturation and less glow around lamps. Its [pavement](waterfront.gdshader) uses a nonmetallic surface. As water fills the gaps in the aggregate, reflected lights sharpen. The [shared pavement code](../shared/pavement.gdshaderinc) combines [scanned asphalt](../shared/materials/README.md) with the local water film and markings.

## Hall atmosphere

The [hall inspection and combat passes](../../progress_diary/index.html#hall-air) show steam at the first two bays and dust under three work lights. The [local effect setup](hall_air.gd) places vents at Z = 230 and 186 m. The [particle shader](mist.gdshader) uses the bay grain texture for moving steam and small warm flecks for dust. The [light shafts](shaft.gdshader) use translucent cones under the lamps at Z = 192, 160 and 128 m. The [revised hall](../../progress_diary/index.html#dock_light) adds a bounded fog volume under the rafters and [moving layers outside](../../progress_diary/index.html#mist). A separate low bank drifts across the hull and thins at the quay.

The [route test](tests/waterfront_test.gd) checks that the emitters sit outside the center lane and that a Sentinel bolt can hit the craft at the south entrance, more than 200 m from the world origin.

## South approach

The [rolling road](approach_road.gd) drops 3 m in front of the hall, rises to 1.65 m and levels out before the entrance. The quay drops 4 m. Negative ALT readings show how far the craft is below the starting street. The last 160 m at the south boundary stay flat across the full width of the apron.

At 220 km/h the [cockpit comparison](../../progress_diary/index.html#approach) gives you about 0.92 seconds from crest to hall, compared with 0.44 seconds to the B / 01 doorway. The crest hides the landing area from the dip. Use the roof lights to line up, then tap **Shift** at the crest to land inside the entrance. The opening is 104 m wide and the first bay leaves 101.9 m between collision faces.

## First flight test

The [local generator](waterfront.gd) uses the [shared duel](../shared/duel_base.tscn) with four metres per navigation cell. The playable strip is 392 × 1,152 m. The three lanes are nominally 104 m wide between walls, with 320 m of turning room beyond either end of the hall.

- Fly straight into the [crane hall](../../art_concept/19_crane_hall.png). Pass over the shield pad on the left. The central 176 m opening on the right leads to the quay and power cell.
- Line up 144 m left of spawn for the [high flank](../../art_concept/20_high_flank.png). Tap Shift just before the arch to jump the 24 m crest. Without a jump the craft follows the slope. The fixed-height drone must go around.
- Line up 144 m right of spawn to follow the freighter along the quay. Turn left past the last pier and follow the curved stripe toward the hall.

The [route test](tests/waterfront_test.gd) enters each lane at 220 km/h in all three views and checks for wall strikes, camera retraction, landing and pursuit after braking. The arch supports narrow the ridge to 96 m at the summit.

## Entrance crane

The [overhead crane](overhead_crane.tscn) is a static module centered at Z = 224 m above Bay 01. Its pivot sits on the floor beneath the middle of the bridge. The roof truss reaches 36 m. The hook hangs 17.8 m above the road at X = −16 m. The wrapper uses simple collision boxes for the girders, trolley, drum, block and hook. The roof lattice and fittings are decorative. The [flight test](tests/waterfront_test.gd) checks the hook collision height and jumps beneath it in all three views. The far crane remains a blockout.

The [Blender source](art_source/overhead_crane.blend), [generator](art_source/overhead_crane.py) and [GLB](overhead_crane.glb) are original project assets at one metre per unit. Both generators use [shared Blender helpers](art_source/bay_parts.py). To rebuild only the bridge, run `blender --background --factory-startup --python-exit-code 1 --python arenas/industrial_waterfront/art_source/overhead_crane.py` from the project root. This replaces the bridge source and GLB. Preserve any manual edits first. Keep the RoofChord mesh name for the wrapper and reimport in Godot.

Compare the [inspection views](../../progress_diary/index.html#overhead-crane) with the [hall concept](../../art_concept/19_crane_hall.png). The bridge uses the bay finish with additional wear along the flange and splice plates.

## West wall

The [four numbered bays](../../progress_diary/index.html#bay-row) share one mesh. Their centers are at Z = 224, 192, 160 and 128 m. Each section takes about 0.52 seconds to pass at 220 km/h. The walkway and drain extend from Z = 240 to 112 m. Bay 04 uses teal paint and blue lighting to mark the shield pad at X = −32, Z = 144. The pad rings show availability even when the frame stays lit.

### First material test

[Bay 01](crane_bay.tscn) sits on the west wall at Z = 224 m, beneath the entrance crane. Its 2.1 m deep collision box leaves 101.9 m between collision faces. The [route test](tests/waterfront_test.gd) also flies past all four bays at X = −45 m with one metre of clearance in each view.

Compare the [rendered samples](../../progress_diary/index.html#crane-bay) with the [surface study](../../art_concept/21_waterfront_materials.png). The table lists the details on the first module.

| Part | Geometry | Surface and decals |
|---|---|---|
| Quay | Curb lip, broken corners and drain bars | Aggregate relief, worn paint and a wet strip beside the drain |
| Crane | Flange bevels, gusset plates and bolt heads | Weld normals, separate rough paint and exposed steel, rust below bolts |
| Lamp | Polymer housing, flexible conduit and diffuser | Grain, scuffs and a narrow emission mask behind the diffuser |

### Reusable materials

The [concrete and painted steel presets](materials/README.md) use 2K Poly Haven maps. The [matched replays](../../progress_diary/index.html#pbr) show the same plate, curb and flight turn with the original and updated materials. The original procedural finishes remain available for comparison.

### Welds and lamps

The [inspection and flight views](../../progress_diary/index.html#bay-finishes) compare the joint and lamp under neutral and evening light. The [weld shader](weld.gdshader) varies the surface normal along each raised seam at a nominal 44 mm pitch. It fades the ridges as their spacing approaches the size of a pixel. The [plate shader](bay_finish.gdshader) places rust below the washers on the two lower splice plates of each column.

The [lamp shader](bay_lamp.gdshader) projects grain and scratches onto the polymer case. The [emission presets](materials/README.md#emission-masks) give the 2.22 m × 0.18 m diffuser a dim rim and both signs on each bay warm-white strokes. The [three flight views](../../progress_diary/index.html#emission) show the signs above the shield pad approach. The overhead trolley retains its own cyan material. Keep the WeldSteel, LampPolymer, Frost and Stencil surface names when re-exporting.

### Curb and drain

The [curb comparison](../../progress_diary/index.html#curb) shows the same concrete under neutral and evening lighting. Eight of the sixteen two-metre slabs have cut corners. The steel frames hold twelve bars per section, 62 mm above the road. Their anchors and all surface detail stay inside the existing collision box.

In procedural mode the [curb shader](curb.gdshader) uses the original grain texture at 0.28 m for fine relief, 0.57 m for aggregate, 1.24 m for paint wear and 2.7 × 5.2 m for stains. A 170 mm stripe is shaded directly on the concrete. The [pavement shader](waterfront.gdshader) shows runoff beside the first drain sections during and after a shower. The effect changes reflectivity and color without simulating flowing water. Other arenas retain the shared pavement defaults.

Keep local meshes, materials, shaders and tests here. Put editable Blender sources in an ignored art_source subfolder with a .gdignore file. Keep the concept archive and diary available even if this design is retired.

### Source and scale

The [editable Blender collection](art_source/crane_bay.blend), [generator](art_source/crane_bay.py), [runtime mesh](crane_bay.glb) and [finish shader](bay_finish.gdshader) are original project assets. The models are original. See the [texture credits and license](materials/README.md#source-and-license) for the two scanned surfaces. One Blender unit equals one metre. The 32 m module extends along Z, faces +X and has its origin at the wall on the floor. Keep the Backing mesh name and material slot names when re-exporting. The wrapper owns collision and material overrides.

Godot lights three of the eleven bay slots, including the Stencil override. Concrete, drain steel, welds and lamps use dedicated shaders. The ochre paint uses the mapped steel preset. The remaining non-emissive surfaces use Blender base colors, roughness and metallic values. [Seamless grain](grain.tres) uses FastNoiseLite seed 2401 at 1024 × 1024. The shader projects fine relief over 0.62 m, chipped paint over 1.73 m and broad stains over 3.1 × 8 m. It varies color, roughness, metal exposure, normals and ambient occlusion. The cyan lamps, warm-white digits and amber header lights have separate meshes in Blender. The larger PBR library remains in development.

To regenerate the source and GLB from the project root, run `blender --background --factory-startup --python-exit-code 1 --python arenas/industrial_waterfront/art_source/crane_bay.py` with Blender 5.3.1. This overwrites both files, so preserve any manual Blender edits first. Reimport in Godot.

For frame timing, run `godot --path . --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/industrial_waterfront/tests/bay_benchmark.gd`. Append `-- --rain` for the same route with fully wetted surfaces and rain enabled. Use `-- --blur` for High in dry weather or `-- --rain --blur` for High in rain. The first pass warms up the renderer. The remaining three measure the same 112 frames each along the west wall.

## Matched weather run

The [stage 25g sequence](../../progress_diary/index.html#weather-run) follows the chase camera from X = −32, Z = 460 at 220 km/h. Each run crosses the south dip, crest and threshold before reaching the covered pad. The [replay script](tests/weather_run.gd) checks speed, exposure and position at frames 94, 145, 186 and 285. It starts the drying pass 17 simulated seconds after a full shower. Motion blur stays off.

Run from the project root using a new absolute output folder outside the project. The first command saves 12 PNGs. The second runs the same 320-frame route without writing images.

```sh
godot --path . --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/industrial_waterfront/tests/weather_run.gd -- capture /tmp/waterfront-sequence
godot --path . --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/industrial_waterfront/tests/weather_run.gd -- benchmark rain
```

Replace `rain` with `dry`, `drying` or `off`. From stage 43, `off` also disables volumetric fog. Earlier timings used the original control. The control disables the shower, spray, wetting, hall particles and shafts including their spotlights, fog, screen-space reflections, glow and color adjustments. The route, base lighting, materials, duel and HUD stay in place.

### 1080p results

Godot 4.8 Forward+ on Apple M4 Pro, 26 December 2026. Each cell gives the 95th-percentile frame times in milliseconds for two passes after warmup. The capture and timing runs were separate.

| Condition | Open approach · 200 frames | Covered hall · 120 frames | Full run · 320 frames |
|---|---:|---:|---:|
| Effects off | 11.24 / 12.14 | 11.42 / 10.57 | 11.39 / 11.32 |
| Dry | 11.60 / 11.80 | 10.52 / 10.85 | 11.47 / 11.50 |
| Rain | 11.53 / 11.01 | 11.13 / 11.37 | 11.33 / 11.01 |
| Drying | 11.27 / 11.69 | 12.89 / 10.91 | 11.54 / 11.49 |

All measured sections stayed under 16.7 ms at the 95th percentile. The spread between runs limits conclusions about the cost of individual effects. The [stage 22](../../progress_diary/index.html#boulevard) B / 01 route has a shorter approach, tighter cover and a separate practice benchmark. Its timings describe a different workload.

### Visual review

The B / 01 sign and broken support in stage 22 identify the entrance and the fork beyond it. Waterfront gives the pilot more time to line up with the pad. The overhead crane and blue gate lights define the entry, but the far opening lacks a distinct skyline landmark.

The [dry and rainy studies](../../art_concept/index.html#waterfront-rain) show a stepped roof, freighter engines, painted lanes and long cyan reflections under the craft. The replay has a simpler silhouette and shorter reflections. The [hall study](../../art_concept/index.html#crane-hall) uses open side bays to frame the harbor. The current right wall hides much of it. Preserve the clear approach to the pad when adding detail.
