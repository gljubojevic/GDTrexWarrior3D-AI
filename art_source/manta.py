"""Rebuild with Blender --background --factory-startup --python art_source/manta.py"""
from math import cos, sin, tau
from pathlib import Path
import bpy
import bmesh

source = Path(__file__).resolve().parent
print("Factory scene:", list(bpy.context.scene.objects.keys()))
if not bpy.app.background or bpy.data.filepath:
    raise RuntimeError("Run in a fresh background session")
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()
collection = bpy.data.collections.new("Manta")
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


shell = finish("Pearl", (.81, .83, .85), .48, .22)
trim = finish("Vermilion", (1, .085, .008), .24, .26, .32)
black = finish("Carbon", (.013, .018, .028), .36)
steel = finish("Titanium", (.22, .27, .33), .78)
glass = finish("Visor", (.017, .085, .14), .72, .105)
ion = finish("Ion", (.012, .68, 1), power=6)
hot = finish("Core", (.48, .94, 1), power=9)
amber = finish("Running lights", (1, .17, .01), power=4)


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


pod("Keel", 0, 0, [(-2.87,.07,.07,0),(-2.54,.56,.25,0),(-1.6,1,.46,0),
    (-.2,1.3,.52,0),(1.2,.83,.44,.03),(2.12,.21,.23,0)], shell)
pod("Cockpit", 0, .34, [(-2.19,.08,.04,0),(-1.65,.43,.32,0),(-.95,.57,.53,0),
    (-.42,.59,.63,0),(-.36,.59,.63,0),(.19,.5,.56,0),(.29,.48,.54,0),
    (.83,.31,.32,0),(1.52,.12,.12,0)], lambda i,j: [black,glass,glass,steel,glass,black,shell,trim][i])
# Rear avionics spine and service hatch.
pod("Spine", 0, 0, [(.42,.34,.15,.57),(.73,.32,.12,.58),(1.45,.25,.13,.43),
    (1.84,.22,.11,.32),(2.17,.19,.19,.08)], black, 12)
for i in range(6):
    tube("Cooling slat", 0, .736-.035*i, .72+i*.16, .79+i*.16, .212-.012*i, steel, .031, 8)
tube("Tail cap",0,0,2.1,2.19,.208,black,.23,10)
for y in [-.06,.02,.1]:
    tube("Tail grille",0,y,2.18,2.206,.125,amber if y > .09 else steel,.016,8)

for side in [-1, 1]:
    # Span, dihedral, leading/trailing edge and section thickness.
    stations = [(.55,0,-1.95,1.69,.43),(1.35,.04,-1.12,1.48,.33),
        (1.69,.02,-.81,1.25,.25),(1.72,.02,-.79,1.24,.24),(2.21,-.03,-.48,1,.19),
        (2.68,-.06,-.31,.84,.16),(2.71,-.06,-.31,.83,.16),(3.1,.015,-.39,.69,.14),
        (3.4,.15,-.6,.48,.117),(3.53,.26,-.77,.27,.096),
        (3.69,.49,-1.07,-.19,.072),(3.82,.77,-1.38,-1.14,.026)]
    rings = []
    for x,y,a,b,h in stations:
        rings.append([(side*x,y+h*sin(t*tau/40),a+(b-a)*(.5-.5*cos(t*tau/40))) for t in range(40)])

    def livery(i,j):
        if i in (2,5) or j in (17,18,19,20,21,22):
            return black
        if i == 9 or j in (10,11,13,28,29):
            return trim
        return steel if j in (16,23) else shell

    loft("Crescent", rings, livery)
    x = .84*side
    pod("Nacelle", x, 0, [(-1.64,.15,.13,0),(-1.05,.43,.39,.04),(-.41,.63,.58,.07),
        (.35,.71,.67,.07),(.4,.71,.67,.07),(.68,.705,.665,.06),(.76,.7,.66,.05),
        (1.26,.66,.63,.02),(1.39,.64,.61,0),(1.57,.57,.56,0)],
        lambda i,j: black if i in (3,7) else trim if j in (6,7,8) else shell)
    tube("Turbine",x,0,1.4,2.1,.546,black)
    for j in range(20):
        t = j*tau/20
        tube("Petal",x+.524*cos(t),.524*sin(t),1.52,2.04-.08*(j%2),.079,steel,count=6)
    for i,(r,mat) in enumerate([(.53,steel),(.49,black),(.434,ion),(.369,black),
                                (.316,steel),(.29,ion),(.205,hot)]):
        tube("Exhaust",x,0,2.09+i*.021,2.115+i*.021,r,mat,count=40)
    # Segmented ceramic shroud around each illuminated ring.
    for j in range(16):
        t = j*tau/16
        rings = []
        for z,outer,inner in [(1.83,.605,.535),(2.08,.57,.46),(2.21,.526,.445)]:
            rings.append([(x+r*cos(t+a), r*sin(t+a), z)
                          for r,a in [(inner,-.168),(outer,-.168),(outer,.168),(inner,.168)]])
        loft("Nozzle vane", rings, steel if j % 4 else black)
        tube("Lock pin",x+.487*cos(t),.487*sin(t),2.205,2.222,.022,
             amber if j % 4 == 0 else shell,count=8)

    # Recessed engine vents and louvres follow the curved fairing.
    pod("Intake", x, 0, [(.12,.15,.032,.716),(.46,.238,.052,.706),
                         (1.18,.225,.05,.64),(1.34,.14,.026,.625)],black,12)
    for j in range(5):
        tube("Intake blade",x,.758-.014*j,.5+.142*j,.565+.142*j,.192,steel,.025,8)
    for offset in [-.305,.305]:
        pod("Service line",x+offset,0,[(.45,.022,.021,.675),(.82,.024,.022,.636),
                                      (1.22,.022,.018,.59)],black,8)

    # Canted stabilizers sweep aft from the wing roots.
    fin = []
    for h,span,lead,trail,width in [(.14,1.44,.02,1.34,.13),(.36,1.55,.24,1.39,.103),
            (.42,1.59,.31,1.4,.091),(.96,1.93,1.02,1.61,.054),
            (1.06,2.0,1.14,1.66,.046),(1.14,2.05,1.27,1.68,.029)]:
        fin.append([(side*(span+dx*width),h,lead+(trail-lead)*dz)
                    for dx,dz in [(0,0),(1,.31),(.56,1),(-.56,1),(-1,.31)]])
    loft("Stabilizer", fin, lambda i,j: [black,steel,shell,trim,black][i] if j != 2 else steel)
    tube("Fin tip",side*2.016,1.086,1.56,1.68,.032,amber,.028,8)
    for j in range(4):
        tube("Wing heat sink",side*(1.85+.015*j),.242-.016*j,.15+.135*j,
             .213+.135*j,.17,black,.033,8)
    pod("Pod fairing",side*2.48,0,[(-.29,.07,.07,.025),(.04,.21,.091,.11),
         (.46,.235,.087,.09),(.77,.19,.068,.035),(.88,.145,.05,0)],
         lambda i,j: [steel,black,trim,steel][i],12)
    for j in range(3):
        tube("Pod status",side*2.48,.204-.008*j,.11+.114*j,.152+.114*j,.12,ion,.013,8)
    x = 2.48*side
    pod("Battery",x,-.21,[(-.29,.26,.18,0),(.14,.41,.29,0),(.73,.38,.28,0),
        (.8,.37,.27,0),(1.02,.29,.2,0)], lambda i,j: [steel,black,trim,steel][i],12)
    for i in (-1,0,1):
        tube("Cannon",x+i*.173,-.29,-.49,.18,.079,black)
        tube("Collar",x+i*.173,-.29,-.45,-.36,.087,steel)
        tube("Vent",x+i*.16,-.21,1,1.04,.074,black)
        tube("Indicator",x+i*.16,-.21,1.04,1.05,.052,amber,.028)
    tube("Beacon",3.39*side,.15,.43,.51,.106,amber,.038)

bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(source/"manta.blend"))
# Consolidate the runtime mesh while keeping individual shells editable on disk.
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active = collection.objects[0]
bpy.ops.object.join()
bpy.ops.export_scene.gltf(filepath=str(source.parent/"vehicles/manta.glb"), export_format='GLB')
