# Clear skies · Freight loop

Open [duel.tscn](duel.tscn) for combat or [flight_loop.tscn](flight_loop.tscn) for solo practice in Godot 4.8 and press **F6**. **F5** still starts the Blue hour duel. The [daylight study](../../art_concept/04_clear_skies.png) inspired the dry pavement, visible ship shadow and contrast between open streets and a roofed industrial hall.

## Clockwise route

```text
                     North
                ╭─────→─────╮
                ↑           ↓
           climb 12 m       │
                ↑           │
         01 / FREIGHT   high street
                ↑           │
          descend 12 m      │
                ↑           ↓
             START          │
                ╰─────←─────╯
```

Hold **W** down the west ramp and pass under the orange header. The cyan rails lead through the 104 m hall. Follow the center dashes up the far ramp. Steer right around the north bend, fly south along the upper deck and take a second right bend back to the start. Use **V** to cycle views and **R** to reset.

The two straights run at X = −64 and +64 m. The road drops from 12 to 0 m between Z = 166 and 52 m and climbs symmetrically on the far side. Both bends have a 64 m centerline radius. The portal walls are 36 m apart. The lowest trusses are about 11 m above the road. The shared road builder generates the pavement and collision from matching triangles.

## Duel

The Sentinel starts just inside the freight hall, 6 m right of your firing line. Track it as it climbs the ramp. The amber cell on the left inside the hall can hit either craft within 16 m. For a recharge, follow the north bend onto the high street and move 14 m toward the outside wall. The cyan pad is halfway along that straight.

The [arena generator](clear_skies.gd) supplies its road profile to the Sentinel. It flies 4.05 m above the local surface through the hall and over both grades. The [duel checks](tests/duel_test.gd) cover pursuit, the shield pad, a cell blast, uphill and downhill shots, win, loss and restart.

## Repeat the lap

Run from the project root after import.

```sh
godot --headless --path . --fixed-fps 60 --script arenas/clear_skies/tests/lap_test.gd
godot --path . --fixed-fps 60 --disable-vsync --resolution 1920x1080 --script arenas/clear_skies/tests/lap_test.gd -- /tmp/clear-skies-lap
```

Choose a new absolute output folder for each graphical run. The [lap test](tests/lap_test.gd) starts at full speed, steers through both bends and checks ground contact, wall clearance, speed, chase boom extension and finish position. It takes six frames per view when given a folder.

In the [26 December 2026 replay](../../progress_diary/index.html#clear-loop), all three views finished 0.53 m from spawn. Horizontal speed ranged from 217.3 km/h on the grades to 220 on the flats. The chase camera stayed fully extended. These checks cover the centerline at normal hover height. Jump clearance remains untested.

| View | Median frame time | 95th percentile |
| --- | ---: | ---: |
| Chase | 8.01 ms | 12.12 ms |
| First person | 8.15 ms | 11.57 ms |
| Cockpit | 8.14 ms | 11.86 ms |

Godot 4.8 Forward+ on Apple M4 Pro at 1920 × 1080 with VSync disabled. These are elapsed times between physics ticks during a single rendered lap per view. The script skips the first six ticks, capture ticks and the following tick. Use this as a baseline for later passes on the same machine.

## Combat replay

Run the [combat replay](tests/combat_run.gd) with the following command. Append `-- /tmp/new-capture-folder` with a fresh absolute folder to save the [gameplay frames](../../progress_diary/index.html#clear-duel).

```sh
godot --path . --fixed-fps 60 --disable-vsync --resolution 1920x1080 --script arenas/clear_skies/tests/combat_run.gd
```

Each view starts with 250 ticks of full thrust from the upper deck through the freight hall. Two separate stationary exchanges follow, one inside the hall and one on the high street. In each exchange the pilot takes one bolt and lands three pulses, leaving 75 player and 40 Sentinel shield points.

| Descent and hall pass | Median | 95th percentile |
| --- | ---: | ---: |
| Chase | 8.34 ms | 8.57 ms |
| First person | 8.34 ms | 8.53 ms |
| Cockpit | 8.33 ms | 8.59 ms |

Measured on 26 December 2026 in Godot 4.8 Forward+ on Apple M4 Pro at 1920 × 1080 with VSync disabled and capture off. These elapsed tick times exclude the first six ticks, five screenshot stations and their following ticks. The stationary exchanges are outside the timed segment.
