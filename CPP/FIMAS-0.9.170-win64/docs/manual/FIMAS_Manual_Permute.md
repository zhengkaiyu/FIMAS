# Permute (rearrange dimensions)

Swap the meaning of axes — e.g. transpose X/Y, or view a line-scan time series
as an image by exchanging frames and lines. Makes a **new item**,
`<name>_permute`, the original untouched (0.9.117), and is **reversible** —
permute back, or delete the new item (Undo does not offer the step that made
an item, 0.9.123).

The dialog shows every role as a slot (t/p decay, X, Y, Z, T frames, C
channel); each axis appears as a **draggable chip** in its current slot.
**Drag a chip onto another axis to swap them**, or **onto an empty slot to
re-label it** — for example drag the Y chip of a line-scan onto the T slot to
read its slow axis as frames. On a swap the axis calibration (pixel size,
frame interval, labels) travels with the data; an axis moved onto an empty slot
keeps its step and origin and takes that role's label and unit. On photon lists only the position
axes can be exchanged: X, Y and frames (T) with one another, and Z with T; the
decay, channel and parameter axes cannot be moved there.

## At a glance

**What it is for.** Permute changes which role each axis plays: the axis that is now role A becomes role B. The values stay, and each axis keeps its calibration. It works on dense images, photon data and point tables.

**When to use it — and when not.** Use it to transpose X and Y, or to view a line-scan time series as an image by exchanging frames and lines. To mirror an axis use Flip; to turn an image use Rotate90. On photon data only the position axes can be exchanged: `x`, `y` and `T`, and `z` with `T`. On a point table two columns exchange roles, or one moves onto an empty role. A map equal to the current arrangement is refused ("The map equals the current arrangement: nothing to do.") — in a batch that file goes on to the next step with a warning; a role the item does not have is refused and stops the file's lane.

**Choosing the parameters.** `map` is the only parameter: an object of `from: to` role names (`t`, `x`, `y`, `z`, `T`, `ch`; `p` and `n` for a parameter or generic axis). A destination must be vacated by the map or empty. In the dialog, drag an axis chip onto another to swap them, or onto an empty slot to re-label it.

**What you get, and how to read it.** Permute makes a **new item**, `<name>_permute`, a child of the item it was applied to; the original is untouched, and a batch step makes the same item with the same name *(0.9.117, Kai 2026-11-23: before, the dialog changed the item in place and a batch made an untagged child)*. Calibration travels with the axis, so after a transpose the X pixel size is the former Y pixel size. The new item holds **no copy of the data**: it is a view of the original's through the step, made at once whatever the size, and a session saves it as its recipe and makes it again as it opens *(0.9.122, Kai 2026-11-25: "We don't have to copy the actual data")*. It starts with **none of the original's regions** — each item keeps its own (Kai, 2026-11-25), its phasor-space regions and barycentric vertices too *(0.9.124, Kai 2026-11-27)*; to use one there, copy it in the ROI panel (Ctrl+Shift+C) or the phasor plot and paste it onto the new item (Ctrl+Shift+V). A calibration set on the new item by hand (SetParams, the Metadata panel) is its own, and every analysis reads it *(0.9.124; in 0.9.122–0.9.123 it reached the datainfo only)*. Made from the live acquisition item, the new item is a copy of that moment, not a view of the buffer the run refills *(0.9.124)*. A permutation that moves the decay axis is still copied; a point table is a view too *(0.9.125)*. A step that undoes the steps before it — swap of two axes and the same swap again — reads the data as it was: the new item's note says *No change from the data of '<name>'*, and nothing is applied as it is read *(0.9.125, Kai 2026-11-25: "we can store this as no change from original data")*; what was made from it still goes out of date when anything above it changes. Showing the new item makes a copy for the display only, shared by everything that shows it and freed when nothing does; the item stays a view *(0.9.125; until 0.9.124 the copy went into the item for good)*. **Re-opening** the new item (a double click in the tree) and pressing Apply changes its own step: no second item, its regions follow the new geometry, and what was made from it goes out of date *(0.9.125, Kai 2026-11-25, L3)*. A swap of x or y with another axis (the decay axis, frames) leaves the regions drawn on x and y as they were drawn: they are then **off the item's x–y plane** — the image notes each (*ROI … (off this plane)*) and draws none, the ROI Manager lists it grey with 0 pixels, and it is handed to no dialog or operation; the swap back, or Undo, returns it as it was *(0.9.133, the form Kai chose 2026-12-01; at 0.9.131 it was renamed a region of *t against y*, which then followed no flip or shift of the axis it kept; at 0.9.130 it was given the new image's size and a mask could lose its pixels; until 0.9.129 it stayed an x–y region read on the new image)*. The region records which axis of the item each of its sides lies on, so it is off the plane whatever the axes' lengths, and the reason shown says where its sides lie *(0.9.138; until 0.9.137 it was judged by the size of the plane it was drawn on, and an exchange of two axes of the same length — 256 pixels with 256 decay bins — left it shown, counted, extracted and copied as if on the plane, on other data)*. While it is off the plane it follows a flip or shift of the axis its side lies on, and no operation reads it — from a batch, a Refresh or the command line as from a dialog *(0.9.138)*. The same step again, however it is written, changes nothing and says so, the dialog staying open — on a new item that is out of date it re-derives it *(0.9.128; until 0.9.127 it said "No change" and the item stayed out of date)*; when the new item's parent is out of date Apply asks first — re-derive the parent and change the step, or make a new item from the parent as it is, out of date too *(0.9.127, Kai 2026-11-28; see* Re-opening an operation from its result*)*. An item edited in place since its step gets a new item instead, as the dialog says.

<!-- examples:begin Permute -->
## Worked examples on the template data kit: Permute

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"map":{"x":"y","y":"x"}}
```

swap X and Y: the values stay, the axes trade places. It returns: the first value = 1; the sum = 4.24066e+07.

<!-- examples:end Permute -->










<!-- parameters:begin Permute -->
## Parameter reference: Permute 3.0.2

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `map` | object | none |  | Role-to-role mapping: the axis at each key role becomes the value role, e.g. {"x":"y","y":"x"} transposes X and Y. Must be a bijection; unlisted roles are untouched. Tokens: t/x/y/z/T/ch. |
<!-- parameters:end Permute -->

<!-- speed:begin Permute -->
## Speed and threads

**Nothing to compute until the result is read** — the new order of the axes is an index map; no data is copied. Settings ▸ Performance ▸ Threads does not change the step itself: the edit is applied as the data are read, and when the whole result is made real (exported, handed to a step that needs the data itself, or shown - a copy for the display, freed when nothing shows it; a session saves the item as its recipe) that copy is shared among every thread. A step that undoes the one before it (a flip on a flip) leaves nothing to apply: the data is read as it was.
<!-- speed:end Permute -->

## Design & implementation

*(v2.0.0 — semantics rewrite; FIMAS 0.9.117 (162e), the operation unchanged: Kai found the batch processor made a child and the dialog none — the dialog now makes a new item `<name>_permute` too, and a batch tags its child; FIMAS 0.9.122 (162g), the operation unchanged: the new item is a view of the original's data, no copy (a move of the decay axis and point tables excepted), saved as its recipe, and starts with none of its regions — `ViewChildren.*`; FIMAS 0.9.123 (162g-b), the operation unchanged: Undo does not offer the step that made the new item (it is its making, not an edit of it) — `ViewChildren.UndoStopsAtTheStepThatMadeTheItem`; FIMAS 0.9.124 (162g-c), the operation unchanged: the new item starts with none of the phasor-space ROIs or barycentric vertices either, a calibration set on it by hand reaches its own axes, and made from the live item it is a copy — `ViewChildren.ACalibrationSetByHandOnAViewReachesItsAxes`, `AStepOnTheLiveItemIsASnapshot`, `ANewItemStartsWithNoneOfItsSourcesSelectionsOrMarks`; FIMAS 0.9.125 (162h), the operation unchanged: a step that undoes the steps before it reads the data as it was (an identity view, the note *No change from the data of …*), two wrapped shifts are one, a point table is a view too, showing the item copies nothing into it, and re-opening it then Apply changes its own step — `ViewChildren.AFlipOnAFlipReadsTheDataAsItWas`, `StepsThatUndoEachOtherCancelAndShiftsAdd`, `PointDataIsAViewToo`, `ReopeningAViewChildChangesItsOwnStep`; FIMAS 0.9.127 (162hb), the operation unchanged: re-opening its new item and applying the same step, however written, changes nothing and the dialog says so; an out-of-date parent is re-derived only when asked, or the step makes a new item, out of date — `ViewChildren.TheSameStepWrittenAnotherWayChangesNothing`, `ReopeningAViewChildOfAnOutOfDateParentAsksFirst`; FIMAS 0.9.128 (162hc), the operation unchanged: the same step on an out-of-date new item re-derives it; the step is tried before the parent question — `ViewChildren.TheSameStepOnAnOutOfDateViewChildRederivesIt`; FIMAS 0.9.131 (162hd-c, the review of 162hd-b, LA; the operation unchanged): a swap of x or y with another axis renames the axis of the regions drawn on it (`apply_transform`'s PERMUTE in `roi_geometry.h`; photons: `roi_xforms_for_event` lowers SWAP_AXES, PERMUTE_DIMS and a quarter turn with T to a PERMUTE of the two roles) — (tests replaced at 0.9.133); FIMAS 0.9.133 (162hd-d; Kai 2026-12-01, "literal"), the operation unchanged: x or y exchanged with another axis leaves the regions drawn on x and y as they were drawn — off the item's x–y plane until the step is changed back or undone, read and drawn so; the rename of 0.9.131 is out — `ViewChildren.APermuteWithAnotherAxisLeavesTheRegionsOffThePlaneAndBack`, `RoiGeometry.APermuteWithAnotherAxisLeavesTheRegionAsItWasDrawn`; FIMAS 0.9.138 (162hd-f; Kai 2026-12-01 "ok"; the review of 162hd-e, H-1), the operation unchanged: a region records the axes its sides lie on (`RoiData::sides_moved`, `lies_h` / `lies_v`; `roi_on_plane` asks them), `roi_xforms_for_event` gives every exchange of a photon item's axes again, and an operation's reading refuses a region off its item's plane (`roi_for_operation`) — `ViewChildren.ARegionLiesOnItsDataThroughAnyExchangeMirrorTurnAndWrappingShiftOfItsItemsAxes`, `ViewChildren.AnExchangeOfTwoAxesOfEqualLengthPutsARegionOffItsItemsPlane`)*

- **Old semantics were broken:** `order[i]` re-labelled the *i-th canonical*
  source dim, so a short list like `["y","x"]` on a time-series re-labelled
  TEMPORAL, duplicate roles could silently produce an invalid DimSet, and the
  SPC XY-swap detection was inverted (its test passed vacuously).
- **New param:** `{"map": {"x":"y", "y":"x"}}` — explicit role→role mapping
  ("this axis becomes that role"), validated as a bijection over roles present
  in the data. Decomposed into ≤ n−1 pairwise PERMUTE transforms
  (`decompose_swaps`, selection over slots; supports cycles).
- **ND is now zero-copy lazy** for outer-axis permutations; chains touching the
  inner slot are materialised via `emit_lazy_nd(..., materialise=true)`
  (lazy `inner_at()` can't span a permuted inner axis). The old per-element
  `std::function` recursive copy is gone.
- **SPC:** XY transpose only (pixel↔line column swap, stays sparse) with
  correctly transposed scan dims; all other maps are rejected with a message.
  *(As of v2.0.0. Since §3.9 x↔T, y↔T and T↔Z are also accepted — see "The
  three data kinds" below.)*
- GUI: `PermuteDialog` is now "axis → becomes role" combos over the roles
  present in the data, emitting only the changed entries.

#### Permute v3.0.0 — Reversible in-place (2026-06-06)

MATLAB `data_rearrangedim.m` is explicitly **in place and reversible**
("apply again to reverse back"), and PERMUTE is in the reversible transform
set — so Permute joins Flip/Shift as a **Reversible** op. `kind()` is now
`Reversible`; `execute()` and the eager `transpose_spc_xy` helper are gone.

- ND: `get_transforms()` returns the pairwise PERMUTE swaps (pushed in place
  by the reversible executor; lazy, inner axis included — the viewer
  materialises for display, as for Flip/Shift).
- SPC: new **`EventTransformType::TRANSPOSE_XY`** (swap pixel↔line; scan nx↔ny
  with full axis payload; self-inverse). `get_event_transforms()` emits it for
  the XY-transpose map; x↔T and y↔T are a column `SWAP_AXES` and T↔Z a
  dimension relabel (`PERMUTE_DIMS`), both added in §3.9; anything else is
  rejected.
- Gets undo (PERMUTE/TRANSPOSE_XY self-inverse), edit history, branch/in-place
  dialog flow and `describe_params()` ("permute: x->y y->x") for free.
- **Generic datainfo refresh**: Permute changes axis sizes/calibration, so the
  reversible executor now calls `refresh_item_datainfo()` (build_dim_str +
  set_data_class + `sync_calibration_from_dims`) after every in-place edit and
  undo — a no-op for Flip/Shift, correct for Permute. `roi_xform_for_event()`
  maps FLIP_X/Y/**TRANSPOSE_XY** to the ROI pixel transform.
- **ROI geometry** gained PERMUTE (XY transpose): `is_xy_permute()` helper;
  result_size/map_point/inv_point swap x↔y, ELLIPSE axes transpose.
- `PermuteDialog` combos now **auto-swap** to stay a bijection (picking a role
  another axis holds hands that axis the vacated role) — no silent no-op on an
  inconsistent map.

#### Permute relabel + drag-drop GUI (2026-06-06)

Kai: dropdowns are poor ergonomics; he wants axes as draggable chips with
drag-to-empty (reassign) and drag-to-occupied (swap).

- **Relabel-to-empty in core.** `map` now accepts a destination role that is
  empty in the data (not just another source role): the axis is MOVED to that
  role. `Transform::updated_dims(PERMUTE)` gained a one-sided branch — when one
  of role/role2 is absent it relabels the existing descriptor (remove()+add()
  keeps canonical order; `relabel_descriptor()` refreshes label/unit). The
  TransformedNDimArray PERMUTE `at()`/`inner_at()` slot-swap already routes a
  relabel correctly. `parse_map` relaxed: dst must be a source role OR an empty
  role; injective on dst; **one-inner guard** (simulate final roles, reject if
  two of t/p/generic would occupy the inner slot). `decompose_swaps` rebuilt
  to drive each axis to its destination over the involved-role set, emitting a
  relabel PERMUTE when a target slot is empty. Self-inverse, so undo works
  (re-applying the relabel PERMUTE moves it back). On SPC the only relabel is
  T↔Z (both read the frame counter); a map touching t, ch or p, or Z with X or
  Y, is rejected.
- **Drag-drop dialog.** `RolePermuteWidget` shows one slot per role (inner
  t/p, X, Y, Z, T, C); each data axis is a draggable chip in its slot. Drag a
  chip onto an occupied slot → swap; onto an empty slot → relabel. Built on
  `RolePermuteSlot` (QFrame, QDrag source + drop target, MIME = the source
  role enum). `current_map_json()` emits only moved axes. Replaces the combo
  rows. Inner slot auto-detects t/p/generic.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: any bijective role mapping, inner axis included; the whole axis
  payload (size, step, origin, label) moves with the data.
- SPC: x↔y (TRANSPOSE_XY) plus x↔T and y↔T (column SWAP_AXES, §3.9) and
  T↔Z (a dimension relabel: both share the frame counter); mappings touching
  t/ch/p, or Z with X or Y, are refused with a message. Never densified.
- Scatter: pure RELABEL — the two columns swap roles, values never move,
  the default binned view follows.

3-cycles compose from pairwise swaps and undo after three applications
(verified on the 6-axis fixture in `test_35_geometry`).

**Batch:** `{"map": {"x": "y", "y": "x"}}`. The map has to be given: `{}` and
`{"map": {}}` both stop the lane (3.0.1, increment 71 — an empty map used to
count as "the arrangement it already has" and pass the file on).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
