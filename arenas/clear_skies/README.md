# Clear skies · Freight loop

Open [duel.tscn](duel.tscn) for combat or [flight_loop.tscn](flight_loop.tscn) for solo practice in Godot 4.8 and press **F6**. You can also press **F5** and choose Clear skies in the service bay. The [daylight study](../../art_concept/04_clear_skies.png) inspired the dry pavement, visible ship shadow and contrast between open streets and a roofed industrial hall.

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

The two straights run at X = −64 and +64 m. The road drops from 12 to 0 m between Z = 166 and 52 m and climbs symmetrically on the far side. Both bends have a 64 m centerline radius. The portal walls are 36 m apart. The portal header clears 16 m. The lowest trusses are about 13.4 m above the road. The shared road builder generates the pavement and collision from matching triangles.

## Duel

One of the three Sentinels starts just inside the freight hall, 6 m right of your firing line. Track it as it climbs the ramp. The amber cell on the left inside the hall can hit either craft within 16 m. For a recharge, follow the north bend onto the high street and move 14 m toward the outside wall. One cyan pad sits halfway along that straight. The others are on the north bend and just right of center inside the hall when approaching from spawn.

The [arena generator](clear_skies.gd) supplies its road profile to the Sentinel. It flies 4.05 m above the local surface through the hall and over both grades. The [duel checks](tests/duel_test.gd) cover pursuit, the shield pad, a cell blast, uphill and downhill shots, win, loss and restart.

## Repeat the lap

Run from the project root after import.

```sh
godot --headless --path . --fixed-fps 60 --script arenas/clear_skies/tests/lap_test.gd
godot --path . --fixed-fps 60 --disable-vsync --resolution 1920x1080 --script arenas/clear_skies/tests/lap_test.gd -- /tmp/clear-skies-lap
```

Choose a new absolute output folder for each graphical run. The [lap test](tests/lap_test.gd) starts at full speed, steers through both bends and checks ground contact, wall clearance, speed, chase boom extension and finish position. It takes six frames per view when given a folder.

In the [26 December 2026 replay](../../progress_diary/index.html#clear-loop), all three views finished 0.53 m from spawn. Horizontal speed ranged from 217.3 km/h on the grades to 220 on the flats. The chase camera stayed fully extended. These checks cover the centerline at normal hover height.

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

## Freight hall clearance and lighting

The [revised hall](../../progress_diary/index.html#freight-light) has six roof slots between seven trusses. The openings cast moving bands of light across the cockpit as you fly through. Shutters and warm work lights mark each bay. Magenta and cyan arrows above the walls mark the right turns on the clockwise route.

Run the [jump test](tests/jump_test.gd) from the project root.

```sh
godot --headless --path . --fixed-fps 60 --script arenas/clear_skies/tests/jump_test.gd
```

At full speed, seven takeoff positions in both directions and three views give 42 centerline jumps. The highest camera position inside the hall was 11.85 m above the road. The test checks a 13.25 m ceiling below the lowest steelwork, verifies landing and checks that the chase boom stays extended. It does not cover jumps alongside the walls.

The table compares the previous daylight duel (33a301b) with the revised surfaces on the same Apple M4 Pro. Both routes used Godot 4.8 Forward+ at 1920 × 1080 with VSync and PNG capture off. Each cell gives median / 95th percentile elapsed milliseconds between physics ticks. The rows cover one run per view on 26 December 2026.

| Route | View | Before (ms) | After (ms) |
| --- | --- | ---: | ---: |
| Lap | Chase | 8.385 / 8.756 | 8.314 / 8.670 |
| Lap | First person | 8.338 / 8.632 | 8.300 / 8.664 |
| Lap | Cockpit | 8.338 / 8.649 | 8.310 / 8.658 |
| Duel descent | Chase | 8.344 / 8.642 | 8.331 / 8.719 |
| Duel descent | First person | 8.336 / 8.627 | 8.295 / 8.661 |
| Duel descent | Cockpit | 8.336 / 8.630 | 8.327 / 8.632 |

## Daylight materials

The [revised daylight pass](../../progress_diary/index.html#freight_noon) uses [Kloofendal 48d Partly Cloudy (Pure Sky)](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky) from [Poly Haven](https://polyhaven.com/license), CC0. The sky shader maps the verified 2K HDR panorama to the course sun. [Shared scans](../shared/materials/README.md) add surface detail to the freight loop. The magenta display samples a region of the project's [Rain Market study](../../art_concept/12_rain_market.png), starting at pixel (177, 0) and measuring 262 × 248 pixels. The opposite skyline is procedural.
