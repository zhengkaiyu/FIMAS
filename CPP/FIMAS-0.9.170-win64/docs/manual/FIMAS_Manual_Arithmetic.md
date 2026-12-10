# Arithmetic

Per-voxel arithmetic driven by a free-form expression. The port of MATLAB
`data_arithmatic`, generalised.

`d` is the current voxel; `d(n)` is the same voxel in channel *n*. Some patterns
worth knowing:

| Expression | What it does |
| --- | --- |
| `d/255` | plain rescale |
| `d(1)/d(0)` | channel ratio — **collapses** the channel axis |
| `0.299*d(0)+0.587*d(1)+0.114*d(2)` | RGB → grey |
| `d - d(0)` | subtract channel 0, **keeping** all channels |

There is also a preset for the common baseline case:
`{"preset":"baseline","role":"TEMPORAL","range":[0,9]}` subtracts each pixel's
mean over the first ten frames — a quick ΔF before you reach for the full
**dF_R** analyser.

The operator, operand and function vocabulary is in `core/include/fimas/ops/arithmetic.h`.

**Images and point tables only.** Photon data is refused: make an image first
with **Intensity** (**Bin** keeps photon data as photon data, so it does not
help here). Per-voxel arithmetic on a sparse event list has no meaning until the
voxels exist.

## At a glance

**What it is for.** Arithmetic evaluates an expression at every voxel of a dense image and gives a new item. On a point table the expression runs per row over the column names and adds one parameter column.

**When to use it — and when not.** Use it to rescale, to form a channel ratio or difference, or to subtract a baseline; for the full analysis of a fluorescence change use dF_R. Photon data is refused; make an image first, for example with Intensity. To combine two items, join them with Append and `role: CHANNEL`. They become channels 0 and 1, and the expression takes `d(0)` and `d(1)`, for example `(d(0)-d(1))*1.8`.

**Choosing the parameters.** `expr` is the expression: `d` is the current voxel and `d(k)` the same voxel in channel k. For a baseline set `preset: baseline`, `role` to the axis to average along, and `range` to the index window `[lo, hi]` of the baseline. On a point table `out_column` names the new column. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One new item, named with `_arith`, or `_baseline` for the preset; on a point table it is named with `_` and the new column's name (`_result` by default). An expression that uses only `d(k)` collapses the channel axis: the result has the shape of one channel. If bare `d` also appears, as in `d - d(0)`, all channels are kept. On a point table a name that is not a column is an error, not a zero.

## Batch parameters

```json
{ "expr": "d(1)/d(0)" }
```
or
```json
{ "preset": "baseline", "role": "TEMPORAL", "range": [0, 9] }
```

<!-- examples:begin Arithmetic -->
## Worked examples on the template data kit: Arithmetic

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"expr":"d*2+1"}
```

an expression per voxel. It returns: the first value = 3; the max = 33655.

<!-- examples:end Arithmetic -->










<!-- parameters:begin Arithmetic -->
## Parameter reference: Arithmetic 1.0.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `expr` | string | none |  | Per-voxel expression, e.g. d/255, d(1)/d(0), 0.299*d(0)+0.587*d(1)+0.114*d(2). Operands d, d(k); ops + - * / ^; funcs log/ln/log10/exp/sqrt/abs/sin/cos/tan/min/max/pow; consts pi,e. |
| `out_column` | string | `"result"` |  | Point data: name of the new parameter column the expression fills. |
| `out_unit` | string | `""` |  | Point data: unit of the new column. |
| `preset` | string | `""` | `baseline` | Set to 'baseline' for the reduction preset (uses role+range below). |
| `range` | array of integer | `[0,0]` |  | baseline preset: [lo,hi] index window (inclusive) used for the mean. |
| `role` | string | `"TEMPORAL"` | `TEMPORAL`, `SPATIAL_Z`, `CHANNEL`, `TCSPC`, `PARAMETER`, `GENERIC`, `SPATIAL_FAST`, `SPATIAL_SLOW` | baseline preset: axis whose [range] mean is subtracted. |
<!-- parameters:end Arithmetic -->

<!-- speed:begin Arithmetic -->
## Speed and threads

**Runs on one core** — the expression is evaluated voxel by voxel on one thread. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end Arithmetic -->

## Design & implementation

*(v1.0.0 — first manual pass; the op predates it; v1.0.1 — 149b: the `baseline` preset averages the window's measured samples — a missing frame (NaN) in the window made the whole output NaN; a window with none measured leaves its line missing)*

- Irreversible, single materialised output.
- Data types: **ND**, and **point tables** (the expression runs per row over
  the column names). Photon data is refused.
- The op is **single-source**: it does not take two items. To combine two
  image items, such as `(raw − offset) × gain` (flat-field correction), join
  them first with Append along `CHANNEL` and write the expression over `d(0)`
  and `d(1)`; for two photon items make images first with Intensity.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: per-voxel expression / baseline preset. `d(k)` collapses the
  CHANNEL axis (it is removed from the output) unless bare `d` appears
  too (`d - d(0)` keeps all channels).
- SPC: refused up front (`canApply` false) — per-photon arithmetic is
  undefined. Run Intensity first (Bin keeps photon data as photon data), or
  use the event-native analysers (dF/F, Detrend) which handle events properly.
- Scatter: the expression runs per ROW over COLUMN NAMES and appends a
  new parameter column (`out_column`, `out_unit`); rows never move.

Verified on the 6-axis fixture: expression, channel ratio/difference,
baseline over frames, scatter column expression (`test_35_pixelmath`).

**Batch:** `{"expr":"d(1)/d(0)"}` ·
`{"preset":"baseline","role":"TEMPORAL","range":[0,9]}`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
