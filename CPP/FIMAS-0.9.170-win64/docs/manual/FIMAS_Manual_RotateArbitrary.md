# RotateArbitrary

Rotate by any angle in 3D, via three Euler angles about the spatial axes
(applied as R = Rz·Ry·Rx to coordinates centred on the volume). For 2D data,
`angle_z` alone is the in-plane rotation.

Unlike **Rotate90**, which is a reversible index remap, an arbitrary angle
**resamples**: the output is a new array built by interpolation, and the
operation cannot be undone. That is a real cost on quantitative data — every
output voxel is a blend of its neighbours — so prefer Rotate90 whenever the
angle you want is a multiple of 90°.

`canvas` decides what happens to the corners:

- **fit** — grow the output so nothing is clipped (new area is zero-filled).
- **keep** — keep the input dimensions; corners that rotate out are lost.

`interp` is `linear` (trilinear, the default) or `nearest`. Use `nearest` on
label or index data, where a blend between two labels is meaningless.

Non-spatial axes — TCSPC / PARAMETER inner, frame, channel — are carried through
unchanged: the same spatial rotation applies to every slice.

Note that applying an out-of-plane angle to a single Z slice correctly maps most
of the frame to background. That is not a bug; a plane rotated out of its own
plane genuinely leaves the volume.

## At a glance

**What it is for.** RotateArbitrary turns the data by any angle about the spatial axes and gives a new item. Dense images are resampled by interpolation, photon data is rotated in the plane only, and point tables are rotated exactly.

**When to use it — and when not.** Use it when the angle is not a multiple of 90°. For a multiple of 90° use Rotate90, which loses nothing and can be undone. On a point table, angles that are all multiples of 90° are done as Rotate90 does them (the columns exchange axes with their grid steps); at any other angle the coordinates are rotated and the columns keep the grid steps they had, so with unequal steps give BinToGrid the steps you want. A point table needs its three spatial columns and cartesian coordinates; convert it with CoordConvert otherwise. An empty table is refused.

**Choosing the parameters.** `angle_z` is the in-plane angle in degrees, clockwise on the image. `angle_x` and `angle_y` tip the volume out of plane; they need a Z extent on images and are ignored on photon data. `canvas` and `interp` are explained above: `fit` or `keep` for the corners, `linear` or `nearest` for the resampling.

**What you get, and how to read it.** A new item named with `_rot`; the rotation cannot be undone. With every angle zero (or a whole turn) there is nothing to rotate: the operation says so and makes no item, and likewise on photon data when `angle_z` is zero, because only that angle applies to it. In a batch such a file goes on to the next step with a warning. Under `linear` every output voxel of an image is a blend of its neighbours, so the values are no longer raw counts. The area a `fit` canvas adds is filled with zero. An out-of-plane angle on a single Z slice maps most of the frame to background; that is expected. Each photon goes to the nearest output pixel, and under `keep` photons that rotate out of the frame are dropped.

## The dialog

*Operator ▸ Rotate (arbitrary)*. Three angles (Z — the in-plane one — first,
then X and Y, degrees), the canvas, the interpolation; the cube below turns
with the angles and can be turned instead of typing (drag: a trackball for
X and Y; a two-finger rotate: Z).

**The preview (increment 92).** Beside the cube, the item itself, rotated as
the form says, as a thumbnail (at most 96 pixels a side, the sides shrinking
together on a large stack; the frame and channel on screen, the decay axis
summed): the **x–y** picture, and on a volume the **x–z** and **y–z** pictures
too (each the sum through the third axis). It is redrawn on every change of
an angle, the canvas or the interpolation, and it is the operation's own
resampler run on the thumbnail — so what it shows is what Apply makes, at
the thumbnail's resolution, including where the corners go under `keep`,
how far a `fit` canvas grows and what `nearest` does to an edge. The line
under it says the size Apply will make on the real item (*Apply makes
141 × 141 px (fit canvas, linear)*; three sizes on a volume), from the same
rule the operation sizes its output by. A photon table is previewed as its
photon count, in the plane only (as the operation rotates it: angle X and Y
do nothing to it, and the line says so); a point table has no picture — its
coordinates rotate exactly, there is nothing to resample — and the line says
that instead.

The **?** in the action row opens this help with the operation's version;
*Copy* there puts both on the clipboard.

## Batch parameters

```json
{ "angle_x": 0, "angle_y": 0, "angle_z": 30,
  "canvas": "fit", "interp": "linear" }
```

Angles in degrees.

<!-- examples:begin RotateArbitrary -->
## Worked examples on the template data kit: RotateArbitrary

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"angle_z":90,"interp":"nearest"}
```

a quarter turn by resampling: X and Y trade sizes, nothing is lost. It returns: the sum = 4.24066e+07.

<!-- examples:end RotateArbitrary -->










<!-- parameters:begin RotateArbitrary -->
## Parameter reference: RotateArbitrary 1.0.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `angle_x` | number | `0` |  | Rotation about X (deg) |
| `angle_y` | number | `0` |  | Rotation about Y (deg) |
| `angle_z` | number | `0` |  | Rotation about Z / in-plane (deg) |
| `canvas` | string | `"fit"` | `fit`, `keep` | fit = grow to avoid clipping; keep = original size |
| `interp` | string | `"linear"` | `linear`, `nearest` | Resampling kernel |
<!-- parameters:end RotateArbitrary -->

<!-- speed:begin RotateArbitrary -->
## Speed and threads

**Uses every compute thread** — the output planes are resampled on every thread.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: rotating a 512 × 512 × 100 movie by 30° (resampled), made real: 2.54 s on one thread, 0.49 s on 14 (5.1×). On a workstation with 16 cores (32 hardware threads): 1.62 s on one thread, 0.28 s on 32 (5.8×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end RotateArbitrary -->

## Design & implementation

*(v1.0.0 — first manual pass; the op predates it)*

- Irreversible; materialises a new array and records an OperationNode.
- Data types: **ND** (resampled), **SPC** (in-plane rotation, a separate
  event-native path) and **point tables** (exact; next line).
- ★ On point data (scatter tables) rotation is EXACT — a matrix multiply on the
  coordinate columns, with no resampling loss at all. See
  `docs/FIMAS_Scatter_Op_Coverage.md`.
- The ND resampler is a public function since increment 92 —
  `ops::rotate_nd` and `ops::rotated_extent` in `core/include/fimas/ops/
  rotate_resample.h`, defined in the plugin's own file — so the dialog's
  thumbnail preview runs the operation's code and nothing is re-implemented
  on the GUI side. `RotateArbitrary.ThePublicResamplerIsTheOperation` holds
  the function to the operation bit for bit (four angle / canvas /
  interpolation cases on a volume with a decay axis) and the extent to the
  output's sizes; `TheExtentIsTheRotatedBoundingBox` pins the sizes. The
  dialog's thumbnail is `compute_xyz_thumb` (`op_dialogs_shared.h`: the XY
  thumbnail of the item selector, with depth, under a 24 M-sample read
  budget); the dialog's pieces are checked by `gui115` D on the mount
  (`output\inc92\harness\`): the preview equal to the resampler's picture bit
  for bit, a quarter turn pixel by pixel by the formula, the note's size equal
  to the pipeline output's, a volume's three views, a photon table in plane
  only, a point table's note, a recording's angles, the live redraw.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: trilinear (or nearest) resample; `canvas` fit/keep; same spatial
  rotation applied to every frame/channel/inner slice.
- SPC: in-plane (`angle_z`) only — a 2-D photon scan has no per-photon Z;
  X/Y angles are ignored with a warning. Rotation of photon coordinates
  is exact, then rebinned to the pixel grid.
- Scatter: EXACT for any angle, including out-of-plane (the z column — a
  constant 0 on a 2-D table — takes the rotated values; a table with no z
  column is refused); no resampling loss. Quarter turns
  only (every angle a multiple of 90°) take the Rotate90 route — roles
  exchanged, range mirrors, the grid specs with their columns (1.0.1,
  increment 69): no sin / cos, so no point lands a rounding error off its
  grid line.

`angle_z = +90, canvas=keep, nearest` equals `Rotate90 turns=1` on every
kind (verified voxelwise on the square 6-axis fixture) — the direction
contract all rotations share since v0.2.30.

**Batch:** `{"angle_x":0,"angle_y":0,"angle_z":30,"canvas":"fit","interp":"linear"}`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
