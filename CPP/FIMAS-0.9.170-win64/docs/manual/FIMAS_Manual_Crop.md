# Crop

Keep only an index range along any combination of axes, `[lo, hi]` inclusive
(-1 = end). Spatial-only crops are instant; cropping the decay axis, frames,
channels or Z makes a copy. On photon lists, photons outside the box are
discarded and coordinates re-indexed to start at 0. The physical position of
the kept region is preserved in the axis origin. The dialog gives each axis a
**range slider** (slab style) — drag the band or either of its edges to set
the kept range, or type the bounds in the boxes at its ends (a double-click
on the track shrinks the range to one element). A crop along the fast
axis of a **scan line** (a kymograph carrying a scan pattern) records on the
item which samples of the original line it keeps (`scan_line.samples_per_line`,
`sample_lo`, `sample_hi`, 40b), so ScanReconstruct's pattern source refuses it
rather than stretch the whole path over what is left; the mirror source is
unaffected.

## At a glance

**What it is for.** Crop keeps an index window on any combination of axes and discards the rest. It works on dense images, photon data and point tables, and each stays the kind it was. The result is a new item.

**When to use it — and when not.** Use it to cut an item down to a field of view, a frame range, a channel or a run of decay bins. It cannot be undone. On a point table an axis whose column records no grid step is refused (the channel column excepted: its values are its indices); use ROI Restrict on physical coordinates there. With no range given there is nothing to crop, and the item is refused with that reason ("No crop range given: …"), whichever kind of data it is — a dense image included. When every range given is on an axis the item does not have (`z` on a single plane) there is nothing to do instead: no item is made, and in a batch the file goes on to the next step with a warning. A range that lies wholly outside an axis (`x: [40, 50]` on 24 columns) is refused because nothing would be left. A range on an absent axis beside a real one is ignored, on images and photon data alike. Ranges that already cover the item (`x: [0, 255]` on 256 columns; every row of a point table inside them) are nothing to crop: no item is made, and in a batch the file goes on to the next step with a warning (until 0.2.153 such a crop made a copy).

**Choosing the parameters.** Each of `x`, `y`, `z`, `T`, `ch` and `t` is an index range `[lo, hi]` with both ends kept; `-1` for `hi` means the last. Read the indices from the data, or set them on the axis slider in the dialog (drag the band or its edges, or type in the boxes at its ends — in µm or ns on a calibrated axis, with X, Y and Z following the dialog's µm | px switch). Leave an axis out to keep all of it.

**What you get, and how to read it.** A new item named with `_crop`. A crop of the image axes alone (x, y) holds **no copy of the data**: it is a view of the original's, and a session saves it as its recipe and makes it again as it opens *(0.9.122, Kai 2026-11-25)*; a crop along T, Z, the channels or the decay, and a crop of photons or of a point table, is a copy. It starts with none of the original's regions (phasor-space regions and barycentric vertices included, 0.9.124), and with none of its edit history (Undo on it undoes its own edits only; until 0.9.121 a view crop carried its original's). On images the axis origins move by `lo` steps, so physical coordinates stay correct. Photon coordinates are re-indexed to start at 0, so an index in the result counts from the corner of the crop. A photon Z stack is cropped on its planes (`z`) and its frames (`T`) separately, as an image is. Cropping `x` on a scan line records which samples of the original line remain, and ScanReconstruct's `pattern` source then refuses the item.

<!-- examples:begin Crop -->
## Worked examples on the template data kit: Crop

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"x":[1,4],"y":[0,2]}
```

keep columns 1-4 and rows 0-2 (bounds inclusive). It returns: the first value = 2; the number of finite values = 1728.

**`s02_scene_spc.fimas`, item `scene_spc`** (the same grid as photons: T3 x Y5 x X7 x C2 x t6, 1-3 photons a cell)

```json
{"x":[0,2]}
```

the photons of columns 0-2. It returns: the number of photons = 179 (within 200).

**`d04_no_picture_axes.fimas`, item `time_trace`** (image items that are not pictures: a decay curve, a time trace, a decay per frame, channel traces, a z profile, a y line - no x axis in any)

```json
{"T":[10,19]}
```

ten frames of a time trace. It returns: the number of finite values = 10; the first value = 63.2849 (within 0.0001).

<!-- examples:end Crop -->










<!-- parameters:begin Crop -->
## Parameter reference: Crop 1.2.4

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `T` | array of integer | none |  | Frames to keep, [lo, hi] inclusive; hi = -1 means the last. Absent = all |
| `ch` | array of integer | none |  | Channels to keep, [lo, hi] inclusive; hi = -1 means the last. Absent = all |
| `t` | array of integer | none |  | Decay (TCSPC) bins to keep, [lo, hi] inclusive; hi = -1 means the last. Absent = all |
| `x` | array of integer | none |  | X pixels to keep, [lo, hi] inclusive; hi = -1 means the last. Absent = all |
| `y` | array of integer | none |  | Y lines to keep, [lo, hi] inclusive; hi = -1 means the last. Absent = all |
| `z` | array of integer | none |  | Z slices to keep, [lo, hi] inclusive; hi = -1 means the last. Absent = all |
<!-- parameters:end Crop -->

<!-- speed:begin Crop -->
## Speed and threads

**Runs on one core** — a crop of the image axes is a view of the data, nothing copied until it is read; a crop along T, Z, the channels or the decay is copied in one pass, and so is cropping photons. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end Crop -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on every axis: its bounds are pixel, frame and bin numbers. See *A calibration passes down* in the main manual.

## Design & implementation

*(FIMAS 0.9.122 (162g), the operation unchanged: a crop of the image axes is a view whose node says so (`OperationNode::view`), saved as its recipe in every session and made a view again as it opens; derived again it stays a view (it was made concrete); its history starts empty — `ViewChildren.ASpatialCropIsAViewAndStaysOneWhenDerivedAgain`; FIMAS 0.9.124 (162g-c), the operation unchanged: a crop starts with none of the phasor-space ROIs, barycentric vertices or edited-in-place mark of its input (it took the mark of an input opened from a session as edited), and a crop of the live item is a copy — `ViewChildren.ANewItemStartsWithNoneOfItsSourcesSelectionsOrMarks`, `AStepOnTheLiveItemIsASnapshot`; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on every axis (`test_calibration_down`); v1.2.4, FIMAS 0.9.140 (162he-f; the review of 162he-c, L-1): an image's crop records its own axes' steps in its Metadata rows - it copied its input's, so a crop of an image whose record was not its axes' (binned along its decay or frames before 0.9.136) showed the stale value too; no pixel and no axis moves — `CalibrationDown.CropAndAlignRecordTheirAxesAndARecordWhoseAxisHasNoStepIsLeft`, and the kit law from a stale source)*

- **Bug:** the `t` range was applied to a PARAMETER inner axis by the data
  copy but not by `make_cropped_dims` → output dim kept full size with
  trailing zero bins. The inner range now addresses TCSPC/PARAMETER/GENERIC
  uniformly in both places.
- `param_names` and non-uniform `axis_values` are sliced along with a cropped
  dimension.
- Removed a misleading no-op datainfo assignment in the eager path (step is
  unchanged by a crop; the moved origin lives in the output DimSet, and the
  lazy path now carries it too — §4.1).

#### Crop v1.1.0 — fine-pass (2026-06-06)

- **Stays Irreversible by design**: a crop discards everything outside the box,
  so it cannot be inverted (no undo via `inverse_of`). It remains a new-item op
  with the OperationGraph node + `refresh_item` support, unlike the four
  reversible geometric ops. Documented on `kind()`.
- Added `describe_params()` for the batch contract — "crop: x[1,4] t[0,3]"
  (only the cropped axes; "(none)" when nothing is set).
- paramSchema switched to a named raw-string delimiter `R"JSON(...)JSON"`
  (defensive — the schema text must never collide with `)"`).
- Correctness (PARAMETER inner axis, axis_values/param_names slicing, lazy
  spatial path + moved origin) was already done in the earlier pass above.
- Deferred to the unified-transform GUI: a drag-rectangle crop preview on the
  projection subplots.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: slices every requested axis `[lo, hi]` (inclusive, −1 = end);
  spatial origins shift so physical coordinates stay correct.
- SPC: filters the photon columns and re-indexes them to start at 0 —
  the child is still an event table.
- Scatter: row-native — keeps rows inside the physical windows the index
  bounds define through each column's grid; child carries row provenance
  (G2) back to its source.

All six axes verified on the 6-axis fixture (`test_35_geometry`):
`{"x":[1,4],"y":[0,2],"z":[1,-1],"T":[1,2],"ch":[1,1],"t":[2,4]}`.

**Batch:** omit an axis to keep it whole; `{}` (no range at all, or only a mistyped key such as `"X"`) is refused and stops the file's lane — it no longer copies the item. Ranges that are real but narrow nothing on THIS file (they already cover it, or are on axes it lacks) are "nothing to do": the file is passed on to the next step with a warning (1.2.2, increment 69), so "keep frames 0–99" runs over movies of any length.

A range is **given** when it is a `[lo, hi]` pair: `"x": []` — what the Batch window wrote for a box left empty, and a macro saved from it then still carries — is the same as leaving `x` out (1.2.3, increment 71; it was read as a range, so a step with every box empty counted as "already covers the item" and one macro gave different lanes from the window and from the command line). An axis of **one element** is not there to crop, whatever else the step asks: `{"x":[400,500]}` on a single-pixel recording is "nothing to do", and `{"x":[400,500],"t":[0,3]}` crops its decay (1.2.3; the second used to stop the lane with "outside the x axis (0..0)").

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
