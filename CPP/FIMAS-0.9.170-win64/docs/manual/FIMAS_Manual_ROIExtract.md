# ROI Extract

Reduce an item over an ROI selection, producing a small new item you can plot
and analyse like any other. This is how an ROI becomes data rather than an
overlay.

## At a glance

**What it is for.** ROI Extract reduces the data inside a region to one value
per remaining axis. The two axes the region was drawn on are collapsed and every
other axis is kept: a region on a movie gives a trace along T, on a FLIM image a
decay, on a plain image one number. On a point table the rows inside the region
are returned as a new point table.

**When to use it — and when not.** Use it for a region's trace, decay or number.
To keep the item's shape and blank everything outside the region, use `ROI
Restrict`. In the viewer the region comes from the ROI Manager; in a batch it is
written in `rois`. A missing region, a region that covers no pixels, a region
that lies wholly outside the item (image or photon data alike), and an item
that holds no pixel data on the region's plane (the region was drawn on a
different view) are refused, each with its reason.

**Choosing the parameters.** `reduction` is the one choice: `sum` is the total
over the region's pixels, `mean` the average per pixel. Left out, the region
is **summed** *(1.2.0, 0.9.70; it was the mean)* — except on an item with a
parameter axis (a fitted map), where a sum of lifetimes means nothing and it is
the mean. A sum of counts is counts: it is what a fit weighted by
counts needs (Exp Fit on an extracted decay reads 2.29 ns from a sum and 2.35
from a mean of the same region), it needs no division and whole numbers stay
whole; take `mean` for the region's level whatever its size, and where pixels
are missing (a sum is lower there — see *A missing pixel*; a mean is not). In
the ROI Manager it is the Mean / Sum box, which comes up on Sum — on Mean for a
fitted map — until you pick one. `rois` is
written by the viewer; the Help panel shows a
rectangle written by hand.

**What you get, and how to read it.** One item named `<input>_<label>_extract`,
where the label is the region's own, or `roi` for several. Its metadata under
`root|roi|…` records the label, `pixel_count` and the `reduction`. Several
regions in `rois` give one result for their union, not one result each (the
ROI Manager's extract-individually button, Ctrl+Shift+E, runs it once per
region). On a point table
`reduction` has no effect.

## In detail

The ROI selects in its two display-axis roles, and the op reduces over **those
two axes only**, preserving everything else:

| Input | Output |
| --- | --- |
| ND `XYZC` with an XY ROI | `[Z, C]` |
| ND `tXYT` with an XY ROI | `[T, t]` — a decay per frame |
| ND `XY` with an XY ROI | a scalar |
| SPC `tXYT` with an XY ROI | `[T, t]`, frame-resolved |

`sum` (the default) keeps the raw total; `mean` divides by the pixel count. For
photon counts `sum` is the quantity whose noise you can reason about.

**A missing pixel** *(1.1.0, 0.9.57)*. A pixel that is missing at a sample (NaN —
an aligned movie's uncovered band, a frame written missing) is left out of that
sample, as MATLAB's `nanmean` / `nansum`: `mean` is the mean over the measured
pixels; `sum` is the sum of the measured pixels (`partial: measured`, the
default — faithful counts) or their mean × the region's pixel count
(`partial: scaled` — the region's level kept where its coverage changes). A
sample where no pixel was measured is missing (NaN). The note counts the
samples that had a missing pixel. In 1.0.0 one missing pixel made the sample
NaN: a region across a 60-frame band lost those 60 frames.

The ROI geometry travels **in the operation's parameters**, so the resulting DAG
node is self-contained: it re-runs correctly even after the ROI is moved or
deleted, and it dirty-propagates like any other node.

## Batch parameters

The ROI geometry is serialised into the parameters by the viewer (see
`core/include/fimas/items/roi_json.h`), alongside:

```json
{ "reduction": "sum" }
```

<!-- examples:begin ROI Extract -->
## Worked examples on the template data kit: ROI Extract

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`r01_rois.fimas`, item `roi_movie`** (a 32 x 32 x 60 movie (v = 1 + x + 100 y + frame) carrying one ROI of every shape)

```json
{"reduction":"mean","rois":[{"anchor_origin_h":0.0,"anchor_origin_v":0.0,"anchor_origin_z":0.0,"anchor_step_h":1.0,"anchor_step_v":1.0,"anchor_step_z":1.0,"h_role":3,"has_anchor":false,"image_nx":32,"image_ny":32,"image_nz":1,"label":"rect","t_index":0,"t_scope":0,"type":0,"v_role":4,"vertices":[4.0,6.0,9.0,12.0],"volume_id":0,"z_all":true,"z_hi":0,"z_lo":0,"z_mode":0}]}
```

the rectangle's mean per frame: 907.5 + frame. It returns: the first value = 907.5 (within 0.001); the last value = 966.5 (within 0.001).

**`r01_rois.fimas`, item `roi_movie`** (a 32 x 32 x 60 movie (v = 1 + x + 100 y + frame) carrying one ROI of every shape)

```json
{"reduction":"sum","rois":[{"anchor_origin_h":0.0,"anchor_origin_v":0.0,"anchor_origin_z":0.0,"anchor_step_h":1.0,"anchor_step_v":1.0,"anchor_step_z":1.0,"h_role":3,"has_anchor":false,"image_nx":32,"image_ny":32,"image_nz":1,"label":"mask","mask_bits":[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],"t_index":0,"t_scope":0,"type":2,"v_role":4,"vertices":[],"volume_id":0,"z_all":true,"z_hi":0,"z_lo":0,"z_mode":0}]}
```

the mask's 8 pixels summed. It returns: the first value = 12532 (within 0.01).

<!-- examples:end ROI Extract -->










<!-- parameters:begin ROI Extract -->
## Parameter reference: ROI Extract 1.2.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `partial` | string | `"measured"` | `measured`, `scaled` | reduction sum at a sample where some of the region's pixels are missing: measured = the sum of the measured pixels (faithful), scaled = their mean x the region's pixel count (the level kept where the coverage changes) |
| `reduction` | string | `"sum"` | `sum`, `mean` | How the region's pixels combine: sum (the total - counts stay counts) or mean (per pixel). Left out: sum, or mean on an item with a parameter axis (a fitted map). A missing pixel (NaN) is left out - a sum is then lower (see partial), a mean is not; a sample with none measured is missing |
| `rois` | array | none |  | The region(s), as the ROI objects the viewer writes (required; several are joined). See the help for a rectangle written by hand |
<!-- parameters:end ROI Extract -->

<!-- speed:begin ROI Extract -->
## Speed and threads

**Runs on one core** — the region's values are gathered on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end ROI Extract -->

## Design & implementation

*(v1.0.0 — first manual pass; the op predates it; FIMAS 0.9.122 (162g), the operation unchanged: an item that is a view of another's data (a reversible step's new item, a crop) is read through a copy made for the run — it gave nothing, and no reason, before (`ViewChildren.APhotonViewIsReadThroughACopy`); v1.1.0 — 149b, Kai's ruling of 2026-11-02: a missing pixel left out of a sample (`nanr::Acc` per sample; the old value to the bit when every pixel was measured), `partial`, the note; v1.2.0 — 153d, Kai's ruling of 2026-11-10 ("sum is generally better than mean … use sum if possible"): with no `reduction` given the region is summed (was the mean) — the mean on an item with a parameter axis — in the operation and in the ROI Manager's box; a step the viewer recorded names its reduction and reads as before; FIMAS 0.9.124 (162g-c), the operation unchanged: an image view is read where it is, with no copy (a 5 × 5 region of a 64 MB view: 301 ms and a 64 MB copy before); photons still through one copy)*

- ROI contract: input=Required, reduction=Reduce, geometry=None, heavy=false —
  the output is a small reduction, so an eager copy is fine.
- Replaced the ad-hoc `build_roi_extracts()` that used to live in the viewer's
  `roi_panel.cpp`; the extract is now a proper re-runnable DAG node.
- Data types: **ND**, **SPC** (photon-domain path) and **point tables**
  (row-native: the rows inside the region become a new point table;
  `reduction` does not apply).
- See `docs/FIMAS_ROI_Design.md` §8 and `docs/FIMAS_ROI_Manual.md`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
