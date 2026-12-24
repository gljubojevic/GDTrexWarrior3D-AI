"""Rebuild with Blender --background --factory-startup --python art_source/sentinel.py"""
from math import cos, sin, tau
from pathlib import Path
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from model_tools import begin, finish, loft, pod, tube, save

begin("Sentinel")
armor = finish("Crimson lacquer", (.72, .014, .028), .36, .23, .23)
carbon = finish("Carbon", (.013, .018, .033), .38)
alloy = finish("Machined alloy", (.32, .38, .44), .78, .24)
hot = finish("Target red", (1, .014, .006), power=3.8)
ceramic = finish("Ceramic", (.79, .76, .68), .26)

# Recess the weapon concentrically around the animated lens in the Godot scene.
pod("Reactor", 0, 0, [(-.98,.61,.61,0),(-.83,.8,.8,0),(-.3,1,.97,.03),
    (.26,1,.94,.04),(.79,.74,.71,0),(1.27,.39,.39,0)],
    lambda i,j: [alloy,carbon,armor,carbon,alloy][i], 24)
for i,(r,material) in enumerate([(.68,carbon),(.59,hot),(.53,alloy),(.47,carbon)]):
    tube("Aperture",0,0,-1.02-i*.042,-.9-i*.042,r,material,count=40)
for i in range(12):
    a = tau*i/12
    rings = []
    for z,inner,outer in [(-1.095,.65,.76),(-.78,.65,.93),(-.25,.78,1.04)]:
        rings.append([(r*cos(a+t),r*sin(a+t),z)
                      for r,t in [(inner,-.225),(outer,-.225),(outer,.225),(inner,.225)]])
    loft("Iris plate", rings, armor if i%3 else alloy)
    tube("Fastener",.704*cos(a),.704*sin(a),-1.11,-1.07,.037,carbon,count=8)

for side in [-1,1]:
    tube("Pivot",side*1.14,0,-.55,.56,.47,carbon,count=12)
    tube("Bearing",side*1.14,0,-.61,-.54,.32,alloy)
    tube("Sensor",side*1.14,0,-.64,-.6,.19,hot)
    # Forked vanes sweep outward above the reactor and curl under it.
    for direction in [-1,1]:
        rings = []
        for y,x,w,z,depth in [(0,1.45,.31,0,.62),(.38,1.47,.36,0,.69),
                (.48,1.49,.355,0,.67),(.96,1.54,.26,.04,.5),
                (1.05,1.57,.23,.06,.47),(1.38,1.51,.105,.23,.29),
                (1.55,1.48,.022,.34,.075)]:
            if direction < 0:
                x -= .63*y
                z -= .38*y
            rings.append([(side*(x+w*u), direction*y, z+v*depth) for u,v in
                          [(-1,-.38),(-.48,-1),(.2,-1),(.8,-.81),(1,.19),(.5,1),(-.73,.72)]])
        def plating(i,j):
            if j == 1 and i < 5:
                return hot
            if j in (0,5,6):
                return carbon
            return [armor,alloy,armor,ceramic,armor,carbon][i]
        loft("Talon",rings,plating)
    for i in range(4):
        tube("Radiator",side*1.72,.13*i-.17,-.55,-.34,.096,carbon,.034,8)
    tube("Drive",side*.71,.17,.48,1.05,.34,carbon)
    tube("Thruster",side*.71,.17,1.04,1.1,.246,hot)

save("sentinel", "combat")
