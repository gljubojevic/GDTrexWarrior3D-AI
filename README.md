# GDTrexWarrior3D-AI

An original 3D cyberpunk arena combat game in development with Godot. The design takes inspiration from the Amiga game [Trex Warrior](https://en.wikipedia.org/wiki/Trex_Warrior#Gameplay), particularly the way driving over pads and firing at scenery can change the outcome of a fight.

**Project status** — The repository contains the Godot project settings and default icon. There are no gameplay scenes, scripts, controls, or playable build yet. The ideas below are a starting point for the prototype.

## Proposed first match

Pilot a fast hovercraft through a rooftop freight yard above a rain-soaked city. A pack of security drones closes in. You can cut through the exposed center to recharge your shields or draw the drones down a narrow loading lane and detonate a power cell behind you.

The first playable version should answer one question. Does choosing a route feel as important as aiming a shot?

1. **Movement** — Build one compact arena with a central crossing and a covered outer route. Tune steering, strafing, braking, and the camera until a player can circle a target without losing sight of it.
2. **Combat** — Add one weapon, a pursuing drone, shields, and clear hit feedback. Destroy all drones to win. Lose the craft to end the round. Allow an immediate restart.
3. **Arena tactics** — Add a shield pad with a visible cooldown and a destructible power cell with a readable blast radius. Test whether both routes are worth taking.
4. **Visual pass** — Finish one stretch of the arena at gameplay quality before expanding the map. Check that the player can still spot an incoming shot at full speed.

## Visual direction

Give the freight yard a recognizable skyline of suspended cargo, gantry cranes, and distant tower lights. Keep the driving surface dark enough for luminous lane markings to guide the eye. Use wet metal, worn paint, and pools of reflected light to distinguish surfaces.

Reserve cyan chevrons for usable pads and pulsing amber rings for imminent blasts. Pair color with shape and motion. Keep the brightest highlights on threats and opportunities, with softer signage and haze beyond the arena walls.

## Open the project

1. Open Godot 4.8 and import [project.godot](project.godot) in the Project Manager.
2. Open the project in the editor. It uses Forward+ rendering and Jolt Physics.
3. Once a playable scene exists, open it and press **F6** to run it. **F5** runs the project after a main scene has been assigned.

## Tools

Godot 4.8 is the only tool required to open the project. Blender is optional for modeling. Export game-ready models as glTF binary files (`.glb`) so teammates can work in Godot without installing Blender.

### Recommended MCP servers

These Model Context Protocol (MCP) integrations are optional. Once the first arena is playable, use OREBRON’s Godot MCP to capture the same camera route before and after lighting changes. Check whether incoming shots remain visible against neon signs and wet pavement.

| Server | Suggested use |
| --- | --- |
| [Godot MCP by Coding-Solo](https://github.com/Coding-Solo/godot-mcp) | Create scenes, add nodes, run the project, and inspect debug output. |
| [Godot MCP by OREBRON](https://github.com/OREBRON/godot-mcp) | Simulate player input, step through combat frame by frame, and capture gameplay screenshots. |
| [Blender MCP with Poly Haven](https://github.com/djeada/blender-mcp-server/blob/main/docs/acquisition.md) | Source PBR textures for worn steel and concrete, and try HDRI lighting in Blender. |
| [ComfyUI MCP](https://github.com/Comfy-Org/docs/blob/main/agent-tools/mcp.mdx) | Generate concept art, billboard graphics, and vehicle decals with reusable workflows. |
| [Meshy MCP](https://docs.meshy.ai/en/api/remote-mcp) | Prototype drones and industrial props, then review scale, geometry, and materials in Blender before export. |

### ComfyUI models for game assets

Start with Z-Image Turbo for hovercraft and drone concepts, billboard artwork, and texture references. Install the optional models below as you need them. ComfyUI can run these workflows without MCP.

#### Install Z-Image Turbo

Locate the `models/` directory in your ComfyUI workspace, outside the Godot project. Download all three files from the linked pages. Save each file in the folder shown, creating missing folders as needed. Keep the original filenames.

| File | Folder under `models/` | Role |
| --- | --- | --- |
| [z_image_turbo_bf16.safetensors](https://huggingface.co/Comfy-Org/z_image_turbo/blob/main/split_files/diffusion_models/z_image_turbo_bf16.safetensors) | `diffusion_models/` | Generates the image from the prompt. |
| [qwen_3_4b.safetensors](https://huggingface.co/Comfy-Org/z_image_turbo/blob/main/split_files/text_encoders/qwen_3_4b.safetensors) | `text_encoders/` | Encodes the prompt. |
| [ae.safetensors](https://huggingface.co/Comfy-Org/z_image_turbo/blob/main/split_files/vae/ae.safetensors) | `vae/` | Decodes the result into pixels. |

To test the installation, follow these steps.

1. Restart ComfyUI. Download the [Z-Image Turbo workflow JSON](https://github.com/Comfy-Org/workflow_templates/blob/main/templates/image_z_image_turbo.json) using **Download raw file** and drag it onto the ComfyUI canvas.
2. Check that the loader nodes show the three filenames above. Enter a test prompt such as “Side view of a compact industrial hovercraft with worn steel panels and cyan running lights on a plain gray background” and click **Run**.

#### Optional models

Download the file listed for each task, place it in the indicated folder under `models/`, then restart ComfyUI. For GitHub releases, expand **Assets** to find the file.

| Task | Model file | Folder under `models/` | How to use it |
| --- | --- | --- | --- |
| Enlarge billboard art or texture sources | [RealESRGAN_x4plus.pth](https://github.com/xinntao/Real-ESRGAN/releases/tag/v0.1.0) | `upscale_models/` | Connect **Load Upscale Model** and the source image to **Upscale Image (using Model)**. Check lettering and edges at the final size. |
| Isolate a decal or prop | [birefnet.safetensors](https://huggingface.co/Comfy-Org/BiRefNet/blob/main/background_removal/birefnet.safetensors) | `background_removal/` | Open **Workflow → Browse Templates → Utility → BiRefNet: Remove Background**. Inspect the mask before exporting a transparent PNG. |
| Follow a Blender blockout | [Z-Image-Turbo-Fun-Controlnet-Union.safetensors](https://huggingface.co/alibaba-pai/Z-Image-Turbo-Fun-Controlnet-Union/blob/main/Z-Image-Turbo-Fun-Controlnet-Union.safetensors) | `model_patches/` | Keep all three Z-Image files installed. Load the [Union ControlNet workflow](https://github.com/Comfy-Org/workflow_templates/blob/main/templates/image_z_image_turbo_fun_union_controlnet.json) and use edges or depth from the blockout to guide the composition. |
| Use an SDXL texture workflow or style LoRA | [sd_xl_base_1.0.safetensors](https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/blob/main/sd_xl_base_1.0.safetensors) | `checkpoints/` | Open an SDXL workflow and select the base model in **Load Checkpoint**. Check any LoRA for SDXL compatibility. |

Before using generated textures in Godot, check for seams on a tiled surface and prepare any roughness, metallic, and normal maps the material needs. Record asset sources, licenses, and required credits as described in [AGENTS.md](AGENTS.md).
