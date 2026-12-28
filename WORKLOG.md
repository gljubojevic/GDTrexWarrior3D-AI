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

1. Started from 5a36f1c. Set the main scene and Input Map in project.godot. Built [the loop](arenas/district/flight_loop.tscn) with a static collision blockout, warehouse gates and an open breach. Used a daylight sky and simple batched geometry.
2. Added [flight movement](vehicles/flight.gd), a temporary curved-wing craft, chase collision probe, first-person view and [cockpit overlay](ui/instruments.gd). Chose chase as default, fixed altitude, optional mouse steering and V to cycle. Documented controls in README.md.
3. Fixed a type inference error in the breach geometry. Render checks showed hidden exhausts, excessive glow and a wall marker clipping the chase camera. Corrected cylinder length, reduced glow and widened the view near walls. Based speed on actual travel.
4. Synced settings to the open editor. The existing advanced MCP session reported a stale main scene when launching without a path. Explicitly launching res://arenas/flight_loop.tscn worked. Native Godot launched the project with no scene argument on Metal Forward+ and exited cleanly after 90 frames.
5. The final headless import passed. [Flight tests](arenas/district/tests/flight_test.gd) passed at fixed 60 FPS with six full laps, braking, strafing, collision, reset, view transitions and wall clearance. Inspected rendered views during motion. Mouse capture was not manually tested. No combat or weapon aim tests yet.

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

1. Started from flight commit 79f6ed9. Set [duel.tscn](arenas/district/duel.tscn) as the main scene and kept the original scene for practice. Added F and left mouse fire, a flight reset signal, and distinct collision layers for cover, drone and player.
2. Built the Sentinel route grid from the district’s static box colliders. Fixed a type inference error and tested pursuit through both lanes and around the central block. The grid assumes the current district bounds and axis-aligned geometry.
3. Added a forward pulse cannon with vertical assistance, incoming bolts, hit markers, shield meters, warning ring, win/loss and R restart. The first AI crossed the line of fire too predictably. Preserving its approach angle and dodging after shots and pairs of hits resolved the stationary opening volley test.
4. Ran headless import, default launch, [flight tests](arenas/district/tests/flight_test.gd) and [duel tests](arenas/district/tests/duel_test.gd). All passed, including all views from the deck, cover, both outcomes, active projectile cleanup and cooldown reset. Checked the rendered fight with keyboard and mouse controls and inspected warning and damage feedback. Stopped the test game. Updated README.md and PLAN.md.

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

1. Started from 0b7102d. Added a 50-point shield pad to the exposed right lane and a one-use power cell to the left inside the warehouse in [the duel](arenas/district/duel.tscn). Both reset with R. Added HUD, world and minimap cues. The practice loop is unchanged.
2. Tested both routes in the running game. The pad restored 25 points, then another bolt hit during the first test. Moved the test observation to the moment of pickup. Hid nearby world labels to keep the target visible. A shot from outside the ring reduced the Sentinel from 100 to 20 with no self damage.
3. Passed headless import, default launch, flight, duel and [tactics tests](arenas/district/tests/tactics_test.gd). Covered cooldown and entry rules, blast timing, cover, self-damage, both outcomes and restart during the countdown. Balance values are initial tuning.
4. Captured four [stage 03 frames](progress_diary/index.html#tactics) in Godot using scripted positions and inputs. Verified the gallery, viewer and navigation at 1440×900 and 390×844 in Chromium. Updated README.md and PLAN.md. Test sessions stopped.

**Next** — Baseline frame times and the first visual pass on the craft and warehouse approach.

## 24 December 2026 — Milestone 4, Armored Manta and B / 01

1. Started from ab3ae70. Added a [practice route benchmark](arenas/district/tests/approach_benchmark.gd) and recorded the baseline before changing assets. Used Godot 4.8, Metal Forward+, Apple M4 Pro, 1280×720, fixed simulation at 60 Hz with VSync requested off. Each run warmed up for one pass, then measured 468 rendered frame intervals over three passes. Every pass ended at (−38, 2.401, −42.155).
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

1. Started from b5e4dde. Added the `-- --ruins` option to the [benchmark](arenas/district/tests/approach_benchmark.gd). Measured the original eastern duel route at 1920 × 1080 on the M4 Pro, Godot 4.8 Metal Forward+. Used one warmup and three measured passes of 156 frames each.
2. Built the [Sentinel](art_source/sentinel.blend) in an isolated Blender session. Shared the generator tools with the Manta and confirmed a byte-identical Manta GLB in a temporary directory. Blender could not cache an external thumbnail. Both model exports succeeded. Godot reported five material surfaces, normalized normals and a maximum vertex radius of 2.1904 m within the existing 2.2 m sphere. Kept firing origin, collision and charge timing.
3. Sized the brackets from the projected hit radius. Inspected the charging lens and ring in all three views across the two warehouse entrances. Added concrete wear, exposed reinforcement, broken slab edges, supports and lights along the eastern route without changing collision. Softened the concrete contrast and thickened the red warning ring after the first run.
4. Passed headless import, flight including a new full-speed jump through the ruins, duel and tactics tests. Flew the route via Godot Advanced with no runtime errors. The first strafe overshot to the express lane, a shorter strafe reached the ruins. Test sessions stopped.
5. The same eastern route ended at (38, 2.401, −42.155) each time. Median frame interval changed from 8.332 to 8.329 ms and p95 from 8.430 to 8.507 ms. These intervals cluster near 120 Hz and do not measure GPU headroom.
6. Saved four [stage 06 gameplay frames](progress_diary/index.html#sentinel) from scripted positions and inputs. Checked all 26 thumbnails, new enlarged frames and navigation in Chromium at 1440 × 900 and 390 × 844. Updated README.md and PLAN.md.

**Next** — Proposed cockpit framing and instrument pass.

## 25 December 2026 — Milestone 7, cockpit

1. Started from 22b1c43. Added `--cockpit` to the approach benchmark. With `-- --ruins --cockpit`, the existing overlay measured 8.333 ms median and 8.619 ms p95 over 468 frames at 1920 × 1080 on the M4 Pro.
2. Added a cached canopy and three live displays in [cockpit.gd](ui/cockpit.gd). Kept existing camera physics. Improved reticle contrast and limited the close-range indicator after seeing the ring overlap the instrument panel.
3. Passed headless import, flight, duel and tactics tests, including speed, bank, heading, jump, deck height and view visibility assertions. Flew the cockpit via Godot Advanced and inspected scripted approaches, incoming fire, a bank and a deck landing. The same cockpit route measured 8.333 ms median and 8.473 ms p95. These are elapsed frame intervals, not GPU timings.
4. Saved four [stage 07 frames](progress_diary/index.html#cockpit) from scripted runs. Verified 30 thumbnails, enlarged images and controls at 1440 × 900 and 390 × 844 in Chromium. Updated README.md and PLAN.md. Test sessions stopped.

## 25 December 2026 — Milestone 8, combat feedback

1. Continued after the cockpit pass with shield and cover feedback. Preserve existing damage and firing rules.
2. Added a 0.24 s cyan ripple on the Sentinel and short amber spark trails at scenery contacts. The duel uses the final cannon ray, including wing obstructions. Both effects live under Effects for round cleanup. Widened the sparks after checking them against neon in the rendered game.
3. Passed import, flight, duel and tactics tests. Checked ripple targeting in all views, spark creation and expiry, clear misses, damage and reset. Fired and restarted via Godot Advanced without runtime errors. Test sessions stopped.
4. Captured shield and scenery hits in each view with scripted positions. Saved two [stage 08 screenshots](progress_diary/index.html#impacts). Verified the 32 thumbnails, full-size images and navigation at 1440 × 900 and 390 × 844. Updated README.md and PLAN.md.

**Next** — Proposed Sentinel destruction effect and round finish tests.

## 25 December 2026 — Milestone 9, 3D cockpit and head-up display

1. Prioritized a 3D cockpit at the user’s request. Measured the previous cockpit on the eastern duel route at 8.330 ms median and 8.606 ms p95. Built the Blender interior in an isolated background scene. Blender could not cache the external thumbnail but saved the source and GLB.
2. Attached the [3D cabin](vehicles/cockpit.glb) to the camera. Added cabin-only lighting and a curved, transparent HUD driven by a SubViewport. Moved the large readouts outward to clear the gunsight. Removed a doubled halo, adjusted the dashboard depth and tuned glass tint to distinguish bright pad markings from red bolts.
3. Passed headless import, flight, duel and tactics tests, including HUD curvature, near-plane clearance and visibility. Inspected turning, jumping, incoming fire and view changes in rendered runs and flew via Godot Advanced. The 1080p eastern route measured 8.333 ms median and 8.650 ms p95 before the final red colour threshold adjustment. Frame intervals are display dependent.
4. Saved four [stage 09 captures](progress_diary/index.html#holograms) with the stage 07 inputs. Verified 36 thumbnails and new full-size frames with Playwright at 1440 × 900 and 390 × 844. Updated README.md and PLAN.md. Test sessions stopped.

**Next** — Proposed round finish pass.

## 25 December 2026 — Cockpit concept art

1. Created [Freight approach](art_concept/09_cockpit_dusk.png) and [Sunlit bank](art_concept/10_cockpit_day.png) with built-in OpenAI Image Generation. Preserved original PNGs and [prompts](art_concept/cockpit_prompts.md) under the existing .gdignore. The tool supplied no seeds.
2. Added both studies to the concept archive and linked the playable cockpit for comparison. Playwright verified ten images, navigation, full-resolution links and no overflow at 1440 and 390 px. Updated README.md and PLAN.md. No gameplay changes.

**Next** — Both designs remain candidates. Milestone 10 remains proposed.

## 25 December 2026 — Forward seat concept

1. Combined studies 09 and 10 using built-in OpenAI Image Generation. Saved [study 11](art_concept/11_forward_cockpit.png) and the [prompt](art_concept/cockpit_prompts.md). The viewpoint is closer to the windshield and the dashboard occupies the bottom sixth of the image.
2. Updated the concept gallery, README and plan. Verified all eleven images, section links and the full-size study at 1440 and 390 px in Chromium. The playable cockpit remains unchanged.

## 25 December 2026 — Milestone 10, Forward seat

1. Used study 11 as the modeling reference. The stage 09 cockpit baseline with the ruins benchmark was 8.332 ms median and 8.610 ms p95 on the M4 Pro at 1080p.
2. Built the low ceramic shell, latches, cable sections and lens in an isolated Blender session using [projected UVs](art_source/cockpit.py) and the study 11 image. Godot extracted the embedded runtime texture. Blender could not cache an external thumbnail but saved the editable scene and GLB. Verified imported bounds (1.278 × 0.318 × 0.629 m), normalized normals and the forward view.
3. Replaced the gauges with live cyan arcs and custom numerals. Added the amber sight, compass and glass droplets. Fixed a shader return type and checked the logs after import. A test with the full Manta mesh obscured the lens, so a separate simplified 3D wireframe now pitches and banks over the emitter. Kept the minimap and combat indicators. The camera and weapon origins are unchanged.
4. Passed headless import, flight, duel and tactics tests, with new cockpit altitude checks at 2.4 and 4.9 m. Checked the final scene using Godot Advanced and repeated the scripted bank, jump and landing. The same 1080p eastern run measured 8.333 ms median and 8.605 ms p95. These elapsed intervals are close to the display refresh period.
5. Added four [stage 10 screenshots](progress_diary/index.html#forward). Checked all 40 thumbnails, enlarged images and navigation at 1440 × 900 and 390 × 844. Linked the artwork and playable comparison, updated README.md and PLAN.md. Test sessions stopped.

**Next** — Proposed milestone 11, Sentinel destruction and restart checks.

## 25 December 2026 — Milestone 11, physical cabin and weather

1. Confirmed the projection in stage 10 cancelled the curvature at the pilot’s eye. The district had wet asphalt and no actual rain. Measured the stage 10 1080p cockpit benchmark at 8.334 ms median and 8.539 ms p95.
2. Rebuilt the editable Blender cabin with solid panels, switches, hoses, lamp cartridges and projector rings. Exported nine material groups. Removed the extracted concept texture and added object-space grain, brushed finishes and carbon weave. An early Blender thumbnail cache write failed, but the model saved and subsequent exports completed. A stale texture UID warning cleared on reimport.
3. Mapped the live gauges by angular distance across the curved glass and added faint lens reflections. Adjusted the panel spacing, illumination and guard shapes after checking the first rendered approach.
4. Added T for optional local rain. A roof ray clears the windshield immediately under cover. An 80 ms exposure delay prevents brief gaps between beams from restarting the shower at speed.
5. Godot 4.8 headless import and flight, duel and tactics tests passed. Added coverage for dry spawn, rain, shelter, returning outside and switching rain off. Flew the duel with V, V, T and W via Godot Advanced and saw no runtime errors.
6. Repeated the dry eastern ruins cockpit benchmark on the M4 Pro at 1920 × 1080. The final 468 intervals measured 8.335 ms median and 8.664 ms p95. This comparison excludes the optional shower.
7. Saved four [stage 11 captures](progress_diary/index.html#cabin). Playwright checked all 44 thumbnails, the new full-size images, navigation and layout at 1440 and 390 px.

**Next** — Proposed milestone 12, Sentinel destruction and restart checks.

## 25 December 2026 — Milestone 12, compact cockpit dials

1. Halved the diameter of both scales and their glass reflections. Kept the compass in place and grouped speed, altitude and airborne climb rate on the left.
2. Connected the right dial to the duel shield signal. Replaced an initial ten-step display with four continuously filled segments so a 25-point hit removes exactly one segment. Practice assumes full shields. Only the cockpit hides the duplicate corner meter.
3. Godot import and flight, duel and tactics tests passed, including shield damage, recharge, defeat and reset assertions. Flew the duel via Godot Advanced and checked the approach, turn, jump and landing on the scripted route.
4. Saved four [stage 12 frames](progress_diary/index.html#dials). Playwright verified the gallery and viewer at 1440 and 390 px.

**Next** — Proposed milestone 13, Sentinel destruction and restart checks.

## 25 December 2026 — Milestone 13, swept cockpit and Manta projection

1. Reshaped the sill and ceramic blades in the Blender generator around a rounded forward apex. Rebuilt the editable model and GLB. Increased each dial’s distance from center from 478 to 540 texture pixels and passed that offset to the glass shader.
2. Replaced the simplified symbol with a scaled instance of the flight GLB. Adjusted scan lines, material contrast, scale and pitch after inspecting the engine clearance. Resolved an initial name collision with Godot’s Projection type.
3. Shared one shield tint between the right instrument and all projected surfaces. Godot 4.8 headless import, flight, duel and tactics tests passed. Checked every hit and reset in the duel test and flew a banked approach via Godot Advanced without runtime errors.
4. Compared 468 measured frames per run at 1080p on the M4 Pro, eastern ruins cockpit route. Median and p95 were 8.337 and 8.593 ms before, 8.334 and 8.606 ms after. The second warmup ended early. All measured passes reached the same endpoint.
5. Added four [stage 13 captures](progress_diary/index.html#projection), including two scripted damage states. Checked the gallery and viewer at 1440 and 390 px with Playwright.

**Next** — Proposed milestone 14, Sentinel destruction and restart checks.

## 25 December 2026 — Milestone 14, hologram hit feedback

1. Lowered hull opacity and drew engine cores after transparent surfaces to keep them distinct.
2. Connected player impacts to an 80 ms red hold and a 550 ms smooth fade. The live shield tint remains independent. A second impact restarts the flash and round reset clears it.
3. Godot 4.8 import, flight, duel and tactics tests passed. Checked drone-only damage, repeated hits, recharge during the fade and restart. Confirmed the hit in a live Godot Advanced duel.
4. Saved [four frames of one hit](progress_diary/index.html#flash) and verified the gallery and viewer at 1440 and 390 px with Playwright.

**Next** — Proposed milestone 15, Sentinel destruction and restart checks.

## 25 December 2026 — Milestone 15, round finish

1. Started from clean commit 5b174ef. Traced pulse and cell damage to the shared round resolution. Keep simultaneous lethal damage as a defeat. Move the result banner off the target and attach the short-lived burst to the existing effects container so restart clears it.
2. Exported 20 independently pivoted parts with Blender 5.3 in a fresh background session using art_source/sentinel_debris.py. Blender printed a cache-line warning but exported the selection and Godot imported the GLB cleanly.
3. Added the Sentinel burst scene, shader and animation. Measured the pre-change 1080p cockpit finish at 8.334 ms median and 8.591 ms p95 over 240 frames. First three-view renders showed the reticle over the hot core. Hid it during results, moved the banner up and varied the sparks and armor speeds.
4. Added duel and tactics coverage for a cannon win, power cell victory, survival of the Sentinel on pilot defeat, mutual lethal damage, effect expiry and immediate restart. The simultaneous blast initially washed out the center of the image. Reduced the cell sphere opacity and brightness in combat/power_cell.gd and repeated the capture.
5. Godot 4.8 headless import and fixed 60 fps flight, duel and tactics tests passed. Godot Advanced script checks passed. In a live duel, positioned the Sentinel ahead with 20 armor, fired one pulse and pressed R during the burst. Both shields and aiming returned with no runtime errors.
6. Repeated the 1920 × 1080 cockpit finish on the M4 Pro with one warmup and four measured 60-frame runs. With a drone 18 m ahead and damage applied directly at the start of each sample, the new median was 8.330 ms and p95 was 8.612 ms. This measures a warmed finish only.
7. Inspected scripted cannon runs in all three views and saved [four stage 15 frames](progress_diary/index.html#finish), including simultaneous loss and restart. Playwright checked the 60 thumbnails, new 1080p images, navigation, viewer and layout at 1440 and 390 px. Updated README and PLAN.

**Next** — Proposed milestone 16, an optional clear daylight preset for comparison against blue hour.

## 25 December 2026 — Milestone 16, flipbook explosion

1. Preserved the uncommitted stage 15 changes. Reviewed Arnklit’s CC0 example at commit 27a378247e7689b6f276ba2f1a1cb2ef97de33bb and Unity’s original CC0 release. Copied the two unchanged PNGs and license. Inspected the 5 × 5 frame layout and initial ignition point.
2. Kept the stage 15 ring and flare on their original quad. Replaced only procedural fire and smoke with the requested flow-map interpolation on a smaller quad behind the sparks. Reused the 0.85 s burst clock, clamped the last tile and aligned the first ignition with the center of the drone.
3. Compared cockpit images at 58% and 69% maximum smoke opacity. The latter held up better over a bright warehouse pillar and retained a clear view of the fragments. Kept the 4.5 m quad and the fade during the last third of playback.
4. Compared a bright warehouse approach with the darker Express route in chase, first person and cockpit. Verified the textures match the upstream files byte for byte. Documented provenance, CC0 terms and shader adaptation in README.
5. Godot 4.8 headless import and fixed 60 fps flight, duel and tactics tests passed. Added checks for both shader textures and cleanup during restart. Godot Advanced script checks passed. In a separate live duel, set up a 20-armor Sentinel, fired a pulse and restarted during the burst without errors.
6. Repeated the 240-frame 1080p cockpit finish benchmark on the M4 Pro. Median was 8.437 ms and p95 was 9.203 ms, compared with 8.330 and 8.612 ms in stage 15. The editor also reported a running duel during this session, so background load may differ.
7. Added four [Express replay captures](progress_diary/index.html#flipbook). Verified the 64 thumbnails, full-size shots, navigation and viewer at desktop and phone widths with Playwright.

**Next** — Proposed milestone 17, clear daylight as an alternative to blue hour.

## 25 December 2026 — Milestone 17, larger fire and smoke

1. Increased the Plume quad in combat/sentinel_burst.tscn from 4.5 × 4.5 m to 9 × 9 m. Left the 0.85-second animation, ignition alignment, opacity, sparks, shockwave and debris unchanged.
2. Godot 4.8 headless import and fixed 60 fps flight, duel and tactics tests passed. Checked all three cameras on the same Express route. Fired the final shot and restarted during the burst in a live Godot Advanced duel with no runtime errors.
3. Repeated the 240-frame 1080p cockpit finish benchmark on the M4 Pro. Median was 8.337 ms and p95 was 8.621 ms. Saved four [stage 17 frames](progress_diary/index.html#plume) matching stage 16. Playwright checked the 68 thumbnails, new 1080p images, navigation and viewer at desktop and phone widths.

**Next** — Proposed milestone 18, optional clear daylight.

## 25 December 2026 — Milestone 18, shared flight HUD

1. Started from clean commit 2fad07d. Moved the proposed clear daylight preset to milestone 19. Reviewed the cockpit projection, HUD signals and camera FOV. The original chase route through the eastern ruins measured 8.330 ms median and 8.620 ms p95 over 468 intervals at 1080p.
2. Extracted shared telemetry, projected gauges and the miniature into ui/flight_display.gd. Kept the physical shell, glass geometry and rain in ui/cockpit.gd. First rendered runs showed glare on the digits and a close first-person compass. Adjusted the flat gauge diameter using the projected cockpit size, added a soft adaptive backing and lowered the first-person tape.
3. Shared the amber reticle, radar and shield signals in ui/instruments.gd and combat/duel_hud.gd. Removed the redundant player bars. First person uses a 1.4× projected Manta. Chase shows a short shield sweep on the real wings with the compass below. Adjusted the flat gauge diameter to 405 design pixels, 1.5× the equivalent circular diameter of the curved lens at 1080p.
4. Added flight and duel assertions for view switching, projection sizing, damage and reset, and gauge stability near walls. The first fixed-scale assertion failed on Godot’s 1920 × 1920 headless canvas. Corrected it to compare the projected size in 1080p design units and checked 4:3, 16:9 and ultrawide renders. The chase camera widened to 90.4° near the wall while the instruments stayed anchored.
5. Godot 4.8 headless import, flight, duel and tactics tests passed. Godot Advanced validated all seven changed scripts. Flew a live duel, cycled V through all three views and reset without errors. Repeated the 1080p eastern ruins chase benchmark on the M4 Pro over 468 intervals. Median was 8.326 ms and p95 was 8.671 ms.
6. Saved six [stage 18 frames](progress_diary/index.html#shared-hud) and updated README and PLAN. Playwright verified the 74 thumbnails, new 1080p images, navigation, viewer and page widths at 1440 and 390 px.

**Next** — Proposed milestone 19, optional clear daylight.

## 25 December 2026 — Milestone 19, closer chase camera

1. Preserved the uncommitted shared HUD. Reduced the trailing distance from 8.45 m to 6.55 m and camera height from 3.65 m to 2.85 m to keep the viewing angle similar. Left the 70° field of view and pilot cameras unchanged.
2. The first replay brought the camera almost overhead when a Sentinel passed underneath. Set the final offset to 6.35 m behind and 3.95 m above the ship. The camera clears the drone on the warehouse approach with the existing collision checks. Added a regression test for that pass.
3. Godot 4.8 headless import, flight, duel and tactics tests passed. Godot Advanced validated both scripts and ran a live duel without errors. Compared the approach against stage 18 and checked the shield hit, full-speed turn, platform jump, landing and wall retraction in rendered flight.
4. Saved four [stage 19 frames](progress_diary/index.html#chase-close) and updated README and PLAN. Playwright checked the thumbnails, new 1080p images, navigation and viewer at 1440 and 390 px.

**Next** — Proposed milestone 20, optional clear daylight.

## 25 December 2026 — Milestone 20, lower chase view

1. Moved the camera 1.30 m down and 0.50 m forward from stage 19 in vehicles/flight.gd. Matched its clearance mask to the craft’s solid obstacles so the passing Sentinel cannot force an overhead view at this height.
2. Replayed the B / 01 route at 60 fps. The lower view kept the target visible and the wings clear of both gauges. The engines came close to the compass when reversing against the wall, so the next check is the field of view during retraction.
3. Adjusted the chase pitch and widened the view earlier during wall retraction. The same wall replay now reached 84.3° with a gap between the engines and compass. Normal flight stays at 70°. Checked the approach, drone pass, sustained banking, jump and landing again.
4. Godot 4.8 headless import and the flight, duel and tactics tests passed. Godot Advanced validated vehicles/flight.gd and a live warehouse approach ran without errors.
5. Updated README and PLAN and saved four [stage 20 frames](progress_diary/index.html#low-chase). Playwright verified the thumbnails, 1080p captures, navigation and viewer at 1440 and 390 px.

**Next** — Proposed milestone 21, optional clear daylight.

## 25 December 2026 — Milestone 21, shield dial

1. Removed the four segments under the player shield percentage in ui/flight_display.gd. Centered the label and percentage as a pair. Kept the shared circular gauge, shield colors and separate Sentinel meter.
2. Godot 4.8 headless import and flight, duel and tactics tests passed. Godot Advanced validated the script and ran the duel without errors. Replayed the B / 01 route in all three views and inspected the dial at 100% and 75% charge.
3. Saved four [stage 21 frames](progress_diary/index.html#shield-dial) and updated README and PLAN. Playwright checked the thumbnails, full-size captures, navigation and viewer at 1440 and 390 px.

**Next** — Proposed milestone 22, optional clear daylight.

## 25 December 2026 — Arena and combat HUD roadmap

1. Compared the stage 21 warehouse approach and stage 20 exit turn with Blue hour and Clear skies. Identified the repeated gates, flat building fronts, road surfaces and lighting as priorities for the arena redesign.
2. Checked ui/instruments.gd, combat/duel_hud.gd and combat/duel.gd. The current map uses district coordinates and the duel tracks one Sentinel shield value. Planned a heading-relative forward radar and separate shield indicators above visible drones, including a two-drone test.
3. Updated PLAN.md with milestones 22–26. Proposed a separate Clear skies layout and kept the existing Blue hour district available. This was a planning change only. No gameplay or assets changed.

**Next** — Record the existing B / 01 route and block out its redesigned boulevard and warehouse for milestone 22.

## 25 December 2026 — Arena elevation

1. Reviewed floor contact and jumping in vehicles/flight.gd and the deck and clearance checks in tests/flight_test.gd. Existing tests cover jumps and landings on level surfaces.
2. Updated PLAN.md to test rolling terrain and hover response in the first blockout. Added a banked bend, sloping ruins and daylight ramps as later design options. Planning only. Terrain and flight physics are unchanged.

**Next** — Compare the B / 01 approach with Blue hour, then prototype the crest, descent and lower loading lane in milestone 22.

## 25 December 2026 — Title screen roadmap

1. Added milestones 27 and 28 to PLAN.md. Compare garage and open pit stop concepts with the full menu visible before building the 3D bay and 2D interface.
2. Included a visible Manta, controls guide, pilot name entry, level previews, launch and return flow. Both concept art and implementation remain planned.

**Next** — Continue with the milestone 22 arena blockout.

## 25 December 2026 — Milestone 22, boulevard and warehouse

1. Compared the Blue hour reference to B / 01, recorded the original approach, interior and exit in the live duel, and ran tests/approach_benchmark.gd at 1920 × 1080 with --disable-vsync --fixed-fps 60. The M4 Pro baseline over 468 intervals was 8.332 ms median and 8.632 ms p95.
2. Built the rolling road in arenas/boulevard_road.gd with one shared mesh for rendering and Jolt collision. Blocked out an elevated crossing, a canopy and two warehouse lanes in district.gd. Moved the shield pad onto the lower lane, narrowed its ring to the flat area and tuned floor contact and hull pitch.
3. The first blockout trapped the Sentinel on a divider and changed its opening volley. Shifted the divider away from spawn and raised patrol height to clear the crest. Corrected the deck indicator and adjusted the deck drop test to use the sunken lane. The original flight, duel and tactics suites passed again. Rendered both routes in all three views before detailing. Added checks for contact, pitch and height in both directions at 220 km/h in each view and 54 km/h in chase. All passed.
4. Started the art pass with overhead steelwork, a damaged doorway, a traveling crane, a service canopy and local warehouse haze lit by three spotlights. Next check is the rendered approach and lighting cost.
5. The first lit replay washed out the cell and far exit. Reduced dust density, tightened the light cones and reduced haze from the fill lights. Added clerestory panes, trusses, a buckled beam and worn road paint on the actual terrain. Revised the pavement shader to vary roughness and normal distortion across puddles.
6. Added low spray on wet pavement and softened the droplets after they competed with the compass in chase view. Updated the north-up map to match the two openings, corrected the concrete mapping and added a jump test from the crest through the breach.
7. The first soft spray appeared as large bright spots. Narrowed the mist and lowered its opacity. Godot 4.8 headless import and flight, duel and tactics tests passed on the final build. Godot Advanced validated seven scripts, flew the duel and reset it without errors. Repeated the original 1080p benchmark on the M4 Pro with 468 intervals. Median was 8.329 ms and p95 was 8.656 ms.
8. Saved ten [stage 22 captures](progress_diary/index.html#boulevard) with matched approach, interior and exit comparisons. Playwright checked thumbnails, 1080p images, navigation, enlarged views and page widths at 1440 and 390 px. Updated README and PLAN. The playable pass still needs more varied skyline silhouettes, signs, chipped masonry, richer wet reflections and more distinct shafts of light to reach the concept art. These remain in milestone 25.

**Next** — Milestone 23, a short-range forward radar for both practice and duel.

## 25 December 2026 — Environment rendering priorities

1. Checked the stage 22 shaders, weather controller and environment settings. The road uses a fixed wetness pattern and spray depends on motion and height. Rain already responds to overhead cover. Glow, reflections and local haze are active.
2. Revised PLAN.md and the [rendering targets](README.md#environment-rendering-targets). Milestones 23–26 cover matched concept studies, detailed modular architecture and PBR materials, a playable dry and rainy B / 01 route with post-processing, then district expansion. Radar, drone shields, daylight and the title screen move to milestones 27–31.
3. Recorded material references, local wetting and drying, particle behavior, bloom, color grading, selective depth of field and adjustable motion blur. This revision changes documentation only.

**Next** — Milestone 23. Compare the same B / 01 approach in dry weather and rain with the camera, geometry and time of day held constant.

## 25 December 2026 — Milestone 23, open arena studies

1. Compared the first rooftop, pursuit, Blue hour and Armored Manta concepts with the playable warehouse. The 192 × 288 m district spans just 4.7 seconds along its long axis at 220 km/h. The early compositions leave much more skyline visible beyond low cover.
2. Created [five studies](art_concept/index.html#rain-market) with built-in OpenAI Image Generation. Added Rain Market, Ironworks, Sunspire, Launch Tide and Leviathan Terminal to the offline archive. Saved the [prompt set](art_concept/arena_prompts.md). The settings are options for exploration.
3. Started an optional terminal duel in combat/terminal.tscn at 768 × 1,152 m. Kept B / 01 as the default. Added a 4 m cell size for terminal pursuit and map positions so the grid size stays constant. A first edit failed to parse and left the new scene without the shared cell size. Corrected the edit and verified the scene loads.
4. Tested the initial geometry with tests/terminal_test.gd. Full-speed passes through all three lanes in each camera, a pursuit around the landing support, defeat, victory and reset passed before the landmark pass.
5. Added a 494 m moored freighter with six engines and three pairs of piers, a drive-through assembly hall, edge tanks, a distant city and a marked apron. The first chase view started too close to see the ship. Moved the start farther back and thinned the distant skyline for a clearer horizon.
6. Verified the final blockout by running Godot 4.8 headless import and the flight, duel, tactics and terminal suites at 60 fixed fps. All passed. Godot Advanced validated six scripts and the live terminal duel ran through acceleration, view change and reset without errors.
7. Inspected full-speed rendered passes, saved four [terminal diary images](progress_diary/index.html#terminal), and updated README and PLAN. Playwright checked all 16 concept images, the five new full-size links and the diary viewer at 1440 and 390 px. The terminal is a flat scale prototype. The material and rolling terrain studies are still open.

**Next** — Continue milestone 23 with matched dry and rainy studies of a larger industrial waterfront approach. Keep the main B / 01 duel available for comparison.

## 25 December 2026 — Terminal editor loading

1. Reproduced an empty viewport in the open Godot editor. Its output showed a compile failure at arenas/terminal.gd line 13 on the inherited cell_metres field. Fresh Godot processes could load the scene, which explains why the runtime tests missed this.
2. Extracted the shared procedural geometry and navigation settings into arenas/arena_base.gd. Terminal and the original district now inherit independently. The terminal passes its 4 m cell size to the base constructor.
3. Passed the headless import, six script checks and the flight, duel, tactics and terminal tests. Reloaded the project in Godot 4.8 and confirmed that [Terminal](arenas/terminal/terminal.tscn) renders in the editor with 28 mapped obstacles, 4 m grid cells and its own fog settings. The editor reported zero errors and warnings.
4. Could not confirm an F6 launch through desktop automation. Ran the scene through Godot Advanced and accelerated to 129 km/h with no runtime errors. Stopped the test and left the Terminal tab open.

## 25 December 2026 — Independent arenas and Industrial Waterfront studies

1. Confirmed checkpoint `0bb5907` on main. Recorded the decision to stay on the current branch in AGENTS.md. Inspected scene and script references before moving files. Closed the saved Terminal tab before relocating it.
2. Created [shared flight](arenas/shared/flight_base.tscn) and [duel](arenas/shared/duel_base.tscn) templates. Moved the playable scenes, generators, arena-specific shaders, tests and benchmark to the district and terminal folders, preserving existing UIDs. The HUD asks the active arena for map details. Each arena defines its own road markings over the common asphalt shader. Updated the main scene and documented the new paths.
3. Fixed a stale weather resource path found on first import. The tactics test then caught an early shield pickup difference. Compared the running checkpoint with the new scene in a temporary project. The old pad used its script default of 6 m although the scene listed 4 m before assigning the script. Set 6 m explicitly and added a regression check.
4. Passed Godot 4.8 headless import, six script checks and the flight, duel, tactics and terminal tests at fixed 60 fps. Imported and launched two fresh copies containing only shared resources and one arena each, selecting Terminal as main in its copy. All tests passed independently. Checked flight in the three playable scenes through Godot Advanced and stopped each run.
5. The open editor showed plain pavement after the shader move and marked Terminal modified. Left that tab untouched. A clean headless editor copy confirmed the Terminal mesh loaded its local pavement shader and grain texture. The graphical game showed the wet surface and lane markings correctly. Save any local edits before reloading the project if the preview remains stale.
6. Generated [studies 17–21](art_concept/index.html#waterfront-dry) using built-in OpenAI Image Generation. Combined Ironworks, Rain Market and Leviathan. Edited the dry view for rain and used that result to guide the hall, high flank and detail sheet. Archived [the prompts](art_concept/arena_prompts.md), added the comparison slider and recorded geometry, material and decal decisions in the [arena brief](arenas/industrial_waterfront/README.md).
7. Captured the weather comparison and elevated route from the gallery for [diary entry 23b](progress_diary/index.html#waterfront). Playwright verified the images, five full-resolution links, comparison controls and diary viewer at 1440 and 390 px. Checked local links, arena dependencies and Git whitespace.

**Next** — Milestone 24. Block out the three routes in arenas/industrial_waterfront and test pursuit, sightlines and ridge clearance before building a detailed crane bay. Industrial Waterfront is at concept stage.

## 25 December 2026 — Poly Haven MCP

Added the standalone server to the [recommended MCP servers](README.md#recommended-mcp-servers) alongside Blender MCP. Verified the upstream repository and capabilities, local README and plan link targets, and `git diff --check`. Milestone 24 remains next.

## 25 December 2026 — Offline gallery HTML

1. Added explicit head and body tags in the [concept archive](art_concept/index.html) and [progress diary](progress_diary/index.html). Replaced the diary viewer’s source-less image tag with a reusable JavaScript image. Checked tag nesting, unique IDs and coverage of all 123 PNGs.
2. macOS blocked Chromium in the sandbox. Reran Playwright outside it at 1440 and 390 px. All 254 links and fragment targets resolved. Images, alt text, captions, navigation, horizontal fit, full-resolution viewing, weather controls and diary keyboard wraparound passed. No page errors. Ran `git diff --check`. Milestone 24 remains next.

## 25 December 2026 — Industrial Waterfront route blockout

1. Built waterfront.tscn, waterfront.gd and a local pavement shader in arenas/industrial_waterfront. Used the shared duel, a four-metre grid, a crane hall, a western ridge and an eastern quay. The district remains the default.
2. Added tests/waterfront_test.gd. An initial run expected passive lift at the summit. A physics trace showed continuous floor contact, so the test now uses the craft’s hop action. Godot 4.8 headless import and the fixed 60 fps route suite passed in all three views, including the quay turn, pursuit after braking, victory, defeat and reset.
3. Inspected moving Forward+ gameplay at 1920 × 1080. Replaced the window shader on the hall and containers with solid panels, outlined the cranes and added a mast and deck lights. Saved six [stage 24 captures](progress_diary/index.html#waterfront-flight) from three scripted passes in progress_diary/24_waterfront. They show the chase approach, first-person crest jump and cockpit side exit. The water and ship remain scenery outside the barrier.
4. Opened the scene in a separate graphical Godot editor using a clean temporary project with Waterfront alone. The fixed 60 fps Waterfront suite passed in that copy. A second clean project without Waterfront passed district flight, duel, tactics and Terminal tests. Final project import reported no warnings or errors. No shared gameplay or project settings changed.
5. Updated the route guide, README, PLAN and diary. Playwright caught 3 px of overflow at 390 px. Added optional breaks to the scene path. Both galleries passed at 1440 and 390 px, including all 262 links, images, captions, weather slider and enlarged viewer wraparound. Checked Markdown file links and Git whitespace. Next up is the first detailed structural bay and material samples.

## 25 December 2026 — Entrance crane bay

1. Resumed from clean checkpoint `5bb2aba`. Inspected the surface study and a separate Blender 5.3.1 factory scene. Generated a 32 m service bay, bolted splice plates, lamp assemblies and grated curb in the arena’s ignored art_source directory. Exported crane_bay.glb with eight surfaces. Godot reported an identity mesh transform and 2.46 × 28.002 × 32.09 m bounds including the upper bearings and rails.
2. Added a collision wrapper and procedural finish shader with seeded 1024 px noise. Placed the bay at the west entrance pier in waterfront.gd, replacing one placeholder lamp and upright. Initial Godot 4.8 headless import and startup passed.
3. Rendered the bay under white inspection lighting and the evening environment. The first pass showed unsupported braces, reversed numbering and noisy paint. Added crossbeams, corrected the 01 stencil and localized wear at bolts and plate edges. Regenerated the Blender and GLB files, reimported and compared matching views. Dedicated weld relief, decals and localized pooling remain future work.
4. Used tests/bay_benchmark.gd with Godot 4.8 Forward+ on Apple M4 Pro, 1920 × 1080, fixed 60 fps simulation and disabled VSync. A clean archive of 5bb2aba and the new build each ran one warmup plus 336 measured frames. Median / p95 frame intervals were 8.330 / 8.483 ms before and 8.338 / 8.584 ms after. These are single runs on one route.
5. Extended waterfront_test.gd with mesh scale, material count, collision face and one-metre hull clearance checks. Headless import, the three-view route suite and a fresh Waterfront-only copy passed. Opened the isolated scene in the graphical editor without reported errors. A clean copy excluding Waterfront passed flight, duel, tactics and Terminal tests.
6. Added six [24b diary frames](progress_diary/index.html#crane-bay) from the graphical build, including two full-speed gameplay frames and four fixed inspection shots. Playwright at 1440 and 390 px checked 270 links, images, navigation, comparison controls and viewer wraparound. Updated both READMEs and PLAN.md. Verified local Markdown file targets and Git whitespace. Next up is the crane and roof truss section above Bay 01.

## 25 December 2026 — Bay 01 overhead crane

1. Resumed clean checkpoint `4ecd019`. Inspected the crane hall concept, Blender factory scene, rail heights and original trolley. Shared the Blender primitives in art_source/bay_parts.py. Rebuilt crane_bay.glb in a temporary directory and verified byte equality with cmp. The overhead_crane generator exports an editable collection and joined six-surface GLB. Blender reported a thumbnail cache write error on the first export. The source and runtime files saved successfully.
2. Placed the crane and roof frame at Z = 224 m, replacing the entrance placeholder and one procedural truss. Kept the far crane intact. Added separate collision boxes and checked the 17.8 m hook height, 36 m roof line, alignment and full-speed jumps in three views. The initial headless suite passed. First renders showed low truss contrast at dusk. Adjusted the steel, end truck fit, joint weathering and work lighting.
3. Reopened the final overhead_crane.blend in Blender 5.3.1 and confirmed the dedicated collection with 398 editable objects despite the thumbnail cache warning. The Godot 4.8 headless import passed. A clean Waterfront-only project passed the full test suite and opened in a separate graphical editor without reported errors. A clean copy excluding Waterfront passed flight, duel, tactics and Terminal tests.
4. Compared tests/bay_benchmark.gd at 1920 × 1080 on Apple M4 Pro, Forward+, fixed 60 fps simulation and disabled VSync. In 336 measured frames after warmup, median / p95 intervals were 8.333 / 8.618 ms at 4ecd019 and 8.337 / 8.609 ms after the lighting and geometry changes. Single runs on this route showed little difference.
5. Added six [24c diary captures](progress_diary/index.html#overhead-crane) from the running scene, including chase and cockpit passes plus four inspection frames. Playwright checked both galleries at 1440 and 390 px, including 278 links, images, navigation, enlarged views and weather controls. Updated both READMEs and PLAN.md. Checked local Markdown paths and Git whitespace. Next up is the Bay 01 curb and drain material pass.

## 25 December 2026 — Commit message preference

Recorded the request in AGENTS.md to propose a Git commit message after each finished step. Checked local links and Git whitespace. The planned curb and drain work remains next.

## 25 December 2026 — Bay 01 curb and drain

1. Resumed from clean checkpoint `f64a23d`. Reviewed the surface reference and inspected a fresh Blender factory scene. The old grate stood about 20 cm high. Rebuilt it with a lower bed, steel frames, anchor bolts and 62 mm high bars. Cut corner facets on eight concrete slabs and removed the separate solid paint strips. Blender reported a thumbnail cache write error but exported the editable collection and GLB.
2. Added an arena-local curb shader for aggregate relief, stripe wear, steel corrosion and damp concrete. The Waterfront pavement supplies a local wetness mask through an optional shared shader hook. The Jolt collision shape is unchanged. Initial Godot 4.8 import and the nine-surface mesh inspection passed.
3. Reopened crane_bay.blend in Blender 5.3.1, checked the cut vertices and confirmed 690 editable objects. The first inspection showed speckled rust. Reduced its contrast and added localized cyan lamp lighting. Rendered matching close views and 220 km/h passes under neutral and evening lighting. Added six [24d frames](progress_diary/index.html#curb) to the diary.
4. Extended tests/waterfront_test.gd to verify the two curb surfaces, shader selection, 62 mm grate profile and width inside the collision box. Godot 4.8 headless import and Waterfront tests passed in the working project and in a Waterfront-only copy. Opened the isolated scene in the editor. Both older arenas launched graphically without shader errors. Flight, duel, tactics and Terminal tests passed in a separate clean copy containing the updated shared code and no Waterfront.
5. Compared the same 1920 × 1080 Forward+ benchmark on Apple M4 Pro with VSync disabled, fixed 60 fps simulation and 336 samples after warmup. Median / p95 times were 8.333 / 8.487 ms on f64a23d and 8.335 / 8.603 ms after the changes. Single runs on one path.
6. Updated both READMEs and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 286 links, images, enlarged views and comparison controls. Checked Markdown file paths and Git whitespace. Next up are weld relief, corrosion streaks and lamp finishes.

## 25 December 2026 — Bay 01 welds and lamp finishes

1. Started from clean `90a4424`. Reviewed the surface reference and inspected the Blender factory scene. Added separate WeldSteel and LampPolymer slots to the bay generator and adjusted the exposed weld profile. Blender reported a thumbnail cache write error. Reopened the saved collection and checked all 690 objects were present, including the weld, housing and diffuser assignments. The GLB imported with eleven surfaces and unchanged bounds.
2. Added an arena-local weld shader, bolt runoff in the bay finish, and a lamp shader with separate polymer and diffuser settings. The first neutral and evening captures exposed stretched marks on housing end faces and overly regular weld bands. Switched to face-based projection, changed the scuff scale, varied bead spacing and tapered the rust below each bolt row.
3. Extended the Waterfront suite to check all three material assignments, the diffuser switch and unmodified overhead marker emission. Godot 4.8 headless import and fixed 60 fps tests passed in the project and a Waterfront-only copy. The isolated scene opened in the graphical editor without reported errors. A clean project excluding Waterfront passed flight, duel, tactics and Terminal tests.
4. Saved six [24e diary captures](progress_diary/index.html#bay-finishes) from Godot, including four inspection views and two 220 km/h first-person passes. The matched Apple M4 Pro Forward+ benchmark at 1920 × 1080 with VSync disabled and 336 samples after warmup measured median / p95 frame intervals of 8.331 / 8.619 ms on 90a4424 and 8.335 / 8.631 ms after this pass. These are single runs on one route.
5. Updated both READMEs and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 294 links, images, navigation, enlarged viewing and comparison controls. Checked local Markdown paths and Git whitespace. Next up are reusable concrete and painted steel materials.

## 25 December 2026 — Bay 01 reusable PBR materials

1. Resumed from clean checkpoint `8b90b62`. Previewed Poly Haven surfaces and selected Concrete Wall 006 and Rusty Metal 02. Checked download sizes, downloaded 2K diffuse, OpenGL normal and packed ARM JPEGs to the configured library, and verified all six with Poly Haven MCP. Copied the source maps into the arena and enabled mipmaps and VRAM compression.
2. Added concrete and painted steel ShaderMaterial presets and a shared local projection include. The bay wrapper duplicates presets to apply its stripe, moisture and corrosion patterns. The original procedural finishes remain available by clearing the corresponding slot before loading the scene. The first Godot 4.8 headless import passed.
3. The first render showed nearly black surfaces. Corrected the preset tint type from Vector3 to Color. Reduced broad rust contrast, retained bolt runoff and varied the concrete offsets at slab joints. Replayed 8b90b62 and the updated scene in Godot 4.8 Forward+ with matching neutral and evening cameras and 220 km/h flight paths. Saved six [24f comparison frames](progress_diary/index.html#pbr). Repeating patterns on larger installations still need checking.
4. Added tests for 2K map sharing, tint, scale, preset isolation and separate crane and column wear settings. The existing curb assertion caught a missing explicit false value on the concrete drain parameter. Set it in the preset. The headless import and full Waterfront suite then passed in the working project and a fresh Waterfront-only copy. Opened the isolated scene in the graphical editor and retained its finalized texture import flags. District flight, duel, tactics and Terminal tests passed without Waterfront.
5. The single 1920 × 1080 benchmark on Apple M4 Pro with VSync disabled and 336 samples after warmup measured median / p95 frame intervals of 8.331 / 8.642 ms at 8b90b62 and 8.330 / 8.628 ms with the mapped materials. Updated the plan, arena and project READMEs and [material source and license record](arenas/industrial_waterfront/materials/README.md). Playwright checked both galleries at 1440 and 390 px, including 301 links, images, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next up are light and sign emission masks.

## 26 December 2026 — Bay 01 emission masks

1. Continued on main with the preceding PBR changes still uncommitted. Inspected the Blender factory scene. Updated the bay generator to assign normalized UVs to each lamp lens and numeral segment before joining the mesh. The thumbnail cache warning recurred. Reopened the editable collection and verified the emission UV layers. Godot 4.8 imported the eleven-surface GLB.
2. Added a reusable UV mask shader and two presets for cyan lamps and warm-white numerals. Kept the polymer scuffs separate. The overhead marker retains its own material.
3. Close-ups showed overlapping numeral corners. Shortened the vertical segments and adjusted the horizontal ends. Reopened the final Blender source and verified 18 individually mapped strips across 690 objects. Inspected both lighting setups and three 220 km/h passes with the shield pad in view. Saved six [24g frames](progress_diary/index.html#emission).
4. Added UV range, mask, tint and intensity checks to the arena suite. Godot 4.8 headless import passed. The Waterfront-only test suite and isolated graphical editor check passed. A clean project without Waterfront passed district flight, duel, tactics and Terminal tests.
5. The first 1080p Forward+ run measured 7.263 ms median and 11.099 ms p95. Alternated the previous PBR copy and final build twice on the same Apple M4 Pro route with VSync disabled, 336 samples each after warmup. Previous median / p95 intervals were 7.842 / 11.028 and 7.635 / 11.539 ms. New runs measured 8.003 / 11.101 and 6.993 / 11.600 ms. Both builds showed variability. The limited sample does not establish a performance improvement.
6. Updated the material guide, arena and project READMEs and PLAN.md. Playwright verified both galleries at 1440 and 390 px, including 308 links, images, enlarged views and weather comparison controls. Checked local Markdown paths and Git whitespace. Milestone 24 is complete for the first bay. Next is milestone 25’s rolling approach and multi-bay comparison.

## 26 December 2026 — Rolling south approach

1. Started on clean main at 88d4b12. Extracted the district mesh and collision builder into arenas/shared/rolling_road.gd. Kept each height profile local. Replaced the Waterfront floor box with the sampled road. Left the west run-up, hall and outer 160 m of the south apron flat.
2. Extended waterfront_test.gd to fly from spawn depth, jump into the hall and turn from quay to hall in all three views. Ran Godot 4.8 with --headless --path . --import and the route suite at --fixed-fps 60. The first graphical passes showed ALT stuck at zero below street level. Removed the clamp in ui/flight_display.gd, added regression checks and recaptured both dips.
3. Compared district/duel.tscn and industrial_waterfront/waterfront.tscn at 220 km/h in Forward+ in all three views. At the same 1.65 m crest height, the distance to the entrance rose from 27 to 56 m. The south dip hides the landing surface but leaves the roof in view. The chase jump landed at Z 247.48 before the hook at Z 224. Saved six 1080p [stage 25 frames](progress_diary/index.html#approach) in progress_diary/25_approach.
4. Isolated imports and tests passed with Waterfront alone and with only district and Terminal. Checked the Waterfront scene in a separate graphical editor. Flight, tactics, duel, Terminal and Waterfront checks passed, including pursuit, restart and outcomes. Adjusted bay_benchmark.gd to start at pavement height. One 1080p run on Apple M4 Pro with VSync off measured 8.270 ms median and 8.771 ms p95 over 336 samples. The route now starts on a slope, so the prior flat run is not a matched baseline.
5. Updated both READMEs and PLAN.md. Playwright checked 22 concept and 150 diary images, 315 links, enlarged views and comparison controls at 1440 and 390 px. Checked local Markdown paths and Git whitespace. Next is the multi-bay repetition and visibility check. Only Bay 01 is detailed so far.

## 26 December 2026 — Numbered Waterfront bays

1. Started on clean main at fadb54c. Updated art_source/crane_bay.py to inset the end posts and encode sign segment masks in UV2. Rebuilt crane_bay.blend and crane_bay.glb with Blender 5.3.1 in a checked factory scene. The thumbnail cache write failed again. Reopened the saved source and verified 26 masked segments. The export retained eleven surfaces.
2. Updated crane_bay.gd and materials/light_strip.gdshader to select each number on a shared mesh. Placed four 32 m modules in waterfront.gd, removed overlapping blockout lights and columns and extended the drain in waterfront.gdshader. Teal paint and blue light mark Bay 04 while the pad itself indicates availability.
3. Inspected both signs per module in neutral and evening light. The repeating frames remain visible, with the crane and color change distinguishing the ends. Ran six Forward+ passes at 220 km/h from X −32, Z 268, starting at 50% shields. All reached 100%. Added six 1080p [stage 25a frames](progress_diary/index.html#bay-row) under progress_diary/25_bays.
4. Extended tests/waterfront_test.gd with sign masks, shared mesh, wall collision, close pass and recharge checks. Godot 4.8 --headless --path . --import and the suite at --fixed-fps 60 passed. The isolated Waterfront editor and test passed. District flight, duel, tactics and Terminal tests passed without Waterfront.
5. Compared bay_benchmark.gd at 1080p, fixed 60 physics steps and VSync disabled on Apple M4 Pro, 336 samples per build. One bay measured 4.330 ms median and 8.674 ms p95. Four bays measured 4.833 and 8.524 ms. This single comparison covers the original entrance route ending near Z 181, not a full traversal of all four bays.
6. Updated the project, arena and material guides and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 322 links, 178 images, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next is a dry baseline and shelter-aware wetting and drying.

## 26 December 2026 — Waterfront rain and drying

1. Started on clean main at 26ead44. Reused the T action in shared/weather.gd. Added industrial_waterfront/wetness.gd with a one-metre exposure and retention map derived from the roof footprints and approach profile. Split the roof around a 32 × 20 m gap between trusses and gave the high viaduct matching overhead collision. The runoff channel is an approximation.
2. Connected water levels to the shared wetness include, Waterfront pavement and curb, concrete and speed-dependent spray. Other arenas retain their previous defaults. Tested dry starts, gradual wetting, the drain, both depressions, sheltered pad, opening, spray and drying in waterfront_test.gd. Godot 4.8 --headless --path . --import passed. Isolated Waterfront tests and editor load passed. District flight, duel, tactics and Terminal tests passed without Waterfront.
3. Inspected matched 220 km/h Forward+ runs at X −32. Advanced the water timers between runs for saturated and drying conditions. The crest dried before the dip. The pad stayed dry with rain enabled. Saved eight 1080p [stage 25b frames](progress_diary/index.html#wetness) in progress_diary/25_wetness.
4. Added the --rain option to tests/bay_benchmark.gd. On Apple M4 Pro at 1080p with --fixed-fps 60 --disable-vsync, the same entrance route measured 7.748 ms median and 10.948 ms p95 dry, 5.547 and 10.749 ms rainy. Each sample used 336 frames after warmup. One pair cannot establish a speed difference.
5. Updated both READMEs and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 331 links, 186 images, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next are rain impacts, ripples and hover-height response.

## 26 December 2026 — Rain impacts and jump spray

1. Started on clean main at e0f9854. Updated waterfront.gd and wetness.gd to pass the shower state to both pavement materials. Added staggered impact highlights and expanding wave normals in waterfront.gdshader and the local wetness path of shared/pavement.gdshaderinc. The shader uses direct exposure and wetness, with distance filtering. Individual rings are independent of the falling particles.
2. Updated shared/weather.gd to measure the local surface below the exhaust on wet routes. Spray fades between 2.6 and 5 m and stays near the ground during jumps. Other arenas retain the original behavior. The recorded jump went from nearly full emission to 0.32 at takeoff, zero at the apex and 0.99 after landing.
3. Checked the entrance, dip and central roof opening in Forward+ at 1080p. Captured a close pair seven frames apart, a 220 km/h jump and cockpit passes through the opening and past the pad. The cockpit glass cleared under cover. After advancing the drying timer by 17 seconds, the dip still produced partial spray. Saved ten [stage 25c frames](progress_diary/index.html#ripples) in progress_diary/25_ripples.
4. Extended waterfront_test.gd with material state, full-speed windshield, spray and drying checks. Godot 4.8 headless import and fixed 60 fps tests passed. Verified the scene in an isolated graphical editor and ran the Waterfront-only suite. District flight, duel, tactics and Terminal tests passed without Waterfront.
5. Compared the previous and current rainy builds in previous/current/current/previous order. Ran bay_benchmark.gd -- --rain at 1080p on Apple M4 Pro with VSync disabled, 336 samples per run after warmup. Previous median / p95 times were 7.936 / 9.054 and 7.796 / 9.981 ms. Current times were 6.778 / 9.769 and 6.635 / 10.895 ms. The median fell while the slower frames took longer. Two pairs do not establish a performance trend.
6. Updated the route guide, README and PLAN.md. Playwright verified both galleries at 1440 and 390 px, including 342 links, 196 images, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next are vent steam and interior dust.

## 26 December 2026 — Service vents and work lights

1. Started on clean main at cffeda8. Added hall_air.gd, mist.gdshader and shaft.gdshader under industrial_waterfront and instantiated HallAir in waterfront.gd. Two steam emitters use the louvres at Bays 01 and 02. Three groups of dust motes drift in local light cones. Kept global volumetric fog disabled.
2. While arranging the visibility pass, found that combat/duel.gd removed bolts outside a 200 m sphere around the world origin. Changed the shared range check to measure from launch and capped the last ray at the remaining distance. Added a 36 m hit outside that sphere, a 200 m miss and particle placement checks to waterfront_test.gd. The hit removed 25 shields.
3. Inspected motion in Godot 4.8 Forward+ and recorded dry and rainy passes in chase, first person and cockpit. The initial centered launch overlapped the drone in projection. Replayed with the Sentinel offset at X −43 and a scripted bolt launch. The bolt passes near the left cockpit dial. The drone, exit and pad remained visible. Saved eight 1080p [stage 25d frames](progress_diary/index.html#hall-air) in progress_diary/25_hall_air.
4. Godot --headless --path . --import and the fixed 60 fps Waterfront suite passed. Loaded the scene in an isolated graphical editor. The standalone Waterfront test passed, as did district flight, duel, tactics and Terminal tests in a copy without Waterfront.
5. Compared the same 1080p bay_benchmark.gd route on Apple M4 Pro with VSync disabled. A temporary benchmark copy removed HallAir before warmup for the control. Measured 336 samples per run. Dry median / p95 went from 5.922 / 10.582 ms to 5.308 / 11.017 ms. Rain went from 6.096 / 9.387 ms to 5.586 / 9.704 ms. One pair per condition cannot establish a performance trend.
6. Updated the route guide, README and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 351 links, 204 images, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next is Waterfront lighting and reflections.

## 26 December 2026 — Waterfront lighting and reflections

1. Started on clean main at ebfb164. Recorded dry and rainy 1080p passes at X −32 starting at Z 296, with the Sentinel staged at X −43, Z 210 and a scripted bolt launch. The baseline amber marker crossed the speed dial. The first blue marker still lit the dial too strongly. Reduced its emission and spill, reduced glow, raised the glow threshold and adjusted contrast and saturation in the Waterfront environment copy.
2. Updated waterfront.gd and waterfront.tscn with blue gate lamps, warmer crane lights, lighter distance fog, 64 screen-space reflection steps and a cooldown-aware pad light. The local wetness branch of shared/pavement.gdshaderinc uses nonmetallic asphalt and smoother normals as water accumulates. District and Terminal retain their finish.
3. Inspected dry and rainy passes at 220 km/h in chase, first person and cockpit. Replayed the pad approach at the same position before and after a recharge from 50% to 100%. The light went out with the rings. Added cooldown and recovery checks to waterfront_test.gd. Saved eight 1080p [stage 25e frames](progress_diary/index.html#hall-lighting) under progress_diary/25_lighting.
4. Godot 4.8 headless import and fixed 60 fps Waterfront checks passed. Verified an isolated graphical editor load and standalone Waterfront suite. District flight, duel, tactics and Terminal tests passed in a copy without Waterfront.
5. Compared bay_benchmark.gd in previous/current/current/previous order per weather setting at 1080p on Apple M4 Pro, VSync off, 336 samples per run. Dry median / p95 in ms went from 5.216 / 9.977 and 7.078 / 10.677 to 7.930 / 9.639 and 5.509 / 10.176. Rain went from 5.821 / 10.083 and 6.017 / 10.209 to 5.274 / 10.130 and 5.837 / 10.056. All revised p95 values met the 16.7 ms target on this route. Medians varied between repeats.
6. Updated the project and route guides and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 360 links, 212 images, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next are deliberate focus shots and optional motion blur.

## 26 December 2026 — Camera focus and flight blur

1. Started on clean main at d3f1ac3. Added cycle_motion_blur on M in project.godot. Only Waterfront consumes it. Added the FlightBlur node, flight_blur.gd and flight_blur.gdshader. Off is the default. Low and High use projected craft travel and sampled depth, with a central exclusion, a 14 px cap and a draw priority before the windshield and instruments. This approximation omits independent object motion and camera rotation.
2. Added tests/focus_study.gd. Fixed a type inference error in the first run by typing the loop variables. Ran the graphical script at 1920 × 1080 and 60 fixed fps. The curb and column stayed sharp while the pad lost definition with far blur, so the flight camera remains unchanged.
3. Replayed a scripted Sentinel shot and a separate jump in three views in rain. The first High chase jump differed in position while a second graphical job ran. Repeated the pass in isolation and confirmed matching apex and descent positions for Off, Low and High. Verified the physical M event cycles the levels. Saved ten 1080p [stage 25f frames](progress_diary/index.html#focus) in progress_diary/25_focus.
4. Added Input Map, speed threshold, strength, view and reset checks to waterfront_test.gd. An initial passing headless run logged a Jolt job capacity warning. It did not recur on the final runs. Godot 4.8 headless import and fixed 60 fps tests passed. Checked a standalone Waterfront import, test and graphical editor load. District flight, duel, tactics and Terminal tests passed with Waterfront removed.
5. Added --blur to bay_benchmark.gd. Ran Off/High/High/Off per weather at 1080p on Apple M4 Pro, VSync disabled, 336 samples per run. Dry median / p95 in ms were 5.570 / 10.295, 8.019 / 9.155, 6.835 / 10.502, 5.595 / 10.649. Rain measured 6.707 / 10.602, 5.367 / 10.267, 7.207 / 9.538, 5.855 / 10.620. The dry median rose on High. All p95 times met the 16.7 ms route target.
6. Updated the project and arena guides and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 371 links, 222 images, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next is the matched weather sequence and comparison with stage 22.

## 26 December 2026 — Matched Waterfront weather runs

1. Started on clean main at fda27f3. Reviewed the stage 22 crest, hall and exit and Waterfront studies 17–21. Added tests/weather_run.gd in Industrial Waterfront. Replayed dry, saturated and drying conditions on the same chase line at X −32. Saved 12 [stage 25g captures](progress_diary/index.html#weather-run) at four positions in progress_diary/25_weather_run. The drying pass began 17 simulated seconds after rain stopped. The dip retained 53% of modeled water at frame 94. The crest, threshold and pad read zero on that pass. The pad stayed dry even during the shower.
2. Added separate apron and covered hall timings. The first benchmark launch failed to infer a Boolean from an untyped station dictionary. Typed both, passed Godot --check-only and repeated the capture. Position, exposure and water logs matched at all stations. Godot 4.8 headless import, the isolated Waterfront suite and a graphical editor load passed.
3. Ran weather_run.gd at 1920 × 1080 with --fixed-fps 60 --disable-vsync on Apple M4 Pro, one warmup and two timed 320-frame runs per condition. See the [control settings and segment results](arenas/industrial_waterfront/README.md#matched-weather-run). Full-route p95 in ms was 11.392 / 11.322 off, 11.469 / 11.502 dry, 11.328 / 11.012 in rain and 11.538 / 11.492 drying. Highest segment p95 was 12.893 ms in the drying hall. The district approach_benchmark.gd reference measured 5.235 ms median and 10.173 ms p95 over 468 intervals. It uses a different route and practice scene. No direct speed comparison is implied.
4. Stage 22 gives a tighter, more legible fork beneath the B / 01 sign. Waterfront has a longer sightline and a visible pad, but lacks the skyline landmark, layered roof, side openings and freighter silhouette of studies 17–20 on this route. The drain, lamps and steel echo study 21 at close range. Reflections below the craft remain shorter and less colored than in study 18. The high flank was outside this replay.
5. Updated the route guide, README and PLAN.md. Playwright checked both galleries at 1440 and 390 px, including 387 links, 234 images, captions, enlarged views and weather comparison controls. Checked local Markdown paths and Git whitespace. Milestone 25 is complete. Next is the B / 01 skyline and signage pass for milestone 26.

## 26 December 2026 · Stage 26 · B / 01 signs and skyline

1. Started on clean main at e0561b4. Reviewed stage 22 and Blue hour. Captured six stations per view on the district duel line at X −38 with full forward velocity and thrust using Godot 4.8 at 1920 × 1080 and --fixed-fps 60. Replayed after changing district.gd and adding orbit_sign.gdshader and its UID. The initial unshaded panels were blank with emission alone. Moved the graphic into albedo, replaced the repeated middle planet with a waveform and repositioned the stepped tower against lower rooftops. No changes to collision or controls.
2. All 18 logged positions matched. Saved eight [paired frames](progress_diary/index.html#skyline) in progress_diary/26_skyline at frames 3, 24, 80 and 95. The cockpit and first-person exit show both crowns. Chase crops their tips. The lettering, cell, drone and turn stripes remain clear.
3. Godot --headless --path . --import and isolated graphical editor load passed. District-only duel, flight and tactics checks passed. Terminal and Waterfront suites passed without the district.
4. The first timing loop shadowed the zsh path variable and lost tail output. Repeated approach_benchmark.gd with --fixed-fps 60 --disable-vsync on Apple M4 Pro at 1080p, 468 intervals each. Original, revised, revised, original median / p95 in ms were 8.172 / 10.409, 5.236 / 11.449, 5.302 / 11.027 and 8.141 / 10.160. The revised runs had lower medians and higher p95. Two runs each are insufficient to establish a consistent performance change.
5. Updated the diary, README and plan. Playwright passed at 1440 and 390 px for both galleries, including 398 links, 242 images, captions, enlarged views and comparison controls. Checked Markdown paths and Git whitespace. Next is masonry, roof light and wet reflections on this route.

## 26 December 2026 · Stage 26a · Warehouse roof light

1. Started on clean main at 15d0ef2. Replayed arenas/district/duel.tscn at X −38 with full thrust at 60 fixed frames per second in three views. Added broken courses and rebar above both openings in district.gd without changing collision. Aligned narrower spotlights to the roof seams. The first pass washed out the cockpit. Reduced volumetric intensity and moved the outer pools left. The district pavement shader now increases wet coverage near the hall through an optional hook in arenas/shared/pavement.gdshaderinc.
2. One chase replay lost speed. Reapplied thrust each physics frame in the temporary capture script and matched all 27 original positions. Saved eight [paired frames](progress_diary/index.html#roof-light) from frames 36, 43, 51 and 80 in progress_diary/26a_roof_light. The left reflection is longer and the red drone remains clear on approach. At frame 64 the drone briefly fills the chase camera in both versions. Recorded that separate issue in PLAN.md.
3. Godot 4.8 --headless --path . --import, isolated editor load and district flight, duel and tactics tests passed. Terminal and Waterfront tests passed without the district. Compared isolated district copies with approach_benchmark.gd --fixed-fps 60 --disable-vsync at 1920 × 1080 on Apple M4 Pro, 468 intervals each. Original, revised, revised, original median / p95 in ms were 7.387 / 10.712, 5.851 / 10.434, 5.701 / 11.104 and 8.209 / 9.868. Tail times overlapped.
4. Updated README and PLAN. Playwright passed at 1440 and 390 px for both galleries with 408 links and 250 images, captions, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next is the Express skyline and route landmarks.

## 26 December 2026 · Stage 26b · Express gates and turn rings

1. Started on clean main at 9858e8c. Captured the district practice scene northbound on X −78 from Z 112 at 220 km/h. In district.gd added framed gates, one to three light bars per side in travel order and segmented rings above the four outer turns. The first arrow layout overlapped the hazard stripes at close range. Spaced the arrows apart, raised the rings and recessed their supports. Kept all colliders and lanes unchanged.
2. Replayed all three views at 1920 × 1080 with --fixed-fps 60. All 21 west positions matched. Checked the east straight southbound in chase. Saved eight [stage 26b frames](progress_diary/index.html#express-gates) in progress_diary/26b_express. The rings mark the wall from a distance and leave view as the pilot closes on the arrows. Practice runs did not test combat or banked turns.
3. Godot 4.8 headless import, isolated editor load and district flight, duel and tactics tests passed. Terminal and Waterfront passed with the district removed. Added --express to approach_benchmark.gd and ran identical scripts on isolated original and revised districts with --fixed-fps 60 --disable-vsync at 1080p on Apple M4 Pro. All passes ended at Z −123.2751. Across 690 intervals per run, original, revised, revised, original median / p95 in ms were 7.993 / 11.486, 7.625 / 11.682, 7.217 / 11.508 and 8.024 / 11.000. Revised medians were lower and p95 slightly higher.
4. Updated README, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 418 links and 258 images, captions, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next is the eastern ruins pass.

## 26 December 2026 · Stage 26c · Eastern ruins

1. Started on clean main at 21183bb. Captured the district duel at 220 km/h from X 38, Z 55 with the Sentinel moved to (44, 3.05, −18). In district.gd lowered the distant roofs behind two cranes and added two sloping second-floor sections with matching box colliders. Moved the hinges farther onto the existing floors and reduced the tilt and hanging bar length for chase camera clearance. Chips and rebar are decorative.
2. All 24 logged positions matched across three views at 1920 × 1080 with --fixed-fps 60. The extra chase replay cleared the first slab at 6.4 m and returned to hover by the exit. Saved eight [stage 26c frames](progress_diary/index.html#fallen-floors) in progress_diary/26c_ruins. Added fire-height rays to tactics_test.gd. The central line at X 38 stayed clear while X 23 and 53 were blocked by pillars.
3. Godot 4.8 headless import, isolated graphical editor load and district flight, duel and tactics tests passed. Terminal and Waterfront tests passed without the district. Ran approach_benchmark.gd -- --ruins with --fixed-fps 60 --disable-vsync on Apple M4 Pro at 1080p. Over 468 intervals each, original, revised, revised, original median / p95 in ms were 8.193 / 10.778, 6.886 / 11.830, 6.529 / 11.219 and 8.113 / 10.953. Both revised runs had lower medians and higher p95.
4. Updated README, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 427 links, 266 images, captions, enlarged views and comparison controls. Checked local Markdown paths and Git whitespace. Next is Express depot cover during pursuit and a flat bend reference.

## 26 December 2026 · Stage 26d · Flat Express pursuit

1. Started on clean main at bfbd09a. Added arenas/district/tests/express_pursuit_test.gd and its UID. Replayed four mirrored 150-tick turns in the real duel with full thrust, starting at X ±78, Z ±55 and the Sentinel 40 m behind. Applied a quarter turn over 27 ticks starting at tick 44. No changes to the game or road.
2. Initial obstruction rays sampled the craft too early. The duel processes after the pilot, so the test uses the previous drone position and the updated craft position. Replaced an incorrect Z-only progress check with one that accounts for the drone turning east or west at Z ±76. Godot 4.8 --headless --path . --fixed-fps 60 --script arenas/district/tests/express_pursuit_test.gd confirmed corner depot cover at tick 72, sight at 133 and center depot cover at 136. All runs stayed within 78.86 m, with zero bolts. Minimum craft-center distance to the depot footprint was 13.36 m. This measures one pursuit setup with a fresh firing cooldown.
3. Waiting for screenshot writes inside the steering loop changed the route and exceeded firing range. Moved captures out of the input loop in the temporary replay. Both northwest runs matched the headless result and finished at (19.34, 2.40, −119.52) with the Sentinel at (−46, 4.05, −76). Saved six [chase and overhead frames](progress_diary/index.html#depot-turn) at 1920 × 1080 in progress_diary/26d_depot_turn. The overhead camera is for review only.
4. Headless import, isolated district editor load and district duel, pursuit, flight and tactics tests passed. Updated README and PLAN. Playwright checked both galleries at 1440 and 390 px, including 435 links, 272 images, captions, enlarged views and comparison controls. Checked local Markdown paths and whitespace. Next is a banked northwest bend against this flat reference.

## 26 December 2026 · Stage 26e · Banked northwest Express turn

1. Started on clean main at 69ab1ec. In arenas/district/boulevard_road.gd sampled a 20 m radius bend at 2 m intervals on the shared visible and Jolt surface. Blended the 1.65 m outer rise into each straight over 28 m. Replaced flat center markers on that section in district.gd with curved pavement.gdshader paint. Left the other corners flat.
2. Extended express_pursuit_test.gd to check contact, bank angle, return height, flat controls and chase camera travel. At 220 km/h the northwest peak was 3.72 m, maximum cross slope 7.27 degrees, minimum camera fraction 1.0 and center-to-depot gap 13.33 m versus 13.36 m flat. Sight changed at ticks 72, 133 and 136 on all four turns. The bank did not extend cover. The pursuing drone took the inner street, so a separate 90-tick check started it on the high side at X −89, Z −99. It crossed without a slide collision or lost sight.
3. Replayed the northwest duel at 1920 × 1080 with --fixed-fps 60 in all three views and with a temporary overhead camera. Saved six [stage 26e captures](progress_diary/index.html#banked-turn) in progress_diary/26e_banked_turn. All four runs finished at (19.32, 2.40, −119.48) with the Sentinel at (−46, 4.05, −76). Godot 4.8 headless import, isolated editor load, district duel, pursuit, flight and tactics checks passed. Terminal and Waterfront passed with the district removed.
4. Timed the same 150-tick northwest pursuit on Apple M4 Pro with --disable-vsync at 1080p, flat, banked, banked, flat. After one warmup per launch the six lap p95 values in ms were 9.564, 9.857, 11.374, 11.230, 8.645, 10.035 flat and 10.710, 11.322, 8.710, 10.602, 12.401, 10.969 banked. The ranges overlap and the highest banked p95 was 1.03 ms above the highest flat value.
5. Updated README, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 443 links and 278 images, captions, enlarged views and comparison controls. Checked local Markdown paths and whitespace. Next is the collapsed roadway in the eastern ruins.

## 26 December 2026 · Stage 26f · Collapsed roadway

1. Started on clean main at d52fa6e. A flat-road replay at X 38 with the drone 43 m behind retained sight in both directions. In arenas/district/boulevard_road.gd added a 4.8 m depression with two 20 m ramps and a 12 m bottom to the visible and collision surface. Extended the wall footings, added cosmetic broken curbs and amber strips in district.gd and moved the dashes onto pavement.gdshader. Pillars remain on the flat shoulders.
2. Added tests/ruins_pursuit_test.gd and its UID. At 220 km/h entry from Z ±55, the Sentinel at Z ±98 lost sight at tick 46 and regained it at 55, within firing range. The road lip provided 0.15 s of cover. The pilot reached Y −2.399 and the chase camera stayed extended. After braking beyond the exit, the drone followed at its normal altitude through both openings without a collision.
3. Saved eight [stage 26f frames](progress_diary/index.html#collapsed-road) including two flat stage 26c replay frames. The 1080p duel runs with the drone ahead show all three views and the jump under the first slab at 6.4 m. Tick 44 showed 209 km/h on the slope versus 220 flat. Negative ALT measures height relative to street level. Godot 4.8 headless import, isolated editor load and district flight, duel, tactics and both pursuit suites passed. Terminal and Waterfront passed with the district removed.
4. Ran approach_benchmark.gd -- --ruins at 1920 × 1080 with --fixed-fps 60 --disable-vsync on Apple M4 Pro, 468 intervals each. Flat, revised, revised, flat median / p95 in ms were 8.173 / 11.060, 7.737 / 11.217, 6.633 / 11.253 and 8.041 / 10.288. Revised medians were lower and p95 slightly higher. The timed routes ended 1.35 m apart due to the grade.
5. Updated README, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 453 links, 286 images, captions, enlarged views and comparison controls. Checked local Markdown paths and whitespace. Next is the B / 01 close-pass camera obstruction.

## 26 December 2026 · Stage 26g · B / 01 close pass

1. Started on clean main at 9dbbdad. Reproduced the obstruction in the district duel at 220 km/h. At tick 64 the drone was 4.42 m behind the pilot near Z −12.07 and covered the Manta. In combat/duel_hud.gd added a chase-only fade on the shell and lens using distance to the actual camera segment. Suppressed the large brackets during the overlap and retained the map marker. The first run failed because the parent duel had not initialized its drone reference when the HUD became ready. Switched to the sibling node and repeated the replay.
2. Extended arenas/district/tests/duel_test.gd to check the B / 01 offset, full camera extension, collision ray, view switches, lateral clearance, forward targeting and reset. The first forward check sampled before the physics update after moving the target from an idle frame. Waited for the transform and the subsequent targeting update. Godot 4.8 headless import, isolated editor load and district duel, flight, tactics and pursuit tests passed. Terminal and Waterfront passed with the district removed.
3. Saved eight [stage 26g captures](progress_diary/index.html#close-pass) in progress_diary/26g_close_pass. Across 39 matching samples in three views the craft and drone positions, collision layer and targeting flag matched the original logs. The revised chase replay kept the exit and both engines visible at ticks 64 and 66. First person and cockpit retained the solid model.
4. Compared ticks 55–70 at 1080p on Apple M4 Pro with --fixed-fps 60 --disable-vsync in original, revised, revised, original order. After a warmup per launch the six lap medians ranged from 4.66 to 8.05 ms original and 5.57 to 8.47 ms revised. The longest sampled intervals were 14.88 and 11.02 ms respectively. The short windows varied too much to draw a firm performance conclusion.
5. Updated README, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 463 links and 294 images, captions, enlarged views and comparison controls. Checked local Markdown paths and whitespace. Next is the full circuit comparison.

## 26 December 2026 · Stage 26h · Full circuit comparison

1. Started on clean main at 5455c1c. Added arenas/district/tests/circuit_run.gd, its UID and [run notes](arenas/district/tests/circuit_run.md). The replay starts each clockwise lap at 220 km/h with the Sentinel 36 m ahead and jumps on the east straight. The initial headless run completed all six laps. Godot 4.8 headless import and isolated graphical editor load passed.
2. Ran identical scripts in isolated districts from e0561b4 and 5455c1c. Both versions completed 369 inner and 741 Express ticks per view with a 6.56 m jump, 32 ticks of target lock and 100 shields. The Sentinel had sight for 148 and 153 ticks respectively. No wall or ceiling strikes. Recorded twelve [paired gameplay images](progress_diary/index.html#circuit-run) from separate 1080p replays under progress_diary/26h_circuits. The new signs and curve markings distinguish the approaches. The warehouse light reduces lens contrast and the cyan ring shares the lock color.
3. Ran --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/district/tests/circuit_run.gd -- --warmup on Apple M4 Pro. Repeated in reverse build order after elevated current p95 readings of 8.608–9.703 ms. Current repeat p95 was 4.134–5.014 ms against 4.083–4.929 ms across both earlier launches. Cause of the first variation is unknown. The notes preserve all measurements.
4. Updated README, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 477 links and 306 images, captions, enlarged views and comparison controls. Checked local Markdown paths and whitespace. Next is the district visibility and memory audit.

## 26 December 2026 · Stage 26i · District visibility audit

1. Started on clean main at 1cf30c0. Added arenas/district/tests/visibility_audit.gd and UID, extending the full circuit replay. Godot 4.8 headless import and mesh inventory passed. The district has 13 material batches with 6,258 instances and no extra mesh detail levels. Craft and Sentinel have additional levels on 17 of 19 and 4 of 6 surfaces. No visibility ranges or occluders were active. Headless batch bounds returned zero, so repeated in Forward+ and measured 386.2 × 129.6 × 490.2 m for the largest batch.
2. Ran --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/district/tests/visibility_audit.gd -- --warmup on Apple M4 Pro. The 3,330 measured frames used 226.90–230.65 MiB of renderer texture memory and 37.17–37.37 MiB of buffers. See the [per-view ranges](arenas/district/tests/circuit_run.md#visibility-audit). Kept existing rendering settings. The large batch bounds warrant profiling before adding distance cutoffs.
3. Separately inspected five frames at each turn in six laps and four target samples per lap. No obvious skyline or shadow jumps across 120 turn samples. Reflections shortened as the wall lights left the view. All 24 target samples retained lock. Haze softened the lens and the Express ring nearly touched the upper brackets. Saved eight [stage 26i frames](progress_diary/index.html#visibility) in progress_diary/26i_visibility.
4. Isolated editor load and district duel, flight, tactics and both pursuit suites passed. Updated the circuit notes, README, PLAN and diary. Playwright passed both galleries at 1440 and 390 px with 488 links, 314 images, captions, enlarged views and comparison controls. Checked local Markdown paths and whitespace. Milestone 26 is complete. Next is the forward radar sector.

## 26 December 2026 · Stage 27 · Forward radar

1. Started on clean main at f6fe39d. Traced the shared cell-based diagrams and duel markers. Added ui/forward_radar.gd and UID, wired it into ui/instruments.gd and combat/duel_hud.gd, and removed MAP_CENTER from arenas/shared/arena_base.gd. A single sector mask clips the route geometry and partial blast rings. Contact centers use the same heading and range. Kept the countdown, EVADE and recharge messages independent of coverage. The DRONE meter remains for milestone 28.
2. Ran Godot 4.8 --headless --path . --import and the tactics suite. Replayed arenas/district/duel.tscn at 1920 × 1080 with --fixed-fps 60 --script /tmp/radar.gd on M4 Pro Forward+. Checked the spawn, right turn, 220 km/h approach and scripted armed cell behind the pilot in all three views. Retained 100 m and ±60° because the spawn shows both the nearby pad and warehouse contacts, and the turn drops the drone while retaining the pad. Inspected full-size radar crops. The rear cell leaves a partial arc and EVADE countdown.
3. Added arenas/district/tests/radar_test.gd and UID. Reimported and ran the test at 60 fixed fps. Both turns, re-entry, left and right strafing, reverse range crossing and rear exclusion passed across three views. Isolated district import, editor load, duel, flight, radar, tactics and both pursuit suites passed. Waterfront and Terminal imports and suites passed together without District. No running jobs remain.
4. Saved six gameplay PNGs under progress_diary/27_radar/ (chase_spawn, chase_turn, first_turn, first_approach, cockpit_exit and cockpit_warning). Updated the diary, README and PLAN. Playwright at 1440 and 390 px passed links, images, enlarged views and layout in both galleries (22 concept images and 298 diary images). Next is milestone 28, the projected Sentinel shield indicator.

## 26 December 2026 · Stage 27a · Larger translucent radar

1. Continued on main with the uncommitted stage 27 changes. Increased ui/forward_radar.gd radius from 156 to 216 px and calculated the upper-right placement from the sector width. Updated arenas/district/tests/radar_test.gd to check half range relative to the radius. The first transparent fill left trails during turns. Switched to an opaque internal redraw and 66% opacity on the clipping mask, preserving the solid frame. Fixed a stale routes reference caught on import and discarded that failed replay.
2. Godot 4.8 --headless --path . --import, isolated editor load and radar, tactics and duel tests passed. Replayed the district duel at 60 fixed fps with /tmp/clearhud.gd in Forward+ across all three views. The turn no longer showed trails. Added turn, approach, pass and warning PNGs in progress_diary/27a_radar/ and updated the diary, README and PLAN. Playwright passed both galleries at 1440 and 390 px, including 302 diary images. No jobs remain. Next is milestone 28.

## 26 December 2026 · Stage 27b · Sharp radar during flight blur

1. Continued on main with the previous radar work pending. Waterfront draws its optional blur before the translucent HUD. Passed the visible radar apex, radius in screen coordinates and half-angle from flight_blur.gd to flight_blur.gdshader to skip sampling inside the sector. Extended tests/waterfront_test.gd to check alignment in all views. Left the radar size, opacity and flight blur controls unchanged.
2. Godot 4.8 headless import, Waterfront and District radar tests and isolated Waterfront editor load passed. Ran /tmp/sharp.gd at 60 fixed fps, 1920 × 1080 Forward+, 220 km/h with blur High in all three views. Compared paused frames with exclusion enabled, disabled and blur off using Godot Image after finding PIL unavailable. The overhead shadows stayed sharp within the sector with blur still visible outside. The comparison showed small residual brightness differences from Off.
3. Saved before, after, entry and hall PNGs in progress_diary/27b_radar/. Updated both READMEs, PLAN and the diary. Playwright passed at 1440 and 390 px for 306 diary and 22 concept images, local links and enlarged views. No jobs remain. Next is milestone 28.

## 26 December 2026 · Stage 28 · Projected Sentinel shield

1. Started on clean main at 91c73bf. Replaced the fixed DRONE meter in combat/duel_hud.gd with a 114 × 24 bar and point count above the outer warning ring. The camera frustum and a layer 1 cover ray now gate the brackets and shield together. The bar stays within the sides and hides if it cannot clear the top edge. Kept the existing duel damage and shield signal.
2. Extended arenas/district/tests/duel_test.gd with damage, warning clearance, cover, rear, offscreen, destruction and restart checks. Ran Godot 4.8 --headless --path . --import and the duel suite. Isolated editor load and six District suites passed without optional arenas. Waterfront and Terminal passed without District.
3. Replayed arenas/district/duel.tscn at 1920 × 1080 Forward+ with --fixed-fps 60 --script /tmp/label.gd. Checked spawn, firing, dodge and central cover in all three views. Recorded spawn, warning, lock, dodge, cockpit and cover PNGs in progress_diary/28_sentinel/. Updated the diary, README and PLAN. Playwright passed both galleries at 1440 and 390 px with 312 diary and 22 concept images. Local documentation paths and git diff --check passed.
4. No jobs remain. The duel and HUD still use one enemy shield value. Next, move current and maximum values to per-drone combat state and test with a second drone.

## 26 December 2026 · Stage 28a · Larger Sentinel shield

1. Continued the uncommitted stage 28 work. In combat/duel_hud.gd changed the bar from 66 × 6 to 120 × 10 px and the point count from 16 to 24 px. Removed the solid panel, keeping a thin rim, translucent empty track and outlined digits. Shield rules and visibility conditions are unchanged.
2. Godot 4.8 headless import, the District duel suite and isolated editor load passed. Ran /tmp/larger.gd at 60 fixed fps in Forward+ at 1920 × 1080. Checked full and damaged readings, firing ring clearance and cover in three views. Saved spawn, warning, dodge and cockpit PNGs in progress_diary/28a_shield/. Updated the diary, README and PLAN. Playwright passed both galleries at 1440 and 390 px with 316 diary and 22 concept images. No jobs remain. Next is per-drone shield state.

## 26 December 2026 · Stage 28b · Independent Sentinel shields

1. Started on clean main at 3598097. Moved maximum and current shield points and pulse counts into combat/sentinel.gd. Updated combat/duel.gd to select the actual collider, fire from each shooter, resolve blast victims together and end the fight on player defeat or the final kill. Updated the District, Terminal and Waterfront tests to use the player and drone damage methods. The playable scenes still spawn one drone.
2. Added combat/drone_marker.gd and UID. The HUD keeps a marker per Sentinel for camera cover, chase fade, warning clearance and stacked bars. Fixed Godot type inference errors in the marker loop and test prefix with explicit types. Added arenas/district/tests/shield_crossing.tscn and shield_crossing_test.gd with UID. The first path hid the lead drone behind cover at tick 56. Moved the crossing to the open approach and kept the single-duel cover regression.
3. Godot 4.8 headless import passed. Ran --fixed-fps 60 --script arenas/district/tests/shield_crossing_test.gd headless and at 1920 × 1080 Forward+ with -- /tmp/pair28final. The scripted crossing passed in three views, including distinct limits, pod hits, surviving the first kill, final victory, independent blast damage, bolt origin and restart. This replay drives positions and firing directly. Autonomous two-drone tactics were outside the test. The isolated editor opened the test scene. All seven District suites passed without optional arenas and both Waterfront and Terminal passed without District.
4. Saved six PNGs in progress_diary/28b_crossing/ covering chase start and crossing, first-person crossing and hit, and cockpit hit and destruction. Updated README, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 322 diary and 22 concept images. No jobs remain. Milestone 29 starts with a proposed Clear skies flight blockout.

## 26 December 2026 · Stage 29 · Clear skies flight blockout

1. Started on clean main at 337c4d9. Reviewed art_concept/04_clear_skies.png and the shared flight base. Added arenas/clear_skies/flight_loop.tscn, clear_skies.gd, asphalt.gdshader and UIDs. The dry clockwise circuit has 12 m ramps, a 104 m freight hall and a high return. Kept project settings and the default Blue hour duel unchanged. Fixed loop variable type inference on scene load. Adjusted daylight and skyline spacing after the initial rendered previews.
2. Added tests/lap_test.gd and UID. Initial checks used the center height instead of the uphill rim of the craft’s 3.9 m cylinder and started 10 m beyond the bend tangent. Corrected both. The first graphical run missed the finish by 6.26 m when screenshot waits interrupted steering. Changed captures to one-shot frame callbacks. Godot 4.8 --headless --path . --import passed. Isolated editor load and the three-view lap passed with only Clear skies and shared resources. All nine previous suites passed without Clear skies.
3. Ran --fixed-fps 60 --disable-vsync --resolution 1920x1080 --script arenas/clear_skies/tests/lap_test.gd -- /tmp/skylap29b on M4 Pro Forward+. All three laps finished 0.53 m from spawn with full chase clearance. Median / p95 times in ms were 8.01 / 12.12 chase, 8.15 / 11.57 first person and 8.14 / 11.86 cockpit. The gauge dipped below commanded speed on grades. Switched the test to actual horizontal velocity and confirmed 217.3 km/h minimum in all three headless laps.
4. Saved eight replay PNGs in progress_diary/29_clear_skies/ showing deck, ramp, hall, exit, bend and return. Updated both READMEs, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 330 diary and 22 concept images. No jobs remain. Next is a separate duel and terrain-aware Sentinel pursuit. The blockout covers solo centerline flight. Jump clearance, combat and arena selection remain pending.

## 26 December 2026 · Stage 29a · Clear skies duel

1. Started on clean main at dd5b327. Added arenas/clear_skies/duel.tscn and shared the local daylight.tres with flight_loop.tscn. Reused the freight layout and kept Blue hour as the default. Added an optional road height callback to arenas/shared/arena_base.gd and assigned it in clear_skies.gd. combat/sentinel.gd uses the spawn clearance for route obstacles, motion and dodges on changes of grade. Other arenas retain level flight.
2. Added tests/duel_test.gd and tests/combat_run.gd with UIDs. Godot 4.8 headless import passed. The pursuit test maintained 4.05 m clearance across the ramp and hall routes and reached the high street. Verified the pad, hall blast, uphill loss, downhill win and restart. The isolated Clear skies editor load and both tests passed. All nine older suites passed with Clear skies removed.
3. Ran --fixed-fps 60 --disable-vsync --resolution 1920x1080 --script arenas/clear_skies/tests/combat_run.gd with and without a capture directory. Initial cockpit frames showed the pad label over the firing ring. Moved the pad from X 64 to 78, repeated the checks and inspected the new frames. All six exchanges ended at 75 player and 40 Sentinel points. The timed descent without capture on M4 Pro Forward+ yielded median / p95 milliseconds of 8.335 / 8.573 chase, 8.335 / 8.533 first person and 8.332 / 8.585 cockpit.
4. Saved six gameplay PNGs under progress_diary/29a_clear_duel/ for the descent, bolt, warnings and pulse impacts. Updated both READMEs, PLAN and the diary. Removed a Markdown fragment that failed offline link validation. Playwright passed both galleries at 1440 and 390 px with 336 diary and 22 concept images. No jobs remain. Next is surface and lighting work plus jump clearance. Entry is via F6 until the title screen adds level selection.

## 26 December 2026 · Stage 29b · Freight hall daylight and jump clearance

1. Started on clean main at 33a301b. Reviewed the Clear skies concept, flight and combat baselines. Kept all engine changes local to arenas/clear_skies/. Reworked asphalt.gdshader, added retaining_wall.gdshader and glazing.gdshader with UIDs, and updated clear_skies.gd with stepped towers, illuminated bend signs, portal louvers, shutter bays and six roof slots. The first render showed excessive streaks on the asphalt and downward arrows. Reduced the streaks and pointed the chevrons into the clockwise turns.
2. Added tests/jump_test.gd and UID. A full-speed jump from Z magnitude 90 m reached camera height 11.85 m inside the hall, beyond the original 11.25 m clearance check. Raised the 14 m header and the trusses by 2 m and retained the 36 m wall spacing. All 42 centerline jumps passed with full chase extension and landings. Jump checks cover seven starts, two directions and three views. The local editor load, root headless import and three Clear skies suites passed. All nine other suites passed in an isolated project without Clear skies.
3. Repeated lap_test.gd and combat_run.gd on M4 Pro with --fixed-fps 60 --disable-vsync --resolution 1920x1080 before and after the changes, without capture. The first duel replay put a cyan chevron behind the Sentinel’s firing ring. Moved the signs from X ±64 to ±88 m and repeated the measurements and captures. The arena README records all six timing pairs. The final median differences were under 0.08 ms. Each stationary combat exchange ended with 75 player and 40 Sentinel points.
4. The lateral sign move still left arrows near the right bracket, so raised the sign centers to 94 m and extended their supports. Rechecked the firing ring, all three local suites, lap and combat timings and gameplay captures. Saved six solo jump frames from /tmp/jump29.gd and two combat frames from combat_run.gd in progress_diary/29b_freight/. Updated both READMEs, PLAN and the diary. Playwright passed both galleries at 1440 and 390 px with 344 diary and 22 concept images. No jobs remain. Next is milestone 30, the two title screen studies.

## 27 December 2026 · Stage 30 · Title screen studies

1. Started from clean d3c45cd. Used the Armored Manta and Blue hour references with built-in OpenAI Image Generation. Archived the original PNGs as studies 22 and 23 in [the gallery](art_concept/index.html#service-bay) with [prompts and workflow](art_concept/title_prompts.md). The tool returned no seeds.
2. Built the [HTML comparison](art_concept/title_preview.html) using the same sample pilot, arena selector, inactive launch button and controls in both scenes. The badge wrapped between the title lines, so moved it below the wordmark and recaptured both layouts. Added 1920 × 1080 Chromium screenshots in progress_diary/30_title/ as service_bay.png and open_pit.png to the [diary](progress_diary/index.html#title-studies). Selected the sheltered bay for its clear title area and unobstructed wings. The open pit billboard competes with the title.
3. Ran local Playwright at 1920, 1280 and 390 pixels for background switching, name entry and four arena previews. Checked both galleries at 1440 and 390 pixels for overflow, local links, image descriptions, new full-size images, comparison slider and diary keyboard navigation. The first link test tried to resolve the unopened viewer’s empty image URL. Limited the check to images with sources and verified that viewer separately after opening it. All passed. No Godot files changed or engine checks run. No jobs remain. Next is the milestone 31 Godot bay blockout.

## 27 December 2026 · Stage 31 · Playable service bay

1. Started from clean dcf6f85. Built ui/title/title.tscn and service_bay.gd with the actual Manta GLB, idle lift and roll, a marked pad, two service arms and a city opening. Adjusted glow after the first Forward+ render, fixed the shadow gradient’s white halo and corrected the title slant. Checked framing at 1024 × 768, 1280 × 720, 1920 × 1080 and 1680 × 720.
2. Set the title as project.godot’s main scene. Added title.gd and the FlightSession autoload for session-only pilot and duel selection. The duel HUD shows the pilot during READY. Escape releases captured steering first and returns to the menu with a free pointer. Direct F6 flight remains independent. Each arena owns a preview.png derived with sips from the diary frames used by title_preview.html (stages 26, 23, 24 and 29b). Updated README.md and arenas/clear_skies/README.md.
3. Ran Godot 4.8 --headless --path . --import without errors, opened the title scene in the editor and ran the default game separately. Ran --script ui/title/tests/menu_test.gd headless and in Forward+ for Tab, typing flight keys, caret movement, Enter, keyboard wrap, mouse navigation, fresh duel entry, pointer release, Escape and remembered selections. All four passed. A temporary project copy without Terminal imported and passed the remaining three launches. District and Clear skies duel_test.gd, terminal_test.gd and waterfront_test.gd passed headless at fixed 60 fps. Restored the original rendering settings order after the editor reordered it.
4. Captured the running menu test with --resolution 1920x1080 -- --capture and added [bay, selection and pilot frames](progress_diary/index.html#service-bay) in progress_diary/31_title/. Local Playwright passed both galleries at 1440 and 390 pixels, including links, image descriptions, overflow, the three enlarged frames, keyboard navigation and wraparound. Checked local Markdown paths and git diff --check. No running jobs or blockers. All listed milestones complete. Bay detailing remains a proposal.

## 27 December 2026 · Stage 32 · Return to menu after defeat

1. Started from clean 8f41e9e. Connected FlightSession to the current duel’s round_finished signal. On defeat, a timer owned by the duel gives the HUD 1.5 seconds to show SHIELD LOST, then frees the pointer and returns to the service bay. R cannot interrupt defeat. Victory retains the restart prompt. Updated combat/duel_hud.gd and README.md.
2. Extended ui/title/tests/menu_test.gd with a one-point survival check, lethal damage, R during defeat, automatic return, retained selection, clean relaunch, victory and restart. The first restart assertion failed because the simulated R lacked the physical keycode used by Input Map. Added that field. Godot 4.8 headless import, the menu test headless and in Forward+, and all four arena regression scripts passed. Opened the Clear skies duel in the editor and ran the scripted test in the standalone build.
3. Saved [two scripted gameplay captures](progress_diary/index.html#defeat) at 1920 × 1080 under progress_diary/32_defeat/ using the menu test with -- --capture. Inspected both and verified local links, desktop and phone layouts, enlarged images and keyboard navigation via Playwright at 1440 and 390 pixels. No jobs or blockers remain. Bay detailing remains proposed.

## 27 December 2026 · Stage 33 · Confirm Game Over

1. Continued the uncommitted stage 32 changes on 8f41e9e. Replaced the timer in ui/title/flight_session.gd with confirmation while the current duel is LOST. The HUD dims the arena and shows GAME OVER with a prompt. Fresh keys, clicks, controller buttons and action presses return to the menu. R confirms defeat and still restarts victory. Updated README.md and both district result assertions.
2. Ran Godot 4.8 headless import, opened the district duel in the editor and ran ui/title/tests/menu_test.gd headless and in Forward+. Simulated key repeat, key release and pointer motion left the result visible after two seconds. Keyboard, mouse, joypad and command events returned to the menu. Verified pilot, arena, pointer, fresh relaunch and victory restart. District duel and tactics, Clear skies duel, Terminal and Waterfront tests passed at fixed 60 fps.
3. Saved [game_over.png and menu.png](progress_diary/index.html#game-over) in progress_diary/33_game_over/ from the scripted Clear skies run at 1920 × 1080 with -- --capture. Inspected both and verified gallery links, image enlargement, keyboard navigation and layout with Playwright at 1440 and 390 pixels. Stage 32 remains a historical record. No running jobs or blockers.

## 27 December 2026 · Stage 34 · Rotating Manta and service bay

1. Started on clean 8c72e5f. Compared the running title with [study 22](art_concept/22_service_bay.png). Updated ui/title/title.tscn and service_bay.gd with adjustable six-degree-per-second yaw and a small hover. The first low camera cropped the right wing. Widened the view and adjusted pitch and distance for the complete turn. The new turntable_test.gd checks projected vertices at 72 angles. In Forward+ it passed 1024 × 768, 1920 × 1080 and 1680 × 720, with 80 logical pixels between the menu and closest vertex at 1080p.
2. Built the gantries, railings, hydraulic arms, cables, pad, work cases and city in bay_structure.gd using three MultiMesh batches. Downloaded and verified the three 2K JPG maps for [Poly Haven Metal Plate 02](https://polyhaven.com/a/metal_plate_02) via the configured MCP library. Recorded CC0 credit in [materials](ui/title/materials/README.md). Enabled mipmaps for the new textures. Added painted steel, menu-only hull and turbine shaders, rainy doorway, mist, moving engine lights, a static room probe, screen-space reflections and volumetric light. Reduced blown-out engine light and broadened the noisy fog patches after inspecting captures. The ship silhouette remains the actual flight mesh.
3. Measured the same 240-frame scripted yaw sweep after 60 warm-up frames in each build on the M4 Pro with Godot 4.8 Forward+ at 1920 × 1080, VSync off. Local /tmp/bench34.gd advanced yaw 1.5 degrees per rendered frame from −35 degrees. Median / p95 frame time was 6.834 / 11.030 ms before and 5.554 / 10.555 ms after. Final frame draw calls fell from 224 to 106. Single runs are hardware-specific. Inspected motion and a twelve-angle montage. Godot --headless --path . --import passed, opened the title in the editor and ran F5's main scene separately. Restored the original rendering settings order. ui/title/tests/menu_test.gd passed headless and rendered, including all launches, defeat, return and victory.
4. Captured the running title with --resolution 1920x1080 --script ui/title/tests/turntable_test.gd -- --capture. Inspected the initial and 150-degree poses and saved [engines.png and canopy.png](progress_diary/index.html#turntable) in progress_diary/34_service_bay/. Updated README and PLAN. Playwright passed both galleries at 1440 and 390 pixels including links, new enlarged frames and keyboard navigation. No running jobs or blockers. Cross-GPU comparison remains proposed.

## 27 December 2026 · Stage 35 · Translucent menu and camera drift

1. Started from clean 536db53. Reduced the opacity of the left gradient, pilot field, arena controls, Launch and bottom guide in ui/title/title.gd. Darkened the focused Launch text and added a guide text shadow for bright floor reflections. In ui/title/service_bay.gd added a 38 cm lateral glide with smaller vertical and depth changes, partial tracking and a 60-second loop. Zero Camera Drift Metres stops it independently of the Manta.
2. Ran Godot 4.8 headless import, opened the title scene in the editor and ran the project separately. Restored rendering key order after the editor rewrote it. Extended ui/title/tests/turntable_test.gd to check stationary controls, lateral travel and loop closure. Passed 72 poses at each of 1024 × 768, 1920 × 1080 and 1680 × 720, with at least 73 pixels between the menu and ship at 1080p. Rendered menu_test.gd passed all four arena launches, defeat, return and victory.
3. Inspected both ends of the glide from the scripted turntable run with -- --capture. Added [right.png and left.png](progress_diary/index.html#bay-camera) in progress_diary/35_camera/ and updated README and PLAN. Playwright checked both galleries at 1440 and 390 pixels including links, enlarged views and keyboard navigation. No jobs or blockers remain. Second GPU comparison remains proposed.

## 27 December 2026 · Stage 36 · Standalone service bay

1. Started from clean bf8c9ea. Extracted the ServiceBay root, script, Manta and camera from ui/title/title.tscn into [service_bay.tscn](ui/title/service_bay.tscn). The title instances the bay at the same node path and owns the separate menu. F5 remains unchanged. Documented F6 in README.md.
2. Godot 4.8 headless import passed. Opened the bay scene in the editor and ran it independently in Forward+. Restored the editor’s rendering key reorder. The temporary /tmp/standalone36.gd checked the active camera and absence of Menu, then captured [rear and profile views](progress_diary/index.html#standalone-bay) 20 simulated seconds apart at 1920 × 1080 in progress_diary/36_standalone/. The title turntable_test.gd retained stage 35 bounds. Rendered menu_test.gd passed all four arena launches and returns, defeat, relaunch and victory.
3. Inspected both captures. Playwright passed local gallery links, image enlargement, keyboard navigation and layout at 1440 and 390 pixels. Updated PLAN.md. No jobs or blockers remain.

## 27 December 2026 · Stage 37 · B / 01 lighting and materials

Started from clean 97d5c40. Recorded all four baseline routes at 1080p with /tmp/arena37.gd and VSync off. Compared studies 02 and 03. Verified Poly Haven CC0 scans, added shared material bindings and promoted the bay turbine shader and ARM texture to vehicles with UIDs intact. Added concrete weathering, plate wear, wet reflections, LED seams and drains. Fixed the missing masonry include and a typed drain coordinate after import and render failures. Reduced first-pass amber fog. Median / p95 changed from 8.04 / 10.93 to 8.33 / 11.11 ms on M4 Pro over 120 frames. Captured [matched views](progress_diary/index.html#blue_hour) in progress_diary/37_blue_hour/ from the running game.

## 27 December 2026 · Stage 38 · Terminal lighting and materials

Compared study 16 with the spawn, mid-apron and cockpit views. Brought in the verified CC0 Wasteland Clouds panorama and aligned its bright point with the directional light. The first pass clipped the sky and a second crushed the shadows. Split sky grading from sunlight, then reduced the apron specular response after checking the Sentinel against glare. Added engine baffles, runway grates, work lights and distant cranes. Median / p95 changed from 7.29 / 11.80 to 5.13 / 9.97 ms. Captured [matched views](progress_diary/index.html#terminal_sunset) in progress_diary/38_terminal_sunset/ from the running game.

## 27 December 2026 · Stage 39 · Waterfront lighting and materials

Compared studies 17, 18 and 19. Added a verified CC0 Belfast sky, layered piers, roof monitors, harbour water, road wear and wet reflections. Reduced overbright fog and direct glare in rain. Median / p95 changed from 8.22 / 10.51 to 5.90 / 10.86 ms. The standalone Waterfront capture logged a particle shader RID at shutdown in both baseline and revised builds. Captured [matched views](progress_diary/index.html#dock_light) in progress_diary/39_dock_light/ from the running game.

## 27 December 2026 · Stage 40 · Clear skies lighting and materials

Compared study 04 across the descent and interior. Added the verified Kloofendal sky, cracked asphalt, cladding, retaining wall scan, roof slot haze, curb plants and industrial signage. Reused the poster region of concept 12 in the left display. Replaced the duplicate on the right with a procedural skyline and moved both faces clear of the horizontal wall trim. Median / p95 changed from 8.04 / 13.24 to 4.21 / 12.53 ms. Captured [matched views](progress_diary/index.html#freight_noon) in progress_diary/40_freight_noon/ from the running game.

## 27 December 2026 · Stages 37–40 verification

Added [the offline comparison](progress_diary/arena_comparison.html) with eight matched pairs, art references and notes on remaining visual differences. The [diary](progress_diary/index.html#blue_hour) includes 18 full HD Godot frames including two rain views. Documented reproduction in README and retained [the camera script](tests/arena_comparison.gd) based on the temporary arena37.gd harness. Replayed all four routes with --resolution 1920x1080 --disable-vsync and checked the final approaches. Timings are short single-machine samples with combat and ship physics held, 24 warm-up frames and 120 moving samples. They do not predict live combat performance.

Godot 4.8 --headless --path . --import passed after an approval limit cleared. Ran ten fixed-rate tests covering District flight, duel, radar, tactics and shield crossing, Terminal, Waterfront, and Clear skies lap, jump and duel. Checked the rendered menu and turntable. In a temporary copy without Waterfront the headless menu test reported null materials from the dummy renderer. Repeated with Metal Forward+ and all three remaining launches and returns, defeat confirmation, relaunch and victory passed cleanly. Waterfront still reports one ParticlesShaderRD leak at scripted capture exit even after delaying scene unload. Direct and menu launches closed cleanly.

Playwright at 1440 and 390 px checked the comparison controls, decoded both views per arena, checked local links and verified diary enlargement and navigation for all 18 frames. Fixed a three-pixel phone overflow in the Waterfront source line with overflow-wrap and reran both galleries successfully. No pending jobs.

## 27 December 2026 · Stage 41 · Above the flight lanes

Started from 46fff97. Added deterministic mechanical floors, setbacks, masts, cores and window depth in arenas/shared/arena_base.gd and facade.gdshader. The first District pass overexposed whole buildings. Normalizing the scaled normals and clamping the view angle restored reflections. Added depot louvres and exchange galleries in district.gd and maintenance decks, nozzle collars and two suspended loads in terminal.gd. In waterfront.gd added bridge wings, stacks, deck lighting and roof trusses, then stepped the stern after checking its silhouette. Added an elevated line, deeper skyline and portal steel in clear_skies.gd. These are batched visual meshes. Collision and match logic are unchanged.

Extended [the capture harness](tests/arena_comparison.gd) with the structures option. Hiding Control nodes left the holographic projection visible, so the script also hides the camera-mounted display for those two frames. Ran both revisions at 1920 × 1080 with VSync off. Used a temporary git archive of 46fff97 with the same script for the baseline. Its import warned about the omitted editor add-on. The working project passed godot --headless --path . --import, all four --editor scene launches and ten --headless --fixed-fps 60 arena tests including 42 jumps. Restored editor-only import rewrites and project setting order. Checked the chase views and eight angled comparisons against studies 03, 16, 17 and 04. The known Waterfront particle shader leak still appeared at the end of both scripted runs.

Metal Forward+ on M4 Pro, single 120-frame route sample, median / p95 milliseconds before → after. District 6.20 / 9.91 → 8.18 / 10.15, Terminal 6.40 / 9.60 → 5.68 / 11.33, Waterfront 8.32 / 9.26 → 8.33 / 10.03, Clear skies 6.69 / 13.02 → 8.34 / 8.68. Timings varied between replays and exclude live combat. Follow up on District and Clear skies median cost.

Stored 16 PNGs in progress_diary/41_structures/. Added a [Structures comparison](progress_diary/arena_comparison.html#structures), [diary entry](progress_diary/index.html#structures) and README reproduction notes. Playwright checked both galleries, enlarged views, links, both comparison modes, all images in the new set and slider controls at 1440 and 390 pixels. No jobs pending.

## 27 December 2026 · Stage 42 · Sentinel squads and shield routes

Added arena-owned Sentinel and shield pad nodes in the four duel scenes. Chose two of each in District, three in Clear skies, five in Waterfront and seven in Terminal by playable area and route count. Retained practice mode. Updated combat/duel.gd and duel_hud.gd to collect and reset all pads, project their readiness on radar, time the most recent pickup and show remaining drones and ARENA CLEAR. Adjusted the crossing fixture to reuse District’s second drone.

Replaced the drone box with [a shared energy beam](combat/energy_beam.gdshader) and sphere mesh resource. The first render read as a dot from chase. Measuring view-ray distance from the beam axis produced a bright core and a fading 12 m trail. Kept the swept collision point, 48 m/s speed and 200 m range. Changed damage from 25 to 5 on a 100-point shield. Checked the Terminal volley in motion at 60 fixed ticks. It registered 100, 95, 90 and 85. Adjusted the District pickup one metre to center the chevrons in the depression after road probes caught the shoulder. Moved the new Clear skies pad right to separate its sign from the cell. Checked a 55 to 100 recharge on the move.

Godot 4.8 headless import passed. Ran all four editors and the rendered menu test including game over, relaunch, victory and restart. Reverted editor-only project order and automatic texture compression rewrites. Ran [squad_test.gd](tests/squad_test.gd) at --headless --fixed-fps 60. All 17 spawn shapes, routes and pickups passed, along with independent cooldowns, 20 swept hits per arena, final kill and reset. The first Waterfront long pursuit check stopped before the trailing drone arrived. Held the extra guns on cooldown only during that stationary route test and reran successfully. District duel, flight, radar, tactics, shield crossing, express pursuit, Terminal, Clear skies lap, jump and duel passed. The ruins test passed with dummy material errors at headless exit and ran cleanly on Metal.

Saved four 1920 × 1080 frames from scripted Terminal crossfire and Clear skies pickup replays in progress_diary/42_squads/ using temporary beam42.gd and pads42.gd harnesses. Updated both relevant READMEs and [the diary](progress_diary/index.html#squads). Playwright checked links, images, enlarged navigation and layouts at 1440 and 390 px. No jobs pending.

## 27 December 2026 · Stage 43 · Animated volumetric fog

Recorded baselines at d75e546 with tests/arena_comparison.gd and the structures option. Added [world-space density noise](arenas/shared/drifting_fog.gdshader) and a shared volume helper in arena_base.gd. Tuned wind, vertical range, tint, distance haze and volumetric depth in the four arena generators and Clear skies daylight.tres. Kept the interior fog volumes. The first pass softened the Clear skies towers too much. Thinned the upper bands, increased the variation of District haze and shaped a separate low sea bank around the Waterfront hull with a soft boundary. Compared fixed views twelve seconds apart and checked approaches, interiors, structures and Waterfront rain.

Godot 4.8 headless import, four editor scene opens and tests/squad_test.gd passed. Removed editor-only project order and texture compression rewrites. Forward+ Metal M4 Pro, 1920 × 1080 with VSync off, 120 moving samples after 24 warm-up frames. Median / p95 milliseconds before → after on the same routes. District 8.22 / 12.01 → 6.31 / 10.54, Terminal 8.33 / 10.69 → 5.49 / 11.68, Waterfront 6.69 / 11.65 → 8.21 / 10.65, Clear skies 8.31 / 9.70 → 6.44 / 11.02. Single-run values varied across replays. The pre-existing Waterfront ParticlesShaderRD shutdown warning recurred on baseline and revised scripted captures.

Fixed weather_run.gd benchmark off to disable volumetric fog as well as distance fog. The off route passed. The first rain pass dropped below 220 km/h while another window opened. Running the benchmark alone passed both timed laps at all checkpoints. Updated both relevant READMEs. Extended tests/arena_comparison.gd with fog mode at --fixed-fps 10. Added eight full HD PNGs and four 48-frame WebP sheets from the running game to [stage 43](progress_diary/index.html#mist) in progress_diary/43_fog/. Playwright at 1440 and 390 px checked links, enlarged navigation, all four time-lapses, pause and seek. No running jobs.

## 27 December 2026 · Stage 44 · Shield-dependent beam momentum

Updated combat/duel.gd to add the incoming beam direction to the existing velocity on surviving hits. The shot keeps its launch heading even when the shooter moves. Coincident spawns use the Sentinel’s forward axis. Each lost point adds 0.8 m/s multiplied by a linear factor from 1 at full charge toward 3 at zero, calculated before damage. Both values are Inspector settings. Existing flight physics handles drag, steering and rebound. Lethal hits still stop the craft and undirected damage adds no velocity.

Ran Godot 4.8 headless import and fixed 60 Hz tests. District duel, flight, radar, crossing, Terminal, Waterfront, Clear skies lap, jump and duel passed. The District tactics test initially missed the pad because the hit delayed arrival. Changed the fixed 71 ticks to wait for collection within 95 ticks and confirmed the recharge and dial checks pass. Extended tests/squad_test.gd to verify increasing pushes and beam alignment through 19 hits and zero velocity on defeat in all arenas. Added [beam_momentum_test.gd](arenas/terminal/tests/beam_momentum_test.gd) for lateral and diagonal hits, damage scaling, moving shooter, wall contact and reset. The first rendered wall and lethal checks queried a stale collision pose after teleporting. Waited for physics synchronization and both headless and rendered replays passed. The rendered menu test passed including game over, restart and victory. Opened Terminal in the editor and reverted automatic project order and texture import changes.

Captured four 1080p PNGs from the running Terminal scene in progress_diary/44_momentum/ with --fixed-fps 60 --disable-vsync --script arenas/terminal/tests/beam_momentum_test.gd -- /tmp/final44 (use a new absolute output folder to repeat). The same side shot moved the craft 0.84 m at full charge and about 5 m at 20% over 42 ticks. Updated README and [the diary](progress_diary/index.html#momentum). Playwright verified galleries, local links, enlarged navigation and layouts at 1440 and 390 px. No jobs pending.

## 27 December 2026 · Stage 45 · Combat sound effects

Generated six original 48 kHz mono PCM WAVs using [the deterministic Python source](art_source/combat_sounds.py). No external samples. Added [CombatAudio](combat/audio/combat_audio.gd) in the shared duel scene, extended the signals in combat/duel.gd and updated the HUD impact handler. The cannon and player shield stay centered, while twelve reusable 3D sources play drone fire, drone hits, scenery and cell strikes, and destruction. Round start stops pending voices.

Auditioned recordings from the Godot master bus. Raised Sentinel fire and gave drone hits a delayed metallic ring. The first run logged a Metal fence timeout and writing PNGs during recording interrupted the timing. Buffered the frames and saved them afterwards. Seven simultaneous drone destructions initially clipped. Shared gain across identical cues in one physics tick and merged shield transients within 40 ms. Fast headless runs retained unfinished audio playbacks on exit. Changed local voices to unpanned 3D players and skip playback on the headless Dummy driver outside movie export. Repeated the ten arena regression scripts without audio cleanup warnings.

Godot 4.8 headless import, squad checks, Terminal editor open and rendered menu test passed. Reverted automatic editor changes to the sky import and project setting order. Ran [the audio test](arenas/terminal/tests/combat_audio_test.gd) at normal speed on Metal with --resolution 1920x1080 --disable-vsync and a fresh output directory. Checked misses, incoming beam, shield hit, five pulses, destruction, cover, synchronized volley, cell blast and reset. The final stereo mix peaked at −9.91 dBFS. Saved the 6.99 s mix and three full HD frames in progress_diary/45_audio/. Updated README and [the diary](progress_diary/index.html#combat-audio). Playwright checked both galleries, audio playback, links, enlarged navigation and layouts at 1440 and 390 px. No jobs pending.

## 28 December 2026 · Stage 46 · Manta engine and obstacle sounds

Started 27 December. Generated original 48 kHz mono turbine, exhaust, clang and slam files with `python3 art_source/flight_sounds.py`. Verified Godot imported the four-second loops and left both impacts as one-shots. Added [FlightAudio](vehicles/audio/flight_audio.gd) to vehicles/attack_craft.tscn and exposed thrust and obstacle closing speed from vehicles/flight.gd. Floor contacts, speeds below 2 m/s and repeat strikes within 160 ms stay quiet. No changes to damage or rebound.

The first [Terminal flight test](arenas/terminal/tests/flight_audio_test.gd) sampled the slower strike too early and left active voices at shutdown. Waited for the second collision and freed the scene before quitting. Auditioned the master recording and reduced exhaust by 3 dB to leave room for cannon fire. The final Metal replay with --resolution 1920x1080 --disable-vsync passed idle, acceleration, brake, 61.11 and 5.30 m/s impacts, game over, restart and sustained wall contact. The 7.47 s stereo recording peaked at −4.92 dBFS.

Godot 4.8 --headless --path . --import and ten arena regression scripts passed. Opened Terminal and District practice in the editor, reverted automatic sky import and settings reorder, then reran import. Rendered District practice, combat audio and the menu test covering four arenas, defeat, relaunch and victory. Updated README and saved flight.wav, thrust.png and rebound.png from the running game in [stage 46](progress_diary/index.html#flight-audio). Playwright verified both galleries at 1440 and 390 px, local links, playback, enlarged images and navigation. No jobs pending.

### 28 December 2026 · Stage 46 jet engine revision

Reworked art_source/flight_sounds.py and vehicles/audio/flight_audio.gd with filtered compressor bands, rising blade tones and a deeper exhaust layer. Regenerated the loops, verified both hull WAV checksums were unchanged and ran Godot 4.8 headless import. The first Terminal replay lost sustained thrust. Updated the flight audio test to reassert held input each physics tick. The rerun passed both impacts, reset and shutdown. Listened to the 7.48 s mix (−4.44 dBFS peak) and checked the thrust and rebound frames. Added [the revised recording](progress_diary/46_flight_audio/jet.wav) beside the original in stage 46, retaining its screenshots for the same route. Updated README and PLAN. Playwright checked both gallery layouts at 1440 and 390 px, links, enlarged views and jet playback. No jobs pending.

### 28 December 2026 · Stage 46 arena music

Enabled native MP3 looping from zero for the user-supplied [Squelching_Acid](music/Squelching_Acid.mp3). No separate credits or license were supplied. ArenaMusic in arenas/shared/flight_base.tscn plays at −18 dB in practice and duels. The two Terminal sound-effect tests clear the stream before entering the tree to keep isolated recordings. Updated README and PLAN.

Godot 4.8 headless import passed. Opened District practice in the editor and reverted its incidental project settings reorder. A rendered practice check sought near the 226.824 s end and observed playback advance from 226.59 to 0.60 s while still playing. Extended ui/title/tests/menu_test.gd to check music on launch and release on return. The rendered run passed all four arenas, defeat, relaunch and victory. A variable-rate District test failed its cockpit rain timing check and was stopped. The normal --fixed-fps 60 run passed but reported unfinished audio on exit. Disabling autoplay during tree entry was too late. Started playback in _ready outside headless Dummy tests and freed the final menu test arena before exit. Both final runs passed cleanly. No visual changes or pending jobs.

### 28 December 2026 · Stage 46 mix adjustment

Reduced both jet layers by 4 dB in vehicles/audio/flight_audio.gd and raised ArenaMusic from −18 to −14 dB in arenas/shared/flight_base.tscn. Weapon and impact levels are unchanged. Updated README and PLAN. Godot 4.8 headless import passed. Ran a temporary copy of the Terminal flight audio test on Metal with music enabled at 65 seconds into the track. Checked live levels, thrust, cannon and hull impacts. The replay peaked at −4.91 dBFS without clipping. No jobs pending.

### 28 December 2026 · Stage 46 second mix adjustment

Lowered FlightAudio engine_db from −4 to −12 dB and raised ArenaMusic in flight_base.tscn from −14 to −8 dB. Updated README and PLAN. Godot 4.8 headless import passed. Temporary Terminal tests with music at 65 and 95 seconds passed without clipping. Flight peaked at −5.23 dBFS. The first combat test exited with active audio resources. Freed the arena and waited 400 ms in the temporary test before exit. The clean rerun peaked at −8.78 dBFS. No jobs pending.

### 28 December 2026 · Stage 46 engine trim

Raised engine_db in vehicles/audio/flight_audio.gd by 2 dB to −10 dB. Updated README and PLAN. Godot headless import and Terminal flight audio checks passed with music still at −8 dB and impact trim at 0 dB. Peak −4.74 dBFS. No jobs pending.

### 28 December 2026 · Stage 46 title music

Added the supplied [Squelching_Acid_Drive](music/Squelching_Acid_Drive.mp3) to ui/title/title.tscn at −8 dB using the existing music script and MP3 looping from zero. The menu owns the player so it stops on launch and starts fresh on return. Updated README and PLAN. Godot 4.8 headless import and editor open passed. Reverted the editor’s unrelated rendering setting reorder. A rendered title check observed playback go from 257.77 to 0.57 seconds across the loop. Extended ui/title/tests/menu_test.gd and verified both track paths, playback and player cleanup across all four arenas. Game over, relaunch and victory checks passed. No visual changes or pending jobs.

### 28 December 2026 · Stage 47 tagged releases

Created [release.yml](.github/workflows/release.yml) and [export presets](export_presets.cfg). A tag push builds with checksum-verified Godot 4.8 tools. Independent publication jobs use scoped permissions for the two desktop ZIPs and the Pages artifact. Enabled ETC2/ASTC alongside desktop compression in project.godot. Godot --headless --path . --import refreshed 13 texture metadata files without changing UIDs or import parameters. The initial Go cache was blocked by the sandbox. Installed actionlint in a temporary directory and validated the workflow.

Downloaded the official 4.8 template archive, verified SHA-256 and used temporary custom template paths in an isolated project copy. All three --export-release commands passed. The first Chromium run reached District but reported unsupported fog shaders and screen-space AA. Limited fog volumes in arena_base.gd and the four arena scripts to Forward+, delayed loading the fog shader and disabled screen-space AA on Web. Exported again. The sandbox denied moving an older temporary Mac ZIP to Trash, so repeated the build at a fresh path. Verified the ad hoc signature and ARM64 Mach-O, launched the app on Metal and opened District in the editor. Verified the Windows PE32+ x86-64 executable, data pack and ZIP integrity. All ten fixed-rate arena tests passed.

Served the single-threaded web build locally beneath /GDTrexWarrior3D-AI/ and launched District from the menu in Chromium. The second run logged only browser readback performance warnings. Saved title.png and district.png in [stage 47](progress_diary/index.html#web-release). Playwright checked the galleries, local links, enlarged views and navigation at 1440 and 390 px. Updated README and PLAN. No tag pushed and no public deployment. Windows execution and the live GitHub jobs remain unverified. No jobs pending.

### 28 December 2026 · Stage 47 Pages galleries

Updated [the tag workflow](.github/workflows/release.yml) to check out art_concept and progress_diary and copy both into the Pages artifact alongside the web export. Included three arena files linked from the diary and added a site size summary and warning above 950 MB. Added links for browser play, latest desktop downloads, the diary and concept art under the README heading. Updated PLAN.

Actionlint and git diff --check passed. A local copy of the complete Pages site measured 966,891,484 bytes. Verified the three Pages paths against the staged files. Playwright served the project path on localhost and checked both galleries at 1440 and 390 px, local references, navigation and enlarged images. No deployment or tag pushed. No jobs pending.

### 28 December 2026 · Stage 47 Pages deployment investigation

The v0.1.0 tagged run 52194549235 built the exports, uploaded the Pages artifact and published the desktop release. Pages job 161403343420 failed creating the deployment with HTTP 404 and a message to ensure GitHub Pages is enabled. Its Pages and OIDC permissions were present. The workflow already documents choosing GitHub Actions as the Pages source; enabling Pages requires administrator configuration, and configure-pages cannot enable it with the built-in token. Added recovery guidance to README and updated PLAN. An administrator must check the settings and retry the failed job before the artifact expires, or publish a fresh tag. Hosted deployment remains unverified. No jobs pending.

Checked the referenced local files, `git diff --check` and secret scan; all passed. Proposed commit: `Document Pages deployment recovery`.
