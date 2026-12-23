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

These Model Context Protocol (MCP) integrations are optional. Start with Godot MCP once the first arena is playable. Capture the same camera route before and after lighting changes to check whether incoming shots remain visible against neon signs and wet pavement.

| Server | Suggested use |
| --- | --- |
| [Godot MCP by OREBRON](https://github.com/OREBRON/godot-mcp) | Simulate player input, step through combat frame by frame, and capture gameplay screenshots. |
| [Blender MCP with Poly Haven](https://github.com/djeada/blender-mcp-server/blob/main/docs/acquisition.md) | Source PBR textures for worn steel and concrete, and try HDRI lighting in Blender. |
| [ComfyUI MCP](https://github.com/Comfy-Org/docs/blob/main/agent-tools/mcp.mdx) | Generate concept art, billboard graphics, and vehicle decals with reusable workflows. |
| [Meshy MCP](https://docs.meshy.ai/en/api/remote-mcp) | Prototype drones and industrial props, then review scale, geometry, and materials in Blender before export. |

See [AGENTS.md](AGENTS.md) for implementation conventions, asset handling, and verification.
