# Phasor

*FIR, here and in the program, is the **finite instrument response**: the instrument's own response to the
excitation pulse — the IRF of other programs. The parameter names keep `irf`.*

**What it does.** Converts each pixel's fluorescence decay into a point `(g, s)`
on the *phasor plot* — a fit-free way to read lifetimes. A pure
single-lifetime pixel sits on the half-circle from `(1,0)` to `(0,0)` (the
"universal semicircle"); long lifetimes sit near the origin, short lifetimes
near `(1,0)`; a mixture of two species sits on the straight line between them.
It works on both image stacks and single-photon (SPC) data.

**When to use it.** For quick, model-free lifetime contrast and for separating
two species (e.g. bound vs free indicator) without fitting. Pairs well with
ExpFit when you want both a robust overview (phasor) and explicit lifetimes
(fit).

## At a glance

**What it is for.** Phasor turns each pixel's decay into one point `(g, s)` on
the phasor plot, with no fitting, and derives two lifetimes from that point. It
works on dense images and on photon (SPC) data that have a TCSPC (decay) axis.

**When to use it — and when not.** Use it for model-free lifetime contrast, for
separating two species without a fit, and at photon counts too low to fit. When
explicit fitted lifetimes and amplitudes are needed, use `ExpFit`. The operation
refuses an item with no TCSPC dimension, which includes point tables.

**Choosing the parameters.** Four ways of setting time zero. The first two
calibrate against something measured and are the ones to trust; the last two
are what there is without it:

1. `irf` — the measured instrument response on the data's own time grid. The
   response is divided out; what is left is the decay's own phasor, for every
   harmonic. `t_duration_ns` is then the laser's period (12.5 for 80 MHz, 25
   for 40 MHz) whatever the width of the capture window; left out, it is taken
   from the repetition rate the file recorded, else the span of the decay axis.
2. A reference dye of known lifetime (`calibrate` with `cal_tau_ns`,
   `cal_g_meas`, `cal_s_meas`): the same, for the first harmonic only. Read
   the reference's `g` and `s` from a run with `phase_ref: "irf"` and nothing
   else given (see *Instrument calibration* below).
3. Nothing — the default. Time zero is the peak of the item's summed decay,
   the sum runs from the peak to the end of the decay, and with `t_duration_ns`
   left out the period is the length of that stretch. A single lifetime then
   comes back as it is (2.00 ns for 2.0 behind a response 0.24 ns wide). The
   response still present in the first bins is what limits it: 2.03 behind a
   0.7 ns response, 0.55 for a true 0.5 behind the same, and a mixture with a
   fast component reads a few per cent long. The frequency is the window's,
   not the laser's — give `t_duration_ns` to fix it; the sum still starts at
   the peak and never goes round to the bins before it.
4. An assumed response, the **auto FIR** — `phase_ref: "assumed"` (since 1.11.0;
   *Auto FIR* in the dialog). A Gaussian of
   `irf_fwhm_ps` (170, the width Exp Fit assumes) is laid where the item's
   summed decay is half way up its rise and divided out as a measured `irf`
   is: time zero from it, the sum over the whole axis, the laser's period.
   It keeps the photons of the rise and of the bins before the peak, and so
   weighs a fast component as the decay has it. **It needs the whole period
   on the axis**; the table below says what it reads when the ends of the
   axis are empty. The width hardly matters at 2 ns and more (50 to 400 ps:
   `tau_phi` the same, `tau_m` within 1 % at 80 MHz; 1.8 % at 1 ns, 6 % at
   0.5 ns): what is assumed is where time zero is. Channels that are kept
   share one response; pick a channel for one placed by its own decay.

A measured response (way 1) divided out over the whole axis has the same need.
On a recording that does not cover the laser's period it misreads `tau_phi`
as the assumed one does — a 4.0 ns decay 4.14 and 4.46 ns with the true
response as `irf` on the two cut spans of the table below. A reference point
(way 2), read and applied on such a recording, is exact at the reference's
own lifetime and off away from it: with a 2.5 ns reference on the wider cut
(10 % of the period unrecorded) a 4.0 ns decay reads 4.33 / 3.80 ns and a
1.0 ns decay 0.97 / 1.06; with 3 % unrecorded 4.10 / 3.93 and 0.99 / 1.02
(same response and axis as the table). Since 1.11.1 the result's note says
so for each ("the recording does not cover the decay axis: 25 of its 256
bins hold nothing (0-12 and 244-255) …"), and the line under the dialog's
**Time zero / FIR** box does. Channels that are kept are each looked at on
their own, and the note names the channel when they differ.

**Which way it is off depends on where the pulse sits on the axis.** The
figures above and the table below have the pulse 2.05 ns into a 12.5 ns
axis, as Kai's files have it early (TTT01: 1.25 ns), and there every
whole-period reading is long. With the pulse later the error shrinks and
turns over. A 4.0 ns decay, 10 % of the period unrecorded (bins 13–243 of
256), 170 ps response; `tau_phi` in ns:

| pulse at | true response as `irf` | auto FIR | 2.5 ns reference point (a 1.0 ns decay) |
|---|---|---|---|
| 1.0 ns | 4.43 (+10.8 %) | 4.48 (+12.1 %) | 4.34 (0.98) |
| 2.05 ns | 4.46 (+11.6 %) | 4.51 (+12.8 %) | 4.33 (0.97) |
| 3.0 ns | 4.33 (+8.3 %) | 4.38 (+9.5 %) | 4.20 (0.97) |
| 4.0 ns | 4.01 (+0.4 %) | 4.06 (+1.4 %) | 3.96 (0.99) |
| 5.0 ns | 3.58 (−10.5 %) | 3.62 (−9.6 %) | 3.67 (1.03) |
| 6.0 ns | 3.11 (−22 %) | 3.14 (−22 %) | 3.40 (1.10) |

The peak rule reads 4.00 throughout. So the note says "misreads", with the
direction for an early and a late pulse, not "long".

**The peak or an assumed response?** Decays of known lifetime behind a 170 ps
Gaussian response centred 2.05 ns into the axis (where it is on Kai's
`cell1-para_045`), 256 bins over a 12.5 ns period, read by a bare step
(`peak`) and by `phase_ref: "assumed"`; `tau_phi / tau_m` in ns. "3 %" and
"10 %" are recordings whose axis is empty at its ends, as a TAC range shorter
than the laser's period leaves it: bins 1–248 recorded (`cell1-para_045`,
block 1) and bins 13–243 (TTT01).

| decay (its own `tau_phi / tau_m`) | recorded | bare step (peak) | assumed |
|---|---|---|---|
| 4.0 ns (4.000 / 4.000) | the whole period | 4.004 / 4.000 | 4.017 / 4.000 |
| | all but 3 % | 4.004 / 4.000 | 4.186 / 3.910 |
| | all but 10 % | 4.004 / 4.000 | 4.513 / 3.746 |
| 2.0 ns (2.000 / 2.000) | the whole period | 2.001 / 2.000 | 2.012 / 2.000 |
| | all but 3 % | 2.001 / 2.000 | 2.019 / 1.993 |
| | all but 10 % | 2.001 / 2.000 | 2.031 / 1.982 |
| 0.6 × 4.5 ns + 0.4 × 1.5 ns (3.107 / 3.808) | the whole period | 2.998 / 3.729 | 3.124 / 3.808 |
| | all but 3 % | 2.970 / 3.708 | 3.240 / 3.729 |
| | all but 10 % | 2.950 / 3.693 | 3.462 / 3.588 |
| 0.5 × 3.0 ns + 0.5 × 0.5 ns (2.152 / 2.768) | the whole period | 2.104 / 2.752 | 2.177 / 2.768 |
| | all but 3 % | 2.075 / 2.741 | 2.205 / 2.743 |
| | all but 10 % | 2.054 / 2.732 | 2.257 / 2.700 |

So: where the ends of the axis are empty the assumed response reads `tau_phi`
long (the pulse being early on the axis, as here; see the table above for a
later one), the more the longer the lifetime, and the bare step is the one to keep.
With the whole period on the axis the two differ less, and differently. A
single lifetime: the bare step is the nearer (within 0.2 % at 2 ns and above),
the assumed response reads long by a fixed 15 ps or so (+0.4 % at 4 ns,
+0.7 % at 2 ns, +1.3 % at 1 ns, +3.7 % at 0.5 ns). A mixture: the assumed
response reads +0.5 to +1.7 % in `tau_phi` and exact in `tau_m` wherever the
pulse sits on the axis; the bare step's reading moves with the pulse's place
and the mixture — for the first mixture of the table from −0.5 % (pulse at
0.75 ns) to −4.2 % (2.3 ns), for the second from +2.9 % to −2.4 %. The
result's note says when the recording does not cover the axis and
`assumed` is chosen on such an item. A measured `irf` has the same dependence
on the unrecorded part (4.0 ns: 4.142 and 4.464) — it is the sum over the
whole period that needs the whole period. Neither rule removes a response
with a long tail: behind the measured foil response of Kai's SPC-830 (its
centroid 0.14 ns after its peak) both read a 4.0 ns decay as 4.6 in `tau_phi`,
and only that response as `irf` reads 4.000.

The result's note says which period and which decay bins were used. `bg_threshold`: raise
it until the cloud stops smearing toward the origin. For dim data set `frame`
or `z` to `sum`, or raise `bin_radius` (images and photon data alike since 1.12.0). Leave `integrate`
and `tau_model` at their defaults unless a legacy number must be reproduced.
The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One new map with six planes per harmonic:
`g`, `s`, `mod`, `phase` (rad), `tau_phi` and `tau_m` (ns); further harmonics
are suffixed (`g2`, `s2`, …). `tau_phi` and `tau_m` agree only for a single
exponential, so their disagreement marks a mixture. The note gives the medians
of `g`, `s`, `tau_phi` and `tau_m` over the pixels that have a value. The
metadata holds the median of every plane under
`root|result|Phasor|<plane>_median` and the number of such pixels in `pixels`.
With `output: cloud` the result is a point table (one row per pixel) in place
of the map — no map is made — and it carries no headline numbers. Pixels below `bg_threshold` are NaN. Two
misreadings are common. Without a calibration (g, s) is at the window's own
frequency, not the laser's: it is not where a paper puts that lifetime. And with
peak referencing (no `irf`) `tau_phi` reads a little longer than `tau_m` in every
pixel, more so the wider the response against the lifetime: that is the
instrument, not the sample — see *What peak referencing leaves in* below.

## In detail

**Output.** A new data item with six selectable parameters per harmonic: `g`,
`s`, `mod` (modulation), `phase`, `tau_phi` (lifetime from the phase) and `tau_m`
(lifetime from the modulation). Pick one from the display controls to map it to
the screen; `tau_phi` is usually the most useful single-lifetime readout. With
several harmonics the extra blocks are suffixed (`g2`, `s2`, …).

**Dialog parameters.**

- **Period** — the period of the first harmonic. It comes up as **auto**: with
  the peak as time zero, the length of the decay from its peak to its end
  (which is also what is summed); with a loaded FIR or a reference, the
  laser's period from the recorded repetition rate, else the span of the decay
  axis. The line under the box says what auto comes to on this item. Type a
  number to set the laser's period yourself (12.5 ns for 80 MHz); set it back
  to 0 for auto. (Until 0.2.160 the box came up with the whole decay axis, and
  with the peak as time zero that read every lifetime low — 1.68 ns for 2.0.)
- **BG threshold** — pixels with fewer photons than this are left blank (NaN),
  so noisy background doesn't clutter the plot.
- **Harmonics** — number of harmonics to compute (1..N → ω, 2ω, …). One is the
  standard choice; more harmonics help separate multi-component mixtures and
  sharpen sensitivity to short lifetimes. Each adds a suffixed parameter block.
- **Instrument calibration (optional)** — tick this to correct for the
  instrument response. First run Phasor on a reference dye of known lifetime
  with **Time zero / FIR: Loaded FIR / reference** and nothing loaded
  (`{"phase_ref":"irf"}`) — the phasor over the whole axis with no shift, the
  frame this calibration works in — read its median `g` and `s`, then enter
  the reference's lifetime and those `g`/`s` values here. (Until 0.9.86 this
  said "run Phasor uncalibrated". An uncalibrated run takes the peak as time
  zero: a point read from it is in another frame, and a 2.0 ns decay
  calibrated with its own such point read 5.8 ns in `tau_phi`.) Every pixel is then corrected so the reference
  lands exactly where a sampled decay of that lifetime sits (the semicircle at fine
  sampling) — only after this do `tau_phi`/`tau_m` read
  true lifetimes in nanoseconds.
- **Loaded FIR** (load and clear buttons; *Loaded FIR (IRF)* until 0.9.90, *IRF calibration* until 0.9.87) —
  alternatively, load a measured instrument-response trace
  (1- or 2-column ASCII; the 2nd column is the value). The decay is **divided** by
  the FIR's phasor (a complex divide — phasor calibration needs no time-domain
  deconvolution), which calibrates *every* harmonic automatically (the standard
  route when using more than one harmonic) and overrides the reference point above.
  Loading one moves **Time zero / FIR** to *Loaded FIR / reference*; clearing it,
  back to *Peak* (unless a reference point is set).
- **Time zero / FIR** (*Time reference* until 0.9.87) — where the phase's `t = 0`
  comes from, and which FIR (instrument response) is divided out. Three
  entries, each one explicit value of `phase_ref`:
  - *Peak* (`peak`) — time zero at the peak of the item's summed decay: the sum
    starts there and the bins before it are left out. No FIR is divided out.
    What the dialog comes up on, and what a step with no parameters does.
  - *Auto FIR (Gaussian, width)* (`assumed`; *Assumed response* in 0.9.86) —
    divides by an assumed Gaussian response of the width in the box under it
    (**Auto FIR width (FWHM)**, 170 ps), laid where the item's summed decay is
    half way up its rise; a loaded FIR and a reference point then stand aside.
  - *Loaded FIR / reference* (`irf`) — the loaded FIR trace, else the reference
    point, divided out over the whole axis with no peak shift: the calibration.
    With neither it is the raw phasor over the whole axis, the frame a
    reference point is read in.

  Loading a FIR, or setting a reference point, moves the box to *Loaded FIR /
  reference*; when the last of them goes, a box that stood there returns to
  *Peak*. The move is made once, on the change: an entry picked by hand
  afterwards stands. *Peak* picked with a FIR loaded divides the FIR out from
  its own peak — approximate, kept for old steps. A stored step's `auto` (and a
  step with no `phase_ref`) is shown as what the operation makes of it:
  *Loaded FIR / reference* when the step holds a FIR or a reference point,
  else *Peak*. The line under the box says what the entry does on this item:
  where the auto FIR was laid, what is loaded and not used, and — for the auto
  FIR and a loaded FIR alike — when bins at the ends of the decay axis hold
  nothing (see *The peak or an assumed response?* above).
- **Pool axes (keep / sum / pick)** — for data with several channels: *keep*
  gives a phasor per channel (default), *sum* pools the photons before the
  transform, *pick* selects one channel. Frames and Z slices have a **Per-frame** /
  **Per-Z** toggle and a slab below instead: on (default) gives a phasor per slice;
  off pools the slab's window before the transform (one slice = pick, a range = sum;
  the whole axis gives one phasor map from a time-series — more photons, less noise).
- **τ markers (ns)** — a comma-separated list of lifetimes drawn as cyan
  diamonds where a sampled decay of that lifetime lands (on the semicircle at fine
  sampling), to read your cloud against known landmarks. The arc's tick labels are
  lifetimes in **ns** (they follow the period in use). When a calibration is active a **gold star** marks the reference point
  (the reference τ where a decay of that lifetime lands on this plot - on the sampled arc, with the diamonds - or the FIR at the (1,0) end; with a period longer than the recorded window the operation aims the reference at the truncated window's point, which neither the star nor the diamonds show).

**Calculate vs Apply.** *Calculate* computes a preview from the source and shows it
in the plot (a progress bar appears for larger data) without adding anything to the
data tree; tweak parameters and Calculate again as often as you like. *Apply* then
commits that preview to the tree. Opening the analyser on an **existing** phasor
result instead relabels these **Recalculate** / **Apply — update tree**: it restores the
parameters the result was made with, and recomputing updates that same item in place
rather than creating a new one (**Apply — new** saves a sibling instead; the dialog is then on that new
item, so a further *Apply — update tree* re-tunes it — *0.9.107*: until then the dialog was left on neither,
the button read "Apply — update tree" and made another new item, and in 0.9.106 the Neighbourhood bin box
stopped following the viewer's cursor bin; *0.9.108*: that *Apply — update tree* no longer asks "Overwrite a
stored result?" about the item the form has just made). The buttons
(?, Copy parameters, Paste parameters, Calculate, Apply — save to tree or Apply — update tree, Apply — new, Cancel, Close — Cancel stops a run, Close closes, 0.9.118) sit in one
row between the parameters and the plot. On an item the operation cannot run on
(no decay axis; a result with no source left) Calculate and Apply are both greyed
and their tooltips say why *(0.9.84; Calculate used to stay live there)*.

**The cursor row.** With *Cursor pixel* picked in the Region list, the pixel under
the main viewer's cursor is shown on the plot. When the last click was on a panel
that is not showing x against y there is no such pixel, and a line under the list
says so *(0.9.84)*.

**Two pictures, two sets of regions, one cursor** *(0.9.112; Kai, 2026-11-21: "the dialog relies on
the main viewer, hard on a small screen")* — the design of the other analysers (Exp Fit, NTC,
Gated Intensity, NC-PCA, Barycentric Mapping):

- **The source's picture**, top right: the item's intensity at the dialog's frame and channel (each
  pixel's decay summed; photons counted), with **Region (source)** beside it — *Cursor pixel*, *Whole
  image* and the source's regions, which are drawn on the picture. Its draw tools make regions of the
  source; *Individual* / *Combined* as before. The list chooses what the plot highlights; it does not
  restrict the step (the operation takes `rois`; this dialog does not send one). On photons the picture
  counts the photons of the dialog's frame and channel, the Z planes pooled, as the image of them reads
  (0.9.114: it summed every channel, and on a Z stack compared the raw counter t·nZ + z with the frame).
  Deselecting every row takes the plot's highlights away (0.9.114).
- **The maps** (g, s, … — the pane under the plot's right) with **Region (map)**: the result's own
  regions, drawn on the map with its tools (until 0.9.112 the map's tools made regions of the source).
  After *Apply* in compute mode the dialog stays on the result it made, and its regions are listed
  (0.9.114: the list emptied while the map still showed the result). On a re-opened result the window
  drawn round the cursor is the step's bin, the one each map pixel was made from (0.9.114: the viewer's).
  A photon result made before 0.9.112 whose step holds `bin_radius` (that version ran it unbinned)
  re-opens "Not fully restored", so *Apply — update tree* asks.
- **Z on photons** *(Phasor 1.12.1, 0.9.114)*: a photon Z stack takes `z` — sum, an index, a range — as the
  image of the same photons does (until 1.12.0 every plane was kept whatever `z` said). A `z`, `frame` or
  `channel` past the item's axis — `z` 1 on a single plane, `channel` 2 on two channels, a range past the end —
  takes its last slice on photons as on the image *(1.12.2, 0.9.115; until then such a photon map took no photon
  and came out all NaN, with a warning that blamed `bg_threshold`)*.
- **A direct Apply** (no Calculate before it) keeps its result as *Calculate* then *Apply* does: the dialog
  stays on it, the map and its list included *(0.9.115)*.
  Picked, a map region's pixels are the plot's highlight — the last pick in either list is the region
  shown. A region drawn on a Calculate's map is kept with the result Apply keeps.
- **One cursor**, the main viewer's: drawn on both pictures with its **Neighbourhood bin** window (a
  cyan square); a click on either picture moves it, and its phasor points light on the plot.
- **The phasor ROIs' pixels** are tinted on both pictures in the ROI's colour, as on the main viewer
  (which still is).
- Copy / paste / delete on either list (right-click; the application's ROI clipboard).

**Linked workspace.** Select an existing phasor result and open the Phasor
analyser to work with it: its `(g, s)` cloud loads straight into the plot and its
**original (parent) image** opens in a main-viewer panel, linked to the plot.
(Running Phasor on raw FLIM data does the same once the result is computed.)

**Phasor cursor (plot → image).** Use the **phasor-ROI manager** to the left of the
plot: pick a shape (rectangle / ellipse / polygon / freehand) and draw one or more
ROIs on the `(g, s)` plot; each is listed, so you can select (one or several) or
delete them. The parent-image pixels whose phasor falls inside the selected ROIs are
highlighted in the colour of the selected ROI (the first of several; with none
selected, the first ROI) — select one ROI at a time to tell populations apart on the
image. This is the fast way to
find *where* a lifetime population lives (polygon: click vertices, double-click to
close). **Make image ROI** turns the selection into a mask ROI on the original image,
usable in any downstream operation. The ROI toolbar reuses the main viewer's shape
icons and adds delete, clear, make-ROI and a **show/hide** (eye) toggle that hides
the outlines without deleting them. In select mode, dragging on empty space (or a
right-drag anywhere) pans; hold / clear / auto / export are the iconised buttons to
the plot's right, and the density colour scale (colormap, range, gamma, log) is the
LUT control beneath it.

**Image → plot.** Select an ROI of the parent image in the dialog's **Region** list
(selecting it on the image selects it there too) and the phasor points of the pixels
it covers light up on the plot in that ROI's colour, with a larger dot at its
mean-decay phasor, updating live as you move the ROI or scrub frames — the reverse of
the cursor, for asking "where on the phasor plot does *this structure* sit?". With the
**Cursor pixel** row selected (the default), moving the image **cursor** does the same
in **cyan** — its pixel (plus the surrounding neighbourhood when the binned cursor is
on) lights up live.

Phasor-plot ROIs are **saved with the phasor result** and restored the next time
you open the analyser on it (they travel in the session file). Reopening also
restores the **pooling** the result was computed with — the per-frame/per-Z keep
toggles, the slab windows and the channel keep/sum/pick — so the dialog shows
the state that produced the map rather than fresh defaults. On multi-frame or
multi-Z data, the image shade of a phasor ROI covers **every plane in the
current slab window** — a pixel is tinted when its `(g, s)` from *any* pooled
plane falls inside the ROI, matching exactly what the cloud shows.

**What peak referencing leaves in.** With no FIR the analyser takes the decay's
peak as time zero and starts its sum there. That leaves out the rise of the
instrument response but not the response itself: for a few bins after the peak
the decay is still convolved with it, flatter than the exponential it becomes.
On the plot that is a small delay — `tau_phi` a little longer than `tau_m`, a
single lifetime just outside the arc. Measured: 2.03 against 2.00 ns for a 2.0 ns
lifetime behind a 0.7 ns response, 0.55 against 0.51 for 0.5 ns behind the same,
and no difference to speak of behind 0.24 ns. `tau_m` is the steadier of the
two, and a `tau_phi` above `tau_m` in every pixel is the instrument, not
photophysics. Loading a FIR removes it properly, by dividing the instrument
phasor out instead of leaving it in.

**Tips.** Without calibration the shape of the cloud is still informative, but
the absolute lifetimes are offset by the instrument response — calibrate (FIR or
reference point) before quoting `tau_phi`/`tau_m`. If a region returns blank,
lower the BG threshold, *sum* a noisy time-series, or bin the data first to raise
photon counts.

<!-- examples:begin Phasor -->
## Worked examples on the template data kit: Phasor

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{"t_duration_ns":12.5,"phase_ref":"irf","irf":[2.25986e-20,1.51727e-16,3.92528e-13,3.91292e-10,1.50299e-07,2.22452e-05,0.00126864,0.0278784,0.236059,0.770192,0.96828,0.469059,0.0875545,0.0062973,0.000174524,1.86371e-06,7.66881e-09,1.21591e-11,7.42848e-15,1.74873e-18,1.58624e-22,5.54423e-27,7.46686e-32,3.87488e-37,7.74825e-43,5.96999e-49,1.77242e-55,2.02762e-62,8.93778e-70,1.51809e-77,9.9355e-86,2.50557e-94,2.43471e-103,9.11619e-113,1.31524e-122,7.3117e-133,1.56624e-143,1.29277e-154,4.11159e-166,5.03875e-178,2.37936e-190,4.32934e-203,3.03535e-216,8.2001e-230,8.536e-244,3.42385e-258,5.29174e-273,3.15143e-288,7.23171e-304,6.3942e-320,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]}
```

calibrated by the instrument response, a mono-exponential sits on the semicircle: tau_phi = tau (the uniform background lengthens tau_m a little). It returns: the median of the plane `tau_phi` = 2 (within 0.03); the median of the plane `tau_m` = 2.06 (within 0.05).

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{}
```

with nothing given: from the decay's peak to its end, the period that length - the lifetime comes back without a response (the response still in the peak bin is the limit: wider, or a shorter lifetime, and tau_phi reads a few per cent long). It returns: the median of the plane `tau_phi` = 2 (within 0.03); the result's `period_ns` = 11.3281 (within 0.2); the result's `time_zero_from_peak` = 1.

**`f02_flim_mono.fimas`, item `flim_mono_spc`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{}
```

and the same from the event table. It returns: the median of the plane `tau_phi` = 2 (within 0.03).

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{"phase_ref":"assumed"}
```

the auto FIR (Time zero / FIR: Auto FIR) - an assumed Gaussian response (170 ps) laid where the summed decay is half way up its rise, the sum over the whole period (this scene records all of it): the lifetime a little long, 1.4 %. It returns: the median of the plane `tau_phi` = 2.03 (within 0.03); the result's `response_assumed` = 1.

<!-- examples:end Phasor -->










<!-- parameters:begin Phasor -->
## Parameter reference: Phasor 1.12.3

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bg_threshold` | integer | `10` |  | Min photon count per pixel |
| `bin_radius` | integer | `0` |  | Neighbourhood bin radius in pixels: each pixel's decay is summed over the centred (2r+1)x(2r+1) window before analysis (like cursor bin) - no separate Bin step. Output keeps full resolution. On photon data each pixel takes the photons of its window (1.12.0). |
| `cal_g_meas` | number | `0.0` |  | Measured g of the reference at this setup |
| `cal_s_meas` | number | `0.0` |  | Measured s of the reference at this setup |
| `cal_tau_ns` | number | `4.0` |  | Known lifetime of the calibration reference (ns) |
| `calibrate` | boolean | `false` |  | Apply reference-lifetime calibration (first harmonic) |
| `channel` | any | `"keep"` |  | Channel axis: "keep" \| "sum" \| "lo:hi" (sum a channel sub-range) \| integer index |
| `frame` | any | `"keep"` |  | Frame/T axis: "keep" \| "sum" \| "lo:hi" (sum a frame sub-range) \| integer index |
| `harmonic` | integer | `1` |  | (legacy) single harmonic n, used only when 'harmonics' is absent |
| `harmonics` | any | `1` |  | Integer N → harmonics 1..N, or an array e.g. [1,2,3]. Output is 6 params per harmonic; the first is unsuffixed. |
| `integrate` | string | `"rect"` | `rect`, `trapz` | Integration rule for g and s, applied to BOTH data kinds so the answer never depends on how the measurement is stored. rect (default) = the plain bin sum over one period, which IS the discrete Fourier coefficient of the decay - exact, and the estimator the FIR-division convolution theorem needs. trapz = MATLAB op_Phasor's trapz(); kept ONLY to reproduce a legacy number, because it half-weights the first and last bins, which on PERIODIC data are neighbouring samples rather than the ends of an interval. Measured with a FIR calibration at 1e5 photons: trapz reads 9-16% low at 64 bins per period and 24-29% low at 16, where rect stays within 0.2% at every lifetime |
| `irf` | array | none |  | Full FIR trace on the data time grid → per-harmonic calibration to (1,0) (MATLAB 'deconvolution'). Overrides the reference-point calibration. |
| `irf_fwhm_ps` | number | `170` |  | phase_ref assumed: the assumed Gaussian response's full width at half maximum in ps (Exp Fit's default). It matters little to a phasor; the assumption supplies time zero |
| `output` | string | `"map"` | `map`, `cloud` | Result form: "map" = the parameter image (default); "cloud" = a scatter item (one row per contributing pixel: x,y + all parameters + a src back-reference for image cross-linking) |
| `phase_ref` | string | `"auto"` | `auto`, `peak`, `irf`, `assumed` | Time-zero: "peak" (shift to the global decay peak), "irf" (no peak shift; the FIR/reference division defines t=0 - the correct calibration), or "auto" (irf when a FIR/reference is given, else peak). "assumed": an assumed Gaussian response (irf_fwhm_ps) centred where the summed decay is half way up its rise, used as a measured irf is. |
| `t_duration_ns` | number | none |  | Period of the first harmonic, ns (the laser's when a response or reference is given). Not set: with the peak as time zero, the length of the decay from its peak to its last recorded bin; with a response or reference, the recorded repetition rate's period, else the span of the decay axis |
| `tau_model` | string | `"discrete"` | `discrete`, `continuous` | How tau_phi and tau_m are derived from (g,s). discrete (default) inverts the phasor of a SAMPLED exponential exactly, r = sin(phi)/sin(phi+theta) with theta = w*dt, tau = -dt/ln r. continuous is the classical tan(phi)/w and sqrt(1/m^2-1)/w, which is the theta->0 limit of the same expressions and reads systematically SHORT on real (binned) data - measured 2.4% low at tau=2 ns and 5.1% low at tau=0.5 ns with 256 bins over 12.5 ns, independent of photon count. Use continuous only to reproduce a published or legacy number |
| `z` | any | `"keep"` |  | Z axis: "keep" (phasor per slice) \| "sum" (pool whole axis before transform) \| "lo:hi" (sum a slice sub-range - the slab's binned window) \| integer index to pin |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end Phasor -->

<!-- speed:begin Phasor -->
## Speed and threads

**Uses every compute thread** — the pixels are shared among the threads (photon data: one pass over the photons, on one core).

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 256 × 256 FLIM image of 256 bins: 0.10 s on one thread, 0.05 s on 14 (2×: one pass over the data, bound by memory more than arithmetic); 20 million photons: 0.23 s on any number. On a workstation with 16 cores (32 hardware threads): 0.12 s on one thread, 0.056 s on 32 (2.1×); the photons 0.19 s on any number.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Phasor -->

**What the result's note says** *(1.10.2)*. Besides the period, the window and where
time zero came from, the note now carries what the run did on its own account, which
used to go to the console only: the decay axis has no time step (the window is taken as one
period - 9 ns unless `t_duration_ns` is given - and the lifetimes are on that scale, not in
measured ns); a reference point with several harmonics (only the first is
calibrated); `calibrate` asked with no measured point (not calibrated); `bin_radius` on
photon data (ignored - bin the item first; applied since 1.12.0, nothing to say). And a map on which **no pixel has a value**
says so, with the threshold it failed and what to change: sparse photon data under the
default `bg_threshold` of 10 gave an empty map and no word about it (`cell1_c17.spc` read
as photons: 163 938 photons over 768 × 1018 pixels and two frames). In a batch and
at the command line each of these is also the lane's warning.

**A missing sample** is left out *(1.10.1)*: a summed frame, plane or channel axis pools the measured frames (a pixel missing in one frame has a phasor from the others), and `bin_radius` pools the measured photons; a bin no slice measured makes the pixel missing.

**`bin_radius` on photon data** *(1.12.0; Kai, 2026-11-19: "the data binning (spatial and temporal)
work for event type data (such as photon or events) just like it does for ndim data")*. Each pixel takes
the photons of its (2r+1)² window, the window cut at the edge of the picture: the same phasor as the image
of those photons gives under the same step (`test_phasor`, *PhotonsBinTheNeighbourhoodAsAnImageDoes*). The
window takes every pixel whatever the region; the region decides where a value is written, as on the image
path. Until 1.12.0 it was ignored on photon data, with "bin the item first" in the note — a photon step that
holds a `bin_radius` gives the binned map now. Measured on a photon twin (64 × 64, 2.5 ns, 20 photons a
pixel): the spread of `tau_m` from 43 % at radius 0 to 11 % at 1, 6.5 % at 2, 3.7 % at 4, the medians within
1.3 % of the noise-free map; the image of the same photons the same map at every radius.

> **Results made before 0.9.136 from an image binned along its decay.** Phasor took the decay bin width from the item's Metadata row, and an image binned along its decay by Bin kept the unbinned width there: the period and the lifetimes came out too short by the bin factor (0.52 ns for 2.09 ns at a factor of 4). Phasor reads the decay axis now, also on an item binned earlier — make such a result again. In a session, FIMAS marks such results out of date (⚠) as the session opens (since 0.9.137; see *Records repaired when a session opens* in the main manual) and Refresh makes them again; a result that is not marked — below an item imported from a `.fimas` file of an earlier version — is made again by running Phasor on the item. Photon items and unbinned images were not affected.

## Design & implementation

*(hardened 2026-06-05; fine pass — event-native SPC 2026-06-08; re-pass v1.3.0 — multi-harmonic + IRF calibration + frame/Z/channel pooling + finish_op + phasor cursor 2026-06-17; linked bidirectional workspace + persisted (g,s) ROIs 2026-06-22; v1.4.0 phase_ref — IRF/reference vs peak time-zero 2026-06-22; **stage-2 polish (dialog-only) — window-union ROI shade + slab/keep restore on reopen 2026-08-24**; **Stage 3 §3.6 analyser fine pass 2026-08-31, v1.5.0; §3.6 follow-up — the sampled lifetime model, v1.6.0; the truncated-window inversion + the peak-referencing warning, v1.7.0; the rule folded into the forward map and rect made the default, v1.9.0**; v1.10.1 (149b2): summed axes and bin_radius pool the measured samples; a NaN count no longer passes the threshold; v1.10.2 (155, Stage 4's A.2 pass, 0.9.84; no number moves): the `bin_radius` kernel shares its rows among the threads, a binner per worker (it ran on one core: TTT01's 512 × 512 × 256 at `bin_radius` 2 in 0.49 s serial and 0.24 s on the sandbox's two cores, the map the same to the bit); the console-only messages in the note; a cancelled run says nothing (it reported "Computation failed"); the help's `output` (the cloud replaces the map). The dialog: Calculate greyed where Apply is, each with its own tooltip (question 50); the reference star placed by `PhasorView::tau_world`, where the diamonds are; the off-x-y cursor sentence; the Barycentric tooltips; **v1.11.0 (155c, 0.9.86; no bare step moves): `phase_ref: "assumed"` with `irf_fwhm_ps` — Kai, 2026-11-14: "use assumed fir such as gaussian with a adjustable width but default to something like 150ps like in exp fit" — built as a choice and not as what a bare step does, after it was measured against known decays (the table in the usage part; the record of 155c); a `phase_ref` that is none of the four is refused; the reference point's reading (`phase_ref: "irf"`) corrected in the dialog, the help and here**; **v1.11.1, 155d — Kai's rulings of 2026-11-14: "the phasor tool should give the option for peak, auto fir and loaded fir", "time reference box should be renamed to make it clear": the dialog's box is *Time zero / FIR* with three entries (Peak / Auto FIR / Loaded FIR / reference), each an explicit `phase_ref`, the operation's values unchanged; the note says when the recording does not cover the decay axis for a measured `irf` too (`phasor_recorded_stretch`, the one test) — no plane moves**; v1.11.2 — FIR (finite instrument response) for IRF in every word a user reads, the parameter names unchanged, no number moves (increment 155d5, 0.9.91, 2026-11-16); 156c (0.9.98): **Barycentric unmix →** with nothing calculated says to Calculate first — it opened the Barycentric analyser on the FLIM item and wrote the components onto it; 158 (0.9.101): **Barycentric unmix →** hands the components to the analyser, and the phasor map holds them (`barycentric_vertices`) once the analyser's Apply has made a map — they were written onto it at once; 0.9.107 (160c, the review of 160b; the operation unchanged): after *Apply — new* on a re-opened result the dialog is on the new result (`inspect_new_result` → `set_target`), and stays on the inspected one when the run does not start, is cancelled or fails — the base's `end_apply_new`; 0.9.108 (160d, the review of 160c; the operation unchanged): after *Apply — new* the form is known to be the new result's settings, so *Apply — update tree* no longer asks "Overwrite a stored result?" about a result the form made a moment before (it did whenever the dialog had been opened on a result whose settings could not be restored - one made by a bare step in a batch, say - and Enter then made a further item each time); a run in flight lands where it was started - another result of this operation picked in the dialog's Data list meanwhile is no longer replaced by the run's maps, and a Calculate's preview of an item the dialog has left is dropped (0.9.109, corrected: the 0.9.108 line said "activated in the viewer" - this dialog does not follow the viewer's active item; its Data list points it); 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting); re-opened on one result and pointed at another, the form is that result's (a setting its step left out kept the previous one's), and the header, the banner and the restored flag follow what the dialog is pointed at (they kept the result left); 0.9.111 (160g, the review of 160f; the operation unchanged): a recorded `tau_model`, `integrate` or `output` other than its default re-opens "Not fully restored", naming it, and *Apply — update tree* asks (the form has no field for them: it said "restored" and the update ran them at the defaults); moved from one result onto another whose step has the same text, the dialog restores the second (the base kept the form edited on the first); **v1.12.0 (161, 0.9.112): `bin_radius` on photon data - each pixel's phasor sums (Σcos, Σsin and N of each harmonic, and the window's two endpoint counts) summed over its window plane by plane after the one pass over the photons (`fimas::box_sum_plane`, `ops/box_sum.h`, shared with Gated Intensity's 1.6.0); a photon step with a `bin_radius` moves, nothing else. The dialog on the two pictures (the base's design, `op_dialog_pictures.cpp`): the source's picture and Region (source), the map's own regions in Region (map), the cursor and its bin window on both pictures, the phasor ROIs' tint on both**; **v1.12.1 (162b, 0.9.114; the review of 161, M3 and M2): `z` on photon data - the photon pass keeps, sums, picks or sums a range of Z planes as the image path does (the photons gave every plane whatever `z` said; on the kit's photon Z twins 24 of 24 Z-selection steps move, each now equal to the image of the same photons, 756 of 756 g/s cells); the note names `bin_radius`. The dialog: `pictures_result()` (the map list after a compute-mode Apply), an empty source selection clears the highlights, the drawn window from the step's bin when a result is inspected, a pre-1.12.0 photon result with `bin_radius` not "restored"; the base's source picture on photons at the frame and channel (`SpcRegionFilter::Plane`)**; **v1.12.2 (162c, 0.9.115; the review of 162b, M2): a `z`, `frame` or `channel` past the item's axis takes its last slice on photon data, as the image path's `in_range` does (`AxisSel::window`, `op_params.h`, one window per axis hoisted out of the photon loop): measured against 0.9.114 on five photon items, 3 835 of 5 625 steps move - exactly those whose selection starts past its axis, each all NaN before - and no other; photons equal the image in 5 625 of 5 625. The dialog: a direct Apply keeps its result (`pictures_result_applied`); it opens at the height it needs at its width (`measured_height_at`: 965 px on a laptop at 150 % - its period note was cut short at 866 px in every version and its rows crushed at 825 in 0.9.114)**; **v1.12.3 — 162he-c (0.9.136; the review of 162he-b, H-1): the time base is the decay axis' own step** (`FIMSDataItem::decay_step_ns`: the axis, else the item's recorded bin width — the rule ExpFit, Gated Intensity and RT read by). It was the record, which an image binned along its decay by Bin up to 1.1.0 left at the unbinned width: the period and the lifetimes of such an image came out too short by the bin factor (0.52 ns for 2.09 ns at 4). The dialog reads the same value. No value of any other item moves (`test_calibration_down`: the image's Phasor is the photons'; an item with a stale record gives the same map))*

**Purpose.** Per-pixel phasor transform of a TCSPC decay: maps each pixel's
decay to a point `(g, s)` in the phasor plane, the model-free FLIM
representation. A single-exponential lifetime τ lies on the *universal
semicircle* `g = 1/(1+(ωτ)²)`, `s = ωτ/(1+(ωτ)²)`; mixtures lie on the chord
between their components.

**Inputs / outputs.** Input: any item with a TCSPC axis (ND or SPC; the SPC
path is **event-native** — see below). Output: a `RESULT_ND` item with the TCSPC
axis removed and a PARAMETER axis of **6·N** values (N = number of harmonics).
Per harmonic:

| idx | name | meaning |
|-----|------|---------|
| 0 | `g` | real phasor coordinate |
| 1 | `s` | imaginary phasor coordinate |
| 2 | `mod` | modulation `|g+is|` |
| 3 | `phase` | phase angle `atan2(s,g)` [rad] |
| 4 | `tau_phi` | phase lifetime [ns]: `tan(phase)/ω` with `tau_model: continuous` (and after an `irf` trace when time zero is the response's, the window covers a whole period and `integrate` is `rect`), else the sampled-decay inverse |
| 5 | `tau_m` | modulation lifetime [ns]: `√(1/mod²−1)/ω` likewise, else the sampled-decay inverse (NaN if `mod>1`) |

The **first** harmonic is unsuffixed; each further harmonic `n` appends the same
six suffixed by its number (`g2, s2, mod2, …`). So `g, s` stay at indices 0/1
and a single-harmonic run reproduces the old six-parameter layout exactly — any
downstream code that read the old output is unchanged. With `output: "cloud"`
the map is not added: the result is one scatter item `<input>_phasor_cloud`
derived from it (one row per contributing pixel), with no headline medians.

**Algorithm.**
1. Establish time-zero and the window (`phase_ref`; `fimas/ops/phasor_window.h`,
v1.10.0): peak mode → sum every pixel's decay → global peak bin, window from it to
the last recorded bin; FIR/reference mode → no shift, the whole axis (the calibration
division defines `t=0`). 2. Per pixel: sum from the window's first bin, never
wrapping, `n_fit = min(window, ceil(t_duration/dt))` bins. 3. Threshold on the plain
photon count (`Σ bins < bg_threshold` → all-NaN). 4. Raw phasor by the
`integrate` rule — the plain bin sum (`rect`, the default since v1.9.0) or
trapezoidal (`trapz`, endpoint bins half-weighted) — `ω = 2π·harmonic/t_duration`; `dt`
cancels in the `g = ∫data·cos / ∫data` ratio. 5. Optional calibration (below).
6. Derive `mod, phase, tau_phi, tau_m`.

**MATLAB delta (`op_Phasor.m`).** Matched: peak-shift + one-period truncation,
the cos/sin moment definition, the `bg_threshold` gate, harmonic support.
Changed/added vs the original:
- Integration is the plain bin sum (`rect`) by default since v1.9.0; MATLAB's
  `trapz` was the default before that and is kept to reproduce a legacy
  number. Since v1.5.0 the rule is
  the explicit `integrate` parameter (`rect` | `trapz`) and applies to **both**
  data kinds and to the reference — see §3.6 below.
- **Derived outputs** (`mod, phase, tau_phi, tau_m`) are new — MATLAB emitted
  only `(g, s)`.
- **Calibration**: MATLAB's `method='deconvolution'` complex-divides by the
  phasor of a loaded FIR trace. We implement the equivalent
  **reference-lifetime** calibration: the user supplies a reference of known
  lifetime `cal_tau_ns` measured on this setup as `(cal_g_meas, cal_s_meas)`;
  the correction factor `(g_k+i·s_k)/(cal_g_meas+i·cal_s_meas)` (with `g_k,s_k`
  the ideal phasor at `cal_tau_ns`) multiplies every pixel. This both rotates
  (phase) and rescales (modulation) so the reference sits on the semicircle —
  the same complex division MATLAB does, parameterised by a reference
  *measurement* rather than a full FIR array (far easier to pass through JSON
  and the standard modern workflow). **FIR-trace calibration** (MATLAB's exact
  `deconvolution` path) is now also supported — see the re-pass below. The
  `disp_lb/disp_ub/fixed_comp` MATLAB fields were **display markers** for the
  phasor plot — now drawn by the phasor-plot view (re-pass), not part of the maths.

**Fine pass (2026-06-08) — event-native SPC.** The SPC path previously built a
per-pixel micro-time histogram (`n_t × n_pixels × n_frames` floats — a near-full
ND expansion, against the SPC "don't expand" principle). Rewritten to two photon
passes: (1) a single `n_t` global histogram for the peak bin; (2) per pixel
accumulate `Σcos(ωt′)`, `Σsin(ωt′)` and a window count directly from each
photon's peak-shifted micro-time — only **3 accumulators per pixel**. The
empirical phasor of delta-sampled photons is `g = Σcos/N`, `s = Σsin/N` (no
trapezoidal endpoint weighting — a binned-data correction events don't need), so
SPC differs from the ND trapz path at the sub-bin level but is the statistically
correct estimator. `describe_params` added (batch contract).

**Re-pass (2026-06-17, v1.3.0).** Four additions plus the standard `finish_op`
migration:
- **Multi-harmonic.** `harmonics` accepts an integer N (compute 1..N) or an
  explicit array `[1,2,3]`; output is the 6-param block per harmonic (layout
  above). ND builds one cos/sin LUT per harmonic; SPC accumulates `N` tiny
  `PhasorSums` per pixel in the same single photon pass (each photon → one LUT
  lookup + two adds per harmonic). Multiple harmonics are what let phasor resolve
  >2 components. The legacy `harmonic` scalar is still read when `harmonics` is
  absent.
- **FIR-trace calibration** (`irf` array). The MATLAB `deconvolution` path: the
  FIR is processed identically to the data (peak-shifted to its own peak,
  truncated, trapezoidal moment) at **each** harmonic, then every pixel is divided
  by the FIR phasor — a zero-lifetime reference mapped to `(1,0)`, built on the
  shared `math/phasor.h` `make_calibration`/`apply`. Works for all harmonics
  (a single reference point only defines harmonic 1, so `irf` is the route for
  multi-harmonic calibration); it takes priority over the reference-point form.
  The FIR must be on the data's time grid (same `dt`).
- **Frame / Z / channel pooling.** `z` / `frame` / `channel` each take `keep`
  (phasor per slice — the default, unchanged), `sum` (pool the decays/photons
  over that axis *before* the transform → better statistics, e.g. one phasor map
  from a time-series) or an integer index (pick). Same `AxisSel` as
  LineProfile/RadialProf (duplicated locally then; shared since in
  `fimas/ops/op_params.h`). The SPC path now also handles **channel** like
  the ND path (the old SPC path silently merged channels).
- **`finish_op` migration.** Output wiring (both ND and the SPC→ND result) now
  goes through the shared `finish_op` helper, which re-derives axis calibration
  from the OUTPUT dims (`dt_s → 0` since TCSPC is gone; spatial steps preserved)
  — replacing the hand-rolled wiring that manually zeroed `dt_s`.

**The box as three named options (155d, v1.11.1).** The dialog's box held the
operation's four values, `auto` among them, under the label *Time reference*.
It now holds the three explicit ones — `peak`, `assumed`, `irf` — as *Peak*,
*Auto FIR (Gaussian, width)* and *Loaded FIR / reference*, and writes the one
shown. `auto` stays the operation's default and a bare step's meaning (a
loaded FIR or reference point when there is one, else the peak): the dialog
shows a step that carries it as the entry it comes to (`shown_phase_ref`), and
follows a FIR being loaded or cleared and a reference point being set or
unset on the change (`follow_reference`). The form as it comes up is the bare
step, cell for cell, and each entry is its explicit step (the dialog cell
`d155d`). The recorded stretch of the axis is `fimas::phasor_recorded_stretch`
(`fimas/ops/phasor_window.h`) — the peak, the rise's half-way point and the
two cliffs — which the assumed response is placed by and which the note of a
whole-period sum is read from, for the assumed response and (since 1.11.1) a
measured `irf` and a reference point; `phasor_read_decay` is the decay of the
channels a step reads and `phasor_read_stretch` their recorded stretch, each
kept channel on its own. The sentence is said only when an unrecorded bin
lies inside the window summed. A cliff is: counts in every bordering bin, and
the three nearest the empty run 4 or more each and level (the least at least
half the most). Until 1.11.1 it was "4 a bin on average", which a decay that
had simply run out met: on Poisson decays with no background and the whole
period recorded the sentence was said in 43 % of draws of a 0.3 ns decay on
64 bins and 58 % on 1 024; it is 1 % and 0.8 % now, 1.7 % at worst among the
19 cases tried (the review of 155d, `h/c155d/rev/core2.cpp`). A dim recording
whose edge holds under 4 counts a bin is not called cut. A step restored into
the dialog brings its FIR trace and reference point with its box, or clears
them when it has none (`restore_reference`), so the restored form re-runs as
that step by either route (a pasted step, a result the dialog is moved onto).

**The assumed response (155c, v1.11.0).** `fimas::phasor_assumed_response`
(`fimas/ops/phasor_window.h`) is the one function the operation and its dialog
both call: the item's summed decay (`phasor_summed_decay`, the pass the peak
rule makes) → its peak (`decay_peak_bin`) → the fractional bin where its rise
is half way (`decay_rise_half_bin`, Exp Fit's centre for its own assumed
response) → `assumed_gaussian`, a Gaussian of `irf_fwhm_ps` on the data's
grid there, each fine sample shared between the two bins it lies between so
that the centre does not snap to the grid (sampled at the bins alone, 50 ps on
98 ps bins read 3.0 ns as 2.94 to 3.10 as the pulse moved across a bin). The
decay it is placed by is that of the channels the step reads — the one
picked, the range summed, else all of them (the calibration is one per
harmonic, so channels that are kept share the response; the note says when
their rises are more than half a bin apart: a channel 0.5 ns after the other
read 2.5 ns as 3.97). The trace then takes the place of `irf` in the run: `align_peak`
false, the window the whole axis, the period the recorded repetition rate
(else the axis), every harmonic calibrated by `irf_calibrations`, the
whole-period continuous inversion. So `{"phase_ref":"assumed"}` is, to the
float, the step that carries that Gaussian as `irf` with `phase_ref: "irf"`
(`PhasorAssumed.ItIsTheSameMapAsThatResponseHandedOverAsIrf`). The result
carries `response_assumed` (1 / 0) beside `time_zero_from_peak`; the note
gives the width, the centre (bin and ns) and the peak bin, and names the bins
at the ends of the axis that hold nothing when there are two or more. A given
`irf` or reference point is not used and the note says so; `irf_fwhm_ps`
named beside another `phase_ref` is said to be unread. Where no response can
be assumed (no time step, no counts) the step runs as `phase_ref: "auto"` and
says so. "Not recorded" is told from "run out of photons" by a cliff: the
bins bordering the empty run all hold counts, 4 a bin or more, and at the
near end lie before the foot of the rise. A width that leaves less than 5 %
modulation at the highest harmonic is refused.

Why it is not the default — the measurement (`h/c155c/truth.cpp`,
`cliff.cpp`; the record of 155c §2). The first measurement of the rule, on
Kai's `cell1-para_045` block 1, read `tau_phi` 4.350 ns against 3.787 for the
peak rule and 4.367 for the measured foil response, and was taken as support.
Against decays of KNOWN lifetime it is the other way round on that kind of
file: both whole-period readings share one artefact. Block 1 of the file records bins
1–248 of 256; the unrecorded 3 % of the period lies just before the rise,
where the phase is near zero, and a sum over the whole period counts it as
zeros — at `ωτ ≈ 2` a 1.6 % loss of photons there moves `tau_phi` by 10 %.
The sign of it is on the real file too: `tau_phi` (4.35) above `tau_m` (4.13),
which no decay has. The peak rule sums from the peak to the last recorded bin
with that stretch as the period, which is exact for a single lifetime
whatever was not recorded. Only a Gaussian: a Lorentzian laid on the axis
loses more of its tail off the near end than off the far end, which to a
phasor is a delay (3.0 ns read 2.93).

Open, for Kai (the record §6): whether a bare step should take the assumed
response where the summed decay fills the axis and the peak where it does
not; and a sum over the recorded stretch with that stretch as the period
(4.0 ns, 10 % unrecorded: 4.208 / 3.966 instead of 4.513 / 3.746 — nearer, not
exact).

**Re-pass (2026-06-22, v1.4.0) — `phase_ref` (time-zero / FIR calibration fix).**
Peak-alignment and FIR calibration are *both* references for the phase origin, and
the v1.3.0 path applied them on top of each other: it shifted the data to the
**data's** global peak but shifted the FIR (in `irf_calibrations`) to the **FIR's**
own peak. A shift only cancels in the per-pixel division `P_data / P_FIR` when it is
identical on both; the `(data-peak − FIR-peak)` mismatch (≈ the fluorescence rise)
therefore leaked through as a constant phase error biasing `tau_phi/tau_m`. The
correct calibration is the textbook one: compute the data and FIR phasors over the
**same window with no peak shift**, then divide — the FIR carries the full delay, so
the division removes it cleanly. Fix:
- New `phase_ref` param: `"peak"` (shift to the global decay peak — the only
  reference when uncalibrated), `"irf"` (no peak shift; the FIR / reference-point
  division alone defines `t=0`), or `"auto"` (default → `irf` when a FIR trace or a
  reference point is supplied, else `peak`).
- `phasor_nd`/`phasor_spc` take `align_peak`: when false, `peak_bin = 0` and the
  whole global-peak pass is skipped. `irf_calibrations` takes `align_peak` too and
  processes the FIR **raw** (shift 0, matching the un-shifted data) when false, so the
  delay cancels exactly; when true it keeps the legacy self-peak shift.
- The reference-point (dye) calibration is unchanged in form; `auto` simply stops
  peak-aligning when one is given (the user reads `cal_g/s` from the same-mode plot,
  so it stays self-consistent).
- **Backward-compatible:** all existing tests' data peak at bin 0, where peak-align
  is a no-op, so results are identical (verified). Test `IrfReferenceRemovesDelayExactly`
  asserts a spike ÷ FIR-spike calibrates to `e^{iω(Δbin)}` exactly.

**Parameters.** `t_duration_ns` (period of the first harmonic; not given: the
decay from its peak to its end with the peak as time zero, else the recorded
repetition rate's period or `dt·n_t`; 9 with no bin width), `bg_threshold` (min
photons; default 10), `harmonics` (int N or
array; default 1) / `harmonic` (legacy scalar), `phase_ref`
(`auto`|`peak`|`irf`|`assumed`; default auto), `irf_fwhm_ps` (170; with `assumed`), `calibrate` (bool), `cal_tau_ns`
(4.0), `cal_g_meas`, `cal_s_meas`, `irf` (array), `z` / `frame` / `channel`
(`keep`|`sum`|index; default keep), `bin_radius` (neighbourhood sum; on photon data since 1.12.0), `rois`.

**Edge cases.** No timing calibration (`dt_ns ≤ 0`) → the window (from the peak,
or the whole axis with a reference) is used as one period, reported as 9 ns
("no bin width recorded"), and the result's note says so. `calibrate=true` with zero
`cal_g_meas/cal_s_meas` → calibration is skipped (identity) and the note says so. A
reference-point calibration with `N>1` harmonics applies to harmonic 1 only, said in
the note. (Each of the three is also the lane's warning in a batch, 1.10.2; they went
to the console.) `mod > 1` (noisy/super-circle points) → `tau_m` is NaN; `tau_phi` guards
the `g≈0` singularity (`|g|<1e-9` → NaN rather than a `tan` blow-up).
ROI-restricted runs emit NaN outside the index set (mask-then-analyze, never
materialised). A single-bin decay has no interior, so `trapz` degenerates to the
plain sum and the point is that bin's own (cos, sin) — tested. An empty decay is
NaN, not the origin.

**Performance.** ND: single pass over pixels, per pixel `O(n_fit·N)`. SPC:
`O(N_photons·N)` (two photon passes) + `O(N_pixels·N)` emit, with
`O(N_pixels·N)` memory (`3·N` accumulators/pixel) instead of the old
`O(N_pixels·n_t)` histogram. (`N` = harmonics, typically 1.)

**GUI.** `PhasorDialog` — period (**auto** by default: the operation's own rule,
`fimas/ops/phasor_window.h`), BG threshold, **Harmonics (1..N)**, all with tooltips;
a checkable *Instrument calibration* group box (reference τ / g / s) plus an **FIR
calibration** row (load / clear); a **keep / sum / pick** combo for a channel axis
and a **Per-frame** / **Per-Z** toggle + slab (`AxisNavSlabs`) for frame and Z; a **τ markers (ns)**
field drawn as cyan diamonds on the sampled locus, the semicircle at fine sampling (the MATLAB `disp_lb/ub/fixed`).
The hosted `PhasorView` is the **phasor cursor**: draw a shape on the `(g,s)`
plot (rect / ellipse / polygon / freehand toolbar) and the contributing pixels
(active display plane) are tinted on the image via a translucent `ImagePanel`
pixel-highlight overlay (`OpDialogBase::PixelHighlightSetter`); **Make ROI**
commits that selection as a persistent `MASK` ROI on the source image
(`OpDialogBase::RoiMaskCreator` → the ROI manager), reusable downstream. Right-
drag pans. The plot renders on a **black** background at **equal aspect** (a
true semicircle, `PlotView2D::set_aspect_equal`), and the density colour scale is
driven by the shared rich **`LutControl`** — `PlotView2D` is now a `LutTarget`
(colormap / range / γ / log / auto / histogram). Spin boxes size to their value
(`FieldsStayAtSizeHint`).

**Linked workspace (2026-06-22).** The dialog is the phasor workspace, bound to a
main-viewer panel showing the **parent** image. Opening the analyser on an existing
phasor **result** (detected by `input_is_phasor_result()`: the PARAMETER axis names
`g`,`s` — now persisted by `write_dimset`/`read_dimset`, so analysis mode survives a
session reload — or, as a fallback for older sessions, the producing op-graph node's
`op_type == "Phasor"`) enters *analysis mode*: it loads that result's `(g,s)` cloud immediately
(no recompute on opening; **Recalculate** / **Apply — update tree** recompute from
the parent), resolves the parent (`parent_ids.front()`), restores the parameters the
result was made with (`fill_params_from_used`), and asks MainWindow to bring
the parent on-screen (`OpDialogBase::ShowItemRequester` → the non-active visible
panel, else the active one). Highlight/mask targets are the **parent** image
(`parent_id_`); in the compute path the raw FLIM input *is* the parent, so behaviour
is unchanged. The cross-link is **bidirectional and live**, on the parent (or the result shown as an image):
- **phasor → image** — a drawn `(g,s)` ROI tints the matching parent pixels (the
  cursor described above, now targeting `parent_id_`).
- **image → phasor** — the ROIs selected in the dialog's Region list (which follows
  the viewer's ROI selection) are rasterised on the result grid and their pixels'
  `(g,s)` are drawn in each ROI's colour on the plot (`PlotView2D::set_point_highlight`,
  a mean-decay marker each via `set_mean_markers`),
  recomputed on every `OpDialogLiveBus::scene_changed` (ROI draw/move/select/delete,
  frame/slab change) at the parent's active plane.
- **cursor → phasor** — the live image cursor, its pixel plus the binned-cursor
  neighbourhood (carried in the extended `CursorPos{bin,item}`), is drawn as a
  separate set of **cyan dots** (`set_cursor_highlight`) on every
  `OpDialogLiveBus::cursor_moved` while the Region list's *Cursor pixel* row is selected, for a cursor over the parent or the result shown as an image.

**Workspace layout (2026-06-22 rework).** Left of the plot is a **phasor-ROI
manager** (draw-tool toolbar + a multi-select `QListWidget` mirroring/driving the
plot's ROI set via `PlotView2D::roi_entries`/`select_rois` + Delete/Clear + *Make
image ROI*), so several `(g,s)` ROIs can be drawn, listed and selected. The graph
controls (hold / clear / auto-limits / export / link) are a **vertical iconised
strip** on the plot's right, matching the trace-plot buttons; the instrument-
calibration group sits to the **right of the parameter spinners** to keep the
dialog short. The `LutControl` runs under the plot.

**Persisted phasor ROIs (2026-06-22).** The `(g,s)` ROIs live in `(g,s)` *world*
space — a different space from the image-domain `rois` — so they are stored
separately on the result item as `FIMSDataItem::phasor_rois` (opaque viewer JSON,
Qt-free; `PlotView2D::export_rois`/`import_rois`, format `[{shape,pts:[[g,s]…]}]`).
The dialog writes them on every ROI edit and restores them when the analyser
reopens on that result. `write_item`/`read_item` persist the string additively (a
HDF5 string dataset; absent ⇒ `""` on old sessions, no `format_version` bump;
written even for lean recipe items, which the user-drawn ROIs can't re-derive).

**Stage-2 polish (2026-08-24, dialog-only — op untouched).** Closes two of the
three residual-polish carry-overs:

- **Multi-frame ROI shade** — `selected_mask` now aggregates over exactly the
  frame/Z slab **window** the cloud was built from (union of planes, early-out
  per pixel), instead of testing only the window's lo edge: a pooled
  multi-plane cloud previously left pixels unshaded whenever their in-ROI
  `(g,s)` came from a later plane in the window. The window is clamped to the
  RESULT's axis sizes, so pooled (collapsed) axes reduce to their single plane
  and single-slice data behaves exactly as before.
- **Slab/keep restore on reopen** — `fill_params_from_used` now also restores
  the pooling from the result's op params (they encode it fully:
  `frame`/`z` = keep | sum | `<index>` | `"lo:hi"`, `channel` =
  keep/sum/pick): the new shared `AxisNavSlabs::restore_axis` (the inverse of
  `axis_param`; available to Barycentric too) sets the keep toggles + slab
  windows, and the channel `AxisCtl` combo/spin is driven directly. Everything
  restores signal-blocked (`set_range` emits none) with one coalesced
  `nav_timer_` cloud reload at the end.
- **Link semantics deliberately unchanged** — the L button still pushes the
  dialog's full slab window to the viewer and pulls width-keeping; Kai will
  evaluate the "lo-only" alternative on real data before any change.

**Stage 3 §3.6 (2026-08-31, v1.5.0).** The pass that put the *number* on trial.

1. **★ One measurement was giving two answers.** The ND path integrated with
   `trapz` (MATLAB-faithful) while the SPC path summed rectangles — a deliberate
   earlier choice, on the sound argument that delta-sampled photons need no
   endpoint correction, but one never reconciled with the rule that the three
   kinds must agree. On identical photons (256 bins, 12.5 ns period, τ = 2 ns)
   `tau_phi` came out **1.5676 ns as an image and 1.5094 ns as photons — 3.85%
   apart**, decided by nothing but how the file happened to be stored. The rule
   is now the `integrate` parameter, applied to both kinds *and to the
   reference* — a calibration integrated differently from the data puts back
   exactly the systematic offset it exists to remove. Default `trapz` leaves
   every ND result unchanged; SPC results move by the figure above.
   `rect` is still available, and is the honest choice for photon data provided
   the reference is measured the same way.
   Reaching `trapz` event-natively costs two extra counters per pixel (the first
   and last bin of the window) — `PhasorSums::phasor_trapz` — so the path stays
   single-pass with no per-pixel histogram.
2. **★ The SPC path assumed z = 0**, the same defect found in GatedInt: a
   photon's frame counter carries both the temporal frame and the Z plane. Fixed
   with the shared `spc_split_frame()`; a photon Z-stack now yields a phasor per
   plane, tested per cell.
3. **The physics checked, not just the execution.** A calibrated mono-exponential
   lands on the **universal semicircle** at its ideal position — g and s within
   0.01, `tau_phi` within 0.05 ns of the τ that went in — using a synthetic
   FIR-convolved decay and the FIR itself as the reference.
4. **First `help_text()`**, a `### ` section per schema property, with the batch
   contract exercised rather than assumed.
5. **★ The lifetime was systematically short, and it was the conversion.** Kai
   asked for a simulation to settle trapz vs rect; it settled that question
   (they are equivalent once the reference uses the same rule) and exposed a
   larger one: **both were biased 2.4–5.1% low, at every lifetime, independent
   of photon count.** The cause is that `tau_phi = tan(phi)/w` assumes a
   *continuous* exponential. The data is always binned, and the phasor of a
   *sampled* periodic exponential is

       P(r) = (1 - r) / (1 - r e^{i.theta}),   r = e^{-dt/tau},  theta = w.dt

   a Möbius image of r ∈ [0,1] — still a circular arc through (1,0) and (0,0),
   but bowed INSIDE the universal semicircle by `(1-r)·r·(1-cos theta)/D`. That
   deficit is **linear in the bin width**, not quadratic: it halves each time
   the bins per period double. At τ = 2 ns on a 12.5 ns period the continuum
   formula reads **31.3% short at 16 bins, 9.2% at 64, 2.4% at 256, 0.6% at
   1024** — this is Kai's "the semicircle rotates more the fewer discrete levels
   there are", quantified.

   The inversion is closed form — `r = sin(phi)/sin(phi+theta)` from the phase,
   `r = B - sqrt(B²-1)` from the modulation — and is now the default
   `tau_model: "discrete"`. Monte Carlo (periodic decay, Gaussian FIR, Poisson
   noise, 400 trials, FIR-calibrated): bias falls from **−4.97 / −3.00 / −2.41%**
   at τ = 0.5 / 1 / 2 ns to **+0.00 / −0.06 / +0.03%**, with the spread
   unchanged. `tau_model: "continuous"` keeps the classical formulae for
   reproducing a published or legacy number.

   Two consequences worth knowing:
   - **A known-lifetime reference is now aimed at the sampled locus**, not the
     semicircle — aiming at one and inverting with the other would put the bias
     straight back. A FIR reference is unaffected (a zero-lifetime pulse
     targets (1,0) in both models). The existing calibration test caught this
     the moment the model landed.
   - **`rect` pairs exactly with the sampled model.** Over one full period the
     plain sum IS the exact DFT coefficient of a periodic decay, which is what
     the inversion assumes; `trapz` half-weights an arbitrary cut point in
     circular data. Residual bias at τ = 4 ns: `rect` +0.09%, `trapz` +0.54%
     (both under 0.07% at τ ≤ 2 ns). So `trapz` for MATLAB parity, `rect` for
     the last half percent at long lifetimes.

   **The window matters too, and it was broken.** The closed form assumes the
   sum spans exactly one laser period, so the wrap term cancels — true whenever
   the capture window IS the period, and exact there at any coarseness (0.00% at
   32 bins as at 256, ≤0.05% when the period is not a whole number of bins). It
   is NOT true for an **incomplete decay**, where the laser period is longer
   than the captured window (a 20 MHz laser into a 25 ns TAC range). Measured on
   a synthetic periodic decay with the window at a quarter of the period,
   `tau_phi` came back **50% low and `tau_m` 69% low** — silently, and just as
   badly under the classical formulae (51%), so this was pre-existing. The
   operator's own header nevertheless claimed incomplete decays were "handled
   natively". They were not.
   Fixed by inverting the actual truncated map, tabulated once per harmonic
   (`SampledInverter`) and never per pixel: 256, 128 and 64 captured bins of a
   256-bin period now all recover τ to **0.00%**. A window that covers a period
   keeps the cheaper closed form, and a point outside the table degrades to it
   rather than becoming a NaN pixel.

   **★ And then trapz turned out to have no case at all.** The rule was kept
   for MATLAB parity, on the reasonable assumption (Kai's) that the trapezoid
   rule would at least be *more* accurate when the decay is coarsely binned —
   the textbook O(h²)-vs-O(h) argument. Measured, it is the reverse, and not
   marginally. With a FIR calibration at 1e5 photons per pixel:

   | bins per period | `trapz` | `rect` |
   | --- | --- | --- |
   | 16 | **−24% to −29%** | +0.04% to +0.20% |
   | 32 | **−16% to −23%** | ≤0.02% |
   | 64 | **−9% to −16%** | ≤0.05% |
   | 256 | −0.4% to −0.5% | ≤0.04% |

   The textbook argument is about integrating a smooth function over an
   *interval*, where the endpoints are boundaries. A decay over one laser period
   is **periodic**: bin 0 and bin N are the same point, so the trapezoidal rule
   for periodic data is *identical* to the plain sum (and converges spectrally).
   What the code was doing instead was half-weighting bin 0 and bin N−1 — two
   different, *adjacent* samples — discarding half of two neighbouring bins for
   no reason. With 16 bins each sample is a sixteenth of the data, so the damage
   is enormous; with 256 it is small; it is never a gain.

   `rect` is also the only one of the two that is a Fourier coefficient, which
   is what the FIR-division convolution theorem requires.

   **`rect` is therefore the default from v1.9.0** (Kai's call, on these
   numbers). `trapz` remains selectable purely to reproduce an old MATLAB
   figure, and the schema and help say plainly that it is worse. Speed was never
   the argument either way: measured on a 256×256×256 image and a 10.5 M photon
   table, `rect/trapz` = **0.999 on both kinds**.

   **The dialog draws it.** `PhasorView` now overlays the sampled arc as a
   dashed curve beside the universal semicircle, suppressed when the two are
   indistinguishable (θ < 0.02 rad), so the reference the eye uses is the one
   the data can actually reach.

6. **A real `load_params`.** The old one was `return true;` and nothing else,
   which painted the green *"Parameters restored"* banner over a dialog sitting
   at its defaults. It now restores the period, threshold, harmonics, the whole
   calibration group, the FIR trace (which travels in the params, so a re-opened
   result carries its own calibration), `phase_ref`, the frame/Z slabs, the
   channel row and the bin radius — verified by an audit harness that reads the
   banner off the live widget. The axis-row half is the new shared
   `OpDialogBase::restore_axis_ctls`, for every analyser dialog that follows.

**Tests.** `tests/core/test_phasor.cpp` (41; the six of 155: an empty map as the lane's warning, each kept plane of the binned map against that frame and channel alone, the binned map on any threads with frames and channels kept or picked, what the run fell back on in the note, a cancelled run, the help's `output`): canApply accept/reject; output shape
(6 named params, TCSPC removed); raw mono-exp inside the semicircle with
`tau_phi ≈ τ`; **calibration-exactness** (reference = measured pixel ⇒ output
equals the ideal point and `tau_phi = tau_m = τ` to 1e-3); below-threshold ⇒
NaN; **SPC event-native exact phasor** (deterministic photon bins ⇒ analytic
`g,s` from `Σcos/N`, `Σsin/N` — now stated as `integrate:"rect"`, which is the
rule those two tests were always asserting); **multi-harmonic** layout (6·N
params, names `g/s … g2/s2`) and **SPC analytic g,s at harmonics 1 & 2**; **FIR calibration**
maps the reference decay to `(1,0)`; **frame `sum` pooling** (two starved frames
pool past threshold; `keep` leaves both NaN); **`finish_op` calibration** (output
`dt_s = 0`, spatial step preserved).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
