"""Run with Blender --background --factory-startup."""
from math import pi, sin, cos, atan2, hypot
from pathlib import Path
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from bay_parts import begin, export, material, part, paint, iron, rim, stone, black, cyan, white, amber

begin("Quay crane | 32 m")
weld = material("WeldSteel", (.31, .29, .265), .39, .87)
housing = material("LampPolymer", (.035, .043, .055), .52)


def bolt(x, y, z, r):
    part("Washer", iron, (x, y, z), (.35*r, 2.8*r, 2.8*r), .009, sides=16)
    part("Hex", rim, (x+.45*r, y, z), (.7*r, 2*r, 2*r), .012, sides=6)


def brace(x, y, z, dy, dz, width, finish):
    part("Brace", finish, (x, y, z), (.24, width, hypot(dy, dz)), .025, atan2(dy, dz))


def emitter(name, finish, pos, size, bevel, bays=0):
    # Normalize each strip before joining. U always follows the longer edge.
    mesh = part(name, finish, pos, size, bevel).data
    uv = mesh.uv_layers.new(name="Emission")
    for loop in mesh.loops:
        point = mesh.vertices[loop.vertex_index].co
        u, v = point.y/size[2] + .5, point.z/size[1] + .5
        uv.data[loop.index].uv = (u, v) if size[2] > size[1] else (v, 1-u)

    if bays:
        # UV2.x carries a bit for each bay that lights this segment.
        mask = mesh.uv_layers.new(name="BayMask")
        for loop in mesh.loops:
            mask.data[loop.index].uv = (bays, 0)


def fixture(z):
    part("Gasket", black, (1.42, 1.13, z), (.17, .51, 2.74), .073)
    part("Housing", housing, (1.51, 1.13, z), (.18, .44, 2.63), .055)
    part("Lens recess", black, (1.595, 1.13, z), (.05, .29, 2.31), .021)
    emitter("Diffuser", cyan, (1.625, 1.13, z), (.05, .18, 2.22), .023)
    for sign in (-1, 1):
        bolt(1.61, 1.13, z+sign*1.22, .052)
    # Quarter bend into the cable clamp.
    for i in range(13):
        t = i*pi/24
        part("Flex", black, (1.475, .81+.32*cos(t), z+1.35+.32*sin(t)),
             (.125, .125, .046), .012, -t)
    part("Lead", black, (1.475, .58, z+1.67), (.11, .52, .11), .04)
    part("Saddle", rim, (1.49, .64, z+1.67), (.16, .08, .27), .014)


# Recessed corrugated cladding, service ducts and a railed maintenance ledge.
part("Backing", iron, (.17, 14, 0), (.32, 28, 31.98))
for i in range(64):
    part("Fold", iron, (.37, 14, i*.5-15.75), (.12, 27.8, .19), .035)
for y in (2, 8, 15, 22, 27):
    part("Stringer", rim, (.49, y, 0), (.18, .22, 32))
for y in (17, 20):
    part("Crossbeam", iron, (.72, y, 0), (.7, .68, 32), .035)
    part("Crossbeam cap", paint, (1.08, y, 0), (.1, .16, 32))
for y in (6.2, 6.7):
    part("Service duct", rim, (.74, y, 0), (.43, .43, 32), .14)
    for z in range(-15, 16, 3):
        part("Band", black, (.74, y, z), (.49, .49, .12), .05)
part("Walkway", iron, (1.18, 9.2, 0), (1.86, .32, 32), .04)
for y in (9.38, 9.96, 10.55):
    part("Rail", paint, (2.05, y, 0), (.09, .09, 32), .025)
for z in range(-16, 17, 2):
    part("Post", paint, (2.05, 9.95, max(-15.9, min(15.9, z))), (.09, 1.27, .09), .02)

for z in (-12, 0, 12):
    part("Web", iron, (.95, 14.9, z), (1, 26.2, .36), .04)
    part("Flange", paint, (1.51, 14.5, z), (.24, 26, 1.38), .04)
    for sign in (-1, 1):
        brace(.87, 14, z+sign*2, 6, sign*3.4, .55, paint)
        brace(.87, 23, z+sign*2, 6, -sign*3.4, .55, paint)
        part("Gusset", paint, (1.23, 3, z+sign*.82), (.76, 2.45, .23), .03)
        for y in (2.4, 3.2, 4.65, 5.45, 24.7, 25.6):
            bolt(1.76, y, z+sign*.51, .155)
    for y in (2.81, 5.01, 25.15):
        part("Splice plate", paint, (1.66, y, z), (.17, 1.93, 1.65), .04)
    for sign in (-1, 1):
        for y in (2.81, 5.01):
            part("Weld", weld, (1.687, y, z+sign*.834), (.145, 1.91, .112), .052)
    for y in (3.83, 4.04, 25.98):
        part("Seat", rim, (1.25, y, z), (1.52, .16, 2.1), .032)
    part("Bearing", iron, (1.5, 27, z), (1.92, 1.05, 2.56), .08)

for z in (-6, 6):
    part("Service hatch", black, (.58, 4, z), (.26, 4.1, 8.5), .08)
    for i in range(11):
        part("Louvre", iron, (.76, 2.24+i*.32, z), (.24, .24, 8.24), .055)
    part("Header light", amber, (1, 5.93, z), (.2, .15, 7.5), .04)
    fixture(z)
    # Stencilled bay number.
    part("Number panel", black, (.75, 12.85, z), (.32, 3.9, 5.3), .05)
    # From +X, positive Z is on the left. Start at the top and go anticlockwise.
    for offset, digits in [(1.03, ["abcdef"]*4), (-1.03, ["ef", "acdfg", "adefg", "befg"])]:
        for seg, h, v in zip("abcdefg", (0, .74, .74, 0, -.74, -.74, 0),
                             (1.4, .72, -.72, -1.4, -.72, .72, 0)):
            bays = sum(1 << i for i, digit in enumerate(digits) if seg in digit)
            if bays:
                emitter("Stencil", white, (.93, 12.85+v, z+offset+h),
                        (.04, .24, 1.75) if not h else (.04, 1.08, .27), .012, bays)

# The drain is a shallow trough above the existing road plane.
grate = material("DrainSteel", (.19, .145, .109), .44, .75)
fractures = {0: .19, 2: -.12, 3: .24, 6: .16, 8: -.21, 10: .23, 12: -.14, 14: .18}
for i in range(16):
    z = i*2-15
    part("Kerb", stone, (.69, .88, z), (1.38, 1.76, 1.986), .025,
         chip=fractures.get(i, 0))
    part("Drain bed", black, (1.683, .007, z), (.6, .012, 1.985), .003)
    for side in (-1, 1):
        part("Frame", grate, (1.683 + side*.267, .03, z), (.066, .06, 1.985), .009)
        part("End cap", grate, (1.683, .03, z+side*.94), (.48, .06, .105), .009)
        for dx in (-.18, .18):
            head = part("Anchor", rim, (1.683+dx, .063, z+side*.94),
                        (.014, .061, .061), .003, sides=6)
            head.rotation_euler.y = pi/2
    for j in range(12):
        part("Grate", grate, (1.683, .038, z-.825+j*.15), (.48, .048, .064), .009)

export("crane_bay")
