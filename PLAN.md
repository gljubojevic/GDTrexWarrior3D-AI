# Development plan

## Resume here

**24 December 2026 · Preproduction complete for the first prototype.** The [visual direction](README.md) and [concept gallery](art_concept/index.html) are in place. Godot has no main scene, gameplay scripts, or controls yet. No prototype work is in progress. No known blockers.

**Next step when development resumes** — Build a simple test scene with a straight boulevard, a warehouse opening, and a return path through a broken wall. Use primitive meshes and collision. Check the scale in all three views with a placeholder attack craft before adding detail.

The [work log](WORKLOG.md) records previous steps and checks. The milestones below are proposed work. Adjust them as playtests and user decisions change the design.

## First playable match

### 0. Foundation

- [x] Establish a Godot 4.8 project with Forward+ and Jolt Physics.
- [x] Document the attack spacecraft and urban pursuit direction.
- [x] Archive the rooftop and street-level concept studies and verify the gallery.
- [x] Set up the development plan and work log.

### 1. Flight and camera views

- [ ] Build the test scene described above and set the main scene.
- [ ] Add a placeholder spacecraft, Input Map actions, thrust, strafing, braking, and collision.
- [x] Define the [three flight views](README.md#planned-flight-views).
- [ ] First person — hide all player craft geometry, including the cockpit, even while banking.
- [ ] Cockpit — place the camera at seated eye level and block out the canopy frame and instruments.
- [ ] Chase — frame the craft from behind, show its bank, and keep the camera clear of walls.
- [ ] Add an Input Map action to cycle views in flight. Document the binding and verify that switching preserves motion and aim.
- [ ] Fly the loop in both directions at speed in each view. Check doorway clearance, camera clipping, and exit visibility.

### 2. Combat and round flow

- [ ] Add a pursuing drone, one weapon, shields, and hit feedback.
- [ ] Add a HUD, win and loss conditions, and immediate restart.
- [ ] Test both outcomes and verify that restart clears projectiles and resets shields and cooldowns.

### 3. Route choices

- [ ] Place a shield pad on the exposed route and a destructible power cell near cover.
- [ ] Make cooldowns and blast range visible. Test whether both routes are worth taking during a chase.

### 4. First finished stretch

- [x] Establish [Blue hour](art_concept/03_blue_hour.png) as the lighting and material reference for cinematic cyberpunk realism.
- [x] Add [Clear skies](art_concept/04_clear_skies.png) as a sunny daylight companion to Blue hour.
- [x] Explore a reflective, organic hull in [Manta](art_concept/05_manta.png).
- [x] Combine the curved hull and exposed weapon pods in [Armored Manta](art_concept/06_armored_manta.png). All three hulls remain candidates.
- [x] Adopt OpenAI Image Generation for initial concepts and local ComfyUI for controlled variations and asset production.
- [x] Test local ComfyUI variations of study 06. Use 0.30 denoise as a starting point for similar refinements and check weapon details.
- [ ] Model the attack craft and detail the boulevard-to-warehouse transition.
- [ ] Check target visibility against wet pavement, neon signs, and shadowed interiors.
- [ ] Compare frame times along the same route before and after the lighting pass. Archive representative gameplay captures separately from concept studies.
