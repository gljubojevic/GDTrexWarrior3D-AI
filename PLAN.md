# Development plan

## Resume here

**25 December 2026 · Shield dial simplified.** Press F5 and fly into B / 01 to see the [circular gauge](progress_diary/index.html#shield-dial) respond to a hit. Press V to cycle through the three views.

**Next step** — Milestone 22. Compare the [current B / 01 approach](progress_diary/21_shield/chase.png) with [Blue hour](art_concept/03_blue_hour.png). Block out a rolling boulevard and a lower loading lane, then fly both at speed before detailing the district.

The [work log](WORKLOG.md) records previous steps and checks. The milestones below are proposed work. Adjust them as playtests and user decisions change the design.

**Visual record** — The [progress diary](progress_diary/index.html) covers stages 00–21. Add at least two distinct screenshots per new stage.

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

- [ ] Match the chase camera and approach angle in [Blue hour](art_concept/03_blue_hour.png) as closely as gameplay allows. Record the current approach, warehouse interior and exit for comparison.
- [ ] Block out a boulevard with a wider view of the skyline, an elevated crossing and a broken warehouse façade. Give pilots a choice between a direct pursuit through the breach and a covered flank. Test both routes at 220 km/h in all three views.
- [ ] Shape the drivable surface itself. Let the boulevard climb to a broad crest that reveals the warehouse, then descend toward the breach. Dip the flank into a sheltered loading lane that climbs back to the warehouse floor.
- [ ] Tune hover response so the Manta pitches gently uphill and downhill, feels light over a crest and settles smoothly in dips. Test slow and full-speed passes in both directions. Check for scraping, camera jolts, unintended launches and missed jump inputs. Keep targets and landings in sight.
- [ ] Replace the repeated B / 01 gates with exposed steel trusses, fractured concrete, roof openings and a suspended crane. Keep debris outside the flight path and frame the far exit between columns.
- [ ] Break up wet asphalt reflections with patches of standing water, road wear and painted markings. Contrast warm shafts of warehouse light with the cooler street. Check that spray, haze and signs leave drones and incoming shots readable.
- [ ] Compare the same moving approach and still frames with the concept and the original build. Record frame times on the same hardware and list remaining visual gaps before expanding the work.

### 23. Short-range forward radar

- [ ] Replace the upper-right north-up map in all three views with a small forward sector. Anchor the ship at the bottom center and rotate contacts with its heading. Show only the nearby area ahead of the nose.
- [ ] Clip nearby routes, drone contacts, pads and blast zones to the sector. Keep urgent blast warnings independent of radar coverage.
- [ ] Tune range and angle in flight. Check that contacts enter and leave at the correct edges during turns, strafing and reversing. Verify that distant and rear contacts stay hidden.

### 24. Shield level above each drone

- [ ] Remove the single DRONE meter below the map. Project a compact shield indicator above each visible drone in all three views, clear of its aiming brackets and firing warning.
- [ ] Track current and maximum shields by drone identity. Keep damage and reset state in combat logic. Hide indicators behind cover, outside the view and on destruction.
- [ ] Test two drones with different shield levels crossing paths. Keep labels distinguishable, hit one drone and verify only its reading changes. Check destruction and restart for stale indicators.

### 25. Extend the arena redesign

- [ ] Apply the visual standard from B / 01 to the Express circuit and eastern ruins. Give each route a recognizable skyline, landmarks and cover. Use collapsed floors and exposed rebar to frame shortcuts through demolished buildings.
- [ ] Try a banked Express bend and a sloping section of collapsed roadway in the ruins. Check that the changes in elevation create opportunities to break pursuit and that drones can follow both routes.
- [ ] Fly both circuits in each view. Check jumps, pursuit, target visibility and navigation with the local radar. Compare gameplay captures and frame times with the earlier routes.

### 26. Clear skies arena (proposed)

- [ ] Explore [Clear skies](art_concept/04_clear_skies.png) as a separate selectable battle arena. Keep Blue hour playable. Sketch a distinct layout with elevated sunlit streets, descending ramps and shaded industrial interiors.
- [ ] Test the new layout in blockout before detailing it. Use dry weathered asphalt, crisp ship shadows and bright signage. Check the transition from sunlight to deep shade in all three views.
- [ ] Verify drone indicators, radar, holograms and projectiles against bright and shadowed backgrounds. Record gameplay captures and frame times along a repeatable route.

## Title screen and preflight

### 27. Title screen concept art

- [ ] Create two cinematic 16:9 studies for a hybrid 3D and 2D title screen. Explore a sheltered hovercraft garage with overhead service arms and an open pit stop overlooking the neon district. Use the [Armored Manta](art_concept/06_armored_manta.png) and [Blue hour](art_concept/03_blue_hour.png) as visual references.
- [ ] Frame the hovering ship in a three-quarter view. Use work lights to pick out the reflective hull, swept wings and weapon pods. Leave space beside the ship for the game title, player name, level selector and launch button, with a readable controls guide along the bottom.
- [ ] Compare both layouts at gameplay resolution with the menu text in place. Archive the numbered studies in the [concept gallery](art_concept/index.html) and select a composition before modeling the bay.

### 28. Playable title screen

- [ ] Build the chosen bay in Godot with the [3D Manta](vehicles/manta.glb) hovering at idle. Layer a 2D menu over the scene so the ship stays visible while the player sets up a flight.
- [ ] Show the game title and [flight controls](README.md#controls). Let the player enter a pilot name, select a playable level by name and preview image, then launch into that arena.
- [ ] Verify keyboard and mouse navigation, name entry without triggering flight controls, loading the selected level and returning to the title screen. Check the layout at multiple aspect ratios and capture the menu and level selection in the progress diary.
