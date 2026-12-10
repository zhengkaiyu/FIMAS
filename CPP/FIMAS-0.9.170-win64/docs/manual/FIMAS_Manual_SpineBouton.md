# Spines and boutons along a neurite (SpineBouton)

*Operation `SpineBouton` 1.0.0 (Stage 3 increment 99, 2026-10-16): the
morphology family's counts along a tree — Kai (2026-10-15): "spine count,
bouton count".*

**What it does.** Traces a dendrite or an axon as `Reconstruct` traces it (a
mask from the image or the stack, the root, the marching front, the
centreline of every branch with the **radius** at every point) and counts
along the tree. A **spine** is an excursion of the mask beyond the shaft:
every voxel of the structure knows its distance to the nearest centreline
(along the structure) and the shaft's radius there; the connected pieces
that stick out farther than a margin, and reach between two lengths beyond
the shaft's surface, are the spines — each with the branch it hangs from
and where along it, its length (the tip's reach beyond the surface), its
head radius (its widest place in the far half of its reach), its neck radius
(the narrowest place one must pass from the head to the shaft — the
bottleneck of the widest path between them), its voxels and volume. A **bouton**
is a swelling along a branch: a peak of the radius profile that stands above
the shaft's running median by a ratio and a prominence — its radius, the
shaft's, the ratio, its extent along the branch and the spacing to the one
before. The counts come with the densities per µm of shaft (the note says
them per 10 µm, the usual way).

## At a glance

**What it is for.** Dendritic spine counts and densities (per 10 µm of
dendrite) on a filled or labelled neuron in an image or a z stack, with each
spine's length and head size; bouton (varicosity) counts and spacing along a
labelled axon, with each bouton's size; one operation, both at once or either
alone (`what`).

**When to use it — and when not.** A neurite whose shaft is a few voxels
across and whose spines or boutons are resolved — at 50–100 nm pixels, a
dendrite of 0.3 µm radius is 12–6 voxels across and a spine head of 0.2 µm
radius 8–4 across; coarser than that the spines merge into the shaft's roughness and
the count is noise. A z stack is counted in 3-D (the spines that leave the
plane are found); a projection flattens the ones above and below the shaft
onto it, where they read as swellings (boutons) rather than spines — count
spines on the stack when there is one. The tree itself — lengths, orders,
branch points — is `Reconstruct`; round objects to count are `Segment`.

**Choosing the parameters.** The tree's parameters are Reconstruct's: start
with Otsu, the tubeness on, the root picked on the soma or the neurite's end
(a click in the pane), and read the live tint. Then the gates. For spines:
`spine_min_length` 0.3 µm keeps a rough wall out, `spine_max_length` 5 µm
lets a real side branch stay a branch (dendritic spines run 0.5–3 µm;
filopodia longer — raise it for them); the margin (`spine_margin` 0.25 of the
radius + `spine_margin_px` 1 px) is what "beyond the shaft" means — lower it
for stubby spines, raise it on a rough wall. With a low spur bar
(`min_branch`) the tracer keeps the longer spines as branches: they are
spines all the same (`spine_short_branches`, marked `traced`) when thinner
than three quarters of the branch they leave (`spine_thinner_than`: the
shaft's own last piece is short and terminal too, but as wide as the shaft).
For boutons: `bouton_min_ratio` 1.3 × the shaft and `bouton_min_prominence`
0.2 µm find the swellings of an axon (a bouton is 2–3 × its radius);
`bouton_window` 10 µm is how much of the branch around a bouton is "the
shaft"; `bouton_min_spacing` 1 µm merges a double peak.

**What you get, and how to read it.** `<name>_spines`, one row per spine:
`x`, `y`, `z` (µm, the tip), `branch` and `s` (where it hangs, µm along the
branch), `length` (the tip's reach beyond the shaft's surface), `head_radius`,
`neck_radius`, `shaft_radius` (the branch's radius at the base), `n_voxels`,
`volume` (µm³), `traced` (1: the tracer had kept it as a branch), `base_x /
y / z` (the point on the shaft). `<name>_boutons`, one row per bouton: `x`,
`y`, `z` (the peak), `branch`, `s`, `radius`, `shaft_radius`, `ratio`,
`extent` (the half-prominence width along the branch — its length),
`spacing` (to the previous bouton on the branch; none for the first).
`<name>_tree` (U32): the branch every voxel belongs to, 1..n as Reconstruct's,
and a spine's voxels n + its id, so the spines light up as labels of their
own; the branches as polyline ROIs, a circle at every spine's head and every
bouton (hover for its numbers). The result scalars `root|result|SpineBouton|
n_spines`, `spine_density` (per µm), `spine_length`, `spine_head_radius`,
`spine_neck_radius` (means), `n_traced_spines`, `n_boutons`,
`bouton_density`, `bouton_spacing`, `bouton_radius`, `bouton_ratio` (means),
`shaft_length` (the branches that are not spines), `n_branches`, and the
tree's `root_x` / `root_y` / `root_z` (px) and `threshold`.

**What to expect of the numbers.** The radii are read from the distance map
as the tracer reads the shaft's — the distance to the nearest background
voxel less half a voxel — so they are good to half a voxel and spines of the
same shape read the same: on the kit's dendrite at 50 nm every head reads
0.175 µm for a painted 0.2 (a 4 px head whose rim pixel falls just outside
the mask is 3.5 px of mask) and every neck 0.075 µm for 0.08, in the image
and in the stack. The reach is good to half a voxel (within 0.025 µm there).
A neck shorter than the margin is still measured: it is the narrowest place
on the widest path from the head into the shaft, wherever the excursion
begins. In 3-D a neck of one voxel's radius is a plus of voxels, whose wall
lies at the diagonal: it reads 0.9 px for 1. A bouton's radius reads the
same way (0.325 µm for 0.35); its `extent` is the width at half the peak's
prominence along the branch, close to its diameter. **A bouton ON a branch
point is not counted** — by ruling (Kai, 2026-10-16: "boutons on branch is
hard to tell if they are bouton or not, i would rather not count it"): it is
the junction's widest place, the end of every branch meeting there, and a
junction's bulge must not count (a plain Y would give one at every fork); a
bouton a few radii along a branch is found. A
thick stretch of shaft is not a bouton while it is longer than about half
`bouton_window` (the running median follows it); a swelling with a waist
(two humps closer than a hump is wide) is one bouton, the lower hump falling
to `bouton_min_prominence`. A spine's base is the
nearest centreline point along the structure, so a spine leaning along the
shaft hangs a little downstream of where it leaves it. A real side branch
shorter than `spine_max_length` would be counted as a spine when thinner
than `spine_thinner_than` × the shaft: lower `spine_thinner_than` or
`spine_max_length` on a cell with many short fine branches.

## The dialog

**Opening it.** Select an image or a stack and choose **Analyser ▸
Morphology ▸ Spines & boutons…**.

**The live view and the tree's controls** are Reconstruct's (the mask of the
plane on screen tinted on the image, the root picked in the pane or found by
itself, the threshold, the tidying, the spur bar). **The counts**: *Count*
(spines and boutons, spines, boutons); *Spines* — *Reach from* / *to*,
*Beyond by* (the fraction of the radius + the pixels), *Voxels* (at least),
*short branches are spines* with the fraction of the parent's radius they
must be under (× parent); *Boutons* — *Radius at least* (× the shaft), *Prominence*, *Spacing at
least*, *Shaft window*. The lengths are in the item's pixel scale, in µm
(pixels only on an item with no scale at all); the **µm | px** switch on the
right of the header shows them in pixels. Every image has a scale: a file
that gave none is read at 1 µm per pixel, and the dialog's header says so in
amber — set `dX_um` / `dY_um` in the item's Metadata before counting (a
density per 10 µm of an assumed scale is a density per 10 pixels); the
result's note carries the same line.

**Calculate / Apply.** **Calculate** traces the tree and counts along it:
`_tree` in the pane with the branches drawn and a circle at every spine's
head and every bouton (the selector offers the tables too); the box gives
the counts and densities per 10 µm and lists the spines (branch @ s, length,
head r, neck r; * = traced) and the boutons (branch @ s, radius, × shaft,
spacing). **Apply** saves the outputs under the item. A change of settings
after Calculate shows only in the live line under the parameters (switching
on **Pick in the pane** goes back to the image): the pane and the box keep
the result until the next Calculate.

<!-- examples:begin SpineBouton -->
## Worked examples on the template data kit: SpineBouton

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f24_neurites.fimas`, item `dendrite_plane`** (a dendrite with six spines of known neck length, neck radius and head radius (and one real side branch), as an image and as a z stack; an axon with four boutons of known radius 4 um apart)

```json
{"root_x":12,"root_y":50}
```

the dendrite from its left end: six spines (none of them the 6 um side branch, which stays a branch and splits the shaft - three branches), their mean reach, head and neck radius, the density per um of shaft; no bouton on a shaft of one radius. It returns: the result's `n_spines` = 6; the result's `spine_length` = 0.666667 (within 0.03); the result's `spine_head_radius` = 0.2 (within 0.03); the result's `spine_neck_radius` = 0.08 (within 0.01); the result's `n_boutons` = 0; the result's `n_branches` = 3; the result's `shaft_length` = 24.8 (within 1); the number of items it gives = 3.

**`f24_neurites.fimas`, item `axon_plane`** (a dendrite with six spines of known neck length, neck radius and head radius (and one real side branch), as an image and as a z stack; an axon with four boutons of known radius 4 um apart)

```json
{"what":"boutons","root_x":20,"root_y":30}
```

the axon: four boutons 4 um apart, each about three times the axon's radius; no spine in a swelling. It returns: the result's `n_boutons` = 4; the result's `bouton_spacing` = 4 (within 0.2); the result's `bouton_radius` = 0.35 (within 0.06); the result's `bouton_ratio` = 2.8 (within 0.6); the result's `n_spines` = 0; the number of items it gives = 2.

**`f24_neurites.fimas`, item `dendrite_stack`** (a dendrite with six spines of known neck length, neck radius and head radius (and one real side branch), as an image and as a z stack; an axon with four boutons of known radius 4 um apart)

```json
{"what":"spines","root_x":12,"root_y":50,"root_z":5}
```

the dendrite as a z stack: the same six spines in 3-D. It returns: the result's `n_spines` = 6; the result's `spine_head_radius` = 0.2 (within 0.03); the result's `spine_neck_radius` = 0.08 (within 0.01); the number of items it gives = 2.

<!-- examples:end SpineBouton -->

<!-- parameters:begin SpineBouton -->
## Parameter reference: SpineBouton 1.0.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bouton_min_prominence` | number | `0.2` |  | The radius peak's prominence above the shaft, at least (um; px when the item has no pixel scale) |
| `bouton_min_ratio` | number | `1.3` |  | A bouton's radius is at least this many times the shaft's radius there (the running median of the radius profile) |
| `bouton_min_spacing` | number | `1` |  | Two peaks closer than this along the branch are one bouton (um; px when the item has no pixel scale) |
| `bouton_window` | number | `10` |  | The running median's window along the branch that gives the shaft's radius (um; px when the item has no pixel scale); 0 = the whole branch's median |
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
| `spine_margin` | number | `0.25` |  | A voxel is beyond the shaft when its distance to the centreline (along the mask) exceeds the shaft's radius there by this fraction of the radius plus spine_margin_px |
| `spine_margin_px` | number | `1` |  | The absolute part of that margin, in pixels (the surface of the shaft itself is half a voxel beyond its radius) |
| `spine_max_length` | number | `5` |  | An excursion reaching farther than this is a branch, not a spine; and a terminal branch of the tree shorter than this is a spine (um; px when the item has no pixel scale) |
| `spine_min_length` | number | `0.3` |  | A spine reaches at least this far beyond the shaft's surface (um; px when the item has no pixel scale) |
| `spine_min_voxels` | integer | `3` |  | An excursion of fewer voxels is noise on the wall |
| `spine_short_branches` | boolean | `true` |  | The tree's terminal branches shorter than spine_max_length are counted as spines (their centreline is left out of the shaft, so their voxels become excursions of the branch they hang from) |
| `spine_thinner_than` | number | `0.75` |  | A short terminal branch is a spine only when its mean radius is under this fraction of the branch it leaves: the shaft's own last piece beyond its last junction is short and terminal too, but as wide as the shaft |
| `threshold` | string | `"otsu"` | `otsu`, `absolute`, `noise` | otsu = the level that best splits the histogram in two; absolute = `level`; noise = the background median + noise_k x its robust SD - one level for the image or the whole stack |
| `tubeness` | boolean | `true` |  | Multiply the speed by (1 + Frangi's tubeness) so the front runs along tubes rather than across blobs; the scales tried follow the mask's radii |
| `what` | string | `"both"` | `spines`, `boutons`, `both` | What is counted along the tree: the spines (excursions of the mask beyond the shaft), the boutons (swellings: peaks of the radius along a branch), or both |
<!-- parameters:end SpineBouton -->

<!-- speed:begin SpineBouton -->
## Speed and threads

**Uses the threads for part of its work** — the smoothing and the tubeness are shared among the threads (Reconstruct's engine); the tracing and the spines run on one core.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end SpineBouton -->

**A missing sample** *(1.0.1)*: the tubeness reads a missing neighbour as the centre pixel, as at the image's edge — a gap (Align's band) no longer draws a false ridge along each side. The mask still counts a missing pixel as background, so a gap across a neurite splits it.

## Design & implementation

*(1.0.1 (149b2): the tubeness reads a missing neighbour as the centre; 0.9.109 (160e, the review of 160d; the operation unchanged): the dialog no longer crashes after *Calculate* then *Apply — update tree*, or a second *Calculate*: the tree's branches drawn on the pane were the preview's regions, held by the pane after the preview was freed. Every version to 0.9.108 (0.9.108's notes said its crash was gone: one route into it was); 0.9.110 (160f, the review of 160e; the operation unchanged): the input's regions are drawn on the pane again and can be picked there - 0.9.109's crash fix let go of the preview's regions with nothing in their place - and they follow a region drawn, moved or deleted in the viewer (a deleted one stayed in the pane as a freed pointer, every version to 0.9.109))*

**Where the code is.** `math/tree_counts.{h,cpp}` is the engine, on the tree
`math/trace.h` gives. `count_spines`: the short terminal branches thinner
than their parent are marked spines (left out of the shaft); a multi-source
Dijkstra from every centreline voxel of the shaft branches, at one speed
inside the mask, gives every voxel its distance to the centreline and the
point it came from (and so the shaft's radius there); the voxels beyond the
margin are labelled into connected pieces (`seg::label_components`, 26 / 8
connected); each piece's base is its voxel nearest the centreline and its
tip the voxel farthest beyond the shaft's surface (`reach`); the gates (the
voxels, the reach); the head radius is the largest distance to the wall
over the far half of the reach (the head's centre), the neck radius the
bottleneck of the WIDEST path from the head's centre to a shaft centreline
voxel over the whole mask (a max-bottleneck Dijkstra, the nearer to the
centreline first among equals so that once past the neck it runs straight
into the shaft) — by definition the narrowest place one must pass between
head and shaft; both less half a voxel as the tracer's radii (the wall lies
halfway to the nearest background voxel), so head, neck and shaft compare.
Found on the way: a walk down the steepest descent from the tip runs along
the spine's SIDE (the lattice geodesic from a rim voxel hugs the wall) and
read a 4 px head as 3.2 px and a 1.6 px neck as 1.0; the piece's own
cross-sections split where neighbouring columns' shaft radii differ (one
side voxel read a neck at 0.9), and a neck shorter than the margin is not in
the piece at all — the path over the whole mask sees it. A piece containing
a marked branch's points is `traced`.
`count_boutons`: per shaft branch the radius profile (a 3-point median — the
distance to the wall is quantised), the shaft as its running median over the
window, the peaks of (radius − shaft) by `detect::find_peaks_1d`
(math/detect/peaks.h: prominence, the separation, no edge maxima) gated by
the ratio. There is no "fillet" rule: a junction's bulge is the end of every
branch meeting there (the tracer splits the parent at each junction), the
peak finder takes no maximum at a profile's end, and a noise bump on the
bulge's flank has no prominence (the first draft skipped a child branch's
first two shaft radii; no junction ever gave it anything to skip, and it
could only have hidden a real bouton near a branch point).
`items/trace_network.{h,cpp}` carries the operation's
layer: `CountParams` in the item's units (`count_params`,
`count_schema_members`, `count_help`, shared with the dialog), `run_counts`
(the units into pixels with the run's dx), `make_spines_table`,
`make_boutons_table`, `make_count_labels` (the spines at n + id),
`make_count_rois` (the branch polylines, then a circle per spine head and
per bouton with its note), `count_summary`, `count_note`; `ReconstructRun`
keeps the distance to the wall (`dist`) for the counts.
`plugins/spinebouton_operation_plugin.cpp` registers the operation (the
schema and help are Reconstruct's members and then the counts'; the tree by
`finish_op`, the tables as the node's further outputs, the result scalars).
`tools/fimas_viewer/src/reconstruct_dialog.{h,cpp}`: `SpineBoutonDialog`
derives from `ReconstructDialog` (the frame, the live mask, the root pick and
the tree's controls are inherited; a protected constructor takes the
operation's name, `insert_params_group` places "The counts" in a second
column beside the tree's groups, `show_result_readout` and `apply_saves_html` are the two hooks the
derived dialog overrides).

**Why an excursion, not a traced branch.** The tracer's spur bar is four
radii of the tube a leaf leaves — on a dendrite of 0.3 µm radius that is 1.2
µm, and most spines are pruned as spurs. Counting them as the mask's
excursions beyond the shaft needs no tracing of the spine at all, and gives
the head and neck from the distance map; the short branches the tracer DOES
keep (a low bar, a long spine) are folded into the same measure by leaving
their centreline out of the shaft, so one rule measures every spine the same
way, traced or not.

**Tests.** `tests/core/test_tree_counts.cpp`: a dendrite with five spines of
known neck length, neck and head radius (five excursions at their places,
the reaches, heads and necks, the density, the labels; the gates); the same
with a low spur bar (the spines kept as branches are spines, marked traced,
the shaft length without them; off, they are branches); an axon with four
boutons (the ratio, the spacing, the extent; a swelling is no excursion; a
plain Y has no bouton); the dendrite in a stack (the necks too); and a test
for every rule the scenes above never exercise — a 2-voxel spike under the
size gate, a tapered spine whose head is its far half, a thick stretch of
shaft that is no bouton under the running median, a bouton with a waist
that is one by the prominence, spines running on past their heads that are
not searched for boutons, a bouton near a branch point found and one on it
taken as the junction's (each rule shown to change the answer when taken
out); the operation on the kit's dendrite (the three outputs, the tables'
columns, every spine against its own reach, head and neck, the labels 1..3
and 4..9, three polylines and six circles, the note, the node), the axon
(`what: boutons`: two outputs, the four boutons, the spacing), `what:
boutons` on the dendrite (no spine anywhere), `what: spines`, the reach
gate, the low bar with and without the short branches, the stack, the
contract. The kit's `f24_neurites` (a dendrite with six spines and a side
branch, as an image and as a stack; an axon with four boutons) and its
recipes.

**Open.** A spine whose head is as wide as a thin dendrite is not told from
the shaft's end by the width rule (it stays a branch when traced); the
spine's base is the nearest centreline point along the structure, not the
foot of a perpendicular; a projection reads the spines above and below the
shaft as swellings. 97's and 96's open points as recorded.

## Changelog

- **1.0.0 (2026-10-16, increment 99)** — the operation, the engine, the
  dialog, the kit scene.
