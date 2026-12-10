# Bin to grid

Turn **point data into an image**. A scatter item (localisations from a Bruker
export, a phasor cloud, any parameter cloud) is a table of rows, not a picture;
Bin to grid histograms those rows into a dense grid you can then treat like any
other image — analyse it, export it, use it as an operator input.

The item's own display already shows a binned view, but that view is a
**cached convenience**: it re-bins whenever you change a bin size and it is
never saved. Bin to grid is the explicit version — it creates a **new child
item** with the exact grid you asked for, recorded in the data tree with its
parameters, so it survives the session and replays in a batch run.

## At a glance

**What it is for.** Bin to grid turns a point table into a dense image: each
cell holds the number of points in it, or the mean, minimum or maximum of a
column over them.

**When to use it — and when not.** Use it when a grid that persists is wanted:
for export, for an analyser that needs an image, or to compare two point clouds
at one resolution. Only point tables are accepted; photon data goes through
`SpcToScatter` first. An empty table and an unknown `mean_column` are refused.

**Choosing the parameters.** `mode` decides the cell value: `count` for a
localisation histogram; `mean`, `min` or `max` of `mean_column` for a quantity
carried on the points. `step_x` and `step_y` set the resolution in µm; `0` keeps
the column's own bin spec. For a sparse table that came from an image, give
`size_x` and `size_y` as that image's size in bins; otherwise the grid stops at
the farthest point. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One image named `<input>_grid`. The x, y,
z and channel columns become axes (and `T` with `include_temporal`; no other
column does — not the decay time `t`): a two-channel table gives a two-channel
grid, not a merged picture. Empty cells read 0 in `count`
and NaN in `mean`, `min` and `max`. A grid larger than `max_cells` is refused,
and the reason says how many cells it would be and to make the bin steps coarser
or keep fewer axes.

## In detail

**Value** (`mode`: `count`, `weight`, `mean`, `min`, `max`) — what goes in
each cell:

- **Count** — how many points fall in the cell (the plain localisation
  histogram). Integer output.
- **Weight sum** — adds up each point's `weight` column (the column of that
  name) instead of counting it, so brighter localisations contribute more.
  A table with no `weight` column counts 1 per point. `mean_column` is not
  used here: it belongs to mean / min / max only.
- **Mean of** — the average of any column over the points in the cell (mean
  fitted width, mean χ², …). Empty cells read as *not a number* rather than
  zero, so they stay distinguishable from a genuine zero.
- **Min of / Max of** — the smallest / largest value of a column in the cell:
  the time of a pixel's *first* peak from a peak table's `T`, its brightest
  event, and so on. Empty cells are *not a number*.

A point whose column value is *not a number* is "not measured" for that point
and is skipped by mean / min / max (a peak table's first peak per pixel has
no `interval`); a cell whose points are all unmeasured is *not a number*.

**Grid** — each axis takes its step from the column's own bin spec (for a
Bruker import, the x/y/z resolutions you chose at import), and you can override
any of them per axis. Origins follow the data: a column with negative
coordinates gets a grid that starts below zero, and an origin you set above the
data is extended downwards in whole steps so no point is ever silently dropped
off the edge.

**Size** — by default the grid spans the rows' extent. For a *sparse* table —
the peaks of three pixels, the events of one cell — that grid stops at
the farthest peak, not at the edge of the image they came from. Give `size_x` / `size_y` /
`size_z` (the source image's size in bins, from the column's own bin origin;
ignored on a column with no bin spec) and
the grid is the source's; the finder dialogs' "also make maps" ticks do this.
Rows outside are dropped; a step override wins over a size. On a source grid
a coordinate belongs to its **nearest** pixel — a pixel's coordinate is
origin + i·step and the pixel owns half a step either side, the rule the
finders use to put a sub-pixel centroid back on a pixel — so two events of
one release site at 0.98 and 1.02 µm on a 0.1 µm grid count 2 in pixel 10,
not 1 in pixel 9 and 1 in pixel 10. Without a size (a histogram of continuous data) the bins
are [origin + b·step, origin + (b+1)·step), as before.

**Time** is off by default. An absolute-time axis binned automatically would
add hundreds of slices and multiply the grid size, so you opt in — and when you
do, set a sensible time step.

**Cell cap** — a guard against accidentally asking for a grid too large to
allocate (say, nanometre steps across a whole field in 3-D). The default is 64
million cells. If your request exceeds it you get no grid and a reason, shown
in the dialog and in a batch, that gives the cell count and tells you to make
the bin steps coarser or keep fewer axes; raise the cap deliberately if you
really want more.

<!-- examples:begin BinToGrid -->
## Worked examples on the template data kit: BinToGrid

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s03_scene_scatter.fimas`, item `scene_scatter`** (the same scene as points: x y z t T channel + a parameter column, 24 rows)

```json
{}
```

count the points per cell of their own grid: 24 in all. It returns: the sum = 24.

**`f18_localisations.fimas`, item `localisations`** (a localisation table: six clusters of 300 points (sigma 25 nm) on a 3 um ring in a 10 um field, 600 background points)

```json
{"step_x":0.05,"step_y":0.05}
```

the point table rendered at 50 nm: every localisation counted once. It returns: the sum = 2400.

<!-- examples:end BinToGrid -->










<!-- parameters:begin BinToGrid -->
## Parameter reference: BinToGrid 1.1.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `include_temporal` | boolean | `false` |  | Also bin the T column into a grid axis |
| `max_cells` | integer | `67108864` |  | Safety cap on total grid cells |
| `mean_column` | string | `""` |  | Column NAME reduced per cell (modes "mean", "min", "max") |
| `mode` | string | `"count"` | `count`, `weight`, `mean`, `min`, `max` | Cell value: point count, weight-column sum, or the mean / minimum / maximum of a column |
| `size_x` | integer | `0` |  | X grid size in bins from the column's origin; 0 = the rows' extent. The SOURCE image's size, so a sparse table (a few pixels' peaks) bins back onto the whole image; on that grid a coordinate belongs to its NEAREST pixel (a sub-pixel centroid at 0.98 um on a 0.1 um grid is pixel 10's) |
| `size_y` | integer | `0` |  | Y grid size in bins; 0 = the rows' extent |
| `size_z` | integer | `0` |  | Z grid size in bins; 0 = the rows' extent |
| `step_T` | number | `0.0` |  | T bin step override (seconds); 0 = column spec/auto |
| `step_x` | number | `0.0` |  | X bin step override (column units); 0 = column spec/auto |
| `step_y` | number | `0.0` |  | Y bin step override; 0 = column spec/auto |
| `step_z` | number | `0.0` |  | Z bin step override; 0 = column spec/auto |
<!-- parameters:end BinToGrid -->

<!-- speed:begin BinToGrid -->
## Speed and threads

**Runs on one core** — one pass over the rows of the point table. Settings ▸ Performance ▸ Threads does not change its speed.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: 5 million points to a grid of counts: 0.04 s on any number of threads — reading the table once. On a workstation with 16 cores (32 hardware threads): 0.04 s on any number of threads.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end BinToGrid -->

## Design & implementation

*(v1.0.0 — engine + op, Stage 2 Block C3; v1.1.0 — default-view projection over
the cell cap; op 1.1.0, §3.6 increment 47 — `min` / `max` modes, non-finite
values skipped as "not measured", per-axis `size_*` overrides for sparse
tables; op 1.1.1, increment 48 — on a source grid a coordinate bins to its
nearest pixel)*

- One shared engine, `core/scatter/bin_to_grid.{h,cpp}`, serves all three
  consumers so a scatter item can never be binned two different ways:
  `ScatterTable::binned()` (the cached display view), this operator, and the
  Bruker loader's default view.
- **Axis derivation** (`derive_grid_axis` / `grid_axis_descriptor`) is exported
  and shared with `ScatterTable::bin_dims()`. Explicit bin specs win; `step 0`
  auto-derives 256 bins across the range; CHANNEL columns get unit integer
  bins. The signed rule holds throughout — origins may be negative, and an
  explicit origin above the data is extended *down* in whole steps.
- **Two typed passes** (code-quality policy: this runs per file, ×1000): one
  `visit_typed` dispatch per axis converts that column to bin indices
  (out-of-range → −1), then one accumulation pass strides into the output
  buffer. Count → `U32`, WeightSum/MeanOf/MinOf/MaxOf → `F32`, allocated zeroed
  (NaN-filled for min / max).
- **`default_view_options(sc)`** is the single definition of what the *default
  display view* is: weight-summed when a `weight` column exists else counts,
  TEMPORAL only when its column carries an explicit bin spec, and
  `project_over_cap`. Both `ScatterTable::binned()` (the array) and
  `ScatterTable::bin_dims()` (the DimSet the item reports) resolve their axes
  through it, so `dims()` always describes the array the viewer draws. They
  previously disagreed — an unspecced TEMPORAL column, and later a
  cap-projected Z axis, appeared in one and not the other.
- **`project_over_cap`** (v1.1.0, default **false**) changes what happens over
  the cell cap: instead of no grid at all, TEMPORAL and then SPATIAL_Z are
  dropped and the cap re-checked (x/y/channel are never dropped). Dropping an
  axis from a count/sum histogram *is* the sum along it, so this is an honest
  projection, and the axis and bin count that went are logged. The default
  display view sets it — a real Bruker localisation set is ~900 × 900 × 75 × 2
  at its native resolution, over the 64M cap, and the useful default render is
  the z-projected super-resolution image per probe, not a blank panel. The
  operator leaves it **false**: an explicit request gets the grid asked for, or
  an honest empty result.
- `canApply` = `has_scatter()`; the child is built through
  `finish_op` as a normal ND item, so everything downstream treats it as an
  ordinary image.
- Tests: `test_bin_to_grid` — hand-computed cell values for all five
  modes (dtypes for count and weight), the signed-rule cases, the `include_temporal` gate, the cell
  cap, `DefaultViewProjectsOverCellCap` (strict empty vs projected display, and
  `bin_dims()` agreeing with the projected array), the op's DAG child, and the
  Bruker loader's binned parity. `test_scatter_table`'s
  `BinDimsMatchesBinnedArray` guards the dims/array agreement directly.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- **Scatter**: the input kind.
- **ND** / **SPC**: refused — an image is already a grid, and a photon list
  goes through [Photons → Points](FIMAS_Manual_SpcToScatter.md) first (or, for
  a plain image, [Bin](FIMAS_Manual_Bin.md) / Intensity, which are cheaper).

⚠ **CHANNEL becomes a grid axis.** The x, y, z and channel columns each get
their own axis (and `T` with `include_temporal`), channel included — a
two-channel cloud gives a two-channel grid, not a merged picture. `test_35_pointdata` asserts the
photons → points → grid round trip against the event-native intensity image
with the channel axis summed back out, and that empty `mean` cells read NaN
while the occupied one holds the point's value.


---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
