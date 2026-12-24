"""Shared Blender tools for the editable craft sources."""
from math import cos, sin, tau
from pathlib import Path
import bpy
import bmesh

source = Path(__file__).resolve().parent


def begin(name):
    global collection
    print("Factory scene:", list(bpy.context.scene.objects.keys()))
    if not bpy.app.background or bpy.data.filepath:
        raise RuntimeError("Run in a fresh background session")
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    collection = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(collection)


def finish(name, rgb, metal=0, rough=.32, power=0):
    m = bpy.data.materials.new(name)
    if not m.node_tree:
        m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF").inputs
    m.diffuse_color = (*rgb, 1)
    p["Base Color"].default_value = m.diffuse_color
    p["Metallic"].default_value = metal
    p["Roughness"].default_value = rough
    p["Emission Color"].default_value = m.diffuse_color
    p["Emission Strength"].default_value = power
    return m


def loft(name, rings, paint):
    # Closed sections in game coordinates. Blender Z is up and +Y is the nose.
    n = len(rings[0])
    verts = [(x, -z, y) for ring in rings for x, y, z in ring]
    faces, finishes = [], []
    for i in range(len(rings)-1):
        for j in range(n):
            a, b = i*n+j, i*n+(j+1)%n
            faces.append((a, b, b+n, a+n))
            finishes.append(paint(i, j) if callable(paint) else paint)
    faces.extend([tuple(range(n)), tuple(range(len(verts)-n, len(verts)))])
    finishes.extend([finishes[0], finishes[-1]])
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    materials = list(dict.fromkeys(finishes))
    for mat in materials:
        mesh.materials.append(mat)
    for face, mat in zip(mesh.polygons, finishes):
        face.material_index = materials.index(mat)
        face.use_smooth = face.index < len(faces)-2
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    collection.objects.link(bpy.data.objects.new(name, mesh))


def pod(name, x, y, profile, paint, count=32):
    angles = [tau*i/count for i in range(count)]
    loft(name, [[(x+w*cos(t), y+lift+h*sin(t), z) for t in angles]
                for z, w, h, lift in profile], paint)


def tube(name, x, y, z, end, r, mat, height=None, count=24):
    h = height or r
    pod(name, x, y, [(z, r, h, 0), (end, r, h, 0)], mat, count)


def save(name, folder):
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(source/f"{name}.blend"))
    # Consolidate the runtime mesh while keeping individual shells editable on disk.
    bpy.ops.object.select_all(action='SELECT')
    bpy.context.view_layer.objects.active = collection.objects[0]
    bpy.ops.object.join()
    bpy.ops.export_scene.gltf(filepath=str(source.parent/folder/f"{name}.glb"), export_format='GLB')
