# Coordinate System (polar ↔ cartesian)

Rewrite a point cloud's **spatial columns** from one coordinate system into the
other, so a spiral or polar scan can be overlaid on, cropped like, and compared
with an ordinary cartesian image.

One row stays one row. Every non-spatial column — depth, decay time, macro
time, channel, fitted parameters — rides along untouched; only the two spatial
columns are rewritten, and their names and units change with them
(`theta [rad]` / `r [µm]` ↔ `x` / `y [µm]`).

## At a glance

**What it is for.** CoordConvert rewrites the two spatial columns of a point
table from cartesian (`x`, `y` in µm) to polar (`theta` in rad, `r` in µm), or
back. One row stays one row, and every other column is carried unchanged.

**When to use it — and when not.** Use it to bring a spiral or polar scan held
as points into the cartesian frame, so that it can be overlaid on and compared
with an image. Only point tables are accepted. For an image the equivalent is
`ScanReconstruct`; photon data goes through `SpcToScatter` first. A table
already in the target system is refused, as are cylindrical and spherical tables
and an empty table.

**Choosing the parameters.** `to` is required: `polar` or `cartesian`. `cx` and
`cy` are the pole in µm, always given in the cartesian frame, so the same pair
converts there and back. Take them from the data: the point the radius is
measured from (the field centre in the second worked example below).

**What you get, and how to read it.** A new point table named `<input>_polar` or
`<input>_cart`, with the same number of rows. The note records the conversion
and, when it is not 0, 0, the pole. Bin specs on the rewritten columns are cleared, so the display
derives new axes. Converting back is a second run with the same `cx` and `cy`,
not an undo.

## In detail

**Why it exists.** FIMAS records what coordinate system a point cloud is in.
Before this operator that declaration could only *refuse* things — a geometric
operator would decline a polar cloud because a mirror or a 90° turn means
nothing in (θ, r). Now the declaration is actionable: convert, then use the
whole toolset.

**The pole** is given in the **cartesian** frame, and the same `cx`/`cy` work in
both directions — convert out and back with identical parameters and you land
on the original coordinates.

**Not reversible in place.** The map is non-linear, so this produces a new child
item rather than a lazy transform (those are linear by construction). Converting
back is the exact mathematical inverse, but it is a second run of the operator —
which is also why the round trip is worth checking on your own data if you plan
to chain several conversions.

**Bin specs are cleared** on the rewritten columns. A converted cloud is
continuous — evenly spaced angles do not give evenly spaced x — so the display
re-derives its axes rather than pretending the old grid still applies.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- **Scatter**: the input kind. Cartesian ↔ polar both directions.
- **ND**: refused. An image is already on a grid; the equivalent operation
  there is a resampling reconstruction
  ([Scan Reconstruct](FIMAS_Manual_ScanReconstruct.md)).
- **SPC**: refused. Convert to points first
  ([Photons → Points](FIMAS_Manual_SpcToScatter.md)) — which is also how a
  spiral photon scan reaches a cartesian image.

Cylindrical and spherical are **refused by name**: the columns exist in the
model but no converter is written. The refusal is explicit (no output, a
message) rather than a silent pass-through.

**Batch:** `{"to": "polar", "cx": 128.0, "cy": 128.0}` — `to` is required.

<!-- examples:begin CoordConvert -->
## Worked examples on the template data kit: CoordConvert

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s03_scene_scatter.fimas`, item `scene_scatter`** (the same scene as points: x y z t T channel + a parameter column, 24 rows)

```json
{"to":"polar"}
```

x, y to angle and radius about the origin: every row kept. It returns: the number of rows = 24.

**`f18_localisations.fimas`, item `localisations`** (a localisation table: six clusters of 300 points (sigma 25 nm) on a 3 um ring in a 10 um field, 600 background points)

```json
{"to":"polar","cx":5,"cy":5}
```

polar about the field centre: the clusters sit at a radius of 3 um. It returns: the number of rows = 2400.

<!-- examples:end CoordConvert -->










<!-- parameters:begin CoordConvert -->
## Parameter reference: CoordConvert 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `cx` | number | `0.0` |  | Pole x (um, cartesian frame) |
| `cy` | number | `0.0` |  | Pole y (um, cartesian frame) |
| `to` | string | none | `polar`, `cartesian` | Target coordinate system |
<!-- parameters:end CoordConvert -->

<!-- speed:begin CoordConvert -->
## Speed and threads

**Runs on one core** — one pass over the rows of the point table. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end CoordConvert -->

## Design & implementation

*(v1.0.0 — §3.9 increment 9, the §3.5 coordinate-system exemplar; §3.5 pass
adds the batch help and this manual)*

- Conventions from `scatter_column.h`: polar puts θ on `SPATIAL_FAST` (rad) and
  r on `SPATIAL_SLOW` (µm), matching the polar ScanGrid precedent where one
  display row is one ring.
- `op_Spiral2Polar` (MATLAB) is the prior art for what must be preserved:
  non-spatial columns ride along, one row stays one row.
- The op is the counterpart of `require_cartesian()` in the geometric
  operators: that gate states the refusal, this operator resolves it.
- Tests: `test_coord_system` (round trip + declaration, geometric ops refusing
  polar while windowing still works, binned-view labelling, declaration
  surviving a session) and `test_35_pointdata` (all non-spatial columns carried
  through a full 6-column-core table, the r = hypot geometry about a
  user-chosen pole, the inverse to float precision, and the unsupported-system
  refusals).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
