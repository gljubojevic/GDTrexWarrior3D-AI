"""Blender --background --factory-startup --python art_source/cockpit.py

Cabin coordinates in millimetres: lateral, down from pilot eye, forward.
All sections are closed solids. The model has no camera projection or photo map.
"""
import sys
from pathlib import Path
from math import sin, cos, tau, pi
from mathutils import Vector
import bpy
import bmesh

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import model_tools as tools

tools.begin("Forward Seat")
ivory = tools.finish("Ceramic", (.83,.74,.62), .28,.26)
black = tools.finish("Elastomer", (.009,.012,.017), .06,.57)
carbon = tools.finish("Carbon weave", (.038,.047,.061), .44,.32)
steel = tools.finish("Machined alloy", (.37,.42,.49), .86,.21)
dark = tools.finish("Gunmetal", (.094,.103,.124), .76,.24)
orange = tools.finish("Safety enamel", (.92,.129,.012), .35,.27)
gold = tools.finish("Amber", (1,.28,.023),power=4)
blue = tools.finish("Optical core", (.03,.82,1),power=3)
lens = tools.finish("Smoked glass", (.009,.09,.12), .8,.105)


def solid(name, rows, material, bevel=0, smooth=True):
    n = len(rows[0])
    vertices = [(x*.001,d*.001,-y*.001) for row in rows for x,y,d in row]
    faces = [tuple(range(n)),tuple(range(len(vertices)-n,len(vertices)))]
    for i in range(len(rows)-1):
        for j in range(n):
            a,b = i*n+j,i*n+(j+1)%n
            faces.append((a,b,b+n,a+n))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(material)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if bevel:
        edges = [e for e in bm.edges if e.calc_face_angle(0) > .48]
        bmesh.ops.bevel(bm,geom=edges,offset=bevel*.001,segments=3,clamp_overlap=True)
    for f in bm.faces:
        f.smooth = smooth
    for e in bm.edges:
        e.smooth = e.calc_face_angle(0) < .69
    bm.to_mesh(mesh)
    bm.free()
    tools.collection.objects.link(bpy.data.objects.new(name,mesh))


def box(name,at,size,mat,bevel=1):
    x,y,d = at
    w,h,l = (k/2 for k in size)
    solid(name,[[(x+u*w,y+v*h,z) for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]]
                for z in [d-l,d+l]],mat,bevel)


def conduit(name, points, radius, mat, sides=12):
    pts = list(map(Vector,points))
    rings = []
    for i,p in enumerate(pts):
        axis = (pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        if i==0:
            up = Vector((0,1,0)) if abs(axis.y)<.9 else Vector((0,0,1))
        right = axis.cross(up).normalized()
        up = right.cross(axis).normalized()
        r = radius(i) if callable(radius) else radius
        rings.append([p+r*(cos(tau*j/sides)*up+sin(tau*j/sides)*right) for j in range(sides)])
    solid(name,rings,mat)


def lathe(name,x,y,d,profile,mat,n=48):
    solid(name,[[(x+r*cos(tau*j/n),y+offset,d+r*sin(tau*j/n)) for j in range(n)]
                for offset,r in profile],mat)


def screw(x,y,d):
    lathe("Countersink",x,y,d,[(0,5),(-1,4.4),(-1.3,3.8)],steel,16)
    lathe("Hex socket",x,y,d,[(-1,2.4),(-1.5,2.4)],black,6)


# Full-width pressure bulkhead, gasket and windscreen retaining lip.
def rim(t):
    # A narrow rounded apex ahead of the projector, sweeping back at the shoulders.
    sweep = (t*t + .004)**.5 - .004**.5
    depth = 1020 - 493*sweep
    return (770*t, depth*(.397 + .26*sweep), depth)


path = [rim(i/64) for i in range(-64,65)]
solid("Pressure shell", [[(x,y+12,d+15),(x,y+12,d-36),(x,y+168,d-240),
                           (x,y+238,d-230),(x,y+238,d+18)] for x,y,d in path],carbon,6)
for name,dy,dd,r,mat in [("Seal",0,10,10,black),("Locking strip",1,1,4,steel),
                          ("Ceramic sill",12,-12,14,ivory),("Inner seam",22,-25,7,dark)]:
    conduit(name,[(x,y+dy,d+dd) for x,y,d in path],r,mat,20)

for s in [-1,1]:
    # Two distinct cantilevered blades with tapered, rounded aerofoil sections.
    for tier in range(2):
        rows = []
        for i in range(61):
            t = i/60
            x = s*(54+474*t+tier*(40-252*t))
            if tier == 0:
                d = 875-351*t**1.18
                y = d*(.433+.171*t+.013*sin(pi*t))
            else:
                d = 548-93*t*t
                y = d*(.606+.052*t-.01*sin(pi*t))
            h = 2+11*sin(pi*t)**.7
            w = 4+33*sin(pi*t)**.65
            rows.append([(x,y+h*sin(a)-w*cos(a)*.23,d+w*cos(a))
                         for a in [tau*j/32 for j in range(32)]])
        solid("Ceramic vane",rows,ivory)
        conduit("Blade edge",[(row[16][0],row[16][1]+3,row[16][2]) for row in rows],2,dark)
    # Recessed indicator cartridges, metal frames and individually separated lamps.
    for x,y,d in [(175,331,615),(274,344,604),(373,354,582)]:
        box("Light well",(s*x,y,d),(99,32,29),black,5)
        box("Lamp frame",(s*x,y-10,d-7),(75,10,18),steel,3)
        box("Baffle",(s*x,y-13,d-9),(71,9,16),dark,2)
        for k in range(-3,4):
            box("Emitter",(s*(x+9*k),y-14,d-17),(7,8,9),gold,1)
    # Corner access panels and a hinged orange safety guard.
    box("Service cover",(s*376,308,437),(167,45,138),carbon,13)
    box("Latch plate",(s*370,286,431),(105,10,97),dark,4)
    box("Latch recess",(s*370,281,431),(77,6,74),black,3)
    for x in [330,410]:
        for d in [395,467]:
            screw(s*x,280,d)
    lathe("Guard pivot",s*370,279,426,[(0,22),(-5,22),(-8,19)],dark)
    lathe("Switch base",s*370,271,426,[(0,15),(-4,15),(-7,12)],steel,12)
    conduit("Lever",[(s*370,264,426),(s*370,231,410)],5,steel)
    conduit("Lever cap",[(s*370,243,416),(s*370,224,406)],8,black)
    conduit("Collar",[(s*370,245,417),(s*370,241,415)],9,steel)
    guard = [(-26,279),(-26,226),(-24,220),(-19,217),(19,217),(24,220),(26,226),(26,279)]
    conduit("Safety guard",[(s*(370+dx),y,444) for dx,y in guard],6,orange)
    for dx in [-26,26]:
        conduit("Pivot screw",[(s*(370+dx),268,444),(s*(370+dx),268,435)],4,steel,8)
    for i in [-1,0,1]:
        conduit("Grip",[(s*(370+i*8+dx),217,444) for dx in [-2,2]],6.5,black)
    for j in range(2):
        def hose(t):
            return Vector((s*(380+225*t),273+j*21-28*sin(pi*t),454+78*t+17*j))
        conduit("Braided hose",[hose(i/100) for i in range(101)],lambda i:11+(i%2),black)
        for t in [.05,.11,.44,.49,.83]:
            conduit("Crimp",[hose(t+u) for u in [-.025,-.019,.019,.025]],
                    lambda i:[12,15,15,12][i],steel,20)
    for j in range(7):
        box("Airfoil vent",(s*(133+17*j),381-j*2,552),(8,15,39),dark,2)

# Turned emitter, stacked retaining rings, glass lens and rim bolts.
lathe("Projector housing",0,350,496,[(40,95),(0,95),(-9,92),(-14,80)],carbon,80)
for height,r,mat in [(348,79,steel),(345,75,black),(342,68,steel),(339,64,dark),
                     (337,59,blue),(336,55,lens),(334,47,steel),(333,44,blue),(332,39,lens)]:
    lathe("Fresnel ring",0,height-12,496,[(5,r),(1,r),(0,r-2)],mat,80)
for i in range(12):
    a=tau*i/12
    screw(86*cos(a),338,496+86*sin(a))
tools.save("cockpit","vehicles")
