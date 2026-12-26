# District circuit comparison

Run [circuit_run.gd](circuit_run.gd) from the project root using Godot 4.8. The first command checks the routes without rendering. The second runs six warmup laps followed by six timed laps with a graphical display.

```sh
godot --headless --path . --fixed-fps 60 --script arenas/district/tests/circuit_run.gd
godot --path . --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/district/tests/circuit_run.gd -- --warmup
```

Each lap resets the duel, starts at 220 km/h midway along the west straight and turns clockwise. The Sentinel starts 36 m ahead. The pilot holds thrust, jumps on the east straight near Z −40 and returns to the start line without firing. The run fails on a wall or ceiling hit, an interrupted duel, a missed jump, no target lock, less than 50 m of drone travel or a finish more than 2 m from the start.

The log reports the following measures.

- `lane` is the distance from the central axis in metres. The inner circuit uses 38 and Express uses 78.
- `view` is 0 for chase, 1 for first person and 2 for cockpit.
- `sight` counts physics ticks with an unobstructed line from the Sentinel to the pilot, including distances outside firing range.
- `locks` counts ticks when the pilot can hit the drone with the next pod. A visible drone can be outside the firing line.
- `peak` is the maximum altitude after the jump starts. `drone_m` is total drone travel.

## 26 December 2026

The [replay gallery](../../../progress_diary/index.html#circuit-run) compares the district before milestone 26 (e0561b4) with the build after the chase camera fix (5455c1c). Both isolated builds used the same replay script. Screenshots came from separate runs.

Both builds returned the same lap lengths, jump peaks and sight counts in all three views. The inner route took 369 ticks (6.15 s) and the Sentinel had sight for 148. Express took 741 ticks (12.35 s) with 153 ticks of sight. The extra length gave the pilot more time out of sight. The drone traveled about 161 m on the inner lap and 358 m on Express. Each lap recorded a 6.56 m jump peak, 32 ticks of target lock and 100 shields at the finish. These jumps cross the dip and the gate at speed. The [road-level test](ruins_pursuit_test.gd) checks cover when the pilot stays low instead.

### Frame intervals in milliseconds

Godot 4.8 Forward+ on Apple M4 Pro, 1920 × 1080, VSync off. Each launch ran a warmup set and then one measured lap per route and view. Launch order was current, earlier, earlier, current. Each cell shows the first and second measured runs. The timer measures elapsed time between physics frames with the simulation fixed at 60 ticks per second. It includes engine and rendering work and does not isolate GPU time.

| Circuit | View | Earlier median | Current median | Earlier p95 | Current p95 |
| --- | --- | ---: | ---: | ---: | ---: |
| Inner | Chase | 4.206 / 4.137 | 4.364 / 4.176 | 4.731 / 4.685 | 9.228 / 4.783 |
| Inner | First person | 4.023 / 3.946 | 4.133 / 4.034 | 4.562 / 4.509 | 8.885 / 4.657 |
| Inner | Cockpit | 4.312 / 4.339 | 4.505 / 4.378 | 4.929 / 4.898 | 9.703 / 5.014 |
| Express | Chase | 3.899 / 3.915 | 4.075 / 3.972 | 4.325 / 4.298 | 8.608 / 4.367 |
| Express | First person | 3.643 / 3.697 | 3.824 / 3.682 | 4.083 / 4.108 | 8.838 / 4.134 |
| Express | Cockpit | 4.068 / 4.057 | 4.233 / 4.084 | 4.417 / 4.415 | 8.990 / 4.476 |

The current build’s first p95 values were 8.608–9.703 ms. The second launch measured 4.134–5.014 ms, close to the earlier build’s 4.083–4.929 ms across both runs. The first spike did not repeat. These runs cannot establish its cause.

### Reading the route

The planets and waveform identify B / 01 while turning back toward the crest. On the eastern jump the crane stays above the broken roadway. The bank markings lead into the northwest turn, and the gate slashes distinguish entry, midpoint and exit. At the warehouse exit the warm light reduces contrast behind the red lens. On Express the cyan ring and lock brackets share a color. The brackets still frame the drone in the sampled first-person view. Check these two sightlines again when adjusting visibility ranges.

## Visibility audit

Run [visibility_audit.gd](visibility_audit.gd) with a graphical display from the project root. It uses the same six laps and prints the range of rendering counters for each lap. Headless runs can check mesh structure but cannot supply GPU measurements.

```sh
godot --path . --resolution 1920x1080 --fixed-fps 60 --disable-vsync --script arenas/district/tests/visibility_audit.gd -- --warmup
```

### Mesh detail and culling

On 26 December 2026 the Godot 4.8 Forward+ viewport reported a mesh LOD threshold of 1.0, occlusion culling off and zero occluder nodes. No geometry in the three inspected branches had a distance cutoff. The flight camera clipped at 0.08 and 4,000 m. The [shared environment](../../shared/flight_base.tscn) limits directional shadows to 145 m and uses 48 screen-space reflection steps.

| Scene branch | Geometry nodes | Distinct meshes | Surfaces with extra LODs | Most extra levels on one surface |
| --- | ---: | ---: | ---: | ---: |
| District | 42 | 16 | 0 of 16 | 0 |
| Craft | 5 | 4 | 17 of 19 | 12 |
| Sentinel | 2 | 2 | 4 of 6 | 4 |

The inventory counts surfaces once per distinct mesh on mesh and MultiMesh nodes at startup. It does not measure which level the renderer selected on any particular frame. The district groups 6,258 box instances into 13 batches by material. A separate graphical bounds check measured the largest batch (2,547 instances) at roughly 386 × 130 × 490 m. A distance cutoff on that whole batch could hide nearby geometry along with distant buildings. If profiling shows a geometry bottleneck, compare smaller spatial batches against their extra draw calls before setting cutoffs.

### Runtime counters

These ranges cover 3,330 frames after six warmup laps on Apple M4 Pro at 1080p. Texture and buffer counters cover the whole running project, including the HUD and render targets. They cannot establish the memory cost of the district assets alone.

| Circuit | View | Texture MiB | Buffer MiB | Draw calls | Primitives |
| --- | --- | ---: | ---: | ---: | ---: |
| Inner | Chase | 226.90–230.65 | 37.17–37.37 | 242–370 | 460,206–627,494 |
| Inner | First person | 227.28 | 37.17–37.37 | 232–326 | 444,886–564,922 |
| Inner | Cockpit | 226.90–230.65 | 37.17–37.37 | 241–340 | 521,044–669,244 |
| Express | Chase | 226.90–230.65 | 37.18–37.37 | 223–351 | 413,200–607,850 |
| Express | First person | 227.28 | 37.18–37.37 | 215–319 | 399,060–539,834 |
| Express | Cockpit | 226.90–230.65 | 37.18–37.37 | 224–328 | 475,218–627,460 |

### Visual review

The [diary](../../../progress_diary/index.html#visibility) shows selected frames from a separate capture run. Five samples per turn across four corners, two routes and three cameras showed no obvious abrupt skyline or shadow changes. Reflections shortened or left the screen as the pilot turned away from the lamps. Sampling at turn offsets 0, 6, 13, 20 and 26 can miss single-frame glitches.

Target lock remained active at ticks 6, 12, 18 and 24 on both routes in all three views. The warehouse lens was hardest to distinguish in the warm haze. The cyan ring approached the top brackets on Express, but the dark outlines remained readable. Rendering settings were left unchanged.
