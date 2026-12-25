"""Entrance bridge and roof frame. Pivot at road level, +Z toward spawn."""
from math import atan2, hypot, pi
from pathlib import Path
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from bay_parts import begin, export, part, paint, iron, rim, black, amber, cyan

begin("Bay 01 | overhead crane")


def strut(x, y, z, dx, dy, width, depth, mat):
    obj = part("Strut", mat, (x, y, z), (hypot(dx, dy), width, depth), .025)
    obj.rotation_euler.y = -atan2(dy, dx)


def disc(x, y, z, radius, depth, mat, sides=16):
    obj = part("Hub", mat, (x, y, z), (depth, 2*radius, 2*radius), .018, sides=sides)
    obj.rotation_euler.z = pi/2


# Roof truss bears on the longitudinal rails, above the crane walkway.
part("RoofChord", iron, (0, 35.72, 0), (104, .56, 1.65), .045)
part("Bottom chord", rim, (0, 32, 0), (104, .42, 1.5), .04)
for side in (-1, 1):
    part("Roof seat", iron, (50*side, 31.15, 0), (3.4, 1.3, 2.4), .08)
    for i in range(26):
        strut(-50+4*i, 33.85, side*.53, 3.78, 3.55*(-1)**i, .32, .3, rim)
    for x in range(-48, 49, 8):
        part("Tie plate", iron, (x, 32.25, side*.76), (1.1, .9, .16), .045)
        disc(x, 32.25, side*.86, .16, .12, rim, 6)

# Twin plate girders supported by end trucks under the existing runway.
for side in (-1, 1):
    x = side*48.29
    part("End truck", iron, (x, 26.4, 0), (2.5, 2.2, 11), .14)
    part("Suspension", paint, (x, 24.65, 0), (2.35, 1.65, 10.25), .09)
    for face in (-1, 1):
        disc(x, 26.4, face*5.55, .91, .27, black)
        disc(x, 26.4, face*5.73, .67, .2, paint)
        disc(x, 26.4, face*5.86, .32, .18, rim, 8)
    z = side*3.65
    part("Bridge web", paint, (0, 25.55, z), (96, 3.7, .52), .06)
    for y in (23.7, 27.4):
        part("Cap flange", paint, (0, y, z), (96, .34, 1.34), .055)
    part("Travel track", rim, (0, 23.42, z), (96, .25, .48), .035)
    for i in range(-46, 47, 4):
        part("Stiffener", paint, (i, 25.55, z), (.21, 3.48, 1.02), .028)
    for x in range(-40, 41, 16):
        part("Splice", iron, (x, 25.55, side*3.97), (1.42, 3.4, .18), .035)
        for dx in (-.4, .4):
            for y in (24.35, 25.55, 26.75):
                disc(x+dx, y, side*4.12, .14, .16, rim, 6)
    for y in (28.2, 28.9):
        part("Walkway rail", paint, (0, y, side*4.18), (94, .104, .104), .025)
    for x in range(-47, 48, 4):
        part("Stanchion", paint, (x, 28.21, side*4.18), (.115, 1.46, .115), .024)
    for x in (-42, -26, 0, 26, 42):
        part("Light hood", iron, (x, 23.38, side*4.02), (4.5, .47, .86), .072)
        part("Slit", amber, (x, 23.16, side*4.24), (3.95, .18, .52), .04)

for x in range(-44, 45, 8):
    part("Cross tie", iron, (x, 26, 0), (.42, 1.2, 7.3), .05)

# Suspended hoist with a wound drum, retracted load block and steel hook.
part("Carriage", iron, (-16, 22.83, 0), (11.6, 1, 9.5), .14)
part("Drum", black, (-16, 21.64, 0), (7.2, 1.94, 1.94), .04, sides=32)
for i in range(25):
    part("Cable coil", rim, (-19+i*.25, 21.64, 0), (.19, 2.04, 2.04), .045, sides=24)
for side in (-1, 1):
    part("Motor", paint, (-16+side*4, 21.64, 0), (1.52, 2.26, 2.26), .08, sides=16)
    part("Marker", cyan, (-16, 22.77, side*4.76), (7.8, .18, .08), .02)
    for dx in (-1.6, 1.6):
        part("Wire rope", rim, (-16+dx, 20.48, side*.86), (.105, 2.5, .105), .032)
part("Load block", paint, (-16, 19.65, 0), (4.52, 1.35, 2.14), .12)
for side in (-1, 1):
    for i in range(-2, 3):
        strut(-16+i*.84, 19.65, side*1.078, .54, 1.25, .4, .04, black)
part("Swivel", iron, (-16, 18.8, 0), (.53, .62, .5), .09)
strut(-16.24, 18.29, 0, .54, .73, .32, .4, rim)
part("Hook", rim, (-16, 17.96, 0), (1.14, .32, .4), .11)
strut(-15.43, 18.17, 0, .29, .45, .26, .37, rim)

export("overhead_crane")
