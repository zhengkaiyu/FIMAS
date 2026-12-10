# ROI Restrict

Mask an item to an ROI while **keeping its shape**: pixels outside the region
become NaN (ND) or are discarded (SPC), and every dimension survives.

## At a glance

**What it is for.** ROI Restrict keeps the data inside a region and blanks the
rest, without changing the item's shape. Image pixels outside the region become
NaN. Photons outside are dropped and the result stays photon data. Points
outside are dropped and the result stays a point table. A region that
lies wholly outside the item covers none of it and is refused — nothing would
be left; a region half off the edge keeps the half that is on the data.

**When to use it — and when not.** Use it before, or after, a per-pixel analysis
that should cover one region only, such as `Phasor` or `ExpFit`. For the
region's trace, decay or single number, use `ROI Extract`. In the viewer the
region is the selection in the ROI Manager (right-click it: Restrict item to
ROI); in a batch it is written in `rois`. A missing
region and a region that covers no pixels are refused. On photon data the region
must lie on an XY, XT or YT plane, and on a point table the table must have a
column for each of the region's two axes. Each refusal gives its reason.

**Choosing the parameters.** `rois` is the only parameter. The viewer writes it
when the step is recorded; the Help panel shows a rectangle written by hand
(bounds inclusive). Several regions are joined.

**What you get, and how to read it.** One item named `<input>_<label>_masked`,
of the same kind as the input and with every axis of it. Its metadata under
`root|roi|…` records the label and `pixel_count`. The axes are not shrunk to the
region. NaN marks a pixel outside the region, not a measured zero, so a later
mean or fit can leave it out.

## In detail

This is the "mask-then-analyse" half of the ROI design. Restrict first (or
after) and compose: `ROI Restrict → Phasor`, `ROI Restrict → ExpFit`,
`ROI Restrict → GatedInt`. Those three, and 30 other operations (12 of them
event analysers), also take the region themselves (`rois`; in the viewer the
dialog's region controls), with no masked copy. For independent per-pixel operations the result is
identical either way, so the choice is about which intermediate you want to keep.

The difference from **ROI Extract** is worth being clear about: Extract
*reduces* (an ROI becomes a trace or a number), Restrict *masks* (the item keeps
its shape, minus the outside). Use Restrict when the next step is a per-pixel
analysis; use Extract when you want the region's trace.

On photon lists this is event-native: only events inside the mask are emitted,
as a new sparse table. SPC supports XY (the usual case), XT and YT ROI planes.

## Batch parameters

The ROI geometry travels in the parameters (`items/roi_json.h`), so the node is
self-contained and re-runnable.

<!-- examples:begin ROI Restrict -->
## Worked examples on the template data kit: ROI Restrict

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`r01_rois.fimas`, item `roi_movie`** (a 32 x 32 x 60 movie (v = 1 + x + 100 y + frame) carrying one ROI of every shape)

```json
{"rois":[{"anchor_origin_h":0.0,"anchor_origin_v":0.0,"anchor_origin_z":0.0,"anchor_step_h":1.0,"anchor_step_v":1.0,"anchor_step_z":1.0,"h_role":3,"has_anchor":false,"image_nx":32,"image_ny":32,"image_nz":1,"label":"rect","t_index":0,"t_scope":0,"type":0,"v_role":4,"vertices":[4.0,6.0,9.0,12.0],"volume_id":0,"z_all":true,"z_hi":0,"z_lo":0,"z_mode":0}]}
```

everything outside the rectangle becomes NaN: 42 pixels x 60 frames stay. It returns: the number of finite values = 2520.

<!-- examples:end ROI Restrict -->










<!-- parameters:begin ROI Restrict -->
## Parameter reference: ROI Restrict 1.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `rois` | array | none |  | The region(s) to keep, as the ROI objects the viewer writes (required; several are joined). See the help for a rectangle written by hand |
<!-- parameters:end ROI Restrict -->

<!-- speed:begin ROI Restrict -->
## Speed and threads

**Runs on one core** — the mask is applied in one pass over the data. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end ROI Restrict -->

## Design & implementation

*(v1.1.0 — first manual pass; the op predates it; FIMAS 0.9.122 (162g), the operation unchanged: an image that is a view of another item's data (a reversible step's new item, a crop) is read through a copy made for the run — it gave nothing, and no reason, before (`ViewChildren.ROIRestrictReadsAViewThroughACopy`); FIMAS 0.9.124 (162g-c), the operation unchanged: an image view is read where it is, with no copy (369 ms against 131 ms on 64 MB before))*

- ROI contract: input=Required, reduction=Mask, geometry=None, heavy=false.
- ND sets out-of-ROI voxels to NaN — chosen over 0 so downstream means and fits
  can exclude them rather than averaging in fabricated zeros.
- Data types: **ND**, **SPC** (event-native) and **point tables** (row-native:
  rows outside the region are dropped, and the result stays a point table).
- ★ This is the first op the scatter row-native path needs — the FeatureRoi
  work in `docs/FIMAS_Unified_Selection_Design.md` depends on it.
- See `docs/FIMAS_ROI_Design.md` §2.1 and §8.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
