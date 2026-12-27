# Waterfront surface presets

Assign [concrete.tres](concrete.tres) or [painted_steel.tres](painted_steel.tres) to a rigid mesh in Godot. Apply object scale before export so that one local unit equals one metre. The [mapping shader](scan.gdshaderinc) projects along the dominant face axis and requires no UV unwrap. Use it on planar architecture. Curved objects can show seams where the projection axis changes.

The presets default to plain surfaces. [The bay wrapper](../crane_bay.gd) duplicates the materials while sharing the textures. It enables the curb stripe and damp edge on Aggregate, and the column or bridge corrosion pattern on Ochre. Clear the corresponding preset on the wrapper before loading it to use the original procedural finish. The [comparison](../../../progress_diary/index.html#pbr) uses matching cameras in two builds.

## Emission masks

The [cyan diffuser](cyan_diffuser.tres) and [warm-white numeral](bay_number.tres) use the same [strip shader](light_strip.gdshader). Give each strip its own UV island covering 0–1 with U along its longer dimension. The [Blender generator](../art_source/crane_bay.py) creates these coordinates before joining the mesh. The emission shader uses normalized UVs and the original grain texture. The strip positions and the digit shapes come from the mesh.

For the numbered bays, UV2.x stores which of the four signs use each bar. Bits 0–3 correspond to 01–04. The [wrapper](../crane_bay.gd) selects one bit per mesh instance when it enters the scene. The leading zero uses all four bits. Unlit bars appear as dark glass. The diffuser keeps a zero mask so it stays on for every bay. Preserve both UV layers when exporting the mesh.

Adjust the preset tint, intensity, inset, feather and rim level in the Inspector. Duplicate a preset for a different color or brightness on a single panel. The cyan preset uses a wider inset than the numerals. Neither preset changes the existing trolley marker. See [all three views](../../../progress_diary/index.html#emission).

## Source and license

The six unmodified JPEGs below are from Poly Haven, downloaded and verified on 25 December 2026 with Poly Haven MCP. Both sets are released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The license applies to the source textures. The shaders and Godot material presets are project work.

| Poly Haven asset | Authors | Tile size | 2048 × 2048 maps |
|---|---|---|---|
| [Concrete Wall 006](https://polyhaven.com/a/concrete_wall_006) | Charlotte Baglioni, photography · Dario Barresi, processing | 2 × 2 m | [Color](concrete_wall_006_diff_2k.jpg) · [OpenGL normal](concrete_wall_006_nor_gl_2k.jpg) · [ARM](concrete_wall_006_arm_2k.jpg) |
| [Rusty Metal 02](https://polyhaven.com/a/rusty_metal_02) | Rob Tuytel | 1 × 1 m | [Color](rusty_metal_02_diff_2k.jpg) · [OpenGL normal](rusty_metal_02_nor_gl_2k.jpg) · [ARM](rusty_metal_02_arm_2k.jpg) |

Base color is sampled as sRGB. Normal and ARM maps use linear data. ARM packs ambient occlusion in red, roughness in green and metallic in blue. The steel shader tints the scan amber and raises metallic response where wear exposes bare steel. The concrete shader balances the warm scan against the existing slab color and shifts the pattern at the bay’s two-metre joints. Both use mipmaps and anisotropic filtering.

## Harbour sky

[Belfast Sunset (Pure Sky)](https://polyhaven.com/a/belfast_sunset_puresky) from [Poly Haven](https://polyhaven.com/license), CC0. The original verified 2K Radiance HDR panorama supplies cloud luminance for the cool dusk grade in harbour_sky.gdshader.
