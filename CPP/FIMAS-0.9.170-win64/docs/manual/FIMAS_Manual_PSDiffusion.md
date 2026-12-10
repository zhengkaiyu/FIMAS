# Point-source diffusion (PSDiffusion)

**What it does.** Measures how fast a point source spreads out over time in a
line-scan and turns that into a diffusion coefficient. It tracks the width of
the spot frame by frame and fits how the width² grows with time.

**When to use it.** Estimating diffusion from a line-scan of a spreading source
(e.g. a photo-released or injected indicator).

## At a glance

**What it is for.** PSDiffusion measures the diffusion coefficient D of a
substance released from a point and imaged along a scan line over time (an X ×
T kymograph). It reads dense line scans and stacks (XT, XYT, XZT) and photon
(SPC) line scans, not point tables.

**When to use it — and when not.** Use it on a line scan of a spreading point
source. For frame scans use `PSDiffusion2D`. For the same protocol repeated
along Y, tick `pool_trials` (point-source mode). It refuses an item that gives
fewer than 3 time bins (frames ÷ `Tbin`), and `pool_trials` with fewer than 2
lines in the region.

**Choosing the parameters.** `mode` is the first decision. `spread` (the
default) tracks the profile width per time bin and fits σ²(t); `point_source`
fits the classical point-source solution, far steadier on faint or noisy line
scans. `Tbin` is the number of frames averaged per time point: raise it until
each profile has enough photons to look like a curve. The fit window
(`t_start`, `t_end`, or a rectangle drawn on the kymograph) must cover the bins
after the release where the curve is linear, and stop before confinement or the
return to baseline. `baseline_side` is a physical choice: `lead` for a clean
solution, `tail` for organised tissue where binding completes early; when
unsure, run both: the truth lies between them. `units: physical` reports D in
µm² per time unit instead of px². In the dialog *D units* is how D is shown: a
result on screen is re-expressed the moment the box changes (the operation's own
scale, the X step squared) - the D·T or σ² axis, the line, the readout - and the
axis says the units it shows; Apply keeps the result in the box's units (0.2.172;
the axis said px² whatever it showed before). The rest are in the *Parameter
reference* below.

**What you get, and how to read it.** `<name>_psdiff` holds one parameter
vector per line: `D`, `D_se`, `R2` and the windows the run resolved. With it
come the per-bin curve (`<name>_DTvsT` in point-source mode, `<name>_S2vsT` in
spread mode) and the kymographs `<name>_sub`, `<name>_fit` and `<name>_resid`.
D is per second and t0 in seconds on a calibrated item (the curves' and kymographs'
T axes in ms), per bin otherwise; the windows and the onset are bin indices either way. Read `R2` and
the note before `D`. When R² is below 0.5 or D ≤ 0 on a line, the note carries
`WARNING: sigma2(t) is not a rising line on N of M fitted line(s) (R2 as low as …)`
(`Dt(t)` in point-source mode): D there is not a measurement. Set the fit
window to the bins after the release, or use `mode: point_source` for a point
release. The note also warns when no line produced a D.

## In detail

**Output.** Per line (Y position, and per Z slice for a stack): the diffusion
coefficient D, its uncertainty (D_se), the starting width², the fit quality (R²),
the degrees of freedom, and an anomalous-diffusion exponent (alpha) — the σ² model; in the point-source model the starting width² is the virtual time origin (t0_virt) and alpha is the amplitude (K). Alpha near 1
means ordinary diffusion; below 1 means the spread is slowed
(crowding/confinement); above 1 means it's driven (flow/active transport). Works
on intensity images, FLIM data, and raw photon (SPC) line-scans alike.

**How a run goes (op 2.0.0, §3.6 increment 36).** Set the model and the
parameters, press **Calculate**, read the result; **Apply** keeps exactly what
Calculate showed. Nothing is fitted in the dialog any more — every view reads
the op's own outputs — so the picture on screen is the result, never an
approximation of it. The **Data** tile is the op's own input for the shown line
(channels summed, the temporal bin averaged, photons counted for SPC — an SPC
line scan now has a picture too).

**The region is the fit.** Draw a **rectangle on the main viewer** — a single
line-scan item shows its kymograph there (X across, T down), so the rectangle
sets the **X range and the fit window** at once: select it in the dialog's
region list and the *fit* window fields follow it (their **A** toggles are
released and the fields lock to the region; the region label under the list
says what it resolved to, e.g. `x [12,52] · bins [14,36] (from the region)`). *(0.2.174: increment 88's
rule for the shared region lists — an ROI drawn on x against T is no region of
the x–y image — had greyed the kymograph rectangle out here too, where the
kymograph IS the picture the analysis reads, so the region could not be chosen;
the list takes a rectangle drawn on x against T again, as the operation does.)*
On an **XYT** stack the viewer shows XY, so a rectangle there sets the X range
and **which lines** are fitted; the window then comes from the panel. *Whole
image* hands the panel back with the toggles it had. Any other shape
(ellipse, polygon, freehand) is a **mask**: samples outside it are excluded
from the fits, as a saturated or NaN sample is. The region's box is drawn
dashed on every tile, so it is visible in both spaces; picking a window by hand
(the fit window's **P**) while a region drives it drops the region, because the op
lets a region win. The draw tools — over the region list, beside the tiles —
arm the main viewer's tool.

**The cursor, and the plots (0.2.163).** Moving over a tile writes the time
and the position under the cursor in the tile's corner, in the units of the
fields they are read for — `T 0.042 s (bin 21)` over `X 5 µm (px 20)` — and
draws the two cursor lines on all four tiles. This works **before Calculate**
too: the Data tile is where the baseline window, the fit window and the source
are found, and the profile panel then shows the *data* at the cursor's time
(the plot the source's width and the background are read off). After
Calculate the profile panel shows that time's profile with its fit, as it does
from the D·T / σ² plot. The plots that go together keep one X axis: zoom, pan,
box-zoom or reset the D·T / σ² plot and the linear-fit residual under it
follows (and the other way round); the same for the profile and its residual.
The readout carries the operation's own warnings (they were in the result's
note only).

**A line drawn through a movie reads slower than the movie? (increment 79.)**
Measured on the kit's point source (truth D = 40 µm²/s; 64 × 64 px of 0.25 µm,
60 frames of 2 ms, the release at frame 8), PS Diffusion 2-D on the frames
against PSDiffusion on a *Line Profile* drawn through them (strip half-width 1):

| | faint (400 counts) | 2000 | bright (10 000) |
| --- | --- | --- | --- |
| PS Diffusion 2-D, as it comes up | 43 | 39.9 | 40.0 |
| line through the source — σ² spreading, as the dialog comes up | **19** | **34** | **27** |
| — σ² spreading, the window set to bins 9–22 | 76 | 51 | 40.5 |
| — point source C(r,t) (amplitude tied), as it comes up | 39.8 | 39.9 | 39.6 |
| — point source, free amplitude | 43.8 | 39.8 | 40.0 |
| line 0.25 µm off the source — point source, tied | 39.7 | 38.8 | 39.0 |
| line 0.5 µm off — tied / free | 39.8 / 40.1 | 36.7 / 39.3 | 38.1 / 40.2 |
| line 1 µm off — tied / free | 31.7 / 44.7 | 35.6 / 43.6 | 36.0 / 38.5 |
| line 2 µm off — tied / free | 15.7 / — | 27.0 / 8.8 | 29.1 / 40.2 |

Two things, then. **Where the line is drawn matters to the tied model only, and
little near the source** (from 2.3.0 the offset can be said: *line offset*, below): a cut through a Gaussian beside its centre has the
same width, so the free widths do not care, but its height rises late, and the
model that ties height to width reads that as slower spreading — 1–3 % low at
a quarter of a micron (half the source's σ₀ of 0.5 µm), 5–8 % at half a micron,
10–20 % at one, and a third to a half at two. **The slower estimate is the σ²
model with its window left automatic:** it then fits σ²(t) over the whole
recording — the frames before the release, where σ² is the width of the
background, and the late frames, where the spot is wider than the line and a
width measured on the line stops growing. On a bright source that is a clean
straight line with the wrong slope (27 for 40, R² 0.8–1.0). The point-source
model finds the release and ends its window where the trace has fallen to 1/e²;
PS Diffusion 2-D does the same, which is why the two agree and the σ² model
does not. For a point release use *Point-source C(r,t)*; with the σ² model set
the fit window by hand (a rectangle on the kymograph does it). Since 2.2.3 the
σ² result says so when its window starts before the release it can see
(`WARNING: the fit window starts before the release (found at bin 8) …`), and
the dialog shows it.

**What the line sees** *(2.3.0, increment 83 — the end user: "the 1D diffusion is currently only 1D projection of a 3D free diffusion ... we could implement the 1D diffusion for a 2D plane diffusion (this could be useful for nanofluidics in the future). The equations for these diffusion regimes are all there. make template data and test them to make sure accuracy")*. The point-source model ties the profile's height to its width through the law the peak falls by, u = D·(t − t₀) — and that law is the geometry's. **Geometry** (point-source model; `geometry`): *Volume* — a release in 3-D, the line through an optical section: the peak ∝ u^−3/2 for a thin section (what every result before 2.3.0 assumed), and 1 / (u·√(2u + σz²)) through a section of axial σz (*section σz*, `section_sigma`); *Plane* — 2-D diffusion in a plane that holds the line (a membrane, a slit; or a volume seen without sectioning): u^−1; *Channel* — 1-D diffusion along the line itself (a nanochannel): u^−1/2. (Crank, *The Mathematics of Diffusion*, ch. 3: the point source in one, two and three dimensions; the section is the 3-D cloud weighed by exp(−z²/2σz²) and summed along z.) The profile along the line is the same Gaussian, exp(−x²/4u), in all three — the source's size and the PSF along the line go into t₀. **A line beside the release** (*line offset*, `line_offset`; volume and plane): the peak is × exp(−y²/4u) — it rises as the dye reaches the line before it falls; across the line the spread is the spread along it, so the PSF needs no word of its own (typed across the line as well it read the whole window 2–4 % high).

Measured on molecules walked one by one (`t84a`: from a Gaussian patch of 0.5 µm, seen through a PSF of 0.212 µm — a two-photon one, axial 0.637 µm for a volume; 64 px of 0.25 µm, 60 lines of 2 ms, the release at line 8; 20 000 molecules on a baseline of 20 counts; three seeds; the D·t line / the whole window):

| the release, and the line | truth | read as a volume, thin (before 2.3.0) | a volume through the section | a plane | a channel | the free Gaussian (no law) |
|---|---|---|---|---|---|---|
| in a volume, through a two-photon section | 40 | 36.1 / 36.0 | **39.4 / 40.8** | 51.7 / 63.2 | 78.7 / 154 | 36.8 |
| the same, D 200 | 200 | 195 / 194 | **203 / 205** | 299 / 358 | 392 / 1311 | 161 |
| in a volume, a thin section (0.15 µm) | 40 | **41.7 / 40.8** | 44.3 / 46.4 | 61.8 / 69.8 | 86 / 136 | 36.7 |
| in a plane (a slit), the line through the release | 40 | 26.9 / 22.5 | | **40.4 / 40.2** | 67.9 / 105 | 40.9 |
| in a plane (a membrane), D 1, 50 ms lines | 1 | 0.66 / 0.57 | | **1.00 / 1.00** | 1.59 / 2.11 | 0.99 |
| in a plane, the line 0.5 µm beside the release — offset not said / said | 40 | | | 38.8 / 35.1 → **40.9 / 39.5** | | 43.0 |
| — the line 1 µm beside it | 40 | | | 33.5 / 25.5 → **40.4 / 39.7** | | 40.6 |
| in a volume, a two-photon section, the line 0.5 µm beside it | 40 | | 36.3 / 35.3 → **39.2 / 39.5** | | | 37.0 |
| in a channel along the line | 40 | 11.0 / 9.3 | | 19.2 / 16.7 | **39.9 / 39.6** | 39.8 |
| the same, D 400, 5000 molecules | 400 | 64 / 78 | | 107 / 141 | **383 / 392** | 438 |

**The geometry is the experiment's, and the wrong one is off by a factor**: a plane read as a volume two thirds and less, a channel read as a volume a quarter, the other way round half as much again. The free Gaussian (*Amplitude tie* unticked) assumes no law at all and reads the line right in all of them — noisier, and its whole-window fit is the tied one, with the law. A two-photon section read as thin costs a tenth; a thin section read as a two-photon one a tenth the other way. On the dialog the two rows under the point-source toggles hold the geometry combo (*Volume*, *Plane*, *Channel*) with *section σz*, then *line offset* with its *fit* and *sensor τ* with its *fit* (the lengths in the image's units; *thin* and *through* at 0); the readout and the result's note say the law the line was read with (`law: plane, the peak ~ (D t)^-1`). A step that names none of them is read as before, to the bit. Pooled trials (`pool_trials`) are read with the same law, the joint fit included (and with *fit*, with the offset found on their aligned average). The template kit has a release in a plane and in a channel (`plane_line`, `channel_line` in `f05_point_source.fimas`) with their worked examples.

**The offset found** *(2.4.0, increment 84 — the end user: "focal plane height can be specified if it improves estimate accuracy")*. *fit* beside *line offset* (`fit_offset`; volume and plane) has the whole-window fit find the line's distance from the release — from the offset given, or, from *through*, a grid of offsets first (up to 4·√(2u) at the window's end, each fit with the offset held, the least χ² the start; an offset given is tried against the grid as well and the lower χ² kept) — and the line is read again with it until the fit no longer moves it by more than its error. It turns the whole-window fit on; the result gains `line_offset, line_offset_se` (pixels) and the law in the readout gives it. The fit carries the offset as y², which has a slope at 0; where χ² rises off the line through the release, that is the answer (*"the line through the release (fitted, …)"*). Pooled trials find it once, on their aligned average, and every trial and the joint fit are read with it. **Through a thin section a release above or below the focal plane is the same factor** as one beside the line, exp(−h²/4u), so the offset found is then the release's depth (the end user's Alexa 488 puffs, the pipette's tip off the plane). Through a section of σz the axial factor is exp(−h² / 2(2u + σz²)) — the same once the cloud is much wider than the section (2D·t ≫ σz²: for Alexa 488, D ≈ 400 µm²/s, and a two-photon section of 0.64 µm, from about 5 ms after the release).

Measured on the walks above (`t86g`, three seeds; the D·t line / the whole window): the line 1 µm (4 px) beside a release in a plane — not said 30.5–34.0 / 24.4–25.7, said 38.4–40.6 / 38.6–40.2, **found** 38.2–41.2 / 39.6–41.1, at 3.95–4.10 px (from a grid and from 12 px alike); the line through the release, found at 0 (twice) and 1.0 px, D within 0.9 / 1.3 of it not asked; a volume through a two-photon section, the line 1 µm beside — found at 3.70–4.10 px, 39.3–43.8 / 40.0–42.3 (not said 33.3–37.6 / 27.4–28.0). Pooled (`t86n`, four trials of 10 000 molecules, the line 1 µm beside): D_joint 38.7–41.0 (said 39.6–40.6, not said 25.3–26.6). A release h above a thin section, the line through the point over it (`t86a3`: DF0056's line — 781 px of 0.18 µm, 1 ms lines — D 405, a source of 1 µm, a puff of 3 ms, the window from 10 to 200 ms after it; three seeds): 5 µm off — not said 353 / 216, found 405 / 406 at 5.01 µm; 10 µm — 204 / 60, found 404 / 406 at 10.02 µm; 15 µm — no line (−64 / 0), found 408 / 407 at 15.07 µm; in the plane, found at 0 and 405 / 405. (So far off that the law read through the release gives no D·t line, the whole window starts from the free fits' widths, which the offset does not move: `t86p`, the walks above 2.5 µm beside, found at 9.8–10.3 px, 40.4–44.5 / 39.6–42.2.)

**A clipped peak** *(2.5.0, increment 85)*. A sample at or above *Saturation* is clipped: the per-bin fits leave it out, and the whole-window fit — *clipped* beside the level — **censors** it (`clipped: censored`, the default): the sample says the signal there is *at least* the level, less the baseline taken off, and the model costs only where it falls below; *left out* fits nothing there (every version before 2.5.0). **The test is on the raw value** (2.5.0). Before, it came after the baseline profile was taken off, and a sample clipped at the level on a baseline of a few hundred counts read below it and was fitted as it stood — a flat top fitted as the cloud. That, not leaving the samples out, is what read a clipped peak as a line beside the release in 2.4.0 (`t87a`: the walks of `t86a3` — DF0056's line, the source a hundred times brighter, its early peak clipped at 60 000 — three seeds, the D·t line / the whole window): through the release 2.4.0 read 405 / 365 and found the offset 3.8 µm (433 / 416); 2.5.0, censored or left out, 405 / 405 and 0.3 µm (405 / 405); 5 µm off, found at 5.01 µm, 405 / 405. Ten times brighter still (34 000–54 000 samples of the window clipped; two seeds) both read 405 / 405, and the offset of a line through the release comes out 1.1–1.5 µm: with the offset fitted and samples of the window at the level the note still warns. Censored and left out read the same on every clipped line measured; censoring keeps what the clipped samples say, and is the default. The note and the readout say how many samples the whole window censored.

On the end user's own Alexa 488 lines (`t87d`; channel 2, the level 64 000, windows from 10 ms after the release to 100, 200 and 400 ms) the raw test moves the numbers: DF0056 (4161 samples of the window clipped) through the release 168 / 158, 215 / 179, 254 / 194 (2.4.0: 26 / 30, 186 / 122, 253 / 164), the free Gaussian 390, 299, 292 (170, 236, 276), the offset found 7.8–8.0 µm off and 372 / 361, 324 / 328, 308 / 321 (2.4.0: 11–13 µm, 264 / 273, 344 / 336, 360 / 369); DF0032 (2044 clipped) through 336 / 332, 331 / 339, 274 / 340, the offset found 1.0–2.2 µm off and 347–349 / 348–349, 335–336 / 350–351, 275 / 343–344 (left out and censored within 0.25 µm and 2 µm²/s of each other). Still short of the ≈ 405 µm²/s expected for Alexa 488 in water at 20 °C: a line whose early lines are clipped over hundreds of pixels keeps little of the release's own shape.

**Through a sensor** *(2.5.0, increment 85 — the end user, on the sensor's kinetics: "you can add this as an option. but often this is not measured")*. A ligand seen through a sensor (a glutamate or calcium indicator) is the sensor's response, not the concentration. *sensor τ* (`sensor_tau`: ms; bins on an uncalibrated time axis) says a first-order response, dF/dt = (C − F)/τ, from the release on; *fit* beside it (`fit_tau`) has the whole-window fit find τ (the box its start; *instantaneous*: two bins). Either turns the whole-window fit on. The response starts at the release: the line before the one the release is found in, looked for whatever `auto_detect` says (it sets no window here). The model is the concentration on a grid of quarter lines from there, each step the response's exact solution for C linear over it; with *fit* the result gains `tau, tau_se` (ms), and the readout gives τ used or found. **The D·t line and the per-bin fits read the response as it is**: through a slow sensor they read D low — the whole window is the number. Measured (`t87s`: the kit's line — a release in a volume through a thin section, D 40, 4000 counts at the release — seen through a response filtered in 32 held steps a line, not the fit's; three seeds; the D·t line / the whole window): τ 3 lines (6 ms) not said 37.7 / 6.1, given 37.7 / 40.1, fitted 37.7 / 39.7 at 2.97 lines; τ 10 lines not said 17.2 / 7.2, given 17.2 / 40.1, fitted 17.2 / 41.6 at 10.2 lines; no sensor, fitted 0.2 lines, 40.7 (40.5 not asked). The whole window through a sensor is started from three values of D (through the sensor the D·t line's D comes low, and from it alone the fit can stop in another minimum: 60 for 40).

**The automatic windows on a channel.** The automatic baseline, start and end come from the release found in the data, and the release from a trace that rises at it and falls after the puff — the whole line's mean, in a volume and in a plane. A channel holds the dye on the line: its whole mean rises at the release and stays level, and the brightest bin of a level trace is wherever the noise put it (the kit's `channel_line`: the "peak" at line 23 of a release at 8, the fit started at 38 and read 57 for 40). With *Channel* the release is found from the line's brightest stretch instead (the largest 5-px mean along it), which falls after the puff as the peak does, (D·t)^−1/2. Measured (`t84d`, `t84e`; a channel with photon noise — one molecule in ten gives a count, 5 000 or 20 000 molecules, released at once or over 4 or 10 lines, three seeds; nothing given): the release found at its line in 32 trials of 32, and the fit's start right after the puff in all of them (line 10–11 for a release at once, 14–16 for a 4-line puff; the whole line's mean: the release in 18, the start within 2 lines of those in 2); D 36–48 / 35–46 in 17 runs of 18 — the 18th, dim and a 10-line puff, 16 / 14 where the start's breakpoint (as for every geometry) moved the fit to line 40 — where the whole line's mean gave no fit in 8 of 18 and 16–64 in the rest; the kit's `channel_line` 40.9 / 39.0. The volume and the plane are found as before, to the bit. **A line beside the release** is the exception the automatic start does not know: its trace peaks when the dye reaches the line, not at the puff's end, and the start is taken after that peak — a plane, the line 1 µm off and the offset said, read 32–52 for 40 (the whole window 34–48; `t84d`, a release at once or over 4 or 10 lines, three seeds) where a start given just after the release read 40–41. Give the start there (*t start*, or a rectangle on the kymograph). **The detection on a restore.** The detection (`auto_detect`) is not a field of the form: the form turns it off when the baseline and the start are both given, and only then. A step that says otherwise — written by a batch or by hand, with both windows given and the detection on, or with it off and a window automatic — reads differently from the form (the release's centre and size move with it), so Alt+double-clicking its result says *Not fully restored* with that reason.

**What Apply saves.** `<name>_psdiff` — one parameter vector per line (Y, and Z),
now ending with the windows the run resolved (`bl_start, bl_end, fit_start,
fit_end, onset, x0_used, src_diam`), so a saved result states the windows behind
its D without the dialog; the per-bin curve the line was fitted to —
`<name>_DTvsT` (Dt ± SE, C(r,t) model) or `<name>_S2vsT` (the measured σ²,
spread model; op 2.1.0); and the three kymographs the fit is judged on, on the input's X axis and its T axis in bins of Tbin frames:
`<name>_sub` (what the fit saw — baseline profile and fixed background
removed), `<name>_fit` (the model) and `<name>_resid` (`_sub − _fit`). Pooling
gives `_Dpool / _trialavg / _Dpertrial` in place of `_psdiff`, with the average's curve and tiles.
Re-opening any of them (Alt+double-click, the Analyser menu with it selected, or the tree-follow)
fills every view from the stored items without recomputing.

**Lines and the slider.** The result holds every line; the slider (shown when
the item has more than one Y row) picks which line the tiles, the plot and the
readout's first column describes. With **Pool Y as N trials** ticked, Calculate runs all
three pooled estimates (one full fit per trial), the slider gains a *trial
average* position on the far left, and the readout gains a blue column for each.
Selecting an XY rectangle before pooling restricts the trials to its rows.

**Time on an uncalibrated stack** is bins: every output axis is in bins and D
reads px²/bin (v1.7.13 fitted per frame while the axes claimed 1000 ms per bin).

**Dialog parameters.**

- **Model** — *σ² spreading*: track the profile width frame by frame and fit
  width² vs time (slope = 2D); the default before 0.9.155. *Point-source C(r,t)*
  — the default since 0.9.155 (PSDiffusion 2.6.0, as in PS Diffusion 2-D; a bare
  batch step too): fit the classical
  point-source solution instead — each time point's peak height and width are
  tied together through one number, D·t, which is far steadier on faint or noisy
  line scans (a brief pressure ejection sampled at the source, for example). The
  preview then shows **D·t versus t**: the linear stretch is free diffusion and
  its slope is D; the curved head is the pressure/mixing "puff" — exclude it
  with the start/end time bins. An optional **global fit** refines D by fitting
  the whole image at once (best on very faint data), and also reports the
  ejection's virtual time origin and the background level. The dialog records
  the model it ran. A σ² run the dialog recorded before 0.9.155 named none — it
  is still a σ² run, because it names the width estimator and the background
  pedestal, which only σ² spreading reads; a step that names no model and
  neither of those is a point-source step.
- **Temporal bin** (`Tbin`) — how much time to average per time point (more = less noise, fewer
  points); one frame by default (a bare batch step too since 0.9.155 — it averaged 3). Shown in real time (seconds) on a calibrated stack and snapped to a
  whole number of frames; on an uncalibrated stack it is a frame count.
- **Source size** — auto by default (a bare batch step too since 0.9.155 — it took 10 px). The spot's initial diameter in the image's own units (µm on a
  calibrated stack, otherwise pixels): widths narrower than this are treated as
  noise and skipped, and it seeds the width fit (in point-source mode it only
  seeds). Auto measures the source from the core of the profile at the detected
  ejection (the full width at ~67 % of peak — tighter than the full-width-half-max,
  which over-reads a peaked source) in the point-source model; in the σ² model
  Auto sends 0 — no floor and no seed — and nothing is measured into the box.
  Each of these fields has a small square **A**
  (auto) toggle beside it — leave it pressed to let the analyser resolve the value
  from the data (the resolved value is shown in the box), or release it to set it.
  The square **P** beside the source size measures it off the **Data** image: a
  size is a distance, so **drag** across the spot to set the width by hand, or
  **double-click** the spot to have the profile width measured for you at that
  time (the same full-width-at-67 %-of-peak rule auto uses). **The baseline and
  the linear-fit window are the standard range row** (0.2.174, as every range on a
  plot — Final Pass Principles §9): `[start] – [end] [A] [P]` for the baseline
  (one **A** for both ends), `[start] [A] – [end] [A] [P]` for the fit window.
  Press the row's **P**, then **drag down** the Data image — or, once there is a
  result, **across the D·T plot or its residuals** — from one end to the other:
  both ends are set (the time bins under the drag's ends on the image, the nearest
  bins on the plot), the **A** go up and the **P** is spent. A press without a drag
  sets nothing; Esc or **P** again: nothing changes. A box on **A** shows what the
  analyser resolved, greyed, and says *auto* after its unit. One **P** on the Data
  image at a time: a window's **P** puts up the x0 / source-size **P**, and theirs
  put up the window's. (Until 0.2.174 each end had a **P** of its own and a click
  set that end alone.)
- **x0 / fix** (beside the source size, **both 1-D models**) — the release centre
  of the source, with its own **A** (auto) and **P** (pick from the Data image)
  buttons. Auto estimates it from the **ejection itself** — the mean profile over a
  few time bins right after the detected onset, measured around the profile peak —
  so dye that stays stuck to tissue elsewhere on the line, or a plume that drifts
  later in the record, does not pull the centre off the release point. Set it by
  hand (or click the source with **P**) when the scene fools the detector — a
  second ejection site, a bright flash at the pipette, a reflection: the per-bin
  fits are then steered to your centre and bins that lock elsewhere are rejected.
  Tick **fix** to hold the centre exactly: the spread model stops re-finding the
  centroid each frame, and the C(r,t) models pin the shared centre and the global
  fit to it. In the σ² model x0 counts only with **fix** (the parameter reference's
  "as well as spread mode" does not hold): without it each frame's
  own centroid is used whatever the box holds, and with it on **A** the centre is
  the peak-windowed centroid of the line's mean profile over the whole record. For a source that does not move this removes a free
  parameter and steadies the width — and hence D — especially at low SNR.
- **Pool Y as N trials** (shown only when the item has Y > 1, in the C(r,t) model)
  — treat the Y axis as **repeated trials** of the same protocol rather than a
  spatial axis, and report one pooled D three ways:
  1. **mean of the per-trial fits ± SEM** — every trial fitted independently;
  2. **aligned trial-average** — the trials are aligned and averaged into a single
     image which is then fitted (this is what the plots, tiles and profile panel
     show while pooling is on);
  3. **global joint fit** — one shared D, t₀ and x₀ across all trials, each with
     its own amplitude and background. Usually the tightest.

  The per-trial fits and the joint fit are both kept, on purpose (Kai, 2026-10-12):
  the trials fitted one by one and averaged, and the trial-pooled global fit, side by
  side. They part company where a single trial is weak — with a window set long by
  hand, a trial's late frames are noise, and the per-trial mean reads low (20 trials,
  a true 0.5: 0.49 over 1000 frames, 0.43 over 2000, 0.28 over 4000) while the
  average's fit and the joint fit hold (0.47 – 0.50). Let the window find itself, or
  read the joint and average D for a long window.

  Pooling is offered in the **C(r,t)** model only. The pooling engine is built on
  the C(r,t) line fitter, and that is also the estimator worth pooling: on noisy
  synthetic data at a true D = 0.5, the amplitude-tied C(r,t) fit returns 0.51
  while the σ² width estimators return ≈ 1.2. Pooling a weaker estimator would
  buy precision on a biased number.

  **align** shifts each trial to its own onset (in T) and its own centre (in X)
  before averaging; trial-to-trial jitter otherwise smears the average and biases
  D high. Leave it on unless the trials are already aligned.

  **Calculate** runs all three (one full fit per trial — seconds each — which is
  why pooling is a tick, not the default); the numbers stay in the summary until
  a parameter changes, when the readout says "Calculate again". **Apply** saves
  everything: the three pooled Ds with their errors, the trial-average image, the
  per-trial D list, and the average's curve and tiles.
- **line slider** (beside the dims line, whenever the item has more than one Y row)
  — which line the tiles, the fitted profile, the D·T plot and the readout's first column describe;
  the result holds every line. With pooling on, the far-left position is the
  aligned trial average. Available in both 1-D models.
- **Fit loss k′** — estimate a first-order loss rate (uptake, binding, bleaching):
  the amplitude decays ×e^{−k′t} while the widths are unaffected. k′ is measured
  from ln K over the **fit window** and applied only when the decay is
  statistically significant, so a clean recording is left alone (the readout
  says "no significant loss"). Where loss is real, the per-bin D·T route still
  reads about 10–15 % low — tick **Global x–t fit** as well and read its D, which
  stays within a few per cent. The readout reminds you when loss is detected
  and the global fit is off.
- **Baseline side** (point-source model; the *auto lead / auto tail* combo, active
  while the baseline window is on auto) — which side of the record the automatic window is searched
  on. This is a **physical** choice, not a statistical one. *Lead* (pre-puff)
  measures the pre-existing background only. *Tail* (end of record) additionally
  contains the dye that **bound during this record** — so subtracting it removes
  the bound background, which is right in organised tissue *when binding
  completes early*. Measured on synthetic truth (true D = 2500): fast binding →
  tail exact, lead 0.30×; slow binding → tail 2.35×, lead 0.35×; bound-pool
  photobleaching → both low (lead 0.40×, tail 0.63×). **The truth is always
  bracketed by the two**, so when unsure run both: agreement means binding is
  fast or negligible; disagreement measures the binding-kinetics systematic, and
  the honest report is the bracket. On either side, the window itself is found
  automatically as the **flattest segment** of the T-trace — a
  detector-activation transient at the start, or residual decay at the end, is
  not flat, so the search walks past it, and a guard bin is kept before the
  detected onset.
- **Baseline statistic** (the small combo after the baseline window) — how the
  baseline profile B(x) is measured over that window:
  - **mean** (default) — the expected background. This is the right choice for
    photon counting, because what adds to your signal is the expected rate.
  - **median** — a robust choice for **bright, non-sparse** data (analogue
    detectors, long bins), costing about 1.2× the noise of the mean. It is **not**
    a drop-in improvement: on photon-sparse data a per-pixel median is the empty
    level the pixel sits on most of the time — measured 0.00 where the true
    background was 4.90 and 17.50 counts — so the background you meant to remove
    survives untouched.
  - **robust** — the mean over the bins that survive an outlier test on their
    **whole-frame total**. Identical to the mean on a clean window (it drops
    nothing), but immune to a stray transient inside the window, and it stays
    correct on sparse data because it rejects whole frames rather than trimming
    photons pixel by pixel. Reach for this when something bright may have wandered
    through the baseline period.
- **Centre weight** — the complement of Edge weight: the core keeps full weight
  and the far field fades to a 5 % floor. For a **narrow source in a noisy field**
  — a viscous medium where diffusion never reaches the rim, so the rim is pure
  noise or artefact. Weighting cannot bias a correct model, only steady it; the
  measured benefit is modest in the C(r,t) models (the release-centre gate and the
  per-bin offset already defend the rim) and largest for free per-bin Gaussians
  (Amplitude tie off) over a drifting, structured rim. Mutually exclusive with
  Edge weight.
- **Saturation** — *auto* by default (0.9.155, the decision sheet's question 62): the
  ceiling of the item's storage type — 255 for an 8-bit item, 65535 for a 16-bit one —
  and no level for a float item (an average, a summed reconstruction), photon counts,
  or an item of more than one channel or with a decay axis (the line is their sum,
  which no storage ceiling bounds — 0.9.157: an 8-bit item of three channels, none
  near 255, had its centre clipped at 255); 0 = no level; or type your detector's level (64 000 on the end user's rig). The note
  says which level was used. Samples at or above it (the raw value, in both models —
  the point-source model since 2.5.0, the σ² model since 2.6.0; it tested the value
  after the baseline and the pedestal were taken off) are
  clipped: left out of the per-bin fits so they don't distort the width, and
  in the point-source model's whole-window fit censored or left out as
  **clipped** beside it says (*A clipped peak*, above).
- **sensor τ** with **fit** (point-source model, the geometry's second row) — the
  sensor's response time, ms (*Through a sensor*, above).

**Reading the result** *(the box headed* Result (the shown line) *beside the parameters; 90c — it was two
"|"-separated rows of text at the bottom of the dialog)*. A table: a column per estimate, a row per quantity.
**The first column is the line on screen** — the trial average, or the line picked with the
slider: its D·T-line **D ± SE** (σ² spreading: from the slope 2D, with σ₀², R² and α), the **global D** (one x–t
fit of the whole line, usually the tightest single-line estimate, with its background), t₀, R², the detected
onset and k′. **The blue columns are pooled across the trials** (pooling ticked): **mean ± SEM** (independent
per-trial fits — the honest error bar between repeats), **aligned avg** (the aligned average image fitted once —
best for faint data) and **joint** (one shared D across every trial — usually the tightest). The three agree on
good data; a spread between them measures trial-to-trial inconsistency. Under the table: the loss warning in amber when
loss is present and the global fit is off, or how many trials were pooled; the law the line was read with, the
sensor and the clipped samples; then the other warnings in amber (photon-sparse bins, the operation's own), a line each, and — when a parameter has changed since — "Calculate
again". The **?** chip beside the table carries this explanation in the dialog itself. What a **P** asks for
(drag down the Data image …) is said in the button row, not over the result.

**The kymograph tiles read left to right as the analysis pipeline**: **Data**
(raw), **Subtracted** (after the baseline profile B(x) — and any fixed bg — is
removed: this is what the model is fitted against, and what the fitted-profile
panel plots), **Fit** (the reconstructed model), **Residual** (Subtracted − Fit;
orange = +, blue = −). Subtracted and Fit share one grey scale so they read
against each other, and a good fit leaves the Residual tile as uniform speckle.

**Hovering the kymograph tiles.** Move the mouse over any of the Data / Subtracted /
Fit / Residual tiles and the whole dialog follows the cursor: the row under the mouse
picks the **time bin** — the fitted-profile panel shows that bin, a dashed T line
tracks across all four tiles and a T marker follows on the D·T plot — and the
column picks the **X position**, drawn as a vertical dashed cursor on the tiles
and as an X marker on the profile plot, so a feature you see in the 2-D image can
be read off in both 1-D plots at once. Hovering the D·T plot still works and
drives the time bin alone (it carries no X).

**Reading the fitted-profile panel on photon-sparse data.** With a small temporal
bin, a single frame of a photon-counting image is mostly EMPTY pixels: the profile
becomes a comb of zeros and single hits rather than a smooth curve. The empty
pixels all land on the same line — **minus the baseline profile**, −B(x), which the
panel draws as a pale grey reference — and where the baseline has a hump (dye bound
to tissue around the source) that floor **dips there**. It looks like a hole in the
data at exactly the source position, but it is the zero-signal level, not a
deficit: the signal is in the scattered hits **above** the line, and their density
is highest at the source. The fit sees the mean of the two populations, so it stays
unbiased — just noisy. Raise the **temporal bin** until each profile has enough
photons to look like a curve; in the point-source model the readout warns when
more than 60 % of the pixels in the fit window are empty.
- **Width method** — *moment* (fast; a peak-windowed second moment that ignores
  the noisy profile tails) or *fit* (a Gaussian fit, steadier still on noisy
  lines); the σ²(T) plot shows the choice after the next Calculate. It is disabled in the
  **Point-source C(r,t)** models, which fit the width through the model itself.
  For faint / tissue data — where the per-frame width is dominated by noise at the
  dim tail and the σ² fit degrades — the C(r,t) model is far more robust than
  either width estimator, because it ties the width to the bright peak amplitude.
- **Subtract bg** — removes a flat background from each profile so a
  pedestal doesn't make the spot look wider (on by default).
- **SNR weight** (σ² spreading only) — fit the σ²(T) line by weighting each time
  point by its brightness (integrated intensity), so the dim, noisy tail counts
  less and a low-signal return phase can't skew D. Off (default) uses the robust
  Theil-Sen line. Turn this on when the width is clean early but noisy late; it
  pulls the σ² estimate toward the high-signal frames.
- **Edge weight** — fit each spot's profile by trusting its **shoulders** more than
  its peak, so a **saturated** (clipped) centre or **stray fluorescence stuck to
  tissue** at the source doesn't set the width — the ±1–3σ flanks do. Available in
  the point-source models and, in σ² mode, when the width method is Gaussian NLLS
  (the second-moment width has no fit to weight, so it's greyed out there). Leave it
  off for clean spots; turn it on when the peak is unreliable.
- **D units** — report D in pixels²/time, or in µm²/time using the pixel size.
- **Baseline / linear-fit window** — the baseline and the stretch of
  time the linear fit covers, entered in real time (seconds) on a calibrated
  stack. On **auto** (point-source model) the fit start is just after the
  detected puff and the fit end is where the **whole-line signal trace has
  decayed to ~1/e² of its peak**:
  the trace falls as 1/(t−t₀ᵥ), so this keeps about seven times the puff time —
  and when uptake or bleaching steepens the decay, the window shortens by itself,
  exactly when a long window would bias D most. (Floor of 8 bins; the window never
  runs into a tail baseline. In the σ² model an automatic baseline is none and an
  automatic window the whole record — *A line drawn through a movie*, above.) Use
  an explicit fit window to measure D over the
  free-spreading phase only,
  before the source hits a boundary (confinement) or fades back to baseline; the
  baseline, puff, and fit periods are shaded grey / orange / green on the plot and
  the fitted D·T line is drawn straight over the fit window. The baseline can be
  taken **before or after** the puff: with a clean pre-pulse, use the start; but
  when you puff into organised tissue, residual dye binds and forms a new
  background that only shows up **late**, so set the baseline to the **tail** of
  the recording and keep the fit window on the early rise — the tail is measured
  as the background and subtracted, and the fit still runs. (Pick a tail window
  after the source has actually dispersed; if the spot is still spreading there,
  the baseline swallows some of it and D reads high.)

**Re-opening an analysis.** **Alt**+double-click a PSDiffusion result in the data
tree (a plain double-click only displays it) — the `…_psdiff` map or the
`…_DTvsT` curve — to re-open the analyser on its parent
line-scan with the exact settings that produced it. Adjust anything and **Apply —
update tree** overwrites the result in place, or **Apply — new** saves a fresh copy
alongside it. You can also switch which line-scan you're analysing from the **Data
item** dropdown at the top without closing the dialog.

**Inspect region (crop the fit, not the data).** Draw or pick a region in the
ROI list to restrict the fit to that box — it does **not** crop or alter the
data item, it only tells the fit which columns to look at, and which lines (a
rectangle on an XYT stack) or which time bins (a rectangle on a line scan's
kymograph: the fit window, *The region is the fit*, above). Drawing a tight box
around the source speeds inspection and keeps off-source noise and dead columns
out of the fit; the X range alone leaves the diffusion coefficient unchanged,
because D depends on how fast the spot spreads, not on where in the frame you
measure it. Leave the ROI empty to
fit the whole image. One caution: don't draw the box so tight that the spot
grows out of it by the last fitted frame — clipping a still-spreading source
reads a slower spread and biases D low; enclose the spot at its widest.

**Reading the panels.** The five panels across the top — Data, Subtracted, Fit,
Residual and Profile — are the **same width** and share the **X** axis: the four kymographs
are drawn with X across and time running downward, and the profile plots intensity
against the same X, so they line up column-for-column. The **Profile** panel shows
the **fitted profile at one time point**: move the cursor along the D·T-vs-T (or
σ²-vs-T) plot and it shows that instant's X-profile as circles with the fitted
curve as a line — the actual curve that was fitted, temporal binning included, so
you can watch the spot spread and check the fit bin by bin. A vertical marker on
the plot and a matching **dashed line across the four kymographs** show which time
point you're viewing. Under the profile is its own **residual** (data − fitted
curve vs X) — structure there means the model missed that bin's shape. Under the
main plot is the **linear-fit residual** (data − fitted line vs time): when the
points scatter flat around zero across the green fit window, the growth is linear —
genuine free diffusion — while a systematic bend flags where the source starts to
confine or the signal returns to baseline, so you can trim the fit window to the
flat stretch. Both residual plots draw their points as **+ marks** (versus the
data's open circles) and share the axis of the plot directly above them, so their
own x labels are omitted. The **fitted D, its error, t₀, R² and onset** are in
the **Result** box beside the parameters, above the button row *(0.2.175, Final Pass Principles §9; they were a
line at the bottom of the dialog)*.

**Picking values off the image.** Beside the x0 and source-size boxes are small
**P** buttons (the square twins of the **A** auto buttons). Press x0's and click
the **Data** image: the click's X sets the release centre (*fix* is left as it
is: the point-source model is steered by x0 alone, the σ² model only with *fix*);
the source size's takes a drag across the spot or a
double-click. The baseline and the fit window have one **P** each (the range row
above): press it and drag down the Data image — X across, time down — or across
the D·T plot. Each is a one-shot pick, so a window is read straight off the
kymograph instead of typed in seconds.

**Tips (point-source mode).** The result includes a `…_DTvsT` curve item —
open it to judge the linear region by eye, then set the fit window to cover just
that stretch. The plot scales its vertical axis to the fitted window only, so the
pressure-puff spike and the noisy tail outside it don't squash the fitted points
against the bottom (the whole curve is still drawn — the outliers just run off the
top). The result view shows four matched kymographs — the raw
**Data**, the **Subtracted**, the **Fit** and the **Residual** — each shaded with the baseline (grey),
puff (orange) and fit (green) periods so you can see which columns are which
straight on the image: a good fit leaves the residual a near-uniform dark tile,
while any structure in it flags where the model misses. Background subtraction and
width method are ignored in this mode (the model fits the background itself).

**Tips.** Check R² — a good linear growth of width² with time means clean
diffusion. The top of the dialog shows the raw **Data**, **Fit** and **Residual**
kymographs (in σ² spreading mode too): here the Fit is each frame's Gaussian drawn
at the width the linear law predicts, so structure in the Residual flags where the
width stops following the line. If the source moves as well as spreads, the width
is measured around its own centre each frame, so drift no longer inflates D. Look
at alpha to tell ordinary diffusion apart from confined or driven motion; if alpha
is below 1 (confinement), set the fit window to the early, free-spreading part to
get a clean D.

**Pooling repeated trials (XYT).** If you run the same puff protocol several times
and stack the line scans along Y — one trial per Y line, say 10 puffs in the same
solution — the trials share one true D, and pooling them gives a better estimate
than fitting each and averaging the Ds (a weak trial still contributes, brighter
trials count for more, and you avoid the bias of averaging fitted numbers). Turn on
**Pool Y as N trials** (point-source mode) and it reports D three ways: the **mean of
the per-trial fits ± SEM**, a fit of the **aligned trial-average** image, and a
**global joint fit** that shares one D across all trials. It also returns the
averaged kymograph and a per-trial D list so you can spot an odd trial. Keep
**align** on (the default) unless the trials are already registered — it
lines up each trial's onset and source position first, which the averaging step
needs (otherwise trial-to-trial jitter smears the average and reads D too high).
For heavier misalignment (whole-image shifts/rotations) you can still pre-run the
Align operator and switch this off.

<!-- examples:begin PSDiffusion -->
## Worked examples on the template data kit: PSDiffusion

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f05_point_source.fimas`, item `source_line`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"mode":"point_source","Tbin":1,"units":"physical"}
```

the line scan: the point-source model finds the release and D (um^2/s). It returns: the first value of the plane `D` = 40 (within 4); the first value of the plane `onset` = 8 (within 1).

**`f05_point_source.fimas`, item `plane_line`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"mode":"point_source","geometry":"plane","Tbin":1,"units":"physical","global_fit":true}
```

a release in a plane (a membrane, a slit) scanned along a line through it: the plane's law, the peak ~ (D t)^-1 (um^2/s). It returns: the first value of the plane `D` = 40 (within 4); the first value of the plane `D_glob` = 40 (within 3).

**`f05_point_source.fimas`, item `channel_line`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"mode":"point_source","geometry":"channel","Tbin":1,"units":"physical","global_fit":true}
```

a release in a channel along the line (a nanochannel): the channel's law, the peak ~ (D t)^-1/2 (um^2/s). It returns: the first value of the plane `D` = 40 (within 4); the first value of the plane `D_glob` = 40 (within 3).

**`f05_point_source.fimas`, item `source_line_clipped`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"mode":"point_source","Tbin":1,"units":"physical","global_fit":true,"saturation":4095}
```

the line on a 12-bit detector, cut off at 4095: the clipped samples censored in the whole window (um^2/s). It returns: the first value of the plane `D` = 40 (within 4); the first value of the plane `D_glob` = 40 (within 3).

<!-- examples:end PSDiffusion -->










**A missing sample** (NaN — Align's band, a bad frame) is left out *(2.5.3)*: a time bin that measured nothing is
missing in the line's mean trace, and the searches step over it — the release's onset, the flattest baseline window,
the auto fit end (until 2.5.3 it read 0: a dip that stopped the onset's walk back and moved the windows); a bin
whose every measured sample is at or above `saturation` (a flash that clips the whole line) reads the ceiling in the
trace — it read 0 too, so this one changes a result on data with no missing sample (measured: a clipped frame just
after the release put the onset a frame late and D 27 % high); a pixel with
no measured baseline is missing after the subtraction (it read B = 0, the raw level taken as dye); the source's
profile, its 1/e² window and diameter, and the spread mode's window cross a gap to the pixel beyond; the trials'
average leaves one trial's missing sample out, and a cell no trial covers is missing (it was 0). A multi-channel
sample with one channel missing stays out of its bin (the bin's mean of the samples measured in every channel).

<!-- parameters:begin PSDiffusion -->
## Parameter reference: PSDiffusion 2.6.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `Tbin` | integer | `1` |  | Frames averaged per time point (the per-bin MEAN, on ND and SPC alike); 1 (the default since 2.6.0) keeps every frame |
| `align_trials` | boolean | `true` |  | pool_trials: register each trial's onset (time) and source centroid (X) before averaging + jointly fitting, so trial-to-trial jitter doesn't broaden the average and bias D high. Turn off if the trials are already aligned (e.g. with the Align operator) |
| `amplitude_tie` | boolean | `true` |  | point_source only: true = per-bin single-parameter Dt with the amplitude tied to (Dt)^-1.5 (best SNR; requires the line through the source and negligible loss). false = paper-faithful FREE per-bin Gaussian (Dt = sigma^2/2 + SE) — robust to a line offset and to loss |
| `auto_detect` | boolean | `true` |  | point_source (1-D) only: detect the ejection from the data (mean-over-x trace onset + time-averaged profile; for geometry channel the line's brightest 5-px stretch, since the whole line's mean stays level) and use it for any UNSET window: baseline = pre-onset period, linear-fit start = post-puff, x0 restricted to the source neighbourhood, source size seeded from the onset profile. Explicit baseline_start / t_start / source_size always win; fails safely to the old behaviour when no pre-ejection period exists |
| `background` | number | `null` |  | Fixed flat background level (counts) subtracted before fitting, all modes. Omit (null) for auto (fitted / percentile / baseline-profile) |
| `baseline_end` | integer | `-1` |  | Last baseline time-bin (inclusive) |
| `baseline_side` | string | `"lead"` | `lead`, `tail` | point_source with auto_detect: which side the AUTO baseline window is searched on (flattest segment of the T-trace). lead = pre-puff: the pre-existing background only — clean solution, or slow binding. tail = end of record: additionally contains the dye BOUND during this record — organised tissue where binding completes early. Measured: fast binding, tail exact / lead 0.30x; slow binding, tail 2.35x / lead 0.35x — truth is bracketed by the two, so run both when unsure. Ignored when an explicit baseline window is set |
| `baseline_start` | integer | `-1` |  | first time-bin of an explicit baseline window (inclusive; <0 = none: point_source with auto_detect then finds one on baseline_side). Both models: the per-pixel mean over [baseline_start,baseline_end] is subtracted from every bin (a non-uniform tissue background, the paper's routine); point_source keeps the window's bins out of every fit, spread only when the window leads the fit |
| `baseline_stat` | string | `"mean"` | `mean`, `median`, `robust` | how the per-pixel baseline profile B(x) is estimated over the baseline window. mean = the expected background, correct for photon counting (a per-pixel median of sparse counts is simply 0, so nothing is removed). median = a robust choice for BRIGHT, non-sparse data, ~1.2x noisier than the mean. robust = the mean over the bins that survive an outlier test on their whole-frame total: identical to mean on a clean window, but immune to a transient in the window even on sparse data |
| `centre_weight` | boolean | `false` |  | weight the per-bin Gaussian fits toward the CORE, fading the far field (floor 5%) — for a narrow source in a noisy field (viscous medium: diffusion never reaches the rim, so the rim is pure noise/artefact). Weights cannot bias a correct model, only trade variance. Ignored when edge_weight is set. Applies wherever edge_weight applies |
| `clipped` | string | `"censored"` | `censored`, `left out` | point_source, the whole-window fit: a sample at the saturation level says the signal there is AT LEAST the level - censored: the model is held above it (it costs only where the model falls below the level); left out: the sample is not fitted (every version before 2.5.0). The per-bin fits leave clipped samples out either way |
| `edge_weight` | boolean | `false` |  | weight the per-bin Gaussian fits toward the ±1-3 sigma SHOULDERS, downweighting the bright core and the far field — robust when the centre SATURATES or stray fluorescence sits on organic matter. Applies to the Gaussian-fit width (width_method=fit) and the point-source per-bin fits; the moment width estimator ignores it |
| `fit_loss` | boolean | `false` |  | estimate a first-order loss rate k' (uptake / binding / bleaching): the amplitude decays x e^{-k't} while the widths are unaffected. k' is measured from ln K over the FIT WINDOW and applied only when the decay is significant (slope > 2x its error), so a clean recording is left alone. With real loss the per-bin D is still ~10-15% low - tick global_fit as well and read D_glob, which stays within 3% of truth. Reported as the loss_rate output. point_source only |
| `fit_offset` | boolean | `false` |  | point_source, geometry volume or plane: find the line's distance from the release with the whole-window fit (line_offset its start; 0 = a grid of offsets first) and read the line again with it; reported as line_offset, line_offset_se (px). Turns the whole-window fit on. A pipette's tip off the focal plane reads D low when its distance is not said (5 um off a thin section, the window from 10 to 200 ms after a release: 0.87 / 0.53 of D; found, 1.00 / 1.00). Pooled trials: found once, on their aligned average, and every trial and the joint fit read with it |
| `fit_tau` | boolean | `false` |  | point_source: find the sensor's response time with the whole-window fit (sensor_tau its start; 0 = two bins); reported as tau, tau_se (ms, or bins). Turns the whole-window fit on |
| `fix_x0` | boolean | `false` |  | hold the release centre x0 fixed (all models): the spread width fit stops re-finding the centroid each bin, and the C(r,t) models pin the shared centre and the global fit to x0 instead of taking the median of the per-bin centres — one fewer free parameter, steadier width and D for a source that does not move |
| `geometry` | string | `"volume"` | `volume`, `plane`, `channel` | point_source only: WHAT the line sees. volume: a release in 3-D, the line through an optical section (the peak ~ (D t)^-3/2 for a thin section; section_sigma thickens it). plane: a release in a plane that holds the line - a membrane, a slit (2-D), or a volume seen without sectioning: the peak ~ (D t)^-1. channel: a release in a channel along the line (1-D, a nanochannel): the peak ~ (D t)^-1/2. The wrong one reads D wrong by a factor (a plane read as a volume: two thirds of D; a channel read as a volume: a quarter) |
| `global_fit` | boolean | `false` |  | point_source only: additionally fit the whole x-t kymograph in the window to {K, D, t0, x0, bg} (single LM; most robust at low SNR) — appends D_glob/D_glob_se/t0_glob/x0_glob/bg_glob (+loss_glob with fit_loss) to the per-line result |
| `line_offset` | number | `0` |  | point_source, geometry volume or plane: how far the scan line passes from the release, in pixels of the line - beside it in the focal plane, or (through a thin section) above or below the plane: the factor is the same. 0 = through it. The peak is then x exp(-offset^2 / 4 D t): it rises as the dye reaches the line before it falls |
| `mode` | string | `"point_source"` | `spread`, `point_source`, `point_source_2d` | point_source (the default since 2.6.0, as in PSDiffusion2D): fit the classical C(r,t)=Q/(8(pi D t)^1.5)exp(-r^2/4Dt) — per-bin Dt fits with amplitude tied to (Dt)^-1.5 (robust at low SNR), a Dt-vs-t curve child, D from the linear region; subtract_background is ignored (bg is fitted). spread (the default before 2.6.0; a step naming no mode but width_method, subtract_background or snr_weight is spread): sigma^2(t)=sigma0^2+2Dt per-line width growth. point_source_2d: kept for old batch files — FORWARDS to the PSDiffusion2D operation (frame-scan tensor), which has its own parameters and help |
| `pool_trials` | boolean | `false` |  | point_source mode, ND or SPC XYT where Y indexes REPEATED trials of the same protocol: pool them into ONE more accurate D three ways — mean of the per-trial fits +- SEM, a fit of the aligned trial-AVERAGE kymograph, and a GLOBAL JOINT fit sharing D across trials. Outputs _Dpool (the scalars), _trialavg (the averaged kymograph), _Dpertrial (per-trial D) and the average's _DTvsT/_sub/_fit/_resid. A line range (region or roi_y0/roi_y1) selects which Y rows are trials. Ignored for spread mode / a Z stack |
| `roi_x0` | integer | `-1` |  | X range of the fitted region, first pixel (<0 = whole). Used when no region in rois sets the X range. Restricts the spatial area fit without materialising a cropped item |
| `roi_x1` | integer | `-1` |  | X range of the fitted region, last pixel (<0 = whole) |
| `roi_y0` | integer | `-1` |  | first line (Y) fitted (<0 = all); lines outside read NaN. Used when no region in rois sets the lines. 2-D mode: first pixel of the second frame axis (Y, or Z for XZ frames) |
| `roi_y1` | integer | `-1` |  | last line (Y) fitted (<0 = all) |
| `rois` | array | `[]` |  | Optional region(s). A rectangle drawn on the kymograph (X × T plane) sets the X range AND the linear-fit window in time; a rectangle on an XY(T) stack sets the X range and which lines are fitted. Several regions are joined. Any other shape is a mask: samples outside it are excluded from the fits. When a region sets a range it overrides roi_x0..roi_y1 / t_start / t_end. Empty = the parameters below apply |
| `saturation` | number | `-1` |  | Samples at or above this level (the raw value, every model) are clipped: left out of every per-bin fit and every width, and in point_source's whole-window fit censored or left out as clipped says. <0 = auto (the default since 2.6.0): the ceiling of the item's storage type (255 for 8-bit, 65535 for 16-bit), none for a float item, photons, or a sum of channels or of a decay; 0 = none |
| `section_sigma` | number | `0` |  | point_source, geometry volume: the axial half-thickness (1/e^0.5) of the optical section, in pixels of the line. 0 = thin (the peak ~ (D t)^-3/2); the peak falls as 1 / (D t sqrt(2 D t + sigma^2)). A two-photon PSF of 1.5 um FWHM along the axis: 0.64 um |
| `sensor_tau` | number | `0` |  | point_source: the sensor's response time - a first-order sensor (dF/dt = (C - F) / tau) the dye or the ligand is seen through, from the release on - in ms (bins on an uncalibrated time axis). 0 = instantaneous. Used by the whole-window fit (turns it on); the D*t line and the per-bin fits do not take it into account and read D low through a slow sensor (a line through a thin section, tau 10 frames: 17 for 40; the whole window with tau 40) |
| `snr_weight` | boolean | `false` |  | spread mode only: fit the sigma^2(t) line by weighted OLS with each bin weighted by its integrated (bg-subtracted) intensity (a Poisson SNR proxy) instead of unweighted Theil-Sen — down-weights the dim, noisy tail so D is not skewed by low-SNR late frames |
| `source_size` | integer | `0` |  | the source's diameter (px). point_source: seeds the first stage of the fit; 0 = auto (the default since 2.6.0): measured from the onset profile when auto_detect finds the ejection. spread: floors the width (sigma >= source_size/2) and seeds a width fit; 0 = no floor |
| `subtract_background` | boolean | `true` |  | Subtract a robust (10th-percentile) baseline from each profile before measuring the width (spread mode; ignored when an explicit background is given) |
| `t_end` | integer | `-1` |  | Last time-bin index in the fit. <0 = auto: spread, the last bin; point_source, the whole-line T-trace's 1/e² cut — the trace decays as 1/(t−t₀ᵥ), so the window ends at ≈7.4× the puff time, shortening automatically when loss steepens the decay (floor 8 bins; never into a tail baseline). Set explicitly to exclude a confinement plateau / return phase. Overridden by a region drawn on the kymograph |
| `t_start` | integer | `-1` |  | First time-bin index in the fit (<0 = from the start, or where auto_detect puts the post-puff start). Overridden by a region drawn on the kymograph |
| `units` | string | `"pixel"` | `pixel`, `physical` | D units: px^2/(time) or, with the X step, µm^2/(time) |
| `width_method` | string | `"moment"` | `moment`, `fit` | sigma^2 per frame from the second moment (fast) or a core/math/fit 1D-Gaussian NLLS (robust) |
| `x0` | number | `null` |  | the release centre (px). Omit (null) for auto. point_source: detected from the ejection; supplied, it steers the per-bin fits and rejects bins that lock elsewhere on the line; with fix_x0 it is also pinned. spread: read only with fix_x0 (the centre every bin's width is measured about); without it each bin finds its own centre |
<!-- parameters:end PSDiffusion -->

<!-- speed:begin PSDiffusion -->
## Speed and threads

**Uses the threads for part of its work** — the lines of a stack (each fitted on its own) are shared among the threads, and pooling a trial set fits its trials side by side; a single line scan runs on one core.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end PSDiffusion -->

## Design & implementation

*(… point-source v1.4.0; baseline/tie/loss/2-D v1.5.0; auto-detect v1.6.0; robust onset+UI v1.6.1; fit/residual kymograph v1.6.2; tail-immune moment v1.6.3; physical-unit fields + solid fit line + de-duplicated XT v1.6.4; period-shaded + titled kymograph tiles v1.6.5; filled/growable tiles + width-method-aware σ² preview v1.6.6; SNR-weighted σ² line fit (op) + σ² Fit/Residual tiles + square "A" auto toggle v1.6.7; fit-window auto-Y on the σ²/D·T plot v1.6.8; fix-x0 (fixed release centre) width fit + tail-immune source-size estimate (width@0.67·peak) v1.6.9; analyser re-edit scheme (retarget/analysis-mode + double-click re-open) v1.7.0; ROI fit-crop (roi_x0..y1, 1-D X + line / 2-D XY box) v1.7.1 2026-08-22; **separate PS Diffusion 2-D analyser** — the frame-scan tensor mode moved to its own dialog (PSDiffusion2DDialog) with a frame scrubber + fitted-ellipse overlay, removed from the 1-D dialog's Model combo 2026-08-23; **1-D dialog kymograph tiles rotated to X→/T↓ + narrowed, a 4th hovered-bin fitted-profile panel, and a linear-fit residual trace under the D·T/σ² plot** 2026-08-23; **trailing (tail) baseline** — the baseline window may LEAD or TRAIL the fit window (dye bound to tissue at late time forms the new background); the engine/op no longer push the fit start past a tail baseline, which had left zero fittable bins 2026-08-23; **edge (shoulder) weighting** — `edge_weight` weights the per-bin Gaussian fits toward the ±1–3σ shoulders (saturated / contaminated core), op v1.7.2; **1-D dialog: four equal-width top panels, a profile-time cursor on the kymographs, a taller title-less linear-fit residual, and a per-bin Gaussian-fit residual under the profile** 2026-08-23; **residual plots compact-X (no tick labels/title, shared with the parent) + `+` markers; fitted-value summary moved above the D·T plot; "P" pick buttons set x0 / baseline / fit-window fields by clicking the Data image** 2026-08-23; **info panel moved below the Data-item selector (name dropped — it's in the combo — and dX/dT added to the dims); Apply/Apply-new/Cancel moved up beside the two-row fitted-value summary above the D·T plot** 2026-08-23; **multi-trial pooling** — XYT where Y = repeated trials → one pooled D three ways (mean±SEM / aligned-average / global joint fit), op v1.7.3 2026-08-23; **crash fix** — the button-row removal double-freed the base's bottom layout (`takeAt()` returns a nested layout itself), which segfaulted the dialog on open 2026-08-23; **release position x0 from a SHORT post-onset window, peak-locally** — the whole-record centroid was dragged 18–50 px off-source by stuck-dye residue or drift, collapsing D to 1–13 % of truth — plus a **second detection pass on the baseline-subtracted profiles** so a tail baseline also cleans what the detector sees, op v1.7.4 2026-08-23; **x0 / fix_x0 apply to the C(r,t) models too** — supplied, x0 steers and limits the per-bin fits and the global fit; pinned, it replaces the median of the per-bin centres and switches the per-bin fits to a fixed-centre fit — with the dialog showing the x0 field (A · P · fix) in both 1-D models and a **P** on the source size that takes a drag across the spot or a double-click to measure it, op v1.7.5 2026-08-23; **range picking generalised to the baseline / linear-fit windows** (drag down the Data image sets both ends), the **zero-signal floor −B(x) drawn in the profile panel**, and a **photon-sparse warning** in the status line 2026-08-23; **baseline_stat = mean | median | robust** — one shared `baseline_profile()` estimator for every subtraction site, op v1.7.6 2026-08-23; **fit_loss no longer invents a decay** — K and k′ measured over the fit window, and applied only when significant (clean data: k′ 1.88 → 0.00 /s, D 0.76× → 1.02× of truth), op v1.7.7 2026-08-23; **multi-trial pooling dialog surface** — Pool Y as N trials · align · Pool now, with a detect-aligned average for the live preview and concurrent per-trial fits, plus a **trial browser** (a slider through the Y rows; every panel follows, Data tile included — it used to ignore the selection) 2026-08-23; **joint-fit baseline fix** — the joint fit and the trial average read the raw trials, so a bound-dye hump collapsed the joint D (0.0 against a true 3100 on synthetic), op v1.7.8 2026-08-23; **auto fit-window end = the T-trace 1/e² cut** (trace ∝ 1/(t−t₀ᵥ); 0.91×→1.00× dim, 2.7×→1.1× under loss; joint fit inherits the resolved window), op v1.7.9 2026-08-24; **tile hover drives the profile panel + T/X cursor lines** (row = time bin, column = X marker on the profile plot) and **centre weighting** — keep the core, fade the noisy rim (viscous media; complement of edge weight), op v1.7.10 2026-08-24; **objective auto windows** — flattest-segment baseline on a chosen side (baseline_side lead|tail; activation-transient-proof detection), AICc-breakpoint fit start, Dt_se/Dt SNR fit end, op v1.7.11 2026-08-24; **result text: two rows** — displayed-image estimates (bold) / pooled-trial estimates (blue), "|" separators, "?" help chip 2026-08-24; **_trialavg / pooled Data display raw again** — the subtracted, fit-aligned average made the Data tile jump on Pool now and track the weighting, op v1.7.12 2026-08-24; **Subtracted tile** between Data and Fit — the image actually fitted, so the strip reads Data | Subtracted | Fit | Residual 2026-08-24; **resolved auto values recorded in every output's datainfo note** — windows/onset/x0 reproducible from the saved item, op v1.7.13 2026-08-24 — **stage-2 pass closed**; **§3.6 increment 36 — op 2.0.0** 2026-09-18: collectors + the spread estimator moved to `core/math/psdiffusion`, the plugin a wrapper; SPC indexes Z from the frame counter and averages the Tbin frames like ND (SPC == ND bit for bit; v1.7.13 read a 3-plane photon table as one line at D/3 and summed the photons so K was Tbin× the ND K); `rois` — a kymograph rectangle = X and T, an XY rectangle = X and lines, other shapes = mask; `_sub/_fit/_resid` outputs; the resolved windows as `_psdiff` parameters; bins on an uncalibrated axis; help_text; NaN policy stated and tested (a per-pixel nan-mean in `baseline_profile`); the dialog rebuilt on the §8 frame with a real `load_params` (it was the increment-1 stub) — algorithm unchanged; **36b** 2026-09-19 (app 0.2.96): the pane's result view shown before any result, auto fields restored on Whole image, the stale tag on a region change; **36c — op 2.1.0** 2026-09-19: spread mode emits `_S2vsT` (the measured per-bin σ² the plot now shows under the line — it had drawn the line as its own data), the stale tag follows every parameter and is right for a reopened stored result; 2.5.3 (149b3): a missing sample left out of the trace searches (an all-missing bin was 0: the onset, the flattest baseline window, the auto end), the baseline profile (no measured baseline missing, not 0), the source profile and its windows, the peak window of the spread mode, the trial average (an uncovered cell missing, not 0) and the joint fit; **v2.5.4 — 162he-d (0.9.137; Kai, 2026-12-01: "go ahead"): the frame time is the frame axis' own step where one is known** (`FIMSDataItem::frame_step_s`: the record says whether a frame time is known, the axis what it is). It was the item's record, which a movie binned along frames before 0.9.136 kept at the unbinned frame time — its time axis, and D with it, were off by the bin factor. The dialog reads the same value. No value of any other item moves (`test_calibration_down`: the item with a stale record gives the same result, value by value); **v2.6.0 — 165 (0.9.155, A.4; the decision sheet's recommendations, the Stage 4 plan's default): a bare step is the dialog as it comes up, and the dialog comes up on the point-source model** — `mode` point_source (Q58; on the kit's point release the σ² model with its window automatic read 27 for 40, the point-source model 39.6–39.9), `Tbin` 1 and `source_size` 0 = found (Q46; 3 and 10 px), `saturation` −1 = auto, the storage type's ceiling, none for a float item or photons (Q62; 65535 for every item — an 8-bit stack never clipped, a float average lost its bright centre); the σ² model judges a clipped sample on the raw value as the point-source model does (it tested the subtracted profile; findings F§2); the schema and help say which model each parameter serves (`x0`, `saturation`, `t_end`, `source_size`, `baseline_*`, `fit_loss`, "What comes out"); `point_source_2d` keeps its old defaults (Tbin 3, source 10, saturation 65535). A step that names these values reads as before; the dialog now records its model for σ² too, and a step that names no model but `width_method`, `subtract_background` or `snr_weight` — parameters only the σ² model reads, which every σ² recording of the dialog before 2.6.0 named — is a σ² step (`psdiff::model_of`, shared by the operation and the dialog; FRAP's and FluxMap's rule for an earlier default). Tests: `TheBareStepIsTheDialogsDefaults`, `TheAutoSaturationIsTheStorageTypesCeiling`, `SpreadJudgesAClipOnTheRawValue` (fails on 2.5.4), `ASigmaStepRecordedBeforeTwoSixStaysASigmaStep`; the σ² tests name their model; v2.6.1 — 167 (0.9.157, the review of 165): auto is no level on a sum of channels or of a decay (M-1); `complete_params` — the Batch window and the DAG viewer fill a shown step's absent keys with the schema's defaults, and read it through this first, so a 2.5.4 σ² recording stays σ² and a `point_source_2d` step keeps Tbin 3, source 10, saturation 65535 (H-1); tests `TheBatchWindowKeepsAnOldRecordingsModel`, `AnAutoLevelIsNoLevelOnASumOfChannels`)*

### §3.6 increment 36 — the fine pass (op 1.7.13 → 2.0.0, 2026-09-18)

**Scope.** The Stage-2 algorithm pass stayed closed: no estimator, window rule
or weighting changed. This pass did what §3.6 does to every analyser —
correctness on the data kinds, hardening, the batch contract, tests, the §8
dialog frame, docs — and, at Kai's direction, made the region define the fit and
the op emit the kymographs the dialog had been computing for itself.

**Measured before (v1.7.13, `output/agent/harness/psd_before.cpp`, exact
fixtures).** A photon table with **three Z planes** (140 409 photons, the frame
counter `t·3 + z`) came out as **one line at D = 0.1667 — exactly D/3, R² 0.994,
no message**: the raw counter was read as time, so the interleaved planes
stretched the clock threefold and 2/3 of the photons fell past `n_frames`.
**SPC == ND bit for bit at Tbin 1** (0 of 40 curve bins differ), but at **Tbin 3
the SPC K was 3.000× the ND K** (D itself agreed to 5 digits — the tie is
scale-covariant; K, `saturation`, `background` and the seeds are not): ND
averaged its bin frames, SPC summed its photons. **NaN**: a NaN column far from
the source and a NaN sample at the source both left D and every resolved window
of a clean line unchanged in both models — the `< sat` gate excludes a NaN by
accident of IEEE comparison; the one gap was `baseline_profile`, whose mean over
a column with one NaN frame was NaN, dropping the whole column. **Uncalibrated
time**: the `_DTvsT` child was stamped 1000 ms per bin. Tiny items: 6 or 8
frames at Tbin 3 → refused on stderr only; nx = 4 → a silent NaN result.

**What changed.**
- `core/math/psdiffusion.{h,cpp}`: `KymoSource` (ND: channels and the decay
  summed, the Tbin frames nan-mean-averaged, every Z; SPC: `spc_split_frame`,
  every plane and frame, the count ÷ Tbin with the same float division ND does,
  one O(N) scatter, the 300 M-cell cap), `Region` + `resolve_region` (rois by
  the plane each was drawn on; union of ranges; non-rectangles rasterised to a
  NaN mask on the bin grid; `roi_x0..y1 / t_start / t_end` fill what rois left
  unset), `apply_region`, `spread_line` (the σ² estimator moved out of the
  plugin — the dialog had carried a second copy of every helper),
  `spread_model_residual`. `point_source.h`: `baseline_profile` is a per-pixel
  nan-mean (median and robust likewise skip non-finite samples) — the only
  engine edit.
- The plugin is a wrapper: `rois` (roi_contract OptionalRestrict / Mask),
  `help_text()` (a `###` per key, 29 keys), `x0` / `background` with an explicit
  `null` default, `_sub / _fit / _resid` on the input's X and T axes (NaN outside
  the region), the resolved-window block appended to `_psdiff` (`bl_start,
  bl_end, fit_start, fit_end, onset, x0_used, src_diam`; base indices
  unchanged), pooling over the region's rows with the average's curve and
  tiles, the time axis in bins when uncalibrated (D then per bin), refusals
  named on stderr, the note carrying the region. `point_source_2d` is untouched
  (its own pass, increment 37 — its SPC branch still reads the raw counter).
- **After**: 3-plane SPC → three lines, each == the ND stack bit for bit
  (`EXPECT_EQ` on D, K and every `_sub` sample); Tbin 3 on a Poisson field → D,
  D_se, t0, K, D_glob, the windows and every curve bin identical to ND; a NaN
  in the baseline window costs that one sample; region rectangle == explicit
  crop + window (bit-identical D, `fit_start/fit_end` = the region's bins); an
  ellipse masks; `_fit + _resid == _sub` at every finite sample in both models.
- Tests 53 → 65 (`PSD36.*`); sandbox ctest 129/129; `test_pipeline`'s help
  contract holds.

**Accuracy of the estimators on synthetic truth with noise** (Kai, 2026-09-18:
no real file located; `PSD36.EstimatorAccuracySweep`). The exact point-source
line (D 0.5, K 1000, bg 20, virtual origin −2 frames, a 6-frame pre-ejection
baseline) drawn from Poisson at three gains, 12 realisations each, D/D_true as
mean ± sd. The spread widths were given the windows a user would set (baseline
0–4, fit 6–24); the C(r,t) models resolved theirs.

| method | peak ≈ 18 counts | peak ≈ 106 | peak ≈ 1060 |
| --- | --- | --- | --- |
| spread / moment | 1.61 ± 0.74 | 2.64 ± 0.62 | 1.75 ± 0.16 |
| spread / fit | 37.5 ± 9.7 | 2.48 ± 0.61 | 1.26 ± 0.06 |
| C(r,t) tie (default) | 0.84 ± 0.24 | 1.00 ± 0.09 | 1.00 ± 0.03 |
| C(r,t) free amplitude | 0.59 ± 0.49 | 0.83 ± 0.45 | 1.01 ± 0.06 |
| C(r,t) global x–t | 0.87 ± 0.17 | 1.03 ± 0.11 | 0.99 ± 0.03 |

The tie and the global fit are unbiased from ~100 counts up and within 15 % at
18; the free Gaussian needs the bright end. **The width estimators read 1.3–2.6×
high wherever the late bins sink into the noise** — after the pedestal is
removed only positive excursions survive the > 0 gate, and their x² weight
inflates σ² (the v1.6.3 finding, now measured as a bias curve): noise-free, both
recover 0.494 / 0.500. That is the estimator, not a defect of this pass, and it
is why C(r,t) is the recommended model; spread mode with a hand-set window
stays for bright, short records. The test asserts the tie and global rows only.

**The dialog** (`psdiffusion_dialog.{h,cpp}`, 2332 → 1868 lines). On the §8
frame: `enable_analyser_frame()`, an `AnalyserPane` whose result view is the
tile strip + plot (its region list is the fit-region list, its draw tools arm
the main viewer), Calculate the real op, `on_preview_ready` / `stored_result_ids`
feeding every view from the items, `keep_open_after_apply`. The in-dialog engine
went with the preview it fed — it averaged **every Y row into one line and read
channel 0 of plane 0**, where the op fits per line over the summed channels, and
it had no SPC picture at all. `load_params` is real (33's contract; the 1.7.13
`restore_params_from_source` on retarget overwrote a paste and painted amber over
a restored form; PSDiffusion 1-D was not among 33's twelve). The base "Restrict
to selected ROI" box is hidden and unticked in the ctor (35b). Tbin's value
survives `retune_unit_fields` on the same item (the 33 flaw class: the retune
after a restore put Tbin back to one frame and rescaled every window with it).
Harness `output/agent/harness/psd_gui36.cpp` **81/81** (lifecycle, analysis
mode without a recompute, the rectangle driving X and T and the fields
following, a hand pick dropping the region, Paste, the amber missing-region
case, SPC with a Data tile and D == the ND twin, an XYT stack with the slider
and pooling over a rectangle's rows, a region drawn from the pane) and
`op_load34.cpp` **39/39** (two PSDiffusion recordings round-trip).

**36b — what the mouse found on 0.2.95 (app 0.2.96, no operation change).**
The pane sat on its empty hint page, so the tile strip and the plot were never
on screen (`AnalyserPane::show_result_view()`: a dialog whose result view IS its
preview must ask for it; the offscreen harness had measured the view's data,
never its page). After *Whole image* the auto window fields kept the released
region's bins (`sync_auto_fields` on release). A region change with a result up
left the readout silent (the "Calculate again" tag). Verified with the mouse:
import of a 64×1×40 ImageJ TIFF as an XT line, Calculate (D 501.5 ± 5.5 px²/s,
truth 500), a rectangle drawn on the main viewer's kymograph landing in the list
with the window fields locked to it, Calculate inside it, Whole image, Cancel.

**36c — the second look on 0.2.96 (op 2.0.0 → 2.1.0).** The strip laid out:
Data | Subtracted | Fit | Residual | the hovered profile pair, the D·T plot and
its residual under them, the region's dashed box on every tile, the fields
locking to the region and the readout going stale on a region change, Apply
putting the five items in the tree and reopening on them. Two things were
genuinely wrong. (1) **The spread plot showed the fitted line as its own data**
— points exactly on the line, a residual of zero, under a readout of R² 0.25 —
because the spread op emitted no per-bin widths. It now emits `_S2vsT`
(`sigma2` per bin, finite on exactly the bins the line used; NaN elsewhere) and
the plot shows those under the line; a 2.0.0 result has none and its plot says
"fitted line only". Test `PSD36.SpreadEmitsTheMeasuredWidths`: DoF + 2 bins
emitted, a Theil-Sen line through them reproduces the op's slope and intercept
to 1e-4. (2) **The stale tag was wrong in both directions**: a stored result
reopened on its own parameters was called stale (the base's
`preview_is_current()` has no preview to be current about), and a model change
with a preview up was not called stale at all (only the region and Tbin were
wired). The dialog now keeps `shown_params_` (the preview's, or the form as
restored from the recording) and every parameter widget in the group refreshes
the tag against it, adding and removing it. Harness `psd_gui36` **95/95**;
`test_psdiffusion` 66/66. Also found: the TIFF loader counts every IFD in the
file — a trailing non-image IFD (a content-credentials manifest appended by the
delivery pipeline) became a 41st frame of silent zeros while the ImageJ tag
said `images=40` — a loader hardening for an io round, not this one.

**Increment 37 (2026-09-19).** The frame-scan tensor is its own operation now —
`PSDiffusion2D`, see [its manual](FIMAS_Manual_PSDiffusion2D.md). `mode=point_source_2d`
is still accepted here and forwards to it (the defaults it had — Tbin 3 /
source_size 10, and saturation 65535 since 2.6.0 — made explicit), so old batch files run; the 2-D branch, its
`crop_box` helper and its raw-frame-counter photon loop are gone from this
plugin. `psdiff::resolve_region` gained `RegionRules` so the frame-scan analyser
reuses it (no change to the 1-D behaviour; tests unchanged).

**Purpose.** Diffusion coefficient of a point source from a line-scan: track the
Gaussian width over time and fit `σ²(t) = σ₀² + 2·D·t` → `D`.

**Inputs / outputs.** Input: XT / XYT / XZT / XYZT (and FLIM `…·TCSPC`) with
`nx > 3`, `> 5` frames; **ND or SPC**. Operates per spatial line (each Y, and
each Z when present). Output: an ND parameter array, per line
`{D, D_se, sigma0_sq, R², DoF, alpha}` + the resolved-window block (2.0.0), with
the per-bin `_S2vsT` curve (2.1.0) and the `_sub / _fit / _resid` kymographs beside it (the result is always ND, even
for SPC input).

**Algorithm.** Per time-bin (`Tbin` frames averaged) build the X **intensity**
profile (the decay sum for FLIM; the photon count for SPC), subtract a robust
baseline, and take `σ²(t)` = variance of that profile **about its own centroid**
(`width_method=moment`, default) or from a `core/math/fit` 1-D Gaussian NLLS
(`width_method=fit`). Robust **Theil-Sen** line fit of `σ²` vs real time →
`D = slope/2`, `D_se` (robust slope SE / 2), intercept `σ₀²`, R², DoF.

**mode="point_source" (v1.4.0, 2026-08-22).** For the pressure-ejection
line-scan experiment (a brief ~5–10 ms puff from a ~1 µm source, free 3-D
diffusion, line scan through the source) the classical solution
`C(r,t) = Q/(8(πDt)^{3/2})·exp(−r²/4Dt)` is fitted instead of free per-bin
widths. Along the scan line each time bin is
`I(x) = K·(Dt)^{−3/2}·exp(−(x−x₀)²/(4·Dt)) + bg` — amplitude and width coupled
through the single parameter `Dt` — which rescues line scans whose SNR breaks
the free width estimator (observed on real data: puff pedestal inflates early
widths, noise scatters late ones, D comes out negative). The shared engine
(`core/math/point_source.h`, header-only, also driving the dialog preview)
runs: free per-bin Gaussian+offset fits → robust shared `x₀`/`bg`/`K`
(medians; `K = A·(σ²/2)^{3/2}`) → per-bin **single-parameter Dt refits**
(bounded LM, SE via `want_se`) → Theil-Sen line through `Dt(t)` over
`[t_start,t_end]` → `D` (slope), robust `D_se`, `R²`, DoF and the **virtual
origin** `t0_virt = −intercept/D`; the pressure/mixing puff head is nonlinear
in `Dt(t)` and excluded via the window. `global_fit=true` additionally fits
the whole x–t kymograph in the window to `{K, D, t₀, x₀, bg}` with one LM
(most robust at low SNR; appends `D_glob, D_glob_se, t0_glob, x0_glob,
bg_glob`). Outputs become **two items** (`finish_op_multi`): the per-line map
`{D, D_se, t0_virt, R², DoF, K}` (+ the 5 `_glob` params) and a
`…_DTvsT` **TEMPORAL curve child** (`Dt`, `Dt_se` per time bin, real-time
axis) for the linear-region QC plot. `subtract_background`/`width_method` are
ignored in this mode (bg is fitted). Both ND and event-native SPC paths feed
the same engine. Theil-Sen itself moved to `math/fit/linear.h`
(`fit::theil_sen_line`) so op + engine share one implementation.

**v1.6.3 — tail-immune second moment.** `gauss_sigma2` no longer takes the
moment over the whole line: it finds the peak on a 3-median-smoothed profile,
sets the window to the 1/e² crossings ×1.5 (≈ ±3σ, so a clean Gaussian is barely
truncated) and moments only inside it. A full-line moment on real low-SNR scans
was ~14× too large (positive tail noise, x²-weighted) → D several-fold high and
disagreeing with the C(r,t) fit; the windowed moment now tracks the Gaussian-fit
width (both ≈2× the tied C(r,t) value at low SNR — the tie remains the most
accurate). The measured variance is still the 1-D marginal 2·D·T (not the 3-D
6Dt), so D = slope/2 is unchanged. The dialog's preview moment mirrors this.

**v1.6.9 — fixed release centre + tighter source-size estimate.** Two spread-mode
refinements. (1) **`fix_x0`** holds the release centre fixed for the per-bin width
estimate (`gauss_sigma2` / `gauss_sigma2_fit` take a fixed centre; the Gaussian NLLS
uses a new `fit_gaussian1d_fixed_center` that fits σ only). For a source that does
not move this removes a free parameter, so a noisy per-bin centroid can no longer
inflate the width — steadying D. The centre is supplied (`x0`, px) or estimated per
line from the mean-over-time X profile (`profile_center`, peak-seeded windowed
centroid). (2) The **auto source-size estimate** in `detect_ejection` was replaced:
the old FULL-profile second moment was inflated many-fold by positive tail noise
(the same failure the σ² width had; it over-read a ~1 µm source as ~9 µm). It now
builds the onset profile, 3-median smooths it, and measures a PEAK-LOCAL width —
`src_sigma` from a 1/e²-windowed moment (core σ, used to floor/seed), and the
reported `eff_src_diam` as the full width at `kSrcFrac`·peak (0.67 — tighter than
FWHM, which over-reads a peaked profile). The dialog shows the resolved `x0` and
source size in the auto fields.

**Why σ² (not σ) — deliberate MATLAB delta.** MATLAB `op_PSDiffusion` fit the
*width* `σ` linearly against time and reported the slope as `D`. For Fickian
spreading the profile **variance** grows linearly (`σ² = σ₀² + 2D·t`, slope
`2D`) while `σ ∝ √t` is *not* linear — so the C++ fits `σ²` and reports
`D = slope/2`. This is the physically-correct relationship and is kept on
purpose; the MATLAB form is not reproduced.

**Other improvements over the prior C++ (v1.2.0 → v1.3.0):**
- **`source_size` is now live** (was dead): the source diameter (px) floors the
  width — `σ²` readings below `(source_size/2)²` are rejected as narrower-than-
  source noise — and seeds the Gaussian fit. (MATLAB used `sourcesize` exactly
  this way as the `waist` floor.)
- **Background subtraction** (`subtract_background`, default on): a robust
  10th-percentile baseline is removed per profile. A flat pedestal otherwise
  inflates the second moment (a uniform background's variance pulls `σ²` toward
  `nx²/12`) and fattens the fit, biasing `D`; MATLAB subtracted a pre-puff
  background for the same reason.
- **Event-native SPC path.** SPC input is **not** densified to a decay grid (the
  CLAUDE.md hard rule). The criterion is the spatial *intensity* profile, so only
  the **TCSPC axis is collapsed** (one O(N_photons) pass histograms photon counts
  into a per-line, per-time-bin X grid); the full `x·y·t·frame·decay` grid is
  never built. A size guard rejects pathologically large intensity grids.
- **Z stacks.** XZT/XYZT now produce one result **per (Y, Z) line** — the prior
  code analysed only `z = 0`. The slow/Z axes carry their input calibration onto
  the output.
- **Per-frame centroid** (kept): the second moment is taken about each frame's
  own centroid, so source drift no longer inflates the width.
- **Real, bin-centred time axis.** `σ²` is regressed against real time (inter-
  frame interval × `Tbin`), evaluated at each bin's **centre**; `units=physical`
  additionally scales the variance by the X step² so `D` is in µm²/(time unit).
- **`D_se`** restores MATLAB's `se` output: a robust slope standard error
  (`1.4826·MAD(residuals)/√Sxx`) halved → the uncertainty on `D`.

**Anomalous exponent (α) + confinement.** `alpha` is the MSD power-law exponent
from `MSD(t) = σ²(t) − σ₀² ~ t^α`, a Theil-Sen slope of `log(MSD)` vs `log(t)`.
`α ≈ 1` normal, `α < 1` sub-diffusion (crowding/**confinement**), `α > 1`
super-diffusion (directed/flow). It is the confinement *discriminator*; to fit
`D` over only the free-diffusion regime (before a source confines or returns to
baseline), restrict the fit with **`t_start` / `t_end`** (time-bin indices,
MATLAB's manual `linear_range`). It remains an *approximate* indicator (σ₀² is
the linear intercept); a full 3-parameter `σ₀² + 2D·t^α` fit awaits the
`core/math/fit` backend.

**Parameters.** `source_size` (diameter px), `Tbin` (frames), `saturation`,
`width_method` (`moment`|`fit`), `subtract_background`, `snr_weight` (spread mode:
weight the σ²(t) line by each bin's integrated intensity via weighted OLS instead
of unweighted Theil-Sen — down-weights the dim, noisy tail; op 1.6.6),
`fix_x0` + `x0` (spread mode: hold the release centre fixed for the per-bin width
estimate — one fewer free parameter; `x0` in px, omit for an auto estimate from the
line's mean-over-time profile; op 1.6.9), `edge_weight` (weight the Gaussian fits
toward the ±1–3σ shoulders — saturated/contaminated core; fit-width + point-source
paths only, moment ignores it; op 1.7.2), `units`
(`pixel`|`physical`), `t_start`, `t_end` (time-bin indices),
`roi_x0`/`roi_x1`/`roi_y0`/`roi_y1` (fit-crop bounding box in px; default `-1` =
whole item — crops the spatial fit area without cropping the data; op 1.7.1).
Fully `(name,
params_json)`-drivable; `describe_params` summarises Tbin/src/sat/width/units/range
and appends `roi=[x0,x1]x[y0,y1]` when a crop box is set (`+region(N)` for regions).
Param units are native (px, frame count, bin index) so batch runs are stable; the
**dialog** displays these fields in the image's own units — source size in µm (the
spatial-fast step) and `Tbin` / baseline / linear-fit windows in seconds
(`frame_time_s`) — and converts to native at the engine and param boundaries
(v1.6.4). Uncalibrated items fall back to px / frames / bin indices.

**Edge cases.** Fewer than 3 valid width points in the fitted range → all-NaN for
that line. Fewer than 3 points with `t>0` and `MSD>0` → `alpha` NaN. Saturated
pixels (`≥ saturation`) are excluded from both width estimators. Pixel binning
adds a near-constant (~1/12) to every `σ²` (Sheppard) — it shifts the intercept
but not the slope, so `D` is unaffected.

**Future (noted).** Auto linear-region detection (currently manual via
`t_start/t_end` + the α discriminator); the full 3-parameter anomalous fit and a
selectable fit engine when `core/math/fit` matures; multi-channel selection for
SPC (currently all channels summed). Deferred — ties into the shared fitting
backend and `GaussFit`.

**GUI.** `PSDiffusionDialog` (rebuilt to the live-preview standard 2026-07-09)
exposes the full schema; v1.4.0 adds the **Model** combo (σ² spreading ·
point-source C(r,t) — the 2-D frame-scan tensor mode moved to its own analyser
2026-08-23, see below), the global-fit checkbox, and a D·T-vs-T
preview that runs the SAME shared engine as Apply (D ± SE, t₀, R², global D in the
status line). Each resolvable field (source size, baseline, linear-fit start/end,
background) has an **auto** toggle showing the engine-resolved value (v1.6.1). The
top row carries three equal-width, titled kymograph tiles — the raw **Data**, the
**Fit**, and the **Residual** (the raw XT is not repeated below; tiles added
v1.6.2, raw tile titled to match sizes v1.6.5). The three periods are shaded on
the D·T-vs-T plot AND as translucent vertical bands directly on the kymograph
tiles — baseline (grey), pressure puff (orange), linear-fit window (green) — so
the user can read which columns are which straight off the image (v1.6.5); the
fitted D·T line is drawn as a solid straight line over the fit window. The
source-size and time windows are shown in image units (µm / seconds) and converted
to native px / bin indices at the param boundary (v1.6.4). The tiles fill their
cell (stretched, non-square pixels) and the whole top row shares the dialog's
vertical stretch, so enlarging the window grows the images as well as the plot
(v1.6.6). The σ²-spreading preview honours the **Width method** combo — second
moment or the same 1-D Gaussian NLLS the op uses (v1.6.6; the combo was
previously ignored in the preview). Width method is disabled in both point-source
C(r,t) modes — those fit the width through the model/amplitude, not a separate
width estimator. The σ²-spreading mode now also shows the **Fit** and **Residual**
tiles (each time bin reconstructed as a Gaussian at the data centroid with the
width from the fitted σ²(t) line + least-squares amplitude, so the residual shows
where the linear-spreading law misses; v1.6.7), and a **SNR weight** checkbox
drives the op's `snr_weight` (v1.6.7). The per-field **auto** toggles are compact
square "A" buttons matching the dialog's other square tool buttons (v1.6.7). The
plot's auto-Y range is computed from the fitted-window data only (DecayPanel's
`set_auto_y_x_window`), so the pressure-puff head and the noisy low-SNR tail
outside the fit window no longer squash the fitted points against the axis
(v1.6.8) — the full curve is still drawn, only the vertical auto-scale ignores
out-of-window samples. In σ² spreading mode a **Release x0** field (auto-estimated
from the mean X profile, or set manually) with a **fix** checkbox sits beside the
source size — ticking it holds the centre fixed for the width fit (v1.6.9). The
dialog now uses the shared fine-passed-analyser targeting scheme (v1.7.0): the item
combo routes switches through `retarget()`, opening on a raw image is COMPUTE mode
("Apply — save to tree") and opening on a PSDiffusion result (the `…_psdiff` map or
the `…_DTvsT` curve) is ANALYSIS mode — it re-points the preview to the parent
kymograph, restores the parameters that produced the child (`restore_params_from_source`,
the inverse of `build_params`), and Apply updates both outputs in place with an
"Apply — new" alternative. Alt+double-clicking (a plain double-click until the gestures were split) any analyser's own result in the data
tree re-opens that analyser this way (`DataTreePanel::item_reanalyse_requested` →
`MainWindow::on_item_reanalyse`, any registered operation; analysers get the result, operators the item it consumed).

**ROI fit-crop (v1.7.1).** A region selected in the dialog's ROI list now
**restricts the spatial fit area without physically cropping the data** — it
speeds inspection and excludes off-source noise while the tree item, its
calibration and its global pixel coordinates are all left intact. `build_params`
takes the selected ROI's bounding box and emits `roi_x0/roi_x1` (X extent) and
`roi_y0/roi_y1` (line extent); the op crops each profile/frame to that box
before fitting (`crop_box`), keeping global coordinates. Because `D` and the 2-D
covariance tensor are **crop-invariant** (a translation of the analysis window
shifts the centroid, not the variance growth), the fitted result is unchanged
except for the excluded noise — so a box drawn tight around the source both
sharpens the fit and skips the dead columns/lines. In 1-D the X box crops the
profile and the Y box selects which scan lines are fitted (lines outside the box
read NaN); in 2-D the XY box crops both frame axes. Omitting the ROI (or drawing
none) fits the whole item as before (defaults `-1`). A box drawn *too* tight —
one that clips a source still spreading at late frames — correctly biases `D`
low, so the guidance is to enclose ±3σ at the last fitted frame.

**1-D dialog: rotated tiles, hovered-profile panel, residual trace (2026-08-23).**
Three interaction refinements to `PSDiffusionDialog`. (1) The three kymograph
tiles (Data / Fit / Residual) were **rotated to X→ horizontal, T↓ vertical** and
**narrowed** to thin strips (`PsKymoPanel` now takes an already-`[T][X]`-row-major
image, so `set_fit_resid_tiles` drops its transpose and `refresh_kymo_thumb`
builds the thumbnail T-down; the period bands draw as horizontal strips). (2) A
**4th top panel** shows the **fitted X-profile at one time bin** — the data as
circles and the fitted model as a line — driven by **hovering the D·T/σ²-vs-T
plot** (`DecayPanel::hovered` → `show_profile_at`). The profile shown is the
Tbin-averaged one that was actually fitted: for point-source mode the engine's
`build_model_residual` `pre`/`model` rows are cached; for σ² mode the
baseline-subtracted profile and the reconstructed Gaussian are cached. The hover
index is mapped back to the raw bin through the bin time (the σ² path skips empty
bins, so the plot index is not the bin index), and a marker on the plot + the
residual trace shows which column is displayed. (3) A small **linear-fit residual
trace** (`resid_panel_`) sits directly under the D·T/σ² plot: data − fitted line
per T over a zero reference, shaded to the fit window, so the linear
(free-diffusion) regime reads as a flat band and confinement/anomalous curvature
stands out. Both aux panels clear with the preview and are populated in both the
point-source and σ² branches.

**1-D dialog refinements (2026-08-23, follow-up).** (1) The three kymograph tiles
and the profile panel are laid out as **four equal-width columns** (Data · Fit ·
Residual · Profile) — they share the X axis, so equal widths let them read
column-for-column (`ps_fit_strip_` carries two of the four, hence twice the
stretch). (2) A **profile-time cursor** (`PsKymoPanel::set_time_cursor`) draws a
dashed horizontal line on all three kymographs at the bin shown in the profile
panel, at `(fb+0.5)/nfb` so it accounts for the temporal binning — the horizontal
twin of the D·T plot's vertical marker. (3) The **linear-fit residual** is taller
(center column split preview:residual = 3:1) and drops its axis titles (shared
with the D·T plot above). (4) A **per-bin Gaussian-fit residual**
(`profile_resid_panel_`) sits under the profile panel — data − fitted curve vs X
over a zero reference — so a bin whose profile the model misses is visible.

**1-D dialog refinements (2026-08-23, third pass).** (1) Both residual plots use
`DecayPanel::set_compact_x` — x tick labels and the x-axis title are dropped (they
duplicate the parent plot's axis directly above) and the bottom margin shrinks,
freeing vertical space. (2) Residual scatter uses a **`+` marker**
(`DecayPanel::set_scatter_marker(Marker::Plus)`) to read apart from the data's
open circles. (3) The **fitted-value summary** (D ± SE · t₀ · R² · onset · global
D) moved from the dialog foot to **above the D·T plot and the ROI list**, next to
the parameters. (4) **Pick buttons** ("P", the same 22×22 square as the auto "A"
toggles) sit beside x0, the baseline start/end and the linear-fit start/end
fields: arming one and clicking the **Data** kymograph fills that field from the
click — X→ maps to the spatial field (x0, in µm/px, and ticks *fix* so it bites),
T↓ maps to the time field (seconds, or bin index when uncalibrated). `PsKymoPanel`
gained an `on_click` callback; the dialog routes it through `handle_data_pick`,
picks are one-shot and mutually exclusive, and the tile shows a crosshair while
armed.

**Multi-trial pooling (2026-08-23, op v1.7.3).** When repeated line-scan trials of
the SAME point-source protocol are appended along Y (XYT, Y = trial), one pooled D
from the set is more accurate than averaging the per-trial Ds: low-SNR trials still
contribute, trials are weighted by information not equally, and the bias of
averaging nonlinear-fit outputs is avoided. `pool_trials` (point-source mode, ND,
single Z) computes D three ways — each with an error where one applies:
`fit_trials` in `core/math/point_source.h`. **(1) Mean of per-trial fits ± SEM** —
fit each Y line, report mean D ± sd/√N (+ median) over the trials that fit.
**(2) Aligned-average fit** — register each trial's onset (T bin) and source
centroid (X px) to the medians, average into one high-SNR kymograph, fit once
(`D_avg` ± its fit SE). **(3) Global joint fit** — one LM over all trials' pixels
sharing {D, t₀, x₀} with per-trial amplitude Kᵢ and flat background bgᵢ (seeded
from the aligned-average + per-trial fits; thinned to ~80 k samples along time
first — every kept frame's profile whole, the trials' phases spread over the stride so
they cover the window together, x thinned only when a trial would keep fewer than 8
frames (`joint_thinning`, 2.5.2; until then x alone, which from trials × frames ≈ 20 000
left four columns a frame and from 80 000 the line's edge alone: 24.6 ± 2e8 for a true
0.5 — question 61)) →
`D_joint` ± SE, the statistically optimal pooled estimate. `align_trials`
(default on) drives the registration — essential for the average, since onset /
centroid jitter otherwise broadens it and biases D high; turn it off if the trials
are pre-aligned (e.g. with the Align operator). Outputs (`finish_op_multi`):
`…_Dpool` (the nine scalars: D_mean, D_mean_sem, D_median, D_avg, D_avg_se,
D_joint, D_joint_se, n_trials, n_used), `…_trialavg` (the aligned trial-average
XT kymograph, for inspection / re-fit) and `…_Dpertrial` (D vs trial index, a
consistency / outlier check). Tests: `TrialPoolRecoversD` (all three recover D on
8 clean trials), `TrialPoolAlignmentHandlesJitter` (aligned average recovers D
where the un-aligned one biases high), `TrialPoolViaOp` (end-to-end through the
op). The dialog surface (a "Pool Y as trials" toggle + readout) is a follow-up.

**1-D dialog refinements (2026-08-23, fourth pass).** (1) The item **info panel**
(dims) moved from the top of the dialog to **below the Data-item selector**; the
item **name is dropped** (it already labels the combo) and **dX / dT** are shown
beside the X and T dims (`build_dims_text` from the spatial-fast step + frame
time). (2) The **Apply — update/save · Apply — new · Cancel** buttons moved from
the dialog foot to a row **above the D·T plot**, beside the fitted-value summary
(now two rows tall to match the button height); the base's bottom button row is
removed and its buttons reparented up. Both are `PSDiffusionDialog`-local layout
changes — the base `OpDialogBase` button/​header machinery is unchanged.

**The Data tile ignored the trial selection (2026-08-23).** Everything else
followed the trial browser, because everything else is derived from the `flat`
kymograph the preview builds. The Data tile is not: `refresh_kymo_thumb()` reads
the item directly, averaged **every** Y row, and was only called when the data item
changed. It now honours `trial_index()` and is refreshed from the trial selector,
the model combo and the pooling checkbox; with pooling on it shows the aligned
trial average that is actually being fitted, rather than the raw mean over Y.

Two traps came out of fixing it, both now guarded:

- `trial_index()` originally tested `isVisible()`, which is false for a child
  widget while the dialog is still being constructed — the selection would have
  been silently dropped during start-up. It asks the slider's own state instead.
- `on_target_changed()` drew the tile *before* re-ranging the selector, so
  switching from a four-trial item to a single-line one would have asked for a Y
  row that no longer exists: an empty tile that nothing would then repaint. The
  re-range now happens first.

The selector itself is a **slider** with a live label (Kai's preference over the
spin box). Tracking is off, so dragging recomputes once on release rather than
refitting at every step — which matters when one preview is seconds of work.

**Resolved auto values recorded with the result (2026-08-24, op v1.7.13 — the
closing piece of the objectivity work).** Every output item's datainfo note now
carries what the automatic rules actually chose: the baseline window (with its
side and statistic), the fit window, the detected onset and x₀. `params_json`
records the *input* (with −1 auto sentinels); the note records the *output* — so
a saved result states the windows behind its D without reopening the dialog, and
a batch run or a colleague's rerun can be checked against it line by line. The
note appends, never clobbering an existing user note; visible in the metainfo
panel. Assertion added to `AutoBaselineTailSide`.

**Status: stage-2 pass CLOSED at op v1.7.13** (2026-08-24, pending Kai's MSVC
build and a real-data pass). Explicitly queued beyond the close: a
bound-accumulation term c∞·(1−e^{−t/τ})·H(x) in the global x–t fit (the
principled bound-dye handling — per-bin shape separation was measured and
rejected); a one-click lead/tail bracket run; the model doc §6/§8 leftovers
(line-offset ρ in the global fit, ζ-offset D_z from the amplitude course,
k calibration → absolute Q). σ²-mode pooling is a deliberate non-goal.

**A Subtracted tile between Data and Fit (2026-08-24).** Follow-on from the
Data-tile investigation: the fit, residual and profile panel were already
computed against the baseline-subtracted data (`build_model_residual`'s `pre`),
but that image itself was never shown — so "Residual = what minus Fit?" had no
visible answer. A fourth `PsKymoPanel` now shows `pre`, first in the fit strip,
sharing the Fit tile's grey scale; the top row reads Data | Subtracted | Fit |
Residual | Profile (five equal columns), and the new tile carries the same
bands, hover, and T/X cursors as the others. Dialog-only; no engine change.

**The "Data" tile jumped on Pool now (2026-08-24, op v1.7.12).** Kai noticed the
mean Data image changing between no / edge / centre weighting — a setting that
cannot change data. The mechanism, confirmed by "the change appears after
selecting Pool now": before pooling the tile shows the **detect-aligned RAW**
average (weight-independent); Pool now switched it to the pool's `avg_kymo`,
which since v1.7.8 was built from the **baseline-subtracted** per-trial copies
and aligned on the **fitted** per-trial x₀ — and the fitted x₀ depends (weakly)
on the profile weighting. Two images with different backgrounds and slightly
different alignment, wearing the same "Data" label.

Fix: `fit_trials` builds `avg_kymo` (the `_trialavg` output and the displayed
average) from the **raw** trials again. The joint fit keeps the subtracted copies
— that was the actual v1.7.8 bug — and `D_avg` is unaffected because `fit_line`
runs its own baseline pipeline on the average exactly as on any single view
(mean(rawᵢ) − B̂(avg) ≈ mean(rawᵢ − B̂ᵢ) with aligned windows; the v1.7.8 A/B
measured the same D_avg either way). What remains weight-dependent is only the
integer alignment shift when a per-trial fitted x₀ rounds differently — rare
since the v1.7.4 detector, and legitimate when it happens.

**Result text restructured (2026-08-24).** The summary was one wrapping line
mixing displayed-image and pooled estimates. Now rich text, two rows on a fixed
rule: row 1 = every estimate of the data currently displayed (bold values; the
global x–t fit moved here, since it fits the displayed image), row 2 = the pooled
trio in blue (`#8fc7ff`) so cross-trial numbers can never be misread as
properties of the image on screen; warnings amber; "|" separators; the QLabel's
blanket bold removed so weight carries meaning. A "?" chip to the right holds the
estimator explanations as a tooltip.

**Objective auto windows (2026-08-24, op v1.7.11).** Kai's aim: take the
subjectivity out of the linear fit. Three deterministic rules, each measured:

*Baseline = the flattest T-trace segment on a chosen side.* `flattest_window()`
slides a window (L = span/3, clamped 6–32 bins) over the eligible span and scores
|Theil-Sen slope|·L + MAD of the detrended residuals, accepting only windows whose
total drift stays within 3× the record's own step noise; failing that, the old
whole-span rule applies. Detector activation needs no special case — a decaying
transient is not flat. `detect_ejection` was also hardened for the transient that
is *brighter than the source*: the global trace peak then sits in the first bins
and the detector used to declare "no pre-ejection period" and give up; it now
skips the monotone-decreasing prefix and re-searches. Note the re-found peak may
sit right after the prefix (a C(r,t) trace peaks at onset), which is legitimate.

*Baseline side is the user's choice, because it is physics.* `baseline_side`
lead|tail. Measured with controlled binding kinetics (bound hump σ 20 px,
accumulation 1−e^{−t/τ}), true D 2500:

| scenario | lead | tail |
| --- | --- | --- |
| no binding | 1.00× | 1.01× |
| fast binding (τ = 30 ms) | 0.30× | **1.00×** |
| slow binding (τ = 300 ms) | 0.35× | **2.35×** |
| fast + bleach 1 /s | 0.40× | 0.63× |

Neither side is safe unconditionally; the truth is bracketed by the pair, which
is why both are offered and the manual says to run both when unsure. A **hybrid**
(lead-subtract + per-bin regression of the bound shape H = tail − lead) was
prototyped and **rejected honestly**: by the window end the source is σ ≈ 41 px
against a 20 px hump — the shapes overlap too much for per-bin separation, and
the alternating fit simply reproduced the lead numbers. The principled fix is a
bound-accumulation term c∞·(1−e^{−t/τ})·H(x) in the **global x–t fit** (two extra
parameters, separated by time structure rather than shape) — queued for stage 2.

*Fit start = AICc breakpoint; fit end = the estimator's own SNR.* The start scans
a two-segment model (own Theil-Sen head + Theil-Sen tail, k = 4) against the
single line (k = 2) and moves only when `prefer_richer(AIC)` says the data pays
for it — the derivative/inflection alternative was rejected because its smoothing
bandwidth and threshold are exactly the hand-tuned knobs being removed. Verified:
a settling head (extra width ½W²e^{−t/τ}) is excluded to within a few bins and D
recovers (`FitStartAicSkipsSettlingHead`); a clean record is NOT truncated (AIC
refuses; same test). The end additionally cuts where a 5-bin running median of
Dt_se/Dt exceeds 0.5 — the tie fit's own SE declaring the information dead —
under the v1.7.9 1/e² trace cut, floored at 8 bins. K and the loss line (Stage B)
keep the wider window; only the fitted line moves.

**Tile hover drives the whole dialog (2026-08-24).** The profile panel used to be
driven only by hovering the D·T plot. `PsKymoPanel` now tracks the mouse
(`setMouseTracking`, `on_hover`) and carries a vertical `set_x_cursor` to match
the horizontal time cursor; `show_profile_at` was split into the hover-index
mapping and a direct `show_profile_at_bin(fb)` renderer that both paths share.
Hovering a tile sets the bin from the row (profile panel + T lines + D·T marker)
and the X from the column (vertical dashed cursor on all tiles + `set_marker` on
the profile plot and its residual). A D·T-plot hover clears the X indicators,
since it carries no X. Hover reports are suppressed while a range drag is active.

**Centre weighting (2026-08-24, op v1.7.10).** Kai's counterpart to edge
weighting: `centre_weight_at(d,σ) = max(0.05, exp(−d²/(2·(2.5σ)²)))` — the same
far-field envelope as the edge weight *without* the core suppression —
`Weight::Centre` through both Gaussian fitters and both point-source stages, an
op param, and a dialog checkbox mutually exclusive with Edge weight. Measured
honestly: on this engine the benefit is **modest**, because the release-centre
gate (v1.7.4/5), the per-bin offset and the baseline profile already defend the
rim — rim speckle moved D by <1 % in the tie path, and the visible gain was in
the free-Gaussian path over a drifting sloped rim (0.94× → 0.97×). It costs
nothing, cannot bias a correct model (weights only trade variance), and is the
right tool when a viscous prep keeps the source narrow on a wide noisy line.
Test: `CentreWeightSafeOnCleanData` (D unchanged on clean data + weight-shape
pins: full at core, monotone, 0.05 floor, above the edge weight at d = 0).

**Auto fit-window end — the T-trace 1/e² cut (2026-08-24, op v1.7.9).** Suggested
by Kai from the old MATLAB code (which cut its fit range at fractions of the
whole-image trace peak); the maths says where to put the cut. Integrating C(r,t)
over the scan line gives ∫C dx = Q/(4πD(t−t₀ᵥ)) — the whole-line mean trace decays
as **1/(t−t₀ᵥ)**, so a cut at fraction f of the peak ends the window at
≈ (t_pk−t₀ᵥ)/f: 1/e keeps ~2.7× the puff time, **1/e² ~7.4×**, 10 % ~10×. Swept on
synthetic (true D = 2500 px²/s, six noise realisations):

| condition | old auto (→ end) | 1/e | 1/e² | 10 % | 5 % |
| --- | --- | --- | --- | --- | --- |
| clean, bright | 1.00× (se 8) | 1.00× (se 26) | 1.00× (se 14) | 1.01× (se 12) | 1.00× (se 8) |
| clean, dim | **0.91×** | 1.01× | 1.00× | 1.00× | 0.98× |
| loss k′=3, bright | **2.71×** | 1.09× | 1.11× | 1.13× | 1.23× |
| loss k′=3, dim | **1.40×** | 1.09× | 1.08× | 1.07× | 1.19× |

1/e is safest under loss but ~3× the SE on clean data (the window is very short);
**1/e² is the sweet spot**, and independently matches both the old MATLAB
`t_noise` cut (0.1·peak) and hand-picked windows on real data (~7–10× the puff
time). Under loss the trace decays faster than 1/t, so the window shortens
automatically — the right direction, since the tie's unmodelled-loss bias grows
with window length. Implemented in `fit_line`'s window resolution on the
baseline-subtracted, 3-median-smoothed trace (saturated samples excluded), with a
≥8-bin floor, never into a tail baseline; the multi-trial **joint fit inherits the
average fit's resolved window** instead of silently reverting to the whole record.
Test: `AutoFitWindowStopsAtTraceCut` (lossy record: the window stops before half
the record and beats the full-window fit, whose D reads >1.8× truth).

**Robust linear fit — assessed against MATLAB `robustfit` (2026-08-24).** Kai
asked whether bisquare IRLS (MATLAB's default: Tukey biweight, c = 4.685, MAD
scale) would beat the Theil-Sen used here on the noisy tail. Measured on the
Dt-vs-t points this analyser actually produces, full record with the garbage tail
included: Theil-Sen 0.99× / 0.99× / 0.91× of truth (bright / medium / dim),
bisquare 0.99× / 0.99× / 0.87×, plain OLS **0.53×** / 0.84× / 0.87×. The two
robust estimators are statistically indistinguishable here — the estimator to
fear is OLS, which this fit does not use. Kept Theil-Sen (deterministic, no
IRLS convergence concerns); the accuracy lever is the window, above.

**The joint fit was reading raw trials (2026-08-23, op v1.7.8).** Every other
estimator works on baseline-subtracted data: the per-trial fits subtract internally,
and `fit_line`'s own global fit uses the subtracted buffer. But `fit_trials` built
the trial average and gathered the joint fit's samples from the **raw** trials, so a
structured background — dye bound to tissue, humped at the source — was left in for
those two alone, with only a flat per-trial `bg_i` to absorb it. The joint fit read
that hump as extra source and collapsed:

| four trials | mean ± SEM | aligned-avg | joint |
| --- | --- | --- | --- |
| Kai's data | 241.4 ± 17.8 | 277.9 | **133.2** |
| synthetic, bound-dye hump (true 3100) | 2573 ± 242 | 2671 | **0.0** |
| the same, after the fix | 2573 ± 242 | 2671 | **2589** |

`fit_trials` now subtracts each trial's baseline profile once — using **that trial's
own** resolved window, so it works with an explicit window or with auto-detect —
and both the average and the joint fit read those copies. Measured by A/B against
the pre-fix code. Test: `TrialPoolJointFitUsesSubtractedData`.

**Browsing the individual trials (2026-08-23).** A `trial N / M` spin box sits
beside the dims line whenever the item has Y > 1 (both 1-D models). Picking a trial
simply restricts the Y rows the preview kymograph is built from, so every panel
follows it with no extra machinery, and the summary names the trial — adding its
`pooled D_i` when a current pool exists. Pooling applies to the "all Y" view only:
a picked trial is shown as itself.

**Multi-trial pooling — the dialog surface (2026-08-23).** The engine, the op
params and the tests landed with v1.7.3; this is the UI that was deliberately left
until the analysis questions were settled. Two checkboxes and a button live in the
point-source option row, shown only when the item has Y > 1: **Pool Y as N trials**,
**align**, and **Pool now**.

The split between them is a cost decision, measured rather than guessed. One
`fit_line` over a long record is **5.3 s at nfb = 1024** (256 px, the geometry of
Kai's item 11), and a four-trial pool was **24 s** — impossible to run on every
keystroke. So:

- `fit_trials` now fits the trials **concurrently** (`std::async`, bounded by
  hardware concurrency): 24 s → 16.6 s on the 2-core sandbox, and it scales with
  the cores on a real machine. The trials are independent, so this is free accuracy.
- The **live preview** fits only the aligned trial average, aligned by the new
  `average_trials_detect()` — which aligns on `detect_ejection` alone, no fitting at
  all (**0.6 ms per trial**). The preview therefore costs exactly what a single-line
  preview costs. `DetectAlignedTrialAverageRecoversD` locks that this cheap
  alignment still recovers D and beats the unaligned average.
- **Pool now** runs the full three-way `fit_trials` once, under a wait cursor, and
  the result is displayed until `pool_signature()` (the parameter string, ROI and
  item) changes — so the numbers on screen always describe what is on screen.
  When a current pooled result exists, the preview also switches to *its* average,
  which is aligned on the full per-trial fits rather than on detection alone.
- **Apply** emits `pool_trials` (+ `align_trials`) and the op produces the three
  outputs it already knew how to make.

Alignment matters most to the joint fit: on four jittered synthetic trials the
joint D read **3055 aligned against 1329 unaligned** (true 3100), while the
per-trial mean is unaffected by construction.

**"Fit loss k′" invented decay that was not there (2026-08-23, op v1.7.7).**
Measured against known truth (256 px, Tbin 8, true D = 3100 px²/s), the option was
worse than leaving it off — including on data with no loss at all:

| true k′ | before: reported k′ / D | after: reported k′ / D | global fit + loss |
| --- | --- | --- | --- |
| 0 /s | 1.88 /s → 0.76× | **0.00 /s → 1.02×** | 1.01× |
| 2 /s | 6.80 /s → 0.39× | **2.68 /s → 0.86×** | 0.98× |
| 6 /s | 8.70 /s → 0.52× | **5.70 /s → 0.89×** | 0.97× |

Two causes, both in Stage B. The shared amplitude K and the loss line were gathered
over **every** bin of the record, so the ln K regression also saw the bright
pressure puff before the fit window and the empty noise after it, and read the
difference between them as a decay. K and k′ are now measured over the **fit
window** — the regime actually being fitted — which required resolving the window
before Stage B rather than in Stage D. Second, any negative slope was applied,
however weak; K is a product of two noisy quantities (A and σ³) so its log scatters
freely, and a noise slope pulled D down for nothing. The decay is now applied only
when the slope clears **twice its own standard error**.

An amplitude gate (use only bins above 10 % of the brightest) was tried first and
is *wrong*: A falls as (Dt)^{−3/2} with or without loss, so keeping the brightest
bins keeps the earliest ones and reads a steeper decay — measured k′ = 1.47 /s
against a true 0. The code comment says so, to stop it being reinvented.

**Remaining, and surfaced in the UI rather than hidden:** with real loss the per-bin
D·T route is still ~10–15 % low, while the global x–t fit (which fits k′ jointly)
holds to within 3 %. The status line now says "no significant loss" when none is
found, and warns "loss present — tick the global x–t fit for D" when there is.
Note also that with loss present and the loss box *off*, the tie over-estimates D
(1.15× at k′ = 2, 1.71× at k′ = 6) — a model mismatch, not a defect: the tie assumes
a constant K. Test: `FitLossInventsNoDecayOnCleanData`.

**Baseline statistic — mean · median · robust (2026-08-23, op v1.7.6).** Prompted
by "perhaps median would work better than mean?". The answer depends entirely on
the count regime, so all three are offered and measured. On a 240-bin window at
1 photon = 35 counts, true background 4.90 (far field) / 17.50 (source, bound-dye
hump):

| window | mean | median | robust |
| --- | --- | --- | --- |
| sparse, clean | 4.87 / 16.81 | **0.00 / 0.00** | 4.87 / 16.81 |
| sparse, 5 % transient bins | 13.56 / 26.11 | 0.00 / 3.04 | **5.00 / 17.60** |
| bright, 5 % transient bins | 1414.7 / 1752.9 | 1400.4 / 1743.9 | **1396.2 / 1736.5** |

A per-pixel median estimates the median of a skewed count distribution; when a
pixel is empty in most bins that median is 0, so nothing is subtracted. Per-pixel
trimming fails the same way and for the same reason — on sparse counting data the
"outliers" it would trim are the photons. **robust** therefore rejects whole
**bins**, by their frame total (a transient is bright across the line, so its total
stands out even when single pixels are 0/1), then averages the survivors per pixel.
Its scale is `max(1.4826·MAD, 1 % of the median total)`: quantised or noise-free
bins can give MAD = 0, and rejecting clean bins biases the baseline low — a worse
failure than not rejecting at all.

All four subtraction sites now share one estimator, `baseline_profile()` —
`fit_line`, `fit_plane` (a frame is one long row to it), the op's spread path and
`build_model_residual` — so what is fitted and what is displayed can never diverge.
Tests: `BaselineStatEstimators` (all three on a sparse window, clean and
contaminated) and `BaselineStatRobustViaOp` (robust rescues a fit whose tail
baseline contains two structured transients; note a *flat* transient would be
absorbed by the per-bin fitted background and change nothing).

**Range picking generalised, and the zero-signal floor made visible (2026-08-23).**
Three dialog changes, all prompted by one screenshot in which a profile appeared to
dip below zero at the source:

- `PsKymoPanel`'s drag gained an axis (`set_drag_axis`: 0 off, 1 across X, 2 down
  T). Arming either **P** of the baseline or linear-fit window now drags a
  horizontal rubber band down the Data image and sets **both** ends at once
  (`handle_data_drag_time`); a short drag still falls through to the single-end
  click. Same gesture as the source size, which drags across X.
- The profile panel draws **−B(x)** — minus the subtracted baseline profile — as
  its reference trace (`prof_base_`, cached in `update_fit_panels` from
  `R.eff_bl0/eff_bl1`). On photon-sparse frames every empty pixel sits exactly on
  that line, so the "dip" is visibly the floor rather than the data.
- The status line warns when more than 60 % of the pixels inside the fit window are
  empty, naming the percentage and pointing at the temporal bin.

**Verified, not assumed.** `ModelResidualSubtractsExactlyTheBaselineProfile` checks
the plotted profile against a hand-computed baseline — every pixel of every bin,
with a tail window, a non-uniform bound background and a fixed pedestal — asserts
the residual is exactly data − model, that the baseline window integrates to zero
per pixel, and that the model equals `A·exp(−(x−x₀)²/4Dt) + bg` from the engine's
own curve. The arithmetic was correct; the appearance was the zero-count floor at
−B(x), which on a 1-frame bin sits ~5 counts below zero in the far field and ~17
below at the source, where the bound-dye baseline humps.

**The release centre is a user parameter in every 1-D model (2026-08-23,
op v1.7.5).** `x0` / `fix_x0` used to reach the σ² width fit only, so in the
C(r,t) models the detector's answer was the only one available. `Options` now
carries `x0_user` (NaN = auto) and `x0_fix`, and `fit_line` reads them wherever a
centre is needed: the per-bin fit seed and the off-source rejection (Stage A), the
shared centre (Stage B — a pinned value replaces the median of the per-bin
centres), and the global fit's bound (Stage E, a hair-wide box when pinned).
A **pinned** centre also switches Stage A to `fit_gaussian1d_fixed_center` rather
than merely seeding a free fit — necessary, because a free fit runs away to a
brighter feature and is then thrown out by the gate, leaving too few bins to fit.

`UserX0SteersPointSourceFit` builds the motivating scene: a bright flash 20 px off
the source, lasting a few frames at the ejection. Auto-detect locks onto the flash,
only 5 of 40 bins survive the gate and D comes back NaN; supplying x₀ gives 40 bins,
D = 0.5000 against a true 0.5 and R² = 1.000. `PointSourceX0ParamHonoured` covers
the same through the op params (x₀ alone, without `fix_x0`).

**Dialog (same day).** The x0 field — with its **A** and **P** buttons and the
**fix** box — is now shown in both 1-D models (it stays hidden in the 2-D tensor
mode, which has no single-axis centre). The source size gained a **P** of its own,
and because a size is a distance rather than a point, its pick is a **drag** across
the spot on the Data image (live rubber band, `PsKymoPanel::on_drag_x`) or a
**double-click**, which measures the profile width at that time bin with the same
full-width-at-`kSrcFrac`-of-peak rule the engine's auto estimate uses
(`measure_width_px_at`). A drag shorter than 3 px falls back to a click, so arming
the drag never swallows one. `build_params` now emits `x0` whenever the field is
off auto — in both models, and without requiring `fix_x0`, since x₀ steers the fit
on its own.

**Release position x0 — detected from the ejection, not the record (2026-08-23,
op v1.7.4).** `detect_ejection` estimated x₀ as the intensity-weighted centroid of
the mean profile from onset to the **last frame of the record**, positive-clipped,
across the **whole line**. That gives anything which persists or moves — dye bound
to organic matter, a drifting plume, an uneven far field — as much weight as the
release itself. It matters because x₀ is not merely reported: it **gates every
per-bin fit** (Stage A clamps each centre to ±max(8 px, 5σ_src) around it and drops
bins whose fitted centre falls outside), and it bounds x₀ in the global fit.

Measured on synthetic kymographs at a real geometry (256 px, 1024 frames @ 1 ms,
Tbin 6, source at 120 px, D = 100 µm²/s):

| scenario | old x₀ error | old D/true | new x₀ error | new D/true |
| --- | --- | --- | --- | --- |
| clean, bright | +3.6 px | 1.01 | +0.01 px | 1.04 |
| clean, dim | +6.4 px | 0.76 | +0.05 px | 0.74 |
| stuck-dye residue at x150 | +24.0 px | 0.04 | −0.04 px | — ¹ |
| stuck-dye residue at x180 | +44.3 px | 0.01 | −0.00 px | — ¹ |
| plume drift +20 px/s | +4.6 px | 1.07 | +0.02 px | 1.08 |

¹ x₀ is right, but D still needs the residue *subtracted* — see the tail-baseline
point below.

The fix: build one profile from a **short post-onset window** — onset → the trace
peak, floored at 3 bins and capped at 8, so the source cannot spread far — and take
x₀ **peak-locally**, as the centroid inside the 1/e² window that the source-size
estimate already used. σ and the source diameter now come from that same profile.

**Detection now runs twice, the second time on subtracted data (2026-08-23,
op v1.7.4).** Pass 1 must read raw profiles because the auto baseline window comes
out of it. But with a **trailing** baseline — the tissue case the tail-baseline
feature was added for — the raw profiles still carry the bound-dye residue, so the
detector could not benefit from it. `fit_line` now re-runs `detect_ejection` on the
baseline-subtracted profiles and adopts the sharper x₀/σ (keeping pass 1's baseline
window, which is already spent, and falling back to pass 1 if pass 2 finds nothing).
With residue + tail baseline, D went from **0.09× to 0.88× of truth** (R² 0.88).
Tests: `DetectX0IgnoresOffCentreResidue` (the old estimator lands 12.6 px off on the
test synthetic, well outside the 2 px tolerance) and `ResidueWithTailBaselineRecoversD`.

**Practical consequence for users:** with dye bound to tissue, set the baseline
window on the **tail** (after the free dye has cleared). x₀ is now robust either
way, but only a tail baseline removes the residue from the profiles being fitted.

**Crash fix — button-row removal (2026-08-23).** The fourth-pass change above
removed the base's now-empty bottom button row with
`QLayoutItem *taken = root_->takeAt(i); delete taken->layout(); delete taken;`.
For a **nested** layout `QLayout::takeAt()` returns the sub-layout *itself*
(`QLayout` derives from `QLayoutItem`, and `QLayoutItem::layout()` returns
`this`), so those two `delete`s freed the same object twice — a heap double free
that segfaulted the dialog the moment it was opened, with no message. The row is
now taken and deleted **once**, and only after confirming it holds no widgets, so
a live row can never be taken out:

```cpp
QLayout *sub = li ? li->layout() : nullptr;
if (!sub) continue;                       // widget / spacer — keep looking
bool has_widget = false;
for (int k = 0; k < sub->count() && !has_widget; ++k)
    if (QLayoutItem *s = sub->itemAt(k)) has_widget = (s->widget() != nullptr);
if (has_widget) break;                    // not the emptied button row
delete root_->takeAt(i);                  // takeAt() == sub here: free it ONCE
```

Verified with a standalone Qt reproduction: the old pattern segfaults (and
`taken == taken->layout()` is true), the new one exits cleanly with the row gone
and the reparented buttons intact.

**Edge (shoulder) weighting (2026-08-23, op v1.7.2).** A saturated or contaminated
source centre biases the width fit. `edge_weight` weights each profile's Gaussian
fit toward its **±1–3σ shoulders**, downweighting the bright core AND the far
field (stray fluorescence away from the source). Implemented as a new
`fit::Weight::Edge` + `fit::edge_weight_at(d, σ)` (a difference-of-Gaussians
band: `env·(1−0.85·core)`, `core` at 0.7σ, `env` at 2.5σ, floored at 0.05), passed
as `sqrt(weight)` to the residual (the fitters weight residuals as `(w·r)²`). It
threads through `point_source::Options::edge_weight` → the free/tie per-bin LM
fits (Stage A/C) and the op's `gauss_sigma2_fit` (spread, `width_method=fit`); the
second-moment estimator ignores it (weighting a moment would bias σ²). The dialog
exposes an **Edge weight** checkbox, enabled in the point-source models and in σ²
mode when the width method is the Gaussian NLLS. Tests: `PointSourceEdgeWeightClean`
and `EdgeWeightedFitWidthRecoversD` (edge weighting is safe on clean data — D and
R² still recovered).

**Trailing (tail) baseline (2026-08-23).** The baseline window no longer has to
be a pre-pulse. When dye is puffed into organised tissue, residual dye binds to
organic matter and forms a **new background that appears at late time** — so the
sensible baseline is the *tail* of the recording, not the start. Both `fit_line`
and `fit_plane` previously did `fb0 = max(fb0, bl1 + 1)` ("baseline bins never
fit"), which shoved the fit **start** past the baseline; with a tail baseline
that pushed the start beyond the last frame, leaving < 3 fittable bins and a
failed fit. The fix: baseline bins are already excluded from the fit (their
`curve.ok` stays false — Stage A/C skip them), so the engine now scans the whole
`[t_start, t_end]` window and simply drops non-ok bins, reporting `eff_fit0/1` as
the actual span used; the global-fit sample gather (Stage E) skips baseline bins
directly. The op's spread-mode `eff_ts` and the dialog's spread-preview auto
start likewise skip only a *leading* baseline (`bl_start ≤ fit start`); a tail
baseline is still subtracted per-pixel (`subtract_baseline_rows` / Stage 0) but
does not move the window. Test: `PointSourceTailBaseline` (a persistent bound
background with the puff cleared by the tail window → D recovered from the early
rise). Caveat for users: if the puff has **not** fully cleared by the tail
window, the baseline captures residual source signal and over-subtracts, biasing
D high — choose a tail window after the source has dispersed.

**Separate PS Diffusion 2-D analyser (2026-08-23).** The 2-D frame-scan mode
(`mode=point_source_2d`), which fits the in-plane covariance tensor, now has its
own dialog `PSDiffusion2DDialog` (menu **Analyser ▸ PS Diffusion 2-D**) instead
of a Model-combo entry on the 1-D line-scan dialog — the two experiments (a line
through the source vs. a frame scan of it) want different views, so splitting
them declutters both. The 2-D dialog **reuses the same `PSDiffusion` op**: it
overrides `op_name()` to return `"PSDiffusion"` while its launcher key and title
stay `PSDiffusion2D` / "PS Diffusion 2-D", and `build_params()` always emits
`mode=point_source_2d`. Its UI is purpose-built for the tensor: a **frame
scrubber** with a `Frame2DPanel` that overlays the fitted **2σ covariance
ellipse** (from that frame's Σxx/Σyy/Σxy, eigen-decomposed) and the source-centre
cross on the image, so growth and anisotropy are visible frame by frame; a
**Σ(T) plot** with the three covariance components as coloured curves
(`DecayPanel::set_curves`) and their Theil-Sen fit lines (dashed
`set_components`), baseline/fit-window shading, and the fit-window auto-Y; and a
**tensor readout** (D_max, D_min, θ, D_iso ± SE, R², anisotropy D_min/D_max, and
k′ when loss is fit). It carries the fine-passed-analyser scheme in full — item
selector, ROI fit-crop, physical-unit fields, and the retarget/analysis-mode
re-edit — so opening it on a `…_psdiff2d` map or `…_SvsT` curve re-points to the
parent scan and restores the params. Double-click routing
(`MainWindow::on_item_reanalyse`) inspects the source node's params: a
`PSDiffusion` result whose params contain `point_source_2d` re-opens in the 2-D
dialog, the 1-D line-scan results in the standard dialog. The live preview and
Apply both call the shared `fit_plane` engine, so the previewed tensor matches
the committed result. End-to-end on the delivered `sim_ps2d_*.tif` datasets
(50×50×60 @ 1 kHz, ImageJ-calibrated) the loader → op → tensor path recovers the
ground truth within ~1–3% (isotropic 50 → 49.7/48.7; aniso 80/30 → 79.7/29.9;
90/40 → 91.4/41.3; R² > 0.99).

**Tests.** `tests/core/test_psdiffusion.cpp` — point-source mode (v1.4.0):
exact-model kymograph recovers D/t0_virt/K (+ the Dt-vs-t curve child with
finite SEs); a corrupted puff head is excluded by `t_start`; `global_fit`
recovers D/t₀/x₀/bg; an SPC photon stream following the full model recovers D
event-natively; `describe_params` surfaces the mode. Spread mode: canApply (ND + SPC); a spreading
line-scan with `σ²(t)=σ₀²+2Dt` recovers `D` (slope/2), `σ₀²`, R² ≈ 1, finite
`D_se`, `alpha ≈ 1` — for both moment and backend-fit widths; a flat background
does not bias `D`; `units=physical` scales `D` by the X step²; a confinement
plateau biases the full fit while `t_end` recovers `D`; the **event-native SPC**
path recovers `D` from photon positions; and **XZT** recovers a different `D` on
each Z slice. ROI fit-crop (v1.7.1): `RoiXCropRecoversD` — an X box on a
spreading XT recovers the true `D` (box wide enough to contain ±3σ at the last
frame; a too-tight box that clips the spreading source correctly biases `D`
low); `RoiLineRestrict` — a Y box on a 2-line XYT fits only the selected line
(the excluded line reads NaN); `Plane2DRoiCropRecoversTensor` — an XY box around
the source recovers the full covariance tensor (`D_max`/`D_min`), confirming the
tensor is crop-invariant.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
