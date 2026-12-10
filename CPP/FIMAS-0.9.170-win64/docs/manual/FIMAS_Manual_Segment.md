# Segmentation into objects (Segment)

*Operation `Segment` 1.0.0 (Stage 3 increment 96, 2026-10-16): the foundation of
the morphology family — Kai (2026-10-15): "Few more analyser: registration
related, area, volume, autoreconstruct cell from z stack, cell count, spine
count, bouton count."*

**What it does.** Turns an image into **objects** and measures each: a mask
from the image (smoothed, then thresholded — Otsu, a level, or the noise
floor; dark objects inverted), the mask tidied (holes filled, an opening, the
size gates), its connected components the objects, **touching objects parted
at the neck** by the watershed of the distance transform; then every object's
centroid, area or volume, perimeter or surface, intensity, bounding box and
principal axes. A movie is segmented frame by frame, a stack plane by plane
or as **one volume** (3-D objects). The row count of the objects table is the
**cell count**, its `area` / `volume` columns the sizes; the labels image is
one label per object (`Reconstruct` and `SpineBouton` make their own mask
from the image: they do not read it).

## At a glance

**What it is for.** Counting and sizing cells, nuclei, puncta, beads — any
object brighter (or darker) than its ground — in an image, over a movie, or
through a z stack; and making the labels later steps start from.

**When to use it — and when not.** Objects clearly above their ground, round
or compact: this. Thin processes (dendrites, axons, vessels) need a ridge
filter before the threshold and a skeleton after it — `Reconstruct` (and
`SpineBouton` for spines and boutons); here, turn *separate* off for them (a long flat ridge can part along
itself). Spots so small they are a few pixels wide are `PeakDetect`'s
feature mode (a sub-pixel centre and a size per spot), not objects to measure.
An SPC item is not segmented: bin it to an intensity image first.

**Choosing the parameters.** Start with the defaults — Otsu, holes filled,
the separation on — and read the live tint in the dialog. Noise breaking an
object into specks: `smooth` 1–2 px, or `open_radius` 1. Objects a small part
of the field (Otsu drifts towards splitting the background): `threshold:
noise` with `noise_k` 4. Specks surviving: `min_size` (in µm² / µm³; the live
table shows the sizes). Two cells read as one: `separate` on, `min_distance`
0 (auto) or a little under the cell radius; one cell read as two: raise
`min_distance` or turn `separate` off. A stack: `mode` volume for 3-D objects
(their volume and surface), planes for per-plane areas.

**What you get, and how to read it.** `<name>_labels` (0 outside, 1..n the
object) and `<name>_objects`, one row per object. `n_px` and `area` /
`volume` are the object's size (the pixels inside; a row with
`touches_border` 1 reaches the edge, so its size is a lower bound).
`perimeter` / `surface` count the pixel edges / voxel faces facing outside,
which for a round object runs about 4/π (2-D) or 1.5× (3-D) above the smooth
figure — a staircase measure, right for comparisons, not for a circle's
circumference. `equiv_diam` is the disc / sphere of the same size. The
threshold used, the count and the sizes are in the note and under
`root|result|Segment|…`.

## The dialog

**Opening it.** Select an image, a movie or a stack and choose **Analyser ▸
Morphology ▸ Segment…**.

**The live view.** The pane shows the image with the objects the current
settings find **tinted** on it — the first frame and the middle plane,
through the operation's own engine — and the box beside the parameters lists
them (the count, the threshold, the first rows with their areas). Every
control re-tints at once, so a threshold or a size gate is judged by eye. The
stack as one volume has no live tint (the 3-D run is Calculate's). The live
level is the shown plane's own: with one level for the whole item (the
default) Calculate's on a movie or a stack can differ.

**The controls.** *Channel* (summed, or one). *Stack*: plane by plane or one
volume (greyed without Z). *Smooth*. *Threshold*: Otsu, a level, the noise
floor with its *k*; *Level from*: one level for the whole item (the default —
an empty frame or plane then gives nothing) or a level per frame / plane
(follows bleaching). *Dark objects*. *Fill holes*, *Opening*, the *Size
gates*. *Touching objects*: part them, the seeds' least distance (0 = auto).
The lengths read in µm and the gates in µm² (µm³ as one volume); the **µm | px**
switch on the right of the header (0.2.188) shows them in pixels and px² (voxels)
— *Smooth*, *Opening* and the seeds' distance are pixels to the operation
whichever is shown; the gates' `size_unit` follows the switch, their values
converted, and a recorded step in pixels opens at px. A region drawn in the pane (or chosen in its list)
restricts the segmentation to it.

**Calculate / Apply.** **Calculate** runs every frame and plane and puts the
labels in the pane (its selector offers the objects table too); the box lists
the result. **Apply** saves `<name>_labels` and `<name>_objects` under the
item. A change of settings after Calculate shows only in the live line under
the parameters: the pane and the box keep the result until the next
Calculate (Apply then computes afresh).

<!-- examples:begin Segment -->
## Worked examples on the template data kit: Segment

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f21_morphology.fimas`, item `cells_field`** (a field of nine round cells of known size (two pairs in contact, one at the edge) on a noisy ground, and a z stack of a filled cell (a soma with two processes) of known volume)

```json
{}
```

nine cells counted, the two touching pairs parted at the neck; one row per cell. It returns: the result's `n_objects` = 9; the number of items it gives = 2.

**`f21_morphology.fimas`, item `cells_field`** (a field of nine round cells of known size (two pairs in contact, one at the edge) on a noisy ground, and a z stack of a filled cell (a soma with two processes) of known volume)

```json
{"separate":false}
```

without the separation the two touching pairs are one object each: seven. It returns: the result's `n_objects` = 7.

**`f21_morphology.fimas`, item `cell_stack`** (a field of nine round cells of known size (two pairs in contact, one at the edge) on a noisy ground, and a z stack of a filled cell (a soma with two processes) of known volume)

```json
{}
```

the filled cell as one 3-D object of its volume (a sphere and two cylinders, 143 um^3; the voxel count runs a little over). It returns: the result's `n_objects` = 1; the result's `total_volume` = 143 (within 30).

**`f21_morphology.fimas`, item `cell_stack`** (a field of nine round cells of known size (two pairs in contact, one at the edge) on a noisy ground, and a z stack of a filled cell (a soma with two processes) of known volume)

```json
{"mode":"planes"}
```

the same stack plane by plane: one object on each of the seven planes the soma crosses (the processes lie within them). It returns: the result's `n_objects` = 7.

**`f22_vessels.fimas`, item `vessel_stack`** (a vessel network of known geometry in a z stack - a trunk, two daughters, a granddaughter and an anastomosis closing one loop - and its maximum projection)

```json
{"separate":false}
```

the network as one 3-D object (Segment's separation is for compact objects: on tubes its seeds split the branches - Reconstruct is the tool for them). It returns: the result's `n_objects` = 1.

<!-- examples:end Segment -->

<!-- parameters:begin Segment -->
## Parameter reference: Segment 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | integer | `-1` |  | The channel segmented: -1 = the channels summed, else the index |
| `fill_holes` | boolean | `true` |  | Background enclosed by an object becomes part of it (a hollow-looking cell is one cell) |
| `invert` | boolean | `false` |  | Dark objects on a bright ground: inside = below the threshold |
| `level` | number | `0` |  | threshold absolute: a pixel is inside when its value is >= level (<= level with invert) |
| `level_scope` | string | `"global"` | `global`, `each` | otsu / noise: ONE level from every frame and plane of the item (global: an empty plane or frame then gives no objects) or a level per frame / plane (each: follows bleaching, but an empty plane's noise is split in two) |
| `max_size` | number | `0` |  | Objects larger than this are dropped (size_unit); 0 = none |
| `min_depth` | number | `0` |  | separate: a seed must stand this far (px) above the saddle where its basin meets a stronger seed's, else it is a spur of it (a ridge along a process is one seed); 0 = auto (a quarter of the seed's own height) |
| `min_distance` | number | `0` |  | separate: the least distance (px) between two seeds; 0 = auto (the typical object radius: the median over the objects of their largest distance to the background, at least 2 px) |
| `min_size` | number | `0` |  | Objects smaller than this are dropped (size_unit); 0 = none |
| `mode` | string | `"auto"` | `auto`, `planes`, `volume` | A stack: every plane on its own (planes: a labels stack, objects per plane) or the stack as ONE volume (volume: 3-D objects, their volume and surface); auto = volume when the item has a Z axis |
| `noise_k` | number | `3` |  | threshold noise: how many robust SDs (1.4826 x MAD) above the median |
| `open_radius` | number | `0` |  | A binary opening of this radius (px): removes specks and necks narrower than 2 x radius; 0 = none |
| `rois` | array | none |  | Optional region ROI(s) on the x-y plane: only the pixels inside are segmented |
| `separate` | boolean | `true` |  | Part touching objects by the watershed of the distance transform: the seeds are its maxima at least min_distance apart, each object the basin of one seed |
| `size_unit` | string | `"um"` | `um`, `px` | The unit of the size gates: um = um^2 in 2-D / um^3 in volume mode (pixels when the item has no pixel scale), px = pixels / voxels |
| `smooth` | number | `0` |  | Gaussian smoothing before the threshold, sigma in pixels (in Z: sigma / (dz/dx) planes, so it is isotropic); 0 = none |
| `threshold` | string | `"otsu"` | `otsu`, `absolute`, `noise` | otsu = the level that best splits the histogram in two; absolute = `level`; noise = the background median + noise_k x its robust SD |
<!-- parameters:end Segment -->

<!-- speed:begin Segment -->
## Speed and threads

**Uses the threads for part of its work** — the smoothing is shared among the threads; the threshold, the watershed and the measurements run on one core, and are most of the time.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 1024 × 1024 field of cells: 0.15 s on any number of threads; a 256 × 256 × 32 stack: 0.20 s. On a workstation with 16 cores (32 hardware threads): 0.14 s on any number of threads; the stack 0.20 s.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Segment -->

## Design & implementation

**Where the code is.** `math/segment.{h,cpp}` is the engine — one `Grid`
(w, h, d, the planes `az` = dz/dx pixels apart) for 2-D and 3-D alike:
`threshold_otsu` / `OtsuHist` (256 bins; the between-class variance is flat
across an empty gap between two modes, so the level returned is the MIDDLE of
the run of best bins, not its first edge — 119 instead of 195 on a clean
bimodal image before that rule), `noise_floor` (median, 1.4826 × MAD),
`gaussian_smooth` (separable, NaN-aware, the Z sigma divided by az),
`erode` / `dilate` / `open_mask` / `close_mask` by the exact Euclidean
distance transform (`distance_transform.h`, which gained `edt_squared_3d`:
the Felzenszwalb–Huttenlocher passes with the Z pass's parabolas az apart),
`fill_holes` (the background reachable from the border, 4 / 6-connected),
`label_components` (8 / 26 or 4 / 6), `size_filter`, `distance_to_background`,
`find_seeds` (the regional maxima of the distance that stand out by their
dynamics — `min_depth` above the saddle of a stronger one, auto a quarter of
their height — strongest first, kept when
at least `min_distance` from a kept seed of the same component; auto = the
median over the components of their largest distance, ≥ 2 px),
`watershed` (Meyer's priority flood from the seeds down the distance map,
confined to each component), `measure_objects` (pixels, centroid, bounding
box, the intensity moments, the boundary as pixel edges / voxel faces — a z
face counts 1, an x or y face az — the principal axes from the coordinate
covariance: 2-D closed form, 3-D the trigonometric eigenvalues, 4·√λ as an
ellipse's full axes). `items/segment_objects.{h,cpp}` is the operation's run
(`SegmentParams`, the schema members and help shared with the dialog,
`segment_run`: the image per frame / plane with the channel summed or picked,
one level for the item or per image, the region ANDed, the tidying, the
components, the gates, the separation, the measurement; `make_objects_table`:
the conformant table with the grid in the bin specs; `segment_run_note`).
`plugins/segment_operation_plugin.cpp` registers it (the labels item U32 by
`finish_op`, the table as the node's second output, `root|result|Segment|
n_objects / total_area | total_volume / threshold / volume_mode`).
`tools/fimas_viewer/src/segment_dialog.{h,cpp}` is the dialog on the §8
analyser frame (the pane shows the input with the live tint — the displayed
plane through `segment_run` on a plane item, label k in colour k mod 8 via
`EmbeddedImageView::set_region_tints`; Calculate's results through
`show_results`).

**Outputs.** `<name>_labels`: x × y [× z] × T, U32, meta
`root|result|Segment|labels`; `<name>_objects`: the core x, y, z (µm, the
centroid; z constant for a plane), T (s; constant without T), channel; `label`
(U32), `n_px`, `area` (µm²) + `perimeter` (µm) or `volume` (µm³) + `surface`
(µm²), `equiv_diam`, `mean`, `sum`, `max`, `min`, `bbox_x0/y0/x1/y1` (+ z0/z1
as a volume), `axis_major`, `axis_minor` (+ `axis_third` as a volume),
`angle` (2-D, degrees from +x), `touches_border`, `plane` (planes mode on a
stack). In the item's pixel scale; pixel units only on an item with no scale at all
(the units say so). Every image has a scale: a file that gave none is read
at 1 µm per pixel, assumed, and the result's note says so (increment 100).

**Tests.** `tests/core/test_segment.cpp`: the engine against geometry (Otsu on
a bimodal image, the 3-D EDT against brute force with anisotropic planes,
erode / dilate / open / holes on a square, 8- vs 4-connectivity, two touching
discs parted, a rectangle and a box measured) and the operation on planted
scenes (seven discs with a touching pair counted and measured, the three
thresholds, the gates, invert, a region, a movie frame by frame, a stack plane
by plane and as a volume — a sphere's volume within 20 %); the kit's
`f21_morphology` (nine cells with two touching pairs; a filled cell in a stack)
and its recipes.

**Next in the family.** Built since: the skeleton and the z-stack
reconstruction (`Reconstruct`, increment 97: the marching front's minimal
paths, the radius from the EDT — on its own mask, not on these labels),
Registration beyond Align's drift (`Align` 2.0.0, increment 98) and the
spine and bouton counts (`SpineBouton`, increment 99)
(`FIMAS_Morphology_Family_Design.md`).

## Changelog

- **1.0.0 (2026-10-16, increment 96)** — the operation, the engine, the
  dialog, the kit scene.
