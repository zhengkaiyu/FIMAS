# Reconstruction of a tubular structure (Reconstruct)

*Operation `Reconstruct` 1.0.0 (Stage 3 increment 97, 2026-10-16): the
morphology family's tracer — Kai (2026-10-15): "autoreconstruct cell from z
stack"; (2026-10-16): "the marching front algorithm … could be really useful
for bloodvessel 3D reconstruction from zstacks."*

**What it does.** Turns a vessel network, a cell's processes — any tubular
structure brighter (or darker) than its ground — in an image or a z stack
into its **centreline tree**: a mask from the image (smoothed, thresholded;
holes filled or not, an opening), the connected piece the **root** is in,
and from the root the **marching front** through it with the centre of every
tube running fastest; from the farthest point the front reached that no
branch yet covers, the path of steepest descent back to the tree is a
branch's centreline, with the distance to the wall as its **radius** at every
point; spurs shorter than their bar are pruned. Every branch has its length,
chord, tortuosity, radii, volume, surface, order and parent; every voxel of
the structure knows its branch; a loop (vessels anastomosing) is traced from
both sides and reported as a **touching pair**.

## At a glance

**What it is for.** Vessel networks in a stack (the branch lengths, radii and
tortuosity, the branch points, the loops), a filled neuron's dendritic tree
from its soma (the orders, the lengths per order), capillaries or neurites in
a 2-D image or a projection; and the per-branch label volume later counts
(spines, boutons) build on.

**When to use it — and when not.** A connected tubular structure — this. A
field of separate round objects to count and size is `Segment`. A structure
in several pieces not joined in the mask (a vessel out of the stack and back)
is traced one piece at a time: the piece the root is in; the note counts the
others. Thin tubes in a stack need to be at least two or three voxels across
in every direction (planes included) to carry a centreline; bin or
interpolate first otherwise.

**Choosing the parameters.** Start with the defaults — Otsu, the tubeness
on, the root found by itself — and read the live tint in the dialog: the
piece in colour is what will be traced (on a stack, as one plane shows it at
that plane's own level: the trace takes one level from the whole stack).
Noise breaking a tube: `smooth` 1–2
px (or `open_radius` 1, under the thinnest tube's radius). A dark lumen in a
stained wall: `fill_holes`. The tubes a small part of the field: `threshold:
noise` with `noise_k` 4. Then the **root**: a click in the pane on the soma
or the feeding vessel's end (every branch's order and parent are read from
it); auto is the widest place of the largest piece — the thickest vessel, the
soma. A short real branch pruned as a spur: `min_branch` by hand (the auto
bar is four radii). Paths cutting inside the corners: `speed_power` 2 (the
default; 1 lets them cut more).

**What you get, and how to read it.** `<name>_branches`, one row per branch:
`length` and `chord` (µm; `tortuosity` = length / chord), `radius_mean / min
/ max` (µm; the distance to the wall, to half a voxel), `volume` (µm³, Σ π r²
ds) and `surface` (µm², Σ 2 π r ds), `order` (0 at the root, +1 per branch
point), `parent` (0 = at the root), `n_children` (2 or more: it ends at a
branch point), `terminal` (1: at a tip), `touches` (another branch whose tube
meets this one's away from their junction — a loop; 0 = none) and
`touch_gap`. `<name>_centreline`, one row per point (`branch`, `k`, `s` µm
along the branch, `radius`). `<name>_tree` (U32): the branch every voxel
belongs to, with the branches as polyline ROIs on it. The counts are under
`root|result|Reconstruct|…` and in the note.

**What to expect of the numbers.** A minimal path cuts the inside of a
corner: a branch point or a bend sits up to a radius or two inside it, and
the two branches meeting there are shorter or longer by as much — their sum
is not (on the kit's network every branch is within 10 % + two radii of its
truth; in the stack the branches sum to 104 µm of the network's 112, 107
with the 3 µm gap the loop is left open by). A loop is left open where the two fronts
met (the `touches` pair says which two branches; the gap between their ends
is a few voxels). The radius is read from the distance map, to half a voxel;
on thin tubes in a stack whose planes are far apart it reads 10–20 % low.

## The dialog

**Opening it.** Select an image, a movie or a stack and choose **Analyser ▸
Morphology ▸ Reconstruct…**.

**The live view.** The pane shows the image with the **mask** the current
settings make tinted on it — the plane on screen (the root's plane when one
is given, else the middle one; a movie's chosen frame) — the piece the root
is in in colour and the other pieces grey, the root as a marker; the box
beside the parameters counts the piece, the pieces and the threshold. Every
control re-tints at once, so the threshold and the root are judged by eye
before the tree is traced.

**The controls.** *Channel* (summed, or one), *Frame* (a movie). *Smooth*.
*Threshold*: Otsu, a level, the noise floor with its *k*; *dark tubes*; *fill
holes* (off by default — in a 2-D image the background a loop encloses would
be filled too); *Opening*. *The root*: found by itself, or **Pick in the
pane** (a click; on a stack the plane where the mask is widest there, or
typed). *The tree*: *Spurs under* (0 = auto, four radii), *tubeness*, *Speed
power*. A region drawn in the pane (or chosen in its list) restricts the
trace to it.

**Calculate / Apply.** **Calculate** traces the tree and puts `_tree` in the
pane with every branch drawn and labelled on it (its selector offers the two
tables too); the box lists the branches (parent, order, length, radius,
tortuosity; the loops marked ↔). **Apply** saves the three under the item. A
change of settings after Calculate shows only in the live line under the
parameters (switching on **Pick in the pane** goes back to the image): the
pane and the box keep the tree until the next Calculate.

<!-- examples:begin Reconstruct -->
## Worked examples on the template data kit: Reconstruct

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f22_vessels.fimas`, item `vessel_stack`** (a vessel network of known geometry in a z stack - a trunk, two daughters, a granddaughter and an anastomosis closing one loop - and its maximum projection)

```json
{"root_x":12,"root_y":56,"root_z":12}
```

the stack from A: five branches (A-B, B-C, B-D on through half the loop, C-E, C-half the loop), two branch points, three tips, the loop as one touching pair; the three outputs. It returns: the result's `n_branches` = 5; the result's `n_branch_points` = 2; the result's `n_terminals` = 3; the result's `n_touches` = 1; the result's `total_length` = 104 (within 12); the number of items it gives = 3.

**`f22_vessels.fimas`, item `vessel_plane`** (a vessel network of known geometry in a z stack - a trunk, two daughters, a granddaughter and an anastomosis closing one loop - and its maximum projection)

```json
{}
```

the projection with the root found by itself (the widest place, in the trunk): the same five branches. It returns: the result's `n_branches` = 5; the result's `n_touches` = 1.

**`f24_neurites.fimas`, item `dendrite_plane`** (a dendrite with six spines of known neck length, neck radius and head radius (and one real side branch), as an image and as a z stack; an axon with four boutons of known radius 4 um apart)

```json
{"root_x":12,"root_y":50}
```

Reconstruct alone on the dendrite: the shaft (split where the side branch leaves it) and the side branch - three branches, the spines pruned as spurs. It returns: the result's `n_branches` = 3; the result's `n_branch_points` = 1.

<!-- examples:end Reconstruct -->

<!-- parameters:begin Reconstruct -->
## Parameter reference: Reconstruct 1.0.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | integer | `-1` |  | The channel traced: -1 = the channels summed, else the index |
| `fill_holes` | boolean | `false` |  | Background enclosed by the mask becomes part of it (a vessel's dark lumen is part of the vessel). Off by default: in a 2-D image the background a loop of vessels encloses would be filled too |
| `frame` | integer | `0` |  | A movie: the frame traced (one tree per run) |
| `invert` | boolean | `false` |  | Dark tubes on a bright ground: inside = below the threshold (the tubeness looks for dark ridges too) |
| `level` | number | `0` |  | threshold absolute: a voxel is inside when its value is >= level (<= level with invert) |
| `min_branch` | number | `0` |  | A terminal branch shorter than this (um; px when the item has no pixel scale) is a spur - an end-cap beyond a junction, a bump on the wall - and is pruned; 0 = auto: four times the radius of the tube it leaves |
| `noise_k` | number | `3` |  | threshold noise: how many robust SDs (1.4826 x MAD) above the median |
| `open_radius` | number | `0` |  | A binary opening of this radius (px): removes specks and necks narrower than 2 x radius; 0 = none |
| `rois` | array | none |  | Optional region ROI(s) on the x-y plane: only the voxels inside are traced |
| `root_x` | number | `-1` |  | The root's x (px; with root_y, both or neither): where the tree starts - the soma, the feeding vessel. < 0 = auto: the widest place of the largest connected piece |
| `root_y` | number | `-1` |  | The root's y (px) |
| `root_z` | number | `-1` |  | The root's plane (a stack); < 0 with root_x / root_y given = the plane where the mask is widest at that x, y |
| `smooth` | number | `0` |  | Gaussian smoothing before the threshold, sigma in pixels (in Z: sigma / (dz/dx) planes); 0 = none |
| `speed_power` | number | `2` |  | The front's speed is (the distance to the wall)^power: the centre runs fastest, and the steeper the power the less a path cuts the inside of a corner; 0 = one speed everywhere |
| `threshold` | string | `"otsu"` | `otsu`, `absolute`, `noise` | otsu = the level that best splits the histogram in two; absolute = `level`; noise = the background median + noise_k x its robust SD - one level for the image or the whole stack |
| `tubeness` | boolean | `true` |  | Multiply the speed by (1 + Frangi's tubeness) so the front runs along tubes rather than across blobs; the scales tried follow the mask's radii |
<!-- parameters:end Reconstruct -->

<!-- speed:begin Reconstruct -->
## Speed and threads

**Uses the threads for part of its work** — the smoothing and the tubeness are shared among the threads; the distance transform, the marching front and the tracing run on one core.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 256 × 256 × 32 stack: 1.69 s on one thread, 0.48 s on 14 (3.5×). On a workstation with 16 cores (32 hardware threads): 1.53 s on one thread, 0.40 s on 32 (3.8×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Reconstruct -->

**A missing sample** *(1.0.1)*: the tubeness reads a missing neighbour as the centre voxel, as at the image's edge — a gap no longer draws a false ridge along each side. The mask still counts a missing voxel as background (a gap across a branch splits it).

## Design & implementation

*(1.0.1 (149b2): the tubeness reads a missing neighbour as the centre; 0.9.109 (160e, the review of 160d; the operation unchanged): the dialog no longer crashes after *Calculate* then *Apply — update tree*, or a second *Calculate*: the tree's branches drawn on the pane were the preview's regions, held by the pane after the preview was freed. Every version to 0.9.108 (0.9.108's notes said its crash was gone: one route into it was); 0.9.110 (160f, the review of 160e; the operation unchanged): the input's regions are drawn on the pane again and can be picked there - 0.9.109's crash fix let go of the preview's regions with nothing in their place - and they follow a region drawn, moved or deleted in the viewer (a deleted one stayed in the pane as a freed pointer, every version to 0.9.109))*

**Where the code is.** `math/trace.{h,cpp}` is the engine, on the same `Grid`
as `math/segment.h` and the marching front of `math/fast_marching.h`:
`tubeness` (Frangi's measure at several scales: the scale-normalised Hessian
by central differences with the plane spacing, `seg::eig3_sym` in 3-D, the
2-D closed form; the best scale per voxel) and `trace_network`: the distance
to the wall (`seg::distance_to_background`), the speed (distance^power ×
(1 + tubeness)), the front from the root (`fmm::fast_march`, second order;
the root auto = the voxel farthest from the wall), then the branches — from
the farthest voxel the front reached that is not yet COVERED, the steepest
descent on the arrival time back to the tree (joining it on adjacency; a
path deep inside an already-traced tube joins its nearest voxel; a step with
no earlier neighbour looks two voxels out, since the discrete arrival is not
quite monotone beside a root at a tube's end), every traced branch covering
the tube around it (a ball of 1.5 × the local medial distance + 1.5 at each
point, so an end-cap's slow rim never starts a branch of its own), the end
trimmed back to where the radius holds (the cap); a junction splits the
parent; the leaf shortest against its bar is pruned first (auto: four times
the larger of the radius at its base and its parent's mean, at least 3 px; the earliest among
equals) until every leaf clears it, a parent left with one child merging with
it (`prune_spurs`: the leaves on a queue keyed by their ratio, re-keyed when a
merge re-measures a chain — 0.9.5); the positions
re-centred by the distance-squared-weighted centroid of the 3 × 3 (× 3) block round it and the
chain smoothed over five points (the ends fixed) for the length, chord, `s`,
volume and surface; the basins by a multi-source Dijkstra from every
centreline voxel at one speed inside the mask (each voxel to the NEAREST
centreline — a priority flood on the distance map let a label race along a
thinner tube); the touches: two basins adjacent away from their junction
(farther than 2 × the junction's radius + 2) or unrelated, the gap between
the nearest centreline points. `items/trace_network.{h,cpp}` is the
operation's run (`ReconstructParams`, the schema members and help shared with
the dialog; `reconstruct_run`: the image through `segment_read_image`, one
level for the image or the whole stack, the region, the tidying, the piece
at the root or the largest, the tubeness at scales from the mask's radii,
the trace; `make_centreline_table`, `make_branches_table`, `make_branch_rois`
— a polyline per branch with its Z extent; `reconstruct_summary`,
`reconstruct_run_note`). `plugins/reconstruct_operation_plugin.cpp` registers
it (the tree U32 by `finish_op` with the ROIs on it, the two tables as the
node's further outputs, `root|result|Reconstruct|n_branches /
n_branch_points / n_terminals / n_touches / total_length / total_volume /
max_order / root_x / root_y / root_z / threshold`).
`tools/fimas_viewer/src/reconstruct_dialog.{h,cpp}` is the dialog on the §8
analyser frame (the live mask of the plane on screen through the same
threshold code, the pieces in two tints, the root picked through the panel's
PickCenter mode and its `center_picked`; Calculate's tree with its ROIs as
the pane's overlays).

**Outputs.** `<name>_tree`: x × y [× z], U32, meta `root|result|Reconstruct|
tree`, the branches as polyline ROIs; `<name>_centreline`: the core x, y, z
(µm; z constant on a plane), T (the frame's time), channel; `branch`,
`parent`, `order`, `k`, `s` (µm), `radius` (µm); `<name>_branches`: the core
(the branch's start), `branch`, `parent`, `order`, `length`, `chord`,
`tortuosity`, `radius_mean`, `radius_min`, `radius_max`, `volume`, `surface`,
`n_points`, `n_children`, `terminal`, `end_x`, `end_y`, `end_z`, `touches`,
`touch_gap`. In the item's pixel scale; pixel units only on an item with no scale at all
(the units say so). Every image has a scale: a file that gave none is read
at 1 µm per pixel, assumed, and the result's note says so (increment 100).

**Large stacks (0.9.5, increment 107).** The pruning scanned every segment
for the leaves, and every segment again for each leaf's children, at every
step — O(S³) in the S segments, harmless at tens and minutes at thousands. The
benchmark's 1024 × 1024 × 32 stack found it: its vessels are 0.1 % of the
voxels, Otsu's level fell into the background (80 for 140 — it does when the
structure is a small share of the voxels), half the stack became the mask and
the tracing found 188 559 segments; the pruning had not finished after five
minutes. Now the leaves wait on a queue keyed by their ratio (the order the
scan took them, ties included) and children are counted, not searched for; a
split at a junction moves the parent's children by its own list; the orders
come from the root down. The same trees, bit for bit (300 random networks and
the tests). The same stack now runs in 92 s (157 533 branches of noise), and the
note warns when the piece at the root is over 40 % of the image with Otsu's
threshold: "unless the structure fills that much, Otsu's level split the
background … try threshold noise, or an absolute level". The tubeness and the
Gaussian smoothing (Segment's too) now run on every thread with the one-thread
values. With the noise threshold the stack is its tree: 512² × 32 7.9 → 5.2 s,
1024² × 32 33 → 22 s (two threads); the benchmark's case uses it from 0.9.5.

**Tests.** `tests/core/test_trace.cpp`: the tubeness on a cylinder against a
sphere (3-D) and a line against a disc (2-D, bright and dark); a straight
tube from one end (one branch of its length and radius, the basins covering
the mask); the auto root at the thickest place; a Y from its foot (three
branches, the lengths, the branch point, the orders, no touch); a stub on the
trunk kept as a branch with the trunk split at it, pruned by a raised bar
with the trunk one chain again; the kit's vessel network in the stack (with
and without the tubeness) and projected (five branches, the loop from both
sides, the lengths and radii against the truth within the corner tolerance,
the total, one touching pair); the operation's three outputs on the stack,
the root given / auto / outside the mask, a region, a movie's frame, a dark
tube, a stained wall with `fill_holes`, the contract. The kit's `f22_vessels`
(a trunk, two daughters, a granddaughter and an anastomosis closing one loop,
in a stack and as its maximum projection) and its recipes.

**Next in the family.** Built since: the counts along a tree (`SpineBouton`,
increment 99 — the spines as the mask's excursions beyond the shaft, the
boutons as peaks of the radius profile; its dialog derives from this one)
and Registration beyond Align's drift (`Align` 2.0.0, increment 98). Open:
closing a loop into a graph rather than reporting it; a path still cuts the
inside of a corner by a radius or two; a categorical colour map for the
`_tree` image in the main viewer.

## Changelog

- **1.0.0 (2026-10-16, increment 97)** — the operation, the engine, the
  dialog, the kit scene.
- **0.9.5 (increment 107)** — the pruning by a queue (the same trees; a
  network of thousands of branches in seconds, not minutes), the tubeness and
  the smoothing on every thread (the same values), the note's warning when
  Otsu's level split the background. `tests/core/test_scaling_terms.cpp`: the
  pruning against the scan it replaced on random trees, 20 000 segments at
  once, traced networks are trees, the tubeness and the smoothing against
  their 0.9.4 forms, the warning.
