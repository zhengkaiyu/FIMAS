# Intensity

Collapse the decay axis: sum all TCSPC bins per pixel to give a plain intensity
image. The quickest way to see what a FLIM dataset actually looks like, and the
usual first step before drawing ROIs.

On photon lists this is **event-native** — a single pass over the events
incrementing a per-pixel counter. It never builds the decay grid it is about to
sum away, which is what makes it instant on datasets that would not fit in
memory densified.

The output keeps every dimension except TCSPC, so a multi-channel z-stack time
series stays exactly that, minus the decay axis — for photon data too: a
photon's frame counter holds its frame and its plane (frame = t_frame·nZ + z),
and each photon is counted in its own.

## At a glance

**What it is for.** Intensity sums every decay over its time bins to give the
intensity image of lifetime data. It takes dense images that have a decay
(TCSPC) axis, and photon data, where the photons are counted per pixel in one
pass without building the decay.

**When to use it — and when not.** Use it to see what a FLIM data set looks
like, as the usual first step before drawing ROIs, and whenever an image
operator or analyser (ROI traces, dF/F0, Align, Linear Fit along T) is to run
on lifetime data: they take an image item, and this is the step that makes one.
To sum only part of the decay, or to see a time window's photons as a map, use
`GatedInt` (its result carries a parameter axis — a map, not a plain image). A
dense image without a decay axis is refused, as is a point table.

It is **not `Bin` over t**. Bin with the whole decay length as its factor leaves
a decay axis of one bin — still a FLIM item to every analyser and to the
viewer, and on photons still a photon list, never an image. A factor above
the decay length is held to it, so `bin_t` 4096 gives that one bin on 256-,
1024- and 4096-bin decays alike; a smaller factor that does not divide the
length drops the trailing partial bin silently. Intensity removes the axis and
takes no parameter. To sum frames or channels, use `Bin`.

It is an operator — a reduction, not an analysis — and since 0.2.180
(increment 93) it is on the Operator menu under *Resample / combine* as
*FLIM → Intensity image*. From 0.2.151 to 0.2.179 it sat on the Analyser menu
under *FLIM / TCSPC* (increment 67 put every registered operation into a menu,
and chose the FLIM group); before that it could be run only from a batch.

**Choosing the parameters.** There are none. In a batch the step is written
`{}`.

**What you get, and how to read it.** One image named `<input>_intensity`, with
the decay axis removed. For a dense input every other axis (Z, frame, channel)
is kept, and each value is the sum of that pixel's decay. For photon data each
value is the number of photons in that pixel, plane, frame and channel. The values are
totals over the whole decay, so a uniform background is included: in the fifth
worked example below, 128 bins of background at 0.5 add 64 to the 4000 signal
counts per pixel. The result carries no note and no headline numbers.

The item need not be a picture. A decay per frame with no x or y axis (a trace
cut by a ROI, say) gives one sum per frame. A lone decay curve - a column of
numbers read from a text file comes in as one - gives **one value**, the
total, shown as *Value* in the Output panel when panel A shows it and said in
the log whenever it is activated, in either panel *(0.9.121)*; until 0.2.155
these two gave zeros and an item with nothing in it.

## Batch parameters

```json
{}
```

No parameters.

<!-- examples:begin Intensity -->
## Worked examples on the template data kit: Intensity

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{}
```

sum the decay axis: 6 + 3000 (0+1+...+5) at the origin. It returns: the first value = 45006.

**`s02_scene_spc.fimas`, item `scene_spc`** (the same grid as photons: T3 x Y5 x X7 x C2 x t6, 1-3 photons a cell)

```json
{}
```

photons counted per pixel, frame and channel: 417 in all. It returns: the sum = 417.

**`d04_no_picture_axes.fimas`, item `decay_curve`** (image items that are not pictures: a decay curve, a time trace, a decay per frame, channel traces, a z profile, a y line - no x axis in any)

```json
{}
```

a lone decay curve summed: one value, the total. It returns: the number of finite values = 1; the first value = 923.3 (within 0.01).

**`d04_no_picture_axes.fimas`, item `decay_series`** (image items that are not pictures: a decay curve, a time trace, a decay per frame, channel traces, a z profile, a y line - no x axis in any)

```json
{}
```

a decay per frame summed: one value a frame. It returns: the number of finite values = 6; the first value = 923.3 (within 0.01); the last value = 867.174 (within 0.01).

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{}
```

photons per pixel: 4000 + 128 bins of background at 0.5. It returns: the mean = 4064 (within 20).

<!-- examples:end Intensity -->










<!-- parameters:begin Intensity -->
## Parameter reference: Intensity 1.1.5

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

This operation takes no parameters.
<!-- parameters:end Intensity -->

<!-- speed:begin Intensity -->
## Speed and threads

**Runs on one core** — the decay summed away in one pass over the data — it moves memory rather than computing. Settings ▸ Performance ▸ Threads does not change its speed.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 256 × 256 FLIM image of 256 bins: 0.024 s on any number of threads. On a workstation with 16 cores (32 hardware threads): 0.034 s on any number of threads.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end Intensity -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on x, y, z and frames, and a change of the decay bin width leaves it as it is (the decay is summed whole). See *A calibration passes down* in the main manual.

## Design & implementation

*(v1.1.0 — first manual pass; the op predates it; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on x, y, z, frames, and the decay bin width (`test_calibration_down`); v1.1.4, FIMAS 0.9.139 (162he-e; the review of 162he-b, L-4): the item has its input's marks of an assumed pixel size (`datainfo.scale_assumed`) - it was made with none, so its header did not say the scale was assumed, and a calibration edit above it and its Undo left it with marks it never had — `CalibrationDown.IntensityHandsTheMarksOfAnAssumedScaleOn`; v1.1.5, FIMAS 0.9.142 (162he-h; the review of 162he-f, L-3): the item's record is of its own axes (`take_calibration_of_axes`) — dZ 1 where it has no z, whatever its input recorded: an image of an earlier version recording dZ 1.5 with no z handed it on — `CalibrationDown.DZIsOneForDataWithNoZ`)*

- ND path sums `inner_sum()` per (x, y, z, frame, channel).
- SPC path is one O(N photons) pass — it marginalises the TCSPC axis.
  **1.1.1 (increment 67):** the frame counter is split into (t_frame, z)
  with `spc_split_frame`. Until then a photon table with a Z axis kept only
  the photons whose raw counter was below the frame count and wrote them at
  z = 0 (60 of 468 on the kit's `spc_with_z`); found by the cross-kind law.
- **1.1.2 (increment 71):** an axis the item does not have counts as one
  element, x and y like the rest. Until then the x and y loops of the ND path
  ran zero times on an item without those axes: a decay series (t × T) gave
  zeros, and a lone decay curve gave an image item with no axis, no element
  and no storage - on which a double click closed the viewer (Kai's machine,
  2026-10-06; a text column read as a decay curve had gone through Intensity
  in a batch). With no axis left the result is one value on a single x
  element labelled `intensity` (`single_value_dims`, the form ROI Extract
  already used). Found by a crash, then held by the law that an item without
  picture axes gives what its length-one twin gives
  (`Contract.AnImageItemWithoutPictureAxesIsItsLengthOneTwin`).
- **1.1.3 (increment 93):** the menu row moves from the FLIM analysers to
  the operators (*Resample / combine*) — Kai: "move it to the operator as a
  simple FLIM to intensity reduction tool" — and the help says what the
  operation is and is not (Bin over t leaves a one-bin decay axis; Gated
  Intensity's result carries a parameter axis). No change to the result.
- Data types: **ND** and **SPC** (event-native).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
