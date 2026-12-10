# Rotate 90°

Rotate 90°, 180° or 270° clockwise within a chosen **plane** — for images
(default X-Y, the usual rotation; on a volume also X-Z or Y-Z), and for photon
lists X-Y, X-T or Y-T (pixel/line/frame). Makes a **new item**,
`<name>_rot90`, the original untouched (0.9.117), and is **reversible** (rotate
the rest of the way round, or delete the new item: Undo does not offer the step
that made an item, 0.9.123). Pixel calibration follows the
axes (anisotropic pixels stay correct). Instant on image data; photon lists
are remapped without expansion, in any plane among X, Y and the frame axis
(T, or Z where a Z-stack is recorded as frames). On images the plane must be
two spatial axes; a plane with T is refused there.

In the dialog, **click a face of the cube** to choose the rotation plane
(front = X-Y, top = X-Z, right = Y-Z — on photon data X-T and Y-T; faces for
absent axes are greyed), then
pick **90 / 180 / 270** with the toggle buttons.

## At a glance

**What it is for.** Rotate90 turns the data by 90°, 180° or 270° clockwise inside one axis plane. A quarter turn is an index remap: nothing is resampled or lost. It works on dense images, photon data and point tables.

**When to use it — and when not.** Use it to bring data to a standard orientation. For any other angle use RotateArbitrary, which resamples. On images the plane must be two spatial axes (`x`, `y`, `z`). On photon data it must be among `x`, `y` and the frame axis (`T`, or `z` where a Z-stack is recorded as frames). A point table needs a column for both axes and cartesian coordinates; convert it with CoordConvert otherwise. Each refusal says which condition failed.

**Choosing the parameters.** `turns` counts quarter turns clockwise as seen on the image: `1` = 90°, `2` = 180°, `3` = 270°. `plane` names the two axes to rotate within, default `["x","y"]`; in the dialog, click a face of the cube.

**What you get, and how to read it.** Rotate90 makes a **new item**, `<name>_rot90`, a child of the item it was applied to; the original is untouched, and a batch step makes the same item with the same name *(0.9.117, Kai 2026-11-23: before, the dialog changed the item in place and a batch made an untagged child)*; through a trial set each trial's new item is `<trial>_rot90` (it was `_rotate90`). The new item holds **no copy of the data**: it is a view of the original's through the step, made at once whatever the size, and a session saves it as its recipe and makes it again as it opens *(0.9.122, Kai 2026-11-25: "We don't have to copy the actual data")*. It starts with **none of the original's regions** — each item keeps its own (Kai, 2026-11-25), its phasor-space regions and barycentric vertices too *(0.9.124, Kai 2026-11-27)*; to use one there, copy it in the ROI panel (Ctrl+Shift+C) or the phasor plot and paste it onto the new item (Ctrl+Shift+V). A calibration set on the new item by hand (SetParams, the Metadata panel) is its own, and every analysis reads it *(0.9.124; in 0.9.122–0.9.123 it reached the datainfo only)*. Made from the live acquisition item, the new item is a copy of that moment, not a view of the buffer the run refills *(0.9.124)*. A point table is a view too *(0.9.125)*. A step that undoes the steps before it — a quarter turn and the three that complete it, or a turn right and a turn left — reads the data as it was: the new item's note says *No change from the data of '<name>'*, and nothing is applied as it is read *(0.9.125, Kai 2026-11-25: "we can store this as no change from original data")*; what was made from it still goes out of date when anything above it changes. Showing the new item makes a copy for the display only, shared by everything that shows it and freed when nothing does; the item stays a view *(0.9.125; until 0.9.124 the copy went into the item for good)*. **Re-opening** the new item (a double click in the tree) and pressing Apply changes its own step: no second item, its regions follow the new geometry, and what was made from it goes out of date *(0.9.125, Kai 2026-11-25, L3)*. The same step again, however it is written, changes nothing and says so, the dialog staying open — on a new item that is out of date it re-derives it *(0.9.128; until 0.9.127 it said "No change" and the item stayed out of date)*; when the new item's parent is out of date Apply asks first — re-derive the parent and change the step, or make a new item from the parent as it is, out of date too *(0.9.127, Kai 2026-11-28; see* Re-opening an operation from its result*)*. An item edited in place since its step gets a new item instead, as the dialog says. To undo `turns: 1`, apply `turns: 3` (or delete the new item). For odd turns the two plane axes exchange extents and calibration. On a point table that is literal: the two columns exchange axes (the column named `y` becomes the horizontal one) and one is mirrored about its own range; each column keeps its name, unit and grid step, so the table binned after the turn is the turned image. An image made from a table that is turned in place (the core's `apply_to_batch`, which the dialogs and the batch no longer use: BinToGrid, a bin-first analysis) is marked out of date; Refresh recalculates it. A session saved before 0.2.30 that rotated photon or point items by 90° or 270° re-runs with the corrected orientation.

<!-- examples:begin Rotate90 -->
## Worked examples on the template data kit: Rotate90

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"plane":["x","y"],"turns":2}
```

two quarter turns: the origin holds the far corner. It returns: the first value = 47.

<!-- examples:end Rotate90 -->










<!-- parameters:begin Rotate90 -->
## Parameter reference: Rotate90 3.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `plane` | array of string | `["x","y"]` | `x`, `y`, `z`, `T` | Two axes to rotate within. ND: spatial x/y/z. SPC: x/y/T (one-pass). |
| `turns` | integer | `1` | `1`, `2`, `3` | 1=90 CW, 2=180, 3=270 CW (90 CCW) |
<!-- parameters:end Rotate90 -->

<!-- speed:begin Rotate90 -->
## Speed and threads

**Nothing to compute until the result is read** — the turn is an index map over the data; no data is copied. Settings ▸ Performance ▸ Threads does not change the step itself: the edit is applied as the data are read, and when the whole result is made real (exported, handed to a step that needs the data itself, or shown - a copy for the display, freed when nothing shows it; a session saves the item as its recipe) that copy is shared among every thread. A step that undoes the one before it (a flip on a flip) leaves nothing to apply: the data is read as it was.
<!-- speed:end Rotate90 -->

## Design & implementation

*(FIMAS 0.9.117 (162e), the operation unchanged: a new item `<name>_rot90` through the dialog and the batch alike, the original untouched; FIMAS 0.9.122 (162g), the operation unchanged: the new item is a view of the original's data, no copy (point tables excepted), saved as its recipe, and starts with none of its regions — `ViewChildren.*`; FIMAS 0.9.123 (162g-b), the operation unchanged: Undo does not offer the step that made the new item (it is its making, not an edit of it) — `ViewChildren.UndoStopsAtTheStepThatMadeTheItem`; FIMAS 0.9.124 (162g-c), the operation unchanged: the new item starts with none of the phasor-space ROIs or barycentric vertices either, a calibration set on it by hand reaches its own axes, and made from the live item it is a copy — `ViewChildren.ACalibrationSetByHandOnAViewReachesItsAxes`, `AStepOnTheLiveItemIsASnapshot`, `ANewItemStartsWithNoneOfItsSourcesSelectionsOrMarks`; FIMAS 0.9.125 (162h), the operation unchanged: a step that undoes the steps before it reads the data as it was (an identity view, the note *No change from the data of …*), two wrapped shifts are one, a point table is a view too, showing the item copies nothing into it, and re-opening it then Apply changes its own step — `ViewChildren.AFlipOnAFlipReadsTheDataAsItWas`, `StepsThatUndoEachOtherCancelAndShiftsAdd`, `PointDataIsAViewToo`, `ReopeningAViewChildChangesItsOwnStep`; FIMAS 0.9.127 (162hb), the operation unchanged: re-opening its new item and applying the same step, however written, changes nothing and the dialog says so; an out-of-date parent is re-derived only when asked, or the step makes a new item, out of date — `ViewChildren.TheSameStepWrittenAnotherWayChangesNothing`, `ReopeningAViewChildOfAnOutOfDateParentAsksFirst`; FIMAS 0.9.128 (162hc), the operation unchanged: the same step on an out-of-date new item re-derives it; the step is tried before the parent question — `ViewChildren.TheSameStepOnAnOutOfDateViewChildRederivesIt`; FIMAS 0.9.138 (162hd-f), the operation unchanged: the regions of a PHOTON item turned in a plane given as `["y","x"]` (the turn the other way) turn the way of its photons — they were turned as for `["x","y"]`, an older defect found by `ViewChildren.ARegionLiesOnItsDataThroughAnyExchangeMirrorTurnAndWrappingShiftOfItsItemsAxes`, which turns every plane of x, y, z and frames; a region that is off its item's plane (x or y exchanged with another axis) is turned on the sides that lie on x and y)*

- Deleted the dead eager ND path (`rotate_nd` with its const_cast/no-op-deleter
  hack) — the lazy path covers all ND inputs.
- `make_rotated_dims` (SPC path) now swaps the full axis payload
  (origin/uniform/axis_values too), matching `updated_dims`.

#### Rotate90 v2.0.0 — Reversible in-place (2026-06-06)

Converted Irreversible→**Reversible** (like Flip/Shift/Permute) — a 90° turn
is a pure index remap, undone by three more. `kind()` Reversible; `execute()`,
the eager `rotate_spc` and `make_rotated_dims` helpers all removed.

- ND: `get_transforms()` returns `turns` × ROTATE_90 (pushed in place; the
  viewer materialises for display). `updated_dims(ROTATE_90)` already swaps the
  full axis payload, so `refresh_item_datainfo` carries the dX/dY swap for odd
  turns generically (the old manual `std::swap(dX,dY)` is gone).
- SPC: new **`EventTransformType::ROTATE_90_CW`** (new_pixel=line,
  new_line=nx-1-pixel; scan nx↔ny; `inverse_of` = 3×). `get_event_transforms()`
  returns `turns` of them; chained turns see the intermediate scan dims
  correctly. `roi_xform_for_event()` maps it to the ROTATE_90 ROI transform.
- Undo (3× self), edit history, branch/in-place flow, `describe_params()`
  ("rotate: 90° CW") for free. ROI geometry ROTATE_90 already existed.

#### Rotate90 v3.0.0 — any axis plane (2026-06-06)

**Two data models, two strategies (Kai, 2026-06-06):**

- **ND rot90 = permute + flip** — no dedicated transform; it's a convenience UI
  for two index remaps. A 90° CW turn in plane (a,b) is `out(a,b)=in(b,nB-1-a)`
  = `PERMUTE(a,b)+FLIP(a)`; 270° = `PERMUTE(a,b)+FLIP(b)`; 180° = `FLIP(a)+FLIP(b)`
  (transpose-free — the speed point Kai noticed). **Spatial planes only**
  (X-Y / X-Z / Y-Z); a non-spatial pairing would just be a permute and is
  rejected. The dedicated `TransformType::ROTATE_90` is no longer emitted by
  the op (kept only for SPC-ROI mapping + its tests).
- **SPC rot90 = one-pass** (efficiency). `EventTransformType::ROTATE_90_CW` is
  now **parameterised** (`iparam[0/1]` = axis codes 0=X/pixel, 1=Y/line,
  2=T/frame) so a single photon-column pass rotates any plane among **X/Y/T**.
  `updated_scan_dims` swaps the two coded axes' payloads. `roi_xform_for_event`
  maps it to a ROTATE_90 ROI transform **only for the X-Y plane** (an X-T/Y-T
  rotation leaves the displayed image plane alone).
- `RotateDialog` plane picker offers x/y/z for ND items, x/y/T for SPC items.
- 90/270 ND transpose perf is a future tiled-transpose item.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

Clockwise is defined ON THE IMAGE, identically for all three kinds — the ND
index map `out(a,b) = in(b, nB−1−a)`, the SPC photon remap and the scatter
coordinate rotation produce the same binned picture, and `RotateArbitrary
angle_z=90` matches all of them exactly.

⚠ **§3.5 defect fixed (v0.2.30):** the SPC and scatter paths used to apply
the INVERSE map — an event or point item rotated the opposite way to its ND
counterpart. Any session saved before 0.2.30 that relied on rotating SPC or
scatter items by 90°/270° will re-run with the corrected (mirrored)
orientation; 180° was and is unaffected.

- ND: lazy PERMUTE+FLIP chain; odd turns swap extents AND calibration.
- SPC: one-pass photon remap per turn; planes X-Y, X-Z/T, Y-Z/T (Z-stacks
  record Z as frames, so `z` and `T` share the frame column).
- Scatter: a quarter turn is RELABEL(a, b) + one range mirror — the columns
  exchange roles and one is mirrored about its own range, so name, unit and
  grid step stay with the values (3.1.0, increment 69; until then a matrix
  wrote the rotated values back into the columns they came from, and each
  column kept its own step while holding the other axis: a table with x
  step 0.5 and y step 0.25 binned to 7 × 3 cells where its image is 4 × 3).
  180° = two range mirrors; requires a cartesian coordinate system. Children
  binned from a table turned in place go stale (the graph's rule for every
  in-place edit).

**Batch:** `{"turns": 1, "plane": ["x", "y"]}`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
