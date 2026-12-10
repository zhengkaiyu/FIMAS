# Align

Correct drift across a series — and, since 2.0.0, register beyond drift: a
rotation and a scale, a session onto another session, a warp from landmarks, the
planes of a Z stack, whole volumes. One tool with three ways of getting the warp
table: a detector, landmark pairs, or an explicit table.

- **Auto** — run a detector on each slice against a reference and derive the
  shifts: `ecc` (the default since 1.1.0: phase correlation refined to
  sub-pixel), `phase` (whole-pixel phase correlation), `xcorr`, `mutual_info`
  (for images whose contrast changes between frames), or `gradient`.

  **Which detector** (increment 58, measured on fast raster frames of a
  morphology channel — UR beside an iGluSnFR UG — with a known drift): `phase`
  is biased toward ZERO shift when a noisy frame is matched against a smooth
  reference (0.8–1.2 px rms; averaging frames first made it worse), `ecc`
  gave 0.05–0.09 px. Align on the morphology channel (`align_channel`), not on
  the functional one: its structure does not change with activity.
- **Manual** — the dialog hands over an explicit `shifts` / `warps` table and
  this op just applies it. This is also the batch-replay path: an alignment you
  approved by eye replays exactly.

Detection uses ONE channel (`align_channel`, −1 = the sum) and the resulting warp
is applied to **all** channels, matching MATLAB `data_auto_align`. That is
deliberate: aligning channels independently would destroy the co-registration
you are usually trying to preserve.

`apply` is `integer` (whole-pixel, exact, SPC-safe) or `interp` (bilinear);
the frames come out the same either way, as below, and only the note differs.
**Resampling is ND-only** — interpolating a TCSPC histogram mixes
photons between arrival-time bins that were never coincident, so it is never
done on photon data. It is not refused there either: on photon data
`apply: interp` is ignored without a message, and of a warp that rotates or
scales only the translation part is applied, rounded to whole pixels (the note
says the rotation / scale was not applied). A
**translation is always
applied as whole pixels** (the shift rounded, `interp` or not; a warp that
rotates or scales is resampled on image data whatever `apply` says): every output pixel is one of the input's pixels, and the warp table
keeps the sub-pixel shift the detector measured. PSDiffusion2D's raster path
relies on both — each aligned pixel's time is its source pixel's, and its
position takes the sub-pixel residual (increment 58).

`wrap` decides what enters at the edge: wrap the data round, or (2.1.0) leave
the band a shift uncovers missing — NaN, which every reader of a movie leaves
out (`pad: zero` keeps the 0 of earlier builds). `max_shift` rejects
implausible detector peaks.

## Beyond drift *(2.0.0, increment 98)*

Drift is a translation. Four things are not, and 2.0.0 covers them in the same
operation and the same dialog — the §3.4 plan of the morphology family design,
built as one increment.

**A rotation, a scale, an affine** (`mode`). `rigid` is a rotation about the
comparison region's centre and a translation; `similarity` adds one scale;
`affine` is the full 2 × 2 (two scales and a shear). With the `ecc` detector the
model is *refined* from the translation it found: the Evangelidis–Psarakis
update, written on the model's parameters (the rotation angle for rigid, the
`(a, b)` pair for similarity, the six for affine), coarse to fine over the same
pyramid. A refinement that leaves the plausible — a scale outside 0.5–2, a
rotation past 60°, a shear of 1 or more, a translation past `max_shift` — is
dropped and the
translation kept, so a model you asked for on a series that only drifts costs
nothing. The other detectors give a translation whatever the model. On the
registration scene of the kit (a textured field rotated by up to 4° with a
shift of up to 3 px, noise 1.5 on a signal of ~100) `rigid` recovers the angle
within 0.3° and `similarity` the scale within 0.006. A model past translation
is applied by resampling on image data whatever `apply` says (the note says
so); on photon data only its translation part is applied, rounded — a photon's
position is never interpolated. The result reports `max_abs_rotation_deg` and
`max_scale_dev` beside the shifts.

**Another item as the reference** (`reference: item`, `ref_item` /
`ref_item_name`, `ref_index`). A session registered onto an earlier session of
the same field, one channel's structure onto another item's, a stack onto its
own projection: every slice of this item is registered onto one image of the
other — its frame `ref_index`, or its mean (`-1`). The reference is named by id
(the dialog writes it) or by name (a batch, a recipe replayed later; the first
item of that name); when both are given, the id is used if its item has that
name, otherwise the first item of the name. It must have this
item's width and height, and the channel when `align_channel` names one; a
photon item serves through its intensity image. The result's `ref_frame` is
`-3`, its provenance names the item, and the operation node records it as a
second input, so the tree shows what was registered onto what. In a batch,
name it: the lane brings a copy of the item of that name along (from the
session, or from the file the lane imported), keeps it through a *Select
Items* step, and the result's node points at the original — no copy is left in
the tree.

**Landmarks** (`landmarks`). When no detector will do — two sessions with a
different field of view, a structure that moved while the background did not —
click the same places on the reference and on the moving image. The dialog
collects the pairs (the *Reference* and *Current* views, *Pick pairs*, one
click on each); the op takes them as `[x_ref, y_ref, x_mov, y_mov]` rows in
pixels. The warp that fits them in the least squares — the model of `mode` when
the pairs suffice (a translation needs one pair, rigid and similarity two,
affine three), else the richest they allow, which the note says — is applied to
**every slice**: this is the session-to-session case, where one transform maps
the whole series onto the reference. `Solve → this` in the dialog gives it to
the current slice only. The residual is reported as `landmark_rms_px`; a
residual of a pixel or more means a pair was clicked on different things, or
the model is too poor for the pairs (a scale under a rigid fit). A `shifts` /
`warps` table takes precedence over landmarks, and landmarks over detection.

**A Z stack plane by plane** (`axis: z`). A stack acquired plane by plane
jitters between its planes; with no time axis there was nothing for Align to
do. Now the planes are the slices: each is registered against the reference
plane (or the mean of a slab, or the plane before), the comparison made on the
stack summed over its frames when it has them, and each plane moved in every
frame. `auto` (the default) is `t` when the item has time and `z` otherwise, so
`{}` on a Z stack without time aligns its planes; the dialog opens on the
planes. Photon data with planes is aligned the same ways *(2.2.0, 0.9.116; until
then it was refused)*: a photon's frame counter holds its frame and its plane,
so each frame's (or plane's) image is gathered from its photons and every photon
moves by its slice's shift. `axis_z` in the result says which was done.

**Whole volumes** (`volume: true`, `max_shift_z`). A Z stack over time — a
volume imaged repeatedly — drifts in z as well as x and y. Each frame's whole
volume is registered onto the reference volume (frame `ref_index`, the mean of
a slab, or the reference item's) by 3-D phase correlation, and the shift is
applied as whole voxels: the planes move by `tz`, the seventh entry of the warp
table's rows. Translation only; the x-y region of interest restricts the
comparison. Off, the frames are aligned by their z projections as before. The
result reports `max_abs_dz_planes`. On photon data *(2.2.0, 0.9.116)* the
volumes are each frame's photon counts per voxel, the decay summed out — the
photons are never put on an image grid — and every photon moves by whole
voxels, its plane included, its arrival time untouched; one moved off the stack
is dropped (`wrap` off). The dialog offers *3-D* on photon data too, and its
preview reads the photons. With *3-D* ticked the *Shift per slice* plot draws
**dz** too — the frame's z shift in whole planes, a violet third curve beside
dx and dy, with its own legend entry — and the readout under the canvas gives
the current frame's whole shift, `shift (dx,dy,dz)` *(0.9.117, Kai 2026-11-23)*.

**The dialog.** The *Model* box under the algorithm chooses the transform the
ECC refines and landmarks are solved with; the canvas shows the current slice
through its whole warp (the blend goes grey when a rotated slice is straight)
and the readout gives the rotation and scale beside the NCC. *Reference:
Another item…* lists the items of the session with this item's size and takes
its frame (or its mean). The *Landmarks* box collects pairs on the *Reference*
and *Current* views and solves them for every slice or this one. A Z stack
without time opens on its planes; a Z stack over time offers *3-D*. *Save* and
*Load* exchange a file of shifts as before, and a file of whole warps when any
slice rotates, scales or moves in z. A nudge moves the content by whole pixels
whatever the model, and in-between slices interpolate a model warp in its
parts (rotation, scale, shear, the shift at the centre), so halfway between
two rotations is a rotation.

## Jumps, bad frames and the uncovered band *(2.1.0, increment 149)*

Measured on an in-vivo resonant movie (MUnit_1: 256² px of 0.23 µm, 1 860 frames
of 16 ms, Align ecc): against **frame 0** (the bare step's default reference)
on the reference channel, 40 frames departed 4–65 px from their neighbours'
shift — 24 of them **false peaks** (NCC 0.06–0.26 at their own shift, 0.21–0.39
at their neighbours'), 12 right frames among wrong neighbours, 4 within 5 px;
the largest shift 50 × 34 px. Against the mean image there were none (the
largest shift 3 × 2 px). Zero-padded, the false peaks put a dip in every trace
downstream: the user's binned movie had 22 frames with 8–34 % of their pixels
at exactly 0, and Detrend's whole-frame rule did not catch them (a jump moves
the content; only the zero band falls under its running median).

- **`repair_jumps`** (on by default): a slice whose shift lies more than
  `jump_px` (4 px) from the **shift track** — the median shift of the ±15
  slices around it, so a run of a dozen wrong slices is still a minority of
  its window — is tried at its ±3 neighbours' warps, at the warp of the
  nearest slice on each side that does not jump (the good side of a run), and
  (when all are shifts) at the track's shift and the record's median shift; it
  takes the one that fits best when it beats its own by more than 0.05 in NCC.
  Each repaired slice is then placed once more among its candidates as they
  stand at the end (its neighbours mended, the track recomputed without the
  run): mended from a run's good side it could sit a few pixels off.
  The judge is the record's **aligned mean** (every slice placed by its warp,
  the jumps left out) — not the detection's reference, since a single
  reference frame that misled the detector would judge it too. On MUnit_1
  against frame 0 every false peak was mended at any alignment channel (on the
  reference channel 34 frames, the sum of the channels 38, the functional
  channel 31), leaving no frame more than 4 px from its neighbours but one on
  the functional channel, and no frame wiped; on synthetic records runs of up
  to 12 wrong slices are mended in full (13–14 in part). A slice the image
  really followed — a jerk, a step, an oscillation, a fast drift — fits best
  at its own shift and keeps it. Detection against a fixed reference (a slice,
  a slab, the mean, another item); not `previous` (its warps compose),
  `volume`, a table you give, or landmarks. The dialog's *Repair jumps* tick
  does the same to its table after *Detect all* and marks the repaired slices
  in orange on its quality plot; Apply sends the mended table.
- **`bad_frames`**: a frame that fits the record at no shift — smeared by
  motion within it, out of the plane, a blank — is written **missing** (`nan`,
  the default: every pixel of every channel NaN) or kept and named (`keep`).
  It is judged on **structure** (each frame minus its 9 × 9 local mean): an
  event or a change of brightness over many pixels is not a bad frame (a
  bright, wide event where the scene is flat read NCC 0.36 against a median
  0.99 on the plain images, the cut 0.50, and was wiped by the first version).
  The judge is the aligned mean structure of the frames that do not jump: a
  run of wrong entries at one warp put a ghost of the scene into a mean of
  every frame, and fitted it (seven of twenty went unnamed). A frame whose
  structure is under the record's median NCC minus 6 robust SDs and under half
  the median, at its own warp and at every warp the repair would try for it,
  is bad. A frame that fits at one of those warps but not at its own is a **wrong
  entry** of the table — a table you gave, or a detection with `repair_jumps`
  off: applied as it stands and named (`frames_off_table`). So is any entry
  the repair would move (it is tried on a copy of such a table): the cut alone
  cannot see one on a record whose frames fit loosely — MUnit_1 against frame
  0 with the repair off has a structure NCC median of 0.23 and a robust SD of
  0.05, so the cut lies below 0; its 34 false peaks, at 0.00–0.02, are named
  this way. Along time, whatever made the table; 8
  frames or more. **Photon data cannot hold a missing frame**: its photons are
  dropped, an *empty* frame that a reader of counts sees as 0 — use `keep` on
  photon data if that matters.
- **`pad`**: with `wrap` off, the band a shift leaves uncovered is missing
  (`nan`, the default; with a bilinear apply a pixel whose footprint leaves the
  image too) or 0 (`zero`, the output before 2.1.0). A binned movie then holds
  more NaN at its edge (MUnit_1's 4 × 4 bin: 4.2 % of its samples, 1.8 % with
  the zero band — Bin's default sum makes a block with one missing pixel
  missing; `nansum` / `nanmean` keep the covered part).

Missing samples are what the rest of the chain reads as missing: the template
detectors (Eventfinder, Eventfinder2D, PeakDetect) bridge them with each
trace's own noise and place no row on one, the matched method reads them as z
0, EventExtract, the review, PSLocalisation and PSDiffusion2D leave them out.
On photon data the frames are read through the table's frame index (the check
reads every frame twice more; a scan of every photon per frame had cost 50 s
on 16 M photons over 800 frames). The note names the repaired, bad and
off-table frames; the result carries `frames_repaired`, `frames_bad` (−1 when
not judged), `frames_off_table` and `ncc_median`.

## At a glance

**What it is for.** Align corrects drift across the frames of a series — and (2.0.0) registers beyond drift: a rotation and a scale refined by the ECC, a series onto another item, a warp fitted to landmark pairs, the planes of a Z stack against each other, whole volumes in x, y and z. It measures each frame against a reference, fits the pairs, or applies a table given to it, and moves every channel by the same amount. It works on dense images and on photon data (the translation part).

**When to use it — and when not.** Use it on a series whose structure moves between frames, or on a Z stack whose planes jitter (2.0.0: an item with planes and no time is accepted and aligned plane by plane). A point table is not accepted; bin it to a grid first with BinToGrid. On photon data only whole-pixel translation applies: `apply: interp` is ignored there without a message, the rotation / scale of a warp is left out (the note says so), and the rounded translation is applied. An unknown `detector` name is refused, naming the five (`ecc`, `phase`, `xcorr`, `mutual_info`, `gradient`). AutoAlign, the earlier FFT-only whole-pixel operation that Align generalises, was retired into it in 0.2.173 (increment 90): `{}` aligns every frame onto frame 0 as AutoAlign did (its `ref_frame` is `ref_index` here), the result says how many frames moved and by how much (note and `root|result|Align|…`), and a reference frame the item has not is refused. A macro step still naming AutoAlign is refused with that said.

**Choosing the parameters.** Keep `detector: ecc` unless the contrast changes between frames, which is what `mutual_info` is for. Set `align_channel` to the channel whose structure does not change with activity: the morphology channel, not the functional one. `reference` is `fixed` with `ref_index` (`-1` for the mean image; an index beyond the last frame is refused — until 0.2.173 it was read as frame 0), or `previous` for slow continuous drift. `ref_range: [lo, hi]` is also read, although it is not in the parameter table: with `reference: fixed` it makes the reference the mean of frames `lo` to `hi` and takes precedence over `ref_index`. `roi_x` and `roi_y` restrict detection to a stable region. 2.0.0: `mode` past `translation` only with `ecc` (or landmarks); `reference: item` with `ref_item_name` in a batch; `axis` and `volume` for Z stacks, as *Beyond drift* above. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** A new item of the same size, named with `_aligned`. Its provenance holds the warp table, one row per frame (plane), with the sub-pixel shift the detector measured — and the model's terms, and a seventh entry for the z shift of the volume mode. A translation is applied as whole pixels, so every output pixel is one of the input's pixels; a model past translation resamples (image data). `phase` is biased towards zero shift on noisy frames. The result's `max_abs_rotation_deg`, `max_scale_dev`, `max_abs_dz_planes`, `axis_z` and `landmark_rms_px` say what 2.0.0 did.

**Pixels that are no number** (a dF/F or Detrend result, the margin of a result restricted to a region; 1.1.4). The
comparison leaves out the edge rows and columns that are no number in either frame, and fills what is left from the
neighbours, nearest first, so a hole continues what surrounds it. The warp is applied to the data as it is: those pixels
stay no number and move with the frame. The result's note says how many frames were measured so; check their shifts,
or set the comparison region (`roi_x`, `roi_y`) to where every frame has a value. Before 1.1.4 such a frame's shift was
no number — the frame stayed where it was (Linux) or was emptied (Windows) — and a NaN region that stays put in every
frame is still the hardest case: an isolated pixel or a hole is filled smoothly, but a restricted region whose edge is
not a straight row or column leaves a soft edge in the same place in every frame.

## Batch parameters

```json
{ "detector": "ecc", "reference": "fixed", "ref_index": 0,
  "align_channel": -1, "mode": "translation", "apply": "integer",
  "wrap": false, "max_shift": 50,
  "roi_x": [0, -1], "roi_y": [0, -1], "shifts": [] }
```

`ref_index: -1` uses the mean image as reference; `reference: "previous"` aligns
each slice to the one before (better for slow continuous drift, worse for noise
accumulation). `roi_x` / `roi_y` are inclusive pixel ranges whose high end
below 0 runs to the edge: `[0, -1]` is the whole image; `[0, 0]` is one pixel,
too small to compare, and no frame moves.

2.0.0, beyond drift:

```json
{ "detector": "ecc", "mode": "rigid" }
{ "reference": "item", "ref_item_name": "session_a", "ref_index": -1, "mode": "similarity" }
{ "landmarks": [[12, 10, 14.2, 9.1], [80, 14, 81.9, 15.6], [70, 66, 69.3, 67.0]], "mode": "affine" }
{ "axis": "z" }
{ "volume": true, "max_shift_z": 4 }
```

2.1.0, the quality of the table (the defaults shown):

```json
{ "repair_jumps": true, "jump_px": 4, "bad_frames": "nan", "pad": "nan" }
```

<!-- examples:begin Align -->
## Worked examples on the template data kit: Align

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f20_images.fimas`, item `shifted_frames`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

```json
{}
```

frames displaced by whole pixels (up to 3 in x and in y) are brought back onto frame 0: five of the six move, and the result says by how much. It returns: the result's `frames_moved` = 5; the result's `max_abs_dx_px` = 3; the result's `max_abs_dy_px` = 3.

**`f20_images.fimas`, item `shifted_frames`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

A chain, each step on the first output of the one before:

1. `Align` `{}`
2. `ImEntropy` `{"method":"levels"}`

and the aligned movie is as ordered as one frame of it. It returns: the number of items it gives = 1.

**`f23_registration.fimas`, item `rotated_series`** (a textured series rotated and shifted frame by frame, two sessions one of which is the other under a similarity (with landmark pairs), a Z stack whose planes are jittered by whole pixels, and a volume drifting in x, y and z over time - every motion known)

```json
{"mode":"rigid"}
```

the rotated series straightened: the ecc detector refines a rotation about the centre and a translation for every frame; the largest rotation is frame 2's 4 degrees. It returns: the result's `max_abs_rotation_deg` = 4 (within 0.3); the result's `frames_moved` = 5; the result's `max_scale_dev` = 0 (within 1e-06).

**`f23_registration.fimas`, item `session_b`** (a textured series rotated and shifted frame by frame, two sessions one of which is the other under a similarity (with landmark pairs), a Z stack whose planes are jittered by whole pixels, and a volume drifting in x, y and z over time - every motion known)

```json
{"reference":"item","ref_item_name":"session_a","mode":"similarity"}
```

session B registered onto session A, another item: every frame of B takes the similarity that maps it onto A's first frame - a rotation of 4 degrees and a scale of 1.03. It returns: the result's `frames_moved` = 3; the result's `max_abs_rotation_deg` = 4 (within 0.3); the result's `max_scale_dev` = 0.03 (within 0.006); the result's `ref_frame` = -3.

**`f23_registration.fimas`, item `session_b`** (a textured series rotated and shifted frame by frame, two sessions one of which is the other under a similarity (with landmark pairs), a Z stack whose planes are jittered by whole pixels, and a volume drifting in x, y and z over time - every motion known)

```json
{"mode":"similarity","landmarks":[[12,10,10.905,14.740],[80,14,81.061,13.964],[70,66,74.523,68.112],[20,60,22.717,65.539]]}
```

the same registration from four landmark pairs (the same places on A and on B): the similarity fitted to them, to a thousandth of a pixel, applied to every frame of B. It returns: the result's `landmark_rms_px` = 0 (within 0.01); the result's `max_abs_rotation_deg` = 4 (within 0.02); the result's `frames_moved` = 3.

**`f23_registration.fimas`, item `jittered_stack`** (a textured series rotated and shifted frame by frame, two sessions one of which is the other under a similarity (with landmark pairs), a Z stack whose planes are jittered by whole pixels, and a volume drifting in x, y and z over time - every motion known)

```json
{}
```

a Z stack without time is aligned plane by plane (axis z): the seven jittered planes back onto plane 0. It returns: the result's `axis_z` = 1; the result's `frames_moved` = 7; the result's `max_abs_dx_px` = 3; the result's `max_abs_dy_px` = 3.

**`f23_registration.fimas`, item `drifting_volume`** (a textured series rotated and shifted frame by frame, two sessions one of which is the other under a similarity (with landmark pairs), a Z stack whose planes are jittered by whole pixels, and a volume drifting in x, y and z over time - every motion known)

```json
{"volume":true}
```

a stack over time, each frame's volume against frame 0's: a shift in x, y and z. It returns: the result's `frames_moved` = 2; the result's `max_abs_dz_planes` = 2; the result's `max_abs_dx_px` = 3; the result's `max_abs_dy_px` = 2.

<!-- examples:end Align -->










<!-- parameters:begin Align -->
## Parameter reference: Align 2.2.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `align_channel` | integer | `-1` |  | Channel used to detect drift (-1 = sum over channels) |
| `apply` | string | `"integer"` | `integer`, `interp` | integer (SPC-safe, the translation rounded) or bilinear interp (ND only); a model past translation is applied by interp on ND whatever this says (the note says so) |
| `axis` | string | `"auto"` | `auto`, `t`, `z` | The stack axis: the frames (t) or the planes of a Z stack (z: plane against plane, a stack without time); auto = t when the item has time, else z |
| `bad_frames` | string | `"nan"` | `nan`, `keep` | A frame that fits the record at no shift (its structure's NCC against the aligned mean structure of the frames that do not jump, at its own warp and at every warp the repair would try, under the record's median minus 6 robust SDs and under half the median: smeared by motion, out of the plane, blank): nan = written missing (NaN; photon data: its photons dropped, an empty frame), keep = kept and named in the note. Along time; a frame that fits at another warp is a wrong table entry, named, not bad |
| `detector` | string | `"ecc"` | `phase`, `xcorr`, `mutual_info`, `gradient`, `ecc` | Auto-estimate algorithm: ecc (default since 1.1.0) = phase correlation refined to sub-pixel by ECC; phase = integer-biased toward zero shift on noisy frames |
| `jump_px` | number | `4` |  | repair_jumps: how far (px, the shift at the image centre) a slice must lie from the shift track (the median shift of the +-15 slices around it) to be tried at its neighbours' and the track's |
| `landmarks` | array | none |  | Pairs [x_ref, y_ref, x_mov, y_mov] (px): the same places on the reference and on the moving image; the warp that fits them (the model of `mode`, or the richest the pairs allow: 1 pair a translation, 2 a rigid / similarity, 3 an affine) is applied to every slice |
| `max_shift` | integer | `50` |  | Reject auto shifts beyond this many pixels |
| `max_shift_z` | integer | `8` |  | volume: reject z shifts beyond this many planes |
| `mode` | string | `"translation"` | `translation`, `rigid`, `similarity`, `affine` | Transform model: translation; rigid (a rotation about the centre and a translation), similarity (plus one scale) and affine (the full 2 x 2) are refined by the ecc detector from its translation, fitted to landmarks, or read from a warps table - the other detectors give a translation whatever the model |
| `pad` | string | `"nan"` | `nan`, `zero` | With wrap off, what the band a shift leaves uncovered holds: nan = missing (every reader of a movie leaves a NaN sample out), zero = 0 (the output before 2.1.0). Image data; photons that leave the frame are dropped either way |
| `pyramid_levels` | integer | `0` |  | Coarse-to-fine depth for mutual_info/ecc (0 = auto) |
| `ref_index` | integer | `0` |  | Fixed reference slice index (-1 = mean image); with reference item, that item's slice |
| `ref_item` | integer | `0` |  | reference item: the item's id in this session (0 = look it up by ref_item_name) |
| `ref_item_name` | string | `""` |  | reference item: the item's name (the first of that name), for a batch or a recipe replayed in another session |
| `reference` | string | `"fixed"` | `fixed`, `previous`, `item` | Reference: a fixed slice / the mean of the item, the previous slice (incremental), or ANOTHER ITEM (ref_item / ref_item_name, its slice ref_index or its mean): a session onto a session, a channel onto a channel |
| `repair_jumps` | boolean | `true` |  | Mend a jump: a slice whose detected shift lies more than jump_px from the shift track (the median of the +-15 slices around) and fits the record's aligned mean worse than at a neighbour's, the nearest non-jumping slice's or the track's shift (a false peak) takes the best of those. Detection against a fixed reference (a slice, a slab, the mean, another item); the note names the slices |
| `roi_x` | array of integer | none |  | X ROI lo,hi for detection |
| `roi_y` | array of integer | none |  | Y ROI lo,hi for detection |
| `shifts` | array | none |  | Explicit per-slice [dx,dy] table (manual) |
| `smooth_sigma` | number | `1.0` |  | Gaussian smoothing of the response before peak-finding (0 = off) |
| `volume` | boolean | `false` |  | A Z stack over time: each frame's whole volume against the reference's by 3-D phase correlation - a shift in x, y AND z (planes), applied as whole voxels |
| `warps` | array | none |  | Explicit per-slice [a,b,tx,c,d,ty] table (manual); a seventh entry tz is a shift in planes (volume) |
| `wrap` | boolean | `false` |  | Out-of-range: wrap-around (true) or zero-pad/discard (false) |
<!-- parameters:end Align -->

<!-- speed:begin Align -->
## Speed and threads

**Uses every compute thread** — the search for each frame's shift, the check of the frames against the record's aligned mean (2.1.0) and moving the frames are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: the drift of a 512 × 512 × 100 movie, found and applied: 4.60 s on one thread, 0.80 s on 14 (5.7×). On a workstation with 16 cores (32 hardware threads): 4.41 s on one thread, 0.40 s on 32 (11×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Align -->

## Design & implementation

*(v2.2.1, FIMAS 0.9.140 (162he-f; the review of 162he-c, L-1): the aligned image records its own axes' steps in its Metadata rows (it copied its input's record, a stale one too - a movie binned along frames before 0.9.136); no pixel and no axis moves; FIMAS 0.9.122 (162g), the operation unchanged: photon data that are a view of another item's (a Flip's or a Shift's new item) are read through one copy made at the start of the run, with its frame index — the view has none, and each frame would have scanned every photon; FIMAS 0.9.117 (162e), the operation unchanged: the dialog's shift plot draws dz with *3-D* on, its legend and readout too (`AlignTraceView::set_show_dz`, `AlignDialog::sync_dz_display`); **v2.2.0, 162d (0.9.116; Kai, 2026-11-23: his SPC photon Z stacks over time had no 3-D alignment): photon data with a Z axis is aligned along `t`, along `z` and as whole volumes - the frames' or planes' images and the frames' volumes gathered from the photons of each raw frame counter `t * nZ + z` (`spc_intensity_slice`, `spc_intensity_volume`; `add_counter_photons` the one gather, through the table's frame index), each photon moved by its slice's whole-voxel shift, its plane by `tz` (out(z) = src(z + dz), as `apply_warp_nd`); until 2.1.1 refused (increment 67). Tests: `AlignOp162d.*` - a drifting photon stack and the same counts as an image give the same shifts and every voxel's count equal (volume, along t, along z); `KitSweep.AlignmentTakesAPhotonZStackAsItsImage` on the kit's photon Z stacks. Image data and photon data without Z: no change**; v2.1.1, increment 149b: the intensity images detection reads (`nd_intensity_frame` / `_volume` / `_plane`) leave a missing sample out — a pixel with nothing measured is missing (the matcher fills it from its neighbours), a partly measured one is scaled to its full count (the image's level is what a match compares; one missing frame made every pixel of a z-alignment plane image NaN); the volume reference averages each voxel's measured frames; the dialog's display ceiling reads the measured pixels; v2.1.0, increment 149: jumps repaired against the record's aligned mean, bad
frames and the uncovered band written missing — Kai's ruling of 2026-11-02;
v2.0.0, increment 98: registration beyond drift — the ECC refines a rigid /
similarity / affine model, another item as the reference, landmarks, a Z stack
plane by plane, whole volumes in x, y and z; v1.2.0, increment 90: AutoAlign
retired into it; v1.1.0, increment 58: the default detector `ecc`; v1.0.0 —
first manual pass; the op predates it)*

- Irreversible; the per-slice warp table is written into the output provenance,
  so an alignment can be inspected after the fact.
- Data types: **ND**; **SPC** for integer translation.
- AutoAlign, the earlier FFT-only operation, is retired into this one (0.2.173).
- 2.0.0's engine is in `align_common` (`detect` takes the model; `ncc_warp`,
  `warp_from_landmarks`, `nd_intensity_plane`, `nd_intensity_volume`,
  `detect3d`; `Warp::about` / `decompose` / `inverse` / `then`, `Warp::tz`;
  `apply_warp_nd` moves planes by `tz` and writes one plane with `z_only`).
  The kit's `f23_registration` entry (a rotated series, two sessions, a
  jittered stack, a drifting volume) carries the recipes.
- 2.1.0 (`align_common`): `structure_of` (the 9 × 9 local mean taken off,
  summed-area tables, NaN-aware), `aligned_mean` (each slice — or its
  structure — placed by its warp's translation at the centre, whole pixels,
  summed per worker), the shift track (the true median of the ±15 slices
  around; the mean of the two middle values for an even count — the upper one
  let a run of identical false peaks be its own median, the review's H1),
  `repair_jumps` (each jump's candidates — the ±3 neighbours', the nearest
  non-jumping slice's either side, the track's and the record's median shift —
  scored by `ncc_warp` against the aligned mean of the slices that do not
  jump, the jumps in parallel; a final placement of the repaired slices among
  their end-state candidates), `jump_slices` (the jumps by the track),
  `slice_ncc` and `bad_slices` on structure against the aligned mean of the
  frames that do not jump (median − 6 × 1.4826 MAD and half the median),
  confirmed by `confirm_bad_slices` at the same candidates, and — with the repair
  off or a table given — `repair_jumps` tried on a copy, its moves named off the
  table; `spc_intensity_frame` reads a
  frame through the table's frame index when it has one; `apply_warp_nd`
  takes the pad value. The source is made F32 once and shared by the
  detection, the check and the apply (it was materialised twice). Cost on
  MUnit_1 (1 860 frames of 256²): two passes over the alignment channel's
  frames for the judge and the check, beside a detection that reads each frame
  against the reference by ECC. Tests: `AlignJumps.*` in `test_align` (a false
  peak mended, a real jerk kept, runs of three and of eight identical false
  peaks mended, a good frame among wrong neighbours not wiped and the run named
  off the table — scattered, and at one warp — an event frame not bad, a noise
  frame written missing and kept, a wrong entry named on a loose record, the
  uncovered band NaN and 0); the new ones fail on the first version of 2.1.0.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: all detectors and modes; `apply: "interp"` and a model past
  `translation` (`rigid`, `similarity`, `affine`) are ND-only (they
  resample); `axis: z` and `volume` are ND-only (2.0.0).
- SPC: photon-safe with `translation` + `integer` — the warp moves
  photon coordinates, counts are never interpolated; `wrap: false`
  discards photons leaving the frame. `interp` and affine terms are not
  refused on SPC: the translation part alone is applied, rounded. Auto-detection runs on the binned
  intensity, application is event-native (test_align:
  SpcAutoAlignCancelsKnownDrift, SpcManualShiftMatchesNdConvention).
- Scatter: not accepted. Stated position: align the binned grid
  (Points → Grid first); a row-native path (apply the shift table to
  point coordinates) is a possible §3.6+ addition if a localisation
  drift-correction use case lands — raise it when needed.

**Batch:** auto `{"detector":"ecc","reference":"fixed","align_channel":1}`; replay a
GUI decision via the explicit `"shifts"` table. An empty `"shifts": []` or
`"warps": []` is no table: the shifts are measured (1.1.1, increment 71 — the
Batch window wrote both for the boxes left empty, so its untouched Align step
applied "the table", nothing, instead of aligning). A table in
which every entry leaves its frame where it is — all shifts zero, every warp
the identity — is a step with nothing to do (1.1.3, increment 76): no item is
made, the reason is given, and a batch passes the file on with a warning. The
dialog comes up with such a table, so Apply before *Auto 1* / *Auto all* (or before a shift
is entered) says so instead of saving an `_aligned` copy of the input. Shifts
that were MEASURED and came out zero still give their result: that no frame
moved is a finding, and the result's note says it.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
