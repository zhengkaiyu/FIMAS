# Shift

Move the data by whole pixels/bins/frames along any combination of axes —
a **new item**, `<name>_shift`, like Flip (the original is untouched), a view of its data (no copy)
that starts with none of its ROIs. Each axis has a
slider next to its value box, and a **live projection grid** below shows one
2D projection per axis pair (e.g. x–y, x–T, y–t…) with the shift applied. **Drag any
projection** to shift its two axes directly — the sliders and values follow,
and vice versa. Instant regardless of data size, for both image data and
photon lists (photon lists project x/y/T/t).

- **Wrap (default)** — circular, like MATLAB `circshift`: what leaves one edge
  re-enters at the other. Use for background rolls and FIR alignment (t shift,
  also on photon lists). Shift back by the same amount to undo it, or delete
  the new item (Undo does not offer the step that made an item, 0.9.123).
- **No wrap** — image data: the vacated region is zero-filled; photon lists:
  photons pushed off the scan are discarded (never piled onto the edge).
  Destructive — cannot be undone.

## At a glance

**What it is for.** Shift moves the data by whole pixels, slices, frames or decay bins along any combination of axes. It works on dense images, photon data and point tables, and copies nothing.

**When to use it — and when not.** Common uses are aligning an instrument response to a decay (`shift_t`), a background roll (`shift_x`, `shift_y`) and a frame offset correction (`shift_T`). A shift of zero on every axis, or only along axes the item does not have, is refused as nothing to do (in a batch the file is passed on to the next step with a warning). On a point table a column with no recorded grid step is skipped, and non-cartesian coordinates are refused; convert them with CoordConvert.

**Choosing the parameters.** Each `shift_*` value is a whole number of steps; a positive value moves content towards higher indices. Find it by dragging a projection in the dialog until the features line up. `wrap: true` (the default) is circular: the opposite shift restores the data. `wrap: false` fills the vacated part of an image with zero and discards photons pushed off the scan, so no shift brings it back (as an edit in place, through the core's `apply_to_batch`, its Undo is refused). The original is untouched either way; to take the step back, delete the new item *(0.9.123: Undo does not offer the step that made an item)*.

**What you get, and how to read it.** Shift makes a **new item**, `<name>_shift`, a child of the item it was applied to; the original is untouched, and a batch step makes the same item with the same name *(0.9.117, Kai 2026-11-23: before, the dialog changed the item in place and a batch made an untagged child)*. The new item holds **no copy of the data**: it is a view of the original's through the step, made at once whatever the size, and a session saves it as its recipe and makes it again as it opens *(0.9.122, Kai 2026-11-25: "We don't have to copy the actual data")*. It starts with **none of the original's regions** — each item keeps its own (Kai, 2026-11-25), its phasor-space regions and barycentric vertices too *(0.9.124, Kai 2026-11-27)*; to use one there, copy it in the ROI panel (Ctrl+Shift+C) or the phasor plot and paste it onto the new item (Ctrl+Shift+V). A calibration set on the new item by hand (SetParams, the Metadata panel) is its own, and every analysis reads it *(0.9.124; in 0.9.122–0.9.123 it reached the datainfo only)*. Made from the live acquisition item, the new item is a copy of that moment, not a view of the buffer the run refills *(0.9.124)*. A shift of the decay axis (`shift_t`) is still copied; a point table is a view too *(0.9.125)*. A step that undoes the steps before it — a wrapped shift and its opposite — reads the data as it was: the new item's note says *No change from the data of '<name>'*, and nothing is applied as it is read *(0.9.125, Kai 2026-11-25: "we can store this as no change from original data")*; what was made from it still goes out of date when anything above it changes. Two wrapped shifts in a row are one shift of both amounts. A zero-filled shift is never undone this way: the edge it filled is gone. Showing the new item makes a copy for the display only, shared by everything that shows it and freed when nothing does; the item stays a view *(0.9.125; until 0.9.124 the copy went into the item for good)*. **Re-opening** the new item (a double click in the tree) and pressing Apply changes its own step: no second item, its regions follow the new geometry, and what was made from it goes out of date *(0.9.125, Kai 2026-11-25, L3)*. The same step again, however it is written, changes nothing and says so, the dialog staying open; when the new item's parent is out of date Apply asks first — re-derive the parent and change the step, or make a new item from the parent as it is, out of date too *(0.9.127, Kai 2026-11-28; see* Re-opening an operation from its result*)*. On photon data the regions follow a Shift's x and y as on an image *(0.9.127; until 0.9.126 they stayed where they were, re-stepped or in place)*. Re-stepped, they follow the change whether the shift wraps or not: the old shift is taken back from the regions by the negated shift — its geometry, though a zero-filled edge or dropped photons cannot be had back — so a region over x 4–7 under a shift of 2, re-stepped to 3, is over 5–8, on the same data *(0.9.128; until 0.9.127 a shift that did not wrap was never taken back, and the region landed at 7–10)*. The new item's own step again while it is out of date re-derives it *(0.9.128; until 0.9.127 "No change", and it stayed out of date)*. An item edited in place since its step gets a new item instead, as the dialog says. (Until 0.9.121 the new item took copies of the original's regions, moved with the pixels on image data.) Under `wrap: true` the content at one edge is what left the other, not new data. On a photon Z stack `shift_z` moves the planes and `shift_T` the frames, each on its own axis, exactly as on an image. A shift along an axis the item does not have is dropped; if that leaves nothing to shift, the step is refused.

<!-- examples:begin Shift -->
## Worked examples on the template data kit: Shift

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"shift_x":1}
```

a circular shift by one pixel: the origin holds the last column. It returns: the first value = 7.

<!-- examples:end Shift -->










<!-- parameters:begin Shift -->
## Parameter reference: Shift 2.1.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `shift_T` | integer | `0` |  | Temporal frame shift |
| `shift_t` | integer | `0` |  | TCSPC shift in bins (FIR alignment) |
| `shift_x` | integer | `0` |  | Spatial X shift in pixels |
| `shift_y` | integer | `0` |  | Spatial Y shift in pixels |
| `shift_z` | integer | `0` |  | Z shift in slices |
| `wrap` | boolean | `true` |  | true: circular shift (undoable); false: zero-fill (ND) / discard photons (SPC) |
<!-- parameters:end Shift -->

<!-- speed:begin Shift -->
## Speed and threads

**Nothing to compute until the result is read** — the shift is an index map over the data (photons: a column remap); no data is copied. Settings ▸ Performance ▸ Threads does not change the step itself: the edit is applied as the data are read, and when the whole result is made real (exported, handed to a step that needs the data itself, or shown - a copy for the display, freed when nothing shows it; a session saves the item as its recipe) that copy is shared among every thread. A step that undoes the one before it (a flip on a flip) leaves nothing to apply: the data is read as it was.
<!-- speed:end Shift -->

## Design & implementation

*(v2.0.0 — Reversible, in-place; wrap | zero-fill / discard; v2.1.1 — FIR (finite instrument response) for IRF in every word a user reads, the parameter names unchanged, no number moves (increment 155d5, 0.9.91, 2026-11-16); FIMAS 0.9.117 (162e), the operation unchanged: a new item `<name>_shift` through the dialog and the batch alike, the original untouched; FIMAS 0.9.122 (162g), the operation unchanged: the new item is a view of the original's data, no copy (`shift_t` and point tables excepted), saved as its recipe, and starts with none of its regions; the shifted-in pixels of a zero-fill shift read as zeros through every reader — `ViewChildren.*`; FIMAS 0.9.123 (162g-b), the operation unchanged: Undo does not offer the step that made the new item (it is its making, not an edit of it) — `ViewChildren.UndoStopsAtTheStepThatMadeTheItem`; FIMAS 0.9.124 (162g-c), the operation unchanged: the new item starts with none of the phasor-space ROIs or barycentric vertices either, a calibration set on it by hand reaches its own axes, and made from the live item it is a copy — `ViewChildren.ACalibrationSetByHandOnAViewReachesItsAxes`, `AStepOnTheLiveItemIsASnapshot`, `ANewItemStartsWithNoneOfItsSourcesSelectionsOrMarks`; FIMAS 0.9.125 (162h), the operation unchanged: a step that undoes the steps before it reads the data as it was (an identity view, the note *No change from the data of …*), two wrapped shifts are one, a point table is a view too, showing the item copies nothing into it, and re-opening it then Apply changes its own step — `ViewChildren.AFlipOnAFlipReadsTheDataAsItWas`, `StepsThatUndoEachOtherCancelAndShiftsAdd`, `PointDataIsAViewToo`, `ReopeningAViewChildChangesItsOwnStep`; FIMAS 0.9.127 (162hb), the operation unchanged: a photon Shift's regions follow its x and y, re-stepped and in place; re-opening its new item and applying the same step, however written, changes nothing and the dialog says so; an out-of-date parent is re-derived only when asked, or the step makes a new item, out of date — `ViewChildren.APhotonShiftMovesItsRegionsWithThePhotons`, `TheSameStepWrittenAnotherWayChangesNothing`, `ReopeningAViewChildOfAnOutOfDateParentAsksFirst`; FIMAS 0.9.128 (162hc), the operation unchanged: a re-step takes the regions back by the negated shift whether it wrapped or not (`roi_inverse_of`), and the same step on an out-of-date new item re-derives it — `ViewChildren.ARestepOfAShiftThatDidNotWrapMovesItsRegionsByTheChange`, `TheSameStepOnAnOutOfDateViewChildRederivesIt`)*

**Converted Irreversible → Reversible (2026-06-05, next-op pass).** MATLAB
`data_shift.m` is an in-place circshift; the FIMAS architecture lists shift in
the reversible layer. The op now emits lazy transforms in place (same flow as
Flip): branch-or-in-place dialog, edit history, generic undo (wrap mode only —
zero-fill/discard is destructive and undo is refused), batch
`describe_params()` ("shift: x+1 y-2 (wrap)"). The eager `shift_nd`/
`shift_spc` helpers and the `execute()` path were deleted (~150 lines).

- ND: one role-parameterised SHIFT Transform per non-zero axis (x/y/z/T and
  the inner t — TCSPC, falling back to PARAMETER/GENERIC). Inner-axis views
  serve `at()`; the viewer materialises for display.
- SPC: ONE lazy SHIFT EventTransform — `iparam` extended to 6 ints:
  dp/dl/df, mode (wrap|discard), **dt (micro-time bins, FIR alignment —
  previously only the eager path could shift t on SPC)**, dz. **2.1.0
  (increment 67):** the photon frame counter is frame = t_frame·nZ + z;
  `shift_T` moves its T part and `shift_z` its Z part. Until then `shift_z`
  was ADDED to `shift_T` and the counter folded by the frame count, so on a
  table with a Z axis ANY shift — of x alone — put every plane into plane 0.
- ROI geometry: SHIFT now translates x/y-plane ROIs with the pixels
  (no wrap — off-plane ROIs kept & marked OOB), forward and inverse.
- Dialog: wrap checkbox (default on) with destructive-mode tooltip.


- New **`wrap` param** (default true = circular, MATLAB `circshift`).
  `wrap:false` → ND zero-fills the vacated region (the lazy SHIFT
  supports it via `param[1]` on every axis; there is no eager ND path); SPC **discards** out-of-range photons.
- All-zero shift is now rejected with a message instead of silently emitting a
  pointless lazy duplicate.
- SPC channel shift remains unsupported (hardware index); macro_time is not
  adjusted on frame wrap (documented).

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

Positive shifts move content towards HIGHER indices on every kind (sign
parity ND ↔ SPC verified per photon in `test_35_geometry`).

- ND: lazy per-axis shift; `wrap:false` zero-fills the vacated region.
- SPC: pixel/line/frame/micro-time offsets, event-native (`shift_T` moves
  the T part of the frame counter, `shift_z` its Z part — 2.1.0); `wrap:false`
  DISCARDS photons shifted out of range (never clamps) and refuses Undo.
- Scatter: grid-unit shifts become physical offsets via each column's
  recorded bin step; continuous (ungridded) columns are skipped with a
  message.

**Batch:** `{"shift_x": 2, "shift_t": -1, "wrap": true}`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
