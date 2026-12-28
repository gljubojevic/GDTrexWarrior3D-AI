# GDTrexWarrior3D-AI

**[Play in browser](https://gljubojevic.github.io/GDTrexWarrior3D-AI/)** · [Download for macOS and Windows](https://github.com/gljubojevic/GDTrexWarrior3D-AI/releases/latest) · [Progress diary](https://gljubojevic.github.io/GDTrexWarrior3D-AI/progress_diary/) · [Concept art](https://gljubojevic.github.io/GDTrexWarrior3D-AI/art_concept/)

An original 3D cyberpunk arena combat game in development with Godot. The design takes inspiration from the Amiga game [Trex Warrior](https://en.wikipedia.org/wiki/Trex_Warrior#Gameplay), particularly the way skimming over pads and firing at scenery can change the outcome of a fight.

[Compare arena structures with the concept art](progress_diary/arena_comparison.html#structures) or browse [the gameplay captures](progress_diary/index.html#blue_hour).

**Play a duel** — Press **F5** in Godot 4.8 to open the [service bay](progress_diary/index.html#turntable). Press **Enter** to launch the selected duel or use **← / →** to browse the four arenas. The first selection is [B / 01 District](arenas/district/duel.tscn). Click the pilot field or press **Tab** to edit the name. Press **Enter** to finish editing and focus Launch. The pilot name and arena stay selected until you quit.

Open [service_bay.tscn](ui/title/service_bay.tscn) and press **F6** to preview the 3D bay without the menu. The [title screen](ui/title/title.tscn) instances this same scene behind the controls. The Manta hovers above a wet steel pad and turns once a minute. Adjust **Rotation Degrees Per Second** on the ServiceBay root to change speed or direction. Zero stops the rotation. The [camera drifts gently behind the translucent menu](progress_diary/index.html#bay-camera). Set **Camera Drift Metres** to zero to hold the camera still. The [surface maps](ui/title/materials/README.md), turbine glow and lighting are local to the bay.

Move or fire to engage the Sentinel squad. The **DRONES** counter shows survivors and the original squad size. Press **Esc** to release a captured mouse and **Esc** with a free pointer to return to the bay. For flight practice without an opponent, open [flight_loop.tscn](arenas/district/flight_loop.tscn) and press **F6**.

Turn toward the red drone marker. When its brackets turn cyan, hold **F** to fire. Shots alternate between the left and right wing pods, starting on the left each round. Both aim at the same reticle and adjust vertically for jumps and raised platforms. Cover can block an individual pod. A [cyan ripple](progress_diary/index.html#impacts) spreads across the Sentinel’s shield on a hit. Amber sparks mark a pulse that hits scenery. Each hit removes 20 points from the drone’s 100 shields. Watch for its sideways dodge after two hits.

During the last half-second before a shot, the Sentinel’s red lens expands and a red warning ring closes around its targeting brackets. Strafe as the drone fires or put a wall between you. Each [energy beam](progress_diary/index.html#squads) travels at 48 m/s for up to 200 m. A hit costs 5% of the full 100-point shield. Without recharging, it takes 20 hits to bring the Manta down. When the Sentinel loses its last shield point, its [armor breaks apart](progress_diary/index.html#finish). Defeat every Sentinel to see **ARENA CLEAR**. At zero player shields, [**GAME OVER**](progress_diary/index.html#game-over) stays on screen until you press a key, click the mouse or press a controller button to return to the service bay. Press **R** during flight or after victory to restart.

[Squelching_Acid_Drive](music/Squelching_Acid_Drive.mp3) loops in the title menu. Launching a duel or practice switches to [Squelching_Acid](music/Squelching_Acid.mp3). Returning to the service bay restarts the menu track. Both default to −8 dB. Adjust **Volume dB** independently on TitleMusic in [title.tscn](ui/title/title.tscn) and ArenaMusic in [flight_base.tscn](arenas/shared/flight_base.tscn).

[Listen to the Manta’s engine and hull impacts](progress_diary/index.html#flight-audio). In practice and duels, the jet compressor rises in pitch with speed and a deep exhaust roar builds under thrust. A glancing knock makes a light clang. Driving straight into a wall at speed produces a heavy slam. Tune **Engine Db** (−10 dB) and **Impact Db** on FlightAudio in [attack_craft.tscn](vehicles/attack_craft.tscn).

[Listen to combat in Terminal](progress_diary/index.html#combat-audio). The wing cannon and player shield stay centered in all three views. Sentinel fire, drone hits, strikes on scenery and explosions come from their positions in the arena. Tune **Mix Db** on the CombatAudio node in [duel_base.tscn](arenas/shared/duel_base.tscn) to adjust the overall level.

[Beam impacts](progress_diary/index.html#momentum) push the Manta along the incoming shot’s path. The push scales with points lost and increases as the shield weakens. A five-point hit adds 4 m/s at full charge or 10.4 m/s at 20% charge. Brake or countersteer to recover. Recharging reduces the next push.

The craft reaches 220 km/h, coasts after thrust, drifts through turns, and rebounds from obstacles. Short jumps let you land on raised surfaces. The [Armored Manta](progress_diary/index.html#visuals) now flies through a blue-hour district with wet pavement, neon signs and a [warehouse lit through gaps in the roof](progress_diary/index.html#roof-light). During a [close pass](progress_diary/index.html#close-pass), the Sentinel fades when it crosses between the chase camera and the Manta. Its radar marker disappears when it passes behind you. Press **V** twice from chase view to try the [3D cockpit](progress_diary/index.html#cabin).

## Tagged releases

The [release workflow](.github/workflows/release.yml) runs on every tag push. It uses Godot 4.8 and the [export presets](export_presets.cfg) to publish two ZIP files to a GitHub Release and deploy the playable web export at the root of the repository’s GitHub Pages site. The same deployment publishes the progress diary under `/progress_diary/` and concept art under `/art_concept/` relative to the game. The workflow reports the combined size against the [GitHub Pages limit](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits).

Before the first tag, choose **GitHub Actions** in **Settings → Pages → Build and deployment → Source**. If the **github-pages** environment restricts deployments, allow the intended tags in its deployment rules. See [GitHub Pages configuration](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site). The workflow uses the built-in GitHub token. Only push tags for commits intended for publication.

If deployment fails with a 404 asking whether Pages is enabled, a repository administrator should check those Pages settings, then rerun the failed Pages job while its uploaded artifact is still available. If the artifact has expired, publish a new tag after correcting the settings.

After committing the workflow and game files, publish a version using a fresh tag, for example

```sh
git tag v0.1.0
git push origin v0.1.0
```

- **macOS ARM64** includes an Apple Silicon app with an ad hoc signature. It has no Apple notarization and Gatekeeper may block it.
- **Windows x64** includes the executable and its data pack. Extract the full ZIP before launching.
- **Web** uses single-threaded WebGL 2 with the Compatibility renderer. It keeps distance fog and skips volumetric fog and screen-space anti-aliasing. The two desktop builds retain Forward+. See [Godot web export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html).

## Arena folders

Work on the current branch. Each arena owns its scenes, scripts, local shaders, assets and tests in one folder.

| Arena | Entry point | Status | Drones | Shield pads |
|---|---|---|---:|---:|
| B / 01 district | [duel.tscn](arenas/district/duel.tscn) and [flight_loop.tscn](arenas/district/flight_loop.tscn) | Default duel and practice | 2 | 2 |
| Terminal | [terminal.tscn](arenas/terminal/terminal.tscn) | Playable scale test | 7 | 7 |
| Industrial Waterfront | [waterfront.tscn](arenas/industrial_waterfront/waterfront.tscn) and [route guide](arenas/industrial_waterfront/README.md) | Playable duel blockout | 5 | 5 |
| Clear skies | [duel.tscn](arenas/clear_skies/duel.tscn), [flight_loop.tscn](arenas/clear_skies/flight_loop.tscn) and [route guide](arenas/clear_skies/README.md) | Daylight duel and solo practice · open either scene and press **F6** | 3 | 3 |

Counts apply to duels. Run `godot --headless --path . --fixed-fps 60 --script tests/squad_test.gd` to check spawn routes, beam damage, pickups and round resets across installed arenas.

Start a new arena by inheriting [duel_base.tscn](arenas/shared/duel_base.tscn) or [flight_base.tscn](arenas/shared/flight_base.tscn) in its own folder. Assign a local [arena generator](arenas/shared/arena_base.gd) subclass to District and place the spawns and pickups there. Keep editable sources in the arena’s `art_source/` with a `.gdignore`. Only shared code and resources belong in `arenas/shared/`.

The [menu](ui/title/title.gd) skips missing duel scenes. Each listed arena owns a preview.png thumbnail from the progress diary. To retire an optional arena, close its scenes and remove its folder. If it is the default, first set another playable scene as the main scene. Update documentation links and rerun the remaining tests. Keep concept studies and diary entries for comparison.

## Industrial Waterfront

Open [waterfront.tscn](arenas/industrial_waterfront/waterfront.tscn) and press **F6**. Follow the [rolling approach](progress_diary/index.html#approach) through the crane hall, line up to the left for the elevated route or go right along the quay. At 220 km/h, tap **Shift** at the top of the first rise to land inside the hall. On the elevated route, tap **Shift** just before the railway arch to jump the crest. The [first flight captures](progress_diary/index.html#waterfront-flight) show all three views. Look for the [illuminated 01 panels](progress_diary/index.html#emission) above the [maintenance walkway](progress_diary/index.html#crane-bay) on the left as you enter the hall. Follow [Bays 01–04](progress_diary/index.html#bay-row) along the west wall. The teal frame marks the shield pad at the joint between 03 and 04. The [entrance crane](progress_diary/index.html#overhead-crane) spans the hall above it. Compare the [curb and drain](progress_diary/index.html#curb) and [welds and lamps](progress_diary/index.html#bay-finishes) under neutral and evening lighting. The [material comparison](progress_diary/index.html#pbr) pairs the earlier finish with [two CC0 texture sets from Poly Haven](arenas/industrial_waterfront/materials/README.md).

The [blue gate lights](progress_diary/index.html#hall-lighting) mark the threshold. The cyan light around the shield pad switches off during cooldown. Watch for [vent steam and drifting dust](progress_diary/index.html#hall-air) beside the west walkway and beneath the work lights. Press **T** to start a shower on the [dry Waterfront](progress_diary/index.html#wetness). The shield pad stays sheltered. Fly down the center to see [rain rings and windshield drops](progress_diary/index.html#ripples) beneath the roof opening. Jump over the wet approach to see the spray fade with height. Toggle rain off and revisit the south dip for lingering spray.

Press **M** in Waterfront to cycle through Off, Low and High [motion blur](progress_diary/index.html#focus). It starts off. The effect increases with speed near the edges of the view. It skips the [area behind the radar](progress_diary/index.html#radar-blur). Depth of field is reserved for the [inspection camera](arenas/industrial_waterfront/README.md#camera-effects).

Compare the [same four positions in three weather conditions](progress_diary/index.html#weather-run) or [repeat the 1080p run](arenas/industrial_waterfront/README.md#matched-weather-run).

## Terminal scale test

Open [terminal.tscn](arenas/terminal/terminal.tscn) in Godot and press **F6** to fight seven Sentinels in a separate **768 × 1,152 m** arena. Alternatively, press **F5** and choose Terminal. The [terminal prototype](progress_diary/index.html#terminal) keeps the Manta, camera positions and speed unchanged. At 220 km/h the long axis takes about 19 seconds to cross, compared with 4.7 seconds in the original district.

- **Left** — Line up with the freighter engines. The shield pad is on the approach and the piers provide cover.
- **Center** — Hold W across the open apron. Watch for the power cell on the right.
- **Right** — Fly through the assembly hall. Use the gaps between supports to cut back toward the center.

The prototype uses a flat deck to test proportions. The [five environment studies](art_concept/index.html#rain-market) explore different skylines, terrain and materials for future arenas.

## B / 01 warehouse

From spawn, hold **W** to climb the [boulevard crest](progress_diary/index.html#boulevard) and drop through the broken warehouse entrance. Try **Shift** at the crest to jump into the hall. The Manta pitches with the road while aiming stays level.

For the covered route, strafe right with **D** and brake in line with the blue canopy. Thrust through the lower loading lane and climb back to the warehouse floor. Watch for the striped support between the lanes and the concrete divider near the far exit.

## Sentinel and eastern ruins

From spawn, strafe right across the intersection with **D** and brake with **Space** to line up with the pink markers and amber stripes. Fly straight through the [ruined buildings](progress_diary/index.html#sentinel) or use the pillars to break line of sight. Follow the center dashes under the [fallen floors](progress_diary/index.html#fallen-floors). The crane marks the far end of the district beyond the exit.

The [collapsed roadway](progress_diary/index.html#collapsed-road) drops 4.8 m between the amber curb lights. Negative altitude here means the craft is below street level. A trailing Sentinel briefly loses sight on the tested center line, then follows through the ruins. Run `godot --headless --path . --fixed-fps 60 --script arenas/district/tests/ruins_pursuit_test.gd` to check both directions.

The [Sentinel scene](combat/sentinel.tscn) pairs an [armored shell](combat/sentinel.glb) with a separate animated weapon lens. Its collision radius remains 2.2 m. The [editable model](art_source/sentinel.blend) and [generator](art_source/sentinel.py) use the same axes and [Blender export tools](art_source/model_tools.py) as the Manta. Substitute `art_source/sentinel.py` in the Blender command below to regenerate the Sentinel source and GLB.

To rebuild the [destruction effect](combat/sentinel_burst.tscn) after changing the armor, save the Sentinel source and run `blender --background --factory-startup --python-exit-code 1 --python art_source/sentinel_debris.py`. The [exporter](art_source/sentinel_debris.py) reads the saved Blender file and writes [individual pieces](combat/sentinel_debris.glb) with separate pivots. Debris is cosmetic and deals no damage.

The [Sentinel explosion](progress_diary/index.html#plume) plays once over 0.85 seconds. Its 25 frames share a 9 m square facing the camera. The [shader](combat/flipbook/explosion.gdshader) uses a flow map to interpolate between frames. The smoke fades behind the sparks while the shockwave and armor move independently.

The two textures and shader adaptation come from [Arnklit’s Godot Particle Flipbook Smoothing](https://github.com/Arnklit/godot_particle_flipbook_smoothing/tree/27a378247e7689b6f276ba2f1a1cb2ef97de33bb). The [explosion frames](combat/flipbook/explosion_flipbook_alb.png) originated in [Unity’s free VFX collection](https://unity.com/blog/engine-platform/free-vfx-image-sequences-flipbooks). Arnklit generated the [flow map](combat/flipbook/explosion_flipbook_flowmap.png) with FaceDownFX. The assets and example are [CC0 1.0](combat/flipbook/LICENSE.txt). No extra plugin or attribution is required.

## Express circuit

The default game resolution is **1920 × 1080**. The [expanded arena](progress_diary/index.html#express) measures 192 × 288 m. From spawn, strafe left with **A** until you line up with the **EXPRESS** gate, then thrust forward with **W**. After **EXIT / 03**, turn right to rejoin the warehouse or continue past the freight depots to take the longer outer circuit. Both circuits are available in practice and in the duel.

The [Express gates](progress_diary/index.html#express-gates) count up in either direction. Look for one cyan slash on each side at entry, two pink at the midpoint and three gold at the exit. A cyan ring marks each end of the west straight and a pink ring marks each end of the east straight. Turn at the arrows below the ring.

At the [northwest bend](progress_diary/index.html#banked-turn), follow the curved dashes toward the north straight. The short white stripes mark the high side of the bank. The other three bends are flat.

Use the inside depot as cover when turning onto the end straight. In the [flat turn replay](progress_diary/index.html#depot-turn), the Sentinel lost sight for just over a second, then caught a glimpse through the gap before the next building. The same steering on the bank gave the same time behind cover. To test all four turns, run `godot --headless --path . --fixed-fps 60 --script arenas/district/tests/express_pursuit_test.gd`.

To time the west straight, run `godot --path . --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/district/tests/approach_benchmark.gd -- --express` from the project root.

The [full circuit replays](progress_diary/index.html#circuit-run) compare both routes in chase, first person and cockpit views. See the [benchmark notes](arenas/district/tests/circuit_run.md) for the controls, results and commands. The [visibility audit](arenas/district/tests/circuit_run.md#visibility-audit) covers mesh detail, culling, memory use and [target contrast during the laps](progress_diary/index.html#visibility).

## Armored Manta

The latest model adds swept stabilizers, vented engine covers, segmented exhaust rings and status lights on the weapon pods. The [chase camera](progress_diary/index.html#low-chase) sits 5.85 m behind the Manta and 2.65 m above its center. Tune **Chase Offset** on the Craft node in the Inspector.

Godot loads [manta.glb](vehicles/manta.glb) inside [the craft scene](vehicles/attack_craft.tscn). The scene owns collision, camera and firing points. The editable [Blender source](art_source/manta.blend) uses metres and faces +Y in Blender, which becomes −Z in Godot.

To regenerate the original model from [the generator](art_source/manta.py), run `blender --background --factory-startup --python-exit-code 1 --python art_source/manta.py` from the project root using Blender 5.3. This overwrites both the Blender file and GLB. Save manual edits separately first.

For a repeatable frame-time check, run `godot --path . --disable-vsync --fixed-fps 60 --script arenas/district/tests/approach_benchmark.gd` with a graphical display. Keep the viewport and hardware the same across runs. The script flies the practice route four times and reports elapsed frame intervals for the last three passes. Append `-- --ruins` to benchmark a duel through the eastern ruins instead. Use `-- --cockpit` for the cockpit practice run or `-- --ruins --cockpit` to combine both options.

## Progress diary

Open the [progress diary](progress_diary/index.html) locally to browse dated screenshots from each stage. Select a frame, use the arrow keys to compare shots, and press Esc to close. The [concept gallery](art_concept/index.html) holds the original art studies.

## Arena tactics

- **Shield pad** — Fly over the cyan chevrons under the loading canopy. Stay low to recover up to 50 missing shield points. A full shield leaves the charge intact. Each pad has its own 12-second cooldown. The timer on the HUD tracks the last pad used. Leave and cross again to recharge.
- **Power cell** — Look left inside the warehouse. Fire at the amber cylinder when the amber circle appears on the reticle. The floor ring and the amber radar arc mark its 16 m radius. One second later the blast deals 80 damage to each exposed craft in range, including yours. Break line of sight behind a wall or column to escape. The cell can explode once per round.
- **Restart** — Press **R** to restore the pad and cell, even during the countdown. Losing your last shield point ends the round in defeat even if the same blast destroys the drone.

See [the stage 03 captures](progress_diary/index.html#tactics) for both routes. These mechanics are available in the duel. The practice scene remains a flight loop.

## Controls

| Input | Action |
| --- | --- |
| W / S | Forward / reverse |
| A / D | Strafe left / right |
| Q / E or left / right arrows | Turn left / right |
| F or left mouse button | Hold to fire the pulse cannon in a duel |
| Left click, then move mouse horizontally | Capture the pointer and steer. The click also fires in a duel. |
| Esc | Release the pointer. With a free pointer, return to the bay from a menu-launched duel. |
| Space | Brake, including while airborne |
| Shift | Short jump from the road or a deck |
| V | Cycle chase → first person → cockpit |
| M | Cycle motion blur in Waterfront only (Off → Low → High) |
| T | Toggle rain in practice or the duel (off by default) |
| R | Restart during a duel or after victory, or reset flight practice |

Steering stays at its base sensitivity through 66 km/h, then increases smoothly to 1.4× at 220 km/h. Keyboard turning rises from 145°/s to 203°/s. Forward thrust also gives more grip at speed. Set **High Speed Turn Multiplier** to 1 in the Craft Inspector for constant steering.

**Try a jump** — From spawn, strafe left to line up with the amber platform and brake. Accelerate forward, tap Shift at the first amber stripe, then brake over the deck. The left dial shows 4.9 m above the road on the platform in every view. First person and chase also show DECK. Fly off the right edge to drop toward the boulevard.

For a first lap, follow the crest through the wide B / 01 opening beneath the [cyan planet sign](progress_diary/index.html#skyline). Look for the twin spires beyond the C / 02 blocks in cockpit or first-person view. Brake before turning right after the exit, cross the end of the block and turn right again to pass through the pink breach markers. Follow the center dashes back around the block. The radar turns with the nose of the craft.

See the [development plan](PLAN.md) for the next step and the [work log](WORKLOG.md) for completed work, decisions, and test results.

## Match design

Pilot a low-flying attack craft through a rain-soaked city district. With security drones closing in, skim over a shield pad in the covered loading lane or bank through the loading doors of an empty warehouse. Cut through the shell of a demolished building to emerge behind your pursuers.

The first playable version should answer one question. Does choosing a route feel as important as aiming a shot?

1. **Movement** — Connect the boulevard, warehouse, and ruins in a compact loop. Tune banking, lateral thrust, braking, and all three flight views until the player can strafe through a doorway while tracking a drone.
2. **Combat** — The first duel uses one pursuing drone. Destroy it before it drains your shields.
3. **Arena tactics** — Choose between crossing the sheltered pad for shields and drawing the drone into the warehouse blast radius.
4. **Visual pass** — Finish one stretch of the arena at gameplay quality before expanding the map. Check that the player can still spot an incoming shot at full speed.

## Flight views

| View | What the pilot sees |
| --- | --- |
| First person | An open forward view with flat gauges, a compass and a 1.4× Manta hologram. The physical craft and cabin are hidden. |
| Cockpit | The view from the pilot’s seat, with the canopy frame and instrument panel visible around the flight path. |
| Chase | Flat gauges flank the physical Manta. The compass sits below the engines. A brief sweep of shield color crosses the wings on a hit. |

Steering banks the first-person camera up to 8° and the cockpit camera up to 13°. Both level out within about a quarter second after steering stops. The cockpit moves slightly during turns and jumps. The chase camera stays level. In the Craft Inspector, adjust **Camera Bank** for each pilot view or set either angle to zero to disable tilt. Bank Response controls how quickly the camera leans into turns. Level Response controls how quickly the camera and hull straighten after release.

Press **V** to cycle through the [three layouts](progress_diary/index.html#shared-hud) without changing velocity or heading. The [shared display](ui/flight_display.gd) keeps the flat gauges level and anchored in the lower corners. Their diameter is about 1.5× the apparent size of the curved cockpit gauges. All three views share the amber reticle and [translucent forward radar](progress_diary/index.html#radar-size).

The white arrow at the bottom of the radar points straight ahead, even when you strafe or reverse. The inner arc marks 50 m. The outer arc marks 100 m and spans 60° to either side of the nose. Each Sentinel shows as a red dot. Shield pads appear as cyan crosses when ready and grey crosses while cooling. The amber square marks the power cell. The radar shows any part of the blast ring inside the sector. The countdown and **EVADE** warning still work when the cell is behind you.

The [cockpit](ui/cockpit.gd) attaches a [3D cabin](vehicles/cockpit.glb) to the pilot camera. A curved transparent surface with [compact dials](progress_diary/index.html#dials) carries the [head-up display](ui/hologram.gdshader). It adjusts the tint over bright signs and lets red bolts show through.

- **Left** shows ground speed in km/h and altitude relative to the starting street in metres. At normal hover the dial reads 2.4 m at spawn, about 4.1 m at the crest and 0.9 m over the pad. Vertical speed appears while airborne.
- **Center** shows compass heading. The [projected Manta](ui/manta_projection.gd) uses the [flight mesh](vehicles/manta.glb) with scan lines and glowing engines. In first person and cockpit, the translucent ship banks and pitches with the pilot. When you take damage it [flashes red](progress_diary/index.html#flash) for 80 ms, then fades to the current shield color over 550 ms.
- **Right** shows the shield percentage inside a [circular gauge](progress_diary/index.html#shield-dial). The arc tracks charge throughout the flash. Cyan means full, yellow means half, amber marks 25% and red means empty. Practice shows full charge. In a duel, the [red bar above the Sentinel](progress_diary/index.html#shield-size) shows its remaining shield points. It moves above the firing ring and disappears when cover blocks the camera’s view.

The [Forward seat artwork](art_concept/11_forward_cockpit.png) guides the shape of the modeled ceramic panels, recessed lamps, switches, hoses and projector. Godot applies [procedural textures](ui/coaming.gdshader) for carbon weave, brush marks and surface grain. The gauges follow the arc of the glass, so their outer edges curve away from the center of the display.

Press **T** outdoors to see [rain](arenas/shared/weather.gd). The [windshield](ui/windscreen.gdshader) shows sparse drops near the edges while the craft is exposed. Flying under a solid roof clears the glass and pauses the local shower. District and Terminal roads stay reflective in either setting. Waterfront dries between showers.

The [Blender cabin](art_source/cockpit.blend) uses the pilot’s eye as its origin. To rebuild both cabin files from the [generator](art_source/cockpit.py), use the Manta export command above with `art_source/cockpit.py`. Save manual edits separately before regenerating.

## Visual direction

Three cockpit concepts led to the [playable cabin](progress_diary/index.html#cabin). [Freight approach](art_concept/index.html#cockpit-dusk) focuses on worn controls and wet glass. [Sunlit bank](art_concept/index.html#cockpit-day) explores a sculpted canopy and a projected miniature Manta. [Forward seat](art_concept/index.html#forward-seat) combines both approaches and moves the pilot closer to the windshield.

Open the [concept art gallery](art_concept/index.html) locally in a browser to follow the shift from rooftop combat to street-level pursuit. The gallery works offline. Its illustrations are design studies, not Godot screenshots.

Use [Blue hour](art_concept/03_blue_hour.png) as the visual target for cinematic cyberpunk realism. Show the wear on painted metal and the spray kicked up by low flight. Break neon reflections across uneven asphalt. Frame the drones against warm warehouse light so their silhouettes stay clear against the cooler city. Keep motion blur away from targets and flight openings.

The [Clear skies study](art_concept/04_clear_skies.png) inspired the dry asphalt and bright signs in the [freight circuit](progress_diary/index.html#freight-light). Look for the Manta’s shadow on the descent and the bands of sunlight from the roof slots inside the hall.

### Environment rendering targets

The [environment production plan](PLAN.md#environment-production) starts with one detailed stretch from the boulevard to the warehouse. The current build already uses glow, screen-space reflections, local haze, rain particles and spray. Waterfront now uses local wetness for pavement, concrete and spray. The following targets guide further work.

Use physically based rendering (PBR) materials at a consistent real-world scale. Start from photographic, scanned or authored references. Model details that change the silhouette, such as broken slab edges, exposed reinforcement and the lips of steel beams. Use textures for fine surface relief and decals for local wear.

| Surface | What to look for in the game |
|---|---|
| Rough asphalt | Visible aggregate, patched seams, tire wear and faded paint. Rain darkens exposed areas. Shallow puddles catch longer, sharper neon reflections than damp patches. |
| Concrete | Formwork seams, chipped edges, exposed aggregate and porous areas that darken along runoff paths. |
| Steel and rust | Bare steel catches narrow highlights on worn edges. Mask painted sections and rough, nonmetallic rust separately. Concentrate corrosion around bolts, joints and drainage paths. |
| Molded plastic | Fine grain, scuffs and softer highlights on housings, cable insulation and barriers. Keep these surfaces nonmetallic. |
| Neon and lamps | Separate the emitting tube or LED panel from its diffuser, brackets and wiring. Light nearby surfaces and preserve the lettering when bloom is active. |

**Weather and particles** — Let the road dry between showers. A wet patch can still throw spray after the rain stops. A dry warehouse floor should stay clear. Show rain splashes under open sky, runoff at roof edges, steam at vents and dust in shafts of light.

**Post-processing** — Grade the cool street and warm interior together so the pilot can see into the warehouse. Use restrained bloom around bright sources, depth of field for the garage and cinematic shots, and optional speed-dependent motion blur on passing scenery. Keep the HUD sharp and check target tracking at 220 km/h.

### Attack craft

The hovercraft should read as a compact attack spacecraft even in silhouette. Build around a narrow armored fuselage, a raised cockpit canopy, swept weapon pylons, and twin engine nozzles. Avoid wheel arches, car grilles, and broad automotive windshields.

From the chase camera, the player should see the craft bank into turns and short bursts from side thrusters as it strafes. Keep the exhaust trails short enough to see incoming fire.

### Urban chase arena

- **City streets** give pilots long sightlines and room to accelerate. Reflections from neon signs stretch across wet asphalt toward the next intersection.
- **Empty warehouses** break the line of sight. Shafts of light from roof openings pick out columns, and daylight or street glow frames the far exit.
- **Demolished buildings** open shortcuts across city blocks. Use broken floor slabs and exposed rebar to frame flyable gaps. Keep loose rubble below the flight path.

Reserve cyan chevrons for usable pads and pulsing amber rings for imminent blasts. Pair color with shape and motion. Keep the brightest highlights on threats and opportunities, with softer signage and haze beyond the arena walls.

## Open the project

1. Open Godot 4.8 and import [project.godot](project.godot) in the Project Manager.
2. Open the project in the editor. It uses Forward+ rendering and Jolt Physics.
3. Press **F5** to launch the project or open the flight loop and press **F6**.

To repeat the flight and combat checks, run these commands from the project root with Godot 4.8 on your PATH.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script arenas/district/tests/flight_test.gd
godot --headless --path . --script ui/title/tests/menu_test.gd
godot --path . --resolution 1920x1080 --script ui/title/tests/turntable_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/district/tests/duel_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/district/tests/shield_crossing_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/district/tests/tactics_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/district/tests/radar_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/clear_skies/tests/lap_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/clear_skies/tests/jump_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/clear_skies/tests/duel_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/terminal/tests/terminal_test.gd
godot --headless --path . --fixed-fps 60 --script arenas/industrial_waterfront/tests/waterfront_test.gd
```

The [two-Sentinel replay](progress_diary/index.html#shield-crossing) uses a [test scene](arenas/district/tests/shield_crossing.tscn) with 100-point and 80-point shields. The [test script](arenas/district/tests/shield_crossing_test.gd) controls the crossing and fires the wing pods in all three views. To save frames, run its command without `--headless` and append `--resolution 1920x1080 -- /absolute/path/to/new-folder`. Choose a new folder outside the project.

## Tools

Godot 4.8 is the only tool required to open the project. Blender is optional for modeling. Export game-ready models as glTF binary files (`.glb`) so teammates can work in Godot without installing Blender.

### Playwright for gallery previews

[Playwright](https://playwright.dev/docs/library) is an optional browser automation tool for checking the [concept art gallery](art_concept/index.html) at different screen sizes. You can open the gallery directly without installing it.

With Node.js and npm installed, run these commands from the project root on macOS or Linux. They keep the browser tools outside the Godot project.

```sh
gallery="file://$PWD/art_concept/index.html"
mkdir -p "$HOME/.local/share/gallery-preview"
cd "$HOME/.local/share/gallery-preview"
npm init -y
npm install --save-dev playwright
npx playwright install chromium
```

In the same terminal, capture the full gallery at desktop and phone widths. Open the two PNG files in the `gallery-preview` folder to check image scaling, captions, and navigation.

```sh
npx playwright screenshot --full-page --viewport-size="1440,900" "$gallery" desktop.png
npx playwright screenshot --full-page --viewport-size="390,844" "$gallery" phone.png
```

### Recommended MCP servers

These Model Context Protocol (MCP) integrations are optional. Once the first arena is playable, use OREBRON’s Godot MCP to capture the same camera route before and after lighting changes. Check whether incoming shots remain visible against neon signs and wet pavement.

| Server | Suggested use |
| --- | --- |
| [Godot MCP by Coding-Solo](https://github.com/Coding-Solo/godot-mcp) | Create scenes, add nodes, run the project, and inspect debug output. |
| [Godot MCP by OREBRON](https://github.com/OREBRON/godot-mcp) | Simulate player input, step through combat frame by frame, and capture gameplay screenshots. |
| [Poly Haven MCP](https://github.com/UgurInanc12/Poly-Haven-MCP) | Browse and preview Poly Haven assets, then download and verify files before importing them into Godot. |
| [Blender MCP with Poly Haven](https://github.com/djeada/blender-mcp-server/blob/main/docs/acquisition.md) | Source PBR textures for worn steel and concrete, and try HDRI lighting in Blender. |
| [ComfyUI MCP](https://github.com/Comfy-Org/docs/blob/main/agent-tools/mcp.mdx) | Generate controlled variations, billboard graphics, and vehicle decals with reusable workflows. |
| [Meshy MCP](https://docs.meshy.ai/en/api/remote-mcp) | Prototype drones and industrial props, then review scale, geometry, and materials in Blender before export. |

### ComfyUI models for game assets

Use OpenAI Image Generation for initial concepts. Use local ComfyUI for controlled variations and asset production, including billboard graphics, decals, and textures. Save the workflow, seed, and source image for each variation.

For a close variation of [Armored Manta](art_concept/06_armored_manta.png), start with [study 08’s Z-Image Turbo workflow](art_concept/08_manta_api.json). At 0.30 denoise it preserved the silhouette and composition better than 0.55, though the weapon pods still changed. Check those details against the original.

Install the optional models below as you need them. ComfyUI can run these workflows without MCP.

#### Install Z-Image Turbo

Locate the `models/` directory in your ComfyUI workspace, outside the Godot project. Download all three files from the linked pages. Save each file in the folder shown, creating missing folders as needed. Keep the original filenames.

| File | Folder under `models/` | Role |
| --- | --- | --- |
| [z_image_turbo_bf16.safetensors](https://huggingface.co/Comfy-Org/z_image_turbo/blob/main/split_files/diffusion_models/z_image_turbo_bf16.safetensors) | `diffusion_models/` | Generates the image from the prompt. |
| [qwen_3_4b.safetensors](https://huggingface.co/Comfy-Org/z_image_turbo/blob/main/split_files/text_encoders/qwen_3_4b.safetensors) | `text_encoders/` | Encodes the prompt. |
| [ae.safetensors](https://huggingface.co/Comfy-Org/z_image_turbo/blob/main/split_files/vae/ae.safetensors) | `vae/` | Decodes the result into pixels. |

To test the installation, follow these steps.

1. Restart ComfyUI. Download the [Z-Image Turbo workflow JSON](https://github.com/Comfy-Org/workflow_templates/blob/main/templates/image_z_image_turbo.json) using **Download raw file** and drag it onto the ComfyUI canvas.
2. Check that the loader nodes show the three filenames above. Enter a test prompt such as “Rear three-quarter view of a compact cyberpunk attack spacecraft hovering above a gray studio floor, narrow armored fuselage, raised cockpit canopy, swept weapon pylons, twin glowing engines” and click **Run**.

#### Optional models

Download the file listed for each task, place it in the indicated folder under `models/`, then restart ComfyUI. For GitHub releases, expand **Assets** to find the file.

| Task | Model file | Folder under `models/` | How to use it |
| --- | --- | --- | --- |
| Enlarge billboard art or texture sources | [RealESRGAN_x4plus.pth](https://github.com/xinntao/Real-ESRGAN/releases/tag/v0.1.0) | `upscale_models/` | Connect **Load Upscale Model** and the source image to **Upscale Image (using Model)**. Check lettering and edges at the final size. |
| Isolate a decal or prop | [birefnet.safetensors](https://huggingface.co/Comfy-Org/BiRefNet/blob/main/background_removal/birefnet.safetensors) | `background_removal/` | Open **Workflow → Browse Templates → Utility → BiRefNet: Remove Background**. Inspect the mask before exporting a transparent PNG. |
| Follow a Blender blockout | [Z-Image-Turbo-Fun-Controlnet-Union.safetensors](https://huggingface.co/alibaba-pai/Z-Image-Turbo-Fun-Controlnet-Union/blob/main/Z-Image-Turbo-Fun-Controlnet-Union.safetensors) | `model_patches/` | Keep all three Z-Image files installed. Load the [Union ControlNet workflow](https://github.com/Comfy-Org/workflow_templates/blob/main/templates/image_z_image_turbo_fun_union_controlnet.json) and use edges or depth from the blockout to guide the composition. |
| Use an SDXL texture workflow or style LoRA | [sd_xl_base_1.0.safetensors](https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/blob/main/sd_xl_base_1.0.safetensors) | `checkpoints/` | Open an SDXL workflow and select the base model in **Load Checkpoint**. Check any LoRA for SDXL compatibility. |

Before using generated textures in Godot, check for seams on a tiled surface and prepare any roughness, metallic, and normal maps the material needs. Record asset sources, licenses, and required credits as described in [AGENTS.md](AGENTS.md).

## Replaying the arena lighting studies

[Watch fog drift across the four arenas](progress_diary/index.html#mist). The [volumetric fog shader](arenas/shared/drifting_fog.gdshader) moves broad banks and finer wisps at different speeds in world space. Each arena sets its own wind, tint, elevation and density. Waterfront adds a low bank over the harbour. The local warehouse and freighter volumes still catch the work lights.

Run the [capture script](tests/arena_comparison.gd) from the project root with a new absolute output directory.

```sh
godot --path . --resolution 1920x1080 --disable-vsync --script tests/arena_comparison.gd -- district /absolute/path/to/new-folder
```

Choose `district`, `terminal`, `industrial_waterfront` or `clear_skies`. Append `structures` after the directory to save two additional angled inspection views without instruments. Append `rain` to replay the wet Waterfront study. The script holds ship and duel physics, saves four camera views and reports median and 95th percentile frame times on a moving route. Compare runs on the same hardware with the same settings. See [shared surface credits](arenas/shared/materials/README.md) and sky sources for [Terminal](arenas/terminal/README.md), [Waterfront](arenas/industrial_waterfront/materials/README.md) and [Clear skies](arenas/clear_skies/README.md).

For the fixed-camera fog replay use a fresh folder and the simulation rate below. The extra captures include two full-resolution stills twelve seconds apart and a 6 × 8 WebP sheet for the diary. Use the regular route above for performance comparisons.

```sh
godot --path . --resolution 1920x1080 --disable-vsync --fixed-fps 10 --script tests/arena_comparison.gd -- industrial_waterfront /absolute/path/to/new-folder fog
```

## Flight sound effects

Run `python3 art_source/flight_sounds.py` from the project root and reimport in Godot to rebuild the two loops and two impacts. The [generator](art_source/flight_sounds.py) uses the Python standard library and embeds loop points in the WAVs.

Run the [flight audio test](arenas/terminal/tests/flight_audio_test.gd) at normal speed with an active sound driver. Omit the final `--` and folder to run without saving the recording and screenshots.

```sh
godot --path . --resolution 1920x1080 --script arenas/terminal/tests/flight_audio_test.gd -- /absolute/path/to/new-folder
```

## Combat sound effects

Run `python3 art_source/combat_sounds.py` from the project root to regenerate the six original mono WAV files in [combat/audio](combat/audio/) from deterministic synthesis. The [generator](art_source/combat_sounds.py) uses the Python standard library. Reimport the files in Godot after editing.

Run the [combat audio test](arenas/terminal/tests/combat_audio_test.gd) with an active sound driver at normal speed. Supply a new absolute folder to capture a stereo recording from the game and three screenshots. Omit the arguments after the script for checks alone.

```sh
godot --path . --resolution 1920x1080 --script arenas/terminal/tests/combat_audio_test.gd -- /absolute/path/to/new-folder
```
