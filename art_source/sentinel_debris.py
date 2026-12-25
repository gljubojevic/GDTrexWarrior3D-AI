"""Export independent fragments from the editable Sentinel in a fresh Blender session."""
from pathlib import Path
import bpy

print("Factory scene:", list(bpy.context.scene.objects.keys()))
if not bpy.app.background or bpy.data.filepath:
    raise RuntimeError("Run in a fresh background session")
source = Path(__file__).resolve().parent
pieces = bpy.data.collections.new("Sentinel debris")
bpy.context.scene.collection.children.link(pieces)
bpy.ops.object.select_all(action="DESELECT")
with bpy.data.libraries.load(str(source / "sentinel.blend")) as (data, loaded):
    loaded.objects = sorted(name for name in data.objects
                            if name.startswith(("Talon", "Iris plate", "Drive", "Pivot")))
if not loaded.objects:
    raise RuntimeError("No armor found in sentinel.blend")
for part in loaded.objects:
    pieces.objects.link(part)
    part.select_set(True)
bpy.context.view_layer.objects.active = loaded.objects[0]
# Each fragment rotates about its own center while preserving its assembled position.
bpy.ops.object.origin_set(type="ORIGIN_GEOMETRY", center="BOUNDS")
bpy.ops.export_scene.gltf(filepath=str(source.parent / "combat" / "sentinel_debris.glb"),
                          export_format="GLB", use_selection=True)
