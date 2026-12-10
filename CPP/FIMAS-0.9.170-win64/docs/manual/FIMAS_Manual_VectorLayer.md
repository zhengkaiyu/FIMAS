# The vector-field layer (arrows over an image)

*A display layer, not an operator (§3.6 increment 52b, 2026-09-28). One module for
every image view: the main viewer's panels and the analyser panes. Used by
[DiffusionMap](FIMAS_Manual_DiffusionMap.md) and, since increment 56, by
[FluxMap](FIMAS_Manual_FluxMap.md) (its front and flow maps; the mask by FluxMap's
own planes).*

**What it does.** Draws the flux or velocity of an item that carries one as
**arrows** over whatever the panel shows — the arrow is the direction a population
goes, per cell of pixels, on the same frame, Z slab and channel as the image. On
request (**Tensor**) it draws the local diffusion tensor of the current frame as
ellipses. It changes nothing in the data: it reads the item's planes and paints.

**When it appears.** An item with `Jx` / `Jy` (the flux) or `vx` / `vy` (the
velocity) PARAMETER planes — a DiffusionMap `_diffmap`, a FluxMap `_front` or
`_flow`. The main viewer switches
the arrows on the first time such an item is shown and remembers what you set per
item (a display preset records it too, but applying a preset does not restore it
yet); an analyser pane shows a **Vectors** row under its toolbar for such a result.

**The controls** (the main viewer's **Vectors** section; the pane's Vectors row):

| control | what it does |
|---|---|
| **Arrows** | the live layer on / off |
| **J / v = J/c** | DiffusionMap: the flux of the signal, or the velocity (µm/s) — comparable across large intensity differences (a FluxMap item has only v) |
| **Mask** (on) | hides the cells where the estimator says the vector is not measured, by the planes the item carries — DiffusionMap: D_iso ≤ 0, or its standard error half of it or more (without the mask 40–60 % of a local experiment's arrows point at random); FluxMap front: `flag` 1 (a wave's source or a collision) or `rel_se` ≥ 0.1; FluxMap flow: `grad_snr` < 3 (a low-SNR wave: 34° → 13° median). The map's values are not changed |
| **length** | a factor on the automatic scale: the frame's 95th percentile of the shown arrows is 0.9 cell; the longest arrow is capped at 1.5 cells |
| **cell** | data pixels per arrow; *auto* keeps arrows at least 16 screen pixels apart, so zooming in shows more of them |
| **Tensor** | the tensor of THIS frame (not live): an ellipse √D_max × √D_min at θ where the anisotropy is significant (most of the cell's pixels over the χ²(2) 1 % level), a dimmed circle of √D_iso elsewhere. Cleared when the frame changes |
| **X / Y plane** (main viewer) | other planes for the two components; *auto* = Jx / Jy (or vx / vy) |

**Reading it.** The arrow is the mean of its cell (the block mean is steadier than a
single pixel's value), drawn at the centroid of the pixels it averages — at a
region's edge, over the region's part of the cell. The scale is per frame: a flux
that decays keeps readable arrows; the magnitude itself is the `J_mag` / `v_mag`
plane, and the legend at the bottom left says what an arrow of one cell stands for.
Physical components reach the screen through the pixel sizes (dx ≠ dy is drawn
correctly) and a swapped (Y, X) view swaps them; a view that is not an X–Y image
draws nothing and the status line says why. The arrows are part of a PNG / TIFF
figure export of the panel.

## Design & implementation

**Where it lives.** The glyphs are computed by `display/include/fimas/display/vector_field.h`
(Qt-free, header-only, beside `dim_view.h`): the planes are read through a COPY of
the panel's DimView with PARAMETER re-fixed and the projection set to Mean, so a
glyph sits on exactly the frame, Z slab and channel the image shows (a slab is
averaged, NaN-aware). `gather_arrow_planes` reads them once per data change;
`arrows_from_planes` bins them into cells (the cell changes with the zoom);
`build_tensor_glyphs` makes the Tensor snapshot. The viewer's `vector_field_layer`
paints them into a widget-size image — rebuilt only when the frame, the zoom / pan /
size, the data or the settings change — so any other repaint (the crosshair, an
ROI drag) is one blit. What the planes read is tracked by a signature (the array,
its size and a sampled fingerprint, the image axes, every non-PARAMETER dim's
state), so picking another plane to show neither moves the arrows nor drops the
Tensor snapshot, and a re-Calculate that reuses the memory is still caught.
`VectorFieldControl` is the one control widget, bound to a panel like the LUT
control; `ColumnWidget::capture_display_state` carries a `vectors` block.

**Measured** (the survey, `claude/stage3-6-increment52b-vector-field-survey.md`;
DiffusionMap on its fixtures, 6–12 seeds): the direction of the noisy flux against
the clean one is uniform-random (85–90° median) over the flat field; the relative-SE
mask keeps the perturbation's core whole (99–100 %) and the shown arrows within
6–9° (median), and keeps 93 % of a field where the signal is everywhere; a noise
floor estimated from the field itself failed there (it hid 72 % of good arrows).
At a cell of 8 px the block mean beat the point sample (5.9° vs 9.6°). Cost on
1000 × 1000 px: arrows ~0.2 µs each, an ellipse ~6 µs (hence the Tensor button);
the cached layer blits in ~0.3 ms; reading a plane through the DimView 0.9 ms at
256², 5.5 ms at 512² (a frame change reads 4 planes for arrows). In the pane: a
repaint 1.2 ms, a frame change 8.5 ms (64² × 24 frames, 670 × 600 px).

**Kai's rulings (2026-09-28).** Ellipses: "a view button instead of live … it
doesn't provide too much information accurately" → the Tensor button. Mask: "useful
for viewing without noise distraction. have it on/off as an option" → on by
default, a checkbox. Scale: "arrow is more important for direction information, the
scaling is less important" → one automatic per-frame scale and a length factor.
Keep J as DiffusionMap publishes it. Auto-on for flux items in the main viewer.
FluxMap's two-item output waits for its own increment.

**FluxMap (56).** The mask reads `rel_se`, `grad_snr` and `flag` when the item has
them (thresholds `mask_v_rel_se` 0.1 and `mask_snr` 3 in the spec and the preset
JSON); the legend says |v| when the arrows are `vx` / `vy`; the J / v choice and the
Mask checkbox are enabled only when the item has what they choose between.

**Tests.** `tests/core/test_vector_field.cpp`: the planes by name, a uniform field
(one direction, 0.9 cell, the length cap), a radial field, NaN and masked pixels
(and the centroid), dx ≠ dy, a swapped view and a non-X–Y view, the frame and a
Z slab averaged, an outlier capped, the tensor glyphs (the shape 2 : 1 vs the
circle), and DiffusionMap's own output on the isotropic spot bleach (the arrows
point in; tolerances from 12 seeds); FluxMap's masks (flag, rel_se, grad_snr; the
centroid of a partly flagged cell) and the op's front map of a radial wave (the
arrows point out, the source hidden). The pane and the main viewer are checked
offscreen (auto-on, mask, the Tensor button kept on a plane pick and dropped on a
frame change, per-item memory, capture / apply of the display state).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
