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
