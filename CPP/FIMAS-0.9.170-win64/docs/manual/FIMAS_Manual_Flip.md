# Flip

Mirror the data along **any combination of axes** in one go: **X**, **Y**,
**Z**, **frames (T)**, **channels (C)**, **parameters (p)** and the
**decay axis (t)** — press the axis buttons you want; axes the data lacks are
greyed out. A **live projection grid** (same as Shift's) shows one panel per
axis pair with the mirrors applied; click a panel, then **←/→ mirrors its
horizontal axis, ↑/↓ its vertical, Home clears both** — the buttons
follow, and vice versa. Reversible and instant. On photon lists, X/Y/Z/T/C/t are supported (the plane
of a photon Z stack is part of its frame counter; there is no p). Flipping t mirrors the decay — mainly useful for data
recorded with a reversed TAC ramp.

## At a glance

**What it is for.** Flip mirrors the data along any combination of axes: `x`, `y`, `z`, frames `T`, channels `C`, parameters `p` and the decay axis `t`. It works on dense images, photon data and point tables, and copies nothing.

**When to use it — and when not.** Use it to put a mirrored acquisition the right way round, or a decay recorded with a reversed TAC ramp (`t`). Photon data has no `p` axis, and `p` is ambiguous on a point table, so it is skipped there. On a photon Z stack `z` mirrors the planes and `T` the frames, each on its own (the two share the photon's frame counter). A point table in non-cartesian coordinates is refused; convert it with CoordConvert. A flip that would change nothing is refused and says why: an axis the item does not have (on a point table, a column that holds one value), or an unknown name. In a batch the first is "nothing to do" — the file goes on to the next step with a warning — and an unknown name stops the file's lane.

**Choosing the parameters.** `axes` lists the axes to mirror; `axis` is the shorthand for one and defaults to `x`, so with neither given (`{}`) X is mirrored. The names are case-sensitive (`x y z T C p t`): `"X"` is not `"x"`. In the dialog, press the axis buttons and check the projection grid.

**What you get, and how to read it.** Flip makes a **new item**, `<name>_flip`, a child of the item it was applied to; the original is untouched, and a batch step makes the same item with the same name *(0.9.117, Kai 2026-11-23: before, the dialog changed the item in place and a batch made an untagged child)*. A second reversible step adds its own tag (`<name>_flip_shift`). The same flip applied again restores the original exactly; to take the flip back, delete the new item — Undo does not offer the step that made an item *(0.9.123, Kai 2026-11-27: "Undo stops at its step"; until 0.9.122 Undo turned the new item back into the original's data under the `_flip` name)*. The new item holds **no copy of the data**: it is a view of the original's through the step, made at once whatever the size, and a session saves it as its recipe and makes it again as it opens *(0.9.122, Kai 2026-11-25: "We don't have to copy the actual data")*. It starts with **none of the original's regions** — each item keeps its own (Kai, 2026-11-25), its phasor-space regions and barycentric vertices too *(0.9.124, Kai 2026-11-27)*; to use one there, copy it in the ROI panel (Ctrl+Shift+C) or the phasor plot and paste it onto the new item (Ctrl+Shift+V). A calibration set on the new item by hand (SetParams, the Metadata panel) is its own, and every analysis reads it *(0.9.124; in 0.9.122–0.9.123 it reached the datainfo only)*. Made from the live acquisition item, the new item is a copy of that moment, not a view of the buffer the run refills *(0.9.124)*. A flip of the decay axis (t) is still copied (its readers need the data itself); a point table is a view too *(0.9.125)*. A step that undoes the steps before it — a flip on a flip of the same axes — reads the data as it was: the new item's note says *No change from the data of '<name>'*, and nothing is applied as it is read *(0.9.125, Kai 2026-11-25: "we can store this as no change from original data")*; what was made from it still goes out of date when anything above it changes. Showing the new item makes a copy for the display only, shared by everything that shows it and freed when nothing does; the item stays a view *(0.9.125; until 0.9.124 the copy went into the item for good)*. **Re-opening** the new item (a double click in the tree) and pressing Apply changes its own step: no second item, its regions follow the new geometry, and what was made from it goes out of date *(0.9.125, Kai 2026-11-25, L3)*. The same step again, however it is written, changes nothing and says so, the dialog staying open — on a new item that is out of date it re-derives it *(0.9.128; until 0.9.127 it said "No change" and the item stayed out of date)*; when the new item's parent is out of date Apply asks first — re-derive the parent and change the step, or make a new item from the parent as it is, out of date too *(0.9.127, Kai 2026-11-28; see* Re-opening an operation from its result*)*. An item edited in place since its step gets a new item instead, as the dialog says. A point-table column is mirrored about the midpoint of its data range, so the binned view flips as the image does.

<!-- examples:begin Flip -->
## Worked examples on the template data kit: Flip

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"axes":["x"]}
```

mirror X: the origin now holds the last column. It returns: the first value = 7; the number of finite values = 5040.

**`d04_no_picture_axes.fimas`, item `z_profile`** (image items that are not pictures: a decay curve, a time trace, a decay per frame, channel traces, a z profile, a y line - no x axis in any)

```json
{"axis":"z"}
```

a z profile turned end for end: the last plane first. It returns: the first value = 87 (within 0.0001).

<!-- examples:end Flip -->










<!-- parameters:begin Flip -->
## Parameter reference: Flip 1.4.2

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `axes` | array of string | none | `x`, `y`, `z`, `T`, `C`, `p`, `t` | Axes to mirror, any combination. x/y/z=spatial, T=frames, C=channel, p=parameter, t=TCSPC/inner |
| `axis` | string | `"x"` | `x`, `y`, `z`, `T`, `C`, `p`, `t` | Single-axis shorthand, used when axes is not given |
<!-- parameters:end Flip -->

<!-- speed:begin Flip -->
## Speed and threads

**Nothing to compute until the result is read** — the flip is an index map over the data; no data is copied. Settings ▸ Performance ▸ Threads does not change the step itself: the edit is applied as the data are read, and when the whole result is made real (exported, handed to a step that needs the data itself, or shown - a copy for the display, freed when nothing shows it; a session saves the item as its recipe) that copy is shared among every thread. A step that undoes the one before it (a flip on a flip) leaves nothing to apply: the data is read as it was.
<!-- speed:end Flip -->

## Design & implementation

*(v1.3.0 — any combination of axes, ND + SPC; FIMAS 0.9.117 (162e), the operation unchanged: the dialog makes a new item `<name>_flip` (`OperationGraph::apply_branched`, its tag from `OperationGraph::name_tag`) instead of editing in place, and a batch lane tags the copy it merges — `KitSweep.AReversibleStepMakesANewItemNamedWithItsTagThroughEveryDoor`; FIMAS 0.9.122 (162g), the operation unchanged: the new item is a view of the original's data, no copy (a flip of the decay axis or of a point table excepted), saved as its recipe, and starts with none of its regions — `ViewChildren.*`; FIMAS 0.9.123 (162g-b), the operation unchanged: Undo does not offer the step that made the new item (it is its making, not an edit of it) — `ViewChildren.UndoStopsAtTheStepThatMadeTheItem`; FIMAS 0.9.124 (162g-c), the operation unchanged: the new item starts with none of the phasor-space ROIs or barycentric vertices either, a calibration set on it by hand reaches its own axes, and made from the live item it is a copy — `ViewChildren.ACalibrationSetByHandOnAViewReachesItsAxes`, `AStepOnTheLiveItemIsASnapshot`, `ANewItemStartsWithNoneOfItsSourcesSelectionsOrMarks`; FIMAS 0.9.125 (162h), the operation unchanged: a step that undoes the steps before it reads the data as it was (an identity view, the note *No change from the data of …*), two wrapped shifts are one, a point table is a view too, showing the item copies nothing into it, and re-opening it then Apply changes its own step — `ViewChildren.AFlipOnAFlipReadsTheDataAsItWas`, `StepsThatUndoEachOtherCancelAndShiftsAdd`, `PointDataIsAViewToo`, `ReopeningAViewChildChangesItsOwnStep`; FIMAS 0.9.127 (162hb), the operation unchanged: re-opening its new item and applying the same step, however written, changes nothing and the dialog says so; an out-of-date parent is re-derived only when asked, or the step makes a new item, out of date — `ViewChildren.TheSameStepWrittenAnotherWayChangesNothing`, `ReopeningAViewChildOfAnOutOfDateParentAsksFirst`; FIMAS 0.9.128 (162hc), the operation unchanged: the same step on an out-of-date new item re-derives it; the step is tried before the parent question — `ViewChildren.TheSameStepOnAnOutOfDateViewChildRederivesIt`)*

- **Bug:** params were parsed with a substring scan — any `"y"` anywhere in the
  JSON string triggered FLIP_Y. Now `parse_params`/`param_str`.
- Axis set extended from x/y to **x/y/z/T/C/p/t** (superset of
  `data_flipdim.m`; per Kai every dimension is flip-able, ordered by
  likelihood of use): x/y emit legacy FLIP_X/FLIP_Y (ROI geometry rides
  along), the rest emit the role-parameterised FLIP ('t' = TCSPC, falling
  back to GENERIC inner; 'p' = PARAMETER explicitly).
- **SPC items are now supported** (previously rejected): x/y/t/T/C flip lazily
  via FLIP_X/FLIP_Y/FLIP_T/FLIP_F/FLIP_C event transforms; p is
  rejected (no such photon column). **1.4.0 (increment 67):** z flips the Z
  part of the frame counter (FLIP_Z; frame = t_frame·nZ + z) and T its T
  part — until then T mirrored the raw counter, which on a table with a Z
  axis produced counters below zero (a crash downstream), and z was skipped. `canApply` = `has_nd() || has_spc() || has_scatter()` (scatter mirrors about each column's data range; `p` is refused as ambiguous).
- Axis-existence checks: flipping a size-≤1 axis is a validated no-op.
- GUI: `FlipDialog` offers all seven axes as toggle buttons, disabling those absent from the item (and `p` on photon data).

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

| Axis | ND (image) | SPC (photons) | Scatter (points) |
| --- | --- | --- | --- |
| x / y | lazy mirror | pixel / line remap | mirror about the column's data range |
| z | lazy mirror | the Z part of the frame counter | mirror about range |
| T / C / t | lazy mirror | frame / channel / micro-time remap | mirror about range |
| p | lazy mirror | skipped | skipped (ambiguous — many parameter columns) |

All paths are lazy and self-inverse; no kind is ever densified. Verified
voxel-by-voxel / photon-by-photon / point-by-point in `test_35_geometry`,
and by the cross-kind law `densify(flip(events)) == flip(densify(events))`
on real .spc/.ptu data.

**Batch:** `{"axes": ["x", "y"]}` (or `{"axis": "x"}`; `axis` defaults to
`x` when `axes` is not given, so `{}` mirrors X). The batch Help
panel shows the full parameter reference (`help_text`). An empty `"axes": []`
is the key left out — `axis` decides (1.4.2, increment 71: the Batch window
wrote it for the box left empty, and its untouched Flip step failed every file
with "no axis was given").

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
