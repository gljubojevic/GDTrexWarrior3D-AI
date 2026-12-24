# Development work log

See [PLAN.md](PLAN.md) for the current checkpoint. Entries run oldest to newest.

## 23–24 December 2026 — Setup and visual direction

Reconstructed from the earlier sessions and repository history. Connection checks describe the sessions in which they ran.

1. Verified the original Godot MCP could read the project. Confirmed Godot 4.8, Forward+, and Jolt Physics in [project.godot](project.godot).
2. Diagnosed the missing Blender MCP directory, unavailable uv command, and closed bridge port. After setup, queried Blender 5.3.1 through its local bridge on port 9876. Native Codex registration was unverified.
3. Created [README.md](README.md) and [AGENTS.md](AGENTS.md). Used the Amiga reference for arena tactics and proposed an original rooftop freight yard.
4. Documented optional visual tools. Queried the advanced Godot MCP server directly and confirmed the editor connection. The project enables the plugin in `addons/godot_mcp/`.
5. Documented ComfyUI model setup. Diagnosed the CLI search path issue and later confirmed live local stats through native Comfy MCP on port 8188. Model downloads and generation through ComfyUI were not verified.
6. Revised the design to favor attack spacecraft and street-level chases through warehouses and demolished buildings. Preserved the rooftop idea as an earlier study.
7. Created two AI concept illustrations and the offline [gallery](art_concept/index.html). Added `art_concept/.gdignore` to keep the archive out of Godot imports.
8. Documented Playwright installation outside the project. After the user installed it, verified Playwright 1.66.1 and Chromium. The sandbox blocked the first browser launch. A permitted retry loaded both images without horizontal overflow at 1440×900 and 390×844.

## 24 December 2026 — Project continuity

1. Reviewed the repository at commit `107d9cb` and confirmed the project has no gameplay scene or main scene setting.
2. Created the plan and backfilled this log. Linked both from the README and added session instructions to AGENTS.md.
3. Checked local Markdown links, checkpoint references, and whitespace. No game files changed.

**Next** — Start milestone 1 with a simple urban flight loop. No unfinished implementation or known blockers.

## 24 December 2026 — Flight view requirements

1. Recorded the requested first-person, cockpit, and chase views in README.md and AGENTS.md. Proposed cycling views in flight. The default view and binding remain open.
2. Expanded milestone 1 in PLAN.md with separate implementation and visibility checks. Verified documentation links and whitespace. No Godot scenes or controls were added.

**Next** — Build the urban flight loop and test its scale from all three perspectives.

## 24 December 2026 — Cinematic chase study

1. Used imagegen to reinterpret study 02 as [Blue hour](art_concept/03_blue_hour.png). Preserved both earlier images and added study 03 to the gallery with a comparison link.
2. Recorded the lighting and material direction in README.md and PLAN.md. No Godot rendering changes.
3. Playwright loaded all three images at 1440×900 and 390×844 without horizontal overflow. Navigation to study 03 and back to 02 passed at both widths.

**Next** — Build the urban flight loop for all three views. Use study 03 for the later visual pass.

## 24 December 2026 — Sunny chase study

1. Used imagegen with study 03 to make [Clear skies](art_concept/04_clear_skies.png). Preserved Blue hour and linked the two studies in both directions. Documented the sunny reference in README.md and PLAN.md.
2. Playwright verified all four images, comparison links, and no horizontal overflow at 1440×900 and 390×844. Checked local documentation links and whitespace.

**Next** — Build the urban flight loop for all three views. Studies 03 and 04 are visual references for the later lighting pass.

## 24 December 2026 — Manta hull exploration

1. Used imagegen to adapt study 04 into [Manta](art_concept/05_manta.png), an optional reflective hull with swept, curved wings. Preserved the armored design, linked both gallery entries, and recorded the option in PLAN.md.
2. Playwright verified the comparison links and all five images without horizontal overflow at 1440×900 and 390×844.

**Next** — Use a placeholder for the flight loop. The final hull design remains open.

## 24 December 2026 — Armored Manta

1. Used imagegen with studies 04 and 05 to explore [Armored Manta](art_concept/06_armored_manta.png). Added the hybrid to the gallery and PLAN.md as a candidate.
2. Playwright verified links to both earlier designs and six loaded images without horizontal overflow at 1440×900 and 390×844.

**Next** — Use a placeholder for the flight loop. Check the hybrid’s wingspan and target visibility in chase view before choosing the final hull.

## 24 December 2026 — Local ComfyUI comparison

1. Confirmed local ComfyUI 0.50.0 on M4 Pro, MPS, 48 GB. Freed idle model memory and checked available memory again. Uploaded study 06 locally. Validated both API graphs with zero errors, warnings or partner nodes.
2. Ran Z-Image Turbo BF16 image-to-image at 1216×512 with Qwen 3 4B, ae.safetensors, seed 241206, 8 steps, CFG 1, res_multistep, simple scheduler and shift 3. Only denoise changed. Server execution times include any loading. The second run could reuse cached work.
3. [07 at 0.55](art_concept/07_manta_api.json) took 68.575 s and added a drone. [08 at 0.30](art_concept/08_manta_api.json) took 44.327 s and kept the composition closer. Both altered weapon details. To repeat, put 06_armored_manta.png in ComfyUI input and load either API graph. ComfyUI arranges the nodes automatically.
4. Saved both PNGs and workflows in the gallery. Playwright checked both workflow paths, comparison navigation and eight loaded images without overflow at 1440×900 and 390×844.

**Next** — Keep 06 as the hybrid reference. The flight loop remains the next development task.

## 24 December 2026 — Art workflow approved

The user approved OpenAI Image Generation for initial concepts and local ComfyUI for controlled variations and asset production. Updated README.md, AGENTS.md, and PLAN.md. Verified local links and whitespace.

**Next** — Build the urban flight loop with a placeholder craft. The final hull remains open.

## 24 December 2026 — Milestone 1 flight prototype

1. Started from 5a36f1c. Set the main scene and Input Map in project.godot. Built [the loop](arenas/flight_loop.tscn) with a static collision blockout, warehouse gates and an open breach. Used a daylight sky and simple batched geometry.
2. Added [flight movement](vehicles/flight.gd), a temporary curved-wing craft, chase collision probe, first-person view and [cockpit overlay](ui/instruments.gd). Chose chase as default, fixed altitude, optional mouse steering and V to cycle. Documented controls in README.md.
3. Fixed a type inference error in the breach geometry. Render checks showed hidden exhausts, excessive glow and a wall marker clipping the chase camera. Corrected cylinder length, reduced glow and widened the view near walls. Based speed on actual travel.
4. Synced settings to the open editor. The existing advanced MCP session reported a stale main scene when launching without a path. Explicitly launching res://arenas/flight_loop.tscn worked. Native Godot launched the project with no scene argument on Metal Forward+ and exited cleanly after 90 frames.
5. The final headless import passed. [Flight tests](tests/flight_test.gd) passed at fixed 60 FPS with six full laps, braking, strafing, collision, reset, view transitions and wall clearance. Inspected rendered views during motion. Mouse capture was not manually tested. No combat or weapon aim tests yet.

**Next** — Add the first drone and weapon to the existing blockout. No running test sessions.

## 24 December 2026 — Inertia, impacts and jumps

1. Changed the craft to grounded movement with a collision volume extending below the hull. Reduced acceleration and turn grip, added coasting drag, and reflected 52% of normal impact speed above 2 m/s. Brake affects horizontal travel only.
2. Bound Shift to a grounded hop (about 4 m high). Added a 2.5 m amber deck left of spawn, approach stripes, map marker, road-relative height display and upward camera clearance check.
3. Adjusted the test timing for slower acceleration and Godot’s simulated key press timing. Headless import and flight tests passed, including six laps, wall and deck rebounds, coasting, jump limits, deck landing, drop and overhead clearance.
4. In the rendered scene, verified reverse impact, Shift jump, platform landing and cockpit height readout. No runtime errors. Updated README.md and PLAN.md. Test game stopped.

**Next** — Add the pursuing drone and forward weapon. Account for elevation when aiming.

## 24 December 2026 — Turn banking

1. Added smooth yaw-driven roll in vehicles/flight.gd with trial limits of 6° in first person and 10° in cockpit view. Both limits and response are adjustable. HUD and cockpit frame stay fixed. Strafing alone keeps the horizon level.
2. Inspected both pilot views in the rendered scene and verified the headless import and flight suite. New tests cover direction, limits, forward alignment, recovery, simulated mouse steering, switching to chase and reset. All six laps passed. Updated README.md and PLAN.md.

**Next** — Playtest the bank settings for comfort. Combat remains the next milestone.

## 24 December 2026 — Turn tuning

Raised keyboard yaw from 125 to 145°/s, mouse sensitivity by 16%, and pilot tilt limits to 8° and 13°. Added separate leveling response for camera and hull. Preserved drift. Updated flight tests for the new rate and checked recovery within 1° at 0.25 seconds. Headless import, six laps, and rendered pilot view checks passed. Test game stopped.

**Next** — Combat prototype after handling feedback.

## 24 December 2026 — Top speed

Raised top_speed from 38 to 48 m/s. Kept acceleration, braking and steering unchanged. The old automated turn points clipped the breach at the new speed. Updated the test to lead turns by the turning radius plus 7 m for drift and to check speed and braking against the controller settings. Import and six laps passed, including jump and collision checks. Confirmed 48 m/s and 173 km/h on the live HUD. Test game stopped.

**Next** — Combat prototype after handling feedback.

## 24 December 2026 — 220 km/h

Set the cap to 220 / 3.6 m/s. The previous automated route hit the breach and a later attempt grazed the deck. Adjusted test braking and turn entry only. Headless import, flight checks and six laps passed. Confirmed 61.11111 m/s and 220 km/h on the live HUD. Updated the README and plan. Test game stopped.

**Next** — Combat prototype after handling feedback.

## 24 December 2026 — Speed-sensitive steering

Added smooth scaling to keyboard and mouse steering from 66 to 220 km/h. Forward grip rises with the same multiplier. Updated the test pilot to enter at full speed and maintain thrust. The first turn timing cut inside the breach, so reduced the drift allowance from 10 m to 3 m. All six laps and keyboard and simulated mouse response checks passed. Verified 50.75° in 0.25 s at 220 km/h in the rendered game. Import passed and test game stopped.

**Next** — Combat prototype after handling feedback.

## 24 December 2026 — Milestone 2 Sentinel duel

1. Started from flight commit 79f6ed9. Set [duel.tscn](combat/duel.tscn) as the main scene and kept the original scene for practice. Added F and left mouse fire, a flight reset signal, and distinct collision layers for cover, drone and player.
2. Built the Sentinel route grid from the district’s static box colliders. Fixed a type inference error and tested pursuit through both lanes and around the central block. The grid assumes the current district bounds and axis-aligned geometry.
3. Added a forward pulse cannon with vertical assistance, incoming bolts, hit markers, shield meters, warning ring, win/loss and R restart. The first AI crossed the line of fire too predictably. Preserving its approach angle and dodging after shots and pairs of hits resolved the stationary opening volley test.
4. Ran headless import, default launch, [flight tests](tests/flight_test.gd) and [duel tests](tests/duel_test.gd). All passed, including all views from the deck, cover, both outcomes, active projectile cleanup and cooldown reset. Checked the rendered fight with keyboard and mouse controls and inspected warning and damage feedback. Stopped the test game. Updated README.md and PLAN.md.

**Next** — Add the shield pad and power cell to the blockout. The duel uses placeholder visuals and has no audio.

## 24 December 2026 — Alternating pulse pods

Added two muzzle markers under the banking hull and alternated shots in combat/duel.gd, including misses. A round starts on the left. Both pods converge on the reticle and check for cover from their own muzzle. Fire interval and damage are unchanged. Verified consecutive left and right shots in rendered chase view. Duel tests check both origins and hits in all views, misses and reset.

**Next** — Shield pad and power cell.

## 24 December 2026 — Progress diary

1. Captured two archived gallery articles from 5a36f1c in Chromium and replayed the flight scene from 79f6ed9 in a temporary copy. Captured three Godot views and five current duel frames, including both muzzle origins, shield damage and a win. No gameplay files changed for the recordings.
2. Created the [offline diary](progress_diary/index.html) with a .gdignore. Added the minimum of two captures per stage to AGENTS.md and PLAN.md. Linked the diary in README.md.
3. Inspected all ten frames. Playwright verified each enlarged image, viewer controls and no horizontal overflow at 1440×900 and 390×844. Checked local links. Capture sessions finished.

**Next** — Shield pad and power cell, with action screenshots for stage 03.

## 24 December 2026 — Milestone 3 arena tactics

1. Started from 0b7102d. Added a 50-point shield pad to the exposed right lane and a one-use power cell to the left inside the warehouse in [the duel](combat/duel.tscn). Both reset with R. Added HUD, world and minimap cues. The practice loop is unchanged.
2. Tested both routes in the running game. The pad restored 25 points, then another bolt hit during the first test. Moved the test observation to the moment of pickup. Hid nearby world labels to keep the target visible. A shot from outside the ring reduced the Sentinel from 100 to 20 with no self damage.
3. Passed headless import, default launch, flight, duel and [tactics tests](tests/tactics_test.gd). Covered cooldown and entry rules, blast timing, cover, self-damage, both outcomes and restart during the countdown. Balance values are initial tuning.
4. Captured four [stage 03 frames](progress_diary/index.html#tactics) in Godot using scripted positions and inputs. Verified the gallery, viewer and navigation at 1440×900 and 390×844 in Chromium. Updated README.md and PLAN.md. Test sessions stopped.

**Next** — Baseline frame times and the first visual pass on the craft and warehouse approach.

## 24 December 2026 — Milestone 4, Armored Manta and B / 01

1. Started from ab3ae70. Added a [practice route benchmark](tests/approach_benchmark.gd) and recorded the baseline before changing assets. Used Godot 4.8, Metal Forward+, Apple M4 Pro, 1280×720, fixed simulation at 60 Hz with VSync requested off. Each run warmed up for one pass, then measured 468 rendered frame intervals over three passes. Every pass ended at (−38, 2.401, −42.155).
2. Built the [editable Manta](art_source/manta.blend) in an isolated Blender 5.3.1 session. Exported a joined GLB and kept the existing hull transform, collision and two muzzle markers. Blender could not write a separate thumbnail cache in the sandbox. The blend and GLB saved successfully. Verified the imported mesh spans 7.64 m with nose at −2.87 m, eight material surfaces and normalized vertex normals.
3. Added a speed-responsive engine light, blue-hour sky, window and pavement shaders, screen-space reflections, FXAA, signs, shutters, braces and warehouse lights. The first captures showed blown-out edges. Reduced glow, lowered neon intensity, cleared windows behind the gate sign and spaced the gate markings apart.
4. Passed headless import and flight, duel and tactics tests. Flew the duel via Godot Advanced and inspected scripted approaches in all three views. Checked the red target over wet pavement and at the gate, the pad chevrons and the warehouse blast ring. The game reported no runtime errors.
5. The benchmark median changed from 8.327 to 8.332 ms and p95 from 8.640 to 8.653 ms. These are elapsed frame intervals on this display, clustered around 120 Hz. GPU cost and headroom at higher resolutions remain unmeasured.
6. Saved four [stage 04 gameplay captures](progress_diary/index.html#visuals) from two scripted runs. Checked all 18 thumbnails, stage navigation and the new frames in the viewer with Chromium at 1440×900 and 390×844. Updated the README and plan.

**Next** — Proposed Sentinel model and visibility tests, followed by the ruined route.

## 24 December 2026 — Milestone 5, express circuit and Manta detailing

1. Expanded the arena from 120 × 176 m to 192 × 288 m. Kept the inner circuit, spawns and pickups. Built a second circuit around freight depots with cross streets, extended the skyline and shared the boundaries between collision, navigation and both HUD layers.
2. Raised the default viewport to 1920 × 1080. Rebuilt the editable Manta and GLB in a fresh Blender session with swept fins, service panels, vents, exhaust vanes, lock pins and lit pod covers. Blender again failed to cache a thumbnail outside the sandbox. Verified the imported dimensions of 7.64 × 1.75 × 5.111 m, normalized normals and eight material surfaces. Moved the chase camera 0.55 m closer and 0.15 m higher. Kept collision, firing points and flight tuning intact.
3. Inspected full-speed runs. Removed a leftover boulevard post at the junction and differentiated entrance, midpoint and exit signs. Flew left from spawn into the express lane via Godot Advanced and confirmed the 1920 × 1080 viewport. No runtime errors.
4. Passed headless import, flight, duel and tactics tests. Flew both circuits in each direction across three views. Checked rebounds against the expanded perimeter, pursuit down all four lanes and a warehouse-to-express pursuit around the divider.
5. On the M4 Pro, the 1080p warehouse benchmark measured 8.330 ms median and 8.621 ms p95 with the expanded arena before hull detailing. The final pass measured 8.332 ms median and 8.615 ms p95. These frame intervals cluster around the display refresh period and do not establish maximum GPU throughput.
6. Saved four [stage 05 captures](progress_diary/index.html#express) using scripted gameplay inputs and starting positions. Verified all 22 thumbnails, the new full-size images and viewer controls in Chromium at 1440 × 900 and 390 × 844. Checked local links. Updated README.md and PLAN.md. Deferred the proposed Sentinel and ruins pass to milestone 6.

**Next** — Refine the Sentinel and verify its firing cue along the longer sightlines.

## 25 December 2026 — Milestone 6, Sentinel and eastern ruins

1. Started from b5e4dde. Added the `-- --ruins` option to the [benchmark](tests/approach_benchmark.gd). Measured the original eastern duel route at 1920 × 1080 on the M4 Pro, Godot 4.8 Metal Forward+. Used one warmup and three measured passes of 156 frames each.
2. Built the [Sentinel](art_source/sentinel.blend) in an isolated Blender session. Shared the generator tools with the Manta and confirmed a byte-identical Manta GLB in a temporary directory. Blender could not cache an external thumbnail. Both model exports succeeded. Godot reported five material surfaces, normalized normals and a maximum vertex radius of 2.1904 m within the existing 2.2 m sphere. Kept firing origin, collision and charge timing.
3. Sized the brackets from the projected hit radius. Inspected the charging lens and ring in all three views across the two warehouse entrances. Added concrete wear, exposed reinforcement, broken slab edges, supports and lights along the eastern route without changing collision. Softened the concrete contrast and thickened the red warning ring after the first run.
4. Passed headless import, flight including a new full-speed jump through the ruins, duel and tactics tests. Flew the route via Godot Advanced with no runtime errors. The first strafe overshot to the express lane, a shorter strafe reached the ruins. Test sessions stopped.
5. The same eastern route ended at (38, 2.401, −42.155) each time. Median frame interval changed from 8.332 to 8.329 ms and p95 from 8.430 to 8.507 ms. These intervals cluster near 120 Hz and do not measure GPU headroom.
6. Saved four [stage 06 gameplay frames](progress_diary/index.html#sentinel) from scripted positions and inputs. Checked all 26 thumbnails, new enlarged frames and navigation in Chromium at 1440 × 900 and 390 × 844. Updated README.md and PLAN.md.

**Next** — Proposed cockpit framing and instrument pass.
