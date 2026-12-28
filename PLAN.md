# Development plan

## Resume here

**28 December 2026 · Stage 47 deployment blocked.** The [tag workflow](.github/workflows/release.yml) built the macOS ARM64, Windows x64 and web exports and published the desktop release for v0.1.0, but its Pages deployment returned 404. [Browser captures](progress_diary/index.html#web-release) show local playback, not a hosted deployment.

**Next release check** — An administrator must check [Pages deployment settings](README.md#tagged-releases), then rerun the failed Pages job while its artifact is available or publish a fresh tag. Verify all four README shortcuts, the hosted game and release downloads after publication and launch the Windows package on x64 hardware. No jobs pending. Earlier follow-ups include extended audio tests, second-GPU fog performance and the Waterfront particle warning.

**Editor note** — If an open scene still shows the old road material or a `cell_metres` error, save work and use **Project → Reload Current Project**.

The [work log](WORKLOG.md) records previous steps and checks. The milestones below are proposed work. Adjust them as playtests and user decisions change the design.

**Visual record** — The [progress diary](progress_diary/index.html) covers stages 00–47. Both offline galleries passed desktop and phone checks on 28 December 2026. Add at least two distinct screenshots per new stage.

## First playable match

### 0. Foundation

- [x] Establish a Godot 4.8 project with Forward+ and Jolt Physics.
- [x] Document the attack spacecraft and urban pursuit direction.
- [x] Archive the rooftop and street-level concept studies and verify the gallery.
- [x] Set up the development plan and work log.

### 1. Flight and camera views

- [x] Build the test scene described above and set the main scene.
- [x] Add a placeholder spacecraft, Input Map actions, thrust, strafing, braking, and collision.
- [x] Define the [three flight views](README.md#flight-views).
- [x] First person — hide all player craft geometry, including the cockpit, even while banking.
- [x] Cockpit — place the camera at seated eye level and block out the canopy frame and instruments.
- [x] Chase — frame the craft from behind, show its bank, and keep the camera clear of walls.
- [x] Add an Input Map action to cycle views in flight. Document the binding and verify that switching preserves velocity and heading.
- [x] Verify speed-sensitive steering and fly the loop at full thrust in both directions at the 220 km/h speed setting in each view. Check doorway clearance, camera clipping, and exit visibility.
- [x] Add inertial coasting, glancing rebounds and short jumps. Verify landing on the amber platform and dropping back to the road.
- [x] Prototype adjustable turn banking in first person and cockpit view. Keep the chase horizon level. Verify faster turns and recovery within 1° after 0.25 s.

### 2. Combat and round flow

- [x] Add a pursuing drone, one weapon, shields, and hit feedback. Verify weapon aim across all three views.
- [x] Add a HUD, win and loss conditions, and immediate restart.
- [x] Test both outcomes and verify that restart clears projectiles and resets shields and cooldowns.
- [x] Alternate left and right pulse shots and verify both origins and hits in each view.

### 3. Route choices

- [x] Place a shield pad on the exposed route and a destructible power cell near cover.
- [x] Make cooldowns and blast range visible. Test whether both routes are worth taking during a chase.

### 4. First finished stretch

- [x] Establish [Blue hour](art_concept/03_blue_hour.png) as the lighting and material reference for cinematic cyberpunk realism.
- [x] Add [Clear skies](art_concept/04_clear_skies.png) as a sunny daylight companion to Blue hour.
- [x] Explore a reflective, organic hull in [Manta](art_concept/05_manta.png).
- [x] Combine the curved hull and exposed weapon pods in [Armored Manta](art_concept/06_armored_manta.png). All three hulls remain candidates.
- [x] Adopt OpenAI Image Generation for initial concepts and local ComfyUI for controlled variations and asset production.
- [x] Test local ComfyUI variations of study 06. Use 0.30 denoise as a starting point for similar refinements and check weapon details.
- [x] Model the attack craft and detail the boulevard-to-warehouse transition.
- [x] Check target visibility against wet pavement, neon signs, and shadowed interiors.
- [x] Compare frame times along the same route before and after the lighting pass. Archive representative gameplay captures separately from concept studies.

### 5. Express circuit and Manta detailing

- [x] Expand the district, minimap and pursuit grid. Test both circuits at full speed and pursuit through a cross street.
- [x] Refine the craft in Blender, adjust the chase view and raise the default resolution to 1920 × 1080.
- [x] Capture the new route and ship in the progress diary.

### 6. Sentinel and ruins

- [x] Model the Sentinel around its existing collision and firing point. Check the warning ring in all three views.
- [x] Detail the ruined route while preserving jump clearance, cover and sightlines. Repeat the performance check and add at least two diary captures.

### 7. Cockpit

- [x] Refine the cockpit frame and instruments. Check the reticle, incoming shots and landing visibility while turning and jumping.
- [x] Verify all three camera modes, benchmark the cockpit and record at least two gameplay frames.

### 8. Combat feedback

- [x] Distinguish shield hits and scenery impacts while keeping the reticle and warning ring visible.
- [x] Test effect cleanup on restart, check all three views and capture at least two gameplay frames.

### 9. 3D cockpit and head-up display

- [x] Build an editable Blender cabin, attach it to the pilot camera and project larger instruments onto curved glass.
- [x] Check visibility across views, compare the ruins benchmark and repeat the stage 07 captures.

### 10. Forward seat

- [x] Rebuild the console around study 11 with open gauges, glass droplets, a compass and a banking miniature Manta.
- [x] Verify altitude, speed, switching views, the eastern benchmark and gameplay comparisons.

### 11. Physical cabin and weather

- [x] Model the cockpit parts in Blender, texture them in Godot and wrap the gauges around curved glass.
- [x] Add optional rain and gate sparse drops on exposure to the sky.
- [x] Test the warehouse transition, compare frame times and record four gameplay frames.

### 12. Compact cockpit dials

- [x] Halve both dial diameters and combine speed and altitude on the left.
- [x] Show shield energy on the right and verify damage, recharge, defeat and reset.

### 13. Swept cockpit and Manta projection

- [x] Sweep the sill and ceramic panels forward, then move both dials and their reflections outward.
- [x] Project the full flight mesh, synchronize its tint with the shield gauge and verify damage and reset.

### 14. Hologram hit feedback

- [x] Make the hull translucent and keep engine cores visible.
- [x] Flash red on player damage and fade to the live shield color. Verify repeated hits and restart.

### 15. Round finish

- [x] Add a brief Sentinel destruction effect. Check the win banner and restart during the burst.
- [x] Verify defeat and simultaneous blast outcomes. Record two or more gameplay frames.

### 16. Flipbook explosion

- [x] Integrate the requested fire and smoke animation with the existing destruction effect.
- [x] Check the three camera views, restart, lighting and smoke size. Record comparative captures.

### 17. Larger fire and smoke

- [x] Double the plume size and check all three views on the Express route.

### 18. Shared flight HUD

- [x] Share flight and shield data, enlarge flat gauges and keep the curved cockpit intact.
- [x] Check the compass and projected Manta across cameras and save matched replays.

### 19. Closer chase camera

- [x] Adjust the chase offset and check clearance, aiming and framing across the flight route.

### 20. Lower chase view

- [x] Lower the chase camera, move it forward and check the HUD and close passes.

### 21. Shield dial

- [x] Remove the horizontal shield bar and verify the circular gauge and percentage.

## Arena design and combat HUD

The current district is a playable prototype. Its flat façades, repeated neon gates and uniform pavement still fall short of the concept art. Establish the visual standard on one playable route before applying it across the arena.

### 22. Blue hour boulevard and warehouse

- [x] Match the chase camera and approach angle in [Blue hour](art_concept/03_blue_hour.png) as closely as gameplay allows. Record the current approach, warehouse interior and exit for comparison.
- [x] Block out a boulevard with a wider view of the skyline, an elevated crossing and a broken warehouse façade. Give pilots a choice between a direct pursuit through the breach and a covered flank. Test both routes at 220 km/h in all three views.
- [x] Shape the drivable surface itself. Let the boulevard climb to a broad crest that reveals the warehouse, then descend toward the breach. Dip the flank into a sheltered loading lane that climbs back to the warehouse floor.
- [x] Tune hover response so the Manta pitches gently uphill and downhill, feels light over a crest and settles smoothly in dips. Test slow and full-speed passes in both directions. Check for scraping, camera jolts, unintended launches and missed jump inputs. Keep targets and landings in sight.
- [x] Replace the repeated B / 01 gates with exposed steel trusses, fractured concrete, roof openings and a suspended crane. Keep debris outside the flight path and frame the far exit between columns.
- [x] Break up wet asphalt reflections with patches of standing water, road wear and painted markings. Contrast warm shafts of warehouse light with the cooler street. Check that spray, haze and signs leave drones and incoming shots readable.
- [x] Compare the same moving approach and still frames with the concept and the original build. Record frame times on the same hardware and list remaining visual gaps before expanding the work.

## Environment production

Keep the stage 22 blockout available for movement, combat and performance comparisons. Build the detailed replacement one stretch at a time. Review the [rendering targets](README.md#environment-rendering-targets) from moving gameplay cameras before extending the work to other routes.

### 23. Environment concept art and material studies

- [x] Compare the [rooftop](art_concept/01_rooftop.png) and [street pursuit](art_concept/02_pursuit.png) proportions with B / 01. Explore [five larger settings](art_concept/index.html#rain-market) with open horizons, longer sightlines and islands of cover.
- [x] Prototype a larger arena separately from B / 01. Compare room to maneuver at 220 km/h using the same ship, camera and flight settings.

- [x] Compare the same [approach in dry weather and rain](art_concept/index.html#waterfront-rain) at blue hour. The images are concept references. Small details vary between frames.
- [x] Study the [crane hall](art_concept/index.html#crane-hall), broken railway, high shortcut, harbor drains and [skyline](art_concept/index.html#high-flank).
- [x] Capture [surface details](art_concept/index.html#waterfront-materials) and separate geometry, texture and decal work in the [arena brief](arenas/industrial_waterfront/README.md).

### 24. Modular architecture and PBR materials

- [x] Verify the three Industrial Waterfront routes in a removable blockout. Begin at four metres per navigation cell, with 90–120 m clear routes and a turning apron at least 160 m wide. Check the crane opening, shortcut crest and quay turn with a moving pilot and a pursuing drone.
- [x] Build the first editable crane bay with a bolted joint, curb, drain, lamp, ducts, walkway and signage. Compare the procedural finishes under neutral and evening lighting and time the approach.
- [x] Build a reusable entrance crane and roof truss above the first bay with separate collision. Check the retracted hook, drum, end trucks and bearing alignment in the running scene.
- [x] Refine concrete edges, faded paint, drain bars and wet pavement on the first module without changing collision. Compare close views and 220 km/h passes under neutral and evening lighting.
- [x] Add weld relief, corrosion streaks, scuffed lamp housings and masked cyan diffusers. Compare close and full-speed passes in neutral and evening lighting.
- [x] Start the physically based rendering (PBR) library with mapped concrete and painted steel. Record source, license and real-world scale. Compare base color, normal, roughness, metallic and ambient occlusion against the procedural versions.
- [x] Add reusable emission masks for lights and signs.
- [x] Compare materials on actual mesh sections in neutral light and under the blue street and warm warehouse lights. Test near the ground and at flight speed for obvious tiling, texture stretching, shimmer and lost detail.

### 25. Cinematic playable boulevard and warehouse

- [x] Compare rolling approaches at 220 km/h. Waterfront has 104 m lanes, a 96 m ridge opening and 320 m aprons with at least 160 m flat. Tested the south turn, crest landing and pursuit against the narrower B / 01 reference.
- [x] Assemble four adjacent Waterfront bays beneath and beyond the entrance crane. Checked repetition in neutral and evening light, crest jump, shield pad recharge, entry clearance and pursuit.
- [x] Link rain, local exposure and surface wetness. Start with rough dry asphalt. Darken exposed pavement and concrete, reduce roughness unevenly and collect water in low spots. Let surfaces dry gradually after rain stops. Test dry sheltered areas, roof openings and runoff at the entrance.
- [x] Drive rain impacts, ripples, spray and windshield drops from local conditions. Tie spray to speed, hover height and water on the road.
- [x] Place steam at vents and drifting dust in interior light shafts. Checked dry and rainy passes in all three views.
- [x] Tune Waterfront lighting, reflections, color grading and bloom. Check the threshold, pad and incoming fire in three views.
- [x] Test depth of field on deliberate focus shots and adjustable motion blur at speed. Keep HUD text, drones, projectiles, openings and landing edges readable in all three views.
- [x] Compare matched dry, rainy, sheltered and drying runs with stage 22 and the new studies. Record full-speed footage or frame sequences and benchmark the same 1080p route with the effects enabled and disabled. Use 60 fps as the initial performance target.
- [x] Review the result against the concept art before extending it across the district. Record unresolved differences in the work log.

### 26. Extend the arena redesign

- [x] Revisit the [B / 01 comparison](progress_diary/index.html#boulevard), break up the northern skyline and add [layered signs](progress_diary/index.html#skyline).
- [x] Refine [chipped masonry, warm roof light and wet reflections](progress_diary/index.html#roof-light) toward [Blue hour](art_concept/03_blue_hour.png).
- [x] Give the [Express circuit](progress_diary/index.html#express-gates) a distinct skyline and route landmarks.
- [x] Review [Express depot cover](progress_diary/index.html#depot-turn) during pursuit at all four flat turns.
- [x] Frame the [eastern shortcut](progress_diary/index.html#fallen-floors) with collapsed floors and exposed rebar. Add skyline cranes and check pillar cover.
- [x] Prototype a [banked Express bend](progress_diary/index.html#banked-turn) and compare drone tracking, cover and clearance with the flat turn.
- [x] Prototype the [collapsed road](progress_diary/index.html#collapsed-road) and check pursuit, jump clearance and cover in the eastern ruins.
- [x] Reproduce and fix the [Sentinel blocking the chase camera](progress_diary/index.html#close-pass) near X −38, Z −12. Verify targeting, collision, view switches and restart.
- [x] Fly [both circuits in each view](progress_diary/index.html#circuit-run). Check jumps, pursuit, target visibility and route recognition at speed. Compare gameplay captures and frame times with the earlier routes.
- [x] Check [mesh levels of detail, visibility ranges, occlusion and texture memory](arenas/district/tests/circuit_run.md#visibility-audit) across the district. Watch for sudden changes in distant silhouettes, reflections and shadows during fast turns.

## Combat HUD and additional arenas

### 27. Short-range forward radar

- [x] Replace the upper-right north-up map in all three views with a small forward sector. Anchor the ship at the bottom center and rotate contacts with its heading. Show only the nearby area ahead of the nose.
- [x] Clip nearby routes, drone contacts, pads and blast zones to the sector. Keep urgent blast warnings independent of radar coverage.
- [x] Tune range and angle in flight. Check that contacts enter and leave at the correct edges during turns, strafing and reversing. Verify that distant and rear contacts stay hidden.
- [x] [Enlarge the radar](progress_diary/index.html#radar-size) to a 216 px radius and blend the sector at 66% opacity.
- [x] Keep the [Waterfront radar sector](progress_diary/index.html#radar-blur) clear of scenery motion blur in all views.

### 28. Shield level above each drone

- [x] Remove the single DRONE meter below the map. Project a compact shield indicator above each visible drone in all three views, clear of its aiming brackets and firing warning.
- [x] Enlarge the Sentinel shield bar and point count and remove the black panel.
- [x] Track current and maximum shields by drone identity. Keep damage and reset state in combat logic. Hide indicators behind cover, outside the view and on destruction.
- [x] Test two drones with different shield levels crossing paths. Keep labels distinguishable, hit one drone and verify only its reading changes. Check destruction and restart for stale indicators.

### 29. Clear skies arena

- [x] Build a separate [Clear skies](art_concept/04_clear_skies.png) flight blockout with an elevated street, two ramps and a shaded industrial hall. Keep Blue hour playable.
- [x] Run full-speed laps through sunlight and shade in three views and record baseline frame times.
- [x] Add an independently launchable [Clear skies battle scene](arenas/clear_skies/duel.tscn) and verify pursuit across elevation changes.
- [x] Refine dry pavement, tower silhouettes, signage and hall lighting after the combat blockout passes.
- [x] Verify drone indicators, radar, holograms and projectiles against bright and shadowed backgrounds. Record gameplay captures and frame times along a repeatable route.

## Title screen and preflight

### 30. Title screen concept art

- [x] Create two cinematic 16:9 studies for a hybrid 3D and 2D title screen. Explore a sheltered hovercraft garage with overhead service arms and an open pit stop overlooking the neon district. Use the [Armored Manta](art_concept/06_armored_manta.png) and [Blue hour](art_concept/03_blue_hour.png) as visual references.
- [x] Frame the hovering ship in a three-quarter view. Use work lights to pick out the reflective hull, swept wings and weapon pods. Leave space beside the ship for the game title, player name, level selector and launch button, with a readable controls guide along the bottom.
- [x] Compare both layouts at gameplay resolution with the menu text in place. Archive the numbered studies in the [concept gallery](art_concept/index.html) and select a composition before modeling the bay.

### 31. Playable title screen

- [x] Build the chosen bay in Godot with the [3D Manta](vehicles/manta.glb) hovering at idle. Layer a 2D menu over the scene so the ship stays visible while the player sets up a flight.
- [x] Show the game title and [flight controls](README.md#controls). Let the player enter a pilot name, select a playable level by name and preview image, then launch into that arena.
- [x] Verify keyboard and mouse navigation, name entry without triggering flight controls, loading the selected level and returning to the title screen. Check the layout at multiple aspect ratios and capture the menu and level selection in the progress diary.

### 32. Return after defeat

- [x] Return to the service bay when the player loses all shields. Release mouse capture, preserve the current menu selection and verify a clean relaunch and unchanged victory restart.

### 33. Confirm Game Over

- [x] Replace the timed return with a centered Game Over prompt. Ignore key repeats, releases and pointer movement. Verify input confirmation, pilot and arena retention, relaunch and victory restart.

### 34. Service bay and rotating Manta

- [x] Add slow rotation with idle hover and verify the ship clears the menu through a full revolution.
- [x] Rebuild the bay with textured steel, hanging service tools, city rain, reflected lighting and low mist. Compare the same camera route and capture two angles.

### 35. Service bay menu and camera

- [x] Make the menu more transparent, add subtle camera motion and verify that the ship stays clear of the controls throughout the turn.

### 36. Standalone service bay

- [x] Extract the Manta, camera and service bay script into a reusable scene. Verify the standalone preview and the title screen with its menu.

### 37–40. Arena lighting and materials

- [x] 37. Compare B / 01 District with the blue hour and pursuit studies. Balance reflections and warehouse contrast.
- [x] 38. Compare Terminal with the Leviathan study. Align sunlight, sky and apron highlights.
- [x] 39. Check the Waterfront approach, hall and rain against studies 17–19.
- [x] 40. Compare Clear skies with study 04. Check shadows and the transition indoors.
- [x] Record matched gameplay views and route timings. Verify the offline comparison and diary on desktop and phone layouts.

### 41. Distant architecture and large structures

- [x] Add varied tower silhouettes, window depth and structural detailing to the four arenas.
- [x] Check two angled views per arena against the previous build and concept art. Verify flight routes and document the capture option.

### 42. Sentinel squads and recharge routes

- [x] Replace enemy projectile boxes with luminous traveling beams and reduce shield loss to five points per hit.
- [x] Place 2, 3, 5 and 7 drones and the same number of independent shield pads in District, Clear skies, Waterfront and Terminal respectively.
- [x] Show remaining drones and pickup cooldowns. Verify routes, all 20 hits, defeat, last-drone victory, restart and four gameplay captures.

### 43. Animated volumetric fog

- [x] Add moving layers to all four arenas and a bounded sea bank on Waterfront.
- [x] Review chase, interior and skyline views, compare route frame times and verify time-lapse playback.

### 44. Beam momentum

- [x] Apply incoming beam velocity in proportion to points lost, with a larger response at lower starting charge.
- [x] Verify directional hits in all four arenas, wall rebound, shield pickup after a hit, game over and restart. Capture matched side hits.

### 45. Combat sound effects

- [x] Synthesize original cannon, beam, shield, armour, scenery and explosion sounds.
- [x] Connect combat signals, position external sources in 3D and clear voices on restart.
- [x] Check simultaneous hits and seven-drone fire, record the game mix and verify the diary player.

### 46. Manta flight audio

- [x] Drive turbine and exhaust loops from speed and thrust in duels and practice.
- [x] Scale wall and ceiling impacts by closing speed and suppress resting contact.
- [x] Test braking, both impact sounds, shutdown and reset. Record the mix and verify the diary.
- [x] Refine the jet compressor and exhaust roar and compare both recordings on the same route.
- [x] Loop the supplied music in practice and duels, verify playback across the end and stop on menu return.
- [x] Loop the title track and verify the switch to and from all four arenas.

### 47. Tagged desktop and browser releases

- [x] Add Godot 4.8 presets and a tag-only workflow with separate release and Pages jobs.
- [x] Export all three targets locally, verify architectures, launch macOS and check the WebGL menu and District.
- [x] Include both galleries and the three linked arena files. Verify the README paths against a local site copy. Monitor the combined size (967 MB).
- [ ] Verify the first hosted deployment and run the Windows build on Windows.
