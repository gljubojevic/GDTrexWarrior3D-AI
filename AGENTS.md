# Working on GDTrexWarrior3D-AI

These instructions apply throughout the repository. Read [README.md](README.md) for the creative direction and [project.godot](project.godot) for current engine settings. The proposed match is a design sketch. Implement only the parts relevant to the requested task.

## Session continuity

1. At the start of each project task, read [PLAN.md](PLAN.md) and the latest entries in [WORKLOG.md](WORKLOG.md). Check Git status and relevant files for changes since the last checkpoint. Follow the user's latest request. When asked to continue, resume the recorded next step.
2. Keep PLAN.md current as work progresses. Mark completed steps, identify work in progress, and update the dated resume section with blockers and the next concrete action. Keep proposed features distinct from verified behavior.
3. Append dated, chronological steps to WORKLOG.md as each meaningful piece of work finishes. Record decisions, files changed, important commands, checks and results, failed attempts, fixes, and outstanding issues. Keep prior entries intact and omit secrets.
4. Before pausing or handing off, save partial progress, including any running jobs and how to check them. Reconcile the plan and latest log entry with the working tree so another session can resume without chat history.
5. After each finished step, include a proposed Git commit message in the completion update.

## Design priorities

- Build an original cyberpunk arena game. Use the Amiga reference for broad ideas about movement, positioning, and environmental tactics. Create original layouts, vehicles, names, UI, art, and audio.
- Design hovercraft as low-flying attack spacecraft. Check the silhouette from behind for distinct engines and weapon pylons. Avoid automotive bodywork.
- Build chase routes through city streets, empty warehouses, and demolished buildings. Test doorway clearance, camera clipping, and exit visibility at full speed.
- Test movement and combat in a simple blockout before detailing new spaces. Evaluate sightlines in all three flight views. Hide the entire player craft in first person, show the cabin in cockpit view, and keep the craft visible from behind in chase view.
- Give hazards, pickups, and projectiles distinct silhouettes and timing cues. Check them against bright signs and dark pavement. Reduce distracting bloom, particles, or camera shake when they obscure a target.

## Godot development

- Work on the current branch. Do not create feature branches. Use one self-contained `arenas/<arena_name>/` folder for each arena, including its playable scenes, scripts, meshes, materials, textures, shaders, tests and local licenses. Keep arena-specific editable sources in its `art_source/` subfolder with a `.gdignore`.
- Inherit from `arenas/shared/flight_base.tscn` or `arenas/shared/duel_base.tscn`. Keep common resources in `arenas/shared/` and let each arena own its layout, spawns and map. Never preload another arena from an arena or shared code. Check that removing an optional arena leaves the others playable. Switch the project main scene first if retiring the default.
- Target Godot 4.8 with Forward+ and Jolt Physics. Preserve project settings unrelated to the task.
- Prefer typed GDScript. Use snake_case for files, functions, and variables, and PascalCase for classes and node names.
- Group scenes, scripts, and resources by feature as they appear, for example `res://vehicles/`, `res://arenas/`, and `res://ui/`. Keep reusable scenes independently testable.
- Define player actions in Input Map. Run physics movement in `_physics_process()` and expose tuning values such as acceleration and shield recharge in the Inspector.
- Keep match rules separate from presentation. Use signals for events such as shield changes and round completion so the HUD can react without owning combat state.
- Preserve Godot resource UIDs and import settings. Do not edit generated files under `.godot/` or commit machine-specific tool paths.

## Blender and assets

- Default to OpenAI Image Generation for initial concepts and local ComfyUI for controlled variations and asset production. Preserve the source image, workflow, and seed. Compare each variation with its reference before adopting it.
- Keep concept art in `art_concept/` and preserve its `.gdignore` so Godot skips the archive. Give each new study a numbered filename. Append an article and navigation link in `art_concept/index.html` with relative paths, descriptive alt text, date, source, and a note on what changed. Preserve earlier studies and distinguish concepts from gameplay captures.

- Inspect the active Blender scene before editing. Preserve unrelated objects and unsaved work. Use a separate collection for new models.
- Keep editable Blender sources in a dedicated directory such as `art_source/` with a `.gdignore` file to prevent duplicate imports. Export runtime assets to the relevant Godot feature directory as `.glb`.
- Use one Godot unit per meter. Verify scale, pivot, forward direction, normals, and materials in Godot. Put gameplay scripts and collision in a wrapper scene so re-exporting the mesh preserves them.
- Use original or appropriately licensed assets. Record third-party sources, licenses, and required credits in the repository.

## Progress diary

- For each new development stage or significant visual or gameplay change, capture at least two distinct screenshots before moving on. Use the actual running Godot build for gameplay. Show different moments that demonstrate the change, such as approach and impact. For nonplayable stages, identify the source explicitly.
- Preserve earlier entries. Save PNGs in a numbered stage directory under `progress_diary/`, keep its `.gdignore`, and append dated, captioned figures and navigation to [the offline diary](progress_diary/index.html). Record the scene or build and label later replays. Keep concept studies in their own gallery.
- Verify image content, links, enlarged views and mobile layout using the Playwright setup below. Record the captures in WORKLOG.md. If rendering is unavailable, mark the missing captures in PLAN.md until they can be taken.

## Verification

- For documentation changes, check local links and confirm descriptions of implemented features against the repository.
- For gallery changes, resolve `art_concept/index.html` from the project root before switching to `$HOME/.local/share/gallery-preview`. Run `./node_modules/.bin/playwright` or Node scripts from that directory to check desktop and phone layouts. Keep dependencies and preview screenshots outside the repository. See [README.md](README.md) for setup.
- For engine changes, run `godot --headless --path . --import` from the project root using the installed Godot executable. Review import and script errors. Run the affected scene in the editor and exercise the changed behavior.
- For match changes, check spawning, damage, win and loss conditions, and restart when applicable. Verify that restarting clears old projectiles and resets shields and cooldowns.
- For visual changes, inspect the rendered scene in motion. Compare frame times on the same hardware and camera route when adding expensive lighting, reflections, or fog.
- Report what was tested and any checks that could not run. Update the README when setup, controls, or playable features change.
