# Point-source diffusion 2-D (PS Diffusion 2-D)

*Operation `PSDiffusion2D` 4.16.2 (Stage 4 increment 179, 2026-12-10, the review of 175: **a lane holding the set and its trials runs a group or pooled step once**, on the set — a file lane, what `fimas run` makes of a session file, ran it again on each trial, on its own clock: four results for a set of three; a lane holding one trial and not its set is refused with "run it on the set") — 4.16.1 (Stage 4 increment 177, 2026-12-10, the review of 173: **`_events`' `trial` is the table's** (4.15.2 renumbered it where a site was missing from a trial of a pooled set, and a site not fitted wrote 0); **the pool's "without the flagged events" is over the same sites as its D** — a site whose check flagged nothing is its own D there (4.15.2 took the refitted sites alone: 281 for 293) — and **bits 2 and 4 are the pool's own** (the sites' OR marked a tight pool for one wide single-row site); an SE only where the sites have one; `_events`' `pic_event`, which the dialog's kymographs follow (they showed another site's event); **the concurrency window is the frames the cells take**, with the sensor's tail (at a 25 ms frame releases 60–125 ms off were missed); no advice to fit concurrent boutons together; `_psdiff2d`'s `n_pooled`, how many fits D is the mean of; and the review of 174: **the group average at `Tbin` > 1 in whole bins** — the last shared bin part-filled read D_glob 1.4 % low —, three shared bins before the release for windows left to the detector, a trial out of date refused) — 4.16.0 (Stage 4 increment 175, 2026-12-09, Kai's ruling of that day: **with `group_average` or `pool_trials` on, the step takes a trial set itself** — a batch lane that holds the set runs it once, on the set, the results under the set (it ran once per trial, every one the same pooled result); `apply_through_set` refuses such a step; the group run on the set takes the clock of its first trial in play) — 4.15.3 (Stage 4 increment 174, 2026-12-09, the review of 170: **the group average is made of the frames the fit reads** — each trial through its collector, so channels and a decay are summed, a cell a scan missed is left out and a lazy view is read through its transform (4.15.0 averaged the raw stored values: a view looped for ever, missed cells went in as zeros); **an element clipped in any trial is left out of the average** (the mean of the others alone is biased low); **the clock is the trial it is run on** (the earliest trial's before), so a window picked in the dialog stays right; the outputs hang under the set and every trial that went in, and go stale with them; the dialog does not map the group run through the set; and from the review of 171, texts only: *Fit loss k′* in the dialog's paragraph — the point-source model reads a loss not told of as diffusion; the end share's control "% of rise"; the start's and the baseline's tooltips say when the start's rule is off) — 4.15.2 (Stage 4 increment 173, 2026-12-09, Kai's rulings of that day on the review of 169: **a step that names no `site_radius_um` is the one fit** (the dialog writes 1 µm); **with a radius always the same eight outputs** — `_psdiff2d` the pool, `_events` with each row's site, the largest site's pictures, `_sites`; **a site whose fit takes in another site's release is flagged** (quality bit 32) **and left out of the pool**) — 4.15.1 (Stage 4 increment 171, 2026-12-09, the documentation pass's list for the code (F§2): the note, the warning and the readout say "of its rise" where they said "of its top" — the share is of the rise, as the code reads it; `fit_loss` for both models, `profile_D` three more fits, a train within 1 µm when `box_um` is 0, the event noise from the quiet baseline frames, `description()` for both models and the event mode, six tooltips, the trial rule's χ² hint; no number changed) — 4.15.0 (Stage 4 increment 170, 2026-12-09, Kai's ruling of that day: **the group's D** — `group_average`, the trials of the movie's set each aligned at its own release onset, averaged and the average fitted (D_avg ± its SE), kept as `<set>_avg`; run on one member) — 4.14.0 (Stage 4 increment 169, 2026-12-09, Kai's ruling of that day: **the event mode site by site** — rows within `site_radius_um` of a site's centre are one site, each fitted on its own, `_sites` a row per site and the note the pool; one site the outputs of before) — 4.13.0 (Stage 4 increment 167, A.4, 2026-12-09, the decision sheet of 2026-10-12: **the saturation level "auto"** — the item's storage type's ceiling, none for a float item or photons, 65535 for every item before (Q62); **the whole window's D leads** the note and the readout, the D·t line beside it as the check — no number changed (Q68); in the dialog **Hold ticks Robust fit** (Q64) and **the axial FWHM** shows beside the section's σz (Q65); the event mode's refusals through the shared reason, and a table whose one fit could not be held in memory refused with its counts and size) — 4.12.1 (162he-d (0.9.137; Kai, 2026-12-01: "go ahead"): the frame time is the frame axis' own step where one is known — it was the item's record, which a movie binned along frames before 0.9.136 kept at the unbinned frame time; no value of any other item moves) — 4.12.0 (Stage 4 increment 149b5, 2026-11-07, Kai's ruling of 2026-11-07: **the frames whose fit saw less than `support_min` of the spot are flagged as cut** — its support taken by Align's band, a mask, the cells a spiral did not visit or the field's edge — `n_missing`, `missing_share` and `support_seen` per bin in `_SvsT`, `n_cut` and the headline's line without those frames (`D_iso_uncut`; the σ² model's `D_spread_uncut` in point-source mode) and the `support_min` used in `_psdiff2d`, the note, orange strips on the dialog's plot; the headline keeps every frame — see *A missing sample* under *The frame scan*; 4.11.3 = Stage 4 increment 149b3, 2026-11-04: a missing sample left out — the shared engine's baseline profile (no measured baseline missing, not 0) and trace searches, the release's level before the onset (NaN when nothing was measured; it read 0), the rise across a missing bin counted from the last measured bin, the most active spot's 3-frame means of measured frames in a row; 4.11.2 = Stage 4 increment 147a, 2026-10-29: the event mode does not fit the rows a review (EventReview) rejected; 4.11.1 = Stage 4 increment 139, 2026-10-25: the event mode's noise estimate takes an analog detector's photon pulses as noise where the variance samples' tail says so — the shared noise model, `core/include/fimas/math/entropy.h`; 4.11.0 = increment 108b, 2026-10-20: **the start of the puff** — the automatic baseline and fit window from the total intensity trace (the end where it has fallen to `end_fraction` of its rise), the Fit and Residual tiles over the fit window only, and *Amplitude tie* (`amplitude_tie`) as in PSDiffusion — a release over a time — lasting or the total's own rise (`release`, `release_ms`, `fit_release`) — and every spatial fit over the region drawn — see *The automatic window from the total intensity trace, the frames the model is drawn on, the amplitude tie, and a release of finite duration*; 4.9.0 = increment 84, 2026-10-11: **a release off the focal plane** — a volume's release above or below the imaged plane, its depth said (`release_depth`) or found by the whole-window fit (`fit_depth`), and the warning when the peaks fall slower than a release in the plane allows — see *A release off the focal plane*; 4.8.0 = increment 82, 2026-10-10: **the sphere across the range of the experiment** — from a vesicle smaller than the PSF to a cell of 50 µm seen in part: the focal plane above or below the sphere's centre (`focus_z`), the PSF σ fitted with the radius given (`fit_psf`), the sphere's centre found on any sphere or given outside the frame, D said to be on the sphere's surface — see *The sphere across the range of the experiment*; 4.7.0 = increment 81, 2026-10-10: the movie mode — **the point-source model C(r, t)**, the default from here on, in three geometries: a volume seen in an optical section, a flat membrane, a small sphere with the release anywhere on it; and in the dialog **the baseline and the fit window picked on the plot** — see *The point-source model C(r, t)* and *Picking the baseline and the fit window by hand* below; 4.6.0 = increment 80, 2026-10-09: **a release centre you give**, **the robust frame fit**, **cells a scan missed are not zeros**, the saturation note, and the dialog laid out anew — see *The release centre*, *Robust fit*, *Cells a scan missed* and *The dialog*; 4.5.0 = §3.6 increment 62, 2026-10-01: **`chi2_expect`** — the χ² a perfect model gives on the data, the quality bit 8 read
against it, see *Quality* and *χ² of a correct train fit*; 4.4.0 = increment 60, 2026-10-01: **stimulated trains** — one fit per train, one Q per pulse —
and **the kymographs per event**, see *Stimulated trains and the kymographs*; 4.3.0 = increment 59c, 2026-09-30: **the quality columns**, empty events held, the fit over
threads, the baseline in dense trains (`f0_tail`, the widened window) and on a moving specimen (`f0_motion`) — see *Quality,
speed, dense trains and a moving specimen*; 4.2.0 = increment 59b: **the baseline F0** — quiet frames, one pooled bleach rate,
fitted with the rest; see *The baseline F0*; 4.1.0 = increment 59, 2026-09-29: **the review's confirmed rows** and **the per-event check** — see *Which
events, and the per-event check*; 4.0.0 = increment 58: **raster movies** and **each trial on its own** — see *Raster movies* and
*Trials* in the event-mode half; 3.1.0 = increment 58a: the sensor ODE's step — see **The model**; 3.0.0 = increment 41, 2026-09-24:
**event mode** — the diffusivity of the transmitter from an event table, see the second half of this page; 41d added its dialog; 2.0.0 = increment 37b, release auto-detection; 1.0.0 = increment 37). Until 0.2.97 this was
`mode="point_source_2d"` of `PSDiffusion`; that mode is still accepted and forwards here.*

**What it does.** Measures diffusion from a *frame scan* of a spreading point
source — a movie of the source, rather than a single line through it. A frame
sees the whole in-plane spot, so it recovers the full **diffusion tensor**: the
fast and slow principal coefficients (D_max, D_min), the angle of the fast axis,
and the isotropic average D_iso. This is the tool for anisotropic diffusion,
where the spread is faster in one direction than another (read it with the σ²
model, `mode: spread`, or *tensor shape*: the default point-source model's
circle gives D_max = D_min); for a plain line scan
use the 1-D **PS Diffusion** analyser instead.

**When to use it.** An XYT (or XZT) recording of a released / injected indicator
diffusing out from a point, especially when you suspect the medium is
directional (aligned tissue, a membrane, flow). Image stacks and photon (SPC)
recordings both work and give the same numbers for the same counts; an XYZT
stack gives one tensor per Z plane.

## At a glance

**What it is for.** PSDiffusion2D measures diffusion from a movie of a
spreading point source and gives the in-plane diffusion tensor: `D_max`,
`D_min`, the angle of the fast axis and `D_iso`. It reads dense movies (XYT,
XZT) and photon (SPC) recordings. Applied to an event table it runs in event
mode: the diffusivity of a released transmitter, estimated from all of a
trial's events at once.

**When to use it — and when not.** Use it on a frame scan of a released or
injected indicator. For a line scan use `PSDiffusion`. Event mode takes the
table from `Eventfinder2D` or its `PSLocalisation` refinement. The operation
refuses a frame that is not more than 4 px each way, a fit box smaller than 5 ×
5 px, and a table that is not an event table.

**Choosing the parameters.** On a movie, `mode` is the first choice:
`point_source` (the default from 0.2.165 — C(r, t): every frame from one
number; steadier on a faint movie, a long one, or a frame not much larger than
the spot, and dependent on `geometry` — `volume`, `membrane` or `sphere` —
being the experiment's) or `spread` (a free Gaussian per frame, D from the
widths; what a step without a `mode` meant until 0.2.164). A sphere also needs
`sphere_radius` and `psf_sigma`. Draw a rectangle round the source: it
is the fit box (`rois`). `t_start` and `t_end` must cover the free-spreading
stretch, after the injection settles and before the spot fades or reaches a
boundary; on faint data, end the window where the spot is still visible. The
baseline (`baseline_start`, `baseline_end`) can stay unset while the release is
detected; when the note says none was detected, set it by hand.
`units: physical` gives D in µm² per time unit (seconds with a frame interval,
bins without). In the dialog *D units* is how D is shown: a result on screen is
re-expressed the moment the box changes (the operation's own scale, the X step
squared) - the plot (D·t or Σ) and its residuals, the lines, the readout; the 2σ
ellipse on the tiles stays where it is - and the axes say the units they show;
Apply keeps the result in the box's units (0.2.172; the axes stayed in the units
of the last Calculate before). In event mode, `sensor` is the indicator's preset, `channel` the
sensor's channel, and `box_um` the fit box about each site. The rest are in the
*Parameter reference* below.

**What you get, and how to read it.** A movie gives five items:
`<name>_psdiff2d` (per plane `D_max`, `D_min`, `theta_deg`, `D_iso`,
`D_iso_se`, `R2`, the windows used, `onset` and, since 4.12.0, `n_cut` — the frames
whose fit saw less than `support_min` of the spot — with `D_iso_uncut`, the line
without them), `<name>_SvsT`, and the stacks
`<name>_sub`, `<name>_fit` and `<name>_resid`. A tensor whose lines are not
lines is still reported, with a WARNING in the note: a principal value ≤ 0 (the
spot is not spreading), R² below 0.5, too few frames fitted, or no release
detected and so no baseline subtracted. Read the note and `R2` before the
tensor. An event table gives `<table>_psdiff2d` with D in µm²/s, a `regime` and
a `quality`. D is NaN unless `regime` is 0, and `quality` 0 means nothing to
note. See **Output** below for a movie, and *Outputs*, *The regime* and
*Quality* in the event-mode half.

## In detail

**How it works — the σ² model** (*Model: σ² spreading*, `mode: spread`; the only
model until 0.2.164, and what this page describes up to *The point-source model
C(r, t)*). Each time point's frame is fitted with a rotated elliptical
Gaussian; the ellipse's covariance grows linearly with time (Σ = Σ₀ + 2·D·t),
and the growth of each covariance component gives the tensor. The amplitude is
not used for the tensor, so the same fit works whether the source diffuses in 3-D
(thin optical section) or in 2-D (membrane).

**The model, in one line** *(asked by a user of 0.2.163)*. Until 0.2.164 this
was the **covariance (σ²) model** and nothing else, in two dimensions: every frame is fitted by
itself with a free Gaussian, and D is the slope of the Gaussians' covariance
against time. It is *not* the amplitude-tied C(r, t) point-source model of the
1-D analyser: no frame's amplitude is tied to another's or to a t^−3/2 law, and
nothing is fitted across frames but the three straight lines. That is why it
does not care whether the source diffuses in 3-D or in a membrane — and why a
frame the Gaussian cannot describe, or one too faint or too wide to give a
width, costs it what it costs. **From 0.2.165 the C(r, t) model is here too,
and is what the dialog and a step without a `mode` come up with**; the σ² model
is the other choice of *Model*:

**The point-source model C(r, t)** *(0.2.165 — asked for by the end user: "the equivalent of the 1-D C(r, t) generalised to 2-D"; "one type is a 2D sectioning of a 3D free diffusion. the other type is a 2D sectioning of a 2D diffusion on a curved surface of small radius compare to psf size"; "the source can be anywhere on this sphere"; "point source should be default")*. **Model** at the top of the form chooses between the two ways of reading a movie:

- **Point source C(r, t)** (`mode: point_source`) — **the default from 0.2.165.** The concentration a point release leaves behind is known in closed form. The whole movie is described by

  I(x, y, t) = K · e^(−k′t) · g(x, y; u) + bg,  u = D · (t − t₀),

  with K, the centre, the background and t₀ shared by all frames: **one number per frame, u, gives the whole frame.** In a volume or a flat membrane g ties the spot's **brightness** to its **width**, so a frame too faint or too wide to give a width by itself still gives u through its brightness. That is what made C(r, t) better than σ² on line scans, and it is the same here.
- **σ² spreading** (`mode: spread`; what this operation was until 0.2.164, and everything above this section): a free Gaussian per frame, D from the growth of the widths. It assumes nothing about how bright the spot should be.

**A number that moves.** A step that names no `mode` — a macro or a pipeline saved before 0.2.165 — was the σ² model and is the point-source model now. Add `"mode":"spread"` to keep it what it was. A step made by this dialog names its model from 0.2.165 on, and a *result* made earlier re-opens on the σ² model that made it.

g is the **Geometry**, and it is part of the model: three different experiments, three different g (q is the squared distance from the centre).

| Geometry | what spreads, how the frame sees it | g(q, u) | the peak falls as |
|---|---|---|---|
| **Volume** — thin section (default) | dye in 3-D; the frame is a thin optical section through the source | u^(−3/2) · exp(−q / 4u) | (D·t)^(−3/2) |
| Volume — *Optical section* σz | the same through a section of Gaussian axial half-thickness σz | u^(−1) · (2u + σz²)^(−1/2) · exp(−q / 4u) | between the two |
| Volume — *widefield* (`projection`) | no sectioning: the 3-D cloud **summed** along the optical axis | u^(−1) · exp(−q / 4u) | (D·t)^(−1) |
| **Flat membrane** | dye confined to a flat surface lying in the image plane | u^(−1) · exp(−q / 4u) | (D·t)^(−1) |
| **Small sphere** of radius R | dye confined to a sphere small against the point-spread function, released **anywhere** on it; seen through the lateral PSF and the section through its centre | the heat kernel of the sphere, Σ_l (2l + 1) P_l(cos γ) exp(−l(l + 1) u / R²) (γ the angle from the release), put where each point of the sphere is seen and blurred by the PSF | **not at all**: the dye fills the sphere, and the frame's sum stays what it was |

*Where the equations come from.* The instantaneous point source in an infinite medium, C = Q / (8 (πDt)^(3/2)) · exp(−r² / 4Dt) in three dimensions and C = Q / (4πDt) · exp(−r² / 4Dt) in two, is the textbook solution (Crank, *The Mathematics of Diffusion*, 2nd ed., ch. 3; Carslaw & Jaeger, *Conduction of Heat in Solids*, §10.2). A section is the 3-D cloud weighted by exp(−z² / 2σz²) and summed along z, which gives the second row; σz → 0 and σz → ∞ are the first and the third. On a sphere the diffusion equation is ∂c/∂t = (D / R²) · ∇²_S c, and the point source is its heat kernel, a function of the angle γ from the release alone: the Legendre series c(γ, t) = (Q / 4πR²) · Σ_l (2l + 1) P_l(cos γ) exp(−l(l + 1) D t / R²) (Ghosh, Samuel & Sinha, *A "Gaussian" for diffusion on the sphere*, EPL 98 (2012) 30003, arXiv:1303.1278, eqs. 6–7). What the operation uses is its integral, the fraction of the dye within γ of the release, M(γ, τ) = ½ [(1 − x) + Σ_{l≥1} e^(−l(l+1)τ) (P_{l−1}(x) − P_{l+1}(x))] with x = cos γ and τ = D t / R² — exact, and it keeps all the dye at every time however sharp the early peak (below τ = 2·10⁻⁴ the plane's own 1 − exp(−γ² / 4τ)). Checked in the tests: every mode decays at its own rate (⟨P₁⟩ = e^(−2τ), ⟨P₂⟩ = e^(−6τ)); nothing is lost; the picture's centroid slides from the release to the sphere's centre as e^(−2τ) whatever the PSF; and D is recovered from **molecules walked on a sphere one by one** — a forward model that shares no code and no formula with the fit.

*"The 3-D cloud seen in a 2-D frame" is the first row*, not the third: a confocal or two-photon frame is a section through the cloud, as a line scan is a line through it, and both see the peak fall as (D·t)^(−3/2). `projection` here means the sum along the optical axis and nothing else. *A flat membrane and a widefield volume have the same g* — the numbers are the same, the experiments are not (in one the dye never leaves the plane and D is the surface's). **The small sphere, as the frame sees it.** The sphere is cut into rings about the release point, and each ring's picture is made once: its points put where they are seen — (x, y) = centre + R·(n_x, n_y) — weighed by the section at their depth, exp(−(R·n_z − z_f)² / 2σz²) (z_f the focal plane's height above the sphere's centre, *focus* on the form — 0, through the centre, unless said; *Optical section* **whole sphere** = all of it at full weight, which is what "small against the section" means), and spread over the pixels by the lateral PSF (*PSF σ*). The frame at u is the rings' pictures weighed by how much of the dye each ring holds. Three things follow that a plane does not have. *The dye does not fade:* with the whole sphere in the section the frame's sum is constant, and u is read from the picture's **shape** — so this model does **not** read brightness as width, and a loss of dye does not pass for diffusion. *The release can be anywhere:* it is given by where it is **seen** (the release centre — found from the first frames, typed, or picked); with the focal plane through the centre a release on the far side of the sphere gives the picture of one on the near side, so it is taken on the side the focal plane is on. *The sphere must be described:* its **radius** is not fitted and D goes with it; the **PSF σ** is typed, or fitted with the radius given (*fit*, from 4.8.0; below); its **centre** can be typed (also outside the frame), picked (**P** on the *Sphere centre* row), or left on **A** — it is then found: along the line from the release through the late frames' centroid (or across the spot's narrow axis), at the distance the frames fit best, then fitted with the whole window. The blue ring and cross on the tiles are the sphere and its centre.

**How it is fitted.** After the free per-frame Gaussians (which seed it, and are reported beside it): the centre, from the window's first 15 fitted frames (a point source shows where it is best just after its release); K, from a two-number fit (K, u) of the model to each frame, each frame weighed by how well it gives K; the background, 0 once a baseline is subtracted. Then **one u per frame** (plotted, with its line: **D from the D·t line**, the headline `D_iso`), and **the whole window at once** — K, D, t₀, the centre and the background fitted to every pixel of every frame of the window together (`D_glob`, the yellow line; *Global fit (whole window)*, on by default). **On a sphere** two things differ. Each frame's fit has **its own K** beside its u: the dye a frame holds does not depend on how far it has spread, so u is read from the picture's shape alone and a frame that holds less dye than the one before says so in its K, not in its u; and the whole-window fit **always** has a loss rate k′ (reported as `loss_rate`; *Fit loss k′* is greyed, it is not a choice there). And the whole-window fit also places the release and — when it was not given — the sphere's centre; the frames are then read once more with that geometry, so the line and the whole-window fit are about the same sphere. That makes the whole-window fit part of the sphere's model, and it **always runs on a sphere** (*Global fit (whole window)* is greyed there too): without it the line is drawn about the first frames' guess at the release, and read 9.2 for 20. *Robust fit* carries over: beside a pipette tip that brightens to 600 counts next to a faint sphere (6000 molecules; not masked) the line read 14.8–16.9 without it and 18.9–20.3 with it, the whole window 16.0–18.7 and 17.9–19.2; at 1200 counts neither holds (7–10) — mask what is not the sphere.

**Which to read — a volume or a flat membrane.** Measured, truth D = 40 µm²/s, six seeds each, mean ± SD (`t81a`, `t81d`; 64 × 64 px of 0.25 µm, 2 ms frames, a baseline of 20 counts):

| the movie | σ² model | C(r, t), the D·t line | C(r, t), the whole window |
|---|---|---|---|
| bright (peak 2000), 21 frames | 40.0 ± 0.6 | 40.1 ± 0.2 | 40.1 ± 0.2 |
| the kit's source (peak 400), 21 frames | 40.9 ± 2.4 | 40.1 ± 0.6 | 40.2 ± 0.7 |
| the same, the whole recording (50 frames) | 41.0 ± 4.9 | 40.5 ± 0.9 | 40.2 ± 0.6 |
| faint (peak 100), 21 frames | 51 ± 10 | 44.0 ± 5.1 | 40.9 ± 3.1 |
| the same, the whole recording | 51 ± 10 | 41.7 ± 5.6 | 41.0 ± 2.8 |
| very faint (peak 50), the whole recording | 78 ± 37 | 41.2 ± 6.2 | 41.4 ± 5.5 |
| **a 26 × 27 px frame**, peak 400, 200 frames, windows on A | 15 ± 8 | 39.5 ± 2.3 | 39.8 ± 0.7 |
| the same at peak 100 | 47 ± 13 | 38.2 ± 3.1 | 39.7 ± 1.0 |
| a puff of 8 frames, the window after it | 42.3 ± 1.1 | 40.3 ± 0.7 | 40.8 ± 0.4 |
| a puff of 8 frames, **the window opened inside it** | 40.6 ± 0.9 | 36.2 ± 0.6 | 9 ± 7 (*warned*) |
| a pipette that brightens, masked | 40.3 ± 0.8 | 40.0 ± 0.5 | 39.9 ± 0.3 |
| the same not masked, centre held + Robust fit | 39.6 | 40.0 ± 0.5 | 39.9 ± 0.4 |
| the same not masked, nothing done | 29 ± 4 | 10 | 31 |
| an analog scan, a third of the cells missed | 40.9 ± 1.9 | 40.2 ± 0.6 | 40.2 ± 0.5 |

So: **on a faint movie, a long one, or a frame not much larger than the spot, the point-source model holds where the σ² model does not** — and of its two estimates the whole-window fit is the steadier wherever the window holds nothing but free spreading. On a small frame over a long recording the σ² model has no width to measure once the spot is wider than the frame (a 26 × 27 px frame of 1450 frames, everything on A: the σ² model's tensor has a principal value below 0, and says so; C(r, t) reads 39.2 from both, having ended its window at bin 115 by itself — below). **The whole-window fit is also the first to go wrong when the window holds the release itself:** it must explain the brightest frames, and a puff still running is not a point source. The D·t line shows it frame by frame — points that leave the line at the window's start — and the readout warns when the two estimates differ by more than 15 % and three errors.

**What the planar point-source models depend on, and the σ² model does not** (each measured, truth 40):

| what | read as | the D·t line | the whole window | σ² model |
|---|---|---|---|---|
| **the law**: a widefield frame's or a membrane's data | a thin section (the default) | 21.9 ± 0.2 | 22.9 ± 0.2 | 39.9 ± 0.8 |
| a thin section's data | widefield / a membrane | 102 ± 6 | 66.6 ± 1.4 | 40.9 ± 2.4 |
| a section of σz 1 µm | its own law (`section_sigma`) | 40.0 ± 0.2 | 40.0 ± 0.1 | 40.2 ± 0.4 |
| | a thin section | 32.7 ± 0.5 | 31.8 ± 0.1 | |
| | widefield | 64.9 ± 1.5 | 53.0 ± 0.1 | |
| **a loss of dye**, 15 /s (bleaching, uptake) | not told | 136 | 53 | 42.9 |
| | *Fit loss k′* ticked | 42.1 | 40.6 (k′ 14.4) | |
| **anisotropy**, D 60 along 30°, 27 across (geometric mean 40.2) | a circle (the default) | 40.7 ± 0.2 | 40.6 ± 0.2 | the tensor itself |
| | *tensor shape* | 40.5 ± 0.3, D_min/D_max 0.46 | 40.3 ± 0.2 | |

In a volume or a flat membrane the model reads a dimmer spot as a wider one, so **anything else that dims the spot is read as diffusion**: the wrong law (a factor of two either way), a loss the model is not told of. The σ² model sees neither. That is the price of the coupling, and three things guard it: the readout gives **the σ² model on the same frames** beside the point-source numbers; where the free fits are good enough to show it (their lines hold, R² ≥ 0.95) it gives **the exponent the peaks themselves fall with** — 1.50 for a thin section, 1.00 for a widefield frame or a membrane — and warns when it is not the Geometry's; and it warns when the two point-source estimates disagree, which a loss and a wrong law both produce. With a circle (the default) D is one number; with *tensor shape* the spot takes the axis ratio and angle of the σ² model's tensor and D is the geometric mean of the principal values (the σ² model's `D_iso` is their arithmetic mean: 43.5 here).

**The small sphere, measured** on molecules walked on a sphere (`t82b`; 60 000 molecules on a baseline of 20 counts unless said; 0.25 µm pixels, 2 ms frames; three seeds; each cell is the D·t line / the whole window):

| the sphere and the view | truth | σ² model | C(r, t) flat membrane | **sphere, centre given** | **sphere, centre found** (where) |
|---|---|---|---|---|---|
| R 1.5 µm (6 px), PSF σ 0.3 µm, release 60° off the axis, whole sphere in the section; 31 frames | 20 | 6.1 | 5.7 / 6.2 | **19.7 / 19.7** | **19.6 / 19.7** (15.30, 16.10 for 15.3, 16.1) |
| the same, 58 frames | 20 | 5.6 | 4.9 / 5.3 | **19.6 / 19.7** | **19.6 / 19.7** |
| the same through a section of σz 1 µm | 20 | 5.0 | 6.1 / 6.4 | **19.8 / 19.8** | **19.8 / 19.8** |
| release at the pole (the centroid does not move: only the shape tells) | 20 | 8.8 | 6.8 / 10.3 | **19.6 / 19.6** | **19.6 / 19.6** |
| release on the rim | 20 | 5.5 | 5.6 / 5.6 | **19.7 / 19.7** | **19.7 / 19.7** |
| R 0.75 µm (3 px — 2.5 PSF σ), D 5 | 5 | 1.4 | 1.4 / 1.4 | **4.91 / 4.92** | **4.91 / 4.92** |
| 6000 molecules (a tenth of the dye) | 20 | 6.4 | 6.0 / 6.3 | **20.5 / 20.2** | **20.5 / 20.2** |
| a loss of dye of 15 /s (bleaching, uptake), nothing said to the model | 20 | 6.1 | 13.0 / 10.9 | **19.7 / 19.7** | **19.7 / 19.7** (the loss is found, and reported as `loss_rate`) |
| the same, 6000 molecules | 20 | 6.3 | 15.6 / 10.8 | **20.3 / 19.7** | **20.3 / 19.7** |
| **a sphere no larger than the PSF**: R 0.30 µm (1.2 px = the PSF's σ), D 1, axial σ 1 µm, 58 frames | 1 | 0.09 | 0.16 / 0.09 | **1.00 / 0.99** | **0.99 / 0.98** (15.29, 16.10) |
| the same, 6000 molecules | 1 | 0.10 | 0.16 / 0.09 | **1.00 / 1.00** | **1.02 / 1.02** |
| the same, release on the rim | 1 | 0.10 | 0.19 / 0.10 | **0.99 / 0.99** | **0.99 / 0.99** |
| the same, **release at the pole** | 1 | 0.05 | 0.04 / 0.07 | 0.82 / **0.98** | 0.81 / **0.98** |
| R 0.20 µm (0.8 px), D 0.5 | 0.5 | 0.03 | 0.06 / 0.03 | **0.50 / 0.50** | **0.48 / 0.49** |
| R 0.15 µm (0.6 px = half the PSF's σ), D 0.3 | 0.3 | 0.02 | 0.03 / 0.01 | **0.30 / 0.30** | **0.29 / 0.29** |
| the same, 6000 molecules | 0.3 | 0.02 | 0.03 / 0.01 | **0.28 / 0.29** | **0.29 / 0.31** |
| **300 frames, End on A** (the dye goes round many times): R 0.75 µm, D 5 | 5 | 0.01 | 0.07 / 0.03 | **4.96 / 4.95** (ends at bin 98–101) | **4.96 / 4.95** |
| R 0.30 µm, D 1 | 1 | 0.00 | 0.01 / 0.00 | **0.99 / 0.99** (bin 82–89) | **0.99 / 0.99** |
| R 0.15 µm, D 0.3 | 0.3 | 0.00 | 0.00 / 0.00 | **0.30 / 0.30** (bin 68–79) | **0.29 / 0.29** |
| R 0.30 µm, D 1, release at the pole | 1 | | | | 0.93 / **0.97** |

**A plane is no description of a small sphere** — the spot stops widening when it has gone round, and both planar readings take that for slow diffusion: a third of D after 30 frames, a hundredth after 300. The sphere's own model reads 19.6–19.8 for 20 wherever the release is, with the centre given or found, through a section or not, with dye being lost or not; the 1–2 % it is under is the walked molecules' step, not the fit (the same sphere walked in steps eight times finer reads 19.95 / 19.99). **It holds down to a sphere half the PSF's σ across** — where the whole picture is one blurred spot whose centre slides by a fraction of a pixel and whose width grows by a few per cent, and that is all there is to read. **One case it reads less well: a release at the pole of a sphere no larger than the PSF.** The spot's centre does not move at all there and only its width tells; the frames' line reads 0.8–0.9 of D, the whole-window fit 0.97–0.98. Read the whole-window fit on a small sphere.

**What the sphere model depends on: the sphere you describe.** What a frame shows is how far round the dye is, D·t / R², seen through the PSF — so D depends on the **radius** and on the **PSF σ** you type, and **the smaller the sphere against the PSF, the more on the PSF** (`t82b`, `t82c`, the centre found — on the search of 4.8.0; three seeds; the D·t line / the whole window, as a fraction of the true D):

| typed | R 1.5 µm = 5 PSF σ (release 60° off the axis) | the same, release at the pole | R 0.30 µm = the PSF's σ | R 0.15 µm = half of it |
|---|---|---|---|---|
| radius ×1.2 | 0.95 / 0.94 | 0.56 / 0.72 | 0.71 / 0.75 | 1.00 / 1.07 |
| radius ×0.83 | 0.77 / 0.85 | 4.2 / 1.2 | 1.01 / 0.86 | 0.77 / 0.73 |
| radius ×1.5 | 0.76 / 0.82 | 0.45 / 0.60 | | |
| radius ×0.67 | 0.49 / 0.62 | 5.3 / 1.4 | | |
| PSF σ ×1.25 | 0.95 / 0.97 | 1.16 / 1.04 | | |
| PSF σ ×0.8 | 1.00 / 0.96 | 0.83 / 0.91 | | |
| PSF σ ×1.1 | | | **0.38 / 0.35** | **0.23 / 0.23** |
| PSF σ ×0.9 | | | **1.59 / 1.42** | **1.53 / 1.40** |
| PSF σ ×2 | 0.74 / 0.69 | 1.25 / 0.89 | | |
| PSF σ left at *none* | 0.26 / 0.29 | 0.43 / 0.61 | | |

On a sphere five times the PSF's σ a radius or a PSF typed a fifth off costs 5–25 % (more for a release at the pole). **On a sphere no larger than the PSF the PSF σ must be known to a few per cent** (or fitted, below): a tenth too large reads a third of D, a tenth too small adds a half. That is not a weakness of the fit that more data cures — the whole signal there is a change of the spot's width by a few per cent of the PSF's own. *Can the movie itself tell the PSF?* Measured (`t82d`, the whole-window fit's residual on a grid of radius × PSF typed): with the **radius right** the residual is smallest at the true PSF σ, sharply on a bright movie (60 000 molecules: 167 at the truth, 479 and 354 at ∓5 %), barely on a faint one (6000: 38.5 against 40.5 and 41.3); with both free there is a valley — radius up, PSF down — along which D moves by ±30 %. So the PSF can be fitted when the radius is known — from 4.8.0 it is, on request (*fit* beside *PSF σ*, `fit_psf`; measured below). Measure the PSF on beads, at the wavelength and the depth of the experiment, all the same: it is the start, and on a faint movie of a large sphere the fit has little to go on.

The readout warns when the PSF σ is left at none, and when the two estimates disagree (which a wrong sphere often — not always — produces).

**The sphere across the range of the experiment** *(4.8.0, increment 82 — the end user: "sphere radius vary from 0.5um to upto 50um (which diameter. psf is a typical 2p excitation ellipsoid (0.5um width x 1.5um height) or single photon cone shape but with aperture sectioning via pinhole"; "on the surface of the sphere then, it is a 2D diffusion, quote the D as it is on the 2D surface")*. **D is the diffusion coefficient on the sphere's surface** — the note and the readout say so — and the same model reads a vesicle no larger than the PSF and a cell of 50 µm seen in part. Four things make the large end work. *The section must be given* (*Optical section*, `section_sigma`): a sphere larger than the section is seen only where the section cuts it. *The focal plane can be anywhere* (*focus* on the sphere's row, `focus_z`: its height above the sphere's centre, toward the objective; the radius is the top of the sphere): the section weighs a point of the sphere at height z by exp(−(z − z_f)² / 2σz²), and the release is taken on the side of the sphere the focal plane is on. *The centre can be outside the frame*: typed (the boxes take any value), picked, or written into the step — the operation takes a centre outside the fit box as long as the sphere reaches the box, and draws the ring about it, clipped to the tile. *The centre can be found on any sphere*: every frame's picture is symmetric about the plane through the optical axis, the centre and the release, so its centroid lies on the line from the release toward the centre whatever the time — the direction is the late frames' centroid's (and on a sphere so large that the centroid hardly moves, the σ² model's narrow axis, both ways: the surface is a tilted plane there, and the spot is narrowest along the tilt), the distance R·sin θ is searched (θ = 0, 10 … 90° and refined), each candidate scored by how well the window's frames fit it, and the whole-window fit moves it from there. (Before 4.8.0 the centroid of the late frames was the centre; that holds only once the dye has gone round, and on a sphere of 2.5 µm read 0.003 for 0.5.)

Measured on molecules walked on spheres (`t83a`; a two-photon PSF of 0.5 × 1.5 µm FWHM, σxy 0.212 µm and σz 0.637 µm, as a separable Gaussian; D 0.5 µm²/s on the surface; 60 000 molecules on a baseline of 20 counts; End on A; three seeds; each cell the D·t line / the whole window):

| the sphere (diameter), pixel, frame, frame interval | D·t / R² at the last frame | σ² model | C(r, t) flat membrane | **sphere, centre given** | **sphere, centre found** | the section left at *whole sphere* |
|---|---|---|---|---|---|---|
| R 0.25 µm (0.5 µm), 0.1 µm, 32 px, 5 ms, release 60° off the axis | 2.4 | 0.012 | 0.028 / 0.014 | **0.487 / 0.488** | **0.492 / 0.491** | 0.487 / 0.487 |
| R 1 µm (2 µm), 0.1 µm, 48 px, 30 ms | 0.90 | 0.18 | 0.16 / 0.16 | **0.498 / 0.496** | **0.498 / 0.496** | 0.473 / 0.454 |
| R 2.5 µm (5 µm), 0.1 µm, 64 px, 100 ms | 0.48 | 0.036 | 0.10 / 0.066 | **0.495 / 0.495** | **0.495 / 0.495** | 0.27 / 0.23 |
| R 5 µm (10 µm), 0.2 µm, 64 px, 250 ms, release 80° | 0.30 | 0.029 | 0.089 / 0.11 | **0.503 / 0.501** | **0.503 / 0.501** | 0.21 / 0.29 |
| R 12.5 µm (25 µm), 0.25 µm, 128 px, 500 ms, release 85° | 0.10 | 0.046 | 0.083 / 0.090 | **0.502 / 0.502** | **0.502 / 0.502** | 0.19 / 0.30 |
| R 25 µm (50 µm), 0.25 µm, a 64 px box about a release on the equator — the cell's centre 100 px off the frame — 500 ms | 0.02 | 0.078 | 0.060 / 0.14 | **0.504 / 0.500** | **0.504 / 0.500 (at −68.0, 32.1 for −68, 32.1)** | 0.19 / 0.44 |

The PSF typed a tenth off costs at most 3 % from 1 µm up (0.486–0.506), and on the smallest sphere the whole-window fit a tenth (0.45 for ×1.1; the line 0.49). Every planar reading is wrong by a factor of 3 to 40. Left at *whole sphere*, a sphere larger than the section reads a fifth to a half of D. Time per fit on this machine (one core of a shared server): under a second on the smallest sphere, 10–60 s on spheres of 25–50 px radius, about a minute and a half for a found centre on the 128 px frame.

**The PSF is a Gaussian in the model; the microscope's is a beam.** The same molecules seen through a focused beam — a two-photon cone, the lateral σ growing away from the focus as √(1 + (z/zR)²) and the weight falling as 1 / (1 + (z/zR)²), zR 0.75 µm; and a confocal one of FWHM 0.28 × 0.7 µm — and read through the Gaussian of the same widths (`t83a`, D 0.5): R 0.25 µm 0.492 / 0.494 (centre given), 0.560 / 0.538 (found — the centre a tenth of a pixel off) (found); R 1 µm 0.504 / 0.488 (given), 0.506 / 0.499 (found); R 2.5 µm 0.495 / 0.457; the confocal beam on R 2.5 µm 0.503 / 0.469. The line holds within 1 %, the whole-window fit within a tenth. With *fit* ticked (from 1.2 times the waist's σ) the whole-window fit comes closer — 0.489, 0.492, 0.482 and 0.479 — and the σ it finds is the beam's effective one, wider than its waist: 0.217–0.267 µm for 0.212, 0.164 for the confocal 0.120.

**The focal plane, said and not said** (`t83d`, R 2.5 µm, σz 0.637 µm, release 40° off the axis; D 0.5): the focal plane 1.5 µm above the centre, said, 0.494 / 0.495, with the centre found 0.494 / 0.495; not said, 0.018 / 0.041 — nothing in the readout tells, the two estimates agree; 1.5 µm below, the release 140° off the axis (on the far side), said, 0.494 / 0.493; at the top of a 50 µm cell, the release at the top, said (25 µm), 0.497 / 0.497 — not said, no fit at all. Give *focus* when the section is not through the sphere's centre.

**The PSF σ fitted** (*fit* beside *PSF σ*, `fit_psf`): with the radius given, σ is one more number of the whole-window fit (the box is where it starts), and the frames are read again through the σ it finds; the result reports it (`psf_sigma`, `psf_sigma_se`, pixels) and the readout gives it in the image's units. Measured (`t83d`, `t83e`; from a start 30 % above or below the truth): on spheres of 0.25 and 1 µm it comes back at 0.212–0.213 µm for 0.212 bright and faint (6000 molecules), on 2.5 µm at 0.213 bright and 0.215–0.228 faint, and D with it — on the sphere no larger than the PSF, where a σ typed 30 % too large reads 0.61–0.93 of D on the line and nothing from the whole window, fitted it reads 0.98–1.00 (`t83e`, R 0.3 µm = the PSF's σ: σ 1.197–1.201 px for 1.2). It needs the radius: with both free there is a valley along which D moves by ±30 % (`t82d`).

**A large cell seen in part** (`t83e`; R 25 µm, 100 px, its centre 100 px off a 32 px frame, the release on the equator where the membrane is seen edge-on through a section of 0.6 µm; D 20): the centre given 19.6–20.1 / 19.8–20.3; found 19.6–20.1 / 19.8–20.4, at (−84.7, 16.2) for (−84.7, 16.1); a flat membrane 8.4–8.8 / 8.1–8.3; a sphere of 1.5 µm 2.6–2.8 / 6.7–6.9.

**A release off the focal plane** *(4.9.0, increment 84 — the end user: "focal plane height can be specified if it improves estimate accuracy"; his Alexa 488 puffs, the pipette's tip not quite in the imaged plane)*. A volume is read with the release in the focal plane. A pipette's tip h above or below it releases a cloud whose axial Gaussian (variance 2u) the section (σz) cuts off its centre, and the frame sees exp(−h² / 2(2u + σz²)) of the cloud's peak — exp(−h²/4u) through a thin section: the peak rises as the dye reaches the plane, then falls, and read in the plane the spot is too dim for its width, so D reads low. *Release depth* (`release_depth`: the image's units on the form, pixels of X in the step; above or below the plane alike) says it. *fit* beside it (`fit_depth`) has the whole-window fit find it, and turns that fit on: from the depth given, or — from *in the plane* — a grid of depths first (up to 4·√(2u) at the window's end; each fit with the depth held, the least χ² the start); a depth given is tried against the grid as well and the lower χ² kept. The frames are then read again with the depth found, and the final whole-window fit gives its error (it moves the depth from there by less than that error: `t86s`). The fit carries the depth as h², whose factor has a slope at the plane; where χ² rises off the plane the plane is the answer (`release_depth` 0, no error, and the note says *"the release in the focal plane (fitted, …)"*). With no D·t line to start from — a release so far off that the frames read in the plane give none — the whole-window fit starts from the σ² model's D, which the depth does not move. The result reports the depth (`release_depth`, `release_depth_se`, pixels) and the readout gives it in the image's units.

**Not said, the free fits show it.** The peaks of the frames' free Gaussian fits fall by the kernel's own exponent over the window's frames — 1.5 through a thin section, 1 + u/(2u + σz²) through a section of σz (1.44 for the two-photon section over the frames below), 1 for a projection or a membrane. A release off the plane makes them fall slower, or rise: 1.39 at 0.5 µm off the two-photon section, 1.26 at 1 µm, 0.89 at 2, 0.20 at 3. When they fall more than 0.1 (and three of their errors) slower than a release in the plane allows, the amplitude law's warning says so and names both causes — a release off the plane (give the depth, or tick *fit*), or a geometry not the one chosen (a projection's data read as a thin section look the same). The σ² model, the spot's width, is moved by neither: it is the check.

Measured (`t86m`: molecules walked one by one in 3-D from a patch of 0.3 µm h below the focal plane, seen through a section and a lateral PSF of 0.212 µm; 32 × 32 px of 0.25 µm, 2 ms frames, D 40, the release at frame 8, the window frames 10–47; 200 000 molecules on a baseline of 20 counts; three seeds; the D·t line / the whole window; *fitted* from a grid, and from 2h + 1 µm the same to the digit):

| the release off the plane | not said | said | fitted | the depth found |
|---|---|---|---|---|
| two-photon section (σz 0.637 µm), in the plane | 40.7 / 40.6 | | 40.7 / 40.6 | 0 (the plane held) |
| — 0.5 µm off | 37.7 / 37.6 | 40.6 / 40.3 | 40.1 / 39.9 | 0.43–0.48 µm |
| — 1 µm | 30.9 / 30.2 | 40.1 / 39.8 | 40.3 / 40.0 | 1.00–1.02 µm |
| — 2 µm | 18.7 / 12.3 | 39.5 / 39.5 | 40.8 / 40.5 | 2.04–2.05 µm |
| — 3 µm | no fit | 40.5 / 40.4 | 40.6 / 40.7 | 3.03–3.04 µm |
| — 4 µm | no fit | 40.5 / 40.1 | 40.3 / 40.1 | 4.03–4.06 µm |
| a thin section (0.15 µm), 0.5 µm off | 36.2 / 35.2 | 40.3 / 40.3 | 40.1 / 40.2 | 0.49–0.50 µm |
| — 1 µm | 28.3 / 23.3 | 39.1 / 38.7 | 40.7 / 40.5 | 1.04–1.05 µm |
| — 2 µm | 16.0 / 5.3 | 40.4 / 40.2 | 40.5 / 40.4 | 2.00–2.03 µm |
| — 3 µm | no fit | 39.8 / 39.5 | 40.7 / 39.9 | 2.92–3.17 µm |
| — 4 µm | no fit | 41.7 / 41.7 | 44.5 / 41.9 | 3.67–4.07 µm |

**On the end user's spiral scan** (`t86l`: DF0080 — Alexa 488 puffed into water at about 20 °C, where D ≈ 405 µm²/s (435 at 22.5 °C; Petrášek & Schwille 2008); the spiral reconstructed at 2 µm a pixel and 1 ms a frame; his freehand region round the pipette and the rubbish on its tip; frames 457–535; a volume through a thin section). Read in the plane, the D·t line gives 256 and the whole window 330, and the readout warns that the peaks fall as (D·t)^−1.16 where a release in the plane gives 1.5. With *fit* the release is found 4.6 µm off (2.28 px) and the two read 340 / 335 — the same from a start of 20 µm; said at 4.6 µm, 343 / 330. The σ² model on the same frames reads 378. A longer window finds a little deeper and reads a little lower (to frame 585: 2.43 px, 338 / 330; to 760: 2.56 px, 326 / 312); without his region, 353 / 356 (and the σ² model 163 — the pipette's rubbish).

**A clipped peak** *(4.10.0, increment 85)*. A sample at or above *Saturation* is clipped: the frames' own fits leave it out, and the whole-window fit — *clipped* beside the level — censors it by default (the model held to be at least the level there, less the baseline taken off) or leaves it out (*left out*, every version before 4.10.0). **The test is on the raw value** (4.10.0): before, a clipped sample whose baseline took it below the level was fitted as it stood, and that is what read a clipped peak as a release off the plane in 4.9.0 (`t87o`, the walks of `t86o` clipped at 0.8, 0.6 and 0.4 of frame 10's brightest pixel; three seeds): in the plane 4.9.0 found 0, 0 and 0.31 µm and the whole window 39.9, 38.0, 34.5 — now, left out or censored, 0, 0, 0 and 40.6, 40.6, 40.5; 1 µm off found at 1.01 µm each time (4.9.0: 1.02, 1.10, 1.37); 2 µm off 2.05, 2.06–2.07, 2.10 censored and 2.13 left out (4.9.0: 2.07, 2.22, 2.68). With the depth fitted and samples of the window left out at the level the note warns; censored, it says how many the whole window held. **The release is found under a clip.** The detector counts a clipped sample at the level (it left it out before 4.10.0, and a release clipped at its centre took its brightest pixels out of the very frames that show it): the kit's source 125 times brighter on a 12-bit detector (`source_frames_clipped`) was found at frame 12 for 8, the baseline window held the release, and the frames read 194 / 126 for 40; now found at 8, and 40.0 / 40.0, censored or left out. A reconstruction that sums the samples of a cell is not clipped at 65535: raise *Saturation* there.

**Through a sensor** *(4.10.0, increment 85 — the end user: the surface diffusion of his data "only comes from the iGluSnFr data"; "for 85 2d membrane diffusion model, I would suggest you generate a template data to test")*. A ligand seen through a sensor — glutamate through iGluSnFR, calcium through its indicator — is the sensor's response, not the concentration. *Sensor response τ* (`sensor_tau`: ms, bins on an uncalibrated time axis; a row of its own, shown for the point-source model in every geometry) says a first-order response, dF/dt = (C − F)/τ, from the release on; *fit* beside it (`fit_tau`) has the whole-window fit find τ (the box its start; *instantaneous*: two bins). Either turns the whole-window fit on; the result's `tau, tau_se` (ms) hold τ given or found, and the readout says it. The model is the concentration on a grid of quarter frames (half frames on a sphere) from the release, each step the response's exact solution for C linear over it. **Where the response starts** is the release, and a slow sensor hides it: the step the detector finds is where the response rises steepest, frames after the release (the kit's membrane through 6 ms: found at 12 for a release at 8). With a sensor the release is looked for whatever *auto_detect* and the windows say; the rise's first frame is taken — back from the step while the trace stays three noise SDs above the level before it (9 there) — the response starts the frame before it and, when the baseline is automatic, the baseline ends two before it (the note: *"its rise from bin 9 (where the sensor's response starts)"*). **The D·t line and the frames' own fits read the response as it is** — through a slow sensor D low, or high once an automatic baseline holds the rise — and the whole window is the number. Measured (`t87s`: molecules walked one by one in a volume through a two-photon section and on a flat membrane in focus — 32 × 32 px of 0.25 µm, 2 ms frames, D 40, 200 000 molecules — and on spheres of 0.7 and 1.25 µm — 200 000 walkers, D 0.5, D·dt/R² 0.04 a frame — each pixel's count every eighth frame held through the response; the windows given, the response from the rise as the operation finds it; three seeds; the D·t line / the whole window):

| | no sensor | τ 3 frames, not said | given | fitted (τ found, frames) | τ 10 frames, not said | given | fitted (τ found) |
|---|---|---|---|---|---|---|---|
| volume, two-photon section | 40.5 / 40.6 | 35.8 / 20.1 | 35.8 / 40.7 | 35.8 / 40.1 (2.95) | 14.0 / 7.5 | 14.0 / 40.6 | 14.0 / 40.0 (9.87) |
| membrane | 40.0 / 40.0 | 38.4 / 22.7 | 38.4 / 39.9 | 38.4 / 39.9 (3.00) | 18.7 / 8.9 | 18.7 / 40.0 | 18.7 / 40.0 (10.01) |
| sphere of 0.7 µm (D 0.5) | 0.488 / 0.489 | 0.527 / 0.376 | 0.478 / 0.488 | 0.478 / 0.488 (3.00) | 0.509 / 0.285 | 0.369 / 0.490 | 0.370 / 0.489 (9.98) |
| sphere of 1.25 µm | 0.486 / 0.487 | 0.516 / 0.362 | 0.479 / 0.487 | 0.479 / 0.486 (2.99) | 0.423 / 0.209 | 0.375 / 0.488 | 0.375 / 0.489 (10.02) |

(The sphere's D·t line moves with τ: the frames are read again with the release and the centre the whole window places.) **The kit's templates** (`f05_point_source`): `membrane_sensor` — a release on a membrane in focus seen through 6 ms, 48 × 48 px of 0.25 µm, 2 ms frames, D 40 — given 39.9, fitted 39.8 at 5.8 ms, not said 51.2 (the release found at 12, the baseline over the rise; 4.11.0's windows from the total intensity trace keep the response out — 38.9); `spine_sensor` — dye released on a spine of 1.25 µm, 60° off the axis, through a two-photon PSF and section, seen through 3 ms, D 20 — given 20.2, fitted 20.1 at 2.9 ms, not said 19.7 / 17.6. A volume's or a membrane's whole window through a sensor starts at the release bin at the latest and from three values of D (through the sensor the D·t line's D comes low and its origin late, and from them the fit stopped in another minimum: a volume through 10 frames read 45.0–45.2 for 40.6 on two seeds of three); a sphere's needs neither. It costs more: 1–8 s for a volume or a membrane on 32 × 32 px × 38 frames, 2–20 s on a sphere. Event mode's sensor (`sensor`, its kinetic model of an event table's releases) is its own, and not this.

**The end of the window is found for you** (point-source model, **End** on **A**). A frame's u comes from how wide and how bright the spot is; once the spot is wider than the frame and no brighter than the noise the frame says nothing, and a line through hundreds of such frames is a line through noise. So with the end left automatic the model ends the window itself, at the last bin before single frames stop giving u — where the 5-bin running median of SE(u) / u first reaches ¼ (never fewer than 8 frames). The **End** box shows the bin, the note says *"ended there by the model"*, and the σ² model beside it is of the same frames. Measured (`t81g`, `t81d`; the D·t line drawn to the last bin → End on A): a 26 × 27 px frame of 600 frames 19.5 ± 2.3 → 38.9 ± 1.8 (it ends at bin 99–122); of 1450 frames 6.1 → 38.9 ± 1.8; at a quarter of the brightness, 200 frames, 24 ± 5 → 38 ± 3; a 64 × 64 frame of 200 frames at an eighth, 24 ± 10 → 41 ± 10 (it ends at bin 20–25, and the whole window reads 41.8 ± 7.2); where every frame is good (64 × 64, 60 frames) the window is the recording and nothing changes. **A sphere has a second end, and no error bar shows it.** Once the dye has gone round, the picture no longer changes; what a frame's fit then returns as D·t is set by how well the sphere's centre is known (a hundredth of a pixel reads as a spread of e^(−2τ) = 1 %), and it comes with a *small* error. Measured (`t82e`; R 0.30 µm, D 1, 300 frames): the frames' D·t follow the truth to D·t / R² ≈ 1.5, then stay near 2.2 R² to the end of the recording — a line through all of them reads 0.47. So on a sphere with End on A the window also ends at the last bin before the frames' D·t (5-bin running median) reach **1.5 R²**; the note then says *"after it the dye has gone round the sphere"*. With it the long recordings of the small spheres in the table read 0.97–1.00 of D on the line where they read 0.6–0.7 without (the whole-window fit reads 0.99–1.00 either way). An end you type is used as typed, and the readout warns when it runs past that bin — the whole-window fit, which weighs each frame by what it holds, is then the number to read (38.9 ± 1.0 where the line reads 24; on the small sphere over 300 frames 4.94 where the line reads 4.3).

**The automatic window from the total intensity trace, the frames the model is drawn on, the amplitude tie, and a release of finite duration** *(4.11.0, increment 108b — Kai, 2026-10-20, on his Alexa 488 puff DF0086: "the fitted image doesn't quite match the real data at the start of the puff … try change the fit range and see if the fitted image actually matches the real data around the start of the puff"; then "1. You can draw the model only for the fitting period 2. yes automatic windows would do better to start after the peak in the global fit regime 3. … an option similar to the PSD1D case, where we can select amplitude fixed and global fitting options"; "you should use the 1D total intensity trace as guide for auto fit range and baseline range"; "release typically lasts 1-5ms … continuous and total amount estimate need to integrate over certain time period"; "go for 90% or even 95% off the peak as the default. My manual selection typically start from the peak or just off it"; "do the trace integration model of finite duration release"; "the puff pressure is stopped after 1-5ms, but the actual release could last longer … So it is not a linear process, hence it is only an estimate. A good method is perhaps integrate from base to peak"; "the spatial robust fitting should fit over the roi range if roi is selected")*. On DF0086 (20 × 22 px of 2 µm, 1 ms bins, a 5-px freehand region) the release is seen at bin 905–907, but the dye in the region keeps growing — from 0.9 M at bin 906 to 2.9 M by bin ~935, then flat to bin ~985, then falling. A release lasts 1–5 ms; a rise of ~30 ms is more likely the cloud reaching the focal plane from a pipette tip off it (the depth fitted: 4–5 µm; h²/2D ≈ 40 ms) than ejection — and the model of a finite release does not take it in (below). The model's instantaneous release in the plane describes none of those frames (in bins 906–930 it held 1.6–2.5 times the data's dye whatever the window), and where the window starts moves D until the growth is over. Nor did the window's end hold: on this bright recording single frames keep giving D·t long after the cloud has outgrown the region, the model's own end never came, and the window ran to the end of the recording.

- **The automatic window comes from the total intensity trace** — the region's mean of each frame (the plot before the first Calculate is the whole frame's) — read integrated over ~5 ms (a release's length: 5 bins at 1 ms, 51 at 0.1 ms, 1 at 10 ms and on an uncalibrated time axis), 3-bin median first. *Baseline:* to the bin before the total starts to rise (its first bin 3 noise SDs above the level before it — DF0086: 904, where the spot's steepest step put it at 905; or two before the onset if that is earlier). *Start:* after the total stops growing — first at 95 % of its rise after the onset or within 3 noise SDs of its top, whichever it reaches first, plus one bin, when 8 bins are left (and not before the rise's rule: the spot's own peak plus the rise's length), *in every regime*, global fit or not: where a manual window starts, at the peak or just off it. Not the top itself: after the rise the amount stays on a plateau whose maximum is the noise's (DF0086: within 5 % of its top from bin 938 to 990, the top at 954); and not 95 % alone, which on a rise below ~50 noise SDs is the noise's too — simulated, an instant step of 20 SDs onto a plateau was placed a median 9 bins late (its 90th centile 37), with the 3 SDs 0 and 1, and a 30-bin ramp's end 1–4 bins early at 20–10 SDs, at its bin from 50 (`output\inc108b\sim`). *End* (**end at … % of rise** beside the fit window, `end_fraction`, default 90 %; *off* = 0): where the total has fallen from its top to that share of its rise and 3 noise SDs below it — the cloud leaving the region — the model's own end still applying before it, 8 bins at least. The readout says *"the dye in view stops growing at bin 934: the window starts after it • the window ends at bin 991: the dye in view falls below 90 % of its rise after it"* (a result from before 4.15.1 says "of its top"). The start (and the warning below) not through a sensor, from a release off the focal plane (`release_depth`, *fit*) or on a sphere: there the model itself has the dye in view grow after an instantaneous release (the response; the cloud reaching the plane; the dye going round into a section), and those frames are what pins τ, the depth and the sphere down. The end not on a sphere (it ends where the dye has gone round). **A release in the focal plane through a thin section loses dye in view from the start** (as 1/√t): there the total is below 90 % of its rise at once and the window is the 8-bin floor — lower the share (the 1-D analyser's 1/e² of a line's total keeps the span of 1/e of a frame's), or type the end. A window that starts while the total still grows — typed, or after the rise's rule — is warned of whenever *auto_detect* is on: *"the fit window starts at bin 923 while the dye in view still grows (to 95 % of its rise at bin 934) … Start the window after it (t_start 935)"*.
- **The Fit and Residual tiles hold the fit window only** (both models; `_fit` and `_resid` are NaN outside it). Drawn from the virtual origin on, as before, the model showed a cloud in frames the dye had not reached: on DF0086 t₀ is 35 ms before the dye arrives (the cloud starts with a size, σ₀² ≈ 2·D·35 ms). A frame outside the window says *(outside the fit window)* under the slider; its Fit and Residual tiles are empty, and no tile draws the model's 2σ ellipse.
- **Amplitude tie** (`amplitude_tie`; beside *Global fit (whole window)*, as in PSDiffusion; both boxes stay options, tie and global fit on by default). Ticked, each frame's D·t is fitted with its amplitude tied to the law through the shared K — one number a frame, the steadiest on a faint movie. Unticked, each frame of a volume or a membrane is fitted for its own amplitude with its D·t: the line comes from the widths alone, and what dims or brightens the frames without widening them — a release off the focal plane, dye still arriving, loss — no longer moves it. The Fit tile is then drawn with each frame's own amplitude (least squares over the square the frame's own fit is cropped to, its samples not clipped — clipped read on the raw value — the background as fitted), and the readout's model line says *"D·(T − T₀) from each frame's width, its amplitude its own (the whole window keeps the law)"*: the whole-window fit is one release of a fixed amount either way. Untick both for the reading the 1-D analyser gives by default without its global fit. A sphere's frames always take their own K (the box is greyed there, and in the σ² model). A frame's D·t is less certain with its amplitude free, so the model's own end comes earlier.
- **A release over a time** (**Release:** *instantaneous* / *lasting* … with *fit* / *the total's rise*; `release`, `release_ms`, `fit_release`; a volume or a membrane, greyed on a sphere). *Lasting*: the dye released at an even rate over that time (*fit* finds it, from the box or 2.5 ms; shorter than a twentieth of a frame the frames cannot tell it, and the readout says *"the release found instantaneous"*). *The total's rise*: the release's time course taken from the total intensity trace itself, from the baseline to its top, bin by bin — each bin's increase an element of the release at that bin's time (12 parts at most): a puff's pressure falls as the pipette's gas equalises, the release is not at an even rate and its length is only an estimate, and the rise is the measure of it (from a release off the focal plane the rise also holds the cloud's arrival in the plane; not through a sensor, whose response the rise is). Either way the whole-window fit's model is the instantaneous kernel summed over the release, each element from its own virtual origin and there from the release seen on (at the source's size — the size the instantaneous model's virtual origin stands for), K the total amount; the Fit tile is drawn the same about the D·t line. The D·t line reads each frame as one release: its slope stays D (a mixture's spread is the mean of its elements'), its origin is the release's middle. The release is looked for whatever *auto_detect* and the windows say (its elements appear from there). Measured (`PSD2DPointSource.AReleaseOfFiniteDurationIsSummedOverItsLength`: dye released over 12 ms in six equal parts, D 40, the window from inside the release): instantaneous 26.5 on a membrane and 20.1 through a thin section; the length given 40.2 and 40.1; fitted 11.9 and 12.1 ms, D 40.1 and 40.4; the total's rise (12–14 ms) 40.7 and 39.3. A puff that releases half its dye at once and leaks the rest over 15 frames, the window from bin 10: instantaneous 22.0, the total's rise 37.9. **On DF0086 neither shape takes in the early frames**: after the peak the length is found instantaneous and the total's rise (bins 905–934, 30 ms) moves the whole window by 0.3 % (207.0); from the onset (bin 906) the total's rise reads 567 (instantaneous 353), a fitted length 3.2 ms with the depth (2.4 px) 326 — the 30-ms rise is not the release.
- **Every spatial fit over the region drawn** (Kai: "the spatial robust fitting should fit over the roi range if roi is selected"): the frames' free Gaussians, each frame's D·t, the whole window — over all of the region (its mask), the robust weights taking what the model does not describe. Without a region the fits keep their square of 4 widths about the centre (a large frame stays fast). On DF0086 the whole window already covered the region from ~bin 940 (the square outgrew the 20 × 22 px frame); the early frames' fits did not: from Kai's 923 the D·t line reads 180.7 (200.1 cut to the square), from 935 the same 188.0, the σ² model 208.3 (205.8).
- **The whole-window fit's robust rounds run until D and t₀ both rest** (two rounds running; 30 at most), from weights at the D·t line's numbers. 4.10 stopped at the first round that moved D by less than 0.1 %, or after 8: on DF0086 the window 935–989 stopped at a resting place on the way (272), 935–991 after 8 rounds still creeping (198); both rest at 210 and 208, from either start.

Measured on DF0086 (Kai's settings; D in µm²/s; the whole window at rest; every fit over the region):

| window | D·t line, tied | D·t line, free | whole window | σ² model |
| --- | ---: | ---: | ---: | ---: |
| 923–993 (Kai's; 4.10's automatic start; 4.10 read 200.1 / 227 / 237) | 180.7 | 206.6 | 239.7 | 238.2 |
| 939–993 | 191.8 | 193.4 | 204.9 | 195.3 |
| 935–2899 (the end *off*: the model's own end never came) | 280.9 | — | 175.6 | 999 |
| 935–984 (95 %) | 191.0 | — | 212.7 | 218.8 |
| **935–991 (4.11: both ends automatic, 90 %)** | **188.0 ± 5.7** | **197.2** | **207.6** | **208.3** |
| 935–1018 (85 %) | 199.2 | — | 193.8 | 172.7 |
| 935–1030 (80 %) | 198.9 | — | 191.6 | 168.1 |
| 935–1069 (70 %) | 293.9 | — | 193.4 | 260.3 |

From 95 to 90 % the four estimates agree within ±8 % (188–219); past 85 % the σ² model feels the region (−17 %), and at 70 % the line is 50 % high. The whole-window fit does not move the D·t line (the same number with it off). In the window 939–993 the Fit tile holds, tied, 1.41 (bins 939–960) and 1.31 (961–993) of the data's dye — the frames hold less than the law says, which is the amplitude law's warning on this recording (the peaks fall as (D·t)^−1.29, not −1.5: a release off the focal plane, or a geometry not the one chosen); free, 0.95 and 0.90. In the tests (`PSD2DPointSource`): a release 2 µm off a two-photon section, D 40, read in the plane — the tied line 18.8, the free line 39.8, the whole window 12.3 either way (give the depth or fit it for that); in the plane the two lines agree (42.3 and 42.9 through a thin section, 39.9 and 40.8 on a membrane). A pipette that ejects half its dye at once and leaks the rest over 15 frames (a membrane, D 40): the automatic start at bin 23 with or without the whole-window fit (the line 41.2, the whole window 41.5); from bin 10 the whole window reads 22.0 and the line 36.9. One release at once on a membrane (a plateau of the dye in view), faint to bright and five seeds: the start is the rise's rule, and a window typed two bins after the release is not warned of. A membrane seen through a sensor, the sensor not said: 38.9 for 40 from the total's windows (4.10's windows read 51.2 — the baseline over the response's rise); from inside the response 44.2.

**Picking the baseline and the fit window by hand** *(0.2.165 — the end user: "why the original manual pick for baseline and linear fit interval doesn't exist anymore? We need that." The 1-D analyser has its P buttons on the kymograph; this dialog, rebuilt as its own in 0.2.98, had only A and the boxes.)* Beside the *base* boxes and beside the *fit* boxes there is a **P** (the standard range row from 0.2.174: a box on **A** says *auto* after its unit). Press it — the plot's title says which window it waits for — and **drag across the plot** (or, beside a result, across its residuals) from the window's first bin to its last, in either direction: both ends are set (to the bins whose centres are nearest the drag's ends), their **A** go up, and the P is spent. A press without a drag sets nothing. One P at a time. **Before the first Calculate the plot shows the movie's time course** — the mean of each (binned) frame against T, on the very axis the result will have — so the release is the step in it and the windows can be picked before anything is fitted; a click on it shows that bin in the tiles, as a click on a result's point does. The windows the form holds by hand are drawn on it as bands (*base*, *fit*). **Beside a result** the bands are the result's own — what its lines were fitted over — and a window picked or typed since is a **bar along the bottom** of both plots until the next Calculate (the readout says *Calculate again*). Both models; any geometry.

**In the dialog** (point-source model): the plot is **D·t of each frame against T** with its line (blue) and the whole-window fit's line (yellow), the residuals under it are each frame's D·t minus the line, and the **Fit** tile is the model drawn back over the fit window — K · g(q, u) + bg with u on the line, nothing fitted to the frame (with *Amplitude tie* off, each frame's own amplitude), so a frame brighter or dimmer than the law says shows in the Residual tile as it is. The readout — the **Result** box beside the parameters, above the button row *(0.2.175; a line at the bottom of the dialog before)* — is a table with a column per estimate of D: **whole window** first where that fit ran (D ± error and its origin t₀ — the headline from 4.13.0, the steadier wherever the window holds free spreading and the only right one on a filled sphere or through a sensor's response), then the **D·t line (check)** (D ± error, R², frames, the virtual origin t₀) and the **σ² model** (on the same frames); the note leads the same way, and the two point-source estimates disagreeing beyond 15 % and 3 SE are flagged. No number changed with the order: `D_iso` in `_psdiff2d` is still the D·t line's; under it the model, what the fit found or was given (the peaks' own exponent, k′, the PSF σ, the release's depth, the sensor), the release detected, and the warnings, a line each. *Optical section*, *Sphere radius*, *Sphere centre*, *PSF σ*, *focus* and *Release depth* are in the image's units; *thin* (*whole sphere*, *in the plane*) is 0. The *Optical section* is the axial σz; the axial FWHM it is shows beside it (FWHM = 2.355 σz, 4.13.0) — from a measured axial PSF, σz = FWHM / 2.355: a two-photon rig's 1.5–2 µm in z is σz 0.64–0.85 µm. The *Release depth* row (with its *fit*) is shown for a volume and greyed for a projection; the readout gives the depth used — *"the release 2.04 ± 0.003 µm off the focal plane (fitted)"*. The *Sensor response τ* row (with its *fit*) is shown for the point-source model, in every geometry; the readout gives τ used or found — *"the sensor's response τ 5.83 ± 0.12 ms (fitted)"*. *clipped* (censored, left out) is beside *Saturation*. The sphere's row is shown for a sphere only: its centre (A, typed — any value, the frame or beyond it — or picked with P), the PSF σ with *fit*, and *focus*. On a sphere the readout says D is on the sphere's surface, and gives the PSF σ found when it was fitted. A recording whose sphere does not reach the item, or whose radius, centre or release depth the boxes cannot hold, is said rather than clamped. Everything else on the form — the release centre (A, typed, picked, held), Robust fit, the baseline, the region and its mask, missed cells, the saturation level — means what it means for the σ² model and is carried over (the pipette rows above).

**Batch** — `{"units":"physical"}` (the point-source model, a thin section through a volume); `{"geometry":"membrane"}`; `{"geometry":"sphere","sphere_radius":6,"psf_sigma":1.2}` with, when they are known, `"sphere_x":15.3,"sphere_y":16.1`, `"section_sigma":4` and `"focus_z":8`, and `"fit_psf":true` to find the PSF σ (lengths in pixels); `{"units":"physical","section_sigma":2.5,"fit_depth":true}` for a volume whose release may be off the focal plane (`"release_depth":8` to say it); `{"geometry":"membrane","fit_tau":true}` for a release seen through a sensor (`"sensor_tau":6` to say it, ms); `"amplitude_tie":false` for each frame's own amplitude, `"release_ms":3` or `"fit_release":true` for a release over a time, `"end_fraction":0.95` for the window's end nearer the peak (4.11.0); `"clipped":"left out"` to fit as before 4.10.0; `{"mode":"spread"}` for the σ² model; `"support_min":0.8` flags only a frame whose fit saw under 80 % of the spot (4.12.0; 0 never flags). Both modes add `n_cut, D_iso_uncut, D_iso_uncut_se, support_min`, point-source mode `D_spread_uncut` too. The result has the σ² model's columns — in point-source mode `D_iso`, `D_max`, `D_min`, `R2`, `t0_virt`, `n_fit` are **the D·t line's** — and 28 more: `D_tied, D_tied_se, R2_tied, t0_tied, n_tied` (the line again, by name), `D_glob, D_glob_se, t0_glob, x0_glob, y0_glob, chi2_glob` (the whole window), `K, bg`, `p_meas, p_meas_se` (the peaks' exponent; planar), `D_spread, R2_spread` (the σ² model on the same frames), `sphere_x, sphere_y` (the sphere's centre as used) and `psf_sigma, psf_sigma_se` (the PSF σ found, pixels; empty unless `fit_psf`, 4.8.0), `release_depth, release_depth_se` (a volume's release off the focal plane, pixels: found with `fit_depth`, else the one given — 0 read in the plane; empty for a membrane, a sphere or a projection; 4.9.0), `tau, tau_se` (the sensor's response, ms: found with `fit_tau`, else the one given; empty without; 4.10.0), `release, release_se` (the release's length, ms: found with `fit_release` — 0 when the frames cannot tell it — else the one given; empty when instantaneous; 4.11.0), `D_spread_uncut` (the σ² model's line without the cut frames; 4.12.0). `_SvsT` gains `Dt, Dt_se, A_tied` (and, in both modes, `n_missing, missing_share, support_seen`; 4.12.0).

**The sphere's radius, measured by hand** *(increment 85 — the end user: "originally I used radial profile and hw of that profile if image is cytosolic, but if the image is lipophilic we used the size the two edges. I think this is better leave to the end user to manually do it, it is not complicated. Once they decided the size, they can enter the number into the Diffusion fitting")*. The model does not fit the radius: it is typed into *Sphere radius*. Measure it on the structure's own picture — a morphology channel, or the frames before the release — and type the number. **A cytosolic fill** (a dye that fills the spine or the bouton): a Radial Profile (RadialProf) about the structure's centre (`origin: centroid`, or the centre given), and the half width at half maximum of its profile. **A lipophilic dye** (the membrane alone, a ring in the section): a Line Profile through the centre, and half the distance between its two edges (the ring's two peaks). Both read the blurred picture, not the sphere, and a small sphere reads small. Computed on the noise-free picture through the end user's two-photon PSF (0.5 × 1.5 µm FWHM, the focal plane through the centre; `t87r`):

| the radius | 0.35 µm | 0.5 µm | 0.625 µm | 0.75 µm | 1 µm | 1.5 µm | 2.5 µm |
|---|---|---|---|---|---|---|---|
| cytosolic: the half width at half maximum | 0.94 R | 0.84 R | 0.82 R | 0.83 R | 0.86 R | 0.92 R | 0.97 R |
| lipophilic: half the edge-to-edge distance | one spot, no edges | 0.50 R | 0.69 R | 0.77 R | 0.86 R | 0.93 R | 0.97 R |

Divide the reading by the factor before typing it (a spine whose fill reads 0.51 µm is 0.51 / 0.82 = 0.62 µm). The radius goes into D: typed a fifth too large or too small, D is off by 5 to 25 % (above).

**What it does not do.** It does not fit the sphere's radius, nor a sphere's focal-plane height (both must be said; a volume's release depth it fits on request); it fits the PSF σ only when asked, and only with the radius given. Its PSF is a separable Gaussian — a beam read through it costs up to a tenth (above). A sphere's radius must be 0.5 px or more (measured down to 0.6 px). The frame's pixels must be square (the fit is made in pixels; the note warns in either model when they are not — resample first). Event mode (a table of events) has its own model, below, and is not touched by any of this.


**The dialog.** Set the parameters, press **Calculate**, judge the result, then
**Apply** keeps exactly the result you are looking at (or **Close** discards
it). Everything below the buttons is read from that result — the dialog fits
nothing itself. *Since 0.2.164 the four tiles stand two by two, with the bin
slider and the contrast over them (the bin's text on a line of its own under
the slider, so the slider no longer moves when the text changes length) and the
two cuts under them; beside them, from the top: the draw tools and the region
list (four rows high — it scrolls), the Σ(T) plot with its controls at its
side, and the residuals of its lines.* *Since 0.2.165: **Model** and
**Geometry** at the top of the form, a row for the sphere when that is the
geometry, a **P** beside the baseline's boxes and beside the fit's, and — until
the first Calculate — the movie's time course in the plot; see* The point-source
model C(r, t) *and* Picking the baseline and the fit window by hand *above.*

- four frame tiles for the time bin under the **slider** — **Data** (what the
  operation reads), **Subtracted** (baseline removed: what the fits saw),
  **Fit** (the tensor result drawn back as a model) and **Residual** (red =
  data above the model, blue = below). The orange **2σ ellipse** is the fitted
  lines' covariance at that bin, the blue cross the source centre, the green
  dashes the fit box. Scrub the slider to watch the ellipse grow and, when the
  diffusion is anisotropic, elongate along its fast axis. A structured residual
  (a ring, a lobe) at early bins is the puff; at late bins, a boundary.
- **two cuts through the frame on the slider** *(0.2.163)*, under the tiles:
  along X and along Y, **circles = what was fitted** (Subtracted; the Data
  frame before Calculate), **line = the model** (Fit); each point the mean of
  three rows (columns). They go through the fitted centre — or through the
  cursor while it is over a tile, each plot marking where the other cut is. A
  model that follows the circles, bin after bin, is a fit that holds; a model
  wider or narrower than the circles at the late bins is a window that runs
  too long.
- **Contrast** and **each frame** *(0.2.163)*, at the end of the slider's row:
  a gain on the tiles' scale (×¼ … ×32), and each frame on its own scale instead
  of the recording's — so a late frame, where the source has spread and dimmed,
  is a picture and not a black tile. Fit is on Subtracted's scale either way.
  Both are about the pictures only: no number of the fit and no parameter
  depends on them.
- **the cursor** *(0.2.163)*: over a tile, a cross through the same pixel on
  all four, and in the tile's corner the position and the value there —
  `x 10 µm (px 40)`, `y 3 µm (px 12)`, `value 6.3` — in the units of the
  fields they are read for.
- the plot of the three measured covariance components (Σxx, Σyy, Σxy) against
  time with the fitted straight lines over the chosen window (green band; grey =
  baseline). Clean linear growth means a good fit. **Click a point** to show
  its bin in the tiles and the cuts. Its controls stand at its side.
- **the residuals of the lines** *(0.2.164)*, under the plot and on its T axis
  (zoom or pan either, the other follows): each measured Σ minus its line, the
  lines carried on past the window. About 0 with no shape = the lines hold; a
  bend inside the green band = the window runs into the puff (at its start) or
  into a boundary or the noise (at its end). Scaled to the fit window.
- the readout, in the **Result** box beside the parameters *(0.2.175: it was under the plots)*: the tensor's
  column — D_max / D_min / angle, D_iso ± its error, the anisotropy ratio D_min/D_max (1 = isotropic), R², how many
  frames entered the fit and the virtual time origin. It says *"parameters changed since — Calculate again"*
  whenever the form no longer matches the result on screen, and carries the
  operation's own warnings word for word: no baseline window; a principal value
  ≤ 0 (the spot is not spreading); or lines that are not lines (R² < 0.5, or
  fewer than half of the window's frames could be fitted) — usually a box that
  misses the source.

**The release centre** *(0.2.164)*. Each frame's fit finds its own centre,
starting from the frame's intensity centroid; the result reports their median
(the point-source model: the median over the window's first 15 fitted frames —
in a long recording most frames no longer hold the spot, and their centres are
the centres of noise). When that goes wrong — a bright structure pulls the centroid, or the spot is
faint — give the centre: untick **A** beside *Release centre* and type it (in
the image's units, as the cursor's readout gives them), or press **P** and
click the source on any tile. A yellow ring marks it on the four tiles. With
**hold** (ticked by default and by a pick) every frame's Gaussian stays on it; without, the
fits start there and may move by the spot's own width (2 px at least). On A,
the boxes show the centre the result found. Measured on the kit's source
(truth 40 µm²/s): a centre held where the source is reads 40.1; held 3 px
(0.75 µm) off, 39.5; given 3 px off and not held, the fits walk back to the
source and read what they read without it.

**Robust fit** *(0.2.164)*. Each frame's Gaussian is fitted by least squares:
every pixel of the box pulls on it. *Robust fit* refits each frame up to eight
times, each time giving less weight to the pixels the last fit described worst
(Tukey's biweight), so that pixels a Gaussian cannot describe stop pulling.
Measured (truth 40; a pipette at 15 × the baseline that brightens by half when
the dye is pushed out, not masked):

| | D_iso | R² |
|---|---|---|
| as 0.2.163 | 29 (24 – 33) | 0.19 |
| Robust fit alone | 54 (49 – 63) | 0.69 |
| centre held alone | 740 | 0.93 |
| **centre held + Robust fit** | **39.6 (39.3 – 40.0)** | **0.95** |
| the pipette masked (a freehand region), nothing else | 39.6 | 1.00 |

So: beside a bright structure, **mask it** (what the region list is for) or
**hold the centre and tick Robust fit** — one of the two alone is worse than
neither. Held, the plain fit can only widen to reach the pipette; robust but
free, the centre drifts toward it. On a clean spot Robust fit reads what the
plain fit reads (40.1 against 40.1) and takes three times as long (0.3 → 1.0 s
for 52 frames of 64 × 64); beside the pipette, eleven times (0.5 → 5.4 s). On a
movie whose missed cells cannot be told from counts (below) it reads lower
than the plain fit: 36 against 38, for 40. From 4.13.0 the dialog ticks *Robust fit* itself when you put a centre
on hold — a pick on a tile, *A* turned off with *hold* ticked, or *hold* ticked —
and says why in the line beside the buttons; untick it on a clean spot, where
it only costs time. Restoring a recorded step restores what it recorded.
*PSDiffusion's edge and centre weights were tried on the ellipse and are not
offered:* they move a clean spot, a clipped core and a running puff by under
1 %, and beside the pipette they read 15 and 42 ± 7.

**Cells a scan missed** *(0.2.164 — a number that moves)*. A reconstruction of
a sparse scan (ScanReconstruct with the mirror positions) leaves a cell it did
not visit in a frame at 0. Until 0.2.163 this operation read that 0 as a
measurement. It now reads the movie through the missing-sample rule
PSLocalisation has used since 40b: **a 0 on a pixel that is otherwise more than
5 noise SDs above 0 is no sample** — it is dark blue-grey on the Data tile,
enters no fit, and the note counts them. Measured (truth 40; an analog scan at
a baseline of 400 with a third of each frame's cells missed): 70 (38 – 120),
R² 0.38 before; 39.5 (38.5 – 40.8), R² 0.99 through the rule — as good as when
every 0 is known to be a gap. Photon counts keep their zeros (at a few counts
a 0 is a count); so does a movie binned in time unless every frame of the bin
missed the cell.

**The saturation level** *(0.2.164; "auto" from 4.13.0)*. Samples at or above **Saturation** are
left out of every fit, and the note now says how many. (From 4.10.0 the test is
on the raw value, and the point-source model's whole-window fit censors them
by default — *clipped* beside the level; *A clipped peak*, above.) The level is
**auto** by default (4.13.0): the ceiling of the item's storage type — 255 for an
8-bit stack, 65535 for a 16-bit one — and **no level** for a float item (an
average, a reconstruction that sums its cells), photons, or an item of more than
one channel or with a decay axis (a frame is their sum, which no storage ceiling
bounds); 0 is none, and a
level typed is that level (your 64 000, say). The note says the level used
(`saturation 65535 (auto: the storage type's ceiling)`). Until 4.13.0 it was
65535 for every item: an 8-bit stack never clipped, and on a reconstruction that
**sums** the samples of a cell (ScanReconstruct's default `opmode`), which reads
several times 65535 on cells that are not saturated at all, it threw the bright
centre of the spot away. When the data goes past 1.5 × a level, the level is not
this item's ceiling and the readout still warns: raise *Saturation*, set it to
auto, or reconstruct with `opmode: mean`.

**Parameters.** Initial **source size** (only floors the width *seed*),
**saturation**, **temporal bin**, a pre-pulse **baseline** window (subtracted per
pixel and excluded from the fit; estimator mean / median / robust), the
**linear-fit** window (set it to the free-spreading stretch, after the injection
settles and before the spot fades or hits a boundary), a fixed **background**,
**D units** (px² or µm² per second — per time *bin* when the recording has no
frame interval), and **fit loss k′** (a first-order uptake/binding/bleach rate:
the point-source model reads a loss it is not told of as diffusion — a loss of
15 /s read 136 for a true 40, 42.1 with the box ticked — so tick it when the dye
fades; the σ² model's widths are unaffected by it). The **A** toggle on the fit
window shows the window the result used.

**The release is found for you.** With the baseline and the fit start left on
**A**, the operation detects the release from the movie — a significant *rise*
in the frame's mean intensity, or in the mean over a small disk round the most
active spot (which is what carries a dim source in a large frame) — and uses the
bins before it as the baseline and starts the linear fit the rise's own length (two bins at least) after the rise
has completed. The **A** fields then show the windows the result used, the grey
and green bands on the plot show them too, and the readout says
*"release detected at bin k (z …)"*. It does not care how the total intensity
behaves afterwards: a power-law decay (3-D), an exponential decay (loss) and a
plain step (2-D, no loss) are found at the same bin. When the rise is not
significant it stays **silent rather than guess**: the run then has no baseline,
and the readout says *"no release detected … set the baseline window by hand"*.
From 4.11.0 a longer pressure puff is waited out too: the start is after the total intensity stops growing (*The automatic window from the total intensity trace*, above).

> **Close the fit window on faint data.** The release is found far below the
> level at which the *tensor* is still good: on the template movies
> (`sample_data/sim_ps2d_templates/`) every release is found at the exact bin down
> to a 20-count peak, but from a 50-count peak down the late frames are noise and
> a whole-record fit reads R² < 0.5 (warned). Ending the window where the spot is
> still visible brings it back (3-D law, peak 50, no read noise: R² 0.46 → 0.85 →
> 0.94 for an end at bin 59 → 30 → 22). From 4.11.0 both models end the window on A where the total intensity has fallen to `end_fraction` of its rise (not on a sphere; *The automatic window from the total intensity trace*, above); the point-source model also ends it itself (*The end of the window is found for you*, above).

**The region is the fit box.** Draw a rectangle on the frame in the main viewer
(or pick one in the list): only that part of every frame is fitted — it keeps
off-source structure out and is faster. Any other shape also excludes the
samples outside it. The box is drawn on the Data tile before you calculate, so a
box that misses the source is visible at once. The time window is always the
panel's.

**Output.** `…_psdiff2d` — per plane: `D_max, D_min, theta_deg, D_iso, D_iso_se,
t0_virt, R2, DoF` (+ `loss_rate`), the tensor components `Dxx, Dyy, Dxy` and the
fitted lines' intercepts `Sxx0, Syy0, Sxy0`, the source centre `x0, y0`, the
windows used `bl_start, bl_end, fit_start, fit_end`, `n_fit`, the box
`box_x0 … box_y1`, the detected release bin `onset` (−1 = none found, or
detection off / not needed) with its significance `detect_z`, and (4.12.0) `n_cut`,
`D_iso_uncut`, `D_iso_uncut_se`, `support_min` — the frames of the window whose fit saw less
than `support_min` of the spot, the headline's line drawn again without them (point-source
mode adds `D_spread_uncut`, the σ² model's) and the threshold used. `…_SvsT` — the measured
Σxx, Σyy, Σxy and amplitude per bin, and (4.12.0) `n_missing`, how many samples of the frame's
fit window were missing, `missing_share`, the share of the frame's fitted Gaussian that fell
on them, and `support_seen`, the share of the whole Gaussian the fit saw.
`…_sub`, `…_fit`, `…_resid` — the three frame stacks on the input's axes (NaN
outside the box, under a mask, in baseline bins; `_fit` and `_resid` also outside the fit window, 4.11.0). `theta_deg` lies in
(−90°, 90°], from +X towards +Y in pixel coordinates (Y runs down the screen).
Every output's note states the windows, the centre and the region.

**Re-opening.** Alt+double-click any of the five results in the data tree to re-open
this analyser on its parent scan with the settings that produced it; **Apply —
update tree** overwrites in place, **Apply — new** saves a fresh copy. A result
made by 0.2.97 or earlier (two items, no tiles) re-opens too; Apply then saves
the new five-item result beside it.

**Batch.** `PSDiffusion2D` with, e.g.
`{"Tbin":1,"units":"physical","baseline_start":0,"baseline_end":7,"t_start":10,"t_end":40,"roi_x0":8,"roi_x1":41,"roi_y0":8,"roi_y1":41}`.
The operation's help text documents every key. For the point-source model see *Batch* under *The
point-source model C(r, t)*.

**Limits.** Frames smaller than 5 × 5 (or a box that small) are refused. A
frame much smaller than the spot cannot constrain a width — a 5 × 5 movie runs
and returns a meaningless number. At very low counts (spot ≈ 60 counts over a
background of 5, fading to ≈ 2) the free widths of the late, noise-dominated
frames read high: D_iso +9 % on the whole record (+12 % since 37b's automatic fit start), +4.5 % with the window closed
at the point where the spot is still visible — close the window.

### The group's D: the aligned average of a set's trials *(4.15.0, increment 170)*

Kai's ruling of 2026-12-09: a group of trials — puffs repeated on one cell, say —
has two numbers. **Each trial on its own**, then pooled: the op through the trial
set gives each trial its own `_psdiff2d`, and **TrialStats** on that set gives
their mean ± SEM (*Trials*, under the event mode — the same steps). And **the
group's D, D_avg**: the fit of the trials' **aligned average** movie, its SE the
fit's own. The average has the noise of one trial divided by √n, so it holds
where a single faint trial does not; the mean of the per-trial D's says how much
the trials differ. Neither is a joint fit of every trial.

Tick **Group average of the set's trials** (`group_average`) on one member of the
set. Apply then runs the op **once**, on that member — a dialog opened on the set
does not map it through the set while the box is ticked (4.15.3; through it every
trial would fit the same average, and TrialStats would pool one fit as many times).
**In a batch** (4.16.0) a lane that holds the set runs the step once, **on the set
itself**: the results hang under the set, and the clock is the set's first trial in
play — the trial a dialog opened on the set shows, so the dialog's step and the
batch's give the same numbers. A lane that holds the set's trials too (a file lane:
`fimas run` on a session file) passes them on, taken with the set, and says so once
(4.16.2; before, each trial ran the group again on its own clock — four results for
a set of three). A lane that holds one trial and not its set holds no set: the run is
refused with "run it on the set". The op then:

1. takes every enabled member of the set this movie is in and finds each one's
   release onset on its own frames (the first plane, the region given here, one
   frame a bin — the detector `auto_detect` uses);
2. shifts the members by whole frames so that their onsets coincide **on the
   clock of the trial it is run on** (4.15.3; the earliest trial's in 4.15.0):
   the average has that trial's frames and bins — those every trial covers filled
   with the mean of them all, the others left empty (a frame from only some
   trials would mix trials of different strength: the amount would jump there).
   **At `Tbin` > 1 the filled frames are whole bins** (4.16.1): the last bin the
   trials share is filled whole or left empty — a bin is the mean of its measured
   frames, and one holding only its first frames read the transient early (the
   review of 174: D_glob −1.4 % at Tbin 4); the first may hold only its later
   frames when it ends before the release (the baseline, flat);
3. reads each member **as the fit reads a movie** (4.15.3): channels and a decay
   summed, a cell the scan missed left out (*Cells a scan missed*), a lazy view
   (a Flip or a Shift through the set) read through its transform;
4. averages them element by element — a missing sample does not count, and an
   element at or over a member's saturation level (`saturation`; auto = its storage
   type's ceiling; a level typed is on the sum) **in any trial** is left out of the
   average: the mean of the other trials alone would be the dimmer ones' mean,
   biased low (the review of 170 measured −3 % on 16-bit trials at their ceiling,
   −22 % with a level typed). The `clipped` option does not apply to the average,
   a float movie fitted with no level of its own;
5. fits the average as it fits any movie, and keeps it as one more output,
   **`<set>_avg`** (T × Y × X, the summed intensity the fit reads); the five
   results are named after it (`<set>_avg_psdiff2d`, …) and hang under the trial
   it was run on — and under the set and every other trial that went in, so that
   excluding a trial or changing one upstream marks them stale.

The trials are averaged **pixel by pixel on their one grid** (a set's members
share their pixel size and origin — MakeTrialSet refuses another), not re-centred
on each release: a release site that moves between trials blurs the average.
The windows you give (`baseline_*`, `t_start`, `t_end`) are in the bins of the
trial it is run on — the one the dialog shows, so a window picked on its time
course stays where it was picked. Only the frames every trial covers hold the
average, so a window there must reach them: one that misses them is refused with
the shared bins (a baseline picked at the start of a trial whose release came
later than the others' can lie before them — pick it within them, on the average
once there is a result, or leave it automatic), and one that reaches past them is
said in the note. **Windows left to the detector** need the release found on the
average, and that needs three bins before it that every trial covers (4.16.1): the
trial alone has its own frames before the release, the average only the shared
ones, and at a larger `Tbin` they can be fewer — then the run is refused with the
count and the bins (with two the detector found nothing and the fit read its
defaults: the review of 174, D_glob −92 %); give a smaller `Tbin`, or the windows
by hand. **A trial out of date** (a step upstream of it changed, and it has not been
re-derived) is not averaged: the run is refused until it is refreshed, as TrialStats
refuses (4.16.1; a refresh made the result current over it). When that trial is not
among those averaged (no release found in it, say), the clock is the trial whose onset
is earliest, and the note says so. The note opens with the group's paragraph, once: the trials that
went in, each one's shift in frames, the frames they all cover, the missed cells and
the elements left out at the level, and the members left out and why (not an nD
movie — bin photon data to a movie first —, another grid or frame time, or no
release found). Fewer than two members left, or a movie in no set, fails with
the reason. In the dialog the box is live only for a movie in a set; once there is
a result the Data tile shows the average.

How a step takes the set (4.16.0): the operation's schema names `group_average`
and `pool_trials` as the switches that make it consume a trial set itself
(`x_trial_reduce_when`; `trial_mode_for` in `ops/trial_map.h`). A step with either
on is never mapped through a set — a batch lane runs it once on the set, and
`apply_through_set` refuses it with the reason; run on a set with neither on, the
op says to apply it through the set or to tick one.

```
PSDiffusion2D {"group_average":true}            (on one member of the set, or on the set itself)
PSDiffusion2D {}  then  TrialStats {"stats":["mean","sem","n"]}   (through the set: the per-trial D's)
```

## Event mode — the diffusivity of the transmitter from an event table *(3.0.0, increment 41)*

**What it does.** Applied to an **event table** — Eventfinder2D's, or its
PSLocalisation `_psloc` refinement — the same operation is the *consumer* of
the event pipeline: every row is one release, and the effective extracellular
diffusivity D of the transmitter (glutamate seen through iGluSnFR) is
estimated from all of the trial's events at once, together with the release
amount Q and the clearance rate k_u. Through a trial set each trial is fitted
on its own and TrialStats pools them (*Trials*, below). The
question and the answer, in one paragraph, are in the project brief
"Estimating D_glutamate from an iGluSnFR imaging scan of a release event":
the sensor's kinetics are a known, invertible first-order filter, so the
per-pixel fluorescence gives the per-pixel concentration transient, and D
follows from how that transient's timing scales with distance from the site
(t_peak ∝ r²/D) while Q follows from its amplitude — independently. What does
**not** give D is a rise-time fiducial by itself: the rise time across the
bouton is 1/(k_on·C + k_off), i.e. the amplitude profile.

**What it reads.** Not the movie's pixels but the acquisition **samples**
behind them. The movie is resolved to its raw scan through the operation graph
(`ops/scan_movie_samples.h`: the same parameter resolution and gather
ScanReconstruct ran), so every pixel-frame becomes a *cell* with its own time
(frame + within-frame phase — a 3 ms spiral frame is 3 ms of distinct sample
times) and its own **mean position** (a spiral's run through a pixel is an
arc, not the pixel centre: using the centre cost a factor 145 in χ² on
noise-free data and a 5 % bias in D). A **raster** movie is read pixel by
pixel on its raster clock (*Raster movies*, below). A reconstruction whose raw
scan is not in the session falls back to its pixels with the phase item
(ScanReconstruct's **Phase map**) or the frame spread over them.

### Raster movies *(4.0.0, increment 58)*

A frame scan — Kai's Femtonics MESc resonant scans, and any raster — is not
one instant per frame: the pixel clock gives every pixel its own sample time.
Along a line pixels are τp apart (µs); lines are τl apart (63 µs on a
resonant scan, a line each half period of the mirror). The ±1 µm about a
release is crossed by 15–30 lines within 1–2 ms, each a snapshot of the
concentration profile at its own delay — the information the 1 kHz spiral
gave in increment 41, in a scan every rig has.

**What it reads.** The movie the table was found on — the *parent* (Kai:
alignment, when used, precedes the analysis, on a morphology channel;
PSDiffusion2D works on the aligned movie). A loader's item (an acquisition)
or Align's output of one is read on the raster clock
(`ops/raster_samples.h`):

- each pixel is one sample at t = frame start + y·τl + x′·τp + τp/2, x′
  reversed on the odd lines of a bidirectional scan;
- τp, τl and the direction come from the photons (SPC), the file's metainfo
  (B&H HISTInfoExt; Femtonics MESc `ResonantClock` with
  `IsScanUnidirectional`, and `Pixelclock`), else the frame period spread over
  the lines — **flagged** in the note, because it ignores both flybacks and
  the direction; `tau_p_us`, `tau_l_us` and `scan_direction` override them;
- through **Align**: an aligned pixel is its source pixel (Align applies a
  translation as whole pixels), at the source pixel's time, and its content
  is placed by the warp's sub-pixel residual (the fitted sites 1.1–2.3×
  tighter than at the pixel centre, measured); a pixel Align padded in from
  outside the scan is no sample.
  Only Align is resolved — a movie derived any other way is timed on its own
  grid, and the note says so.

**The rules on a raster** (each measured as a failure of 3.x, the survey
§3.1):

| | 3.x | 4.0.0 |
|---|---|---|
| noise | the pixel's own 4–15 baseline frames (at a few photons they tie: σ 2·10⁻⁵, χ² 8·10⁶) | one model per movie, σ² = gain·F + var0 from the frame-to-frame differences (dF_R's and Detrend's sampler), at each pixel's long-run mean |
| baseline | 2 frames at frames ≥ 5 ms — every event dropped | at least 3 at any frame period |
| time resolution | the frame — a resonant raster always read "sensor-limited" | the line period (the regime rule, the onset search, the ring bins); the onset's range stays 1.5 frames |
| rows | every channel's, fitted on UG | the rows found on `channel` |
| a 0 | "no sample" | a count (a reconstruction's zeros are still "no sample") |
| position | origin + (i + ½)·step | origin + i·step — the pixel's centre, the DimDescriptor convention |

**Measured** (synthetic resonant rasters: 32 × 32 px at 0.1 µm, bidirectional
62.5 µs lines, a 0.5 ms frame flyback, iGluSnFR3, 25 photons at baseline, 6
releases; 8 seeds): D 0.92–1.13 × the truth (median 0.99), the fitter's SE
2.1–3.0 % (the seed-to-seed scatter is ~2.7× that), regime 0 on every seed.
The frame as the resolution (3.x) reads "sensor-limited" on every seed. Kai's
chain end to end (Align ecc on UR → Eventfinder2D → PSLocalisation → this
op on the aligned movie; 48 × 48 px, drift 2.5 / −2 px, 8 releases, 3 seeds):
0.85–0.98 ×. The raw movie with its own times gives the same D within the
scatter (every event's site is fitted; drift within one event's 60 ms is
~0.01 µm): alignment is what the finder and PSLocalisation need.

**What a raster cannot give (yet).** A galvo raster of 25–50 ms frames
samples each event at one or two moments: the finder misses half the
releases, and the fit needs a line-resolved onset seed. Deferred until such
data exist (Kai: MESc resonant now; sCMOS later — a rolling shutter is the
same line clock with τp = 0, a global shutter puts every pixel at the frame
time).

**The model** (`core/include/fimas/math/release_diffusion.h`). Q molecules
released at the site at t₀ as a top-hat of `source_ms` (the cleft empties over
0.1–1 ms) into a medium of diffusivity D (a 2 × 2 in-plane tensor) with
first-order clearance k_u, in d = 3 (extracellular volume fraction α, the
sensor on the membrane at the release plane) or d = 2 (a sheet):
C(Δ, τ) = Q/α · G(Δ, τ). The sensor: dB/dt = k_obs(C)(1 − B) − k_off·B with
k_obs = k_on·C/(1 + k_on·C/k_max) — the on-step cap the stopped-flow measures,
in one line — and F = F₀(1 + (R − 1)·B). The ODE is integrated per pixel with
the exponential integrator on a fine grid (0.05 ms over the first 2 ms, then
0.2 ms); each cell reads B at its own time. In the fine steps the step's
driver is the step's MEAN k_obs (three Gauss–Legendre points), not k_obs of
the step's mean C: k_obs saturates, so it is concave in C, and near the site,
where C changes by orders of magnitude within a step, k_obs of the mean C
binds too fast and the fit answered with a larger D (+7 % noise-free at
0.05 ms; the mean k_obs gives the 10× finer step's answer at the 0.05 ms
cost — §3.6 increment 58a). The fit is one bounded LM over
every cell of every event and trial: D (Cholesky-parametrised, so ≥ 0), Q
(shared: one bouton, one stimulus) and k_u shared; each event its own onset
and site, seeded from the row; F₀ and the noise per pixel per event from its
baseline frames (since 4.2.0 the quiet ones, F₀ fitted: *The baseline F0*,
below; a raster's noise one model per movie) — before 4.2 from the
pre-onset cells. The Jacobian is block-sparse (a per-event column touches that
event's cells only), so a 20-event fit costs ~10 model evaluations per
iteration.

**`method`.** `kinetic` (the estimator, above) or `tensor`: the same cloud
read by a linear memoryless sensor, F = F₀ + κ·C — PSDiffusion 1-D's stage-E
global x–t fit generalised to a tensor and per-sample times. Valid only where
C ≪ K_d and the sensor's memory is short; the site's first pass and pixels
above B ≈ 0.25 leave the fit. On a linear read it recovers an anisotropic
tensor to 1–2 %; on iGluSnFR data use `kinetic`.

**Sensor presets** (`sensor`; brief §3, stopped-flow at 20–22 °C — k_off has a
Q10 of 2–3): `iGluSnFR3` (v857: k_off 71 s⁻¹, k_on 4.4·10⁶ M⁻¹s⁻¹ = 71 /
16.3 µM on cells, on-step cap 1399 s⁻¹), `iGlu3Fast` (340, 2.1·10⁶, 832),
`v82` (k_off was not published as a number — enter it; K_d 4.5 µM on cells),
`custom`. **R** (F_sat/F_apo) is a per-preparation calibration (a saturating
puff); the presets carry 5 as a placeholder. The 150920 recordings decay at
31 ms at every radius — the effective k_off on the membrane there is ~32 s⁻¹,
not 71 (the in vivo 29 ms of the iGluSnFR4 preprint): read the tail off
`_tau_vs_r` and enter it.

**Outputs.**

| item | what |
|---|---|
| `<table>_psdiff2d` | Dxx, Dyy, Dxy ± SE, D_max, D_min, angle, D_iso ± SE (**µm²/s**), Q ± SE (molecules), k_u (1/ms), κ (tensor), χ²_red, n_events, n_trials, n_cells, n_sat_cells, **regime**, sat_frac, tau_off_ms, tau_ring_med_ms, dchi2_x2, dchi2_half, iters; (4.1.0) **n_check**, **D_iso_unflagged** ± SE and regime_unflagged — the per-event check, below; (4.3.0) **quality** (a sum of bits, 0 = nothing to note), **D_rel_se**, **D_shift_flagged** (in SE), **n_held**, **converged** — see *Quality*; (4.4.0) **n_trains**, **n_pulses**; (4.16.1) **n_pooled** — how many fits D_iso is the mean of (one fit: 1 when its D holds, else 0; with sites, the sites pooled) |
| `<table>_events` | per event: trial, row, the fitted onset and site ± SE, Q, (4.1.0) its **own amount** `Q_own` ± `Q_own_se` and `check`, χ²_red, cells — beside the seeds it started from; (4.3.0) **held** (onset and site kept at the seed: no amount of its own, or the site at its bound), **site_move_um** (how far the fit moved the site) and **t0_move_ms** (fitted onset − seed); (4.4.0) **train** (the event index of its train's first pulse; −1 a single event), **pulse** (1, 2, …) and **Q_rel_first** (its Q over the train's first pulse's) |
| `<table>_rkymo` | the **radial kymograph**: pooled ΔF/F₀ over every event as r (from each event's fitted site) × τ (from its fitted onset) × {data, model, n} — the picture in which the wavefront's tilt is visible; (4.4.0) its second axis is the **event**: 0 every event pooled, k the table's event k − 1 alone; a train's cell is read from its latest pulse at or before it |
| `<table>_ekymo` | (4.4.0) the **event × τ** kymograph: one row per event, ΔF/F₀ within 1.5 pixels of its own fitted site from its own onset × {data, model, n} |
| `<table>_arrival` | the arrival-time surface t_peak(x, y): the model's, and the data's from the inverted concentration |
| `<table>_C` | the inferred concentration C(x, y, τ) from the pooled ΔF/F₀ through the sensor inversion (noisy: a diagnostic) beside the model's |
| `<table>_tau_vs_r` | the pooled tail decay τ ± SE per ring |

**The regime** (`regime`; D is NaN in 1–4): **0** ok · **1 sensor-limited** —
every ring's tail decays at 1/k_off (three in four rings within −35 % / +50 % of the
median, the median within 0.7–1.4 × 1/k_off) *and* the rise does not determine
D (the frame is longer than 3× the model's own arrival time at 1 µm, or a
second solution exists, or the fit did not converge) · **2 not determined** —
the fit did not converge in `max_iter`, D at a bound, SE ≥ D, or a second
solution within χ² + 4 whose D differs by more than 30 % · **3 saturated** —
90 % of the pixels at the sensor's ceiling · **4** failed. A tail that is the
sensor's at every ring but a rise that *does* decide D is a note, not a
refusal: the tail then carries no clearance information and D comes from the
rise. A D above 1 µm²/ms (free glutamate: ~0.76 µm²/ms at 37 °C) earns a
warning: a sensor or timing parameter is off, not the transmitter.

**What bounds D, measured** (`tests/core/test_psdiffusion2d_event.cpp` against
`fixtures41.h`, an *independent* forward model: its own concentration formula,
a 0.005 ms Euler grid, point samples, no blur, along a real spiral geometry):

- 1 kHz frames, iGlu3Fast, per-sample noise 100–300 on F₀ 1500, 4–8 events:
  D within 1–2 SE; Q and k_u too; onsets to < 0.6 ms, sites to < 0.15 µm.
  Over seven seeds at noise 300 the median D is 10–15 % low and the local SE
  understates the seed-to-seed scatter about 2×.
- **The onset landscape is periodic in the frame.** A pixel is read once per
  frame, so at coarse frames a solution with every onset a fraction of a frame
  early and D low fits *as well as the truth* (3 ms frames: D 40 % low, χ²
  identical, a 7 % local SE). `profile_D` restarts the fit with D at 2× and ½×,
  each onset re-found by a line search at that D; the best χ² is the answer and
  a second solution within χ² + 4 is reported as *not determined*.
- A saturated centre (Q 5·10⁶): 11 % of the pixels reach the sensor's ceiling,
  the model finds them, they leave the fit, D from the outer pixels to 0.2 %.
- A sensor-limited tail (k_off 20 s⁻¹, clearance 0.5 ms): at 1 kHz the rise
  still gives D to 3 %; at 3 ms frames it gave a confident wrong D (+50 %, 6 %
  SE) — which is what regime 1 now refuses.
- Mutants: k_off/5 moves D by more than 20 %; the phase thrown away (every
  cell at its frame start) moves D by 14 % at the *same* χ² — a systematic the
  data cannot expose, which is why the phase comes from the resolver by
  construction.
- **The reconstruction's pixel (spirals; increment 58).** A cell is the mean of
  a pixel's samples within a frame — an arc of 0.1–0.3 ms — and the model is
  evaluated once, at their mean time and position. The sensor is nonlinear, so
  near the site the mean of the responses is not the response at the mean.
  Noise-free (D 0.3 µm²/ms, 1 ms frames, iGluSnFR3 / iGlu3Fast, after 58a's
  ODE step): 0.125 µm pixels **1.01×**, 0.25 µm **1.07×**, 0.5 µm **1.4–1.5×**.
  The scale that matters is presumably the cloud's spread within one frame,
  √(4·D·T) (1.1 µm here: pixel / spread 0.11 → 1 %, 0.23 → 7 %, 0.45 → 40 %);
  other D and frame times are not measured. The reconstruction's spatial and
  temporal steps are the user's choice (Kai: 0.1–5 µm, set by the diffusion
  speed and the field of view) — choose the pixel small against that spread.
  A raster movie is not affected: each of its pixels is one sample.

**On the 150920 crops** (Df0086–Df0089, 3 ms frames, 458 samples per sweep,
0.25 µm, 15 events over 4 trials, 9463 cells): the finder finds 4 / 3 / 4 / 4
events on the train and PSLocalisation places all 15; per trial the fit does
not converge in 200 iterations (D wandering 60–360 µm²/s between trials — the
bouton-scale degeneracy of brief §4.2, reported as regime 2); pooled, every
ring decays at 31 ms (the sensor's effective 1/k_off, not the stopped-flow
14 ms) and the 3 ms frame does not resolve a 0.1 ms arrival — **regime 1,
sensor-limited, D not determined** — the honest answer for 3 ms data. A 1 kHz
recording is the next thing to try.

### Which events, and the per-event check *(4.1.0, increment 59)*

**The rows it fits.** On a `_psloc` table (PSLocalisation's event mode) the
op fits the **confirmed** rows (`localised_only`, on by default): the table's
`confirmed` column, which PSLocalisation writes from the ticks in its event
dialog (Kai, 2026-09-29: "we need some manual inspection to automatic process
and identifications"). Without a review — a command-line run, or ticks left as
they start — `confirmed` is the localised rows (`fit_ok`), as before. A table
made before 0.2.141 has no such column, and `fit_ok` decides. So the way to
take an event out of the diffusion fit is to untick it in PSLocalisation's
event dialog (with its whole-recording view of every event) and Apply.

**The per-event check** (Kai: "per-event check is better"; "in command-line
runs, we cannot review, so the user will only judge from the end results").
The joint fit gives every event the bouton's shared amount Q, so an event that
is not a release does not show in Q — but it pulls the answer. After the fit,
each event's **own amount** is refitted on its own cells with everything else
held (`Q_own` ± `Q_own_se` in `_events`), and an event is **flagged**
(`check`) when its own amount is **under 3 SE** (no release of its own; bit 1) or
**under half the shared Q** (bit 2) — and, since 4.3.0, when its site ran to
its bound (bit 4; *A site at its bound*, below). Measured:

| | releases | rows with no release |
|---|---|---|
| rasters (Kai's chain, R / RK / R at criterion 5; 13 movies) | 104 events: 0.94–1.12 × the shared Q, ≥ 45 SE — none flagged | 7 localised non-releases: 0.00–0.06 × (≤ 2.2 SE), one at 0.24 × (11 SE, on a neighbour's tail) — all flagged |
| spiral fixture (iGlu3Fast, 1 kHz, 4 releases + one row at a time with no release, 8 seeds) | 1.22–1.47 × (the shared Q is pulled down by the empty row), ≥ 29 SE | 0.000–0.021 ×, ≤ 1.1 SE |

What one such row does to D: on the spiral fixture D 0.34–0.49 µm²/ms for a
truth of 0.30 (without it 0.28–0.35); on the rasters it moved D by −1 % to
+17 %, and on one movie turned a D of 296 ± 11 µm²/s into *not determined*.

With `check_refit` on (the default), when anything is flagged the op **fits
again without the flagged events** and reports that D beside the main one —
`D_iso_unflagged` ± SE and its regime in `_psdiff2d`, and the note: *"CHECK 1
event(s): #5 (trial 1) 0.00 +- 0.02 x - no amount of its own. Without them:
D_iso 331 +- 15 um2/s. Releases? If not, untick them in PSLocalisation's event
dialog and run again."* The main D is always the fit of every confirmed row:
nothing is dropped behind your back — a real but small release (a partial
release, a neighbouring bouton) is flagged too, and only you can tell. The
dialog's result shows the flagged count and the second D in amber, and the
events list an **own Q** column (orange when flagged). `n_check` pools through
TrialStats like any other column, so a batch shows at the end how many events
each trial had to check. One more fit, and only when something is flagged.

**Checking the flags afterwards** (59b — Kai: "in command line mode, we
cannot stop for review, we should flag it and leave the user to check through
it, and decide which ones to add to a new group"). Open PSLocalisation's event
dialog on the `_psloc` table (or its set) the op ran on: it reads this check
back — an **own Q** column, orange bands in the whole recording, **Flagged
only** to list just those. Nothing is unticked for you. Untick the events that
are not releases and Apply (a new `_psloc`), then run PSDiffusion2D on it; or
**New group** to save the confirmed events as items grouped in a set of their
own, for EventStats and TrialStats.

### The baseline F0 *(4.2.0, increment 59b)*

Kai (2026-09-29): "investigate the effect of noise and how to mitigate it".
The model is F = F0·(1 + (R − 1)·B): every pixel's F0 is its own scale, so an
error in it is a signal the fit must explain — and it is the same error on
every cell of that pixel, so it never averages out. To 4.1 each pixel's F0
was the mean of the few frames just before the onset (`pre_ms`: 5 frames at
2.5 ms), held: at 5 photons per pixel that is F0 ± 16 %.

**Measured** — a still resonant raster (32 × 32, 0.1 µm, 2.5 ms frames),
iGluSnFR3, 6 releases ~110 ms apart, the table's own frame onsets and sites
0.1 µm off, truth D 0.3 µm²/ms and k_u 0.10 /ms, 6 seeds; paired = each seed
against the same movie fitted with the TRUE F0 held:

| F0 | 5 photons: D (× truth) | paired | k_u | χ²_red | 10 photons: paired | 25 photons: paired |
|---|---|---|---|---|---|---|
| pre frames, held (≤ 4.1) | 1.15 ± 0.13 | +0.15 ± 0.12 | 0.20–0.41 | 1.36 | +0.05 ± 0.05 (k_u 0.13–0.19) | +0.01 ± 0.05 (k_u 0.11–0.14, χ² 1.37) |
| pre frames, fitted | 0.99 ± 0.09 | −0.01 ± 0.06 | 0.07–0.15 | 1.10 | −0.02 ± 0.02 | +0.00 ± 0.03 |
| quiet frames, held | 1.06 ± 0.11 | +0.06 ± 0.11 | 0.07–0.15 | 1.15 | +0.03 ± 0.04 | −0.00 ± 0.02 |
| **quiet frames, fitted (4.2 default)** | **1.03 ± 0.08** | **+0.03 ± 0.07** | 0.06–0.14 | 1.11 | +0.01 ± 0.03 | −0.00 ± 0.02 |
| the true F0, held | 1.00 ± 0.08 | — | 0.07–0.13 | 1.12 | — | — |

Three changes, each its own key:

- **`f0_window_ms` (250): the quiet frames.** F0 from the pixel's frames within
  ± 250 ms of the onset, every row of the table having its transient left
  out (onset − 2 frames … onset + post_ms + 3/k_off, the sensor's tail; fitted
  or not). Here ~50 frames: F0 ± 5 %. A pixel with fewer than twice its pre
  frames of quiet ones (a dense train) keeps its pre frames. They cut the SE
  of D: 0.060 × the truth against 0.072 from the pre frames at 5 photons,
  0.039 against 0.050 at 10.
- **`f0_fit` (on): the F0 fitted.** Each pixel's F0 in each event is a
  parameter of the fit — the model is linear in it, so its best value for the
  current D, k_u, onset and site is closed-form — with the baseline's estimate
  as a Gaussian prior of SE σ/√(its frames). The likelihood is then that of
  the baseline frames and the event's cells together. This is what removes
  the bias (even from the 5 pre frames) and brings k_u and χ² back to the
  truth's. One prior residual per pixel and event; χ²_red counts the cells'
  degrees of freedom (each prior comes with its own F0).
- **`f0_trend` (on): a bleaching baseline.** Bleaching scales the whole
  baseline, so the event's box shares ONE relative rate, F0(t) =
  F0·exp(r·(t − t_on)), pooled over its pixels' quiet frames (each weighted by
  its precision), used when it is 3 SE from zero (without bleaching: 1 event
  of 48), its slope followed through the event (a flat F0 hands the fall to
  the clearance).

| 700 ms bleach, quiet frames | F0 | F0 at the onset | D, paired with the true F0 and slope held | k_u (truth 0.10) |
|---|---|---|---|---|
| one pooled rate, exponential (4.2) | fitted | +0.3 % | +0.01 ± 0.06 (25 photons: −0.01 ± 0.01) | 0.09–0.15 (25 photons: 0.08–0.12) |
| one pooled rate, a straight line | fitted | +1.7 % (the curve over ± 250 ms) | +0.01 ± 0.08 | 0.15–0.19 |
| a line per pixel where its own slope was 3 SE | held | +8 % | +0.46 ± 0.36 | 0.70–1.79 |
| flat | held | +11 % | +0.33 ± 0.15 | 1.5–2.0 |

(5 photons unless stated; the true F0 and slope held gave k_u 0.09–0.14.)

**Kai's chain** (Align → Eventfinder2D → PSLocalisation → PSDiffusion2D on
the survey's R rasters: drift, texture, calcium in UR, 3.5 ms frames; 8
releases, all found, none false):

| | 5 photons (4 seeds): 4.1 | 4.2 | 25 photons (2 seeds): 4.1 | 4.2 |
|---|---|---|---|---|
| the chain's rows | 0.83 ± 0.13 × | 0.90 ± 0.07 × | 0.87 × | 0.91 × |
| oracle rows (the true onsets and sites) | 0.82 ± 0.10 × | 0.89 ± 0.05 × | 0.89 × | 0.90 × |

So the 0.68–0.73 × seen at 5 photons in increment 59 was the baseline. What
is left — about −10 %, at 5 and at 25 photons, with the oracle rows too —
belongs to this scene, not to the noise: it is the specimen moving over a
baseline with structure (4.3.0, *A moving specimen* below; `f0_motion`).

**What is left.**
- Quiet frames just after a transient still carry its last percent: at the
  site F0 read +0.7 % on average at 5 photons (far from it +0.1 %), which is
  the +0.03 above. Leaving 6/k_off out instead took it to +0.1 % and D to
  +0.015 ± 0.056, but in this train of releases half the events then had too
  few quiet frames — no trend under bleaching (D +0.07 ± 0.07, k_u up to
  0.20). Kept at 3/k_off; since 4.3.0 it is the key `f0_tail`.
- A train so dense that the ± 250 ms around an onset hold too few quiet
  frames: to 4.2 the pre frames, fitted — which in a train every ~50 ms carry
  the last event's tail (D 1.3 ×). Since 4.3.0 the window widens instead
  (*Dense trains* below).
- A baseline with structure (the sensor's density following the bouton, 0.4 ×
  off it; 6 seeds at 5 photons): +0.10 ± 0.14 paired (6/k_off: +0.05 ± 0.10); the scatter of
  D itself is ± 0.2 there, with the true F0 too.
- The spiral fixture (iGlu3Fast at 1 kHz, 4 releases, 8 seeds): D's mean is
  unchanged (1.07 × with 4.1 and with 4.2), χ²_red 1.30 → 1.06; the spread
  from seed to seed 0.07 → 0.10 × (not significant over 8 seeds).

The 4.1 rule is `f0_window_ms` 0 with `f0_fit` off. The note says where F0
came from: *"F0: each pixel's quiet frames within +-250 ms of the onset (50 per
pixel-event, every event's transient left out; a falling or rising baseline
(one relative rate per event, 3 SE) in 6 of 6 events, followed through the
event), then FITTED with the rest (the estimate its prior)."*

### Quality, speed, dense trains and a moving specimen *(4.3.0, increment 59c)*

Kai (2026-09-30): "1. batch processing shouldn't stop. It is designed to
complete without further instructions. 2. we should attach some quantity to
mark the quality of the estimate for the user to select later. hence, it
makes better sense to flag them. 3. investigate please [the R scene's −10 %]
4. test options and find out the best options [the fit's time] 5. yes. This
is needed when we have high frequency events [the tail as a key]."

**Nothing stops.** A batch, a command-line run and the dialog run to the end;
nothing is dropped or unticked. What needs a look is recorded, as numbers, in
the result.

**Quality.** Every `_psdiff2d` carries `quality`, a sum of bits (0 = nothing
to note), and the numbers behind each bit:

| bit | set when | column |
|---|---|---|
| 1 | the per-event check flagged events | `n_check` |
| 2 | … and the fit without them moves D by more than 2 of its SE | `D_shift_flagged` (in the second fit's SE, signed) |
| 4 | D's SE is over `quality_rel_se` × D (0.25) | `D_rel_se` |
| 8 | χ²_red is over `quality_chi2` (1.2) × `chi2_expect` — the χ²_red a model with no error gives on this data (4.5.0, below): the model does not fit the data to their noise | `chi2_red`, `chi2_expect` |
| 16 | D not determined (`regime` ≠ 0: sensor-limited, a second solution, not converged, saturated, failed) | `regime`, `converged` |

The thresholds are measured: χ²_red was 1.05–1.16 wherever the model and the
baseline were right (5–25 photons, rasters and spirals, the true F0 too — the
noise model's own ~1.1), and 1.30–1.37 with the baseline held from the 5 pre
frames, the fits whose D and k_u were off; D's relative SE was 0.025–0.035 at
25 photons and 0.06–0.07 at 5. `_events` adds, per event, `held` (below),
`site_move_um` (how far its site moved from the seed) and `t0_move_ms`
(fitted onset − seed).

**`chi2_expect` (4.5.0, increment 62 — Kai: "fit quality is good to have").**
A correct fit's χ²_red is not 1 where there is signal: the cells are weighted
by their pixel's baseline noise, and the noise grows with the signal, so a
model with NO error reads over 1 wherever the model is bright — a stimulated
train at 50 / 100 / 150 Hz 1.20 / 1.32 / 1.39, which an absolute bound of 1.3
flagged. `chi2_expect` is that perfect model's χ²_red on the fit's own cells:
each cell's variance at its fitted model over the variance its weight assumed
— a raster's noise model (σ² = gain·F + var0, each pixel's σ at its long-run
mean) evaluated at the model, or on a spiral the pixel's measured σ² scaled
by F_model / F₀ — per degree of freedom (the same as χ²_red's; the samples
averaged into a cell scale both and drop out). `_events` carries each
event's (a train's pulses share their block's). Bit 8 reads χ²_red against
`quality_chi2` × it, with `quality_chi2` now 1.2. Measured (m62hf, 3 trains
of 5, 25 photons, 4 draws): χ²_red / `chi2_expect` 0.99–1.00 at 20 Hz
(1.09 / 1.09), 0.99–1.00 at 50 Hz (1.20 / 1.21), 0.985–0.994 at 100 Hz
(1.32 / 1.33), 0.99–1.01 at 150 Hz (1.39 / 1.39) — nothing flagged; the
held pre-frame baseline at 5 photons still is (χ² 1.32–1.37 against an
expectation of 1.08: 1.22–1.27 ×; the fitted baseline 1.08–1.11 against
1.11–1.12). An expectation under 1 never lowers the bar.

**Selecting by quality.** A batch maps the op over a trial set, so every
trial has its own `_psdiff2d` and its own `quality`; TrialStats pools the
column like any other, so the pooled result says how many trials had which
bit. **Leaving trials out by their quality** (59d; Kai: "some automation is
good. the user can modify after, but saves time"): EditTrialSet's
`exclude_where` on the `_psdiff2d` set, before TrialStats —

```
PSDiffusion2D {"sensor":"iGluSnFR3","channel":0,"box_um":1}
EditTrialSet  {"set_regex":"_psdiff2d","exclude_where":[{"param":"quality","bits":28}]}
TrialStats    {"stats":["mean","sem","n"]}
```

— excludes the trials whose D's SE is over 25 %, whose χ²_red is over
`quality_chi2` (1.2) × `chi2_expect` or
whose D was not determined (4 + 8 + 16); the step prints which and why. In the
viewer: right-click the set → **Exclude trials by a rule…** (it starts from
`quality`, bits 28, and previews which trials go). Bits 1 and 2 say "read
`D_iso_unflagged`" rather than "leave the trial out". Every exclusion is the
set's own flag — include any trial again in the tree. An event the check
flagged is left for you in PSLocalisation's event dialog (*Checking the flags
afterwards*, above). See the Trial sets manual for the other tests (above,
below, not a number).

**Empty events are held** (`hold_empty_events`, on). A row that is not a
release still gets the bouton's shared amount Q in the joint fit, and the fit
then moves that phantom release to wherever it harms least: out of the data,
down a long, nearly flat valley — slow, and on one chain movie never finished.
Before the fit, and again after 30 iterations if the fit has not converged by
then, each event's own amount is measured (as in the per-event check); an
event under 3 SE of it keeps its seed onset and site. The fit then reads it
as "a release there", the check flags it, and `D_iso_unflagged` is the fit
without it. `held` in `_events`, `n_held` in `_psdiff2d`.

**A site at its bound** (check bit 4). A row on a neighbour's tail can keep
part of the neighbour's amount by walking its site away from where the table
put it: on Kai's chain (RK, seed 1) such a row went to the corner of its 1 µm
bound and kept 0.50 × the shared Q at 21 SE — its amount did not flag it —
and the fit took 141 iterations with D 321 µm²/s, nothing flagged.
Every release of the chain (72, over 13 movies) moved at most 0.1 µm. So at
the 30-iteration check an event whose site is at its bound is held at its
seed too, and the per-event check flags every event whose site ran to its
bound (held for it, or found there at the end) whatever its amount:
the same movie took 37 iterations, the row held and flagged (0.03 × the
shared Q at its seed), `D_iso_unflagged` 294 ± 4 µm²/s and quality 3 — the
main D 331, the row held where the table put it pulling more (the table
below). A release whose row is 0.6 µm off with the site allowed 0.25 µm (the
test's scene, 9 seeds): flagged every time, held in 8 (the fits that had not
converged by 30 iterations), no other release at its bound; with the bound at
1 µm nothing is flagged.

The options tried for the fit's time (Kai's item 4), on gui59's scene (a
structured baseline, 25 photons, 6 releases and one row with no release, 99 k
cells; 2 cores):

| option | LM iterations | time | D (µm²/ms) |
|---|---|---|---|
| without the empty row | 7 | 23 s | 0.311 |
| every onset and site free: 4.2's core / 4.3's baseline (`hold_empty_events` off) | 157 / 203 (the cap, not converged) | 438 s (1 thread) / 304 s | 0.37 / 0.39 |
| the site's bound tightened, 0.5 / 0.3 µm | 81 / 109 | — | 0.32 / 0.34 (D follows the bound) |
| a looser LM stop | rejected: the crawl ended in a Δχ² of 740 | | |
| **empty events held (4.3)** | **14** | **37 s** | 0.41 (the check's second fit, without the row: 0.311, as the first line) |

With a row that is not a release the main D is wrong either way — that row
is what the check is for — and held, the phantom stays where the row put it,
so it pulls more than when it was free to escape. What holding buys is the
time, a fit that finishes, and a check that works. The spiral fixture (8
seeds, one empty row each): iterations 17–67 → 16–23, all 8 empty rows held
and no release; the main D 1.38 × the truth free, 1.46 × held;
`D_iso_unflagged` identical (1.07 ×). Kai's chain, every movie with a false
row (25 photons; D in µm²/s):

| movie | 4.1: all rows / reviewed | 4.3: iterations | main D | `D_iso_unflagged` | quality |
|---|---|---|---|---|---|
| R 3 | 268 / 259 | 14 | 275 | 292 ± 9 | 1 |
| R criterion 5, seed 5 | *not determined* / 296 | 12 (with the site only held: the cap, *not determined*) | 331 | 316 ± 9 | 1 |
| … seed 7 | 306 / 262 | 46 (166 with the site only held) | 211 | 281 ± 10 | 3 |
| … seed 10 | 260 / 257 | 32 | 356 | 273 ± 8 | 3 |
| RK 1 | 295 / 292 | 37 (141 without the bound rule, not flagged) | 331 | 294 ± 4 | 3 |
| RK 3 (two false rows) | 294 / 304 | 39 | 348 | 302 ± 4 | 3 |

(4.1 had the held pre-frame baseline, so its columns differ by that too.)
Every false row was held and flagged, no release was; the main D moved by
−25 … +31 % against the fit without the row, and bit 2 marks each move over
2 SE. Read `D_iso_unflagged` when quality has bit 1.

**Threads.** The events of a fit are independent given D, Q and k_u, so each
evaluation, the Jacobian's per-event columns, the onset search and the
per-event check run over the events on every core (`reldiff::FitOptions::threads`,
0 = all). The answer is bit-identical to one thread; 2 cores: 45 s → 23 s.

**Dense trains** (`f0_tail`, and the window widening). Each table row's
transient is left out of the baseline from onset − 2 frames to post_ms +
`f0_tail`/k_off (3 = 42 ms with iGluSnFR3). In a train every 50 ms (6
releases, 6 seeds; D paired with the same movie fitted with the true F0; the
window widened where needed, below):

| baseline | 25 photons: D (× truth), paired | 5 photons: paired |
|---|---|---|
| pre frames, fitted | +0.32 ± 0.11 | +0.36 ± 0.12 |
| quiet frames, `f0_tail` 0 | +0.43 ± 0.12 | +0.57 ± 0.22 |
| quiet frames, `f0_tail` 1 | +0.04 ± 0.03 | +0.11 ± 0.13 |
| quiet frames, `f0_tail` 3 (default) | +0.01 ± 0.02 | +0.07 ± 0.09 |

Shorten `f0_tail` when events come so close together that the frames between
them would all be left out; lengthen it for large, sparse transients (6: the
site's baseline +0.1 % instead of +0.7 % at 5 photons).

When the ± `f0_window_ms` around an onset hold fewer than max(2 × the pre
frames, 20) quiet frames, **the window doubles** until they are there (or it
covers the recording). A train of 16 releases every 50 ms (3 seeds, 25
photons): the pre frames carry the last event's tail (F0 +4 %, +10 % at the
site; D 1.32 ×, paired +0.35); 4.2's ± 250 ms, +0.18; widened (to ~745 ms,
12 of the 16 events), F0 +0.04 % (−0.4 % at the site) and D **+0.003 ±
0.008**. A sparse train is unchanged (−0.002 ± 0.020, 6 seeds). At 5 photons a long dense train is
still hard: +0.12 ± 0.10 (the true F0 held, 0.99 ×) — open. The note says how
many events widened, and to how far on average.

**Stimulated trains** — pulses closer than one window — were not modelled
before 4.4.0 (59d measured D 0.12–0.37 × from 50 Hz up): see *Stimulated
trains and the kymographs* below.

**A moving specimen** (`f0_motion`, off). The R scene's −10 % (*Kai's chain*,
above), taken apart one factor at a time with the oracle rows (25 photons, 3
seeds; the seed scatter is ~0.07, so the decisive runs are noise-free):

| scene (noise-free; seeds 1 / 2) | D (× truth) | χ²_red |
|---|---|---|
| R: drift + a 0.03 µm wobble, the sensor's density following the bouton, Align | 0.92 / 0.96 | 65 / 41 |
| the same, the specimen still | 1.01 / 1.01 | 0.004 |
| no drift | 1.01 / 1.01 | 0.02 / 0.01 |
| no structured baseline | 1.01 / 1.01 | 0.4 / 0.2 |
| not aligned (the raw movie) | 0.99 / 0.97 | 36 / 29 |
| … with the true baseline moved with the specimen (an oracle) | 1.01 / 1.01 | 0.09 / 0.08 |
| the pre frames for F0 (`f0_window_ms` 0), fitted | 0.99 / 1.00 | 21 / 15 |
| no bleach trend | 0.92 / 0.96 (as R) | 65 / 41 |
| a ± 50 or ± 100 ms window (seed 1) | 0.93 (the window widens anyway) | 63 |
| **`f0_motion` on** | **1.03 / 1.02** | **5 / 3** |

(The still specimen's 1.01 is this scene's own small systematic, the
reference for the rest.)

It is not noise, the calcium channel or the texture: it is the specimen moving
over a baseline with structure. An aligned movie's samples carry Align's
sub-pixel residual — each sample's position is where it looked — so a
pixel's quiet frames, spread over ± 250 ms, looked at slightly different
points than its event's cells; next to a bouton that is a baseline error of a
few %, of opposite sign on its two sides (the residual maps: ± 1.5–3.6 %
around the bouton, before and during the event). With `f0_motion` each cell's
F0 is carried along the baseline's local gradient — a plane through the
3 × 3 neighbours' F0 at the mean position their baseline frames looked at —
to where the cell looks (a factor per cell, clamped to 0.5–2). With photon
noise and Align's own warps: 25 photons 0.95 → 1.05 × (6 seeds; paired
+0.10 ± 0.04), 5 photons 0.89 → 0.95 × (4 seeds; +0.06 ± 0.01); through
Kai's whole chain (its own rows, 4 seeds; a flagged movie's `D_iso_unflagged`)
25 photons 0.94 → 1.01 × (+0.08 ± 0.03), 5 photons 0.90 → 0.97 ×
(+0.07 ± 0.01). χ²_red read
1.09–1.12 either way: at these photon counts the noise hides the misfit, so
no quality bit sees it. Where nothing moves — a still raster, a spiral whose
runs repeat — every factor is 1 and nothing changes (the spiral fixture's 8
seeds identical). A raw movie that drifts cannot be corrected this way (its
positions are the pixels'): Align it. Off until Kai rules on the default.

### Stimulated trains and the kymographs *(4.4.0, increment 60)*

Kai (2026-10-01): "1. 100hz should be distinguishable with the correct
settings 2. one Q per pulse 3. sometimes we have electrophysiology data that
can be saved as another dataitem, we should allow selection of them as a guide
for the stimulus timing, if present. 4. depends what's on this kymograph. It
can be event number vs T, or it could be individual event kymograph, in which
case it should be cycled as we picks individual events."

**Trains** (`trains`, on; `train_gap_ms`, 0). A row whose onset frame lies
inside the last row's window at the same site — its onset frame plus the
`post_ms` frames, within `box_um` (1 µm when it is 0, the default) of the train's first row — is a **pulse** of
that row's **train**. The train is fitted on ONE window, from its first onset
− `pre_ms` to its last + `post_ms`, and the model in it is the **sum of the
pulses' concentrations**, read through the sensor:

  C(Δ, t) = Σₖ Qₖ/α · G(Δ − sₖ, t − t₀ₖ; D, k_u),  dB/dt = k_obs(C)(1 − B) − k_off·B,  F = F₀(1 + (R − 1)B)

— diffusion and uptake are linear, so the clouds add; the binding is not, so
the sum goes through the sensor (summing each pulse's own ΔF/F₀ would
overstate a fast train, where the sensor fills). Each pulse keeps its own
onset t₀ₖ, site sₖ and amount Qₖ (*one Q per pulse*); D and k_u stay shared,
and the single events of the bouton keep their shared Q. The sensor ODE's fine
2 ms steps follow every onset (reldiff::Grid::build_train). In the core the
later pulses are EventSeed::leader → the first pulse, which holds the train's
cells.

- `_events`: `train` (the event index of the train's first pulse; −1 a
  single event), `pulse` (1, 2, … by onset) and `Q_rel_first` (the pulse's Q
  over the first's — the paired-pulse ratio at pulse 2); `_psdiff2d`:
  `n_trains`, `n_pulses`.
- The per-event check: a pulse whose own amount is under half the shared one
  is depression, not a flag; a pulse with no amount of its own (under 3 SE —
  a failure, or a finder's false row) is flagged as any event, and held at
  its seed. The fit without the flagged events keeps a train's pulses (their
  signal is in the train's cells either way; a failure's Q ≈ 0 is the
  answer).
- `train_gap_ms` > 0 groups by the onsets' distance instead (ms) — e.g. to
  group pulses that fall just after a short window, whose previous transient
  still sits in their cells unmodelled.
- Off: every row on its own window with its own release only (4.3).
- Without a row inside another's window the fit is 4.3's: the suites' op runs
  print the same D, SE, χ² and iterations as 59d's.

**Measured** (`m60hf`: 3 trains of 5 pulses at a fixed rate on the raster
suite's still resonant scene — 32 × 32 at 0.1 µm, 2.5 ms frames, iGluSnFR3,
D 0.3 µm²/ms, k_u 0.1 /ms — the table's own frame onsets, sites 0.1 µm off;
the truth sums the releases' glutamate before ITS sensor (fixtures41's
`superpose`: summing each release's own B is unphysical in a fast train —
with it the train fit read 0.65 ×, χ² 1.39); D × truth mean ± SD over 4
seeds):

| photons, rate | post_ms | 4.3 (each row alone) | trains: D | each pulse's Q / its truth | χ²_red (a correct model's) |
|---|---|---|---|---|---|
| 25, 20 Hz | 30 (no train) | 1.02 ± 0.03, the shared Q 1.05 | — | — | 1.09 (1.09) |
| 25, 20 Hz | 60, the default (2 seeds) | — | 1.01 / 1.03 | 0.99–1.00 | 1.05 (1.05) |
| 25, 50 Hz | 30 | 0.28–0.37, *not determined* | 1.02 ± 0.03 | 1.02–1.03 | 1.20 (1.21) |
| 25, 50 Hz | 60 (2 seeds) | — | 1.01 / 0.99 | 0.99–1.01 | 1.15 (1.15) |
| 25, 100 Hz | 30 | 0.13, *not determined*, χ² 3.7 | 1.00 ± 0.03 | 1.00–1.01 | 1.31 (1.33) |
| 25, 100 Hz | 60 (2 seeds) | — | 0.96 / 1.00 | 0.97–0.99 | 1.22 (1.22–1.23) |
| 25, 150 Hz | 30 | 0.12, *not determined*, χ² 4.7 | 1.02 ± 0.02 | 0.99–1.03 | 1.39 (1.40) |
| 5, 100 Hz | 30 | — | 0.99 ± 0.04 | 0.95–0.99 | 1.33 (1.33) |
| 25, 100 Hz, depressing 1 / 0.7 / 0.55 / 0.45 / 0.4 | 30 (2 seeds) | — | 0.97 ± 0.03 | 0.92–0.97 | 1.23 (1.24) |

Noise-free (one run is exact): 100 Hz D 1.010 ×, every pulse's Q 1.00, χ²
0.012 in the noise model's units; the same rows one by one (trains off) D
0.21 ×, Q 0.50, k_u at 0, 180 iterations. The raster test's scene (a single
release, 4 pulses at 100 Hz depressing 1 / 0.7 / 0.5 / 0.4, a single) D
1.012 ×, every Q within 0.5 % of its truth, the onsets within 0.01 ms;
trains off D 0.44 ×, not converged.

**χ² of a correct train fit.** The column "a correct model's" is Σ w²·M / N
over the fit's own cells — the χ²_red a model with no error gives on Poisson
data with these weights. It rises with the rate (1.09 → 1.21 → 1.33 → 1.40)
and the fits read the same: the weights are the baseline's noise, the noise
grows with the signal, and a train holds more signal. So the quality bit 8
(then χ² over an absolute 1.3) marked a 100–150 Hz train that fits; since
4.5.0 (increment 62) that expectation is the output `chi2_expect`, from the
noise model itself, and the bit reads χ²_red against 1.2 × it — see
*Quality*.

**Pulses just after a short window** are not a train, and their
predecessor's transient sits in their cells unmodelled: at post_ms 30, 33 Hz
(30.3 ms apart, as 4.3 fitted them) read the shared Q 1.13 ×, D 1.03 ×, χ²
1.15–1.20 (a correct model's 1.11) — with the frame rule most of those pulses
are a train (2 seeds: 13 and 15 of 15 grouped, D 1.03 / 1.03 ×, each Q
1.00–1.03; the two rows left at the boundary — 13 frames apart instead of 12
— keep the bias in their shared Q). Grouped by `train_gap_ms` = post_ms + 3/k_off, 20 Hz
at 25 photons gives D 1.02 ± 0.02, Q 1.01 (4 seeds) — as one-by-one, but
slower. Keep post_ms at 60, or set `train_gap_ms`.

**5 photons at 20 Hz** reads D high whether grouped or not: 1.16 / 1.17 ×
one by one (post_ms 30), 1.15 / 1.08 × grouped (post_ms 60), 1.12 / 1.11 ×
(`train_gap_ms` 72) — and 1.10 / 1.03 × with the TRUE baseline held. The
fitted baseline adds +0.05 (paired, both seeds); the rest is 2 seeds at an SE
of 0.04 — 59c's open item (a long dense train at 5 photons, +0.12 ± 0.10).
At 100 Hz, 5 photons: 0.99 ± 0.04 (4 seeds).

**The cost.** A train's block is the whole train: every Jacobian column of a
pulse used to re-add every pulse over the whole window (~n³ per iteration
for n pulses). The columns now re-integrate the sensor only from the moved
pulse's onset on (B before it is stored) and, where its onset did not move,
swap its concentration in the stored sum (its amount's column without
evaluating it at all: C is linear in Q); a moved onset changes the grid only
until the next pulse's, after which the stored sum serves again
(`reldiff::FitOptions::train_cache`, on). The same answer — m60c, off vs on:
D, Q, onsets within 2·10⁻⁸, the same iterations and SEs — and one train at
100 Hz (2 cores, shared with another run):

| pulses | from scratch | cached | |
|---|---|---|---|
| 5 | 81 s | 35 s | 2.3 × |
| 10 | 590 s | 150 s | 3.9 × |
| 20 | 3920 s | 720 s | 5.4 × |

`profile_D` (on by default) adds three restarts, each with every onset
searched again: a pulse of a train is searched coarse (steps of 5 × the
fine step — 0.25 ms on this raster) then fine about the best — 40
evaluations instead of 150 (a single event's search is 4.3's). One train of 5: 337 → 150 s with profile_D (35 s without).

**Eventfinder2D on trains** (measured before the train model, `m60ef`: the
same scenes, 4 seeds, 60 pulses; each true pulse matched to at most one row
within 1.5 frames and 0.6 µm):

| rate | default | best setting tried (false rows) |
|---|---|---|
| 20 Hz | 58 / 60 (iGluSnFR3), 60 / 60 (iGlu3Fast) | — |
| 50 Hz | 5 / 60, 12 / 60 (iGlu3Fast: the first pulses only) | 52 / 60 (114 false; `baseline_ms` 5) |
| 100 Hz | 2 / 60, 17 / 60 | 28 / 60 (113 false) |
| 150 Hz | 2 / 60, 12 / 60 | 20 / 60 (8 false) |

The scaled-template detector's flat baseline segment holds the earlier
pulses (500 photons: still 13–26 / 60 at 100 Hz; 3.5 ms frames no better):
it is structural, not noise. Kai: "100hz should be distinguishable with the
correct settings" — PSDiffusion2D now separates them given the rows; for the
finder, a stimulus guide (Kai's 3) or a train-aware detector is the question
to Kai.


**The kymographs** (Kai's 4).

- `_rkymo` gains an **event axis**: index 0 is every event pooled (4.3's
  whole item, so a reader of its first slice is unchanged), index k the
  table's event k − 1 on its own. A train's cell is read from its **latest
  pulse at or before it** — τ from that pulse's onset, r from its site (the
  cells before the first pulse from the first) — so a train's cells count
  once in the pooled picture and each pulse's slice runs to the next pulse's
  onset. `_C` and `_arrival` pool the same way.
- `_ekymo` (new, the seventh output) is the **event × τ** kymograph: one row
  per event, ΔF/F₀ within 1.5 pixels of the event's own fitted site against τ
  from its own onset, data | model | n. A pulse's row runs on through the
  pulses after it — a stimulated train is its pulses one above the other.
- The dialog's **Kymograph** selector: *r × τ — every event pooled*; *r × τ —
  the selected event* (picking another event in the list redraws it: "cycled
  as we pick individual events"); *event × τ — at each event's site* (event 1
  at the bottom; the selected event's row marked; a click on a row picks that
  event in the list, and the selected-event view then shows it). A result
  from before 4.4 says it has no per-event kymograph.

**Not yet** (Kai's 1 and 3): Eventfinder2D does not separate pulses 10 ms
apart (measured below, before the train model); the e-phys item as a guide
for the stimulus timing waits on two questions to Kai (where it goes; how its
clock meets the movie's).

### Trials *(4.0.0, increment 58)*

**Each trial on its own, the results pooled** (Kai, 2026-09-29: "each trial
should be independent and the results pooled" — as PSDiffusion 1-D). Applied
to a trial set of event tables (or mapped through one by a batch), the op
fits each trial's own events: every trial its own D, Q, k_u and regime, one
`_psdiff2d` per trial in a derived set. **TrialStats** on that set pools them
— mean, SEM and n per parameter; a trial whose D is NaN (sensor-limited, not
determined) drops out of n by itself. Kai's batch:

```
Align {"detector":"ecc","align_channel":1}   (UR, the morphology)
Eventfinder2D {"channels":[0]}               (UG, the sensor)
PSLocalisation {}
PSDiffusion2D {"sensor":"iGluSnFR3","channel":0,"box_um":1}
TrialStats {"stats":["mean","sem","n"]}      (on the _psdiff2d set)
```

A set a step does not apply to (PSLocalisation's `_psloc_tc` / `_psloc_avg`
beside `_psloc`) flows on with a warning (increment 58; it failed the lane).

`pool_trials` (off by default; 3.x: on) makes ONE joint fit of every enabled
member of the table's set instead — each trial its own movie, onsets and
sites; D, Q and k_u shared. Run it on one member (the events dialog does,
opened on the set) or on the set itself — a batch lane that holds the set runs
the step once, on the set, its results under the set (4.16.0); never through the
set, where it would repeat the same fit once per trial.

**Sites** *(4.14.0; 4.15.2 the defaults, the outputs and the flag below — Kai, 2026-12-09, the review of 169)*. The
fit gives the rows it is given one shared cloud — one bouton's release — so a table over a whole field is split into
sites first: a row joins the nearest site whose centre (the mean position of its rows so far) lies within
`site_radius_um` (in px where the movie has no pixel size), else it starts one; rows are taken trial by trial in table
order, so the split is the same on every run (a re-ordered table may split otherwise), and a dense field does not
chain into one site. Each site is fitted on its own, with its own memory bound and its own per-event check.

*Which steps.* The events dialog's *Sites within* (beside *Site move*) starts at 1 µm and writes the radius into the
step. **A step that names none — every step recorded before 0.9.159, a bare batch step `{}` — is `0`: every row in
one fit**, the seven outputs of before. (0.9.159 read an absent radius as 1 µm: a recorded step then split a
multi-bouton table, an old result could not be re-derived — "re-run produced 1 output(s) where the recipe recorded
7" — and a trial-set map dropped the trials whose boutons differed.)

*What comes out.* With a radius the outputs are **always the same eight**, one site or many, so a trial-set map, a
re-derive and the steps that read `_psdiff2d` (TrialStats, EditTrialSet's `exclude_where`) hold whatever the table:
- **`_psdiff2d`** — one row, **the pool**: one site's own fit as it reads; over several, the sites that hold — D_iso
  their mean with its SEM (one holding site: its own SE), the tensor their mean tensor (D_max, D_min, θ from it), the
  other estimates their means (an SE only where the sites have one: a fixed `k_u` has none), the counts (`n_events`,
  `n_cells`, …) summed over every site fitted, `n_trials` the table's, **`n_pooled`** the sites D is the mean of (4.16.1 —
  its SE is their SEM, a rough one over two to four sites: read it beside `n_pooled`); **"without the flagged events"**
  (`D_iso_unflagged`, its SE, `D_shift_flagged`) over the same sites as D — a site whose check flagged nothing is its
  own D there (4.16.1; 4.15.2 averaged the refitted sites alone: 281 for 293); `quality` bits 1 and 8 any pooled site's,
  bits 2 and 4 the pool's own (4.16.1: the shift without the flagged events over 2 of its SE; the pool's SE over
  `quality_rel_se` of its D — the sites' bits marked a tight pool for one wide single-row site), with 32 when a site was
  left out for another's release and 16 when none holds;
- **`_events`** — every row of every site that its fit took, with its `site` (0-based; the note's "site 1" is 0) and
  `pic_event` (its event in the pictures; empty for another site's — the dialog's kymographs follow it, 4.16.1); the
  `trial` column the table's trial (4.16.1: 4.15.2 renumbered it where a site missed a trial — trial 1's rows read 2); a
  site that could not be fitted keeps its rows with their seeds;
- the pictures (`_rkymo`, `_arrival`, `_C`, `_tau_vs_r`, `_ekymo`) — the site with the most rows (the note names it);
- **`_sites`** — a row per site: `site_x_um`, `site_y_um` (its rows' mean seed position), `n_rows`, `n_concurrent`,
  `left_out` (0 pooled, 1 another site's release in its fit, 2 its D not determined, 3 not fitted), then every column
  of its own `_psdiff2d` (its `n_pooled` 1 when it is in the pool, else 0).
The note gives the pool, the sites left out and why, and — when most sites hold a single row — that the radius may be
smaller than a bouton's scatter; the readout lists the sites above the pool.

**Two sites releasing at the same time.** A site's model has only its own releases (a train's pulses at one site are
summed; releases at other sites are not), and another site's cloud in its cells reads as fast spreading: two sites
2 µm apart releasing together read 10 765 for 300 µm²/s with the whole movie, 567 / 745 with a 1.5 µm box — the box
edge within 1–1.5 µm of the other release — and 318 / 372 with 0.75 µm; 3 µm apart with a 1 µm box, 304 / 353. A
release of another site whose transient overlaps the frames a site's fit takes — with a frame time T, from
max(4, `pre_ms`/T) frames before its onset to max(2, `post_ms`/T) after, the other's transient lasting `post_ms` + the
sensor's tail (`f0_tail` / k_off) (4.16.1; the window in ms before: from its onset less `pre_ms` + `post_ms` to its
onset + `post_ms`, which at a 25 ms raster frame missed releases 60–125 ms off) — and which lies within **2 µm of its
fit box** (the rows' extent ± `box_um`; the whole movie at `box_um` 0) is counted in `n_concurrent`; such a site is
flagged (`quality` bit 32, `left_out` 1) and left out of the pool. The 2 µm was measured (the review of 173: D 0.1–0.3
µm²/ms, 1–2 ms frames, iGlu3Fast and iGluSnFR3): the bias is at most 1.8 % at 1.9 µm from the box edge, 2–10 % at 1.4
µm, 11–56 % at 0.7–0.9 µm. Give `box_um` so each box stays 2 µm clear of the neighbours' releases, or keep the rows of
releases apart in time. This model cannot separate boutons that release together: the single fit (`0`) does not model
them either and reads the same scene worse (11 855, unflagged) — a field whose boutons fire together is read site by
site with a box, or from boutons that release alone.

`0` puts every row in one fit — Kai's DF0086 table of 1 330 rows over a field, in one fit, ran out of 7 GB; 4.13.0
refused such a table with its size, and the refusal points at the sites.

**Batch.** `PSDiffusion2D` on the table with, e.g.
`{"sensor":"iGluSnFR3","k_off":32,"D_seed":0.3,"pre_ms":15,"post_ms":60}`;
every event-mode key is in the operation's help text.

**The progress bar** *(4.10.1, 0.2.181; Kai: "goes from 0 to 100, no
intermediate steps").* A trial is one row of the work, and a whole-window fit on
a long record is seconds, so the bar used to stand at 0 and then show 100. It
now moves within a trial's fit: through the free per-frame Gaussians, then
through the point-source passes (the depth pass, the automatic end, the final
fit) when they run; in event mode, with the iterations the fit has used of its
`max_iter` (the fit converges well before the cap, so the bar reaches the
refit's and the outputs' steps from part way). Cancel still stops between rows.

**Dialog** *(increment 41d, 0.2.119)*. Analyser → PS Diffusion 2-D on an event
table (or on a trial set of them, or on one of its result items) opens the
**event-mode dialog**; a movie still opens the frame-scan dialog above. It is
the §8 frame — **Calculate** runs the operation into a preview on the frame's
worker thread (a progress dialog, cancellable), every view reads the preview's
seven items, **Apply** keeps exactly them — and the dialog fits nothing of its own:

- **Parameters** in four rows: the method and the **sensor preset**, whose four
  numbers (k_on, k_off, k_max, R) fill from the preset and become an *override*
  when edited (a recording carries only what was changed; `custom` needs all
  four; `v82` says "k_off not published — enter it"; K_d is shown beside);
  D seed, the box, before / after, the channel, tensor, one Q; fit k_u (or the
  held value) / profile D / localised rows / pool the set, the model (d = 3
  with α, or a 2-D sheet) and the source duration; PSF σ, saturation B, the
  site and onset moves.
- **Result** (left): the regime headline first, in colour — *D determined*
  (green) with D_iso ± SE, D_max · D_min · θ · anisotropy and the three
  components; or *sensor-limited* / *not determined* / *saturated* (amber) —
  then Q, k_u, χ²_red, iterations, the counts, τ_off = 1/k_off beside the
  ring-τ median, Δχ² of the D×2 / D÷2 restarts, and the operation's own note
  word for word. A parameter change after Calculate tags it *(parameters changed
  since — Calculate again)*.
- **Events** (left): before Calculate, the rows the operation *will* fit —
  every trial it pools through this table, after its filters (the same
  function the op uses); after, one row per release with the fitted onset ± SE,
  site ± SE, Q (per event when not shared), χ², cells, the seed time and how far
  the site moved from the seed. Selecting a row marks the site (white cross) and
  its seed (yellow circle) on the spatial tiles; every site is a small cross in
  its trial's colour.
- **Radial kymograph** (right, top): `_rkymo` as three tiles — data, model,
  residual (data − model, blue/red) — r from each fitted site on the vertical
  axis (0 at the bottom), τ from each fitted onset horizontally; the dashed line
  is the τ under the slider. (4.4.0) The **Kymograph** selector above them:
  *every event pooled*; *the selected event* (its own slice of `_rkymo`;
  picking another event in the list redraws it); *event × τ* (`_ekymo`, one
  row per event, event 1 at the bottom, the selected one's row marked; a click
  on a row picks that event). The **ring τ** plot beside it is `_tau_vs_r`
  (points ± SE) with the sensor's 1/k_off as the line: one τ everywhere at
  1/k_off is the sensor-limited signature.
- **Space** (right, bottom): `_C` at the slider's τ — *C inferred* (the pooled
  ΔF/F₀ inverted through the sensor ODE; noisy, a diagnostic) beside *C model* —
  the `_arrival` surfaces *t_peak model* / *t_peak data*, and the
  **time-to-peak-against-distance** plot (both per pixel, as points: the model's
  differs by direction under a tensor): the brief's arrival picture, in which D
  is the slope of t_peak against r² without the sensor's numbers, and a flat data
  curve is the sensor's rise, not the cloud's. One colour scale over every τ
  (the 99.5th percentile of the model, so the site's first sub-millisecond does
  not black out the cloud).
- **Help** (F1) puts a "how to read this dialog" page in front of the op's help.

Opened on a **trial set**, the dialog targets the first trial in play and
Apply maps through the set (4.0.0): one result per trial, as every analyser
does — pool them with TrialStats. With **Pool the trial set (one joint fit)**
ticked it runs the operation ONCE — the op pools the set itself — and the
Apply button says so. (Mapping a joint fit would make one identical pooled
result per trial.) Re-opened on a result (Alt+double-click
on any of the seven items), the recorded parameters are restored (the green
banner) and the stored set is shown; Apply then updates it in place.

The tiles are `MarkedTile` (`tools/fimas_viewer/src/marked_tile.{h,cpp}`) — the
PSLocalisation event dialog's tile, lifted out to be shared (axis-extent labels,
a marker line, stretch-to-fill and the colour range were added for the
kymograph); `Frame2DPanel` and `KymographView` are the two remaining near-copies,
a later cleanup.

**Measured on the dialog** (offscreen harness `gui41d`, 34 checks): on the
test's synthetic 1 kHz iGlu3Fast scene (D 0.3 µm²/ms, 4 releases, noise 200)
Calculate takes 6 s and the readout says *D determined*, D_iso 336 ± 22 µm²/s;
on the 150920 trial 1 (4 events, 3 ms) it takes 37 s and says *not determined*
(the fit did not converge — the per-trial verdict of the record). The stale tag
appears and goes with a parameter; Apply admits the preview without a
recompute and the dialog enters analysis mode; re-opening on `_rkymo` restores
the parameters and shows the stored set; the movie still gets the frame-scan
dialog. At noise 200 with four events the inverted-C arrival surface and its
t_peak points are noise-dominated while the model's are clean — the pooled
per-pixel ΔF/F₀ behind `_C` has no spatial smoothing; a 3×3 pool before the
inversion is the obvious improvement, for the op.

**Files.** `core/include/fimas/math/release_diffusion.h` + `.cpp` (the model,
the ODE, the fit, the regime), `core/include/fimas/items/psdiff2d_event.h` +
`.cpp` (trials → cells → outputs), `core/include/fimas/ops/scan_movie_samples.h`
+ `.cpp` (a movie back to its samples), `ops/scan_image_nd.h` (the gather, the
phase image), `ops/scan_map.h` (`pixel_sample_index`, the inverse map),
`ops/raster_samples.h` + `.cpp` (a raster movie's pixel times, through Align),
`ops/raster_timing.h` (τp / τl / the direction); tests
`test_scan_movie_samples.cpp`, `test_psdiffusion2d_event.cpp`,
`test_psdiffusion2d_raster.cpp`, fixtures `fixtures41.h`, `raster_sim.h`.

<!-- examples:begin PSDiffusion2D -->
## Worked examples on the template data kit: PSDiffusion2D

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f05_point_source.fimas`, item `source_frames`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"units":"physical"}
```

the frames with the point-source model C(r, t), the default: one D t per frame from its width and its brightness (D_iso), and the whole window at once (D_glob), in um^2/s. It returns: the first value of the plane `D_iso` = 40 (within 4); the first value of the plane `D_glob` = 40 (within 3); the first value of the plane `onset` = 8 (within 1).

**`f05_point_source.fimas`, item `source_frames`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"mode":"spread","t_end":22,"units":"physical"}
```

the frames again with the covariance model: a free Gaussian per frame, the covariance of the spot grows as 2 D t. It returns: the first value of the plane `D_iso` = 40 (within 4); the first value of the plane `onset` = 8 (within 1).

**`f05_point_source.fimas`, item `sphere_frames`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"geometry":"sphere","sphere_radius":6,"psf_sigma":1.2,"units":"physical"}
```

dye on a small sphere (radius 1.5 um = 6 px, PSF sigma 0.3 um = 1.2 px), released 60 degrees off the axis: the sphere's own model finds its centre and D on the surface (um^2/s). It returns: the first value of the plane `D_iso` = 20 (within 2); the first value of the plane `D_glob` = 20 (within 1.5); the first value of the plane `sphere_x` = 15.3 (within 0.3); the first value of the plane `sphere_y` = 16.1 (within 0.3).

**`f05_point_source.fimas`, item `cell_frames`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"geometry":"sphere","sphere_radius":100,"psf_sigma":1.2,"section_sigma":2.4,"sphere_x":-84.7,"sphere_y":16.1,"units":"physical"}
```

a large cell seen in part (radius 25 um = 100 px, its centre 100 px off the frame), the dye released on its equator and seen through a section of 0.6 um = 2.4 px: D on the cell's surface (um^2/s). It returns: the first value of the plane `D_iso` = 20 (within 2); the first value of the plane `D_glob` = 20 (within 1.5).

**`f05_point_source.fimas`, item `membrane_sensor`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"geometry":"membrane","sensor_tau":6,"units":"physical"}
```

a release on a membrane seen through a sensor of 6 ms: the whole window read through it gives D (um^2/s); the D*t line reads the response as it is, low. It returns: the first value of the plane `D_glob` = 40 (within 3); the first value of the plane `tau` = 6 (within 1e-06).

**`f05_point_source.fimas`, item `membrane_sensor`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"geometry":"membrane","fit_tau":true,"units":"physical"}
```

the same, the sensor's response time found by the whole-window fit (ms). It returns: the first value of the plane `D_glob` = 40 (within 4); the first value of the plane `tau` = 6 (within 1).

**`f05_point_source.fimas`, item `spine_sensor`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"geometry":"sphere","sphere_radius":6.25,"psf_sigma":2.123,"section_sigma":6.369,"sensor_tau":3,"units":"physical"}
```

dye on a spine (a sphere of 1.25 um = 12.5 px across, PSF sigma 0.21 um, a two-photon section) seen through a sensor of 3 ms: D on its surface (um^2/s). It returns: the first value of the plane `D_glob` = 20 (within 2).

**`f05_point_source.fimas`, item `source_frames_clipped`** (a 3-D point source spreading from frame 8: a line scan (x, T) and frames (x, y, T); dye spreading over a small sphere (frames) and over a large cell seen in part (frames); a release in a plane and in a channel, scanned along a line; a release on a membrane and on a spine seen through a slow sensor; the source on a 12-bit detector, frames and line)

```json
{"saturation":4095,"units":"physical"}
```

the source on a 12-bit detector, its early peak cut off at 4095: the clipped samples censored in the whole window (um^2/s). It returns: the first value of the plane `D_iso` = 40 (within 4); the first value of the plane `D_glob` = 40 (within 3).

<!-- examples:end PSDiffusion2D -->










**A missing sample** (NaN — Align's band, a bad frame) is left out *(4.11.3)*: a pixel with no measured baseline is
missing after the subtraction (it read B = 0 — the raw level as dye), the release's searches step over a frame that
measured nothing, and the rise weights count the rise across a missing frame from the frame before it. The per-frame
fits read only the measured pixels — but a spot whose tail lies on missing pixels, or past the field's edge, is
**cut**: its width is read from what is left, and a cloud that has grown to the field's size loses that tail (Kai's
DF0086, a 20 × 22 spiral reconstruction: D_iso 128 with every pixel, 71 with Align's band of 4 columns on the left,
97 with the same band on the right; the whole-window fit 163–173 for 172). So *(4.12.0, Kai's ruling of 2026-11-07)*
**a frame whose fit saw less than `support_min` (default 0.9) of its spot is flagged as cut**, never dropped. The
quantity is `support_seen` in `_SvsT`: the measured pixels of the frame's fit box (the free Gaussian's ± 4 σ box; the
whole region when one is drawn) weighed by the fitted Gaussian, against the Gaussian's whole mass (the same Gaussian
summed over the pixel grid out to 6 σ with no field or box in the way — not 2π σₓ σᵧ, which a spot narrower than a
pixel never sums to) — so a band, a mask, the cells a spiral did not visit, a censored peak and the field's edge all
take from it alike, and a far corner of the box weighs nothing while the spot's own side does. On a sphere the
quantity is the free Gaussian's, not the sphere picture's: a band over the sphere's far side, where the dye arrives
later, takes little from the Gaussian of the spot (`n_missing` still counts the sphere box's missing cells). Beside it `n_missing` — how many samples of the fit window were
missing (the free Gaussian's box; the model's box in point-source mode; the sphere's) — and `missing_share`, the
share of the Gaussian in the box that fell on them. `_psdiff2d` carries `n_cut`, the flagged frames of the window
that entered a regression, the headline's line drawn again **without** them — `D_iso_uncut` ± `D_iso_uncut_se` (in
point-source mode the D·t line's; `D_spread_uncut` the σ² model's; a line through 3 frames has no error to give —
Theil–Sen's SE is 0 there — and the note says "from 3 frames" instead) — and the `support_min` used; reporting only:
the headline keeps every frame (read both; where they differ the cut is moving the width). In the dialog the
threshold is the *cut < … % seen* box beside *Robust fit* (0 = the flag off). The note says it with the
range of `support_seen` over the window, and the dialog marks the flagged bins with orange strips along the bottom
of the plot and gives the lines without them under the readout. **Why the share and not "a missing sample in the
window":** DF0086's reconstruction, as imported, has missing cells in every frame — the 115 corners its spiral never
visits and some 45 cells per frame the scan misses — so "any missing sample" flagged all 52 frames of the window
and said nothing; its fits saw 70–82 % of the spot in every frame (the field is smaller than the cloud: that is what
`D_glob` 172 against `D_iso` 128 is), and with the band 63–77 %. Set `support_min` lower (0.8, 0.5) to flag only the
worse frames, 0 never to flag. A clipped sample (at or above `saturation`), which the frames' own fits leave out, counts as missing here too:
the frames of a censored peak are flagged (the kit's clipped source: `support_seen` 0.09 at the peak frame, 0.56–0.87
in the first three frames of the window, 1 from the fourth; `D_iso_uncut` 40.0 for 39.9). A frame missing nothing
in its window has `n_missing` 0, a spot well inside the field `support_seen` near 1, a frame the fit could not start
on (written missing, or under 25 samples measured) has the whole frame as its window and no `support_seen`, and a
movie with no missing sample is unchanged to the bit (every kit recipe of the analyser, every column).

<!-- parameters:begin PSDiffusion2D -->
## Parameter reference: PSDiffusion2D 4.16.2

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `D_seed` | number | `0.3` |  | um^2/ms, the starting diffusivity (a coarse scan over 0.25-4x it and Q seeds the fit) |
| `R` | number | `0` |  | F_sat/F_apo, the sensor's dynamic range: dF/F0 = (R-1)*B. A per-preparation calibration (a saturating puff); the presets carry 5 as a placeholder (0 = the preset's) |
| `Tbin` | integer | `1` |  | frames averaged per time bin (mean of the finite frames; SPC: photon count / Tbin - the same number). Windows below are in bins |
| `alpha` | number | `0.2` |  | extracellular volume fraction (d = 3); it scales Q only |
| `amplitude_tie` | boolean | `true` |  | point_source, volume or membrane (as PSDiffusion's): true = each frame's D*t with its amplitude tied to the law, K*g(0, D*t) (one number a frame; the steadiest on a faint movie, and moved by anything that dims or brightens the frames - a release off the focal plane, a cloud still growing while the pipette ejects, loss). false = each frame its own amplitude with its D*t: the D*t line from the widths alone, and _fit drawn with each frame's own amplitude. The whole-window fit keeps the law either way. A sphere's frames always take their own |
| `anisotropic` | boolean | `true` |  | fit the 2x2 in-plane tensor (Dxx, Dyy, Dxy -> D_max, D_min, angle); false = one isotropic D |
| `auto_detect` | boolean | `true` |  | find the release from the movie and use it for any UNSET window: baseline = bins 0 to onset-2, linear-fit start = after the rise and after the total intensity trace (the box's mean, integrated over ~5 ms) stops growing; t_end = where that trace has fallen from its top to end_fraction of its rise; the baseline ends before the earlier of the two rises. A window given that starts while the total still grows is warned of. Not through a sensor, from a release off the plane or on a sphere for the start and the warning (the model has the dye in view grow there), not on a sphere for the end. The detector scans for a significant rise in the frame-mean trace and in the mean over a 5-px disk round the most active spot (the more significant wins); it is shape-free (a power-law decay, an exponential decay and a plain step are found at the same bin), needs 3 pre-release bins and 8 bins in all, and stays SILENT rather than guess when the rise is not significant (z < 6) - the run then has no baseline and says so. Explicit baseline_start / t_start always win. false = never detect |
| `background` | number | `null` |  | fixed flat background subtracted from every frame before fitting (each frame's fit keeps its own free offset as well). Absent / null = none |
| `baseline_end` | integer | `-1` |  | last baseline bin (inclusive). May lie AFTER the fit window (bound dye as the background) |
| `baseline_start` | integer | `-1` |  | first pre-pulse baseline bin (inclusive; <0 = unset: the detected pre-release period with auto_detect, else none). The per-pixel statistic over [baseline_start, baseline_end] is subtracted from every frame (non-uniform tissue background) and those bins are excluded from the fit. Without any baseline, pre-pulse frames whose noise happens to fit enter the regression (the robust line keeps D, but R^2 collapses) |
| `baseline_stat` | string | `"mean"` | `mean`, `median`, `robust` | per-pixel baseline estimator: mean, median (immune to a transient), or robust (outlier FRAMES dropped, then the mean) |
| `box_um` | number | `0` |  | half-width (um) of the fit box about the seed sites; 0 = the whole movie. The cloud must be visible beyond the bouton (>= 1.5 um) for D and the source duration to separate |
| `channel` | integer | `0` |  | the movie's channel to read (the sensor's), and the table's rows found on it |
| `check_refit` | boolean | `true` |  | the per-event check: when an event's own amount (Q refitted on its cells, the answer held) is under 3 SE or under half the shared Q, or its site ran to its bound (site_move_um), fit again without the flagged events and report that D beside the main one (D_iso_unflagged) - one more fit, only when something is flagged. The main D is always the fit of every confirmed row |
| `clipped` | string | `"censored"` | `censored`, `left out` | point_source, the whole-window fit: a sample at the saturation level says the signal there is AT LEAST the level - censored: the model is held above it (it costs only where the model falls below the level); left out: the sample is not fitted (every version before 4.10.0). The frames' own fits leave clipped samples out either way |
| `dim` | integer | `3` | `2`, `3` | 3 = a point release into extracellular space (volume fraction alpha; the sensor on the membrane at the release plane); 2 = a sheet. d = 2 vs 3 scales D by 3/2 |
| `dt_fine_ms` | number | `0.05` |  | the sensor ODE's step over the first 2 ms after each onset (then 4x coarser) |
| `end_fraction` | number | `0.9` |  | with auto_detect and t_end unset: the window ends where the total intensity trace (the box's mean, integrated over ~5 ms) has fallen from its top to this fraction of its rise (and 3 noise SDs below it) - the cloud leaving the region (DF0086: 0.9 at bin 991, 0.8 at 1030, D 50 % high by 0.7). 0 = off (the model's own end; mode spread, the last bin). Not on a sphere (it ends where the dye has gone round). A release in the focal plane through a thin section loses dye in view from the start (as 1/sqrt(t)): there the window ends early - lower it, or give t_end |
| `f0_fit` | boolean | `true` |  | each pixel's F0 in each event is FITTED with the rest (closed form), the baseline's estimate its prior (SE sigma / sqrt(frames)); off = held at the estimate (<= 4.1). A held F0 hands its error to every cell of the pixel at once: at 5 photons per pixel D 1.15 x and k_u 3 x from the pre frames |
| `f0_motion` | boolean | `false` |  | each cell's F0 follows the specimen: carried along the baseline's gradient (a plane through the 3 x 3 neighbours' F0) from where the pixel's baseline frames looked to where the cell looks (an aligned movie's samples carry Align's sub-pixel residual). Off by default until ruled on |
| `f0_tail` | number | `3` |  | f0_window_ms: how long each row's transient is left out of the baseline after its window - post_ms + this many 1/k_off (3 = 42 ms with iGluSnFR3). Shorter for events closer together than post_ms + 3/k_off, so that frames between them count; longer where the transients are large and sparse |
| `f0_trend` | boolean | `true` |  | f0_window_ms: a bleaching (or rising) baseline - ONE relative rate for the event's box, F0 exp(r (t - t_on)), from every pixel's quiet frames, used when it is 3 SE from zero and followed through the event; off = flat |
| `f0_window_ms` | number | `250` |  | each pixel's baseline F0 for an event from the QUIET frames within this many ms of the onset (every table row's transient - onset - 2 frames to onset + post_ms + 3/k_off - left out); 0 = the pre_ms frames just before the onset only (<= 4.1). At a few photons per pixel a few frames' F0 is noisy, and a noisy F0 biases D and k_u |
| `fit_depth` | boolean | `false` |  | point_source, geometry volume (not a projection): find the release's depth with the whole-window fit (release_depth is its start; 0 = a grid of depths first); the frames are then read with the depth found, reported as release_depth, release_depth_se (px). Turns the whole-window fit on |
| `fit_loss` | boolean | `false` |  | estimate a first-order loss rate k' (uptake / binding / bleaching). Point-source model: the shared amount decays as K*exp(-k't) - in the D*t line's amounts and in the whole-window fit (always on a sphere). sigma^2 model: from the amplitude tie A*sqrt(det Sigma)*sqrt(t) = const*exp(-k't) over the fit window; the widths are unaffected. Adds the loss_rate parameter |
| `fit_psf` | boolean | `false` |  | geometry sphere: find the lateral PSF sigma with the whole-window fit, the radius given (psf_sigma is then its start); the frames are read again through the sigma found, and it is reported (psf_sigma, psf_sigma_se) |
| `fit_release` | boolean | `false` |  | point_source, volume or membrane: find the release's length with the whole-window fit (release_ms its start); reported as release, release_se. Turns the whole-window fit on |
| `fit_tau` | boolean | `false` |  | point_source: find the sensor's response time with the whole-window fit (sensor_tau its start; 0 = two bins); reported as tau, tau_se (ms, or bins). Turns the whole-window fit on |
| `fit_uptake` | boolean | `true` |  | fit a first-order clearance rate k_u (1/ms, <= 2); false = hold it at uptake |
| `fix_centre` | boolean | `false` |  | hold every frame's Gaussian on (x0, y0). Without x0 and y0 it does nothing. A held centre with something bright beside the source in the frame (a pipette) wants robust_fit or a mask as well: held, the plain fit can only widen to reach it |
| `focus_z` | number | `0` |  | geometry sphere: the focal plane's height above the sphere's centre, in pixels of the X axis, toward the objective (0 = through the centre; the radius = the top of the sphere). The section then weighs the surface by exp(-(z - focus_z)^2 / 2 section_sigma^2), and the release is taken on the side of the sphere the focal plane is on |
| `geometry` | string | `"volume"` | `volume`, `membrane`, `sphere` | point_source only: WHAT spreads and how the frame sees it. volume: a source in 3-D seen in an optical section through it (peak ~ (D t)^-3/2 for a thin section; section_sigma thickens it; projection makes it ~ (D t)^-1). membrane: a source on a FLAT surface lying in the image plane (peak ~ (D t)^-1). sphere: a source on a sphere of sphere_radius (from smaller than the PSF to a whole cell seen in part), released ANYWHERE on it - the heat kernel of the sphere, every point of it seen through the lateral point-spread function (psf_sigma) and weighed by the section (section_sigma) at focus_z; the dye fills the sphere instead of fading. D is the diffusion coefficient on the sphere's surface |
| `global_fit` | boolean | `true` |  | point_source: also fit the whole window at once - K, D, t0, the centre and the background on every pixel of every frame (reported as D_glob; the steadiest estimate when the window holds only free spreading, and the one that goes wrong first when it holds the release itself). Always on for a sphere: it places the release and the centre there.  |
| `group_average` | boolean | `false` |  | movie mode: on = the trials of this movie's set (every enabled member), each aligned at its own release onset (whole frames), averaged and the average fitted - the group's D (D_avg +- its SE), beside TrialStats' mean of the per-trial D's. Run on one member or on the set itself (a batch lane holding the set runs it once, on the set). Windows are in the bins of the trial it is run on (on the set: its first trial in play); the average (the frames the fit reads, channels summed) is kept as one more output (<set>_avg) |
| `hold_empty_events` | boolean | `true` |  | an event with no amount of its own at the start (under 3 SE: not a release) keeps its seed onset and site in the fit, so its phantom release stays where the row put it instead of drifting out of the data (a raster with one such row: 157 LM iterations for 21; a chain movie: the 200-iteration cap, D not determined, for 12); if the fit has not converged after 30 iterations, an event whose site ran to its bound, or with no amount of its own by then, is held too; off = every onset and site free (4.2) |
| `k_max` | number | `-1` |  | s^-1, the on-step cap: k_obs = k_on*C/(1 + k_on*C/k_max) (-1 = the preset's; 0 = none) |
| `k_off` | number | `0` |  | s^-1 (0 = the preset's) |
| `k_on` | number | `0` |  | M^-1 s^-1 on the membrane at low C (0 = the preset's). The least certain number: solution and on-cell K_d differ 20x; in the linear regime it lands in Q, not D |
| `localised_only` | boolean | `true` |  | a _psloc table: use only the CONFIRMED rows - its `confirmed` column (the review's ticks in PSLocalisation's event dialog; = localised when nobody reviewed), else `fit_ok` (a table from before 0.2.141). A row without a position is never fitted |
| `method` | string | `"kinetic"` | `kinetic`, `tensor` | event mode: kinetic = the sensor-ODE model (the estimator: per-pixel bound fraction from the cloud through k_on/k_off/k_max/R, one joint fit over every event of the trial - of the set with pool_trials); tensor = the same cloud read by a linear memoryless sensor, F = F0 + kappa*C (valid where C << K_d: the outer pixels; PSDiffusion 1-D's stage-E global fit generalised to a tensor and per-sample times) |
| `mode` | string | `"point_source"` | `spread`, `point_source` | the model. point_source (the default from 4.7.0; a step that names no mode was spread until 4.6.0): the point-source model C(r, t) - every frame follows from one number D*(t - t0), with K and the centre shared by all frames (the 2-D form of PSDiffusion's mode point_source): steadier on a faint movie, a long one, or a frame not much larger than the spot, and wrong when geometry is not the experiment's. spread: the covariance (sigma^2) model - a free Gaussian per frame, D from the growth of the widths; it assumes nothing about the amplitude |
| `pool_trials` | boolean | `false` |  | off (default): the table's own trial is fitted on its own - through a trial set each trial gets its own D, and TrialStats pools them (mean, SEM, n). On: ONE joint fit of every enabled member of the table's set (each its own movie and onsets; D, Q and k_u shared) - run on one member, or on the set itself (a batch lane holding the set runs it once, on the set) |
| `post_ms` | number | `60` |  | ms after each onset fitted |
| `pre_ms` | number | `15` |  | ms before each onset: the cells that must exist before it (at least 3 frames); with f0_window_ms 0 also the frames that give the pixel's F0 and noise |
| `profile_D` | boolean | `true` |  | restart the fit with D at 2x and 0.5x, each onset re-found at that D: a second solution within chi2 + 4 whose D differs by 30 % means the data do not decide, and the result says so instead of quoting a D (three more fits: at the D found, 2x and 0.5x, each with its onsets re-found) |
| `projection` | boolean | `false` |  | point_source, volume: no optical sectioning at all - the cloud summed along the optical axis (a widefield image, or a section much thicker than the cloud): peak ~ (D t)^-1. Not read for a sphere (section_sigma 0 is the whole sphere there) |
| `psf_sigma` | number | `0` |  | geometry sphere: the lateral point-spread function's sigma (FWHM / 2.355), in pixels - every point of the sphere is seen through it (with fit_psf, where the fit starts). It must be the microscope's, and the smaller the sphere the better it must be known: on a sphere of 6 px radius seen through 1.2 px, typed a quarter too large or too small D is within 5 %, typed 0 a quarter of D; on a sphere of 1.2 px (the PSF's own sigma) typed a tenth too large D reads 0.38 of it and a tenth too small 1.6 times it - there fit it (fit_psf). volume and membrane do not need it (a Gaussian blurred by a Gaussian is a Gaussian: it goes into t0) |
| `psf_um` | number | `0` |  | optical blur sigma (um) folded into the cloud beside the pixel's own extent |
| `quality_chi2` | number | `1.2` |  | the quality flags: bit 8 when chi2_red is over this TIMES chi2_expect - the chi2 a perfect model gives on this data (the cells are weighted by the baseline's noise and the signal's Poisson variance grows with it: 1.2-1.4 for a fast train that fits). Over it the model does not fit to the noise: a baseline, a model or a noise-model problem. Before 62 an absolute 1.3. |
| `quality_rel_se` | number | `0.25` |  | the quality flags: bit 4 when D's SE is over this fraction of D |
| `release` | string | `"instantaneous"` | `instantaneous`, `duration`, `trace` | point_source, volume or membrane: the release's shape. instantaneous: all the dye at once. duration: at an even rate over release_ms (fit_release finds it; either one alone says duration). trace: the total intensity trace's own rise from the baseline to its top, bin by bin - each bin's increase an element of the release (the pressure falls as the pipette's gas equalises: not an even rate). The whole-window fit's model is the instantaneous kernel summed over the release, from where it is seen, K the total amount; the model drawn the same. Turns the whole-window fit on (not instantaneous); trace not through a sensor (the rise is the sensor's response) |
| `release_depth` | number | `0` |  | point_source, geometry volume (not a projection): how far the release is from the focal plane along the optical axis (above or below), in pixels of the X axis - a pipette's tip not in the imaged plane. The frame then sees exp(-h^2 / 2 (2 D t + section_sigma^2)) of the cloud's peak: the peak rises as the dye reaches the plane before it falls. Not said, such a release reads D low (2 um off a two-photon section: 0.47 of it on the D*t line, 0.31 from the whole window). 0 = in the plane |
| `release_ms` | number | `0` |  | point_source, volume or membrane: the release's length - the dye released evenly over this time (ms; bins on an uncalibrated time axis), the whole-window fit's model the instantaneous kernel summed over it, K the total amount (a release lasts 1-5 ms). 0 = instantaneous. With fit_release, where the fit starts (0 = 2.5 ms, or two bins). Turns the whole-window fit on; reported as release (ms, or bins) |
| `robust_fit` | boolean | `false` |  | each frame's Gaussian by iteratively reweighted least squares (Tukey's biweight on the residuals, up to 8 rounds): pixels the Gaussian cannot describe - a pipette that brightens with the release, a streak - stop pulling the width. Measured: 3 times the fitting time on a clean spot, 11 times beside a pipette (0.5 -> 5.4 s for 52 frames of 64 x 64). It does not find the centre: on a frame with a bright structure beside the source give x0, y0 and fix_centre as well, or mask the structure |
| `roi_x0` | integer | `-1` |  | fit box, first X pixel (<0 = 0). Used when no region in rois sets the box |
| `roi_x1` | integer | `-1` |  | fit box, last X pixel (<0 = last) |
| `roi_y0` | integer | `-1` |  | fit box, first pixel of the frame's second axis (Y; Z for an XZT scan) |
| `roi_y1` | integer | `-1` |  | fit box, last pixel of the frame's second axis |
| `rois` | array | `[]` |  | Optional region(s) on the frame plane (X x Y; X x Z for an XZT scan). A rectangle is the fit BOX: only that part of every frame is fitted. Any other shape is a mask inside its bounding box: samples outside it are excluded. Several regions are joined. A region on another plane (a kymograph) is ignored and counted in the note - the time window comes from t_start / t_end. Overrides roi_x0..roi_y1. Empty = whole frame |
| `sat_B` | number | `0.85` |  | kinetic: a pixel whose FITTED bound fraction reaches this fraction of the sensor's ceiling B_max = k_max/(k_max+k_off) in an event leaves that event's fit (no concentration information there); 0 = keep all |
| `saturation` | number | `-1` |  | samples at or above this level (the raw value) are clipped: left out of every frame's fit, and in the whole-window fit censored or left out as clipped says. -1 = auto (the default): the ceiling of the item's storage type - 255 for 8-bit, 65535 for 16-bit - and no level for a float item (an average, a summed reconstruction), photons, or a sum of channels or of a decay; 0 = none; a value = that level |
| `scan_direction` | string | `"file"` | `file`, `bidirectional`, `unidirectional` | a raster movie: whether odd lines run backwards; file = what the file or the photons say (unidirectional when neither does) |
| `section_sigma` | number | `0` |  | point_source: the axial half-thickness (1/e^0.5) of the optical section, in pixels of the X axis. volume: 0 = thin (peak ~ (D t)^-3/2); the peak falls as 1 / (D t * sqrt(2 D t + sigma^2)). sphere: the section goes through the sphere at focus_z (its centre by default) and weighs the surface by exp(-(z - focus_z)^2 / 2 sigma^2); 0 = the whole sphere at full weight (a sphere small against the section) |
| `sensor` | string | `"iGluSnFR3"` | `iGluSnFR3`, `iGlu3Fast`, `v82`, `custom` | sensor preset: iGluSnFR3 (v857: k_off 71 /s, k_on 4.4e6 /M/s, on-step cap 1399 /s), iGlu3Fast (340, 2.1e6, 832), v82 (k_off unknown - enter it), custom (the four numbers below). Stopped-flow at 20-22 C; k_off has a Q10 of ~2-3 |
| `sensor_tau` | number | `0` |  | point_source: the sensor's response time - a first-order sensor (dF/dt = (C - F) / tau) the dye or the ligand is seen through (a calcium or glutamate sensor), from the release on - in ms (bins on an uncalibrated time axis). 0 = instantaneous. Every geometry; used by the whole-window fit (turns it on). The D*t line and the frames' fits read the response as it is: through a slow sensor they read D low (a release in a volume seen through tau 10 frames: the whole window 40 for 40 with tau, far lower without) |
| `shape` | string | `"circle"` | `circle`, `tensor` | point_source, volume or membrane: the spot's shape. circle: one D. tensor: the axis ratio and angle of the covariance lines (the spread model's tensor), D then the geometric mean of the principal values. A sphere has no shape to choose |
| `share_amount` | boolean | `true` |  | one release amount Q for every event (the same bouton, the same stimulus); false = a Q per event |
| `site_move_um` | number | `1` |  | how far (um) a fitted site may leave its seed |
| `site_radius_um` | number | `0` |  | event mode: rows within this many um of a site's centre are one site (one bouton), each fitted on its own and pooled: _psdiff2d the pool (D mean +- SEM over the sites that hold), _sites a row per site, _events every row with its site, the pictures the largest site's; a site whose fit takes in another site's release at the same time is flagged and left out of the pool. 0 (the default, and a step that names none) = every row in one fit. The dialog starts at 1. In px where the movie has no pixel size |
| `source_ms` | number | `0.1` |  | release duration (ms): the cleft empties over ~0.1-1 ms; a top-hat source of this length (degenerate with D at the bouton scale - hold it) |
| `source_size` | integer | `0` |  | initial source diameter in pixels: floors the width SEED of each frame's fit (sigma >= source_size/2). 0 = no floor. It does not enter the result otherwise |
| `sphere_radius` | number | `0` |  | geometry sphere: the radius of the sphere, in pixels, 0.5 or more. Required there (the fit does not find it, and D goes with it: typed a fifth too large or too small D is off by 5 to 25 % on a sphere of 6 px seen through a PSF of 1.2 px, by 15 to 30 % on one of 1.2 px) |
| `sphere_x` | number | `null` |  | geometry sphere: the sphere's centre, X pixel of the frame, with sphere_y (both or neither). Absent / null = found: along the line from the release through the late frames' centroid (and across the spot's narrow axis), at the distance the frames fit best, then fitted with the whole window. It may lie outside the fit box and outside the frame (a large cell seen in part) as long as the sphere reaches the box |
| `sphere_y` | number | `null` |  | geometry sphere: the sphere's centre on the frame's second axis, pixels |
| `support_min` | number | `0.9` |  | flag a frame whose Gaussian fit saw less than this share of the spot's mass (the measured pixels of its fit box against the whole Gaussian: Align's uncovered band, a mask, the cells a spiral did not visit and the field's edge all take from it - the width is then read from a cut spot). support_seen per bin in _SvsT; n_cut and the lines without the flagged frames (D_iso_uncut, D_spread_uncut) in _psdiff2d; the headline keeps every frame. 0 = never flag |
| `t0_move_ms` | number | `0` |  | how far (ms) a fitted onset may leave its seed; 0 = 1.5 frames |
| `t_end` | integer | `-1` |  | last bin of the linear-fit window. <0 = automatic: with auto_detect, where the total intensity (the box's mean, integrated over ~5 ms) has fallen from its top to end_fraction of the rise (not on a sphere); before that, mode point_source, the last bin before single frames stop giving D*t - the 5-bin running median of SE(D*t)/D*t first reaches 0.25 - and never fewer than 8 fitted frames; mode spread, else the last bin |
| `t_start` | integer | `-1` |  | first bin of the linear-fit window (<0 = unset: with auto_detect after the detected rise and after the total intensity stops growing - not through a sensor, from a release off the plane or on a sphere, where the model has it grow - else the first bin). Set it after the puff has settled |
| `tau_l_us` | number | `0` |  | a raster movie: the line period (us), flyback included; 0 = the file's |
| `tau_p_us` | number | `0` |  | a raster movie: the pixel dwell (us); 0 = the file's (the photons, the metainfo, else the frame period / lines / pixels, flagged) |
| `train_gap_ms` | number | `0` |  | trains: two rows whose onsets are closer than this (ms), within box_um of the train's first row (1 um when box_um is 0), are pulses of one train; 0 = the next row's onset inside the last row's window (post_ms, to the frame) |
| `trains` | boolean | `true` |  | rows at one site whose onsets are closer than train_gap_ms are one TRAIN (a stimulated train, up to 150 Hz): fitted on one window - the first row's onset - pre_ms to the last row's + post_ms - with the model the SUM of the pulses' clouds before the sensor, each pulse its own onset, site and amount Q (Kai: one Q per pulse; _events Q, Q_rel_first). Off = every row fitted on its own window with its own release only (4.3), which from 50 Hz up reads D at 0.1-0.4x |
| `units` | string | `"pixel"` | `pixel`, `physical` | pixel: D in px^2 per time unit. physical: the covariance is scaled by the X pixel size squared (D in um^2 per time unit when the axis is calibrated in um). Time unit: seconds when the item has a frame interval, else one time BIN |
| `uptake` | number | `0` |  | k_u (1/ms) when fit_uptake is off |
| `x0` | number | `null` |  | the release centre, X pixel of the frame (with y0; both or neither). Absent / null = each frame's fit finds its own, from the frame's intensity centroid. Given: every frame's fit starts there, the widths are seeded and the crop laid about it, and the fitted centre may move no further from it than the seed width (2 px at least). With fix_centre it is held |
| `y0` | number | `null` |  | the release centre, pixel of the frame's second axis (Y; Z for an XZT scan) |
<!-- parameters:end PSDiffusion2D -->

<!-- speed:begin PSDiffusion2D -->
## Speed and threads

**Uses the threads for part of its work** — the Z planes of a stack (one fit each) and, in the event mode, the events of a joint fit are shared among the threads; one plane's fit runs on one core.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: one 64 × 64 × 60 movie: 0.67 s on one thread, 0.63 s on 14. On a workstation with 16 cores (32 hardware threads): 0.62 s on any number of threads.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end PSDiffusion2D -->

## Design & implementation

*(v4.12.1 — 162he-d (0.9.137; Kai, 2026-12-01: "go ahead"): `in->frame_step_s()` for the frame time, as PSDiffusion 2.5.4 — see `FIMAS_Manual_PSDiffusion.md`; `test_calibration_down` `TheDiffusionAnalysersReadTheFrameAxisNotAStaleRecord`)*

**Files.** `core/src/plugins/psdiffusion2d_operation_plugin.cpp` (a wrapper),
`core/include/fimas/math/psdiffusion2d.h` + `core/src/math/psdiffusion2d.cpp`
(collector, region, model/residual — shared with the dialog),
`core/include/fimas/math/point_source.h::fit_plane` (the σ² estimator, Stage-2,
closed; from 4.7.0 also the point-source stages), `tools/fimas_viewer/src/psdiffusion2d_dialog.{h,cpp}`,
`tests/core/test_psdiffusion2d.cpp` (68 tests). Model authority:
`docs/FIMAS_PointSource_Diffusion_Model.md` §3.

**Estimator.** Per bin: moment seeds above the 10th-percentile
pedestal → a ±4σ centroid box (the whole region when one is drawn, 4.11.0) → `fit_gaussian2d` (VARPRO, free offset) → Σxx,
Σyy, Σxy. *(4.12.0)* The box's missing samples are counted into `PlaneFramePoint::n_miss` (`plane_count_missing`; the
point-source stage's and the sphere's boxes take the larger count), and `plane_support_seen` gives the fitted
Gaussian's share on them (`miss_share`) and the share of its whole mass the measured pixels of the box carry (`seen`);
a frame with `seen` under `Options::plane_support_min` is cut (`plane_frame_cut`). After the stages
`plane_lines_without_cut` counts the cut frames of the window and fits the lines again on a copy with them marked
not ok (`plane_covariance_lines`, and the D·t line through `plane_dt_line`, one function since 4.12.0 for the planar
stage D, the sphere's line and this). The headline is not touched. Theil–Sen line per component over the window → D = ½·slope; the 2 × 2
tensor's eigen-decomposition gives D_max, D_min, θ; D_iso, its SE, R² and the
virtual origin come from the ½·trace line; k′ from A·√(det Σ)·√t. On noise-free
data it is exact (D_max 0.6000, D_min 0.3000, θ 30.0°, R² 1.0000 on a
256 × 256 × 100 movie, 0.9 s with the three stacks).

**What increment 37 found and changed (numbers move → the new op starts at
1.0.0 and says so).**

1. *The per-frame rotation pinned to a bound (shared `fit_gaussian2d`).* θ is
   periodic but had hard bounds [−π, π]; an overshooting LM step was clamped onto
   π, where the ellipse is axis-aligned and downhill points outside the bound —
   it never left. Measured over 40 Poisson realisations (baseline set): **30–34 %
   of frames ended at θ = π exactly** at a ≈ 290-count peak (19–27 % at ≈ 2900,
   0 % noise-free); median D_max −3 % (θ 30°) / −7 % (θ 60°), θ RMSE 15° / 42°.
   (A finite-difference-step hypothesis was tested — a 1e-3 seed changed
   nothing — and rejected.) θ is now unbounded and wrapped to (−π/2, π/2]
   (`wrap_half_turn`), in `fit_gaussian2d` and `fit_multigaussian2d`. After: 0
   pinned frames, median D_max 0.6017 / 0.5969, θ RMSE 3.3° / 2.5°, D_max RMSE
   0.056 → 0.024. The delivered sample movies are all θ = 0, which is why it
   never showed. **PSLocalisation** calls the same function: its reported angle
   is now wrapped as well (its tests pass unchanged; its own pass follows).
2. *SPC read the raw frame counter.* On a 3-plane photon table the old branch
   kept 391 822 of 1 204 900 photons (67.5 % dropped), all three planes
   interleaved as time in ONE series, the other two planes NaN: D_iso 0.299
   (R² 0.65) at Tbin 1, and at Tbin 3 a confident **0.2064 ± 0.0001, R² 1.0000**
   against 0.455 / 0.676 / 0.899. With no Z it summed the Tbin frames where ND
   averaged (A = 3.002×, D a little different). The collector is now the 1-D
   analyser's `psdiff::KymoSource` (one collector for both; `collect_frames`
   assembles frames from its lines): `spc_split_frame`, count ÷ Tbin, every
   plane → SPC == ND **bit for bit**, every parameter, every plane, and the
   `_sub` stack. SPC XZT (photons with a Z axis and one line) was refused; it
   runs now.
3. *Uncalibrated time.* `_SvsT` claimed "1000 ms" per bin; all four time axes
   are now bins (unit `bin`), and carry the bin **centres** in `origin`, so a
   reader needs no Tbin to place a point (the dialog reads the axis).
4. *Region.* `rois` through `psdiff::resolve_region` under `RegionRules`
   (`allow_xt=false`, second axis Y or Z): rectangle = box, other shape = NaN
   mask inside its bounding box, union, a region on another plane counted and
   named in the note; `roi_x0..y1` the fallback; T from the panel only (Kai,
   2026-09-19). The centre is reported in the input's pixels, not the box's.
5. *Outputs.* `_sub` is handed out by `fit_plane` itself (new optional
   argument — no second subtraction); `_fit` is `plane_model_residual`: per bin
   the Gaussian whose covariance is the FITTED LINES' value Σ₀ + 2·D·t at the
   shared centre, least-squares amplitude + offset over the finite, unsaturated
   samples. It is deliberately the *tensor result* drawn back, not the per-frame
   free fits: the residual then shows where linear covariance growth fails.
   Since 4.11.0 (108b) both models draw it over the fit window only (`eff_fit0`
   … `eff_fit1`, outside the baseline); the point-source model with
   `amplitude_tie` off takes each frame's least-squares amplitude for the
   line's kernel shape.
   `fit_plane` gained reporting-only fields (per-frame centre/offset, the lines'
   intercepts, the windows, `n_fit`); nothing feeds back into the estimate.
6. *Refusals and warnings.* canApply needs a real 2-D frame (a line scan is no
   longer claimed); a too-small box is refused with its size; an all-zero movie
   / empty table / missed source runs to a NaN tensor with the reason on stderr
   and in the note. A tensor whose lines are not lines is reported as measured
   with a WARNING (note + stderr + the dialog's readout): D_min ≤ 0, **or**
   R² < 0.5, **or** fewer than half of the window's non-baseline frames fitted.
   The first delivery warned on the sign of D_min alone and its test asserted
   that sign on a box of Poisson noise — a coin toss: gcc's draws gave −0.10,
   MSVC's a positive slope (Kai's first 0.2.98 ctest, 129/130). The test
   (`PSD2D.NoSpreadingSpotSaysSo`) now uses deterministic movies only: an empty
   corner (NaN tensor + reason), a shrinking spot (D = −0.4 exactly, warned), a
   jittering width (D > 0, R² < 0.5, warned), the clean movie (no warning).
7. *Compatibility.* `PSDiffusion` forwards `mode=point_source_2d` (making its
   own defaults Tbin 3 / source_size 10 explicit); the node it records is
   `PSDiffusion2D`'s. The dialog's `input_is_own_result` (now virtual in
   `OpDialogBase`) also owns 0.2.97's `PSDiffusion`+mode results.

**Dialog.** §8 frame: `enable_analyser_frame()`, an `AnalyserPane` whose result
view is the tile strip + plot (`show_result_view()` at build), Calculate = the
op, `on_preview_ready` / `on_preview_committed`, `keep_open_after_apply()`,
`shown_params_` stale tag wired to every widget in the group, real
`load_params` (recorded `rois`, or 0.2.97's bounding box matched to a region;
a missing region → false, the amber banner). The old dialog ran `fit_plane`
live and disagreed with Apply four ways, all measured on 0.2.97: uncalibrated
Tbin 3 (0.600 "px²/s" shown, 1.80 per bin written), t₀ at Tbin 3 (2.21 s vs
3.21 s), **the region ignored by the preview** (0.62/0.29 shown, −0.06/−0.19
written), one channel fitted where Apply summed two. The harness
(`output/agent/harness/psd2d_gui37.cpp`) asserts item-for-item equality with a
direct op run in those four cases.

**Accuracy (test `PSD2D.AccuracySweep`, 12 realisations each, D_iso/0.45).**
peak ≈ 58: median 1.089 (RMSE 0.186) whole record at increment 37 (since 37b ≈ 1.12, RMSE ≈ 0.23), 1.045 (0.150) window closed
at bin 17 · peak ≈ 290: 1.001 (0.031) · peak ≈ 2900: 1.002 (0.008).

**Release auto-detection (37b, op 2.0.0).** `psdiff2d::step_in_trace` +
`detect_release` (`core/math/psdiffusion2d`), `auto_detect` default on, filling
only UNSET windows (baseline = 0 … onset − 2; fit start = end of the rise +
max(2, its length), the 1-D analyser's rule), per plane, on the boxed frames.
Outputs gain `onset`, `detect_z`; the note says where and how (frame mean / most
active spot) or that nothing was found (then a WARNING).

*Why not the 1-D `detect_ejection` on the frame-mean trace* — measured first
(`psd2d_detect.cpp`, 30 realisations per condition, 50² and 128², release at bin
8, background 10, peaks 800 → 5, read noise 0 / 3 / 10, three amplitude laws):
it **invents a release in 27–29 of 30 movies with no source** (no significance
test); it **fails on a step-shaped trace even at a trace SNR of 150** (19/30
exact, errors of +50 bins — it is peak-based, and its baseline level is "the
lowest half of the pre-peak bins", which on a plateau are plateau); and below a
trace SNR of ~25 it walks up to 5 bins early. (Both weaknesses exist in the 1-D
analyser too — latent there because a line scan's trace always decays as 1/t and
a recording always has a source. Recorded, not changed: that estimator is
closed.)

*The detector.* A scan statistic for a RISE at bin k: the mean of the w ∈ {1, 2,
4, 8} bins from k against the mean of up to 16 bins before it, over its standard
error; σ from the MAD of first differences (blind to the one step and to a slow
decay; when more than half the differences are equal — an alternating or a
noise-free trace — the mean absolute deviation without the largest difference
decides which); threshold z ≥ 6·(1 + 5/n_diff). Pass 1: the frame mean. Pass 2:
the mean over a 5-px disk round the most active spot (per pixel, the largest
3-bin running mean above its temporal median, 3 × 3 smoothed) — the total image
wastes the signal (128², peak 50: frame-mean trace SNR 4 against a pixel SNR of
15). The more significant pass wins.

*Measured.* Every answer at peak ≥ 20 counts is the exact bin, for all three
laws, both frame sizes, read noise ≤ 3; at read noise 10 it is exact down to peak
50 and answers half the time at 20. Below that it goes silent, not wrong: of 3240
source movies it answered 2451, 2445 of them at the exact bin, worst error 3
bins (at a 20-count peak under read noise 10). False alarms: 0 in 1500 null movies
of 60 frames, 2 in 1500 of 20 frames. On the 36 template files (import → op with
nothing set): the release at bin 8 in 35 (the 36th — a 20-count step under read
noise 10 — silent, warned); tensors within a few % of 90 / 40 / +30° wherever
R² > 0.9. The delivered `sim_ps2d_*.tif` now read R² 0.99 with nothing set.

**Template data.** `sample_data/sim_ps2d_templates.py` (numpy only; its own
minimal ImageJ-TIFF writer, so it runs on the mount and no binary crosses the
delivery pipeline) → `sample_data/sim_ps2d_templates/` — 36 movies: three
amplitude laws × peak 800 / 200 / 50 / 20 × read noise 0 / 3 / 10, a ROTATED tensor
(90 / 40 µm²/s at +30°), md5-identical in the sandbox and on Kai's machine.

**Open (Kai's decisions).** The ζ-offset D_z from the amplitude time course
(model doc §3.3). (The automatic fit END, open here at 37b, came with 4.7.0's
point-source end and 4.11.0's end from the total intensity trace.)

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
