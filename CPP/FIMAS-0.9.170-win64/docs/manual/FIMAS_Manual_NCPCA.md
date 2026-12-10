# Noise-corrected PCA (NCPCA)

**What it does.** Finds the main patterns of variation in the decay shape
across the image using principal component analysis, with a correction for
photon (Poisson) noise so the components reflect real signal, not shot noise.
Produces one map per component (PC1, PC2, …), the decay-shape basis those
components are, the mean decay they are measured from, and a scree of how much
variation each explains. With the FIR (finite instrument response) it also
reads the mean and each component as phasor points — lifetimes — and can give
the components with the FIR divided out.

**When to use it.** Exploratory analysis of FLIM stacks — separating pixel
populations with different decay shapes without choosing a fit model first —
and, because one basis is found for the whole item, time-lapse and
multi-channel (spectral) stacks whose frames or detectors should be scored on
the same footing.

## At a glance

**What it is for.** NCPCA finds the main patterns of variation in decay shape
across an item by principal component analysis, after a correction for photon
noise. Each pixel gets one score per component. It works on dense images and on
photon (SPC) data that have a decay axis; the results are always images.

**When to use it — and when not.** Use it to explore a FLIM stack and separate
pixel populations with different decay shapes before choosing a fit model,
including at photon counts too low to fit. One basis is found for the whole
item, so the frames and detectors of a time-lapse or spectral stack are scored
on the same footing. For lifetimes in ns use `ExpFit`; for a fit-free lifetime
plot use `Phasor`. The operation refuses a point table (no decay axis), an
item with fewer than 2 foreground pixels, and an item whose foreground decays
all have the same shape.

**Choosing the parameters.** `fit_t0_ns` and `fit_t1_ns` set the window,
measured from the peak of the whole-item decay; `fit_t1_ns` is a length, not an
end time. `bg_threshold` is the minimum count in a pixel's peak bin. On sparse
single-frame photon data lower it, or raise `bin_radius`, before concluding
that there is nothing to analyse. Keep `noise_type` at `poisson` and
`normalise` on to analyse shape and not brightness. Choose `max_component`
from the scree: once it drops off, the remaining components are mostly noise.
To compare files on the same footing, pass one run's loadings as `basis`. The
rest are in the *Parameter reference* below.

**What you get, and how to read it.** With the defaults, seven items: the score
maps `PC1` to `PC3`, a `loadings` item (the decay shape of each component,
overlaid in the decay panel), an `explained_var` scree (the fraction of the
total variance each component carries), since 3.1.0 a `mean` item — the
mean decay the scores are measured from — and, since 3.2.0, a `phasor_points`
item: the points the components are read at with the FIR (none when the step
used no FIR). Pixels below the threshold or outside
the region are NaN. The note on every output records the peak bin, the window,
how many positions were analysed and why any were left out, the noise model
and the component count; then the FIR it read the components with, the phasor
point and lifetime of the mean and of each component's two ends, and — with
`deconvolve` — what was deconvolved (see *The FIR* below). Two cautions. With `normalise` off, PC1 mostly tracks
intensity. A `basis` row whose length differs from the window makes the
operation solve afresh, and the note says so. See *Tips* below.

## In detail

**Output.** One projection map per component (PC1, PC2, …), a **loadings**
item — the actual decay-shape "fingerprint" each component represents, shown
overlaid in the decay panel (one trace per component, time axis calibrated to
the analysis window) — and a small **explained variance** result listing how
much of the variation each component accounts for. Works on both image (ND)
and photon-list (SPC) data; the maps are always image results. Every output's
note records what the run did: the peak bin, the window, how many positions
were analysed (and why any were left out), the noise model and the component
count.

**Dialog parameters.**

- **Window start after peak / Window length** — the part of the decay to
  analyse, measured from the peak of the whole-image decay, in ns (the second
  is a *length*, not an end time). On an axis with no timing calibration both
  are read as bin counts.
- **Peak-bin threshold** — pixels with fewer counts in the peak bin are
  skipped (at least 1). On sparse photon data with a single frame the peak bin
  rarely holds more than a photon or two: lower the threshold or use the
  neighbourhood bin before concluding there is nothing to analyse.
- **Max components** — how many PC maps to produce (default 3).
- **Noise model / normalise** — Poisson correction (recommended) and per-pixel
  decay normalisation (analyse decay *shape*, not brightness).
- **Neighbourhood bin** *(optional)* — sum each pixel's decay over a centred
  (2r+1)×(2r+1) window before the analysis (more photons per pixel, like the
  cursor bin), without a separate Bin step and keeping full resolution. "off"
  (0) computes per pixel.
- **Variance kept** *(optional)* — if set (e.g. 0.95), keeps just enough
  components to reach that fraction instead of a fixed count.
- **Fixed basis** *(optional, batch)* — project onto a saved set of loadings
  instead of recomputing, so scores are comparable across many files.
- **Window** — *Tail* (after the peak: the two boxes above) or *Trace* (the
  whole recorded trace, the rise included; the two boxes are then off).
- **Region (source)** — beside the source's picture: *Whole image*, or a ROI
  of the source. Only the pixels inside a picked ROI are analysed; the basis
  is then found from that region's decays and everything outside reads NaN.
  *(Until 0.9.104 a "Restrict to selected region(s)" box and a list of several
  regions; one region is picked now, and a re-opened step that holds several
  runs with them as recorded until a row is picked — the list's caption says
  "as recorded" in amber while it does.)*

The box **The FIR - how the components are read** *(0.9.104)* holds what the
next section explains: the **FIR** row (two rows, *channel 0* and *channel 1*,
on an item of two channels) — an item of the tree, a file or a text column,
as in RT and Exp Fit, and like there a pick is kept with the data item;
**With no FIR** (*Fitted Gaussian*, the default; *Auto FIR* with its width;
*None*); **Fit the FIR shift** (ticked: one shift fitted on the summed decay;
unticked: the **FIR shift** box as given, 0 = no shift); **Model in a bin**;
**Read a component from** (`min_over_noise`: 1.5 × noise as it comes up, the
user's to set; 0 = every component — it moves what is read, see *A component
is read only where…* below); **Deconvolve** with its **Resolution** (*the FIR's own width*, or a width in
ps). None of them moves a score, a loading or the scree. With every box as it
comes up the step holds the analysis's own parameters only; on an item that
keeps a FIR, the item's is used.

**The FIR (finite instrument response).** *(3.1.0; the dialog's rows, the
phasor plot and the deconvolved curves 0.9.104; an item of more than one
channel 3.2.0.)*

Every step of the analysis is linear in a pixel's decay, so the mean decay and
each component's loading are the FIR convolved with a shape. The FIR is not
needed to find the components — the scores, the loadings and the scree are the
same whatever it is — but it is needed to read them:

- **Which FIR.** A measured one: `irf_source` (an item of the session, or a
  file), an `irf` array, or the response the item keeps (picked once in the
  Response row of Exp Fit or RT). One shift of it is fitted on the item's
  summed decay (`irf_shift_mode` global; `off` takes `irf_shift` as given).
  With none of these, a Gaussian is used (`irf_model`): by default its centre
  and width are fitted to the summed decay; `assumed` holds the width at
  `irf_fwhm_ps` (170 ps); `none` uses no FIR. ⚠ A Gaussian is only as good as
  the instrument is Gaussian: where the real response has a tail — a foil
  recording shows it — the lifetimes read with a Gaussian are too long, by a
  half and more on the dual-detector files this was measured on (4.8 ns for
  3.1). The note gives the reduced χ² of the fit that placed the response and
  says "that fit is poor" at 50 or more; but on a real image with many photons
  the fit can be poor with the right response too (that file's foil: 249), so
  the number does not tell a wrong Gaussian from a right foil. Where the
  instrument's response is not known to be Gaussian, give the measured FIR.
- **The phasor points** (in the note). The mean decay's point, and for each
  component the points of its two ends — the mean plus the component at the
  1st and at the 99th percentile of its scores: where the pixels at either end
  of that component lie on a phasor plot, with their lifetime by phase. The
  line through a component's two ends meets the lifetime curve at two
  lifetimes; for two species mixed in changing shares these are the species.
  The points are sums over the whole decay axis, as RT phasor's: where the
  recording does not cover the axis the note says so, and a lifetime reads a
  few per cent off (on a twin whose first 9 and last 8 bins of 256 are blank,
  3.10 ns for 3.30; the short species is not affected).
- **A component is read only where the pixels differ along it beyond noise**
  *(3.2.0; Kai, 2026-11-19)*. A component whose scores are only noise still
  has a curve, and a line through its two ends reads lifetimes no pixel has.
  So for each component the note gives the variance of its scores as a
  multiple of what **the Poisson noise of the photon counts** gives a
  component that is only noise — each pixel's own counts carried through to
  its score — and a component under **`min_over_noise` times (1.5 by
  default, yours to set)** is not read: no ends, no line ("PC2 not read: 1.02
  times"), and no point in the `phasor_points` item. Raise it to read only
  what stands well clear of the noise; lower it towards 1 for a weak
  component (under about 1.1 a component is not told from noise); 0 reads
  every component, as before 3.2.0.
  The scores, the loadings and the scree are what they are either way. How
  much is read depends on the photons a pixel holds, so on the binning: on
  `cell1_-075um.sdt` block 0, PC1 reads 0.96 times unbinned, 1.00 binned 4 × 4,
  1.18 at 8 × 8 and 1.83 at 16 × 16 (block 1: 0.97, 1.29, 2.19, 4.86). **Bin
  (or raise the neighbourhood bin) until the component you want rises above
  1.5.** The estimate takes the values to be photon counts (`noise_type`
  poisson, the default); under another noise model the floor is the spread of
  the components that are only noise (their median), and the note says so.
- **`deconvolve`** adds a `deconvolved` item: the mean (its first channel) and
  each component, over the whole decay axis, with the FIR divided out and a
  clean Gaussian of `deconv_resolution_ps` in its place — the curves an
  instrument with that Gaussian response would have recorded. At the default
  (0: the FIR's own width) nothing is amplified; a measured FIR's tail and
  asymmetry are taken out, and with a Gaussian FIR nothing changes. Smaller
  values sharpen the curves and amplify noise — the note gives the factor for
  a component that is only noise — down to the finest the FIR carries. Bins
  that are not a decay (the axis' unrecorded ends) hold no value.
- **`window`** `trace` runs the analysis itself on the whole recorded trace,
  the rise included, instead of the tail after the peak: the scores are less
  noisy (the rise and the peak carry photons), and the components then also
  hold how the pixels differ in the rise. The default stays `tail`; the phasor
  points and the deconvolved curves are read on the whole axis either way.
- **The `phasor_points` item** *(3.2.0)* holds the same points as the note:
  one point an entry of its channel axis — the mean, then each component's
  low-score and high-score end — with five values each (g, s, the lifetime by
  phase and by modulation in ns, the score the end is read at; the mean has
  no score). It is what the dialog's phasor plot draws.
- **An item of more than one channel** *(3.2.0; Kai, 2026-11-18: "both")*. One
  analysis runs over every channel's pixels, so **a component may be the
  difference between the channels** — two detectors — and not a difference
  between species: the note says so and gives, for each component, the share
  of its score variance that lies between the channels' mean scores (on
  `cell1_-075um.sdt` with the two detectors as channels: PC1 50 %). And each
  detector has its own FIR, so **each channel is read with its own**: the
  responses the item keeps (one a channel — what the Response rows of RT keep
  for a pair), an `irf_source` that holds a decay for each channel (decay j is
  channel j's; `irf_decay` takes one for every channel), or `irf_channels`;
  with one FIR, or none (a Gaussian), it is placed on each channel's own
  summed decay. What is read is the channel's own mean decay, and the ONE
  analysis's components as that channel's decays follow them — how that
  channel's decays change with each score — at the 1st and 99th percentile of
  the channel's scores. **These are not the components the channel would have
  if it were analysed alone**: the mean is that channel's (it reads what the
  channel reads as an item of its own), the components are the joint
  analysis's, and where one of them is the difference between the detectors
  the pixels of one channel hardly move along it. So the test above is made
  **inside each channel**, on that channel's scores against the Poisson noise
  of that channel's counts: a component is read in a channel only where that
  channel's pixels do differ along it (under `min_over_noise` times: no ends,
  no line, no point in the `phasor_points` item, only the scores).
  The note then holds a reading a channel, with the channel's count of
  analysed positions; the `phasor_points` and `deconvolved` items hold channel
  0's entries first, then channel 1's; and each channel's deconvolved curves
  are at that channel's own FIR's width (Kai, 2026-11-19; on
  `cell1_-075um.sdt` 273 and 230 ps) — or as fine as `deconv_resolution_ps`
  asks, where that channel's FIR carries it.
  Until 3.2.0 channel 0's FIR was used for every decay: on that file one point
  at 3.08 ns for the two detectors' 3.06 and 3.41.

**Calculate, then Apply.** Press **Calculate** to run the analysis: the PC maps
appear in the pane (pick the component with its selector), the scree and the
loadings fill, and the scatter shows the scores. Nothing is in the data tree
yet — adjust and Calculate again, or **Apply** to keep exactly what is shown.
Re-opening a saved NCPCA result shows its stored maps, loadings, scree, points
and deconvolved curves at once; nothing is recomputed to look at it.

**What the result views show** *(0.9.104)*. Under the action row: the scree;
the **Loadings** tab — the components over the window and, with **Mean decay**
ticked, the mean the scores are measured from (far smaller than a loading, so
it is drawn multiplied up to the largest loading's size; the factor is in its
name, and the `mean` item holds it as it is); the **Deconvolved** tab — the
mean and each component over the whole decay axis with the FIR divided out
(tick Deconvolve; on an item of several channels, the curves of the channel
the viewer shows, named in the tab); and the **Phasor points** plot — the mean
(a diamond) and each component from its low-score end (a small dot) to its
high-score end (a large dot) against the lifetime curve of the item's own
bins, every channel's on an item of several (channel 0 filled and solid, the
others hollow and dashed; a component is not drawn in a channel where it is
not read). The plot opens on the points; the axis buttons
under it bring the whole curve back. The run's account and the readings are
in the Result box, one sentence a line.

**Two pictures, two sets of regions, one cursor** *(0.9.104 — the design of
Exp Fit's, NTC's and Barycentric Mapping's dialogs)*. Top right, the
**source's picture** (every pixel's decay summed, for the frame and channel
the viewer shows) with **Region (source)**: its draw tools make regions of
the source, and the row picked is where the analysis runs. Bottom right, the
**PC map** with **Region (map)**: a region drawn on a PC map belongs to the
result (it is kept with it at Apply) and never restricts the analysis. The
region picked last in either list is the one whose pixels are marked in the
PC-score scatter, with their mean. The main viewer's cursor is drawn on both
pictures and its pixel is marked in the scatter; a click on either picture
moves it. ROIs drawn in the scatter select pixel populations in score space,
tint those pixels on both pictures and on the main viewer's image, and can be
committed back as image masks ("Make ROI"). *(Until 0.9.104 the pane's tools
made regions of the source, the map had none of its own, and the cursor was
not drawn on it.)*

**PC-score scatter & unmix hand-off.** The scatter plots a per-pixel
PCa-vs-PCb cloud for the displayed plane (pick the two PCs with the axis
combos). The **Components (Cₙ)** panel stages endmembers for unmixing, exactly
like Phasor's: pick a region (of the source or of the map), press **← Add
region** to append its mean (PCa,PCb) as a C-point — the whole plane's mean
when no region is picked — delete/clear as needed, then **Unmix →
Barycentric** builds a (PCa,PCb) cloud item and opens the Barycentric analyser
seeded from the staged components (two or more; with fewer the analyser keeps
its own vertices to be placed). *(Until 0.9.104 several regions could be
marked at once in the scatter and, with an empty list, their means seeded the
analyser; one region is picked now — stage each as a component.)* The
components are handed to the analyser;
the cloud item holds them (`barycentric_vertices`) once its Apply has made a
map *(158; they were written onto it at once)*. Changing the scatter axes clears the staged
list, because the points are coordinates in the current axis pair.

**Tips.** PC1 usually tracks total intensity unless normalisation is on; the
interesting contrast is often in PC2/PC3. Check the scree to decide how many
components are worth keeping — once it drops off, the remaining components are
mostly noise. To compare a batch of files on the same footing, run NCPCA once,
then reuse its loadings as the fixed basis for the rest. A two-detector
(polarisation) pair is analysed as two samples per pixel, so the difference
between the detectors shows up as a component.

---

<!-- examples:begin NCPCA -->
## Worked examples on the template data kit: NCPCA

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f20_images.fimas`, item `two_populations`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

```json
{}
```

two lifetime populations: the first component carries the variance between them. It returns: the number of items it gives = 7.

<!-- examples:end NCPCA -->










<!-- parameters:begin NCPCA -->
## Parameter reference: NCPCA 3.2.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `basis` | array | `[]` |  | Optional fixed basis: rows of data-space loadings (each length = analysis window) to project onto instead of solving — reproducible batch scores |
| `bg_threshold` | integer | `10` |  | Min peak-bin counts for a pixel to be included (at least 1) |
| `bin_model` | string | `"sampled"` | `sampled`, `integrated` | How the model that places the FIR takes a bin: sampled at its start, or counted over it (the phasor points then take the FIR half a bin later) |
| `bin_radius` | integer | `0` |  | Sum each pixel's decay over the centred (2r+1)x(2r+1) neighbourhood before PCA (more photons per sample; full resolution kept) |
| `deconv_resolution_ps` | number | `0` |  | The deconvolution's cut: the time resolution of the deconvolved curves in ps (they are as a Gaussian FIR of this full width at half maximum would record them). 0 = the FIR's own full width at half maximum |
| `deconvolve` | boolean | `false` |  | Add a 'deconvolved' item: the mean and each component over the whole decay axis with the FIR divided out and a Gaussian of deconv_resolution_ps in its place |
| `fit_t0_ns` | number | `0.3` |  | Window start after the decay peak (ns; bins on an uncalibrated axis) |
| `fit_t1_ns` | number | `9.0` |  | Window length after fit_t0 (ns; bins on an uncalibrated axis) |
| `irf` | array of number | `[]` |  | A measured FIR on the data's time grid, to read the components with. Left out: irf_source, else the response kept with the item, else a Gaussian (irf_model) |
| `irf_channels` | array | `[]` |  | On an item of several channels: a measured FIR for EACH channel, one array a channel in channel order, on the data's time grid. Written by the operation when it took the channels' responses from a source or from the item |
| `irf_decay` | integer | `0` |  | Which decay of the source is the FIR when it holds several (counted from 0, in block / channel order) |
| `irf_dt_ns` | number | `0` |  | The bin width the irf array is on, when it is not the data's: it is then put on the data's time axis by time. 0 = on the data's bins. Written by the operation when it took the FIR from a source |
| `irf_from` | string | `""` |  | Written by the operation, not read as a setting: where the FIR that ran came from |
| `irf_fwhm_ps` | number | `170` |  | The assumed Gaussian FIR's full width at half maximum in ps (irf_model assumed) |
| `irf_model` | string | `"gaussian"` | `gaussian`, `assumed`, `none` | With no FIR given or kept: gaussian = a Gaussian whose centre and width are fitted to the summed decay; assumed = a Gaussian of irf_fwhm_ps, its centre fitted; none = no FIR (no phasor points, nothing to deconvolve) |
| `irf_shift` | number | `0.0` |  | A measured FIR's time shift in ns: applied as given with irf_shift_mode off, the fit's start with global |
| `irf_shift_mode` | string | `"global"` | `global`, `off` | A measured FIR's shift: global = ONE shift fitted on the summed decay; off = irf_shift as given |
| `irf_source` | string | `""` |  | A measured FIR by its SOURCE: the uuid of an item of the session, an item's name, or a file's path, tried in that order; put on the data's time axis by time, counts kept. "none" leaves the item's kept response out. On an item of several channels a source with a decay for each gives each channel its own |
| `max_component` | integer | `3` |  | Max number of principal components to output |
| `min_over_noise` | number | `1.5` |  | A component is read (its two ends, its line, its points) only where the variance of its scores is at least this many times what noise alone gives a component - the Poisson noise of the photon counts; on an item of several channels, inside each channel. 0 = every component is read |
| `noise_type` | string | `"poisson"` | `poisson`, `variance`, `none` | Per-bin noise-whitening model |
| `normalise` | boolean | `true` |  | Normalise each pixel decay to unit area first (decay shape, not brightness) |
| `rois` | array | `[]` |  | Optional ROI shape(s) on the XY plane; only pixels inside are analysed, the rest read NaN (empty = whole image) |
| `var_explained` | number | `0` |  | If >0, emit the fewest PCs whose cumulative explained variance reaches this fraction (0..1), capped by max_component |
| `window` | string | `"tail"` | `tail`, `trace` | tail: the window after the summed decay's peak (fit_t0_ns, fit_t1_ns). trace: the whole recorded trace, the rise included (fit_t0_ns / fit_t1_ns not read) |
<!-- parameters:end NCPCA -->

<!-- speed:begin NCPCA -->
## Speed and threads

**Uses the threads for part of its work** — gathering each pixel's decay is shared among the threads; the decays' covariance and its eigenvectors are computed on one core, and are most of the time. A step that looks for a FIR (the default since 3.1.0) also fits a Gaussian to the summed decay: at 256 decay bins about half a second more, growing with the number of bins and not with the image's size (irf_model none leaves it out).

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 256 × 256 FLIM image of 256 bins: 0.35 s on one thread, 0.33 s on 14. On a workstation with 16 cores (32 hardware threads): 0.36 s on one thread, 0.34 s on 32.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end NCPCA -->

## Design & implementation

*(hardened 2026-06-05; explained variance 2026-06-08; fine pass 2026-06-17,
v2.0.0; GUI built 2026-06-17; endmember staging (GUI) 2026-08-23; **Stage 3
§3.6 increment 35, 2026-09-18, v3.0.0** — the SPC path keeps every Z plane and
frame, a non-finite bin excludes its pixel instead of refusing the item,
`rois`, threshold ≥ 1 and the `variance` model agreeing between paths, bins on
an uncalibrated axis, `help_text`, the note, the closed-form test suite, and
the dialog rebuilt on the analyser frame; **35b 2026-09-18** — the base's
duplicate restrict box hidden, dialog-only; v3.0.1 — FIR (finite instrument response) for IRF in every word a user reads, the parameter names unchanged, no number moves (increment 155d5, 0.9.91, 2026-11-16); 158 (0.9.101): **Unmix → Barycentric** hands the components to the analyser instead of writing them onto the cloud item; **v3.1.0 — the FIR (Stage 4 increment 159, 0.9.103, 2026-11-18)**: the `mean` item, `window` trace, the response (a source, the item's kept one, a fitted or an assumed Gaussian) with which the mean and each component's two ends are read as phasor points, `deconvolve`; the scores, loadings and scree of a step do not move; **Stage 4 increment 159b, 2026-11-19, v3.2.0** — the `phasor_points` item; an item of more than one channel: the note on a component that is the channels' difference, each channel read with its own FIR (`irf_channels`), a component read (in the item, and in each channel) only where its scores rise above the Poisson noise of the photon counts; the dialog on the two pictures with the FIR's rows, the mean in the loadings panel, the deconvolved curves and the phasor plot of the points (0.9.104); **v3.2.1 — 162he-c (0.9.136; the review of 162he-b, H-1)**: the bin width the analysis and the response run on is the decay axis' own step (`FIMSDataItem::decay_step_ns`), not the item's record of it — an image binned along its decay before 0.9.136 recorded the unbinned width; the dialog reads the same value; no value of any other item moves)*

**What it does.** Noise-corrected PCA of the per-pixel FLIM decay (Le Marois,
Labouesse, Suhling & Heintzmann, J. Biophotonics 10(9):1124, 2017). Pixels
above `bg_threshold` peak-bin counts have their decay (inside the
`[fit_t0_ns, fit_t1_ns]` window after the peak) **whitened** for photon noise,
then projected onto the leading principal components. Outputs one `PCn` score
map per component, a combined `loadings` item, and an `explained_var` scree.

**Sample model.** Every (x, y, Z plane, frame, channel) position is one
sample; one PCA is solved over all of them. That is the point for a time-lapse
or a spectral stack (one basis, comparable scores) and is stated in
`help_text`. Per-axis keep·sum·pick pooling, as Phasor has, is not offered.

### v3.2.0 (Stage 4 increment 159b) — the points as an item; an item of more than one channel; the dialog

Kai's rulings of 2026-11-18 (night) on 159's six questions: the deconvolution's
cut stays the Gaussian put in the FIR's place; the shift can be given, 0 = no
shift; on an item of more than one channel **both** — the note says a component
may be the difference between detectors, and each channel is read with its own
response; the dialog on the two pictures; the Display panel's `ch` row.

**What a one-channel item's step gives**: the score maps, the loadings, the
scree, the mean and the deconvolved item are what they were, to the bit (44
steps on `cell1_-075um.sdt`'s two blocks and two twins against the 0.9.103
library). New there: the `phasor_points` item; and the note's reading says
which components are read (Kai, 2026-11-19: the test on a one-channel item
too) — a component that is not read has no ends in the note where 0.9.103
gave them.

**`phasor_points`.** The readings were in the note alone; the dialog's views
read the result's ITEMS (so a re-opened result shows without a recompute), and
a plot of the points needs them as numbers. One entry of the channel axis a
point (the mean, then each component's low and high end), five values on a
parameter axis (`g`, `s`, `tau_phase_ns`, `tau_mod_ns`, `score`); after the
`mean` item, before `deconvolved` (which stays last). No FIR, no item.

**More than one channel.** `ncpca::Result::between_channels` (always, for an
item of several channels): Σ_c n_c (s̄_c − s̄)² over Σ_i (s_i − s̄)², per
component. With `extend_trace`: `Result::channels`, one `ChannelTrace` a
channel — the channel's summed decay (the same samples as the item's, a
second sum: the item's own is added up as it was), the mean of its analysed
decays, its mean score and the 1st / 99th percentile of its scores, and its
components. **A channel's component is the regression of that channel's
decays on that component's score alone**, centred on the channel's mean
score: mean + (score − mean score) × curve is the average decay of the
channel's pixels at that score. The joint regression on all K was written
first and measured: its curves are the partial effects at fixed OTHER scores,
which no pixel shows (inside one channel the pixels differ along fewer
directions than K — two species mixed in changing shares put them along one
line in score space — and the other scores there are mostly noise) — on the
two-channel twin the species read 0.851 / 2.876 ns in channel 1 for 1.000 /
3.300; component by component, 0.999 / 2.998 (the long one short by the blank
ends of the axis, as on one channel). Image and photon collectors alike
(photons = image to 1e-10 on a two-channel photon twin).

**Where the pixels do not differ along a component** (the review of 159b;
Kai's rulings of 2026-11-19). The regression on one score has a failure of
its own: where the scores are only noise, the slope is the decays' noise
along the component's own shape, and when that shape is a coherent curve —
the difference between two detectors, say — its two ends lie far enough
apart to pass the 0.01 guard and the line through them reads lifetimes no
pixel has (the review's twin of 1.0 and 3.3 ns: 0.63 and 2.92 ns in channel
0, where the channel analysed alone says "too close for a line"). The same
holds for a one-channel item's weak component: on block 0 of
`cell1_-075um.sdt` 0.9.103's PC1 line met the lifetime curve at 1.13 and
3.40 ns binned 16 × 16, 1.39 and 3.46 at 8 × 8, 1.77 and 3.57 at 4 × 4, 2.21
and 3.84 at 2 × 2, 2.33 and 4.18 unbinned — it moves with the noise.

*Which noise* (Kai: "it depends on how the noise is defined. For FLIM data I
usually compare the tail end noise to the estimated Poisson noise"). Two
were measured. **The Poisson estimate** (`spread_over_noise`, `Result::
score_noise`): a row's value is y′ = n / (noise · area), so a bin's Poisson
variance is y′ · row_scale / noise, and a score's is Σ_t (u_t − c)² of that,
c = u · y′ under the unit-area normalisation (dividing by the area moves
every bin when one moves); averaged over the rows — over a channel's rows
for a channel. **The spread** of the noise-only directions: the median
eigenvalue of the whitened covariance (`Result::noise_var`), known only
where noise fills at least half the rank. On his file the two agree: for the
components that are only noise the Poisson estimate over the median
eigenvalue is 0.998–1.010 from unbinned to 8 × 8 (1.05–1.07 at 16 × 16, where
1 024 rows against 185 bins pull the median down) — **his data's noise is
Poisson noise**. The Poisson estimate is the one used (it is his criterion,
it is each component's own, and it needs no noise-only directions); the
spread is the floor under `noise_type` variance / none. `over_noise` = the
scores' variance over the floor times `(1 + √(P / rows))²` — the most a
component that is only noise reaches for being picked as a largest one
(`Result::over_noise` for the item, `ChannelTrace::over_noise` inside a
channel). Measured (two seeds each):

| | PC1 | PC2 | PC3 |
| --- | --- | --- | --- |
| one channel, ONE species, 400 / 4 000 / 54 000 photons a pixel | 0.90–0.99 | 0.97–0.99 | 0.95–0.97 |
| one channel, two species, 400 / 4 000 / 54 000 | **3.0 / 40.6 / 542** | 0.93–1.00 | 0.92–0.98 |
| two channels, ONE species, channel 1's response later (PC1 = the difference): inside channel 0 / 1 | 0.68 / 0.68 | 0.83–0.93 | 0.83–0.93 |
| two channels, two species, 54 000 / 32 000: inside channel 0 / 1 | **339** / **287** | 1.7 / 9.1 | 0.87 / 0.91 |
| `cell1_-075um.sdt` block 0: unbinned, 2 × 2, 4 × 4, 8 × 8, 16 × 16 | 0.96, 0.97, 1.00, 1.18, **1.83** | 1.00, 1.00, 0.99, 0.99, 1.02 | 1.00, 0.99, 0.99, 0.98, 0.98 |
| block 1, the same | 0.97, 1.04, 1.29, **2.19**, **4.86** | 1.00, 1.00, 1.00, 1.03, 1.26 | 0.99, 1.00, 0.99, 1.00, 0.99 |
| the two detectors as channels, 8 × 8: inside channel 0 / 1 | 0.91 / **2.02** | 0.97 / 1.05 | 0.89 / 0.90 |

A component that is only noise reads 1.03 or less; `min_over_noise` is the
user's (Kai: "1.5 is a safe threshold. If the noise level can be adjustable
by end user, it would be better"), `kLeastOverNoise` = 1.5 its default (the
scores' variance then holds at least about as much signal as noise); 0 reads
every component. `hold_back_noise` gives a component under it no ends, in `read_points` and in
`read_channel`; the curves themselves (the `deconvolved` item) are kept as
they come out.

`ops/irf_source.h`, `resolve_channels`: a response for each channel as the
step's `irf_channels` — the step's own; a named source of at least as many
decays as channels, in order; the item's kept responses when it keeps one for
a channel of its own. Otherwise `resolve()` as before: the one response, for
every channel. The stored step holds what ran, and follows the item again
when it ran on the item's kept responses (run again on an item that still
keeps some, the item's are read anew — a test runs the stored step three
times; the review found the second run reading a fitted Gaussian). Arrays the
step holds beside a named source that serves every channel give way with a
sentence. `ops/ncpca_fir.h`: `read_channel`,
`deconvolve_channel` (the one-channel functions' arithmetic on a channel's
curves), the notes. The plugin places each channel's response on that
channel's summed decay (`make_response` with that channel's array) — a
measured FIR's shift, a Gaussian's centre and width.

**Measured** (`claude/stage4-159b-measurements-before-staging-2026-11-19.md`):

| | 0.9.103 | 3.2.0, channel 0 | 3.2.0, channel 1 | each block alone |
| --- | --- | --- | --- | --- |
| `cell1_-075um.sdt`, the two detectors as channels, the kept foil: the fitted shift (bins) | −0.24 | −0.11 | +0.68 | −0.11 / +0.68 |
| the mean by phase (ns) | 3.078 (one point) | 3.056 | 3.413 | 3.056 / 3.413 |
| the variance of the channel's scores over Poisson noise alone, PC1 / PC2 / PC3 | — | 0.91 / 0.97 / 0.89: none read | 2.02 / 1.05 / 0.90: PC1 read (3.361 → 3.468 ns) | block 0 alone 1.18: none read; block 1 alone 2.19: PC1 read |
| two-channel twin (3.3 / 1.0 ns; channel 1 behind the foil's shape, 0.4 ns later): the mean | 2.697 (one point) | 1.990 (truth 1.990) | 2.028 (truth 2.027) | — |
| its species line meets the curve at | 1.103, 2.760 | 0.998, 3.110 | 0.999, 2.998 | — |
| deconvolved mean against the species behind a Gaussian of the cut (cos) | 0.9776 (one curve, two onsets) | 0.999997 | 0.999980 | — |

**The dialog** (`ncpca_dialog.{h,cpp}`): on the base's two pictures
(`enable_two_pictures`; `pictures_result` = PC1 of the set shown), the FIR's
rows (`IrfSourceRows`: one row; two on an item of two channels — the rows RT
has, channel 0 and channel 1 for its parallel and perpendicular — with
`shows_kept()`: rows that hold what the item keeps send nothing, so the
operation reads the item's responses channel by channel), `NoFirRow`,
`bin_model_box`, the shift's tick and box, `window`, `deconvolve`; the mean in
the loadings panel; `NcpcaPointsView` (a `PhasorView`) for the points; the
deconvolved curves; the readout in a scroll area. Offscreen cell
`h/c159b/cell/d159b.cpp`. After the review: `same_output_set` (a hook of the
base's `adopt_into_base`, which pairs a re-tune's items with the inspected
result's by position when the counts are equal — NC-PCA says the two are the
same set only when each pair is the same kind of output, so one component
fewer and the deconvolved item more is a new result, not curves under a map's
name); a re-opened step's recorded regions stay while the input is the one
they were recorded on, the list's caption says so, and a row picked by mouse
or keys ends them; a step naming one decay of a source for both channels
re-opens as "same as the first"; rows filled from the item's own response and
not touched send nothing (`from_kept_`).

**Tests.** `test_ncpca` 40 → 49 (`NCPCA159b.*`, nine): the points item holds
the note's numbers; each channel read with its own response (the twin's truth
a channel, 0.9.103's one point wrong); the note on the channels' difference;
a channel's curves are its own sums and photons give the same; where the
responses come from (the step's arrays, a named source, the kept ones — the
stored step run three times follows the item —, what gives way, the refusals);
a component with no spread inside a channel is not read (one species: PC1 the
channels' difference, no ends, no line; two species: read, with the number;
`noise_type` variance: the floor is the noise-only components); a one-channel
item's components are read where they rise above the Poisson noise (two
species: PC1 read, PC2 and PC3 not, no point for them; one species: none);
`min_over_noise` moves only what is read (0: every component; 100: none of
a twin's; the default written out = the default; refused when negative or
not a number); the deconvolved item's layout, each channel at its own FIR's
width, and a width asked for.

**Not done.** A shift GIVEN for each channel (`irf_shift` serves every channel
under `irf_shift_mode` off). An item of more than two channels has one FIR row
in the dialog (the item's kept responses still serve each channel; a pick is
one response for all). A real photon file. `t_rep_ns`. A preview left in the dialog when the Data item box moves while Calculate
runs (the base's, every analyser dialog's).

### v3.1.0 (Stage 4 increment 159) — the FIR

Kai, 2026-11-14: "NCPCA currently has no FIR expressed in it; it would be
helpful to be able to either include the FIR or deconvolve the FIR from the
principal components." The design note of 156b
(`claude/stage4-156b-ncpca-fir-design-note-2026-11-17.md`) measured the
options; his rulings of 2026-11-17: **C1** both (the phasor points with the
FIR, and the deconvolved loadings); **C2** the default window stays the tail;
**C3** with no response kept and none given, "fitted 170ps with adjustable
width as default is better. The principle components are exp decay, the fir
should be deconvolved or reconvolved"; **C4** the deconvolution's cut "flexible
to let the end user decide. The default can be set as the half width"; **C5**
a foil's late part "is shg response, it should be part of the FIR". And: the
mean decay an output beside the loadings.

**What does not move.** The scores, the loadings and the scree of every step:
`ncpca::core()` is as it was but for two things it now also returns (the mean,
the scores' percentiles). Measured before staging on both blocks of
`cell1_-075um.sdt` binned 8 × 8 and on the two twins, six steps each (the bare
step, five components, `bin_radius` 1, `variance`, `normalise` off with
`var_explained`, another window): every score map, loadings item and scree of
0.9.102 and of 0.9.103 hash the same: 24 steps, 128 items. The outputs a step
had keep their places: the `mean` item comes after the scree, the
`deconvolved` item last.

**The curves over the whole axis** (`ncpca::Options::extend_trace`,
`Result::trace_mean`, `trace_loadings`). The default window starts 0.3 ns
after the peak: the rise, where the response is, is not in it — and C2 keeps
that window. So the components are *carried* over the whole axis instead of
re-solved on it: with the scores in hand, one more pass over the analysed
pixels' whole decays (image) or over the photons (never a row of the whole
axis per pixel: K + 1 curves) accumulates Σ x and Σ score·x, x the pixel's
whole decay scaled as its row was, and the curves are the least-squares
regression of the decays on each component's scores (a solved basis' scores
are orthogonal, so each component by itself). Inside the window they are the
mean and the loadings again (to 1e-5; the test holds a pixel's whole decay to
mean + Σ score × curve at 2e-5); outside it they are what each component
looks like there. They are linear in the decays, so each is the FIR
convolved with a shape — which is all the two readings need. Under a **fixed
basis** the scores are projections on rows that need not be orthogonal: a
pixel is then not mean + Σ score × row, and a regression on such scores gives
other curves than the rows (the review: eleven times a row's size on a
two-exponential basis). So a fixed basis' components are not carried and not
read: the note gives the mean's point alone and says why, and `deconvolve`
gives the mean alone. A component with no spread (more components asked than
the decays have) gets a curve of zeros.

**The response** (`ops/ncpca_fir.h`, `make_response`). A step's `irf` /
`irf_source` / the item's kept response goes through `ops/irf_source.h`
(`resolve`, as Exp Fit's: on the data's grid by time, the stored step holding
the array that ran); an `irf` array of another length than the axis, or with a
value that is no number, is refused. ONE shift is fitted on the item's summed
decay (`fit::fit_irf_shift_windowed`, the live window's bins; the linear and
the periodic fit, the periodic taken when its reduced χ² is under half the
linear's — `fit::no_fir_response`'s rule). None given: `fit::no_fir_response`
— RT's function and RT's default (`gaussian`: centre and width fitted;
`assumed`: the width held at `irf_fwhm_ps`), used only when it beats no
response. `bin_model` is the placing fit's; the phasor points take the
response at `fit::closed_form_shift_bins`.

**How many lifetimes place it** (the independent review's one High finding).
Built first: two lifetimes, because an NC-PCA image is a mixture. On a summed
decay of ONE species the second lifetime, free, ran to a fraction of a bin —
where a reconvolved exponential is the response again — and acted as a delay:
2.500 ns read 2.409 under the fitted Gaussian, and 2.418 with the TRUE
response under `integrated` (its shift fitted +0.63 bin for 0.00), at a lower
χ² than the one-lifetime fit, so the χ² could not tell. Now: both fits are
made, no lifetime of either may go under the larger of four bins and 0.2 ns
(`tau_floor_ns`, a new last argument of `fit_gaussian_irf`,
`no_fir_response` and `fit_irf_shift_windowed`; 0, their default, is the bound
there always was — RT does not set it), and the two-lifetime fit is taken when
its χ² is under 0.9 of the other's. Measured (5.5·10⁷ photons, noise-free and
Poisson; the truth is the same decay read with the true response): one species
2.5 ns → 2.503 (bare step), 2.500 (assumed), 2.493 (true response), 2.494
(integrated) for 2.496; 4.0 ns → 4.002 / 4.000 / 3.989 / 3.992 for 3.992;
2.2 + 2.5 ns → 2.342 / 2.339 / 2.332 / 2.333 for 2.335; 3.3 ns with 30 % of
1.0 → 2.011 / 2.007 / 2.004 / 2.004 for 2.004. The fitted shifts of the true
response: +0.50 to +0.52 bin under `sampled`, 0.00 to +0.02 under
`integrated`.

**A — the phasor points** (`read_points`). The first Fourier coefficient of a
curve over the whole axis, by `fit::chan_phasor_of` — the sum RT and RT_phasor
transform their channels and responses with, a lambda of RT's until now and
one function since (same arithmetic in the same order: RT's and RT_phasor's
maps on a two-detector twin hash the same before and after, eight steps) —
divided by the response's, and the sampled inversions of `math/phasor.h` for
the lifetime. For each component the two ends are mean + score × curve at
the scores' 1st and 99th percentile. Where the line through them meets the
sampled arc is found by a scan and bisection; ends closer than 0.01 on the
plot get no line (a noise component's are 0.001 apart on the twin).

**B — the deconvolved curves** (`deconvolve`). Each harmonic of a curve is
divided by the response's and multiplied by a Gaussian's of
`deconv_resolution_ps`: the response out, a clean Gaussian in. A hard cut at
period / (2 × resolution) — what the design note measured — was built first
and dropped: it rings (a negative lobe of 8 % of the peak before the rise on
the twin, at every cut). With the Gaussian the curves are the species' decays
behind that Gaussian (cos 0.999997 on the twin, no lobe), and "the default is
the half width" (C4) means: nothing sharper than the instrument gave, the
response's own shape out. Harmonics are kept while the Gaussian passes 1e-3
and the response 1e-2 of their first; a resolution finer than those harmonics
carry is taken as the finest they do (asking 100 ps of a 288 ps response rang
at −16 %), and the note says so. The response is divided with its peak moved
to bin 0, so a deconvolved decay stays where the data rise. Bins outside the
live window hold NaN.

**Measured before staging** (`claude/stage4-159-ncpca-fir-measurements-before-staging-2026-11-18.md`
has the tables). The twin: 64 × 64 pixels of 3.300 and 1.000 ns, the short
one's share 0 to 0.6 across x, 54 000 photons a pixel, counted over 256 bins
of one 12.5 ns period, the pulse at 2.15 ns; behind a 170 ps Gaussian, and
behind the measured foil's shape.

| the line through PC1's ends meets the lifetime curve at (truth 1.000 / 3.300 ns) | 170 ps Gaussian twin | the foil's-shape twin |
| --- | --- | --- |
| the bare step: a fitted Gaussian | 1.003 / 3.297 (174 ps found, χ² 8) | **1.513 / 3.174** (288 ps found, χ² 241: "that fit is poor" in the note) |
| `irf_model` assumed, 170 ps | 1.000 / 3.300 | **1.607 / 3.077** |
| the true response given, its shift fitted | 0.997 / 3.303 (+0.50 bin) | 1.000 / 3.303 (+0.49 bin) |
| … `irf_shift_mode` off | 1.041 / 3.262 | 1.044 / 3.263 |
| the same with bins 0–8 and 248–255 blank: the bare step | 1.003 / 3.104 | 1.520 / 2.909 |
| … the true response given | 0.997 / 3.109 | 0.999 / 3.042 |

On `cell1_-075um.sdt` (each block binned 8 × 8; the foil
`FIR_Alfoil_noDGT_790nm_002.sdt`, its decay 0 for block 0 and decay 1 for
block 1):

| the mean decay's lifetime by phase | block 0 | block 1 |
| --- | --- | --- |
| the bare step: a fitted Gaussian | **4.830 ns** (276 ps, χ² 252) | **4.789 ns** (303 ps, χ² 402) |
| `irf_model` assumed, 170 ps | 4.988 ns | 4.992 ns |
| the foil, its shift fitted | 3.056 ns (−0.11 bin, χ² 249) | 3.413 ns (+0.68 bin, χ² 54) |
| the foil, `irf_shift_mode` off | 3.038 ns | 3.548 ns |
| PC1's two ends, with the foil | 3.181 → 2.942 ns | 3.488 → 3.345 ns |

The two blocks are the two polarisation detectors: their decays differ by the
anisotropy's, and the total intensity's lifetime lies between them (RT_phasor
reads 3.33 ns on the pair; a third of block 0's and two thirds of block 1's is
3.29). The shift RT fits for the pair on the parallel channel is −0.11 bin, as
here for block 0; block 1's decay has a rising term, which the shift fit is
known not to read reliably (`irf_shift.h`).

Deconvolved at the default cut (over the bins that hold values): with a
Gaussian FIR the curves are as recorded (the twin: the mean's cos against the
species behind that Gaussian 0.999997, PC1's 0.999990, with the blank bins or
without; noise × 0.80). With the foil's shape and the true response the mean
and PC1 are the species behind a 272 ps Gaussian (cos 0.999983 / 0.999978 with
the blank bins, 0.999997 / 0.999989 with the whole period; noise × 0.83),
where a fitted Gaussian leaves the tail in (PC1 cos 0.991). 100 ps asked of
the 174 ps Gaussian is limited to 140 ps (noise × 1.8); 150 ps of the foil's
shape to 194 ps (× 2.2). On
the file, block 0 with the foil: a straight line through ln(mean) from 0.3 ns
after the peak over 7 ns reads 4.33 ns as recorded and 3.38 ns deconvolved
(block 1: 4.38 and 3.37); with the fitted Gaussian it stays 4.33. PC1, PC2 and
PC3 come out 1.29, 0.82 and 0.77 times their size (block 1: 1.32, 1.24, 1.07).

**Not built, or left.** NC-PCA's dialog (159b: the two pictures, the response
row, a phasor plot of these points, the deconvolved curves). One response for
every channel of an item: a two-detector item's pair is not taken channel by
channel (the samples are pooled into one analysis). No `t_rep_ns`: the decay
axis is taken as the laser period, RT's closed form at its default. The
unrecorded ends of the axis count as zeros in the points and in the division
(RT_phasor's limit; Phase B). The readings are in the note, not in an item.

**Tests.** `test_ncpca` 26 → 40 (`NCPCA159.*`, fourteen): the FIR moves no
score, loading or scree (six steps, to the bit) and the mean comes after the
scree; a pixel's decay is the mean plus score × loading, in the window and
over the whole axis; photons give the same whole-trace curves; `window`
trace; the phasor points read the two species (the true response with its
shift fitted, under either bin model; the bare step; the assumed Gaussian;
the response left where it was given reads the short one 4 % long, and given
half a bin on reads it again); one species is read as it is by every
response; the mean's point lies on the chord between the species; a fixed
basis reads the mean alone; a component with no spread does not spoil the
others; data with no rise get no response; deconvolved at the response's own
width a tailed response gives the species behind a clean Gaussian (cos >
0.99995, no lobe under 0.2 %), a finer resolution than the response carries
is limited and said; the unrecorded ends hold no value; what cannot be is
refused with its reason (a value of another kind, an `irf` of another
length) and a response named by an item is stored with the step; a poor
placing fit says so. Three older tests read the scree as the last output: by
name now.

### v3.0.0 (§3.6 increment 35) — what was measured and what changed

Measured BEFORE on the exact fixtures (`ncpca_before` harness, v2.0.0):

| Case | v2.0.0 |
|---|---|
| Two exact populations, none / poisson / unit-area | closed form to float precision (the PCA core was right) |
| SPC vs ND, same 4×2 scene | identical (0/8 cells differ) |
| **SPC with Z (3×2×nz 3×nf 2)** | **12 of 36 samples; planes 1–2 all NaN; the raw counter 1 = (frame 0, z 1) read as frame 1** — NTC 1.3.0's shape |
| **One NaN bin in one pixel** | **the whole item refused: "not enough foreground pixels"** |
| **Threshold 0 with an empty pixel** | **ND admitted it as a sample (a −mean outlier shifting every score), SPC could not: 8 vs 7 samples, s(0,0) 0.019 vs −0.078** |
| **`variance` model with a background pixel** | **ND (all positions) vs SPC (foreground) differed, even in sign: 1.996 vs −2.598** |
| Uncalibrated axis, defaults | a 9 ns span invented (P 15, "step 0.562 ns") |
| Flat image | refused, but as "not enough foreground pixels" |
| TTT01.sdt (512²×256, dt 0.0489) | 533 px at threshold 10, explained [0.0146, 0.0143, 0.0137]; 125 134 px with bin 1 |
| cell1_c17.spc (768×1018, 2 frames, 163 938 photons) | threshold 3 → refused; threshold 1 + bin 1 → 22 836 px, frame 1 empty (the file's photons are all in frame 0) |

The changes, all in `core/math/ncpca.{h,cpp}` (both collectors now live
there; the plugin is a wrapper) and the plugin:

- **Z and frames from the photon's frame counter** (`spc_split_frame`); the
  foreground index and the histogram fan-out are dense arrays (8 bytes per
  scan position) in `run_nd`'s element order, so the SPC rows are the ND rows
  — and the same scene as photons reproduces the image path **bit for bit**
  (asserted with `EXPECT_EQ`, including on a Poisson field of random integer
  counts).
- **NaN policy.** The global decay is a nansum and the peak search skips
  non-finite bins; a candidate whose window (binned) holds a non-finite bin is
  dropped and counted in the note. A PCA sample cannot have an absent
  variable, so exclusion — not zeroing — is the honest choice.
- **`rois`** (`RoiInputMode::OptionalRestrict`, `Mask`): only positions inside
  the mask become samples (the basis is found from the region); the peak and
  the Poisson noise scale still come from the whole item, as in the original
  method ("the norm is estimated including the background").
- **Threshold ≥ 1 on both paths**; **`variance` whitens over the foreground
  rows on both paths** (v2's ND path took every position, its SPC path the
  foreground). Shared `noise_scale()`.
- **Uncalibrated axis reads the offsets as bins** (the GatedInt/NTC
  convention, Kai 2026-09-15); the loadings axis then says `t (bins)`.
- **`canApply` needs ≥ 2 positions** (a bare decay has nothing to compare; a
  loadings item of two or more components passes). **`Result::fail`** says why a run produced nothing (no
  decay axis / fewer than 2 foreground pixels / no variation / cancelled).
- **`help_text()`** with a `### key` per parameter; `basis` and `rois` have
  schema defaults; the **note** on every output.
- After: every plane and frame of the Z-stack scored and equal to ND; the NaN
  pixel alone NaN and the other seven identical to the scene without it; 7 == 7
  samples at threshold 0; `variance` identical between paths; P 10 in bins;
  the **TTT01 fingerprints byte-identical** before/after (single plane, single
  detector, no NaN — the control).

**Deltas from `op_NCPCA.m`** (recorded; MATLAB is not the reference):
`fit_t0`/`fit_t1` are stored but never used in `calculate_NCPCA` (it PCAs the
whole decay) — C++ windows `[peak+t0, peak+t0+t1]`; MATLAB normalises by the
whitened decay's **max**, C++ by unit **area**; MATLAB "centres" by
subtracting each *sample's* mean over bins and projects uncentred data, C++ is
per-variable centred PCA; MATLAB keeps background pixels as zero columns, C++
excludes them; MATLAB's threshold is `>`, C++ `>=`; no `var_explained`, scree,
bin radius or fixed-basis reproducibility in MATLAB. The whitening itself —
√(mean count per bin over every scan position), Poisson scaling — matches.

**Cross-checks.** The two-population closed form (rank 1: PC1 = the sign-fixed
unit difference, explained [1, 0, …], scores ±(M_other/M)‖a−b‖), the
three-population rank-2 identity, and an independent NumPy implementation on
the 16×16 Poisson field (explained equal to 8 digits, scores to 4e-9,
loadings to 5e-7; d′ = 11.0 between 1.2 ns and 2.4 ns at 300–900 photons).

**Whitening, then unit area.** The whitened row is `n_t/σ_t` with
`σ_t = √(mean_t)`; a per-pixel area normalisation after it scales the whole row,
so the noise stays uniform across bins within a pixel (what the whitening is
for) while brightness leaves the analysis. The `variance` model divides each
bin by its standard deviation over the analysed pixels — a correlation-matrix
PCA that removes signal variance too; demonstration only.

**Eigen solver.** `SelfAdjointEigenSolver` on the P×P covariance (accumulated
upper-triangle, O(M·P²/2), centering hoisted per row); unit eigenvectors are
sign-fixed (largest lobe positive) for run-to-run reproducibility.

**Loadings output.** A single `loadings` item — the decay-shape basis per
component in **data space** (eigenvector × noise). TCSPC innermost, calibrated
to the window (origin = window start), × PC index on the **channel** axis, so
the DecayPanel overlays PC1..PCn and a downstream phasor / fit can read a
loading as a decay. A preset basis is emitted re-whitened and unit-normalised,
so it can differ from the input by a scale.

**Component-count selection.** `var_explained` (0..1, default 0=off) emits the
fewest PCs whose cumulative explained variance reaches the threshold (capped
by `max_component`); the `explained_var` scree still lists **all** computed
components.

**Preset basis.** `basis` (rows of data-space loadings, each = window length)
skips the eigen-solve and projects onto that fixed basis. Self-consistent: a
dataset's own loadings reproduce its scores. A wrong-length basis solves
fresh and the note says so (never hard-fails a batch).

**SPC path.** NCPCA's criterion *is* the decay, so per-pixel decay histograms
are unavoidable — the one legitimate exception to the no-densify rule. Three
photon passes: the global decay (peak + window), peak-bin counts per position
(foreground), then the in-window photons into the **foreground positions'
rows only** (never the full grid). Memory 8 bytes per scan position plus
4·M·P for the rows. Progress and cancel through the reporter.

**Neighbourhood bin (`bin_radius`).** Each position's analysed decay is summed
over the centred `(2r+1)²` window before PCA (more photons per sample, full
output resolution). The foreground test uses the binned peak; the Poisson
noise scale picks up the window-area factor. ND sums the grid neighbourhood;
SPC fans each photon out to the foreground positions whose window covers it.

**Params.** `fit_t0_ns/fit_t1_ns` (window, default 0.3–9 ns; bins when
uncalibrated), `bg_threshold` (counts, default 10, ≥ 1), `max_component`
(default 3), `noise_type` (`poisson`|`variance`|`none`), `normalise` (unit
area, default true), `bin_radius` (default 0), `var_explained` (default 0),
`basis` (default []), `rois` (default []).

**Outputs (one node).** `PC1..PCn` score maps (RESULT_ND, TCSPC dropped,
NaN below the threshold / outside the region / non-finite) + `loadings` +
`explained_var`; the note on each.

**GUI (rebuilt 2026-09-18 on the analyser frame, §8).** `NCPCADialog` calls
`enable_analyser_frame()`: the form beside the **Result** box (0.2.175, Final
Pass Principles §9: a column per component — its share of the variance and the
cumulative share, grey for one computed but not emitted — over the operation's
own account of the run, which was a line at the bottom of the dialog), the shared
action row (Copy / Paste / Calculate / Apply / Apply — new / Cancel / Close — Cancel stops a run, Close closes, 0.9.118), then the
result — the scree and
the loadings `DecayPanel` on one row, the PC-score `PCScatterView` (parameter
ROIs, Cₙ, Unmix) beside the shared `AnalyserPane` (the PC maps behind the
output selector, the draw tools, the region list) on the next. **Every view
reads the result items**: the transient set after Calculate
(`on_preview_ready`), the stored set of the inspected result in analysis mode
(`stored_result_ids()` — the base result's node outputs) — so a saved result
re-opens without a recompute, the photon path previews like the image path,
and the picture on screen is the result Apply keeps. The live in-memory
recompute on every control change (v2's `PCMapView` + debounce) is gone with
it. The pane's region list *is* the dialog's Region ROIs list (multi-select:
rows highlight in the scatter, seed the unmix, and — with **Restrict to
selected region(s)** ticked — become `rois`). `load_params` resets every
absent key to the op's default (v2 read `bg_threshold` 0 and `normalise`
false when absent, where the op runs 10 / true), matches a recorded region
with the shared `find_recorded_roi` and says so in amber when one is gone.
Measured offscreen (`output/agent/harness/ncpca_gui35.cpp`, 64/64): Calculate
→ 5 transient items, PC1 in the pane, scree [1, …], 64 scored pixels in the
scatter; a parameter change makes the preview stale and a second Calculate
replaces it; Cancel → store and graph back to baseline; Apply → 4 permanent
items and the dialog flips to analysis mode on the stored result, banner
green; route 2 on the stored PC2: views filled with nothing computed,
`build_params()` == the recording, Apply–update silent and the node identical;
`rois` restrict → 24 of 64 positions, recorded, re-opened with the region
selected and the box ticked; Paste onto a twin == recording; a region-bound
paste onto an item without the region → amber naming the region, the rest of
the form taken; an SPC input previews (64 scored pixels, "photons" in the
note); a region drawn on the pane lands on the input and in the list.

**35b — what the mouse found on 0.2.93 (2026-09-18, dialog-only; app 0.2.94).**
Walked on Kai's machine (M1, 32×32×256 × 2 ch, autosave session): Calculate →
the three PC maps in the pane's selector, scree [0.85, …], loadings, the
2048-point scatter, the note ("2048 of 2048 positions analysed"); a rectangle
drawn on the pane landed on M1 at once (main viewer + ROI Manager "Scan 4",
110 px) and lit up in the scatter as a highlighted group with its mean marker;
Restrict + Calculate → "220 of 2048 positions analysed (inside the region)"
(110 px × 2 channels), the map blank outside; Cancel left the tree as it was;
Apply → five items and the dialog flipped to analysis mode under a green
banner; route 2 on `_PC2` → every view filled with nothing recomputed. **One
defect:** the base `OpDialogBase` builds its own ticked *"Restrict to selected
ROI (n selected)"* box for any op that declares ROI input while a ROI is
selected on the item, and injects `rois` on Apply on its own — so the dialog
showed two restrict boxes, and with this dialog's own box unticked the run was
still restricted ("220 of 2048 … inside the region"). The offscreen harness
had not seen it because no ROI provider is installed there. Fixed as NTC and
GatedInt do (hide + untick the base box in the ctor); the harness now installs
a ROI provider and asserts one restrict control and a whole-image run when it
is unticked (`ncpca_gui35` 67/67; 9 failures on the unfixed objects). Seen and
left: the pane's output selector returns to PC1 after every Calculate (the
pane's own behaviour); the main viewer keeps the draw tool armed after the
dialog closes (shared with NTC/GatedInt).

**Endmember staging (2026-08-23, dialog-only).** The Unmix→Barycentric
hand-off's persistent staging list (`comp_list_`): explicitly added (PCa,PCb)
mean points, labels re-numbered C1..Cn at hand-off; `launch_barycentric()`
seeds from the staged list first and falls back to the live region selection's
means. Cleared on a scatter-axis switch. The cloud item is now built from the
two PC map items over every plane.

**Tests.** `tests/core/test_ncpca.cpp`: the v2 suite (`NCPCA.*`, kept) and
`NCPCA36.*` — the two-population closed form under none / poisson / unit-area
whitening (scores, loadings, explained, the calibrated axis), three
populations rank 2, SPC == ND bit for bit, the SPC Z-stack (36 of 36, every
plane equal to ND, the note), two detectors, the NaN bin excluding only its
pixel, threshold ≥ 1 on both paths, the variance model agreeing, bins on an
uncalibrated axis, `rois` (the two-population closed form inside the region,
NaN outside, SPC equal), a flat image refused, `canApply` on one position and
on a scatter table, the note, the batch contract (10 keys with default +
description + `###` heading — 23 since 3.1.0; every key from JSON; `describe_params`), and the
Poisson field (every pixel its own draw; d′ > 4; SPC == ND on random counts).
26 tests.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
