# Bin

Downsample by whole-number factors along **any combination of axes** — x, y, z,
frames (T), channels (C) and the decay axis (t) — trading resolution for
signal-to-noise. Binning 2×2 in x/y gives each output pixel four times the
photons, so a decay that was too sparse to fit often becomes fittable. Modes:
**sum** (default; the honest choice for photon counts), **mean**, **max**,
**min**, **median**. Every mode leaves a **missing sample** (NaN — an aligned
movie's uncovered band, a frame written missing) out, as MATLAB's `nansum`,
`nanmean`, `nanmax`, `nanmin`, `nanmedian` do; a block with nothing measured is
missing (NaN), never 0. The `nan*` names are the same modes, kept for older
steps.

**A partly measured block** (`partial`, *0.9.57*). A `sum` over a block some of
whose samples are missing is, by default, the sum of the measured samples
(`measured` — faithful counts). On a movie whose missing band moves with the
alignment, an edge block's coverage changes from frame to frame and that sum
steps with it; `partial: scaled` reads the measured samples' mean × the
block's count instead, keeping the block's level (noisier where few samples
were measured), and `mode: mean` keeps the level too. On MUnit_1 aligned at
frame 0 and binned 4 × 4, 2 % of the blocks are partly measured: the measured
sum reads them at 0.69 of their level (5.7 % of them more than 5 SDs low),
scaled at 1.00. The note counts the partly measured and the empty blocks.

The axis calibration follows: the step multiplies by the bin factor and the
origin is unchanged, so physical positions still read correctly afterwards.

**Photon lists stay photon lists.** An SPC item is binned by dividing each
event's column index (`pixel/bin_x`, `line/bin_y`, `channel/bin_ch`,
`micro_time/bin_t`; the frame counter's frame and plane by `bin_T` and `bin_z`)
— one O(N) pass over the events, never an expand-then-bin.
That is both far cheaper on FLIM-scale data and the project's hard rule. SPC
binning is always **sum**; the other modes are ND-only, because a photon count
has no meaningful maximum over a block.

Use **AdaptiveBin** instead when the counts per pixel vary a lot across the
image — a fixed factor either wastes resolution where the signal is bright or
still starves the dim regions.

## At a glance

**What it is for.** Bin combines whole-number blocks of neighbouring elements along any combination of axes, giving a smaller item with more signal in each element. It works on dense images, photon data and point tables, and photon data stays photon data.

**When to use it — and when not.** Use it when single pixels, frames or decay bins hold too few counts to analyse. Use AdaptiveBin when the counts per pixel vary a lot across the image. A point table is binned through its recorded default grid and gives an image.

**Choosing the parameters.** `bin_x`, `bin_y`, `bin_z`, `bin_T`, `bin_ch` and `bin_t` are the source elements per output element on each axis; 1 leaves an axis alone. Choose the smallest factors that give enough counts: 2 × 2 in x and y gives each pixel four times the photons. `mode` is `sum` for photon counts; the other modes apply to images. `sliding: true` smooths instead of reducing.

**What you get, and how to read it.** A new item named with `_bin` and the factors (`_smooth` under `sliding`). With every factor 1 (or `{}`), or with factors only on axes the item does not have, there is nothing to bin: Bin says so and makes no item (until 0.2.153 it returned an unchanged copy); in a batch the file goes on to the next step with a warning. A point table is the exception: binned at 1 it becomes its image on the recorded grid. The axis step multiplies by the factor. A trailing partial bin is dropped on every kind: an axis of 7 binned by 2 gives 3 elements. On photon data `mode` is ignored and the count is always the sum. After a `sliding` bin of photon data each pixel holds the sum over the window, not a mean; the note records the window volume to divide by. The item's pixel sizes, frame time and decay bin width are the binned ones, on its axes and in its Metadata rows. *(Until 0.9.136 an IMAGE binned along its decay or along frames showed the unbinned bin width and frame time in its Metadata rows, though its axes were right; Phasor, NTC and NC-PCA read that row, so their results on such an image used a time base too fine by the bin factor — a lifetime came out too short by it. They read the axis now, also on an item binned earlier; **a Phasor, NTC or NC-PCA result made before 0.9.136 from an image binned along its decay should be made again**, and so should a PSDiffusion or PSDiffusion2D result made before 0.9.137 from a movie binned along frames (they read the frame time the same way). Since 0.9.137 opening a session sets such rows right, marks those results out of date and tells you. Photon items, ExpFit, Gated Intensity and RT were not affected.)*

## Batch parameters

```json
{ "bin_x": 2, "bin_y": 2, "bin_z": 1, "bin_T": 1, "bin_ch": 1, "bin_t": 1,
  "mode": "sum" }
```

<!-- examples:begin Bin -->
## Worked examples on the template data kit: Bin

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"bin_x":2,"mode":"sum"}
```

sum pairs of columns: the first cell is 1 + 2. It returns: the first value = 3.

**`s02_scene_spc.fimas`, item `scene_spc`** (the same grid as photons: T3 x Y5 x X7 x C2 x t6, 1-3 photons a cell)

```json
{"bin_T":3}
```

the three frames binned into one: the photons stay photons, none lost. It returns: the number of photons = 417.

<!-- examples:end Bin -->










<!-- parameters:begin Bin -->
## Parameter reference: Bin 1.1.2

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_T` | integer | `1` |  | Temporal (frame) bin factor |
| `bin_ch` | integer | `1` |  | Channel bin factor |
| `bin_t` | integer | `1` |  | TCSPC bin factor |
| `bin_x` | integer | `1` |  | Spatial X bin factor |
| `bin_y` | integer | `1` |  | Spatial Y bin factor |
| `bin_z` | integer | `1` |  | Z-stack bin factor |
| `mode` | string | `"sum"` | `sum`, `mean`, `max`, `min`, `median`, `nansum`, `nanmean`, `nanmax`, `nanmin`, `nanmedian` | Aggregation. Every mode leaves a missing sample (NaN) out; a block with nothing measured is missing. The nan* names are the same modes (kept for older steps). SPC is always photon-count sum. |
| `partial` | string | `"measured"` | `measured`, `scaled` | mode sum over a block with missing samples: measured = the sum of the measured samples (faithful counts, as MATLAB's nansum); scaled = their mean x the block's count (a block's level kept where its coverage changes, e.g. under a moving edge band). Other modes are not affected |
| `sliding` | boolean | `false` |  | Non-reducing smoothing: output keeps the input size; each element aggregates its centred bin window (clamped at the edges). For SPC the result stays a photon list: each photon is replicated into the output pixels its window covers, so the per-pixel count is the neighbourhood SUM (integers preserved; the item note records the window volume so mean = value / window). |
<!-- parameters:end Bin -->

<!-- speed:begin Bin -->
## Speed and threads

**Uses every compute thread** — the output rows of an image, and the photons of a photon list, are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: Bin 2 × 2 (sum) of a 512 × 512 × 400 movie (U16), made real: 1.06 s on one thread, 0.43 s on 14 (2.5×); 2 × 2 on 20 million photons, kept as photons: 0.67 s, 0.40 s (1.65×) — moving memory more than computing, so it gains less than the per-pixel analysers. On a workstation with 16 cores (32 hardware threads): 1.0 s on one thread, 0.30 s on 32 (3.1×); the photons: 0.73 s, 0.41 s (1.8×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Bin -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on every axis: its factors are counts, and its step stays the input's times the factor. See *A calibration passes down* in the main manual.

## Design & implementation

*(v1.0.0 — first manual pass; the op predates it; v1.1.0 — 149b, Kai's ruling of 2026-11-02: every mode NaN-aware, `partial`, the note; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on every axis (`test_calibration_down`); **v1.1.1 — 162he-c (0.9.136; the review of 162he-b, H-1): an image's recorded calibration is its output axes'** — binned along the decay or along frames it kept the input's bin width and frame time in its record (the axes were right), so Phasor, NTC and NC-PCA, which read the record, ran on a time base too fine by the factor: a 2.09 ns lifetime read 0.52 ns at a factor of 4; a factor asked on an axis one long multiplied a pixel size no axis had. `DataInfo::take_calibration_of_axes`; `test_kit_sweep` `Contract.WhatAnOperationMakesRecordsTheCalibrationOfItsAxes` holds it for every operation, `test_calibration_down` the Phasor against the photons' bin. The data, the axes and photon items do not move; v1.1.2, FIMAS 0.9.140 (162he-f; Kai, 2026-12-03: "dZ is 1 for data with no Z"): a binned item with no z axis records dZ 1 - the photon path doubled a recorded dZ with `bin_z` on photons that have no z (the review of 162he-c, L-3) - and a record whose axis has no step is left (L-2: a decay width recorded beside a decay axis of step 0 was zeroed); no pixel and no axis moves — `CalibrationDown.DZIsOneForDataWithNoZ`, `…ARecordWhoseAxisHasNoStepIsLeft`)*

- **Missing samples (1.1.0).** `aggregate` reads a block through
  `math/nan_reduce.h` (the shared set: `nanr::Acc`, `median_in_place`): a
  sample that is not finite is left out; a block with none measured is NaN; a
  `sum` over a partly measured block is the measured sum (`partial: measured`)
  or the measured mean × the block's count (`scaled`). Before 1.1.0 the plain
  modes propagated a NaN (one missing pixel lost the block: MUnit_1's 4 × 4 bin
  was 2.03 % missing for 0.68 % of missing samples, 0.014 % with 1.1.0) and the
  plain `max` / `min` / `median` ran `max_element` / `nth_element` on it (the
  result depended on where the NaN sat). The integer-sum path is unchanged (an
  integer type holds no missing sample). Data with no missing sample give the
  same result, to the bit. The note: "N block(s) partly measured …; M block(s)
  with nothing measured: missing (NaN)" (`sliding`: windows).

- The reducing ND path iterates the OUTPUT grid and accumulates each source
  block, so each source element is read once: time is linear in the input,
  memory in the output; `sliding` reads each element once per window that
  covers it (O(n × window volume)).
- SPC path re-indexes the event columns into a new photon table (the output
  stays SPC) — O(N photons) in time and memory.
  **1.0.1 (increment 67):** the photon frame counter is frame = t_frame·nZ + z;
  `bin_T` and `bin_z` each bin their own part and the counter is rebuilt on
  the binned grid (reducing and `sliding` alike). Until then the counter was
  divided as the frame alone: a photon table with a Z axis lost every photon
  past its first frame-count counters (408 of 468 on the kit's `spc_with_z`),
  and `bin_z` did nothing. Found by the cross-kind law.
- Data types: **ND**, **SPC** (event-native) and **point tables**. A point
  table is binned through its recorded default grid and gives an image (see
  "The three data kinds" below); `BinToGrid` is the operation for choosing the
  grid yourself.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: block aggregation, modes sum/mean/max/min/median (each NaN-aware since
  1.1.0; the `nan*` names aliases); trailing partial bins dropped; steps scale
  by the factor.
- SPC: event-native column remap — the child is STILL a photon list; the
  partial-bin photons are dropped so the kinds agree exactly:
  `densify(bin(events)) == bin(densify(events))`, verified on real .spc
  and .ptu data with odd factors.
- Scatter: bin-first (new in v0.2.31) — the recorded default grid goes
  through the ND engine and the child notes the grid spec ("never
  silent", the AdaptiveBin precedent). The row-native alternative
  ("coarsen the grid spec, keep rows") was considered and set aside —
  it is BinToGrid's territory; revisit if a use case appears.
- `sliding` smoothing: ND box smooth; SPC photon replication with the
  window volume recorded in the note (mean = value / window).

**Batch:** `{"bin_x":2,"bin_y":2,"bin_t":4,"mode":"sum"}` — the Help
panel documents every key.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
