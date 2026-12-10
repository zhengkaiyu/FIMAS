# Split

Partition one item into several, along **one or more dimensions at once**. Each
split dimension carries its own index groups, and the outputs are every
combination of one group per dimension — split x into 4 and T into 2 and you get
8 items, each a sub-block. Unlike **Crop**, nothing is discarded when the
groups cover every index (the default does): the data is partitioned, not
trimmed. An index in no group is in no output; one in two groups is in both.

Typical uses: separate interleaved channels into their own items; cut a long
time series into per-trial blocks; break a mosaic into tiles.

Index groups need not be contiguous, so "odd and even frames" is a valid split —
useful for splitting an interleaved two-colour acquisition. Omit `groups` for a
dimension and you get one output per index along it.

Photon lists stay photon lists: each output keeps the events whose coordinate is
in every split dimension's group, with the split columns re-indexed to their
dense position.

## At a glance

**What it is for.** Split partitions one item into several along one or more dimensions. Nothing is discarded when the groups cover every index, as the default does: the outputs together then hold all the data of the parent. It works on dense images, photon data and point tables, and each output stays the kind the parent was.

**When to use it — and when not.** Use it to separate interleaved channels, to cut a long time series into per-trial blocks, or to break a mosaic into tiles. To keep one region and drop the rest use Crop; to join pieces again use Append. A role the item does not have, an axis name that is not one of those listed below, an index out of range, or more than 4096 outputs is refused, each with its reason.

**Choosing the parameters.** `role` names the dimension to split: one of the short tokens `x`, `y`, `z`, `T`, `ch` (or `C`), `t`, `p`, `n`, or the full role name (`SPATIAL_FAST`, `SPATIAL_SLOW`, `SPATIAL_Z`, `TEMPORAL`, `CHANNEL`, `TCSPC`, `PARAMETER`, `GENERIC`). Case matters, and any other name is refused rather than read as the generic axis. `groups` lists the source indices of each output, for example `[[0],[1],[2,3]]`. Leave `groups` out for one output per index. To split several dimensions at once use `splits`, with one `role` and `groups` entry per dimension.

**What you get, and how to read it.** One new item per group, named with the dimension and the group number (`_C0`, `_C1`). With `splits` the outputs are every combination of one group per dimension: 4 groups in x and 2 in T give 8 items. On photon data the split columns are re-indexed to their dense position, so frame 0 of an output is the first frame of its group.

## Batch parameters

```json
{ "splits": [ { "role": "SPATIAL_FAST", "groups": [[0,1,2,3],[4,5,6,7]] },
              { "role": "TEMPORAL",     "groups": [[0,1],[2,3]] } ] }
```

The single-dimension form `{"role":"CHANNEL","groups":[[0],[1],[2,3]]}` is still
accepted.

<!-- examples:begin Split -->
## Worked examples on the template data kit: Split

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"role":"C"}
```

one item per channel. It returns: the number of items it gives = 2; the first value of output 2 = 1001.

**`d04_no_picture_axes.fimas`, item `channel_traces`** (image items that are not pictures: a decay curve, a time trace, a decay per frame, channel traces, a z profile, a y line - no x axis in any)

```json
{"role":"C"}
```

channel traces split: one trace a channel. It returns: the number of items it gives = 2; the first value of output 2 = 67 (within 0.0001).

<!-- examples:end Split -->










<!-- parameters:begin Split -->
## Parameter reference: Split 2.0.2

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `groups` | array of array | none |  | With role: the indices of each output, e.g. [[0],[1],[2,3]]; absent = one output per index |
| `role` | string | none |  | The dimension to split, in the single-dimension form: x, y, z, T, C, t or p (or the role's name, e.g. CHANNEL) |
| `splits` | array of object | none |  | One entry per split dimension; outputs = cross-product of groups |
<!-- parameters:end Split -->

<!-- speed:begin Split -->
## Speed and threads

**Runs on one core** — copying the pieces out; it moves memory rather than computing. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end Split -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on every axis it keeps: an image or photons are split by index. See *A calibration passes down* in the main manual.

## Design & implementation

*(v2.0.0 — first manual pass; the op predates it; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on every axis (`test_calibration_down`))*

- Irreversible and **multi-output**: one OperationNode records N output ids.
  That is why a Split output cannot be saved as a lean recipe — the lean save
  (`lean_ok`, `core/src/io/fimas_io.cpp`) takes single-output nodes only;
  `refresh_item` itself re-runs a multi-output node and replaces its outputs
  by position.
- Data types: **ND**, **SPC** (outputs stay sparse) and **point tables**
  (row-native; see below).

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: sub-block copy per group; cross-product over several `splits`
  entries (verified C×T = 6 children on the 6-axis fixture).
- SPC: children keep their photons as events, split columns re-indexed
  dense; no photon lost or duplicated (asserted in `test_35_resample`).
  **2.0.1 (increment 67):** a photon's frame counter is frame = t_frame·nZ + z;
  a split along `T` or `z` reads its own part and the children's counters are
  rebuilt on their own nZ. Until then the counter was read as T alone: on a
  table with a Z axis a split along `z` gave one child holding everything, and
  a split along `T` mixed frames and planes.
- Scatter: row-native — rows partition by grid cell along the split
  role, children carry provenance.

Channel accepts `C` as well as `ch` since v0.2.31 (the ops used to
disagree about the token). Since increment 67 Split and Append read the axis
name through one shared table: `p` (PARAMETER) and `n` (GENERIC) work, and an
unknown name is refused with the list of axes — it used to be read silently as
the generic axis.

**Batch:** `{"role":"z","groups":[[0],[1,2],[3]]}` or the multi-dim
`splits` form.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
