# Development plan

## Resume here

**25 December 2026 · Shield dial simplified.** Press F5 and fly into B / 01 to see the [circular gauge](progress_diary/index.html#shield-dial) respond to a hit. Press V to cycle through the three views.

**Next step** — Proposed milestone 22, a clear daylight lighting option based on [Clear skies](art_concept/04_clear_skies.png).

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

### 22. Clear daylight (proposed)

- [ ] Add a selectable sunny lighting preset while keeping blue hour as the default.
- [ ] Check combat cues and hologram readability in all three views. Compare the same camera route and capture both conditions.
