# Photons → Points

Turn a **photon list into a point table**: one row per photon, carrying its
physical position, decay time, arrival time and channel as columns.

Nothing is binned, summed or dropped — this is the point-native sibling of
densification. The original integer position references stay exactly
recoverable through each column's bin spec, so the conversion is **lossless**
and the child holds the same photons in the representation the point toolset
works on: feature-space plots, point-set operations, exact arbitrary-angle
rotation, clustering.

## At a glance

**What it is for.** SpcToScatter turns photon data into a point table: one row
per photon, with its position (`x`, `y`, `z` in µm), decay time (`t` in ns),
arrival time (`T`), `channel` and the raw `frame` counter as columns. Nothing
is binned, summed or dropped.

**When to use it — and when not.** Use it for what only point data offers:
feature-space plots, point-set operations, exact arbitrary-angle rotation,
clustering, or the measured positions of a non-raster scan. Lifetime analysis
does not need it. Images, point tables and empty photon data are refused. To go
back to an image, use `BinToGrid`.

**Choosing the parameters.** Leave `macro_tick_ns` at `0` to read the macro
clock from the file; give it, in ns, only when the file does not carry one. For
a spiral, random-access or free-hand scan, set `scan_map` to the `.fmap` file
that `ScanReconstruct` wrote (`save_map`) for the matching acquisition.

**What you get, and how to read it.** One point table named `<input>_points`.
Check the unit of `T` before comparing times across files: it is seconds when
the macro clock is known and raw `tick` when it is not. With a `scan_map`,
photons recorded while the scanner was parked or outside the map are dropped,
and the note states how many. A map that cannot be loaded, or that places no
photons, is refused.

## In detail

**You usually do not need it for FLIM.** The lifetime analysers already run
directly on the photon list, event-native, and that path is both faster and
memory-cheaper. Reach for Photons → Points when you want what only point data
offers: scatter-side tooling, or true measured positions from a
non-raster scan. Going back to a picture is
[Points → Grid](FIMAS_Manual_BinToGrid.md).

**Macro-time units.** The `T` column becomes real seconds only if the macro
clock is known — read from the file (Becker & Hickl `macro_clk_ns`, PicoQuant
`sync_rate_Hz`) or given explicitly. When neither is available the column keeps
**raw ticks** and says so in its unit, rather than inventing a time base you
would later compare across files.

**Measured positions (`scan_map`).** Point a run at a recorded `.fmap` ScanMap
— written by [Scan Reconstruct](FIMAS_Manual_ScanReconstruct.md)'s `save_map`
on the matching intensity acquisition — and each photon's position reference is
joined against the true galvo trace instead of the raster grid. The result is
irregular, continuous positions: precisely the case the point kind exists for
(random-access, spiral and free-hand scans). Photons acquired while the scanner
was parked, or outside the map, are dropped and the count is stated on the
output's note.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- **SPC**: the input kind — this op is the SPC → scatter bridge.
- **ND**: refused. An image has no photons to convert.
- **Scatter**: refused. It is already point data.

Round trip verified in `test_35_pointdata`: photons → points → grid reproduces
the event-native intensity image cell for cell (with the channel column
summed back out — see below).

⚠ **The channel column becomes a grid AXIS** when the points are binned back,
because it is a real dimension of the cloud. A two-channel photon list gives a
two-channel grid, not a merged image — sum or select the channel axis if you
wanted one picture.

**Batch:** `{"macro_tick_ns": 0, "scan_map": ""}` — both defaults are the
lossless raster case; the Help panel documents each key.

<!-- examples:begin SpcToScatter -->
## Worked examples on the template data kit: SpcToScatter

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s02_scene_spc.fimas`, item `scene_spc`** (the same grid as photons: T3 x Y5 x X7 x C2 x t6, 1-3 photons a cell)

```json
{}
```

one row per photon. It returns: the number of rows = 417.

<!-- examples:end SpcToScatter -->










<!-- parameters:begin SpcToScatter -->
## Parameter reference: SpcToScatter 1.0.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `macro_tick_ns` | number | `0.0` |  | Macro-time tick in ns; 0 = from file metadata (unknown keeps raw ticks) |
| `scan_map` | string | `""` |  | Path to a recorded measured ScanMap (.fmap): positions from the true galvo trace instead of the raster grid; parked photons dropped (counted on the note) |
<!-- parameters:end SpcToScatter -->

<!-- speed:begin SpcToScatter -->
## Speed and threads

**Runs on one core** — one pass over the photons. Settings ▸ Performance ▸ Threads does not change its speed.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: 10 million photons to points: 0.12 s on any number of threads. On a workstation with 16 cores (32 hardware threads): 0.13 s on any number of threads.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end SpcToScatter -->

## Design & implementation

*(v1.0.0 — §3.9 increment G7; §3.5 pass adds the batch help and this manual;
v1.0.1, increment 86 — on Windows, photons placed through a scan map past 2^31
samples are kept)*

- The DAG-recorded form of `spc_to_scatter()` (`core/spc/spc_to_scatter.h`),
  which is also what the viewer's conversion action calls, so interactive and
  batch runs cannot diverge.
- Column bin specs carry the original integer refs: `LosslessIndexRecovery` in
  `test_spc_to_scatter` asserts every position ref is exactly recoverable.
- The ScanMap join (G7) is the position SOURCE, not a transform: photons keep
  their identity, only their coordinates come from the measured trace.
- Tests: `test_spc_to_scatter` (columns/values, losslessness, unknown-tick
  behaviour, Z-stack frame decomposition, grid parity with the intensity image,
  flip parity between the event and scatter paths, the ScanMap source), plus
  `test_35_pointdata` for the user-level round trip and the kind refusals.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
