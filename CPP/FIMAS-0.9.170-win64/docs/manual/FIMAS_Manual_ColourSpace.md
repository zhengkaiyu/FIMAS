# Colour Space (ColourSpace)

**What it does.** Reads a colour (RGB) image back into the CIE colour space: for every pixel its chromaticity (x, y) — its colour without its brightness — its luminance, the uniform u′v′ coordinates, and its hue angle and distance from white. The dialog shows where the pixels sit on the chromaticity diagram and links the diagram to the image both ways.

**When to use it.** It is the reading side of [Colour Composite](FIMAS_Manual_ColourComposite.md). For a composite made in the `cie` space a pixel's chromaticity *is* its mixture of the channels' assigned colours: a pixel on the line between two channels' points is a ratio of those two channels, a pixel inside a triangle a three-way mixture. So a region of the diagram is "the pixels with this mixture" — draw it and it becomes an ROI on the image. On any other colour picture (an imported TIFF / PNG / JPG, a camera image) it says where its colours sit on a screen. It is **not** a measurement of a spectrum: an RGB image has three numbers a pixel.

⚠ **"Is its mixture" holds where the composite did not clip.** Measured through both operations (40 random composites of each kind): a pixel with no component at full scale reads back within 4·10⁻⁸ of its mixture. A pixel the composite had to cut off — its default `normalise: clip`, where bright channels overlap — reads up to 0.025 (two channels) or 0.07 (three) in x, y away from it; in a three-channel composite with every channel bright, typically 12 of 64 pixels. They are counted ("at full scale") in the note and in the dialog's line; `clipped: exclude` leaves them out; and a composite made with `normalise: scale` has none (its one pixel at full scale is its brightest, not cut off).

## At a glance

**What it is for.** *What it does* above gives it in full: the CIE chromaticity, luminance, hue and distance from white of every pixel of a colour (RGB) image, with a summary of the pixels used. It works on dense images only.

**When to use it — and when not.** *When to use it* above gives the cases. The image must have three colour channels and no decay or parameter axis; anything else is refused, with the reason. To make a colour image from separate channels, run `ColourComposite` first. The operation also refuses, with the counts, when no pixel has a chromaticity: every pixel is darker than `min_luminance`, or at full scale with `clipped: exclude`.

**Choosing the parameters.** `space` and `encoding` say how the values were written, so take them from where the image came from: a composite is read in the space it was made for (the dialog sets this when opened on one), an untagged picture is `sRGB`, and any image made to be looked at is `encoding: display`. Raise `min_luminance` by eye, when a dark background scatters over the diagram. Set `clipped: exclude` when pixels at full scale should not count; for ratio work, make the composite with `normalise: scale`, so that nothing is cut off. `rgb_channels` and `full_scale` are found automatically, and the note states what was used. *Parameters* below describes each.

**What you get, and how to read it.** *Output* below lists the seven planes of `<item>_xy` and the summary carried in the note and under `root|result|ColourSpace|…`. Three readings go wrong. The numbers are the chromaticity of the displayed colour, not a measurement of a spectrum. A pixel with a component at full scale may read nearer to white than its true colour; the note counts these as "at full scale". A display-encoded image read as `linear` moves every mixed colour while a pure primary and a grey stay where they are, so the error is easy to miss. *Tips* below covers photon noise and 8-bit pictures near black.

## In detail

**Output.** `<item>_xy`: the input's image axes with a parameter axis of seven planes.

| plane | what it is |
|---|---|
| `x`, `y` | the CIE 1931 chromaticity: where the pixel sits on the diagram |
| `Y` | its luminance (linear light, white = 1) |
| `u`, `v` | the CIE 1976 u′v′ coordinates — the same information on a scale where distances are comparable across the diagram (in x, y they are not) |
| `hue` | the angle about the white point in u′v′, degrees, counter-clockwise from +u′. The sRGB colours: red 12°, yellow 86°, green 128°, cyan 192°, blue 266°, magenta 308° |
| `chroma` | the distance from white in u′v′: 0 = grey; the sRGB primaries are at 0.26 (red), 0.12 (green), 0.31 (blue) |

A pixel darker than `min_luminance` has no chromaticity (black is 0 / 0, and just above black it is a ratio of two noises): NaN in every plane but `Y`. Pixels outside the region (*Restrict to selected ROI*) are NaN in all seven.

The result's note — and `root|result|ColourSpace|…` in its metadata — is the summary of the pixels used: `pixels`, `dark`, `clipped` (at full scale), `left_out` (those, when excluded); `mean_x`, `mean_y`, `mean_u`, `mean_v` (the chromaticity of their **summed light**: what the region would look like blurred to one pixel — a bright pixel counts for more, as it does in a mixture); `hue_deg` and `chroma` of that mean; `spread_uv` (the RMS distance of the pixels from their unweighted mean in u′v′: 0 for one colour); `pixel_mean_u`, `pixel_mean_v` (that unweighted mean itself: every pixel counts the same, whatever its brightness); `mean_Y`; `full_scale`.

**Parameters.** The Help panel (F1) has each in full.

| parameter | default | what it is |
|---|---|---|
| `space` | `sRGB` | the RGB space the values are in: `sRGB`, `Display P3`, `Adobe RGB`, `Rec.2020` — Colour Composite's `display` names (spaces, dots and case do not matter). An untagged picture is sRGB; a composite is in the space it was made for (the dialog sets it from the composite's recording) |
| `encoding` | `display` | `display`: the values carry the space's transfer curve ("gamma") — a composite, a photograph. `linear`: proportional to light already. ⚠ Read wrongly, every *mixed* colour moves (a pure primary and a grey do not, so it is easy to miss) |
| `full_scale` | `0` (automatic) | the component value that is "full": 255 for 8-bit data, 65535 for 16-bit, else 1 — or the largest component when the values exceed 1 (the note says so) |
| `min_luminance` | `0.01` | the floor, linear light with white = 1 (a display value of about 0.10, 25 of 255). Raise it when a dark background scatters over the diagram |
| `rgb_channels` | `[]` (automatic) | which channels are R, G, B. Found: a composite 0, 1, 2; an imported colour image 1, 2, 3 (its channel 0 is a luminance the loader put in front). Any three channels can be named |
| `clipped` | `keep` | pixels with a component at full scale: `keep` (read like any other, counted) or `exclude` (no chromaticity, left out of the summary, counted as left out) |
| `rois` | — | *Restrict to selected ROI* |

## The dialog — `Analyser → Pixel maps / statistics → Colour Space…`

- **How the image is read** (left): the parameters (*leave out pixels at full scale* is `clipped: exclude`). Under them a line says what was decided — the space, the encoding, the full scale and where it came from, which channels, how many pixels of the plane have a chromaticity, how many are under the floor and how many are at full scale (on a composite that clipped: what that does to them). Change a parameter and the picture is read again. Opened on a composite, the colour space is set to the one the composite was made for.
- **The diagram** (middle): the CIE chromaticity diagram with the gamut of the chosen space and the **cloud** — one point a pixel of the plane on screen, brighter where there are more (the strip under it scales the density; logarithmic helps a cloud with a dense core). *colours* paints the diagram in the colours its points stand for. The cloud is read with the same code as the operation, so the picture and the operation's numbers cannot disagree.
  - For a composite made in the `cie` space the points the channels were put at are drawn as reference marks (`ch 0`, `ch 1`, …): a pixel's place among them is its mixture.
- **Image → diagram.** *Image regions* lists the image's ROIs and the cursor. Select one or more: their pixels are marked on the diagram in the ROIs' colours, their mean as a larger mark. Select *Cursor pixel* and the pixel under the main viewer's cursor (with its bin) is marked as the cursor moves.
- **Diagram → image.** Draw a region on the diagram with the tools above it (rectangle, ellipse, polygon, freehand; *Select* moves one): the pixels whose chromaticity it holds are tinted on the image. **Make image ROI** (the mask button on the diagram's tool bar) keeps them as a mask ROI on the image (named `colour`), for any other operation. A region that holds no pixel is no selection.
- **The numbers** (the table): for the whole image (the plane on screen), each selected image region and the diagram's selection — pixels with a chromaticity; x, y of their summed light; its hue and distance from white; the spread in u′v′; the mean luminance.
- **Calculate / Apply.** Calculate runs the operation and shows the seven maps below the table (a *Plane* picker; scroll down on a small screen); Apply saves that result (`<item>_xy`). The dialog stays open. A movie or a Z stack: the diagram shows the frame on screen, the operation maps every frame.

Alt+double-clicking a `_xy` result (or *Re-open the operation that made this* on its right-click menu) re-opens the dialog on its image with the recorded parameters; a plain double-click displays it.

## Tips

- **A composite's ratio map.** Composite two channels in `cie` space — with `normalise: scale`, so that nothing is cut off — and open Colour Space on the result: the cloud lies on the line between the two marks (measured: within 3·10⁻⁸ of it). A rectangle across part of the line is "pixels with this ratio"; Make image ROI, then run anything else inside it.
- **Distances in u′v′, not x, y.** The diagram is drawn in x, y (the familiar horseshoe), where the same step is a large colour change in the blue corner and a small one in the green. `chroma`, `spread_uv` and `hue` are in u′v′ for that reason.
- **Photon noise spreads a cloud.** A two-channel composite of Poisson counts has a cloud whose width is the counting noise, not biology: measured for two channels with equal means and vertices 0.15 apart in u′v′, the spread is 0.025 at 5 counts a pixel, 0.012 at 20, 0.005 at 100 and 0.002 at 500 — about 0.35 × the vertices' separation / √counts. Bin first, or read regions (the table's row is the summed light of the region — noise averages out of it).
- **8-bit pictures near black** are coarse: one grey level is a visible step in chromaticity under about Y 0.02 (a uniform colour written as 8-bit values spreads by 0.004 in u′v′ at Y 0.005, 0.003 at Y 0.01, 0.001 at Y 0.05; as 16-bit values by under 2·10⁻⁵). The default floor is there for that.
- **A clipped pixel** (a component at full scale) may be further out than read; the note counts them.

<!-- examples:begin ColourSpace -->
## Worked examples on the template data kit: ColourSpace

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f17_colour.fimas`, item `rgb_patches`** (an 8-bit RGB patch image (primaries, secondaries, white, grey; brightness falling down the rows) and three overlapping intensity planes for a composite, unclipped and driven past full scale)

```json
{}
```

an sRGB patch image: all the patches together are white (D65). It returns: the result's `mean_x` = 0.3127 (within 0.003); the result's `mean_y` = 0.329 (within 0.003); the max of the plane `x` = 0.64 (within 0.005).

**`f17_colour.fimas`, item `three_planes`** (an 8-bit RGB patch image (primaries, secondaries, white, grey; brightness falling down the rows) and three overlapping intensity planes for a composite, unclipped and driven past full scale)

A chain, each step on the first output of the one before:

1. `ColourComposite` `{"normalise":"scale"}`
2. `ColourSpace` `{}`

a composite read back with ColourSpace: scaled, not clipped (only the few brightest pixels sit at full scale), and the three colours together are white. It returns: the result's `clipped` = 0 (within 5); the result's `pixels` = 1973 (within 40); the result's `mean_x` = 0.3127 (within 0.004); the result's `mean_y` = 0.329 (within 0.004).

<!-- examples:end ColourSpace -->










<!-- parameters:begin ColourSpace -->
## Parameter reference: ColourSpace 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `clipped` | string | `"keep"` | `keep`, `exclude` | Pixels with a component at full scale: keep them (counted in the note), or leave them out - a composite that overflowed has clipped them away from their true mixture |
| `encoding` | string | `"display"` | `display`, `linear` | display = values carry the space's transfer curve (any image made for a screen); linear = proportional to light |
| `full_scale` | number | `0` |  | The component value that is full; 0 = automatic (255 or 65535 by data type, else 1, or the largest value when above 1) |
| `min_luminance` | number | `0.01` |  | Pixels with linear luminance (white = 1) under this have no chromaticity |
| `rgb_channels` | array of integer | `[]` |  | [r, g, b] channel indices; empty = automatic (an RGB composite: 0,1,2; an imported colour image: 1,2,3) |
| `space` | string | `"sRGB"` | `sRGB`, `Display P3`, `Adobe RGB`, `Rec.2020` | The RGB colour space the image's values are in (a composite's `display`) |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end ColourSpace -->

<!-- speed:begin ColourSpace -->
## Speed and threads

**Runs on one core** — the chromaticity pixel by pixel. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end ColourSpace -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on every axis: the conversion is pixel by pixel. See *A calibration passes down* in the main manual.

## Design & implementation

*(1.0.0 new: the §3.6 colour-space analyser, increment 66, 2026-10-05; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on every axis (`test_calibration_down`); FIMAS 0.9.139 (162he-e), the operation unchanged: `keeps_calibration` no longer names the decay axis, which no input of it has)*

**Files.** `core/include/fimas/math/colour_space.h` (`ChromaReader`: one pixel R, G, B → `Chroma`; `ChromaStats`: the summary accumulator), `core/include/fimas/items/rgb_layout.h` (`rgb_layout_of`: which channels are R, G, B; `rgb_full_scale_of`), `core/src/plugins/colourspace_operation_plugin.cpp`; the dialog `tools/fimas_viewer/src/colourspace_dialog.{h,cpp}`; `ChromaticityView::set_analysis` (the diagram's mouse given to `PlotView2D`'s ROI tools: nothing is dragged, everything is brushed). The space names are `colour::space_names()` — the ones Colour Composite's `display` uses.

**Reuse.** The colour mathematics is `math/colour.h` (the spaces' primaries, white points and transfer curves, `xy_to_uv`), the module Colour Composite mixes with — reading is its inverse, not a second implementation. The diagram is `ChromaticityView`; the brushing, tint, reverse marks and tool bar are `PlotView2D` + `scatter_roi_link`, as in Barycentric and NCPCA; the region list is the dialog base's; the ROI restriction is `roi_restrict_mask` (input = OptionalRestrict, reduction = Mask). `op_fail` / `op_result` (the reason to the reporter; the note + `root|result|…`) are the event analysers' helpers of increment 64 made every operation's (`op_plugin_helpers.h`).

**Algorithm.** Per pixel: value / full scale → the space's inverse transfer curve when `display` → linear RGB → XYZ by the space's matrix → x = X / (X + Y + Z), y = Y / (X + Y + Z); u′ = 4x / (−2x + 12y + 3), v′ = 9y / (−2x + 12y + 3); hue = atan2(v′ − v′w, u′ − u′w), chroma the distance. The summary sums X, Y, Z (the mean chromaticity is that of the summed light) and u′, v′ and their squares (the spread). One pass, nothing allocated per pixel.

**Measured** (sandbox; populations of seeds). `m66`, through the registered operations.
- *The round trip* (a `cie` composite of random in-gamut vertices and random weights 0.05–0.95, read back; the worst pixel of each of 40 images): pixels with no component at full scale 2.9·10⁻⁸ [2.4, 3.8]·10⁻⁸ in x, y — the float the composite is stored in. All pixels of a default (`normalise: clip`) composite: two channels up to 0.025 (0–12 of 64 pixels at full scale), three channels median 0.020, up to 0.072 (median 12, up to 50 of 64). With `normalise: scale`: 2.9·10⁻⁸ [2.5, 3.7]·10⁻⁸ for all pixels.
- *8-bit quantisation* (one colour, a dithered 32 × 32 patch, 24 colours): spread in u′v′ 0.0036 [0.0024, 0.0045] at Y 0.005, 0.0028 [0.0019, 0.0034] at Y 0.01, 0.0021 at 0.02, 0.0013 at 0.05, 0.0008 at 0.2; the mean stays within 1.6·10⁻⁴ of the true colour. 16-bit: 1.5·10⁻⁵ at Y 0.005. Hence the default floor of 0.01.
- *Photon noise* (two channels, Poisson, equal means, vertices 0.149 apart in u′v′, 64 × 64, 24 seeds): spread 0.0249 [0.0244, 0.0259] at 5 counts, 0.0119 at 20, 0.0052 at 100, 0.0023 at 500; the summed-light mean within 7·10⁻⁴ of the 1 : 1 mixture at every level.
- *Time*: 2048 × 2048 RGB (float) 0.93 s, one core.

**Edge cases.** Not an image, fewer than three channels, a decay / parameter axis: does not apply. Three or more untagged channels with no loader metadata: refused with "give rgb_channels". A channel index that does not exist: refused, naming it. No pixel over the floor: refused, with the count and the floor. A pixel with a NaN / infinite component has no chromaticity (it is counted with the dark ones). A negative component is not a colour of the space (and the curves start at 0): read as none of that primary.

**Tests.** `tests/core/test_colourspace.cpp`: the primaries and white of each space land on the space's own chromaticities; the hue and distance from white of the sRGB primaries; display against linear; a cie composite read back is the mixture — and where it clipped it is not, is counted, and is left out on request; the floor; the full scale by type and from the data; the imported layout; named channels; the region; the summary against a brute-force sum; refusals say why (the help contract is `OperationHelp.DocumentsEveryParameterItDeclares` in `test_pipeline.cpp`, for every operation). `gui66` (offscreen): the cloud and the table against the operation, both links, the mouse, the parameters, Calculate / Apply.

**Not built.** "Send this region to Colour Composite" (a brushed region as a composite's polygon); a Lab / HSV view of the cloud (the diagram's other domains are Colour Composite's); statistics per frame.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
