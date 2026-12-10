# Time-resolved anisotropy (RT)

*FIR, here and in the program, is the **finite instrument response**: the instrument's own response to the
excitation pulse — the IRF of other programs. The parameter names keep `irf`.*

**What it does.** Measures rotational anisotropy — how a molecule tumbles — from
two polarised views (parallel and perpendicular) of the fluorescence decay. It
recovers the starting anisotropy (r0), the rotational correlation time (how fast
it tumbles), any residual anisotropy left when tumbling is hindered (r∞), and the
fluorescence lifetime.

**When to use it.** Polarisation-resolved (anisotropy) FLIM, where you record
parallel and perpendicular channels. Use it to probe binding, viscosity,
molecular size, or homo-FRET.

## At a glance

**What it is for.** RT measures rotational anisotropy from two polarised decays,
parallel and perpendicular: the starting anisotropy, the rotational correlation
time, the residual anisotropy and the lifetime. It works on dense images and on
photon (SPC) data. This manual covers two operations: `RT`, the reconvolution
fit, and `RT_phasor`, the closed-form phasor solve with no optimiser.

**When to use it — and when not.** Use `RT` for the quantitative fit, with
`chi2` and error bars. Use `RT_phasor` for the fit-free route and its phasor
workspace (see *The RT-phasor analyser* below). Run both as a cross-check: they
fail in different ways. For a lifetime without polarisation use `ExpFit` or
`Phasor`. Both need a decay axis and two polarisation channels or frames; `RT`
refuses when `par_channel` or `perp_channel` points past those the item has.

**Choosing the parameters.** `NA` and `n_immersion` come from the objective.
Measure `G_factor` on a freely rotating reference; `g_mode: gate` derives it
from the data and is not valid for a hindered rotor. Load the measured response:
`irf` for one detector, `irf_par` and `irf_perp` for two, never one in place of
the other. On the `RT` fit, fit the FIR shift (`irf_shift_auto`); do not set it
from the peaks. Set `incomplete` when the decay has not finished within the
window. With `n_theta: 2` use `global_theta: fix`. The rest are in the two
*Parameter reference* tables below.

**What you get, and how to read it.** One map with a plane per parameter. `RT`
gives `r0`, `theta_ns` (ns), `tau_ns` (ns), `rinf` and `chi2`, then the
components, the error bars and `G_used`. `RT_phasor` puts `g` and `s` (the
intensity phasor) first. The note gives the medians over the pixels that have a
value (`RT`: `r0`, `theta_ns`, `tau_ns`, `rinf`, `chi2`; `RT_phasor`: `g`, `s`,
`r0`, `theta_ns`, `tau_ns`). The metadata holds the median of every plane under
`root|result|RT|<plane>_median` or `root|result|RT_phasor|<plane>_median`, and
the pixel count in `pixels`. Since RT 3.22.0 the `chi2` of the one-response fit
(one FIR, or the fitted Gaussian) reads about 1 for a good fit; before, it was
too large by 1/B_s² (7.55 at NA 1.2 / n 1.33). No other number changed. A
`theta_ns` on the edge of its band is NaN. A map with `tau_ns` but NaN
anisotropy planes and a large `chi2` points to a misplaced response: see *FIR
shift* below.

**The fitted curve, saved with the result** *(0.2.181, increment 94; Kai: "the fitting analysers need to produce the fitted curve").* The dialog's **Save fit curve** box (in the button row; on by default, and the setting is kept for the session) saves the curve the readout shows as a second item beside the result, `<name>_rt_fit`: the `parallel` and `perp_x_G` decays and the anisotropy `r`, with `parallel_model`, `perp_x_G_model` and `r_model` when a fit stands, as named columns against t (ns). In the viewer it is a curve item — one trace per column, the `model` column drawn over the data — and in the metadata `root|result|RT|fit_curve` = 1 marks it; it is the fit of the **region** the readout fitted (the pixels the dialog pooled), not a per-pixel fit, and a batch run, which has no dialog, gives the maps only, and so does a result kept from a **Calculate** (Calculate, then Apply: that path does not save the curve). Untick the box for a run whose curve you do not need.

## In detail

**Output.** Per pixel: r0, the rotational correlation time (`theta_ns`), the lifetime
(tau), the residual anisotropy (r∞), a fit quality number, the peak total
intensity — and the individual rotational components: each component's amplitude
and time (gamma1/theta1 for the slower one, gamma2/theta2 for the faster one),
matching the per-component maps the original MATLAB TR_FAIM produced — plus
G_used, the G-factor actually applied to each pixel, so a derived G is always
inspectable.

**Dialog parameters.**

- **NA / immersion index** — the objective numerical aperture and immersion
  medium. High-aperture objectives mix the polarisations; the correct optical
  weights are computed from these (replaces the old crude high-NA toggle).
- **G-factor / G source** — corrects for the instrument's different sensitivity
  to the two polarisations. Standard practice: estimate G **manually** — from a
  free-medium (free-dye) area of the image, or from the two detectors'
  instrument-response functions — or derive it **automatically per pixel**
  (*gate map*). *manual* uses the value you set; *gate* derives a single G from
  the data — where the anisotropy has decayed to ≈ 0 the parallel/perpendicular
  ratio IS G, so the ratio over a window there measures it (Σgate I∥ / Σgate I⊥
  on the whole-image sum; leave the gate window's **A** down (0/0 in a batch) and
  RT picks the window itself); *gate map* computes that ratio per pixel (whole-image fallback) for
  instruments whose G varies across the field. The readout previews the derived
  G **and the window it came from** live, the window is drawn on both plots, and
  the `G_used` output records what was applied per pixel.

  ⚠ **Two things a gate cannot do.**

  *It cannot be placed at the end of the window.* Until v3.4.0 the automatic
  gate was the last 10 % of the TCSPC window, on the reasoning that late in the
  decay r → 0. That is true of the decay and false of the measurement: the far
  tail of a real curve is dominated by the **FIR's own tail re-imaging the
  peak**, and the peak is where the anisotropy is at its maximum. On the §3.6
  template FIRs 2.4 % of the parallel response and 2.1 % of the perpendicular
  one lies beyond bin 100 of 256 — different tails, each carrying peak photons
  whose I∥/I⊥ is ≈ 4.7 rather than 1.2 — so the measured ratio falls to G around
  7–9 ns and *rises again* after it. Measured against a true G of 1.200 the old
  rule returned 1.412 (+17.7 %) on the plain template and +72 % on the worst
  case, and **r0 tracks G almost 1:1**, so it read as a fit offset of the same
  size. (Checked: it is not wrap-around — circular and linear convolution of the
  same model agree to four decimals.) The automatic gate is now the post-peak
  sliding window with the *smallest* ratio, which is where the anisotropy has
  gone and the FIR tail has not yet taken over: +0.8 % to +4.2 % on every
  template with r∞ = 0.
  **With *Incomplete decay* on** *(3.24.0)* the automatic gate is instead the
  **baseline before the rise** — the previous pulse's tail, later after the
  pulse than anything behind the peak — from the first live bin of the window
  to just before the rise. The result's note says which G ran and where it was
  read ("G 0.881 from the gate, bins 14-30 (0.68-1.46 ns, the baseline before
  the rise)").

  *It cannot work at all when r∞ ≠ 0.* With a residual anisotropy there is no
  time at which the two channels see the same thing, and the ratio floors at
  G(a+b_p·r∞)/(a+b_s·r∞) — measured **1.84 for a true G of 1.2** at r∞ = 0.20.
  That is a property of the experiment, not of the estimator. Measure G on a
  freely-rotating reference and use *manual* for hindered rotors; RT warns when
  a gate mode is combined with a free r∞.

  **Background** still matters: the gate ratio is computed on the raw decays, so
  an uncorrected background pulls it toward 1.
- **Response and ⊥ response** *(0.9.76; three Load… rows for a text column until
  then)* — the measured instrument response, picked by where it is: a **decay
  item of the data tree** (a foil recording imported beside the data — its items
  lead the list), **from a file…** (read through the loaders: a foil `.sdt`
  needs no import) or **from a text column…** (a 1- or 2-column text file, the
  last column the value, bin for bin on the data's bins). An item or a file is
  put on the data's time axis by time with the counts kept (*The response from
  an item or a file*, below); the caption beside the row says what was taken
  (counts, width) and its tooltip the whole of it.

  Which rows are filled says which experiment you did, and RT takes a different
  path for each. The second row on **same as the first** is *one response for
  both channels* — a **single-detector** measurement (one detector, one
  response, the analyser rotated between two sequential acquisitions), or a
  two-detector day whose response was not taken with both detectors. *Two
  responses* is a **two-detector** measurement, each channel convolved with its
  own. Picking one decay of a foil file that gave two sets the second row to the
  file's other decay by itself (block order: block 0 is the parallel port); a
  source that holds both decays — the file itself, a two-channel item — reads
  **paired** in the second row. **A response belongs to its detector — its data
  channel:** exchange the *Parallel index* and *Perpendicular index* boxes and
  the two responses go with their channels, whichever way they were picked (the
  two rows change places; nothing is written on the item). A second row picked
  by hand is not moved by a later pick in the first — a second row the rows set
  themselves (the first's partner by block order, as a dialog shows it on an
  item that keeps such a pair) follows the next pick in the first *(0.9.78)*.
  The **decay** box beside the first row shows
  when a source holds several decays and one is taken: a single-detector foil
  file holds two, the second the detector in use (decay 1). With two sources in
  the two rows the box chooses among the decays of the source that holds
  several; a source of one decay gives that one *(RT 3.26.1)*. **A foil file whose
  name says *para* or *perp* is one detector's** *(0.9.77; Kai: "just duplicate
  the same fir for both channels")*: nothing is paired within it — picked as a
  file, the second row stays *same as the first* and the decay box comes up on
  the file's brightest decay (the detector in use); picked as one of its
  imported decay items, the second row stays *same as the first* too. The word
  stands on its own in the name (`…_para_910nm…`, `cell1-2perp_047`; a name with
  both words is a two-detector name, and `FIRpara_01` is not recognised): a
  single-detector foil file named otherwise is still set by hand.

  **The pick is kept with the data item** — written on it when you pick, saved
  with the session or the `.fimas` file, inherited by what is made from it — so
  the dialog comes up with it the next time, and so do RT_phasor's and ExpFit's;
  **none** clears it. **Apply keeps it too** *(0.9.77; Kai: "we often deal with
  the data from the same set and they are likely to use the same fir")*: select
  the next cell in the tree with the dialog open — the rows stay as they are —
  and Apply (or Calculate, then Apply) writes the response on that item when it
  keeps none. An item that keeps a response shows its own in the rows and is
  never overwritten by an Apply; only a pick replaces it.

  **A response once set is the default** *(0.9.78; Kai: "once the FIR file or
  dataitem has been selected and set in the dialogue, assume it to be default
  and pass it onto subsequent analysis unless the end user changes it")*. A
  **new** dialog — this one, RT_phasor's or ExpFit's — that comes up on an item
  that keeps no response shows the response **last set in the session**: the
  last pick in any of the three dialogs, or the response the last Apply ran
  on. Nothing is written on the item until you pick there or Apply. An item
  that keeps its own shows its own. **none** is a pick like any other: it
  clears the default, and the dialogs that follow come up with *none* until a
  response is picked again or an Apply runs on one. The rows also go with an
  **open** dialog onto the next item **whatever they hold**: a response the
  last item kept whose own item is not in the session goes on by its file when
  that is still where it was (the step names the file again), else as its
  counts (the row reads *… · its counts*; the step is sent the arrays, and
  Apply keeps the decays as they were kept). Two limits: rows that say *none*
  in an open dialog stay *none* (the default is for a new dialog), and a
  response given **bin for bin** — a text column, a stored step's arrays with
  no grid of their own — goes on only onto an item with the same decay axis
  (on another the rows go to *none*: its bins are not that item's). A pair
  kept for other channels than the dialog's two (a three-channel item) is
  taken in its order. A new or reopened session starts with no default; it is
  not saved with the session.

  The step names the source (`irf_par_source` +
  `irf_perp_source`, or `irf_source`, by uuid; a file by its path), so *Copy
  parameters* into a batch carries the response items into every lane — except
  where the rows read *kept with the item* (the response's own item is not in
  the session): that step names nothing and runs on the copy its item keeps, so
  in a batch over other files name the foil file or import it. A result
  reopened shows its step's sources when they are in the session, else *stored
  with the result* (the step's own arrays run again).

  ⚠ **Do not stand one in for the other.** Feeding a two-detector recording a
  single shared FIR models both channels with one response when they were
  measured through two, and the error lands on the parameters.

  `RT_detector_modes.fimas_session` is the set for testing exactly this: the
  same seven conditions built **twice**, as adjacent `..._1DET` / `..._2DET`
  pairs. Both modes share `irf_parallel.asc` as the parallel response, the
  single-detector items use it for *both* channels, and the two members of a
  pair share a noise seed — so the parallel channel is bit-identical between
  them and any difference in the fitted parameters is the detector model and
  nothing else. Measured at RT v3.5.0, r0 lands within ±0.4 % of truth in both
  modes and the two agree with each other to within 0.6 %.

  `RT_mixtures.fimas_session` (`output\rt_mixtures`, with the same two
  responses) is the set for **mixtures**: five two-detector items, one per
  model — 1τ+1θ (θ ramping across x, τ across y), 1τ+2θ, 2τ+1θ, 2τ+2θ
  non-associated (lifetime fraction across x, rotor fraction across y) and
  2τ+2θ associated (each species its own τ and θ) — with the second
  component's amplitude fraction running **5 % → 95 % left to right**
  (f = 0.05 + 0.90·x/31), lifetimes 1.5 / 4.5 ns, rotors 0.8 / 3.2 ns, r₀ 0.40,
  1000 peak counts. Measured with RT 3.16.0 and the model each item calls for,
  every ramp comes back (per-column medians: θ ramp rms 0.02 ns, fractions
  rms 0.01, τ ramps rms < 0.01 ns; the README has the tables). Two things it
  shows that a uniform image cannot: a **one-rotor fit of a two-rotor mixture
  reads 7 % under the r₀-weighted mean** mid-ramp, and **the non-associated
  model on associated data** returns θ 3.95 / 0.50 for 3.20 / 0.80 while its
  per-pixel χ² (1.10 vs 1.13) says nothing — the pooled decay does (χ² 1.77
  vs 1.20). A wrong model is caught on the aggregate, not the pixel.

  ⚠ **The single-detector θ reads slightly long, and it is the fit, not the
  data.** The one-FIR route fits the unmixed product
  `ir = k·(A_p·I⊥G − A_s·I∥)`, a **difference of two independent Poisson
  channels**, so its weight is its own propagated variance
  `∝ A_p²·G·I⊥G + A_s²·I∥`. Before v3.5.0 it used `1/√(I∥ + G²·I⊥G)` — no
  aperture factors, and G² where the propagation gives G. A wrong *relative*
  weight between the channels biases a non-linear fit while the counts are low
  and stops mattering as they rise.

  Corrected in v3.5.0, and measured against the two-detector path on identical
  data: the bias is **roughly halved** (at 200 peak counts, +2.3 % → +1.4 % on
  one condition, +2.7 % → +1.6 % on another; at 5000 counts it was ~0.1 % either
  way). It is **not gone** — the remaining part is the two-stage structure
  itself, which treats the fitted τ as exact when handing it to the anisotropy
  fit, and that fix is queued with the error-bar work.

  What is left is far inside the per-pixel spread (σ(θ) ≈ 11 % at 200 counts on
  a free rotor), so it matters for a θ pooled over a large region and not for a
  single pixel. **For a hindered rotor with r∞ free, θ is not well determined by
  either path** — measured σ(θ) = 0.83 ns against a 1.5 ns truth — so do not
  read a few percent into it there at all.

- **FIR shift / Fit the FIR shift** (v3.17.0) — a fixed time offset applied
  to the loaded response before it is used anywhere (reconvolution fit, phasor
  solve, the θ band, the overlay): day-to-day drift, or a grid offset between
  the response recording and the data. **The rotational fit is far more
  sensitive to it than the lifetime.** Measured on the A template (τ 2.5,
  θ 1.5 ns, r₀ 0.40, 5000 counts, one detector; the run's own reference reads
  τ 2.49, θ 1.49, r₀ 0.41): one bin (0.052 ns) too late reads θ 1.05 (−30 %)
  and r₀ 0.47 (+14 %) while τ moves 2 %; two bins θ 0.62, r₀ 0.58;
  four bins (0.206 ns) fail the anisotropy fit on **every** pixel — χ² 1220,
  Durbin–Watson 0.18, θ / r₀ / r∞ NaN across the map with only τ left standing;
  one bin too early reads θ 1.93 (+29 %). A map where the lifetime came back
  and the anisotropy did not, with a large χ² and a residual that runs in long
  same-sign stretches (DW ≪ 2), is a misplaced response, and the fit note under
  the readout now says so, with the pixel count.

  So the shift is **fitted, not read off the peaks**. Tick *Fit the FIR shift
  (whole-image decay)* and the dialog scans the reduced χ² of the reconvolved
  lifetime model over the shift (coarse half-bin grid, then golden-section, to
  sub-bin precision — the search ExpFit already used) on the whole image's
  magic-angle decay, writes the value into the shift box and locks it; the
  operation repeats the fit on Apply (`irf_shift_auto`), records it under
  `irf_shift_fit` (ns, bins, χ² at the fit and at zero, the range searched) and
  in `irf_shift_ns`. Unticking gives you back the number you had typed.
  *Since 0.9.93 the number in the locked box is the operation's own* — the
  dialog runs RT on the whole image's two decays with the settings as they
  stand and shows the shift its step records, so the box and the run cannot
  part (the shift box's tooltip says which bins the scan weighed and the χ²
  with and without the shift) — *and the RT-phasor analyser has the same box*.
  The scan weighs the fit's window under either method: the bounds given, else
  the part of the window that is a decay. ⚠ It is a fit of the lifetime model,
  so *Incomplete decay* must be right for the recording: on a decay that has
  not finished by the window's end, with *Incomplete decay* off, the scan
  moves the response by many bins to make up for the missing tail of the
  previous pulse (−23 bins on a dual-detector file at 80 MHz) and the map is
  lost. Measured:
  a response rolled three bins late is recovered to −2.99 bins (truth −3) and
  θ / r₀ return to the reference to 0.01; on the true response it fits 0.008
  bins; on the A template with a stale 0.206 ns in the box it fits −0.000 and
  the map comes back (θ 1.487 ± 0.037, r₀ 0.401). Fit it with *Incomplete
  decay* on when the decay wraps: under linear reconvolution the search
  compensates the wrapped tail with a small shift instead (measured θ 1.516
  for 1.494 on the same data; identical to the zero-shift run once periodic).

  ⚠ Earlier builds had a *Peak-align* button that set the shift from the
  decay's peak against the response's peak. That is **wrong by construction**
  — a convolved decay peaks *after* its response, by an amount that depends on
  the lifetime (5–6 bins on the A template, where the truth is 0) — and the
  number it wrote stayed in the box after the button was released, so a run
  that had been fine went bad and stayed bad through every other change. The
  button is gone; the shift box's tooltip says why. If a saved analysis carries
  a shift you did not measure, tick the fit box or set it to zero.
- **⊥ response delay** (v3.29.0, `irf_perp_delay_ns`; *Kai, 2026-11-13: "there
  are some times small time delay, there should be a parameter that can be
  fixed by user. but default it to zero"*) — with **two measured responses**,
  the delay of the perpendicular channel's response against the parallel
  one, in ns: + takes the perpendicular response later than it was recorded,
  − earlier. **0, the default, takes the pair as recorded, and no number
  moves** (absent and 0 are one run, plane for plane). It is for a pair whose
  two channels were not timed together with the data — a response taken on
  another day, at another plane, through another path — or a detector path
  whose delay you know. It is applied to the perpendicular response alone, on
  top of the FIR shift (which moves both): its reconvolver's phase in the
  fit, its transform's phase in the closed form, and the peak-order check.
  With one response for both channels, or a fitted Gaussian, there is nothing
  to delay: the box is grey, and a step that carries the parameter runs as
  without it and says so.

  ⚠ **r₀ and θ hang on it, so set it from a measurement.** On the dual-detector
  file of 2025-12-15 (Bin 8 × 8, the foil's pair by its source, G 0.881,
  *Incomplete decay*), medians over the map:

  | delay | fit: θ (ns) | fit: r₀ | closed form: θ (ns) | closed form: r₀ |
  |---|---|---|---|---|
  | −20 ps | 0.106 | 0.496 | 0.125 | 0.403 |
  | −10 ps | 0.120 | 0.425 | 0.140 | 0.349 |
  | −5 ps | 0.130 | 0.390 | 0.150 | 0.323 |
  | **0** | **0.141** | **0.357** | **0.160** | **0.297** |
  | +5 ps | 0.155 | 0.325 | 0.174 | 0.273 |
  | +10 ps | 0.172 | 0.296 | 0.188 | 0.252 |
  | +20 ps | 0.211 | 0.245 | 0.227 | 0.210 |

  Ten picoseconds — a fifth of a time bin — is 0.05 to 0.07 in r₀ and 13 to
  22 % in θ (the closed form 13–18 %, the fit 15–22 %). On a twin of that file
  whose perpendicular response is handed over 9.8 ps early, θ reads 0.130 for
  0.146 and r₀ 0.399 for 0.345, and the delay set to 9.8 ps returns both to
  the fourth decimal, in the fit and in the closed form (and at ±1 and ±2.5
  bins, under periodic and linear reconvolution — the review's probes).

  **This version does not fit the delay; a scan by hand is a pointer, not a
  measurement.** On a model twin whose delay is zero the fit's reduced χ² has
  its minimum at zero — shallow at ordinary counts (0.942 at 0, 0.947 / 0.949
  at ∓10 ps, 0.99 / 1.01 at ∓30 ps for 54 000 counts a pixel; 0.94 → 1.00 at
  10 ps for 500 000). On the real file the same scan has its minimum near
  **−25 ps** (median χ² 1.300; 1.330 at 0, 1.342 at +5 ps, 1.40 at −80 ps),
  where the fit reads θ 0.10 ns and r₀ 0.53. That is what the file's χ² points
  to — the perpendicular response about 25 ps earlier than the foil recorded
  it — but the model does not fit this file (χ² 1.30, not 1), and a model that
  does not fit pulls such a minimum: check it against a measurement of the two
  paths before using it. And no one delay brings the fit and the closed form
  together on this file: their r₀ differ by 0.09 at −20 ps, 0.06 at 0 and
  0.035 at +20 ps, their θ by about 0.02 ns throughout.
- **With no FIR** and **Auto FIR width (FWHM)** (v3.30.0, 0.9.88; until then a
  tick box, *Fit a Gaussian FIR when none is loaded*) — what RT uses when no
  response is given at all:
  - *Fitted Gaussian (centre and width)* — **the default** (`irf_model:
    "gaussian"`; the rule from v3.12.0 to v3.29.0 and again from v3.31.0,
    0.9.89 — Kai, 2026-11-15): centre t₀ and width σ both fitted to the whole
    image's magic-angle decay. It is then used exactly as a loaded 1-det FIR:
    the reconvolution fit, the phasor's deconvolution, the θ band. It reads a
    Gaussian response of any width (the tables in *Design & implementation*).
  - *Auto FIR (Gaussian, width)* — `irf_model: "assumed"` (the default in
    v3.30.0, 0.9.88, alone): a simulated Gaussian of the width in the box
    beside it (170 ps, Exp Fit's and Phasor's assumed width; set your own
    system's — `irf_fwhm_ps`), its **centre fitted** to that decay with the
    width held. For when the instrument's width is known. The width belongs
    to this choice alone: a step that gives `irf_fwhm_ps` under the fitted
    Gaussian does not use it, and its note says so.
  - *None* — `irf_model: "none"`: no response, the r(t) estimators.

  Either Gaussian is used **only if it fits better than no response at all**
  (2 % on reduced χ²), so on data with no rise nothing is invented — the row
  then reads "none — Gaussian refused (χ² … vs …)". The response row shows the
  response **as soon as the dialog has the data** — "fitted · 291 ps ·
  2.174 ns", or "auto FIR · 170 ps · 2.150 ns" (width, then centre; a leading ⚠
  when the decay looks incomplete and *Incomplete decay* is off), with t₀, σ and
  both χ² in its tooltip — and follows NA, G or its gate, the lifetime count,
  *Incomplete decay*, the fit window and the row itself: it is the operation's
  own (the dialog runs RT on the whole image's two decays to get it), so the
  preview, the phasor check plot and the θ band are right before Calculate.
  Until 0.9.88 they were empty before Calculate and showed the last run's
  response after a parameter moved. The stored result records it under
  `irf_synth` and keeps the trace as `irf`; it is the operation's, not yours:
  it is made again on every run from the dialog and never sent back as a
  loaded FIR.
  ⚠ A Gaussian is not a detector. On the dual-detector file of 2025-12-15 —
  two responses of 263 and 223 ps, each with a tail — either Gaussian reads the
  lifetime 4.5–4.6 ns and no fast rotor, where the two measured responses read
  3.32 ns and 0.144 ns. Give the measured FIR when there is one.

  Measured on convolved 8×8 fixtures at 300 peak counts (truth r₀ 0.35): r₀
  0.307 → 0.348 on a 2.1-bin pulse, 0.274 → 0.351 on a 5-bin one, in both
  cases within 0.003 of the run with the *true* response loaded. ⚠ On a
  response with a **tail** (afterpulsing) it recovers r₀ but reads θ ~12 %
  *long* — a Gaussian covers a tail by sitting late and wide. If your detector
  has one, measure the FIR. ⚠ If the run warns that the decay looks
  incomplete, tick *Incomplete decay* — under linear reconvolution a wrapped
  tail is read as a 4× broader pulse, and the fit is only trusted here because
  the periodic one was tried alongside and won.

  ⚠ Also from v3.12.0: the **FIR shift now reaches the phasor solve**. Before,
  the reconvolution fit applied it and the closed-form phasor (AB-plot `theta_ns`,
  the fit's `phasor_theta_ns`) read the FIR unshifted, so with a loaded FIR and
  peak-align on the two used the response at different offsets — measured at
  1.60 → 1.94 ns on θ for a 0.15 ns shift left unapplied. A phasor θ from an
  earlier version with a non-zero shift will move on re-run, toward the fit's.
- **Bin radius** — pools each pixel with its neighbours (a (2r+1)×(2r+1) box)
  before fitting. Use it for low-count data: anisotropy needs many photons, and
  binning trades resolution for fit stability. Works on photon-list (SPC) data
  without expanding it.
- **Lifetime source** — where the fluorescence lifetime comes from. *global fix (pooled τ)*
  is the default: RT fits the lifetime ONCE on the whole image's pooled decay
  and holds it for every pixel, solving only each pixel's amplitudes. The
  lifetime is a nuisance parameter here — it exists so the anisotropy fit is
  right — and pooling the image's photons is the single biggest accuracy gain
  available (measured: 0.275 ns of scatter per pixel at ~3 counts/bin, against
  0.034 ns pooled over 64 pixels). The lifetime map is then constant, which is
  honest: one lifetime was fitted. *global seed* fits the same aggregate but
  uses it only as each pixel's starting guess — a convergence aid that buys no
  accuracy. *Per pixel* fits each pixel alone; use it when the lifetime really
  does vary across the image and there are enough photons per pixel to see it.
- **Fit window** — the first and last bins of the lifetime and anisotropy fits,
  stacked one above the other with their own **A** buttons.
  *Start*, left automatic, is the peak of the whole-image aggregate decay. It is
  never the individual pixel's peak: with a handful of counts per bin, the
  brightest bin in one pixel is usually the bin that fluctuated high, and
  starting there biases the fit. Set it by hand when you know where your rise
  ends.
  **With a FIR** *(3.23.0)* the fit describes the rise, so the automatic start
  is the beginning of the window — or the first bin after the blank stretch a
  TAC window begins with — and the automatic end is the end of the window, or
  earlier where the whole image's decay stops being a decay: a TAC window's last
  bins fall away, and in reversed start-stop the counts *rise* before they do.
  The result's note says which bins were fitted ("the first 14 bins are blank,
  the counts rise before the end (the last 39 bins); fitted bins 14–216").
  A start or an end set by hand is the window, with or without a FIR. See
  *The live window* under Design.
  *End*, left automatic, is the last bin of the TCSPC window. Pull it in when the
  late tail is contaminated — afterpulsing, a wrapped next pulse, a detector
  artefact. Those bins carry almost no signal and, weighted by 1/√counts,
  disproportionate leverage. ⚠ The end works by **zeroing the weights** past that
  bin, not by shortening the decay: the reconvolved model still has to be built
  over the whole window, so truncating the input would change the model rather
  than the range being fitted. Excluding a contaminated last quarter is worth a
  measured 2 % on θ on a fixture with a 2 %-of-peak one-sided pedestal — smaller
  than it sounds, because the pedestal raises the counts it sits on and so
  down-weights itself.
- **Weighting** — how the lifetime fit weights each time bin. ⚠ The Poisson
  options assume your data are **photon counts**. *Poisson (model)* (Pearson) is
  the default and the right choice for counts; *Poisson MLE* is the full
  likelihood, worth its ~1.6× time only below ~3 counts per bin. *Poisson (data)*
  (Neyman) is what RT used
  before and is kept only to reproduce an older analysis. *Unit* is for data
  that are not counts — normalised, scaled, or otherwise rescaled to small
  amplitudes — where a Poisson variance model does not apply.
- **Refine passes** — two-FIR fits, and the no-FIR *joint* estimator: how many
  passes of the alternating intensity/anisotropy refinement to allow. It stops on
  its own once the numbers settle; the default of three is where it converges.
  (The joint no-FIR path used to take one pass — see the v3.13.0 note below.)
- **r(t) estimator** — with no FIR at all (`irf_model=none`, or the Gaussian
  refused): *ratio* inverts to r(t) per bin and fits that curve; *joint* fits
  the two raw channels together with an identity response; *combine* forms the
  magic-angle sum and the difference and fits the difference. ⚠ *joint* and
  *combine* are the **same estimator** when the responses are identical, and
  since v3.13.0 they measure as one. Nothing separates the three by much; the
  default stays *ratio*. What does separate results is **Fit r∞** — read on.
- **Which channel is the parallel one** *(3.25.0)* — on a dual-detector B&H
  file block 0 is usually the parallel port. With the two responses loaded RT
  checks the order on the whole image's decay: the parallel channel reaches
  its peak before the perpendicular one, so I∥ / I⊥ falls across the top of
  the decay. When it rises instead — beyond what the two responses alone
  give — the result's note says the two channels may be the other way round:
  exchange *Parallel index* and *Perpendicular index*, and the two responses
  with them. RT does not exchange them itself. (With one response or none
  there is no such verdict — two detectors without their responses have an
  unknown delay; the ratio at the peak against the gate is still read.)
- **θ band** (rotational time limits) — the smallest and largest rotational correlation
  time the fit may return. Left automatic, the smallest is **a quarter of the
  FIR's width** (a quarter of its FWHM, the wider of two responses; *3.25.0* —
  half of it in 3.24.0, the full width before) and the largest is four times the TCSPC window (anything slower
  *is* the residual anisotropy). Set the smallest by hand to let a faster rotor
  through — a rotation well under the response's width is measurable only with
  many counts — or to keep the fit off one. **When many pixels have r₀ and no
  θ, the rotor sits at the floor**: the pixels that do have a θ are then the
  upper part of the distribution and their median reads high (0.177 ns for
  0.145 on the dual-detector file below, with the floor at 0.146 ns) — lower
  the floor. When a quarter or more of the fitted pixels come back on a bound,
  the result's note says how many and on which bound *(3.25.0)*. The closed form
  — the AB-plot, RT_phasor, and the `phasor_theta_ns` plane beside a fit — runs on
  the same band *(3.28.0; it kept the full width until then, which stood above a rotor at
  half the response's width)*. These are not cosmetic: without them a short
  rotational component silently collapses — see "A short rotation used to
  collapse" below.
- **θ starts** — how many starting guesses the rotational fit tries
  across that range, keeping the best. One is not enough; the default of four
  costs little and is what the recovery sweep was validated with.
- **Parallel / perpendicular source** — whether the two polarisations are stored
  as two channels (usual) or two frames, and which index is which.
- **Method** — *Fit* (default) inverts r(t) and fits it; *AB-plot* is the
  fit-free phasor route. **Give AB-plot a FIR and it stops being just a
  screen**: it then divides each channel by that detector's own instrument
  response and solves the lifetime, the rotational time, r0 and the residual
  anisotropy in closed form, with no optimiser at all. Without a FIR it is
  Clayton's original uncalibrated AB-plot, as before.
- **Harmonics** — how many phasor frequencies the closed-form solve uses. Left
  **automatic** (the default since *3.28.0*: `n_harmonics: -1` in a batch, *automatic*
  in the dialog's *Phasor harmonics* box) it is **every harmonic the response still
  passes** — the first eight, as far as the response keeps at least half the
  modulation it has at the first, the weaker of two responses deciding, and never
  fewer than two (three with two rotors). It is one count for the run, the note
  says which, and no pixel chooses its own. A short rotation is carried by the high
  harmonics (a phasor resolves a decay best where ω·(that decay) ≈ 1): on a 12.5 ns
  window two harmonics hold the product (r₀ − r∞)·θ of a 0.15 ns rotor and almost
  nothing that splits it — measured on twins of a dual-detector file, 0.227 ns on
  64 % of the pixels for a true 0.146, where the eight the response passes read
  0.152 on 93 %. A broad response cannot deliver them: divided by a small number
  the high harmonics outvote the rest (a 2.2 ns response and eight harmonics put a
  θ on a fifth of the pixels, and a wrong one), so the count stops where the
  response does — four at 1.2 ns, two at 2.2 ns. A number in the box (1–8) is
  taken as given: one plus the DC term fixes the rotational time and r0 with r∞
  held at zero; two or more are needed to solve r∞ as well. (A **fit** uses the
  closed form twice: as a start for its rotational time — that seed keeps the two
  harmonics and the full-width band it always had, so no fit moves — and as the
  `phasor_theta_ns` plane, which is the closed form described here.) Until 3.28.0 the
  default was two, and *automatic* picked each pixel's count from that pixel's own
  two-harmonic θ (H ≈ *T*/(2π·θ)) — a count chosen from the pixel's noise, which
  read fast rotors high at ordinary counts (see *The closed form's band and its
  harmonic count* below).

  ⚠ **Asking for more harmonics used to make the answer worse** — 10.1 % spread
  at one harmonic against 21.7 % at eight, on a single-component fixture where
  every harmonic carries the same signal. That was a weighting error, now fixed:
  the harmonics are weighted by how well each is measured (see "The harmonics
  were not equally trustworthy" below), so extra ones can no longer be outvoted
  by ones carrying nothing. More harmonics are now safe as far as the response
  passes them, and the automatic setting turns them into precision where the
  rotation is fast.
- **Phasor θ seed (with a FIR, given or auto)** (*needs an IRF* until 0.9.88) — on by default; it acts only when a response is present, a measured one or the one made when none is given. The
  closed-form rotational time is added to the fit's starting values, so the
  optimiser begins where the data says rather than at a blind guess. It costs
  one extra pass over the decay.
- **Anisotropy model / components** — *exp* fits r(t) = r∞ + a decay (recovering
  the residual r∞); pick one or two rotational components. *loglin* is a faster
  rough fit with no residual term.
- **Order select** — leave on *fixed* to use the component counts above, or let
  the fit decide **per pixel** whether one or two components (both the lifetime
  and the rotational side) are justified: *AIC* uses the corrected Akaike
  criterion, *F-test* a nested F-test at the chosen significance α. The second
  rotational time (theta2) is then reported only where two components genuinely
  win — a per-pixel homo-FRET map.
- **Fit background / Fit scatter** — fit a constant background on each polarised
  channel (and, with a FIR loaded, a scattered-excitation component with the
  FIR's shape) and subtract them before the analysis. Use these instead of hoping
  the background is negligible: unequal channel backgrounds fake a tail plateau
  in r(t), and polarised scatter fakes a fast depolarising component.

  ⚠ On **periodic data with *Incomplete decay* off**, a fitted background
  absorbs the wrapped tail: measured on the A template τ −8 %, θ +13 % with
  `fit_bg` on, θ +3.5 % with `fit_scatter` alone; with *Incomplete decay* on
  the same boxes change θ and τ by 0.1 %. So tick *Incomplete decay*
  before fitting a background on a decay that wraps. Unticking the two boxes
  reverts the fit **exactly** (measured to 1e-6 on τ and θ) — if a run that was
  fine before them does not come back when they are removed, the change is
  elsewhere: look at the FIR shift box first.
- **Global θ** — *off* fits every pixel independently; *seed* first fits the
  whole-image sum and uses its θ (and lifetime) as starting values for each pixel
  (θ stays free); *fix* holds the whole-image θ fixed and fits only per-pixel
  amplitudes (the FLIMfit-style two-pass).
  Since RT 3.18.0 *fix* also reaches the **phasor path** (AB-plot, RT_phasor):
  the closed form solves θ — or the θ₁/θ₂ pair with two components — once on
  the whole-image aggregate and every pixel solves only its amplitudes, which
  is the only per-pixel two-rotor map that measures anything (see the
  RT-phasor analyser below); *seed* means nothing to a closed form and is
  treated as *off* there. `rotor_select` (ftest, the old silent default | aic |
  fixed) says what decides between one rotor and two on the phasor path.
  Since RT 3.19.0 the phasor path has the third two-rotor mode too:
  `global_beta` (*off* | *fix* | *manual* with `beta1_manual` / `beta2_manual`)
  holds the amplitudes and solves the θ pair per pixel — see "Three two-rotor
  solves" under the RT-phasor analyser for what was measured.

  ⚠ **With two rotational components, use *fix*.** This is the largest measured
  accuracy effect in the analyser. A two-θ fit run per pixel returns a θ RMSE of
  74–111 % at 200 peak counts, against an information-theoretic floor of 13–22 %;
  *fix* reaches 7–9 %. It is not an optimiser problem — 4, 8 and 16 starting
  values give 45.03, 45.07 and 45.06 %, because the per-pixel likelihood is flat
  rather than multi-modal, and no amount of restarting explores a flat surface
  better. Sharing the rotational times across the image spends the whole image's
  photons on the shape, which is the only thing that helps. RT warns when you ask
  for two components per pixel.

  ⚠ ***seed* does not help.** Measured identical to *off* in every cell of the
  sweep, to the last digit. It moves the starting value, and a flat likelihood
  does not care where you start. Keep it as a convergence aid; it is not an
  accuracy setting.
- **Fit r∞** — checked (default) fits the residual anisotropy as a free offset
  (hindered rotors, membranes). Uncheck to fix r∞ ≡ 0 for freely rotating
  species: when a slow rotational time approaches the TCSPC window it barely
  decays and is nearly indistinguishable from a constant offset, so a free r∞
  destabilises the two-component fit — fixing it removes that failure mode
  entirely and tightens every rotational parameter.

  ⚠ **And at low counts a free r∞ biases θ low, on every path.** r∞ is
  constrained ≥ 0 (as the anisotropy amplitudes are), so a downward fluctuation
  of the tail cannot go into r∞ and goes into θ instead, while an upward one
  goes into r∞ — either way θ shortens. Measured per-pixel median θ for a truth
  of 1.50 ns (v3.13.0): **7–12 % low at 40 peak counts, 1–5 % at 200, 2–3 % at
  1000** with r∞ free; **within 1–2 % at 40** with it pinned. This is the
  constrained estimator, not a fitter defect, and it is the same on all three
  no-FIR estimators. For a free rotor untick this; for a hindered rotor at low
  counts use *Global θ = fix*, which takes θ from the aggregate where the
  constraint does not bite.

**The dialog.** RT follows the standard analyser layout: parameters on top, then
the **? | Copy parameters | Paste parameters | Save fit curve | Calculate | Apply — save to tree | Cancel | Close**
row (on a reopened result **Apply — update tree**, with **Apply — new** beside it), then the results. The
parameters sit in **three columns** — acquisition, fit model, instrument
(FIR / background / cross-talk) — because in one column the form was taller than
a 1600 px screen and the result pane fell off the bottom. Under the parameters
the dialog is a grid: the **readout** is one tall column on the left, from
under the parameters to the bottom of the correlation scatter, so its table
can grow downwards with the model; beside it, at the same height as each
other, the region's **parameter histogram** and the phasor check plot; then
the button row and, under that, the correlation scatter, the gate / region
lists and the image — all to the right of the readout column. **Fit current
trace**, beside the readout's heading *(0.9.94)*, fits the decays shown with
the settings as they stand — RT's own fit, as a **trace fit** column in the
readout and as the curves on the two plots; a preview, nothing is stored (see
*Fit current trace* under Design & implementation for what it takes from the
whole image and what it cannot). The one-line
status ("Fit column: …", "Seed column: …") lives in the button row itself, in
the space beside **Paste parameters**. The **model, algorithm and parameter
reference** is the appendix of the operation's help: the **?** at the left of the
button row (or F1) opens it in a small window that stays above the dialog (move
and resize it as you like; closing it unchecks the button). It names the readout's rows by their stored
planes — τ = `tau_ns`, θ = `theta_ns`, θ₂ = `theta2_ns`, γ₁/γ₂ = `gamma1`/`gamma2`,
r₀ = `r0`, r∞ = `rinf` — and says which estimator is running.

The live band above the button row shows the two polarised decays and the
inverted r(t) for whatever region you select (cursor pixel, an ROI, or the whole
image) — that is what you set the channels, G and the gate against, and it
updates as you type. **The readout is a table with the estimators as
columns and the parameters as rows** — τ, θ with its bar, θ₂ and the two
fractions γ₁/γ₂ when two components are solved or fitted, r₀, r∞, then the
quality number — so a parameter's name is written once and the estimators
compare across each row; rows the model does not have (θ₂ and γ with one
rotor) are not shown, so the table grows down, not sideways. Under the table
each column's note says where its numbers came from; the heading carries the
region's pixel count; the stored plane names are in the ? reference. The
**The tail, and the binning it asks for** *(0.9.79, increment 154h; the counts
since 0.9.76, the Poisson line since 0.9.77)*. Kai's criterion for a fit is the
**tail end** of the decay: *"the main photon criterion is the tail end; the
total isn't as useful. The tail end should average a minimum of 2-5 photons per
t-bin."* Under the table the notes therefore lead with it, **for one fitted
pixel** — the cursor's pixel with the neighbourhood its *Bin radius* gathers, or
the mean pixel of the region shown, pooled over that radius — and **for each
curve that is fitted** (I∥, I⊥ and I_tot; r(t) is not fitted): first the mean
count per bin in the last tenth of the fit window, with a word by his rule of
thumb (**5 and more a bin *good*, 2–5 *just about*, under 2 *low***); then the
counts in the whole fit window; then the lifetime **"at best ± x %"** those
photons allow — the Poisson limit of one exponential, σ_τ/τ = F(T/τ)/√N — with a
word by its targets (**2 % *good*, 3 % *just about***). I_tot is a weighted sum,
not a count: it is given in the photons it is *worth*. Two lines follow. The
first is **the tail's**: *tail minimum 2 a bin: met on the weakest (I∥)* — or
what the weaker of I∥ and I⊥ has, and the binning that brings it to the minimum:
*Bin k × k first, or bin radius R*. The second is the Poisson line: the binning
that brings the weakest curve to ±2 %, or *enough*. Click the dimmest area you
care about and read them there. On `cell1_-075um.sdt` unbinned a mean pixel
reads I∥ 1.6 a bin (low) · 796 · ±6.3 %: the tail asks for *Bin 2 × 2 first, or
bin radius 1*, the lifetime for *Bin 4 × 4 first, or bin radius 2*; a dim pixel
there reads I⊥ 0.80 a bin and asks the same of the tail; binned 8 × 8 a mean
pixel reads 106 a bin (good) · 50 917 · ±0.63 %: the tail's line says *met*, the
Poisson line *enough*.

**The Tail minimum box** (beside *BG threshold*; the operation's
`tail_threshold`) makes that criterion a gate: a pixel whose tail — the last
tenth of the fit window, on the **weaker** of its two polarisation channels, as
the pixel is fitted (with *Bin radius*, its neighbourhood) — holds fewer counts
a bin than the box says is **not fitted**: NaN in every plane, and the result's
note (shown under the table too) says how many there were. The box comes up at
**off**, and off is no gate: nothing is left out for its tail, the step holds no
`tail_threshold`, and the map is the one every earlier version gave. The tail
line is then worked at the rule of thumb's 2 a bin; with a value in the box it
is worked at that value, names `tail_threshold` and says *not fitted* where the
pixel is under it. On the same file binned 4 × 4 the weaker channel's tail is
12 a bin at the dimmest pixel and 26 at the median; a minimum of 19.45 leaves
1 622 of 16 384 pixels out — exactly those under it.

**The window those counts are over is the operation's** *(0.9.79)*. The fit
window the boxes show while they are on *auto* — and the tail counted in it — is
the one Apply fits: taken from the **whole image's** summed decay, whatever
region is shown. Until 0.9.78 a cursor pixel showed the live window of its own
decay (a dim pixel of the file above: 0.000–12.452 ns against the operation's
0.684–10.547), and its tail was counted past the end of the detector window.
The start shown is where the window is live with a response in the rows, with
*With no FIR* on *Auto FIR* or *Fitted Gaussian* (the operation makes one and
starts there) and under the AB-plot; otherwise it is the whole image's peak, a
tail fit's start. (Should the operation refuse the Gaussian it fits, it falls
back to the peak, and says so in its note.)

The limit is a floor, not a forecast, and **a check of the photons only**: no
lifetime is fitted on I∥ or I⊥ alone, it knows nothing of a background, a second
lifetime or a fit on its bound, and θ and r∞ need more photons than the lifetime
does — their own error is the ± beside them in the table. A region's mean pixel
takes the photons as even over the neighbourhood (*Design*, "The counts per
fitted curve"). While no fit is shown the limit is worked at the seed's lifetime
— and under a hundred photons at the lifetime of their mean arrival time — and
says so.

The
**phasor column comes first**: the closed-form solve of the same region, exactly FIR-deconvolved and
computed without an optimiser, with the θ-components control deciding whether
one rotor or two are solved (two need three harmonics and are taken; measured
on the E template's whole image: θ 3.11 / 1.06 at γ 0.47 / 0.53 for a truth of
3.0 / 1.0 at ½ / ½). The FIR shift is applied to it as the operation applies it.
The **second column is the fit** — read off the map that is on screen (the
Calculate preview, or the saved result) over the same region: one pixel (the
cursor — the main viewer's, which a click on either picture of the dialog moves) gives that pixel's fitted values
with their bars; an ROI or the whole image gives the median with a robust
spread (IQR/1.349) over the region's finite pixels, and the count, in the grey
note under the table. On the fit path `theta_ns` is the γ-weighted mean θ and
`theta1_ns`/`theta2_ns` the slow/fast components (with two components the θ
row shows θ₁ and the note gives θ̄; the fit's absolute γ amplitudes are shown
as fractions so they compare with the phasor's), on the phasor path `theta_ns` is
the slower component. Only while **no fit exists yet** does this column show
the *seed* — a one-component log-linear fit with r∞ = 0, labelled as such,
which on a two-rotor region reads a long θ. The region is kept across Apply,
so the fit column does not blank the moment the result lands. The phasor
column's note also carries the plane's two readings — the **θ check** (how
far the measured I·r sits from where the model puts it) and how far inside
the semicircle I(t) sits (0 for a single exponential). A table wider than its
column scrolls sideways rather than being cut. Two methods that agree mean the region is inside the
band where either is trustworthy; two that disagree is the most useful warning
the dialog can give you, and it is free.

**The check plot draws the region's pixels, not the raw channels.** The
phasor plot beside the histogram shows the universal semicircle with the
sampled locus dashed inside it, the region's closed-form solution as markers
(◆ τ, ▲ the combined-rate point, ○ the measured I·r phasor), and — since
v3.17.0 — a **cloud of the region's per-pixel intensity phasors**: each pixel's
two channels are FIR-deconvolved with the shift applied, unmixed with the
aperture factors and G into the isotropic decay, and placed at its first
harmonic (up to ~20 000 pixels; larger regions are strided). A single-exponential
image is a tight dot on the arc, a mixture spreads inward along the chord, and a
misplaced response pushes the whole cloud off the locus. Before v3.17.0 the
plot drew the two **raw channel phasors** as dots instead, and those sit
*outside* the semicircle whenever a channel's decay is not a plain exponential
(a parallel channel with r₀ 0.4 is a sum of two rates), which read as a wrong
result when it was only a raw quantity on the wrong plot. Regions: the cloud
follows the region selector (cursor pixel, ROI, whole image) as the readout
does.

**Three settings that silently ruin a run, measured on the E template** (τ 5 ns
in a 13.1 ns window, θ 1 + 3 ns, two detectors, 200 counts): G 1.0 where the
data has 1.2 → r(t) floors above zero, a free r∞ absorbs the floor (0.10) and
τ reads 4.28; a FIR shift of 0.36 ns left over from the old Peak-align button
(removed in v3.17.0 — fit the shift instead) → τ 4.34 → 4.70 when removed; *Incomplete decay* unchecked on a decay that still has 7% of its
peak at the end of the window → τ 4.70 → 5.00 when checked, θ̄ 2.11 → 1.75 /
1.96 (r∞ free / pinned). The anisotropy pays before the lifetime does: noiseless,
a 1.3% tail under the linear model reads θ +3% and r₀ −3%, a 7% tail θ +13% and
r₀ −12%, τ −2%. Since v3.16.0 a run with a loaded response and *Incomplete
decay* off records the tail fraction (e^{−T/τ}) under `incomplete_check` and
warns above 1%.

⚠ **The warning was easy to miss and easy to fool — both fixed in v3.21.0.**
It went to stdout, which on Windows nobody sees; **it is now printed under the
readout in amber**, read from the *result's* stored `incomplete_check`, so a
saved result still carries it when it is reopened. And the tail used the
**amplitude-weighted mean** τ, which two lifetimes drag far below the component
that actually wraps — and which is measured with the very model in question, a
linear fit of a wrapped decay reading short, so the check cleared itself. On the
sample data's M3 (τ 1.5 / 4.5, periodic, fitted linearly) the mean was 2.59 ns →
a 0.61 % tail, silent, on a run with χ² 150, τ 1.44 for a truth of 4.35, θ 1.74
for 1.50 and 396 of 1024 pixels carrying a meaningless error bar. It now uses
the **longest component** — 4.5 ns, a 5.3 % tail — and it runs on
`lifetime = per_pixel` too, which it never did. Measured over both template sets
and a complete short-decay control (164 configurations): not one new false
alarm, no change at all on a one-exponential fit, and on the E template at two
lifetimes the old rule was *silent* at a 0.00 % tail while the data leaves 7 %
of its peak in the next period.

**The overlaid model is the model as this instrument would measure it.** With an
FIR loaded the drawn curves come from the phasor solve, are reconvolved with each
detector's own response, and are then put through the *same* r(t) inversion the
data goes through. So the model carries the same convolution distortion the data
has, and a gap between them is the model being wrong rather than the two being
computed differently. Fitted I∥ and I⊥ are drawn as well, scaled to the data by
least squares on the parallel channel: the model describes the shape, the photon
count is the experiment's. ⚠ Before v3.3.0 the overlay was a bare
r0·exp(−t/θ) taken from the live log-linear seed, and that seed drops every bin
where r ≤ 0 — in a tail where r straddles zero it keeps only the upward
fluctuations and reads long. On the clean template (true θ = 1.5 ns) it returned
6.06 ns where the phasor on the same region returned 1.579. The seed now stops
where the magic-angle signal falls below 2 % of its peak (same region:
2.41 ns), and the drawn model no longer comes from it at all.

**Both plots have the same controls.** Log/linear, auto-range, box zoom, export
and a **markers** toggle sit on each plot's title row — including r(t), which is
the curve you most often need to rescale, being a ratio that goes wild in the
tail. With markers on, *data* draws as circles and each *model* draws as a solid
line in its data's own colour, so the fit reads as the line through those points.

**Time windows are dragged out of the plot.** The G gate window and the fit
window are each a pair of boxes, start over end, with one **P** (pick) for the
pair and an **A** (automatic) per box on the fit window; the gate has one **A**
for both ends, as its search picks them together. Press **P**, then press on any of the four
time plots, *drag*, and release: one gesture sets both edges. A press and release
that never moves is a click, not an interval, and deliberately changes nothing —
under the old two-click form a mis-click left the window half-set, and for a G
gate that is a ~15 % error straight into r0. The band appears on both decay plots
and both residual strips while you drag, and the edges of a manual gate can still
be dragged afterwards.

**Automatic says what it resolved to.** A box under **A** is read-only and
suffixed *auto*, but it shows the number that was actually chosen — the gate
window the search settled on, the aggregate peak, the end of the window — so a
value you cannot edit is still a value you can read. Switching **A** off hands
you that resolved window as the starting point rather than a stale one. What is
*written* to the parameters is the A state, not the number in the box: an
automatic window stays automatic in a saved analysis and follows the data on the
next run.

⚠ The automatic fit start shown in the dialog is the peak of the **region being
previewed**, which is the whole-image aggregate only when the region is *Whole
image*. It is the number the live seed above it used. The per-pixel run always
resolves the start on the whole-image aggregate.

**Residuals sit under their own plot.** Each decay plot has its residual strip
immediately below it, sharing the same time axis pixel for pixel, with the axis
drawn once at the bottom of each pair. The I(t) strip is the Poisson-weighted
residual (y − model)/√model for each polarised channel in that channel's colour,
so ±1 is one standard deviation and the two channels are on the same scale; bins
under four counts are dropped, where √model is not a standard deviation of
anything. The r(t) strip is a plain difference — r is a ratio, not a count, and
dividing it by anything would be inventing a unit. **A tilt in the r(t) residual
tail is the signature of a wrong G**, which is why the gate band is drawn on the
strips too.

**Two pictures, two sets of regions, one cursor** *(0.9.126, increment 163 — the analyser dialogs' one design, as
Exp Fit, NTC, Gated Intensity, Phasor, NC-PCA and Barycentric Mapping have it)*. Under the action row the band holds
the **source's picture** — the two polarised channels' intensity summed at the shown plane, gathered as the decays
are (by channel at the shown frame, or by frame with *Polarisation in: frame*), so it is the picture of what the
fit reads. On data of ONE frame photons give the same picture as the image of the same counts; on more frames the
paths read different frames: with *Polarisation in: channel* photons pool every frame (the dialog and the operation
alike), while on image data the dialog's decays and picture are of the shown frame and the operation reads frame 0
*(0.9.128: the sentence said "the same picture" without the condition; which frame RT should read there is an open
question)*. The picture follows the polarisation source and the two channels however the form was filled — a
re-opened result, a paste, a set loaded *(0.9.128; until 0.9.127 it kept the channels the dialog opened with until a
channel box was touched)* — and a step through the viewer's frames or channels gathers it again only where it can
change (image data polarised by channel); its photons are those on the decay axis, as the decays' *(0.9.128)* — with
**Region (source)** beside it
(*Cursor pixel*, *Whole image*, the source's ROIs), and the **parameter map** with its own **Region (map)**: a
region drawn on the map belongs to the result (kept with it when Apply keeps a Calculate preview, and shown again
when the result is re-opened); until 0.9.126 a region drawn on the map went to the source. Each picture has its
draw tools over its own list; copy, paste and delete on either list use the application's ROI clipboard, so a
region moves across. The decays, r(t), the readout, the histogram and the cloud's highlight are of the region
**picked last in either list** — a map region is a preview of its pixels' decays, the map stays per pixel. There
is **one cursor**, the main viewer's, drawn on both pictures; a click on either moves it (until 0.9.126 a click on
the map set a cursor of the dialog's own beside the viewer's). The correlation scatter keeps its own toolbar next
to the cloud — select / rect / ellipse / polygon / freehand, plus delete-selected and clear-all; a gate on a
parameter correlation is how you find the pixels that share a behaviour, and its pixels are tinted on the map.

**Calculate** runs the real per-pixel fit and shows the parameter map in the
result pane beside the histogram and correlation cloud, **without putting
anything in the data tree** — so you can judge the map, change a parameter and
recalculate until it is right. Apply is what commits it. Re-opening a saved RT
result restores every control from what was recorded, the FIR arrays included, so
the dialog shows the state that produced it. ⚠ Results saved before v3.0.0 did
not record the lifetime source or the weighting; re-opening one says so in the
status line, because the controls then show what the op would use *now*, which is
not what produced those numbers.

**How good can this get?** All three of RT's estimators are within ~15 % of the
Cramér–Rao bound on data with one rotational component, so on that data the
choice between them barely matters and no better method exists to be written.
Everything that is still wrong is in two rotational components and in the error
bars. The full account, with the bound tabulated per condition, is
`docs/FIMAS_RT_Estimator_Analysis.md`.

**Tips.** The Fit method with the *exp* model is the quantitative choice and the
one that recovers r∞. AB-plot with a FIR is no longer just a quick look — it is
a closed-form estimator with no optimiser, and it is the *more precise* of the
two wherever the rotational model is imperfect (see
`docs/FIMAS_RT_Method_Comparison.md`). Without a FIR, calibrate the phasor
against a reference of known lifetime before trusting AB-plot numbers.

### The response from an item or a file, and kept with the data *(3.26.0, 0.9.75)*

A measured response no longer has to be typed in as numbers on the data's own bins. A step
names it by its **source** — `irf_source` — and that is one of three things, tried in this
order:

- the **uuid** of an item of the session (the Metadata panel shows it under *item_identity*);
- an item's **name** (the first of that name);
- a **file's path**: the file is read through the loaders when the step runs, so a foil
  recording (`.sdt`) is named directly.

The response is the source's decay, summed over its pixels, **put on the data's time axis by
time with the counts kept**: a foil recorded on 4 096 bins of 3.05 ps against data of 256 bins
of 48.8 ps is 16 bins summed to one, exactly; a ratio that is not whole is shared between the
bins by overlap; what lies outside the data's window is left out and the note says how much.

**Two detectors.** A source with two decays — a dual-detector foil file's two blocks, or the
two foil decays appended along the channel as the data's two blocks are — is both responses
at once: **decay 0 is channel 0's, decay 1 channel 1's** (block 0 is the parallel port on
Kai's rig, in the data and in the foil alike), so `par_channel` / `perp_channel` pick the
responses as they pick the data. Nothing more to set:

```json
{ "irf_source": "D:/data/20251215/FIR_Alfoil_noDGT_790nm_002.sdt",
  "incomplete": true, "irf_shift_auto": true, "g_mode": "gate" }
```

On `cell1_-075um.sdt` binned 8 × 8 that step reads θ 0.146 ns, r₀ 0.352, r∞ 0.031, τ 3.317 ns
on 3 982 of 4 096 pixels — to the last digit what the two decays summed by hand onto 256 bins
give. The note says what was taken: "parallel response from item 'FIR_Alfoil_noDGT_790nm_002-b0'
of file '…' (4096 bins of 3.052 ps -> 256 of 48.83 ps, 16 summed to one; 5813917 counts, FWHM
263 ps)".

- **One response for both channels** — a response not taken with the two-detector set-up that
  day: `irf_pair: "one"` (with `irf_decay` to say which decay of the source), or a source
  that holds one decay. That is the one-response fit (`irf`).
- **Two separate sources** — the single-detector days, a parallel and a perpendicular foil
  file: `irf_par_source` + `irf_perp_source`, with `irf_decay` for which decay of each (those
  files hold two, the second the detector in use: `irf_decay: 1`).
- **The stored step** of the result holds the source **and** the arrays that ran (`irf` /
  `irf_par` / `irf_perp`, with `irf_dt_ns`, the bin width they are on, and `irf_from`). Re-run
  where the source is no longer there — another session, a file that moved — it runs on the
  stored arrays and says so; arrays given with an `irf_dt_ns` that is not the data's bin are
  put on the data's axis by time, not read bin for bin.
- **Kept with the data.** A data item can keep its response (the decays on their own bins and
  where each came from: the item's uuid and name, its file): it is saved with the item in a
  `.fimas` file or a session, and an item an operation makes from it that still has a decay
  axis **and the same channels** (Bin, a crop in x, y or t, a ROI's extract) keeps it too.
  The kept decays are by channel: an item with other channels — one channel split or cropped
  out, items appended along the channel — is not given it and is given its response again;
  and after exchanging an item's channels in place (Flip or Permute on the channel axis) the
  response is picked again. **A step that names no response and gives no array uses the kept
  one** (the note: "the response kept with the item was used"); `irf_source: "none"` leaves
  it out. The result of such a step follows its item: run again after the item's response
  was changed, or on another item that keeps its own, it uses that item's (and the stored
  arrays only on an item that keeps none, saying so). The dialogs write the kept response
  when a response is picked (0.9.76); a fit never changes its input.
- In a batch the response item is carried into every lane (by uuid or by name), so the lane's
  map is the dialog's.

`RT_phasor` (1.7.0) takes the same parameters; its calibration is by the same arrays.

## The RT-phasor analyser (`RT_phasor`)

**What it is.** `RT_phasor` is RT's fit-free half — the AB-plot path — with the
intensity phasor (g, s) put in planes 0 and 1 so the result behaves as a phasor
result. The RT-phasor analyser is its own dialog — **Analyser → Anisotropy Phasor (RT phasor)…**, or Alt+double-click on an `RT_phasor` result (or *Re-open the operation that made this* on its right-click menu): it
borrows the Phasor analyser's machinery — planes with their own ROI tools,
the image-region selector, the result pane — and replaces the parameters with
RT's and the picture with the planes an anisotropy phasor lives on. The
existing Phasor analyser is unchanged. The layout (v0.2.84): the four
parameter groups with the **readout to their right**, at a height that is the
groups' and never changes with the values in it — so nothing below it moves
when a region is selected; under them one band, **intensity plane | preview
image | anisotropy plane**, and beside every canvas the same thing RT puts
beside its own: a vertical strip of the shared ROI tools (select, rectangle,
ellipse, polygon, freehand; delete, clear, make-mask) with the plot's axis
buttons under them, standing between the canvas and its own list — the
intensity plane's ROIs, the image's regions, the anisotropy plane's ROIs. The
**?** in the button row (or F1) opens the operation's help with the reference as
its appendix: what the two detectors see, how each
plane is read, what a point off the arc or off the locus means, the three
two-rotor solves and what each assumes, the readout's columns and the result's
planes — every symbol the readout prints, defined in the same glyph.

**Parameters.** Four groups: *Geometry* (NA, immersion n, G and its source with
the gate window, μ/ν), *Channels* (polarisation axis, the two channel indices,
background threshold, dt, neighbourhood bin), *Instrument* (FIR 1-det /
parallel / perpendicular with the same loader RT uses, the synthetic-Gaussian
switch, *Fit the FIR shift* and the FIR shift — RT's box and RT's scan, as
under *FIR shift / Fit the FIR shift* above (1.13.0; the operation always took
`irf_shift_auto`, the analyser had no box for it) — the ⊥ response delay —
RT's, as under *⊥ response delay* above, 1.10.0) and *Phasor* (the display harmonic and laser period,
the harmonics in the closed-form solve — *automatic* as the dialog comes up
(1.9.0): those the response passes, as under *Harmonics* above; the line under the
groups says how many ran — one or two rotors, **what is held
on every pixel** — *Hold: nothing*, *the rotational time(s)*, *the amplitudes
β₁/β₂ at the whole image's* or *as entered* — the θ band, fit r∞). The
*Instrument* group also has **Model in a bin** *(1.14.0)* — RT's box; the
closed form inverts the sampled model either way, so here the choice reaches
only *Fit the FIR shift*'s scan and a Gaussian fitted when no FIR is given;
with *Counted over the bin* the closed form takes the FIR half a bin later
than they place it *(1.15.0)*, and the lifetime does not move with the choice
— and
**Incomplete decay** *(1.9.0)*: tick it for a decay
that has not finished by the window's end when G comes from a gate — the
automatic gate is then the baseline before the rise (the previous pulse's tail,
the latest time the window holds) and not the post-peak window, which floors
above G when r∞ is not 0 (`incomplete` in a batch; the operation always read it,
and neither its dialog nor its parameter list had it).
In a batch the θ band is `theta_min_ns` / `theta_max_ns`, where 0 (the default)
means automatic — a quarter of the response's width since 1.9.0, the fit's rule
(the full width before); since 1.6.1 an explicit 0 is automatic too — and "fit r∞" is
`fit_rinf` (boolean, default true; false pins r∞ at 0). `fit_rinf` is read by
the operation but is not in its schema, so it is absent from the *Parameter
reference: RT_phasor* table below.
The dialog has no reference-τ calibration (the operation keeps `ref_g` / `ref_s` /
`ref_tau_ns` for the uncalibrated AB-plot): with a FIR, dividing each channel by its
own response *is* the calibration, and with none loaded the operation fits a
Gaussian response and the dialog adopts it after Calculate (it is shown in the
FIR row, and never sent back as a measured one).

**Holes in the θ map** *(1.9.0; Kai: "for images to have too many holes is not
good")*. A θ that settles on an edge of the band is a clamp, not a measurement,
and that pixel is blank in every rotational plane (θ, r₀, r∞ — its τ and its
phasor stay). The result says so: its note counts the pixels with no θ, on which
edge, and — when a quarter or more are on one edge — why (*"theta has no value on
374 of 4096 solved pixels - on the band's lower edge (0.0732 ns) in 374 …"*); the
median line gives θ's own count beside its median (*"theta_ns 0.1601 (on 3722)"*);
and the readout's **map** line reads *"θ on 3722 of them — 374 have none (on the
band's edge)"*. Two things close the holes, and the note and the line name both:
**Hold: the rotational time(s), at the whole image's** — θ is solved once on the
whole image and every pixel solves its amplitudes, so every pixel has a value
(r₀ and r∞ per pixel against that one θ) — or a **bin radius**, which pools the
neighbours' photons. *Hold: nothing* stays what the dialog comes up with: the
per-pixel θ is the honest map, and the count beside it says how much of it there
is. ⚠ A floor near the rotor does not only blank pixels: it cuts the per-pixel
distribution, and the median of what is left reads high — which is why the floor
is under the fastest rotor the method can measure (a quarter of the response's
width), and why the count is given with the median.

**The intensity plane** is where τ is: every pixel's F_I on the universal
semicircle, with the sampled locus dashed inside it. For the selected image
region (cursor pixel ± bin, an enclosed ROI, or the whole image) the dialog
runs the op's own closed-form solve on the region's summed decay and draws
◆ the τ point, ▲ the combined-rate point τ_c = τθ/(τ+θ) with a tie back to τ,
a second ▲ and the chord between the two when two rotors are solved, and ○ the
measured I·r phasor. Draw an ROI on the plane and the pixels inside it are
tinted on the image; **→▣** commits them as a mask ROI; each image ROI's pixels
are marked on the plane in that ROI's colour, and the cursor's pixel as a dot.
The band's middle column holds **the two pictures** *(0.9.126, increment 163)*, as RT's dialog does: the source's
picture (the two polarisations summed) with **Region (source)** above, the map with its own **Region (map)** below,
one cursor — the main viewer's — on both. Regions drawn on the source's picture (rectangle, ellipse, polygon,
freehand) land on the item, appear in Region (source) and on the main viewer; regions drawn on the map are the
result's own; the region picked last in either list is the one the markers and the readout are of. When the picked
source region is deleted, Region (source) falls back to the Whole image, the dialog's default *(0.9.128; until 0.9.127
to the cursor pixel)*. Each picture's
**select / move** tool picks a region, drags it, resizes it by its handles or nudges it with the arrow keys, and the
move recomputes the region.
**⌖ zooms the axes to the cloud** — on a uniform image the whole cloud is one
dot under the markers (measured on the A template at 5000 counts: 1024 pixels
within ±0.001 in g and s), and the readout's map note states its spread so
you know it is there.

**One pixel is a triangle; a region is a cloud** (v0.2.82). With the cursor
pixel selected the plane draws the model as a figure: ◆ τ, the ▲ combined-rate
point of each rotor, the dashed ties from τ and the chord between two rotors,
and ○ where this pixel's I·r actually sits. With an ROI or the whole image the
markers stay but the tie lines go, and in their place every pixel of the
region contributes its **own I·r phasor** — deconvolved with the shift,
unmixed, normalised by its own dc — as a small warm dot: a uniform image is a
blob centred on ○ (measured on the E template: 1024 dots, centred on the
region's ○), a mixture spreads along the chord at its fractions, and a
misplaced response pushes the whole cloud off the locus. The intensity cloud
(τ) is the white dot on the arc, as before. Up to ~20 000 dots are drawn;
larger regions are strided.

**Two rotors per pixel are held, not fitted.** Choosing *Rotors: 2* switches
*Hold* to **the rotational time(s), at the whole image's**, and this is not a convenience
but a measurement: on the E template (θ 1 + 3 ns, 27 000 photons per pixel)
the free two-rotor closed form on one pixel is not one. Gated by the F-test —
which every earlier version applied without saying so — 29 of 1024 pixels get
a pair, 12 of them on a band edge; with the gate off 700 do, **424 of them on
a band edge**, θ₁ median 4.4 ns with a third quartile of 61 ns. The whole
image solves 3.02 / 0.99 exactly. Held, the pair is solved once on the whole
image and every pixel — and every region, the cursor pixel included — solves
only its amplitudes β₁, β₂ and r∞, a linear problem: γ₁ per pixel reads 0.49
[0.40, 0.60] for a truth of 0.5, and on the mixture set's 5 % → 95 % ramp
(M2) the per-column medians follow the ramp to 0.02. So the single-pixel
readout now shows *both* rotational times — the held pair, marked as such in
its note — with *this pixel's* fractions, and the map's γ₁/γ₂ planes are the
fraction map. The note also carries the F-test p-value of the whole-image
pair (⚠ when one rotor would do at 5 %) and flags a pixel whose fraction
falls outside [0, 1] as not that mixture. *Hold: nothing* is still there for the
free solve and its spread; the readout then says when it asked for two and
got one, and why, instead of silently showing one. On the operation these
are `global_theta = fix` and `rotor_select` (ftest | aic | fixed; the dialog
uses *fixed* and records the verdict), and the held pair is stored under
`phasor_theta_global`.

**Three two-rotor solves, for three experiments** (v0.2.84). Kai: "fixed
θ₁ and θ₂, fixed β₁ and β₂, but also free β₁, β₂, θ₁, θ₂ — all three are
useful depending on the experiment." The *Hold* control offers all three.
*Nothing*: every pixel solves its own pair and amplitudes — the free solve,
when the pixel has the photons for it. *The rotational time(s)*: the same
components everywhere in varying proportions — the pair is the image's, each
pixel solves its amplitudes (the fraction map above). *The amplitudes β₁/β₂*:
the split is fixed by geometry — a probe wobbling in a cone — and the
environment moves the times; each pixel then solves θ₁, θ₂ and r∞ by the same
log-grid scan and golden refine the free pair uses, with the two amplitude
columns known. Held **at the whole image's** they are the amplitudes of the
image's own free pair; held **as entered** they are what you type — the boxes
are pre-filled with the whole image's and take a reference region's off its
readout (β = (r₀ − r∞)·γ) or the geometry's. Measured on a θ ramp (2 → 6 ns,
fast = slow / 4, a fixed 0.4 / 0.6 composition, Gaussian FIR): the free pair
does not follow the ramp — rms log-ratio of θ 0.6 (r∞ pinned, 1500 peak
counts) to 1.5 (r∞ free), a third of the pairs on a band edge; held at the
**true** amplitudes it does — 0.08 / 0.19, every pixel a pair, none on an
edge, 0.10 at 5000 counts; held at the **whole image's** it follows the shape
but reads low — 0.10 / 0.26 — because an image with a θ gradient is not a
two-rotor decay and its own composition solves 0.44–0.48 for 0.40, which
the per-pixel times then absorb. So *at the whole image's* assumes the
composition is uniform, and when it is not, *as entered* with a uniform
region's amplitudes is the measurement. The readout says which is held and
at what; the map's γ cell carries no ± (held) and its θ cells do (per
pixel); on the operation these are `global_beta = fix | manual` with
`beta1_manual` / `beta2_manual`, recorded under `phasor_beta_global`, which
the result carries so a reopened analysis restores the mode and the values.
The amplitude modes are two-rotor modes: with one rotor the amplitude *is*
r₀ − r∞, and the control offers only the first two.

**Why a tie, when I(t)·r(t) is a product.** In time it is: e^{−t/τ} times
(r∞ + Σβⱼe^{−t/θⱼ}). But a product of exponentials is one exponential at the
*summed rate*, so I·r is a **sum** of exponentials — r∞·e^{−t/τ} plus
βⱼ·e^{−t(1/τ+1/θⱼ)} — and its phasor obeys the same addition rule the lifetime
phasor uses for several τ: it is the DC-weighted mixture of the τ point and the
combined-rate points τ_cⱼ = τθⱼ/(τ+θⱼ), all on the locus. That is what the tie
is: the segment the measured I·r phasor must lie on. With one rotor and r∞ = 0
it sits *on* the τ_c point, and θ is the rate gap to τ (1/θ = 1/τ_c − 1/τ);
with two rotors it lies on the chord between the two τ_c points at the
β-weighted fraction; with r∞ > 0 inside the triangle closed by the τ point.
The **θ check** in the readout is the distance of ○ from that mixture point —
exact for the sampled forms, 0.000–0.001 on the templates — and a large value
says the region is not the rotor model the readout assumes. The multiplication
is what the anisotropy plane (Q = F_Ir/F_I, next) exploits: dividing the two
phasors removes τ and leaves θ alone.

**The readout** sits beside the parameter groups, at their height, and is
the same table as RT's, with RT's rows: the **phasor** column — the region's closed-form τ,
θ ± its Fisher bar, θ₂ and the fractions when two rotors are solved (held
values carry no bar and say so), r₀, r∞,
the residual, and in its note r̄ and the θ check — then the **map** column
once a result exists: the per-pixel closed form's median ± IQR/1.349 over the
same region (one pixel: its values), with its note giving the pixel count,
how many pixels the per-pixel scan gave a second rotor (reported as the
region's answer only when they are the majority), and the cloud's spread. The
region's pixel count is in the heading; the status in the button row.

⚠ **The landmarks are on the sampled locus, not the semicircle.** Real data
has N bins per period, and a sampled exponential lands slightly *inside* the
continuum semicircle — by 0.008–0.012 in (g, s) at 256 bins, 0.03 at 64. The
measured points are sampled phasors, so the τ diamonds, the ns ticks and the
τ_c triangle are placed by the sampled form: on a perfect fixture the θ check
read 0.011 with continuum markers and 0.000 with these. Since v0.2.85 the
Phasor analyser and RT's own check plot place theirs on the sampled locus
too (measured: the move is 0.005–0.012 at 256 bins over 0.5–5 ns, 0.02–0.045
at 64) — the Phasor op's own reference marker had aimed at the sampled locus
since `tau_model = "discrete"` became its default, while its dialog's
diamonds and ticks did not.

**Calculate / Apply** work as in every analyser: Calculate runs `RT_phasor`
and shows the maps in the pane without touching the data tree; Apply saves,
and the dialog then edits that result in place (*Apply — update tree*). A
reopened result restores the parameters, the FIRs and the plane ROIs
(measured, v0.2.85: the reopened dialog builds the same parameter set, every
key). The dialog **follows the data tree**: a single click on another item
in the tree retargets it (a raw item → compute mode, an `RT_phasor` result →
analysis mode on that result), as does displaying one; before v0.2.85 only
the display counted and a click meant Cancel → click → reopen. It opens at
the screen's available size (never smaller than 1500 × 900; a smaller screen
gets the usual fit-to-screen).

**Exploring the result** (v0.2.85). Under the band, in a splitter you can
drag: a **histogram** of any output plane over the readout's region (the
dropdown picks the plane; log counts, outlier clip, bin count and export in
its strip), and a **correlation** of any two planes over the whole map — one
point per pixel — with the same ROI strip every plane carries, standing
between the cloud and its **Gates** list. Gates drawn on the correlation tint
the pixels they hold on the preview image (amber; the selected gates, or all
of them when none is selected), and the readout's region is highlighted on
the cloud (green). Gates are drawn in parameter units and survive a
Recalculate, as do the axes you chose; a plane with one value over the map
(a held amplitude, a pinned r∞) draws as a line with a readable axis rather
than a 10⁻⁷-wide range. It opens on `theta_ns` (histogram) and `tau_ns` vs
`theta_ns` (correlation); `theta_ns` against `gamma1` with two rotors shows
whether the pair and the fractions trade off — a diagonal cloud is the
reason to hold one of them. This is the same exploration RT has under its
map, as one shared widget (`ResultExplorer`); RT's own copy is unchanged
for now.

A gate is not only a tint. **Make ROI** on the gate strip (v0.2.86) commits
the pixels the selected gates hold as a mask ROI on the image, which then
appears in **Region (source)** — so the readout solves *that population's* own
summed decay, and every later operation can restrict to it. Each gate's row
carries the pixel count it holds (`Rect 1 — 90 px`). Measured on the sample
data's M1 (θ ramping across x, τ down y): a gate on `tau_ns` × `theta_ns`
around "τ > 3.5 ns and θ > 2.5 ns" holds 90 pixels, they are the image's
top-right corner, and the committed region reads θ 2.799 ± 0.011 and τ 3.933
where the whole image reads 1.92 / 2.93 — with the per-pixel map median over
the same pixels 2.807 ± 0.238, agreeing with the summed-decay solve to
0.3 %. That is the loop: see a population, select it, solve it, keep it.

**The anisotropy plane** (v0.2.83) is the second plane — on the far side of
the preview image from the intensity plane, each with its own density strip,
caption and ROI tools — and it is where θ is read the way τ is read above.
It draws Q(ω₁) = F_Ir / F_I for the display harmonic — the anisotropy phasor
divided by the intensity phasor, which removes τ — with s = −Im Q so a rotor
sits above the axis. Two rules make the picture readable:

- **The rotor arc.** For the *image's* τ, r₀ and r∞ (the whole-image closed
  form, solved once and cached) the plane draws Q(θ) as θ runs from 0 to ∞:
  one arc from r∞ on the real axis (a rotor so fast only the residual is
  left) to r₀ (no rotation), ticked in ns from 0.05 to 500. Every
  single-rotor pixel lies on it and its position along it *is* its θ.
  Measured on the G template (a θ gradient 0.75 → 3 ns across x, τ and r₀
  uniform): the per-column median of θ read off the arc follows the truth
  to an rms of 0.03 ns (0.74/0.75, 1.09/1.11, 1.47/1.48, 1.85/1.84,
  2.18/2.20, 2.57/2.56 …).
- **The mixing rule.** Q is linear in the amplitudes, so a pixel with two
  rotors sits on the **chord** between its two arc points at fraction γ₂
  from the θ₁ end. The plane draws ▲ at each rotor's arc point, the chord
  with 25/50/75 % ticks, and ○ where the region's measured Q actually is.
  Measured on the E template (θ 3 + 1 ns, γ 0.5/0.5): ○ sits 0.0006 from
  the chord's midpoint; a mixture is *inside* the arc, and how far along
  the chord is its fraction.

The arc is drawn with the **sampled** forms — N bins per period, q = e^{iωdt},
R = S(u_θ)/S(u_τ) — never the continuum ones: on the solve's own points the
sampled arc is exact to 4e-16 while the continuum arc misses them by up to
0.0065, one to two per cent of the scale. The ▲ markers of the region are
placed on the arc of the *region's own* τ / r₀ / r∞, so a region whose τ or
r₀ differs from the image's sits off the image's arc for a reason that is not
θ — and the readout says so: with an ROI or a pixel selected the table gains
an **image** column carrying the whole image's closed form, and its note
says the arc is drawn from those values and over how many pixels.

Dimmer, for the selected region only, the plane also draws the **harmonic
arc**: Q(ω) for the region's own rotor(s) as ω runs from 0 to Nyquist, from
r̄ (the Perrin steady state — the solve's DC row) toward r₀, with the
region's measured harmonic points Q(ω_h) on it as small squares (the first
is ○ itself). Measured on E, the three harmonic points lie on that arc to
0.0009. Points *off* it are a second rotor, a wrong G or a wrong FIR, each
with its own signature, and the solve's residual is their RMS distance.

One pixel is a figure and a region is a cloud here too: with the cursor
pixel the ○ has a dashed tie to the arc (one rotor) and the chord is drawn;
with an ROI or the whole image the tie goes and every pixel's own
Q = F_Ir / F_I is drawn as a warm dot — a uniform image is a blob on the arc
at its θ (E: 1024 dots), a gradient is a smear *along* the arc (G), a mixture
sits inside it. **A θ-band ROI**: draw a polygon on the anisotropy plane
around the arc between two ticks and the pixels whose Q falls in it are
tinted on the image and **→▣** commits them as a mask ROI — on G a band drawn
around 1–2 ns selected 420 pixels, all of them in the columns whose true θ
is in that band (the band spans ~14 columns, 448 px). Plane ROIs are listed
beside their own plane, as *ROI n (I)* and *ROI n (Q)*; the selection is
the union over both planes, and both sets are saved on the result
(`phasor_rois` is now `{"intensity": […], "aniso": […]}`; an older bare
list reads as intensity ROIs). ⌖ fits both planes to their clouds.

**Live regions.** Dragging or resizing an ROI on the preview image — with
the select / move tool, in either the RT-phasor or the RT dialog — recomputes
the region as you drag, throttled as the main viewer's own ROI drag is
(~30 Hz), so the readout, the figure and the clouds follow the region rather
than waiting for the mouse to be released.

**Dialogs that do not fit the screen** (v0.2.83). Both RT dialogs ask for
more than a laptop screen has (RT's minimum layout measured 1869 × 1055
logical pixels), and Qt used to warn *"Unable to set geometry 1920x1266"* and
place them partly off-screen. Every operation dialog now checks its minimum
size against the available screen when first shown: if it does not fit, its
layout is moved into a scroll area, the dialog is sized to the screen minus
the window frame and moved fully on-screen. Nothing changes for a dialog that
fits.

<!-- examples:begin RT -->
## Worked examples on the template data kit: RT

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f03_anisotropy.fimas`, item `aniso`** (a polarisation-resolved decay: channel 0 parallel, 1 perpendicular, G = 1)

```json
{"dt_ns":0.09765625,"t_rep_ns":12.5,"NA":0.1}
```

time-resolved anisotropy at low aperture: r0, the rotational time and the lifetime. It returns: the median of the plane `r0` = 0.3 (within 0.03); the median of the plane `theta_ns` = 1.5 (within 0.3); the median of the plane `tau_ns` = 2.5 (within 0.05); the median of the plane `chi2` = 1 (within 0.25).

<!-- examples:end RT -->










<!-- parameters:begin RT -->
## Parameter reference: RT 3.35.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `G_factor` | number | `1.0` |  | Detection-efficiency ratio applied to the perpendicular channel (g_mode=manual) |
| `NA` | number | `1.2` |  | Objective numerical aperture (high-NA aperture weights, Axelrod 1979) |
| `aniso_estimator` | string | `"ratio"` | `combine`, `joint`, `ratio` | fit only, and only when NO FIR is used (irf_model=none, or the Gaussian was refused): how r(t) is estimated. ratio = invert to r(t) = (A_p·G·I⊥ − A_s·I∥)/(B_s·I∥ − B_p·G·I⊥) per bin and fit that curve (aniso_weighting chooses its weights). joint = fit the two RAW polarised channels together with an identity response, never forming r(t). combine = form the magic-angle sum S (τ, from the aggregate under lifetime=global_fix) and the difference c·I·r, and fit that difference with the single identity response — legitimate because with ONE response (or none) the linear combination commutes with the convolution, which is exactly why two DIFFERENT detector responses can only be fitted jointly. ⚠ WITH IDENTICAL RESPONSES joint AND combine ARE THE SAME ESTIMATOR, and since v3.13.0 they measure as one: on a 10×10 fixture at 40 peak counts, truth θ 1.50 / r0 0.35, median θ 1.326 / 1.343 with r∞ free and 1.508 / 1.503 with r∞ pinned, r0 0.361 / 0.362 (rt_rank). Earlier versions of this text ranked them — 'joint 2.2× better on θ', 'combine the worst of the three, cause not found'. Both were artefacts, and are retracted: the joint fit seeded its intensity from the two channels IGNORING Ir (r0 came out +30% at 40 peak counts, +7% at 200, and θ was pulled long by the same excess) and fitted Ir in a single pass on count-derived (Neyman) weights, which pull θ short; the two happened to cancel near the truth. combine had only the Neyman weights, and read low. Both are fixed — the joint seed is now the magic-angle sum, in which Ir cancels exactly, and the one-detector Ir fit re-weights from its model (Pearson/IRLS), the same as every other fit in this operation. ⚠ WHAT IS LEFT IS SHARED, AND IS NOT A DEFECT OF ANY ESTIMATOR: with r∞ FREE (fit_rinf=true, the default) every one of the three reads θ LOW at low counts — measured medians 1.395 / 1.326 / 1.343 at 40 peak counts, 1.479 / 1.439 / 1.433 at 200, 1.470 / 1.462 / 1.461 at 1000 for a truth of 1.50 — because r∞ is constrained ≥ 0 and cannot absorb a downward tail fluctuation, so θ takes it. With r∞ pinned all three are within 1–2% at 40 counts. Pin r∞ for a free rotor, or use global_theta=fix, when per-pixel θ at low counts is the measurement. ratio stays the default because its median is the closest of the three with r∞ free and nothing separates them with it pinned; joint/combine have a ~10% narrower θ spread at 200–1000 counts. Under the v3.12.0 default (irf_model=gaussian) most no-FIR data never reaches these: a fitted response routes the run down the one-detector path instead |
| `aniso_model` | string | `"exp"` | `exp`, `loglin` | fit method only: exp = VARPRO fit r(t)=rinf+Σγ·exp(-t/θ) (model A, non-associative + residual); loglin = fast intensity-weighted log-linear seed (rinf=0) |
| `aniso_weighting` | string | `"poisson"` | `poisson`, `counts`, `counts_sq`, `unit` | fit only, and only for aniso_estimator=ratio: how the r(t) fit weights each bin. poisson (default) = 1/var(r), i.e. w ∝ the photon count, which is what RT has always used. counts = one further factor of the count; counts_sq = two. ⚠ THESE ARE NOT IMPROVEMENTS WHERE THE MODEL HOLDS: at 5000 and 500 peak counts/bin the Poisson weighting is within 2% of the CRLB and every heavier one is worse (Gauss–Markov). They win only at ~50 counts/bin, and there they are compensating for the ratio estimator's missing moments rather than adding information — aniso_estimator=joint is the real fix. unit = equal weights, for data that are NOT counts; on the ratio at low counts it is catastrophic (+33000% bias measured). Their real use is as a MODEL-ADEQUACY DIAGNOSTIC: if the model is right, θ should be invariant to the weighting within the noise, and if it moves, the model or the tail is wrong |
| `beta1_manual` | number | `0` |  | global_beta=manual: the held amplitude of the SLOWER rotor, anisotropy units (β₁ = (r₀ − r∞)·γ₁) |
| `beta2_manual` | number | `0` |  | global_beta=manual: the held amplitude of the FASTER rotor, anisotropy units (β₂ = (r₀ − r∞)·γ₂) |
| `bg_threshold` | number | `10` |  | Skip pixels whose magic-angle total peak is below this |
| `bin_model` | string | `"sampled"` | `sampled`, `integrated` | What the fit's model takes a time bin to hold (3.34.0): sampled - each decay's value at the start of a bin, the model until 0.9.94 and the default; integrated - each decay counted over its bin, as a recording counts photons. Moves r0 (the fast part of the anisotropy) and where a response has to sit: on a twin r0 reads 0.349 for 0.343 integrated where sampled reads 0.25-0.30, and irf_shift_auto reads a response handed over 2 bins late as -2.0 bins where sampled reads -1.5. With a measured FIR that was recorded apart from the sample, fit the shift with it (irf_shift_auto; not turned on by this). The fit, the shift scan and a fitted Gaussian. The AB-plot's closed form inverts the sampled model whatever is chosen: with integrated it takes the FIR half a bin later than that model places it (3.35.0), so its lifetime does not move with the choice. With no FIR the choice reaches nothing. The note says which ran |
| `bin_radius` | integer | `0` |  | Spatial neighbourhood binning (TRFAIM parity): sum the (2r+1)x(2r+1) neighbour decays (truncated at the image edge) into each pixel before the fit/AB-plot — photon pooling for low-count data. 0 = off. ND and SPC (event-native gather) |
| `dt_ns` | number | `0.04883` |  | TCSPC bin width fallback (ns) when no calibration is set |
| `fit_bg` | boolean | `false` |  | fit only: fit a constant background per polarised channel (VARPRO, non-negative, alongside the decay components) and subtract it before the magic-angle sum and the r(t)/Ir inversion. Without a FIR the fit runs on the tail from the channel peak |
| `fit_rinf` | boolean | `true` |  | fit only: fit the residual anisotropy r∞ as a free offset (default; hindered rotors). false = fix r∞ ≡ 0 (freely rotating species) — on short TCSPC windows a long θ is nearly degenerate with the r∞ offset, and fixing it removes the 2-θ collapse mode and tightens every rotational parameter (template MC: collapse 25% → 0, scatters 2–4× smaller). ⚠ AND A BIAS AT LOW COUNTS THAT EVERY PATH SHARES: r∞ is constrained ≥ 0 (as the anisotropy amplitudes are), so a downward fluctuation of the tail cannot be absorbed by r∞ and is absorbed by θ instead, while an upward one goes to r∞ — either way θ shortens. Measured on the no-FIR estimators (10×10, truth θ 1.50): with r∞ free the per-pixel median θ reads 7–12% low at 40 peak counts, 1–5% at 200, 2–3% at 1000, on all three; pinned, within 1–2% at 40. This is the constrained estimator, not a fitter defect. For a free rotor pin r∞; for hindered rotors at low counts use global_theta=fix, which takes θ from the aggregate where the constraint does not bite |
| `fit_scatter` | boolean | `false` |  | fit+FIR only: additionally fit a scattered-excitation component (the channel's own FIR shape, B_c = bg + scatter·L_c) and subtract it with the background. Ignored without a FIR |
| `fit_t0_ns` | number | `-1` |  | fit only: time of the first bin included in the lifetime and anisotropy fits (ns from the start of the TCSPC window). -1 = automatic. With a FIR (a reconvolution, which describes the rise): the start of the live window - bin 0, or after the blank bins a TAC window begins with (v3.23.0: until then a reconvolution fitted from bin 0 whatever this said). Without a FIR: the peak of the whole-image AGGREGATE magic-angle decay. Never the per-pixel peak — picking each pixel's own argmax selects on that pixel's noise and biases the fit (see the manual's Design section) |
| `fit_t1_ns` | number | `-1` |  | fit only: time of the LAST bin included in the lifetime and anisotropy fits (ns). -1 = automatic: the end of the live window - the TCSPC window's end, or before it where the whole image's decay stops being one: a TAC window's last bins fall away, and in reversed start-stop the counts rise before they do (v3.23.0; the result's note says which bins were fitted). Use it when the late tail is contaminated (afterpulsing, a wrapped next pulse, a detector artefact) — those bins carry almost no signal and, weighted by 1/sqrt(counts), disproportionate leverage. Implemented by ZEROING THE WEIGHTS beyond this bin, not by truncating the decay: the reconvolution paths build the model over the whole window and shortening the input would change the model rather than the fit range |
| `g_gate_hi_ns` | number | `0` |  | gate/gate_map: gate window end (ns) |
| `g_gate_lo_ns` | number | `0` |  | gate/gate_map: gate window start (ns). lo>=hi → AUTOMATIC: the post-peak sliding window with the SMALLEST I_par/I_perp, which is where the anisotropy has decayed and the FIR's own tail has not yet taken over. ⚠ v3.4.0 changed this from a blind last-10%-of-the-window, measurably +3.8% to +72% wrong because the far tail of a real decay is dominated by the FIR tail re-imaging the peak, where the anisotropy is maximal. Numbers move on every gate/gate_map run that did not set an explicit window |
| `g_mode` | string | `"manual"` | `manual`, `gate`, `gate_map` | G-factor source (TRFAIM parity): manual = the G_factor value; gate = Σgate I_par/Σgate I_perp on the IMAGE AGGREGATE over a window where the anisotropy has decayed (ratio → G) — automatically the post-peak window of smallest ratio, or with incomplete on the baseline before the rise (v3.24.0: the previous pulse's tail, the latest time the window holds; from the live window's first bin); gate_map = the same ratio per pixel on the binned decays, falling back to the aggregate G where a pixel's gate is empty. ⚠ A gate-derived G is only valid when r∞ = 0: with a residual anisotropy the ratio floors at G(a+b_p·r∞)/(a+b_s·r∞), measured 1.84 for a G of 1.2 at r∞ = 0.20 — measure G on a freely-rotating reference and use manual for hindered rotors |
| `global_beta` | string | `"off"` | `off`, `fix`, `manual` | abplot with n_theta=2 (v3.19.0): the THIRD two-rotor mode — the amplitudes β₁ (slow) / β₂ (fast) held on every pixel and the θ₁/θ₂ pair solved per pixel (r∞ per pixel too). For an experiment where geometry fixes the amplitude split (a probe wobbling in a cone) and the environment moves the times. fix = the amplitudes of the whole-image aggregate's own free pair; manual = beta1_manual / beta2_manual (anisotropy units: β = (r₀ − r∞)·γ — a reference region's, or the geometry's). ⚠ MEASURED (32 columns of θ 2 → 6 ns at a fixed 0.4 / 0.6 composition, 1500 peak counts): the FREE pair per pixel does not follow the ramp (rms log-ratio 1.5, a third of the pairs on a band edge); held at the TRUE amplitudes it does (0.19; 0.10 at 5000 counts); held at the AGGREGATE's it follows the shape but reads ~20 % low (0.26), because an aggregate over a θ gradient is not a two-rotor decay and its composition comes out 0.48 / 0.52 — fix assumes the composition is uniform, and when it is not, take the amplitudes from a region that is (manual). Ignored with global_theta=fix (a pair with everything held is not a solve). Recorded under phasor_beta_global |
| `global_theta` | any | `"off"` | `off`, `seed`, `fix` | spatially-global θ (FLIMfit-style, §7.3). fit: off = fully per-pixel; seed = fit θ (and τ) once on the whole-image aggregate and use them as per-pixel INITIAL values only (θ stays free); fix = two-pass — aggregate θ fixed, only per-pixel amplitudes fitted. abplot (v3.18.0): fix = the closed form solves θ (or the θ₁/θ₂ pair with n_theta=2) ONCE on the whole-image aggregate and every pixel solves only its amplitudes — β₁, β₂ (→ gamma1/gamma2), r∞ — the linear problem, which is the per-pixel map that measures something (seed is off on this path: a closed form takes no seed). Recorded under phasor_theta_global. Boolean accepted for back-compat (true=fix, false=off) |
| `harmonic` | integer | `1` |  | AB-plot only: phasor harmonic of the laser period |
| `incomplete` | boolean | `false` |  | fit+FIR only: incomplete (high rep-rate) decay → periodic/circular reconvolution so the wrapped-around tail is modelled. ⚠ Leave it OFF on a decay that has not finished by the end of the window and the anisotropy pays before the lifetime does: measured noiseless with two responses, a tail of 1.3% of the peak at the window's end (tau 3 ns in 13 ns) reads theta +3% and r0 -3% under the linear model, a 7% tail (tau 5 ns) theta +13%, r0 -12%, tau -2%. Since v3.16.0 a run with a loaded response and this off reports that tail fraction (aggregate e^{-T/tau}) under incomplete_check in the stored parameters and warns above 1%. The template sets (RT_testdata, RT_detector_modes) are built with circular convolution: fit them with this ON |
| `irf` | array of number | none |  | fit only: instrument response on the dt grid (one detector). Present → reconvolution fit of the magic-angle total + anisotropy; absent → direct r(t) inversion |
| `irf_decay` | integer | `0` |  | which decay of a source is taken when one is (counted from 0, in block / channel order): with irf_pair one, with irf_par_source / irf_perp_source, or a source of a single-detector day whose file holds two decays. With two sources, one that holds a single decay gives that one |
| `irf_dt_ns` | number | `0` |  | the bin width the irf / irf_par / irf_perp arrays are on, when it is not the data's: they are then put on the data's time axis by time. 0 = they are on the data's bins (as before 3.26.0). Written by the operation when it took the response from a source |
| `irf_from` | string | `""` |  | written by the operation, not read as a setting: where the response that ran came from (the item, its file, how it was put on the data's bins). A stored step whose irf_from begins 'kept with the item' follows its item's kept response when it is run again |
| `irf_fwhm_ps` | number | `170` |  | irf_model assumed only: the simulated Gaussian response's full width at half maximum in ps. 170 by default - Exp Fit's and Phasor's assumed width; set it to the instrument's own (it varies between TCSPC systems). With irf_model gaussian (the default) it is not used, and the result's note says so when it is not 170; with a FIR given or irf_model none it does nothing |
| `irf_model` | string | `"gaussian"` | `gaussian`, `assumed`, `none` | what to do when NO FIR is given. gaussian (the default: until 3.30.0, and again from 3.31.0) = a Gaussian response whose CENTRE AND WIDTH are fitted to the whole image's magic-angle decay, used exactly as a loaded FIR would be (reconvolution fit, the closed form's deconvolution, the theta band from its width). assumed = a simulated Gaussian of irf_fwhm_ps (170 ps), its centre fitted with the width held (the default in 3.30.0 alone, FIMAS 0.9.88): for when the instrument's width is known. Measured on a noise-free twin (tau 3.3 ns, 48.8 ps bins, rotors of 0.144 and 1.5 ns): with a true Gaussian response of 100 / 170 / 250 / 300 ps the fitted width reads 0.140 / 0.143 / 0.142 / 0.144 and 1.50 / 1.51 / 1.50 / 1.51, the lifetime within 0.1 %; an assumed 170 ps reads 0.122 / 0.141 / 0.189 / 0.230 and 1.42 / 1.50 / 1.66 / 1.80, the lifetime -0.6 to +2.3 %. ⚠ Either is used only if it fits the decay BETTER than no response at all (2% on reduced chi2); on data with no rise it is refused and the run goes on without, so a response is never invented. ⚠ A Gaussian is not a detector. A response with a tail is read by neither: on a twin whose response holds 30 % of its counts in a 0.5 ns tail the fitted width reads the lifetime +4 %, the 0.144 ns rotor 0.09 and the 1.5 ns one 1.9 (an assumed 170 ps: +6 %, 0.12-0.19, 2.1-2.3); on Kai's dual-detector file (two responses of 263 and 223 ps with tails) both read the lifetime 4.5-4.6 ns and no fast rotor where the two measured responses read 3.32 ns and 0.144 ns - give the measured response when there is one. The centre, width and both chi2 are recorded under irf_synth in the stored parameters and the response itself as irf, so a reopened result shows what was used and re-runs on it. none = no response, the ratio/joint/combine estimators. With a FIR given this does nothing |
| `irf_pair` | string | `"auto"` | `auto`, `one` | auto: a source (or a kept response) with two decays is the two channels' responses, in order; one: one response for both channels (irf_decay says which decay) |
| `irf_par` | array of number | none |  | fit only: parallel-detector FIR (two-detector). With irf_perp → joint two-detector reconvolution fit (ΔL), §7.1 |
| `irf_par_source` | string | `""` |  | the parallel detector's response by its source (uuid, item name or file path), with irf_perp_source: the two-detector fit from two separate sources (irf_decay says which decay of each) |
| `irf_perp` | array of number | none |  | fit only: perpendicular-detector FIR (two-detector), paired with irf_par |
| `irf_perp_delay_ns` | number | `0` |  | two measured responses only (v3.29.0): the PERPENDICULAR response's delay against the parallel one, in ns (+ = the perpendicular channel's response is later than it was recorded, - earlier). 0, the default, takes the pair as recorded. For a pair whose two channels were not timed together with the data, or a detector path whose delay is known. Applied to the perpendicular response alone, on top of irf_shift_ns (which moves both). ⚠ r0 and theta hang on it: 10 ps moves r0 by 0.05-0.07 and theta by 13-22 % on a 0.15 ns rotor (measured on a dual-detector file, 2026-11-13) - set it from a measurement, not to make a number come out. With one response or a fitted one there is nothing to delay: not applied, and said. |
| `irf_perp_source` | string | `""` |  | the perpendicular detector's response by its source, with irf_par_source |
| `irf_shift_auto` | boolean | `false` |  | a measured FIR, under the fit and the AB-plot alike (v3.17.0; the AB-plot's scan weighs the fit's window since 3.32.0): FIT the FIR time shift on the whole-image aggregate — a reduced-chi2 scan of the reconvolved lifetime model over the shift, coarse grid then golden-section to sub-bin precision (one FIR: on the magic-angle sum, which is I(t) alone; two FIRs: the parallel channel against its own response, with one extra exponential for the anisotropy term) — and use it instead of irf_shift_ns. Since v3.23.0 the scan weighs only the fit window (fit_t0_ns / fit_t1_ns, else the live window), starts every trial from the lifetimes fitted at zero as well, and keeps zero unless the fit gains on it (a chi2 drop of at least 4 times its reduced value): a fraction of a bin taken from a flat valley costs theta several per cent. The fitted value is recorded as irf_shift_ns and the scan under irf_shift_fit {shift_ns, shift_bins, chi2_red_at_fit, chi2_red_at_zero, range_bins, first_bin, last_bin}, so a reopened result shows the number that ran. Ignored with a synthetic response (its centre is the shift) |
| `irf_shift_ns` | number | `0` |  | a measured FIR, under the fit and the AB-plot alike: fixed sub-bin FIR time shift in ns (+ delays the FIR). Day-to-day drift / grid offset. ⚠ The rotational fit is far more sensitive to it than the lifetime: measured on the A template (theta 1.5 ns, 5000 counts), one bin (0.05 ns) too late reads theta -30% and r0 +14%, four bins fail the anisotropy fit on every pixel. Do not set it from the decay peak against the FIR peak — a convolved decay peaks AFTER its response (+5 bins on A with a true shift of 0); use irf_shift_auto |
| `irf_source` | string | `""` |  | a measured response by its SOURCE: the uuid of an item of the session, an item's name, or a file's path (read through the loaders: a .sdt foil recording), tried in that order. It is put on the data's time axis by time, counts kept (4096 bins onto 256: 16 summed to one). A source with two decays (a dual-detector FIR file's two blocks, a two-channel item) gives the two channels' responses - decay j is channel j's (irf_pair); one decay is one response for both. With no response given at all, the response the item keeps (set in the dialog) is used; "none" = do not use the kept one |
| `lifetime` | string | `"global_fix"` | `per_pixel`, `global_seed`, `global_fix` | fit only: where the magic-angle lifetime tau comes from. global_fix (default) = fit tau ONCE on the whole-image aggregate and hold it for every pixel, solving only the per-pixel amplitudes — tau is a nuisance parameter for the anisotropy fit and pooling the photons is what makes it accurate (measured: per-pixel RMSE 0.275 ns at ~3 counts/bin vs 0.034 ns over 64 pooled pixels, an 8x reduction). global_seed = fit the aggregate and use it as each pixel's INITIAL value only, tau stays free (a convergence aid; measured to buy NO accuracy — the per-pixel RMSE returns to ~0.28). per_pixel = no global stage, each pixel fits tau from its own photons alone (use when tau genuinely varies spatially and there are enough photons per pixel to see it) |
| `method` | string | `"fit"` | `fit`, `abplot` | fit = r(t) inversion + magic-angle lifetime fit; abplot = fit-free Clayton AB-plot/polar phasor (single hindered-rotator seed) |
| `model` | string | `"nonassoc"` | `nonassoc`, `assoc` | reconvolution (FIR) fit only: nonassoc = rank-1 A_ij=α_i·γ_j (model A); assoc = full cross-amplitude matrix A_ij (model B, each lifetime its own anisotropy). Homo-FRET = a fast θ component (n_theta=2) under either. |
| `mu` | number | `1.0` |  | Parallel-detector polariser extinction (fraction of true parallel reaching the parallel detector); 1 = ideal. <1 = cross-talk (§3.3). Direct + one-detector reconv only |
| `n_exp` | integer | `1` |  | Exponentials in the magic-angle total-decay lifetime fit (1 or 2) |
| `n_harmonics` | integer | `-1` |  | how many phasor harmonics the closed-form solve uses when a FIR is supplied (abplot, and the phasor_theta_ns plane beside a fit). Each harmonic adds two real equations, weighted by \|F_I\| squared so a harmonic that carries no signal cannot outvote one that does. -1 (the default since v3.28.0; it was 2) = AUTOMATIC: every harmonic, of the first 8, that the response still passes with at least half its first harmonic's modulation (the weaker of two responses decides; never fewer than 2, or 3 with two rotors) - one count for the run, said in the note. Measured on twins of a dual-detector file (tau 3.3 ns in 12.5 ns): with a 0.26 ns response all 8 pass, and a 0.146 ns rotor reads 0.152 on 93 % of the pixels where 2 harmonics read 0.227 on 64 %; with a 1.2 ns response 4 pass, with 2.2 ns 2 - and 8 there put theta on a fifth of the pixels. A number is taken as given (1 to 8; 0 runs as 1, more than 8 as 8): 1 harmonic + the DC term determines theta and r0 with r_inf pinned at 0; 2 or more solve r_inf as well. A FIT's phasor seed keeps the band and the count it had (the response's full width and 2 harmonics unless they are given), so no fit moves; its phasor_theta_ns plane is the closed form as described here. Until v3.28.0 -1 chose each PIXEL's count from that pixel's own 2-harmonic theta, which read fast rotors high at ordinary counts |
| `n_immersion` | number | `1.33` |  | Immersion refractive index (sinα0 = NA/n) |
| `n_theta` | integer | `1` |  | rotational correlation components θ (1 or 2). fit: two VARPRO components. abplot: the two-dimensional closed-form scan (needs ≥ 3 harmonics); see rotor_select for what decides between one and two, and global_theta=fix for the per-pixel map that is actually a measurement |
| `nu` | number | `1.0` |  | Perpendicular-detector polariser extinction; 1 = ideal. With mu, un-mixes the channels before the r(t) inversion |
| `order_alpha` | number | `0.05` |  | ftest order selection: significance level for accepting the 2-component model |
| `order_select` | string | `"none"` | `none`, `aic`, `ftest` | fit only: automatic per-pixel 1-vs-2 model-order selection for BOTH the magic-angle exponentials and the rotational components (aniso_model=exp): aic = corrected Akaike criterion; ftest = nested F-test at order_alpha. Overrides the fixed n_exp/n_theta; theta2_ns is populated only where 2 rotational components win |
| `par_channel` | integer | `0` |  | Parallel channel/frame index |
| `perp_channel` | integer | `1` |  | Perpendicular channel/frame index |
| `phasor_harmonics` | integer | `0` |  | written by the operation, not read as a setting: the harmonic count the closed form ran with when n_harmonics was automatic |
| `phasor_seed` | boolean | `true` |  | fit only, needs a FIR: run the closed-form phasor solve first and add its theta to the rotational fit's starting values. Costs one pass over the decay and gives the optimiser a data-derived start rather than a blind ladder. It is added to theta_starts, never instead of them |
| `pol_source` | string | `"channel"` | `channel`, `frame` | Where parallel/perpendicular live |
| `ref_g` | number | none |  | AB-plot only: reference phasor g for calibration (e.g. from the Phasor op on a known-lifetime dye or FIR) |
| `ref_s` | number | none |  | AB-plot only: reference phasor s for calibration |
| `ref_tau_ns` | number | `-1` |  | AB-plot only: reference lifetime (ns) for calibration; <=0 = FIR/scatter reference (ideal phasor (1,0)) |
| `refine_passes` | integer | `3` |  | fit, two FIRs or aniso_estimator=joint with none: maximum passes of the alternating intensity<->anisotropy residual refinement (each pass fits Ir on the intensity-subtracted residual, re-weights from the fitted model, then refits the intensity on the Ir-subtracted residual). Stops early once tau and the primary theta both move less than 0.1%. The one-FIR path does not run it — with one response the magic-angle combination cancels the anisotropy exactly, so there is no cross-term to iterate away (its Ir fit re-weights from its own model instead). ⚠ The no-FIR joint path RUNS it since v3.13.0: it used to take one pass on the same reasoning, but with a seed that ignored Ir and count-derived weights that never got replaced, and the passes are what re-weight the Ir fit from the model |
| `rotor_select` | string | `"ftest"` | `ftest`, `aic`, `fixed` | abplot with n_theta=2 only: what decides between one rotor and two on each solve. ftest (default) = the nested F-test at order_alpha — two rotors are reported only when they beat one by more than two extra parameters always do (n = 2H+1 equations); aic = corrected Akaike; fixed = the pair is reported whenever it is numerically valid (both amplitudes positive, neither under 5 %), as n_theta=2 on the fit path with order_select=none. ⚠ MEASURED (E template, θ 1 + 3 ns, 27 k photons per pixel): the FREE two-rotor closed form on ONE pixel is not a measurement whatever the gate — fixed gives 700 of 1024 pairs, 424 of them on a band edge, θ₁ median 4.4 ns with a third quartile of 61 ns; the whole image solves 3.02 / 0.99 exactly. Use global_theta=fix for the map |
| `t_rep_ns` | number | `0` |  | AB-plot only: laser period (ns) for the phasor frequency; 0 = use the TCSPC window n_t*dt |
| `tail_threshold` | number | `0` |  | Minimum mean counts per bin in the TAIL of a pixel's decays - the last tenth of the fit window, on the weaker of the two polarisation channels (the decays as fitted: with bin_radius, the neighbourhood's) - for the pixel to be fitted. 0 (default) = no gate. 2 is the least that fits reasonably, 5 and more is good. A pixel under it is NaN and the note counts them. abplot: the last tenth of the window's live part (from fit_t0_ns / to fit_t1_ns when given) |
| `theta_max_ns` | number | `-1` |  | fit only: largest rotational correlation time the fit may return (ns). -1 = automatic: 4x the TCSPC window. A rotation much slower than the window IS the residual anisotropy r_inf, and letting theta reach it re-creates the same degeneracy at the slow end |
| `theta_min_ns` | number | `-1` |  | smallest rotational correlation time the fit - and the closed form: the AB-plot, phasor_theta_ns - may return (ns). -1 = automatic: a quarter of the declared FIR's FWHM when there is one (the fit's since v3.25.0 - half in v3.24.0, the full width before; the closed form's since v3.28.0 - the full width before, which the fit's phasor seed keeps), else one time bin. When a quarter or more of the pixels come back on a bound the result's note says so. Set it to let a faster rotor through, or to keep the fit off one. A rotation much faster than the instrument response is not measurable by reconvolution, and allowing the fit to go there is not harmless — the theta->0 basis column tends to the FIR itself, which is degenerate with a free r_inf, and the fit then pins theta at the bound and inflates r0 (measured: theta -99.9%, r0 +140% at theta=0.5 ns before this bound existed) |
| `theta_starts` | integer | `4` |  | fit only: how many starting values the rotational fit tries, geometrically spaced across the theta band, keeping the lowest cost. One fixed seed is not enough: on a noiseless two-lifetime associative fixture with a true theta of 1.5 ns the single-seed fit returned 144.95 ns (chi2 0.0377) while the same fit started near the truth returned 1.50 ns (chi2 0.0000). 1 = the old single-seed behaviour |
| `weighting` | string | `"poisson_model"` | `poisson_model`, `poisson_data`, `unit`, `poisson_mle` | fit only: least-squares weighting of the magic-angle lifetime fit. ⚠ THE POISSON OPTIONS ASSUME THE DATA ARE PHOTON COUNTS. poisson_model (default) = 1/sqrt(fitted model), Pearson/IRLS — measured median bias +0.85/+0.14/+0.07/-0.06 % at 3/6/20/100 counts per bin. poisson_data = 1/sqrt(observed count), Neyman — what RT shipped before 2026-08-31, measured +8.8/-2.7/-16.2/-5.8 % over the same sweep, kept only for reproducing an older analysis. unit = equal weights, for data that are NOT counts (normalised, scaled, or background-subtracted to O(1) amplitudes) where a Poisson variance model does not apply poisson_mle = the actual Poisson likelihood, minimised as deviance residuals over τ and the amplitudes together (not separable, so no VARPRO), warm-started from the Pearson solution. ⚠ MEASURED, single exponential with FIR, 300 realisations per cell, τ bias / RMSE — Pearson vs MLE: 0.3 counts/bin +2.06% / 0.332 vs +0.87% / 0.318; 1.0: +0.75% / 0.170 vs +0.21% / 0.164; 1.5: +0.45% / 0.131 vs +0.08% / 0.129; 3.0: +0.58% / 0.102 vs +0.40% / 0.102; 10 and 30: indistinguishable. So it cuts the BIAS by 2-5× where there are very few counts, buys 2-4% on RMSE there, nothing above ~3 counts/bin, and costs ~1.6× the time. ⚠ An earlier note in this project claimed 16× on RMSE at 1.5 counts/bin; that was NOT reproduced and should be disregarded. Lifetime fit only; the two-detector fitter falls back to Pearson |
<!-- parameters:end RT -->

<!-- examples:begin RT_phasor -->
## Worked examples on the template data kit: RT_phasor

No worked example on the kit yet.

<!-- examples:end RT_phasor -->










<!-- parameters:begin RT_phasor -->
## Parameter reference: RT_phasor 1.15.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `G_factor` | number | `1.0` |  | Detection-efficiency ratio applied to the perpendicular channel (g_mode=manual) |
| `NA` | number | `1.2` |  | Objective numerical aperture (high-NA aperture weights, Axelrod 1979) |
| `beta1_manual` | number | `0` |  | global_beta=manual: the held amplitude of the slower rotor (anisotropy units) |
| `beta2_manual` | number | `0` |  | global_beta=manual: the held amplitude of the faster rotor (anisotropy units) |
| `bg_threshold` | number | `10` |  | skip pixels whose magic-angle peak is below this |
| `bin_model` | string | `"sampled"` | `sampled`, `integrated` | RT's bin_model (1.14.0), forwarded: what a time bin holds in a reconvolution model - sampled at its start (the default) or counted over it. The closed form inverts the sampled model either way: here the parameter reaches only the FIR shift scan (irf_shift_auto) and a Gaussian fitted when no FIR is given, and with integrated the closed form takes the FIR half a bin later than they place it (1.15.0) |
| `bin_radius` | integer | `0` |  | spatial neighbourhood binning radius in pixels (0 = per pixel) |
| `dt_ns` | number | `0.04883` |  | TCSPC bin width (ns) when the item does not carry one |
| `g_gate_hi_ns` | number | `0` |  | gate/gate_map: window end (ns) |
| `g_gate_lo_ns` | number | `0` |  | gate/gate_map: window start (ns); lo>=hi = AUTOMATIC (the post-peak window of smallest I_par/I_perp) |
| `g_mode` | string | `"manual"` | `manual`, `gate`, `gate_map` | where G comes from: the value above, a data-derived gate, or a per-pixel gate map |
| `global_beta` | string | `"off"` | `off`, `fix`, `manual` | n_theta=2 (1.5.0): the third two-rotor mode — hold the AMPLITUDES beta1 (slow) / beta2 (fast) on every pixel and solve the theta pair (and r_inf) per pixel. fix = the whole-image aggregate's own pair's amplitudes; manual = beta1_manual / beta2_manual (anisotropy units, beta = (r0 - r_inf) gamma). Measured on a theta ramp at a fixed 0.4/0.6 composition: the free pair per pixel does not follow it (rms log-ratio 1.5); held at the true amplitudes it does (0.19 at 1500 peak counts); held at the aggregate's it follows but reads ~20 % low (0.26) — the aggregate over a gradient is not a two-rotor decay. Ignored with global_theta=fix. Recorded under phasor_beta_global |
| `global_theta` | string | `"off"` | `off`, `fix` | fix = solve theta (the theta1/theta2 pair with n_theta=2) ONCE on the whole-image aggregate and hold it on every pixel, which solves only its amplitudes beta1, beta2 (-> gamma1/gamma2) and r_inf — the linear problem. Measured on the E template: gamma1 per pixel 0.494 [0.40, 0.60] for a truth of 0.5; on a 5 %-95 % fraction ramp the per-column medians follow it to 0.02. Recorded under phasor_theta_global |
| `harmonic` | integer | `1` |  | AB-plot phasor harmonic of the laser period |
| `incomplete` | boolean | `false` |  | the decay has not finished by the window's end (a high repetition rate): the window is one period. It decides where an automatic gate (g_mode gate / gate_map) reads G - the baseline before the rise, the previous pulse's tail and the latest time the window holds, where without it the gate is the post-peak window of smallest ratio (which floors above G when r_inf is not 0) - and a fitted Gaussian response (irf_model) is fitted periodically. The closed form itself is periodic by construction |
| `irf` | array of number | none |  | single shared FIR; both channels are calibrated by it |
| `irf_decay` | integer | `0` |  | which decay of a source is taken when one is (counted from 0, in block / channel order). With two sources, one that holds a single decay gives that one |
| `irf_dt_ns` | number | `0` |  | the bin width the irf / irf_par / irf_perp arrays are on, when it is not the data's (they are then put on the data's time axis by time); 0 = the data's bins |
| `irf_from` | string | `""` |  | written by the operation, not read as a setting: where the response that ran came from (the item, its file, how it was put on the data's bins). A stored step whose irf_from begins 'kept with the item' follows its item's kept response when it is run again |
| `irf_fwhm_ps` | number | `170` |  | irf_model assumed only: the simulated Gaussian response's full width at half maximum in ps. 170 by default - Exp Fit's and Phasor's assumed width; set it to the instrument's own (it varies between TCSPC systems). With irf_model gaussian (the default) it is not used, and the result's note says so when it is not 170; with a FIR given or irf_model none it does nothing |
| `irf_model` | string | `"gaussian"` | `gaussian`, `assumed`, `none` | what to do when NO FIR is given. gaussian (the default: until 3.30.0, and again from 3.31.0) = a Gaussian response whose CENTRE AND WIDTH are fitted to the whole image's magic-angle decay, used exactly as a loaded FIR would be (reconvolution fit, the closed form's deconvolution, the theta band from its width). assumed = a simulated Gaussian of irf_fwhm_ps (170 ps), its centre fitted with the width held (the default in 3.30.0 alone, FIMAS 0.9.88): for when the instrument's width is known. Measured on a noise-free twin (tau 3.3 ns, 48.8 ps bins, rotors of 0.144 and 1.5 ns): with a true Gaussian response of 100 / 170 / 250 / 300 ps the fitted width reads 0.140 / 0.143 / 0.142 / 0.144 and 1.50 / 1.51 / 1.50 / 1.51, the lifetime within 0.1 %; an assumed 170 ps reads 0.122 / 0.141 / 0.189 / 0.230 and 1.42 / 1.50 / 1.66 / 1.80, the lifetime -0.6 to +2.3 %. ⚠ Either is used only if it fits the decay BETTER than no response at all (2% on reduced chi2); on data with no rise it is refused and the run goes on without, so a response is never invented. ⚠ A Gaussian is not a detector. A response with a tail is read by neither: on a twin whose response holds 30 % of its counts in a 0.5 ns tail the fitted width reads the lifetime +4 %, the 0.144 ns rotor 0.09 and the 1.5 ns one 1.9 (an assumed 170 ps: +6 %, 0.12-0.19, 2.1-2.3); on Kai's dual-detector file (two responses of 263 and 223 ps with tails) both read the lifetime 4.5-4.6 ns and no fast rotor where the two measured responses read 3.32 ns and 0.144 ns - give the measured response when there is one. The centre, width and both chi2 are recorded under irf_synth in the stored parameters and the response itself as irf, so a reopened result shows what was used and re-runs on it. none = no response, the ratio/joint/combine estimators. With a FIR given this does nothing |
| `irf_pair` | string | `"auto"` | `auto`, `one` | auto: a source (or a kept response) with two decays is the two channels' responses, in order; one: one response for both channels (irf_decay says which decay) |
| `irf_par` | array of number | none |  | parallel-channel FIR |
| `irf_par_source` | string | `""` |  | the parallel channel's response by its source (uuid, item name or file path), with irf_perp_source |
| `irf_perp` | array of number | none |  | perpendicular-channel FIR |
| `irf_perp_delay_ns` | number | `0` |  | two measured responses only (1.10.0): the PERPENDICULAR response's delay against the parallel one, in ns (+ = later than it was recorded). 0, the default, takes the pair as recorded. Applied to the perpendicular response alone, on top of irf_shift_ns. ⚠ r0 and theta hang on it: 10 ps moves r0 by 0.05-0.07 and theta by 13-22 % on a 0.15 ns rotor - set it from a measurement. With one response or a fitted one: not applied, and said. |
| `irf_perp_source` | string | `""` |  | the perpendicular channel's response by its source, with irf_par_source |
| `irf_shift_auto` | boolean | `false` |  | a measured FIR only (declared since 1.13.0; RT's own irf_shift_auto, which this operation always forwarded): FIT the FIR time shift on the whole image's decay - a reduced-chi2 scan of the reconvolved lifetime model over the shift (one FIR: on the magic-angle sum; two FIRs: the parallel channel against its own response) - and use it instead of irf_shift_ns. Zero is kept unless the fit gains on it. The fitted value is recorded as irf_shift_ns and the scan under irf_shift_fit, and the result's note says it. Ignored with a fitted or assumed Gaussian (its centre is the shift) |
| `irf_shift_ns` | number | `0` |  | fixed sub-bin FIR time shift (ns; + delays the FIR) |
| `irf_source` | string | `""` |  | a measured response by its SOURCE: the uuid of an item of the session, an item's name, or a file's path (read through the loaders: a .sdt foil recording), tried in that order. It is put on the data's time axis by time, counts kept (4096 bins onto 256: 16 summed to one). A source with two decays gives the two channels' responses - decay j is channel j's (irf_pair); one decay calibrates both. With no response given at all, the response the item keeps is used; "none" = do not use the kept one |
| `mu` | number | `1` |  | polariser extinction, parallel arm (1 = ideal, no leakage) |
| `n_harmonics` | integer | `-1` |  | harmonics the closed-form solve uses when a FIR is supplied, weighted by \|F_I\| squared. -1 (the default since 1.9.0; it was 2) = AUTOMATIC: every harmonic, of the first 8, that the response still passes with at least half its first harmonic's modulation (the weaker of two responses decides; at least 2, 3 with two rotors) - one count for the run, said in the note and kept in the result's step as phasor_harmonics. A number is taken as given (1 to 8; 0 runs as 1, more than 8 as 8): 1 + the DC term determines theta and r0 with r_inf pinned at 0; 2 or more solve r_inf too. A step that names a number runs as before |
| `n_immersion` | number | `1.33` |  | Immersion refractive index (sina0 = NA/n) |
| `n_theta` | integer | `1` |  | rotational components: 1, or 2 for the two-dimensional scan (needs >= 3 harmonics; rotor_select decides between one and two; global_theta=fix for the per-pixel map) |
| `nu` | number | `1` |  | polariser extinction, perpendicular arm (1 = ideal) |
| `par_channel` | integer | `0` |  | index of the parallel channel/frame |
| `perp_channel` | integer | `1` |  | index of the perpendicular channel/frame |
| `phasor_harmonics` | integer | `0` |  | written by the operation, not read as a setting: the harmonic count the closed form ran with when n_harmonics was automatic |
| `pol_source` | string | `"channel"` | `channel`, `frame` | which axis carries the two polarisations |
| `ref_g` | number | none |  | AB-plot reference phasor g for calibration |
| `ref_s` | number | none |  | AB-plot reference phasor s for calibration |
| `ref_tau_ns` | number | `-1` |  | AB-plot reference lifetime (ns); <=0 = FIR/scatter reference (ideal phasor (1,0)) |
| `rotor_select` | string | `"ftest"` | `ftest`, `aic`, `fixed` | n_theta=2: what decides between one rotor and two on each solve — the nested F-test at 5 % (default), corrected Akaike, or fixed = the pair whenever it is numerically valid. Measured: the FREE pair on ONE pixel is not a measurement whatever the gate (E template: 424 of 700 pairs on a band edge); use global_theta=fix |
| `t_rep_ns` | number | `0` |  | laser period (ns) for the AB-plot frequency; 0 = the TCSPC window n_t*dt |
| `tail_threshold` | number | `0` |  | Minimum mean counts per bin in the TAIL of a pixel's decays - the last tenth of the window's live part (from fit_t0_ns / to fit_t1_ns when given), on the weaker of the two polarisation channels (with bin_radius, the neighbourhood's) - for the pixel's phasor to be solved. 0 (default) = no gate. 2 is the least that reads reasonably, 5 and more is good. A pixel under it is NaN and the note counts them |
| `theta_max_ns` | number | `0` |  | upper edge of the physical theta band (0 = automatic: 4x the TCSPC window) |
| `theta_min_ns` | number | `0` |  | lower edge of the physical theta band (ns). 0 = automatic: a quarter of the response's width (the wider of two; since 1.9.0 - the full width before), or one time bin with no response. A theta that settles ON an edge is a clamp, not a measurement: NaN, and the note says on how many pixels |
<!-- parameters:end RT_phasor -->

<!-- speed:begin RT -->
## Speed and threads — RT

**Uses every compute thread** — every pixel's fit is its own, and the pixels are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 48 × 48 image of two channels × 256 bins: 10.3 s on one thread, 2.0 s on 14 (5.1×). On a workstation with 16 cores (32 hardware threads): 8.88 s on one thread, 0.88 s on 32 (10×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end RT -->

<!-- speed:begin RT_phasor -->
## Speed and threads — RT_phasor

**Uses every compute thread** — RT's phasor path: the pixels are shared among the threads.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end RT_phasor -->

**A missing sample** is left out *(3.22.3; RT_phasor 1.6.3)* of the whole-image aggregates (the response's shift, the Gaussian response, the G gate, t₀, the global lifetime and θ — one missing pixel turned them off), of `bin_r`'s pool (a bin the window measured nowhere is missing), of the G gate map and of abplot's background. A pixel whose pooled decay holds a missing bin is not fitted.

## Design & implementation

### The closed form under the integrated model; the kernel at any lifetime; what the review found (v3.35.0, RT_phasor 1.15.0, 0.9.96, increment 155h)

From the viewer cells on 0.9.95 and the independent review of 155d2–155g
(2026-11-17); Kai: *"can you try to wrap up 155?"*

**The closed form inverts the sampled model.** RT's closed form — the
AB-plot, RT_phasor, the `phasor_theta_ns` plane, the phasor seed, the
*phasor* column of the two dialogs' readouts — divides the decays' transforms
by the response's and inverts with the *sampled* geometric sums
(`aniso_phasor.h`). 155g wrote that it "has no model of a bin" and let
`bin_model: integrated` reach the shift scan under it. The integrated scan
places a response where a recording that counts over its bins has it; the
sampled inversion wants it half a bin later (the sampled scan reads a
response on the data's clock as +0.5 bin). So with *Counted over the bin* the
closed form read the lifetime half a bin of phase long:

| | shift | closed-form τ |
|---|---|---|
| Kai's file (8 × 8, the foil FIR, `incomplete`, G from the gate), RT_phasor, sampled | −0.11 bin | 3.326 |
| the same, integrated, 0.9.95 | −0.57 bin | 3.412 |
| the same, integrated, **155h** | −0.57 bin, taken at −0.07 | **3.318** |
| twin, truth 3.300, the response on the data's clock, sampled, shift fitted | +0.52 bin | 3.305 |
| the same, integrated, 0.9.95 | +0.00 bin | 3.402 |
| the same, integrated, **155h** | +0.00 bin, taken at +0.50 | **3.308** |

Since 3.35.0 a closed form takes its response through
`fit::closed_form_shift_bins(shift, model)` (`reconvolution.h`): the shift as
it is under `sampled`, half a bin more under `integrated` — a measured
response, a shifted one and a fitted Gaussian alike. One function for the
operation and both dialogs. r₀ and θ of the closed form do not move by it
(0.2972 / 0.1601 for 0.2972 / 0.1601 on his file); they stay the sampled
model's reading, which is low for a rotor of a few bins (0.28 for 0.35 at
θ 0.15 ns on the twin) — an integrated inversion is a phase B row. With
`integrated`, a response on the data's clock and no shift fit, the closed
form now reads the twin (3.31); under `sampled` it reads that case half a bin
long (3.402), as it always did — fit the shift there.

A step with the AB-plot or RT_phasor and `bin_model: integrated` **moves**
(a Known Issues row, before 0.9.96); the option is a day old and not the
default. No fit plane moves: his file's integrated fit reads 3.31254 /
0.14521 / 0.41002 / 0.03100 before and after.

**The integrated kernel at any lifetime.** 155g formed the column as
`c·sampled[i] + (w0 − c)·irf[i]`, `c = 2(cosh x − 1)/x²`, `x = dt/τ`. That
cancels as `c` grows like eˣ/x²: against a direct sum, 2·10⁻⁷ of the peak at
dt/τ 24, 9 % at 38, a column of zeros at 49, NaN where e^(−dt/τ) underflows —
and the search boxes go down to a hundredth of a bin (a free fit with scatter
reached dt/τ 36). The column is now formed one bin back, where nothing
cancels: `integrated[i] = k1·sampled[i−1] + w0·irf[i]`, `k1 = c·r =
((1 − r)/x)²` (the circular form takes `sampled[n−1]` before bin 0 and keeps
its `(1 − rⁿ)` on the response's term); `apply`'s weighting of a sampled
column uses the same `k1` on the sample one bin back. Exact to 10⁻¹⁶ of the
peak from dt/τ 10⁻⁴ to 488, a finite column where `r` underflows; the
derivative to 10⁻¹¹ of a central difference. The recorded medians repeat to
the last printed digit.

**Notes.** Under the AB-plot with `integrated` the note says what happens
("the closed form inverts the sampled model, so it takes the FIR half a bin
later…"), in every such run — it said "it reaches the FIR shift scan and a
fitted Gaussian only" where neither ran. `integrated` with no response
(`irf_model: none`, or a refused Gaussian) ran the sampled tail fit without a
word: the note says the choice reaches nothing there (the bin factor on the
tail columns is a phase B row). The closed form with no response and no
reference phasor reads the recorded decays as they are — r₀ 24 on his file —
and nothing said so: a note now does ("no FIR is used and no reference phasor
is given…"); refusing it is a phase B question, since data with no response
in it is read rightly that way. The trace fit's second run is handed the
run's own Gaussian as such (`irf_synth`), so "a measured FIR … stays where it
was given" is no longer said of it.

**The trace fit under a gate map.** With `g_mode: gate_map` and the gate
automatic, *Fit current trace* placed the gate on the shown decay where the
map places it on the whole image (r∞ 0.0084 for the map's 0.0148 on a twin).
It is handed the run's gate (`run_level.gate_first_bin` / `gate_last_bin`);
`RT155f2`'s law has the case.

**The step.** A `run_level` fed back in a step is dropped at the start of a
run: a run that writes none (the AB-plot with G by hand) kept a stale one. It
is a run's record, the AB-plot's with a gate too. `describe_params` of RT and
RT_phasor names `shiftfit` (`irf_shift_auto`) and `bin-integrated`;
RT_phasor's names a held response's `shift=`; `combine` reads by its name (it
read "joint2ch").

Not done here — phase B rows, each measured by the review: the fitted
Gaussian with two lifetimes is not identifiable against a short component
(τ 1.84 for 3.3 on a one-lifetime twin fitted with `n_exp: 2`; `assumed`
reads 3.2997); r₀ under either Gaussian carries the sampled model's half bin
(0.297 for 0.35 at θ 0.144 ns; 0.343 with `integrated`); a step holding
`irf_par` without `irf_perp` is ignored without a word; RT's dialog shows the
fitted shift only after the first readout, and keeps the tick locked when a
measured response is taken away; the trace fit's drawn curve is sampled and
circular whatever the step says; the key list that reaches the scan lives in
three places.

Tests: `test_fit_reconv` `BinModel.TheIntegratedKernelHoldsAtAnyLifetime`
(dt/τ 10⁻⁴ … 488 against the weights summed in long double, both forms; the
derivative; `r = 0`); `test_rt` `RT155h.TheClosedFormUnderTheIntegratedModel`
(the twin's lifetime under either model with the shift fitted, through RT and
RT_phasor; integrated with no shift fit; the notes; a stale `run_level`; the
summary's words), `RT155f2` (the gate map), `RT155g` (the note's words; the
closed form's lifetime does not move with the choice).

*(v3.35.0, RT_phasor 1.15.0, 0.9.96 (increment 155h, 2026-11-17): the closed form takes the FIR half a bin later under `bin_model: integrated`; the integrated kernel without its cancellation; notes, the summary, `run_level`, the trace fit under a gate map; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting); a stored step that names no `method` - a bare run's, which holds the response it fitted and `run_level` - is read as a fit (the dialog refused it, so every result of `{}` asked at its update); 0.9.111 (160g, the review of 160f; the operation unchanged): a paste that names no `method` keeps the form's (it switched an AB-plot form to a fit and dropped the pasted `t_rep_ns`); moved from one result onto another whose step has the same text, the dialog restores the second (the base kept the form edited on the first, under "restored"); 0.9.114 (162b, the review of 160g, M1 and L1; the operation unchanged): `fit_t0_ns` / `fit_t1_ns` below 0 are automatic, as absent (the Batch window's −1 re-opened as a window from 0 to 0, and the update failed); an AB-plot step that sets `ref_g`, `ref_s`, `ref_tau_ns`, `rotor_select`, `global_beta`, `beta1_manual`, `beta2_manual` or `n_theta` away from its default re-opens "Not fully restored" - the form has no field for them; 0.9.126 (163; the operations unchanged): both dialogs on the two pictures - `enable_two_pictures` (the base's, 157): the source's picture by `source_picture` (the two polarisations' intensity summed, gathered as the decays are), Region (source) its list, the map with its own Region (map), the preview region the last pick in either list (`region_kind` / `region_mask` take a picked map region first), one cursor (the dialog's own map cursor `pv_cx_` gone), `pictures_scene_changed` / `pictures_target_changed` / `pictures_preview_ready` in place of the dialogs' own pane code; no step the dialogs build changes; 0.9.128 (162hc, the review of 163 + 162hb; the operations unchanged): the source picture's cache key holds the polarisation source and the two channels (`source_picture_key`), so a re-open, a paste or a set loaded gets their picture (M-1); `pictures_plane` is the shown frame only for image data polarised by channel, else 0, and channel 0 (a frame step gathered the picture where it cannot change: L-3); a compute-mode Apply that keeps the Calculate preview keeps the map and its pick (the base's guard in both `on_preview_committed`: L-2; RT_phasor keeps the committed preview as `result_src_id_`, as RT does); RT_phasor's Region (source) falls back to the Whole image (`refresh_source_roi_list` → `refresh_roi_list`: L-6); one readout per Calculate (N-1); the photon picture counts the photons on the decay axis only (`region_intensity_shared`, every two-picture dialog's: N-2); the "same picture" sentence holds for one frame (L-5); 0.9.129 (162hd, the review of 162hc; the operations unchanged): the source picture, its cache key and its plane are one definition in the dialog base for both dialogs — `OpDialogBase::polarised_source_picture` / `polarised_picture_key` / `polarised_pictures_plane` (N-1) — and the hold on the readout while a Calculate's map arrives is a scoped rollback (N-2))*

### The model in a bin: sampled or counted (v3.34.0, RT_phasor 1.14.0, 0.9.95, increment 155g)

Kai, 2026-11-16, to the measurements of the bin-integrating model (the note of
that day): *"could we have the option of both A and B to let the user
chose?"*; the name and words agreed; with the integrated model and a measured
FIR, *"have the option off by default"* — *Fit the FIR shift* is offered, not
ticked.

**Using it.** *Model in a bin*, under *Incomplete decay* in the Instrument
group: *Sampled at the bin's start (as it was)* — each decay's value at the
start of a bin, the model until 0.9.94 and the default, so a stored step
keeps its numbers — or *Counted over the bin* — each decay summed over its
bin, as a recording counts photons (`bin_model`: `sampled` | `integrated`).
What moves is the fast part: r₀, and where a response has to sit. The
sampled model wants a response half a bin late; on a response that is on the
data's own clock it reads r₀ low and θ long unless the shift is fitted, and
with the shift fitted r₀ is still low. ⚠ That half bin can hide a measured
FIR's own offset: on `cell1_-075um.sdt` the foil sits −0.57 bin from where
the fluorescence needs it, which the sampled model's half bin nearly cancels
— so with *Counted over the bin* on a FIR recorded apart from the sample,
tick *Fit the FIR shift* too (the note says when it was not).

**Measured** (the note of 2026-11-16; `incomplete`). The twin (τ 3.3, r₀
0.35, r∞ 0.03, noise-free; the fit's r₀ with the earlier pulses' tail is
0.343), the true response, no shift fit — r₀ · θ at θ 0.144 / 0.3 / 1.5 ns:
sampled 0.246 · 0.196, 0.282 · 0.371, 0.325 · 1.685; integrated 0.349 ·
0.141, 0.347 · 0.295, 0.344 · 1.488. Kai's file (8 × 8, the foil FIR, G from
the gate, medians), the shift fitted: sampled τ 3.317, θ 0.1456, r₀ 0.352,
r∞ 0.031, χ² 1.31 (shift −0.11 bin); integrated τ 3.313, θ 0.1452, **r₀
0.410**, r∞ 0.031, χ² 1.32 (shift −0.57 bin). Without the shift fit:
sampled 3.311, 0.140, 0.359 (the variant's run, not repeated on the tree);
integrated 3.282, 0.1256, 0.445, χ² 1.61. (The figures first printed here —
θ 0.1445 / 0.1440 / 0.123, r₀ 0.353 / 0.412 / 0.453 — were the pre-staging
variant's; these are the committed tree's, corrected at 155h.)

**In the code.** Once, in `fimas::fit::Reconvolver` (`BinModel`; the kernel
and its derivative are in Exp Fit's manual). RT passes the step's model to
the reconvolvers of the per-pixel and aggregate fits, to
`fit_irf_shift_windowed` (the shift scan) and to `no_fir_response` (a fitted
Gaussian). The rotor columns go through `Reconvolver::apply`, which under the
integrated model weights a sampled column bin by bin from its local decay.
The tail fits with no response (an identity response) stay as they were: there
is nothing to spread. The AB-plot is a closed form on the recorded decays;
under it, and in **RT_phasor** (1.14.0: the parameter declared and
forwarded), the choice reaches only the shift scan and a fitted Gaussian.
(155g said here that the closed form "has no model of a bin". It has one: its
inversion is the sampled model's — the section above, 155h.) The three previews (`rt_no_fir_preview`,
`rt_fir_shift_preview`, `rt_trace_fit_preview`) pass it on, so the dialogs'
response, shift box and trace fit are the step's under either model.

The note says which model ran wherever one ran (a fit with a response; under
the AB-plot only when the integrated one is asked for), and with the
integrated one, a measured FIR and no shift fit, that the shift is not
fitted. That sentence is new in every such result's note; no plane of a
stored step moves, and no Known Issues row is owed.

Tests: `test_rt` `RT155g.TheIntegratedModelAndTheDefault` (the scan reads a
response two bins late as −2.0 integrated, −1.5 sampled; r₀ and θ on the
twin; the default plane for plane; the notes; a bad name refused, through
RT_phasor too; RT_phasor's scan is RT's; the preview passes it on).

*(v3.34.0, RT_phasor 1.14.0, 0.9.95 (increment 155g, 2026-11-16): `bin_model` — sampled (default) or integrated; the dialogs' "Model in a bin" box; the note says which ran.)*

### Fit current trace (v3.33.0, 0.9.94, increment 155f2)

Kai, 2026-11-14: a button to fit the trace on screen before the whole image
is fitted — *"fit current trace is only for preview and the fitted traces is
able to be exported via the plot export anyway. The user can copy the fitted
numbers by hand."* RT was the fitting analyser without one: its curve was the
closed form's and its fit column the stored map's.

**Using it.** *Fit current trace*, beside the readout's heading, fits the
decays shown — the cursor's pixel, the ROI's or the whole image's sum — with
the settings as they stand. The numbers appear as a **trace fit** column in
the readout, beside the phasor's and the map's; the fitted curves replace the
closed form's on the two plots, and the plot's export saves them. Nothing is
stored and no item is made. The column and the curves stand while those
decays and those settings stand; move the cursor or a setting and they are
gone (press again). Method *fit* only: the AB-plot's readout is already the
region's solve.

**It is the operation.** `fimas::ops::rt_trace_fit_preview`
(`ops/rt_trace_fit.h`) runs RT twice on one-pixel items: first on the whole
image's two decays, and from that run's stored step takes what a single decay
cannot give — the response that ran (resolved, or the Gaussian fitted when
none is given), the fitted FIR shift, G when it is read from a gate, the fit
window (the live window; a tail fit's start) — then on the decays shown, with
those handed over as plain parameters. So the two laws: the trace fit's
numbers are RT's on an item holding those decays with the step the preview
names; and with nothing pooled over the image they are the **map's pixel**.
Measured on `cell1_-075um.sdt` (8 × 8, the foil FIR, the shift fitted, G from
the gate, *Lifetime source: per pixel*): pixels (20, 30) and (41, 12) — τ
3.3009 / 3.3799, θ 0.1524 / 0.1590, r₀ 0.3556 / 0.3431, r∞ 0.0406 / 0.0431 —
equal to the map's pixels to the last digit; the whole image's sum τ 3.317,
θ 0.145, r₀ 0.354, r∞ 0.033 (the map's medians: 3.317, 0.146, 0.352, 0.031).
About 0.8 s a press on that file.

**What is not as the map has it, and is said under the table.** With
*Lifetime source: global* (the default) a map holds the image's lifetime on
every pixel; the trace fit pools it from the decays shown. The same for a
held rotational time (*Global θ*). A neighbourhood (*Bin radius*) is not
added to the decays shown beyond what the region already is.

**RT 3.33.0** keeps what a fit took from the whole image in its step, under
`run_level` — `t0_bin` (a tail fit's start), `first_bin` / `last_bin` (the
reconvolution's window), and with a gate `G`, `gate_first_bin`,
`gate_last_bin`. Written by the operation; nothing reads it back but the
preview. No number moves.

**The curve drawn** is the dialog's forward model at the trace fit's values —
the lifetimes with their fractions, the rotors with their amplitudes, r∞,
through the responses and the shift that ran. A fitted background or scatter
(*Fit background*, *Fit scatter*) and the associative model are in the
numbers and not in the drawn curve.

Tests: `test_rt` `RT155f2.TheTraceFitIsTheOperationsOnThatDecay` (both laws,
six steps: two responses and one, the shift fitted and by hand, a gate, two
lifetimes, the fitted Gaussian, a tail fit, a window by hand; what is pooled
is said; what is no fit is said).

*(v3.33.0, 0.9.94 (increment 155f2, 2026-11-16): `rt_trace_fit_preview`, the dialog's *Fit current trace* and its column; `run_level` in a fit's step.)*

### The FIR shift box is the operation's, in both dialogs; the AB-plot's scan in the fit's window (v3.32.0, RT_phasor 1.13.0, 0.9.93, increment 155f)

The audit of 155d left one gap between the two dialogs: the operation takes
`irf_shift_auto` under either method, RT's dialog had *Fit the FIR shift* and
fitted the shift live, RT_phasor's dialog had only the shift box.

**One function, and it is the operation.** `fimas::ops::rt_fir_shift_preview`
(`ops/rt_shift_fit.h`) runs RT on a one-pixel item whose two channels are the
whole image's two decays — the surrogate `rt_no_fir_preview` already used, now
one helper — with the step's own parameters (the aperture weights, G or its
gate, the lifetime count, `incomplete`, the window's bounds), the method and
the response arrays the dialog resolved, and reads `irf_shift_fit` off the
stored step. `FirShiftFit` (`tools/fimas_viewer/src/fir_shift_fit.h`) is the
tick, the lock on the shift box and that call, cached on everything it depends
on; both dialogs hold one. RT's dialog had its own copy of the scan, which
read G off the *shown* region where the operation reads it off the whole
image, and under the AB-plot weighed another window than the operation's.

**RT_phasor 1.13.0** declares `irf_shift_auto` (the schema, the help: it was
forwarded to RT all along) and keeps the fitted shift on its result's step
(`irf_shift_ns`, `irf_shift_fit`) and in its note, as RT does. They stayed on
the intermediate RT result: a reopened RT_phasor result did not say which shift
had calibrated it.

**RT 3.32.0: the scan weighs the fit's window under the AB-plot too.** The
AB-plot asks for no live window (its solve sums the whole axis), so its shift
scan weighed every bin unless `incomplete` was on with a gated G (which asks
for the live window for the gate). That is the reading 3.23.0 took out of the
fit's path, and 154l's record said the box had to wait for it. Measured,
`cell1_-075um.sdt` appended along the channel, 8 × 8 binning, the dual foil
recording as the FIR, `incomplete`, medians over the map:

| the AB-plot, shift fitted | shift | bins weighed | τ ns | θ ns (pixels) | r₀ | r∞ |
|---|---|---|---|---|---|---|
| G by hand 0.8809 — **3.31.x** | −0.464 ns (−9.51 bins) | 0–255 | 6.247 | 0.157 (3 712) | 0.268 | 0.041 |
| G by hand 0.8809 — **3.32.0** | −0.005 ns (−0.11 bins) | 14–216 | 3.326 | 0.160 (3 722) | 0.297 | 0.034 |
| G from the gate — either | −0.005 ns (−0.11 bins) | 14–216 | 3.326 | 0.160 (3 722) | 0.297 | 0.034 |
| no shift fitted (0) — either | 0 | | 3.306 | 0.160 (3 722) | 0.297 | 0.034 |

and on a twin with known truth (τ 3.30, θ 0.600, r₀ 0.35, r∞ 0.03; a 170 ps
Gaussian response, periodic, bins 0–8 and 248–255 blank, 4 × 10⁴ counts a
pixel; its own response handed over two bins late):

| the AB-plot, `incomplete` | shift, bins | bins weighed | τ ns | θ ns | r₀ | r∞ |
|---|---|---|---|---|---|---|
| the true shift by hand (−2) | −2.00 | | 3.532 | 0.600 | 0.327 | 0.034 |
| shift fitted — **3.31.x** | −3.26 | 0–255 | 3.801 | 0.593 | 0.325 | 0.038 |
| shift fitted — **3.32.0** | −1.50 | 11–245 | 3.433 | 0.603 | 0.328 | 0.032 |
| the fit, shift fitted (either) | −1.50 | 11–245 | 3.299 | 0.599 | 0.333 | 0.030 |

(The scan reads −1.5 for −2: the model samples a decay at the start of a bin
where a recording counts over it — the note of 2026-11-16 on the
bin-integrating model. The AB-plot's τ over an axis the recording does not
cover is off with the true shift too: 155d.)

**What moves.** An RT step with `method: abplot` and `irf_shift_auto`, a
measured response, on a recording whose window has blank ends — unless
`incomplete` was on with a gated G, which already weighed the fit's window. A
window with nothing to cut is scanned as before. The Known Issues row is
"before 0.9.93".

⚠ **With `incomplete` off on a decay that is incomplete** the scan is wrong by
either rule, and by the new one in the way the fit's has been since 3.23.0:
on the same file −23.41 bins (τ 137 ns, θ on 3 pixels) where the whole-axis
scan happened to stay at +0.07 bins; on the twin −30.3 bins against −31.5,
no map either way. The scan is a fit of the lifetime model; the note's
incomplete-decay warning and the usage text above say it.

Tests: `test_rt` `RT155f.TheShiftPreviewIsTheOperationsShift` (the preview is
the step's `irf_shift_fit` to the scan's own resolution — its golden section
stops at a bracket of 0.02 bin, so two runs of it on the same numbers agree to
0.01 bin (0.0005 ns here) on any compiler; MSVC found 0.008 bin where g++ had
agreed to 10⁻⁶ ns — the fit, the AB-plot and RT_phasor,
one response and two, five steps; RT_phasor's record is RT's own; the cases
with nothing to fit are said), `RT155f.TheAbPlotsScanWeighsTheFitsWindow`.
The dialog cell is the increment's record.

*(v3.32.0, RT_phasor 1.13.0, 0.9.93 (increment 155f, 2026-11-16): `rt_fir_shift_preview`; the two dialogs' box is the operation's value; RT_phasor declares `irf_shift_auto` and keeps `irf_shift_fit`; the AB-plot's shift scan weighs the fit's window.)*

### FIR, the one word (v3.31.2, RT_phasor 1.12.2, 0.9.91, increment 155d5)

Kai, 2026-11-16: *"use FIR as finite instrument response throughout"*. The two
dialogs said IRF in some rows and FIR in others. Every word a user reads —
labels, tooltips, status lines, the readout, schema descriptions, the help
page, notes, messages and this manual — says **FIR**. The parameter names keep
`irf` (`irf`, `irf_par`, `irf_model`, `irf_source`, `irf_shift_ns`…), so steps,
recipes and macros run as before; a result made before keeps the words of its
note. The step's one-line summary reads `+FIR(reconv)`, `+2FIR(ΔL)`,
`+FIR(source)`, `fir=gaussian`. The sections below were written with the older
word and now read FIR; where one quotes what a label *used to say*, the old
word stands. No number moves.

### What a step says of itself, and small repairs to the two dialogs (v3.31.1, RT_phasor 1.12.1, 0.9.90, increment 155d4)

From the viewer cell on Kai's 0.9.89 build (2026-11-15) and the review of
155d3. **No number moves**: the changes are the one-line summary a step gives
of itself, and what the two dialogs draw and say.

**The summary beside a batch step** (`describe_params`). It says which
response the step asks for, under either method:

| the step | RT says | RT_phasor says |
|---|---|---|
| holds `irf_par` + `irf_perp` | `+2FIR(ΔL)` | `+2FIR` |
| holds `irf` | `+FIR(reconv)` | `+FIR` |
| names `irf_source` (other than `none`) | `+FIR(source)` | `+FIR(source)` |
| names `irf_par_source` + `irf_perp_source` | `+FIR(source)` | `+2FIR(source)` |
| none of these | `fir=gaussian`, `fir=assumed`, `fir=assumed(250ps)`, `fir=none` (`irf=…` in 3.31.1) — its `irf_model`, the fitted Gaussian when it names none | the same |

(RT under `method: abplot` uses RT_phasor's words: it is the same closed
form.) Until 3.31.0 RT said nothing of a bare step's Gaussian, `r(t)-ratio` for a
step that asks for one, `irf=none` for `irf_source: none` — which only turns
the item's kept response away, the Gaussian still runs — and nothing at all
under `method: abplot`. The estimator (`r(t)-ratio`, `joint2ch`) is now named
only where it runs, with `irf_model: none`; `inc` is said wherever
`incomplete` is set (it places a fitted Gaussian and moves an automatic gate,
not only a held response); `assoc` and `shift=` are said for a named source
as for a held array. ⚠ A step cannot know what its item keeps: a step that
says `fir=gaussian` runs on the item's kept response where there is one, and
the result's note then says so.

**The dialogs.**

- *RT_phasor*, **With no FIR: None** — the dashed sampled locus of the last
  solve stayed on the intensity plane (RT cleared its own). It goes with the
  markers.
- **The dashed sampled locus** (the Phasor, RT and RT_phasor plots) was drawn
  in even steps of r = e^(−dt/τ). At 256 bins every lifetime above 0.5 ns has
  r > 0.9, so the long-lifetime side was a few straight chords, the last from
  4.7 ns to the origin. Measured on a grab of the plot: the dashes lay up to
  0.043 of the diameter inside the semicircle, where the curve itself is never
  more than 0.006 inside — seven times the gap they exist to show. It is drawn
  in even steps along the arc (0.0066 on the same grab; at 64 bins 0.0245 for
  a curve 0.0240 inside). The landmarks (`tau_world`) were always placed by
  the exact formula and have not moved.
- *RT*, the readout — with no closed form (no response, or no solve on the
  region) the **phasor column stays**, as dashes, with the reason in the note
  under the table; the seed and the fit moved one column to the left when it
  left.
- *RT*, the status line with no response says "no FIR is given" (it said "no
  IRF loaded", in a group whose rows say FIR).
- The response row's tooltip, when the decay looks incomplete, says "the run
  itself still uses the Incomplete setting as set" — it spoke of "the
  per-pixel fits" in RT_phasor, which has none.
- **A stored step whose `irf_model` is no model** (a hand-written step) came
  back in the row as *Fitted Gaussian*. It comes back as itself — an entry
  `"<name>" — not a model` — and the row's caption carries the operation's
  refusal; the entry goes when another step is restored.

Tests: `test_rt` 104 (`RT155d4.DescribeParamsNamesTheResponseAStepAsksFor`,
which fails on 3.31.0); the dialog cell `d155d4` (offscreen, the dual-detector
file) holds the dialogs' side.

### With no response given, the fitted width is the default again (v3.31.0, RT_phasor 1.12.0, 0.9.89, increment 155d3)

Kai, 2026-11-15, on the question 155d2 put to him with its measurements (the
170 ps default against the fitted width): "have the fitted width of fir as
default please."

**The rule.** A step with no response and no `irf_model` runs `gaussian` —
centre and width fitted — as it did from 3.12.0 to 3.29.0. `assumed` (a
Gaussian of `irf_fwhm_ps`, its centre fitted) is the named choice. The default
is written once (`fimas::fit::kNoFirModelDefault`, `math/fit/irf_model.h`): the
operation, RT_phasor's description and the dialogs' row read it there.
`irf_fwhm_ps` is the assumed model's alone: given (other than 170) with the
fitted Gaussian it is not used, and the result's note says so — a width given
is not dropped without a word. (A rule "a width given alone asks for
`assumed`" was built first and dropped at the review: the Batch form writes
every schema default into a step, so `{"irf_fwhm_ps":250}` would have meant
one thing from the command line and another once its row had been selected in
the Batch window.) A width of zero or less is refused under every model. A
refused fitted Gaussian is said in the result's note, as the assumed one's
refusal was. RT's dialog sends `incomplete` with `method: abplot` too (only
when ticked): the box was shown there and the step never carried it.

**Measured before the default moved** (`h/c155d3`; the twin of the section
below — τ 3.3 ns, r₀ 0.35, r∞ 0.03, one period of 256 bins, `incomplete` on; θ
in ns for a 0.144 ns and a 1.5 ns rotor, then τ):

| true response | `gaussian` (the default) | `assumed`, 170 ps | the true response, shift fitted |
|---|---|---|---|
| Gaussian, 100 ps | 0.140 · 1.496 · τ 3.299 | 0.122 · 1.424 · τ 3.279 | |
| Gaussian, 170 ps | 0.143 · 1.505 · τ 3.301 | 0.141 · 1.499 · τ 3.300 | |
| Gaussian, 250 ps | 0.142 · 1.502 · τ 3.300 | 0.189 · 1.665 · τ 3.343 | 0.139 · 1.493 · τ 3.298 |
| Gaussian, 300 ps | 0.144 · 1.510 · τ 3.302 | 0.230 · 1.795 · τ 3.376 | |
| 170 ps + 15 % of its counts in a 0.5 ns tail | 0.121 · 1.733 · τ 3.380 | 0.131 · 1.776 · τ 3.391 | 0.138 · 1.490 · τ 3.298 |
| 260 ps + 15 % tail | 0.120 · 1.695 · τ 3.373 | 0.191 · 1.962 · τ 3.440 | 0.139 · 1.493 · τ 3.298 |
| 170 ps + 30 % tail | 0.094 · 1.981 · τ 3.451 | 0.119 · 2.115 · τ 3.482 | 0.138 · 1.491 · τ 3.298 |
| 260 ps + 30 % tail | 0.090 · 1.865 · τ 3.430 | 0.187 · 2.286 · τ 3.530 | 0.139 · 1.493 · τ 3.298 |

With Poisson noise (2 × 10⁵ counts a pixel in the parallel channel, 256
pixels) the medians are within 1 % of these. The closed form's θ
(`phasor_theta_ns`, RT_phasor) is 0.141–0.142 and 1.40–1.51 under either
Gaussian in every row: it leans on the response's shape far less than the fit
does; its lifetime follows the fit's column (3.30 with the fitted width at a
true 250 ps, 3.38 with 170).

Read: on a Gaussian response the fitted width reads the truth at every width,
170 ps only at 170. **On a response with a tail neither does**: the fitted
width is the closer on the lifetime and on a slow rotor, and reads a fast
rotor short in every case (−16 to −17 % with 15 % of the counts in the tail,
−35 to −38 % with 30 %), where a set 170 ps errs either way with the Gaussian part's width
(−17 % to +33 %). A measured response is what reads such an instrument.

**The dual-detector file** (`20251215\cell1_-075um.sdt`, the blocks appended,
binned 8 × 8; medians; "a pixel" is the median of each pixel's |change|):

| step | response | τ ns | θ ns | r₀ | `phasor_theta_ns` |
|---|---|---|---|---|---|
| RT, bare `{}` | 170 ps (0.9.88) | 4.417 | 0.755 | 0.0147 | 0.425 |
| | fitted width (0.9.89) | 4.274 | 0.661 | 0.0145 | 0.416 |
| | a pixel | 3.2 % | 8.5 % | 6.6 % | 2.8 % |
| RT, `incomplete`, `g_mode: gate`, `theta_min_ns` 0.05 | 170 ps (0.9.88) | 4.603 | 14.69 | 0.0654 | 0.424 |
| | fitted width (0.9.89) | 4.498 | 13.80 | 0.0678 | 0.405 |
| | a pixel | 2.3 % | 2.6 % | 0.4 % | 2.8 % |
| | the two measured responses, shift fitted | 3.317 | 0.1445 | 0.353 | 0.156 |
| RT_phasor, bare `{}` | 170 ps (0.9.88) | 5.017 | 0.425 | 0.0207 | |
| | fitted width (0.9.89) | 4.851 | 0.416 | 0.0211 | |
| | a pixel | 3.3 % | 2.8 % | 2.1 % | |
| | the two measured responses (`incomplete`, gate) | 3.326 | 0.160 | 0.297 | |

RT's bare step reads what it read until 0.9.87. RT_phasor's does not go back
to its 0.9.87 numbers: its Gaussian was then fitted to the window's blank ends
(1.78 ns wide here), which 155d2 mended. Neither Gaussian reads this file —
its responses are 263 and 223 ps wide with tails and differ between the
detectors.

**The dialogs** (found by the viewer cell on Kai's 0.9.88 build, 2026-11-15):
the row lists *Fitted Gaussian* first and comes up on it; RT's response row
follows *Incomplete decay* at the tick (the box had no connection: the row
kept "Tick Incomplete decay" until something else recomputed); with *None*
RT's phasor plot keeps no θ marker of the state before, and RT_phasor's line
under the readout no longer says the last state's response. A result of
0.9.88 made at the then default comes back as *Auto FIR* (its `irf_synth`
says `assumed`) and re-runs as itself; replayed as a macro it re-runs as
itself too, since a result's stored step holds the response that ran (`irf`).
What moves is a step that holds no response: a bare step, a recipe, a
hand-written macro.

Tests: `test_rt` `RT155d3.*` (the bare step is the step that names the fitted
Gaussian, value for value, RT and RT_phasor, at a true 170 and 250 ps; the
schema's default is the operation's; a form's untouched pair is the bare step
and says nothing, a width given with the fitted Gaussian is said to be unused;
the refusal's note); the three `RT155d2` cases that leaned on the default ask
for `assumed` by name.

### With no response given: a Gaussian of a set width, the dialogs' response live, the closed form's axis (v3.30.0, RT_phasor 1.11.0, 0.9.88, increment 155d2)

Kai, 2026-11-14, on the audit of the two dialogs' phasor against rule B (a
phasor that is a subtool of an analyser uses the FIR the fit has): "when no fir
provided, use the simulated 170ps gaussian with adjustable width, but set 170ps
as default"; "fitted width of the fir from the rising phase is a good option".

**The parameters.** `irf_model`: `assumed` (the default in 3.30.0 alone — see the section above) — a Gaussian of
`irf_fwhm_ps` (170), its centre fitted to the whole image's magic-angle decay
with the width held; `gaussian` — centre and width fitted, the rule from 3.12.0
to 3.29.0; `none`. One function makes either (`math/fit/irf_model.h`,
`no_fir_response`): within the fit window, used only when it beats no response
by 2 % on reduced χ², and — with `incomplete` off — taken from the periodic fit
when that is decisively better (the wrap-around trap of 3.12.0: a width held at
170 ps is centred three bins early by a linear fit of an incomplete decay, χ²
10¹² on the dual-detector file). The response is used for the fit and the
closed form alike (rule B). **A default moved**: a step with no response and no
`irf_model` reads differently from 0.9.88; a stored result holds the trace that
ran (`irf`) and does not move; `irf_model: "gaussian"` asks for the old rule.

**Why the centre is fitted.** The first design centred the Gaussian where the
decay is half way up its rise, as Exp Fit and the Phasor place theirs. For a
reconvolution that is half a bin early: the model samples its exponential at
the bins' lower edges, the counts of a bin lie half a bin later. Measured on a
noise-free twin (τ 3.3 ns, r₀ 0.35, r∞ 0.03, 256 bins of 48.8 ps, one period,
the true response a Gaussian of 170 ps at 2.15 ns): the half-way point is bin
43.42, the best centre 44.00 — and at the half-way point a 0.144 ns rotor reads
0.210 (+46 %), a 1.5 ns one 1.731 (+15 %), τ 3.331; with the centre fitted
0.141, 1.499, 3.300. (Exp Fit fits its shift after placing; the Phasor's sums
are in the bins' own frame and need none.) On the dual-detector file the fitted
centre is bin 44.04 where the half-way point is 43.46 — the same half bin.

**What the width costs** (the same twin, the centre fitted; θ in ns for a
0.144 ns and a 1.5 ns rotor, τ in ns):

| true response | `assumed`, 170 ps | `gaussian` (width fitted) |
|---|---|---|
| 100 ps | 0.122 · 1.424 · τ 3.279 | 0.140 · 1.496 · τ 3.299 |
| 170 ps | 0.141 · 1.499 · τ 3.300 | 0.143 · 1.505 · τ 3.301 |
| 250 ps | 0.189 · 1.665 · τ 3.343 | 0.142 · 1.502 · τ 3.300 |
| 300 ps | 0.230 · 1.795 · τ 3.376 | 0.144 · 1.510 · τ 3.302 |

A set width is right when it is the instrument's; the fitted width finds it on
a Gaussian response. Neither reads a response that is not a Gaussian.

**What moved on the dual-detector file** (`20251215\cell1_-075um.sdt`, the two
blocks appended, binned 8 × 8 — 64 × 64 pixels; medians, and the median of each
pixel's change):

| step | | τ ns | θ ns | r₀ | `phasor_theta_ns` |
|---|---|---|---|---|---|
| `incomplete`, G from the gate, θ floor 0.05 | fitted width (0.290 ns at 2.174 ns) | 4.498 | 13.80 | 0.0678 | 0.404 |
| | 170 ps (centre fitted: 2.151 ns) | 4.603 | 14.69 | 0.0654 | 0.424 |
| | each pixel's change | +2.3 % | 2.6 % | 0.4 % | 2.7 % |
| | 250 ps / 290 ps | 4.527 / 4.495 | 14.06 / 13.77 | 0.0670 / 0.0679 | |
| | **the two measured responses** (790 nm foil) | **3.317** | **0.1445** | **0.353** | **0.156** |
| the bare step `{}` | fitted width | 4.274 | 0.661 | 0.0145 | 0.416 |
| | 170 ps | 4.417 | 0.755 | 0.0147 | 0.425 |
| | each pixel's change | +3.4 % | 8.7 % | 6.5 % | 2.7 % |

The default moved these maps by a few per cent; neither Gaussian is near what
the measured responses read. The file's two responses are 263 and 223 ps wide
on the data's grid, with tails (30 % of the parallel one's counts lie more than
0.5 ns after its peak), and they differ — which is what a rotor of 0.144 ns
looks like to a fit that has one Gaussian for both channels.

**The dialogs (the audit's gap 1).** With no response in the rows both dialogs
adopted the fitted Gaussian from the result after Calculate: nothing to draw
before it, and the last run's response after NA, G, the gate, the lifetime
count, *Incomplete decay* or the window had moved. Now `NoFirRow::preview`
calls `fimas::ops::rt_no_fir_preview` (`ops/rt_no_fir.h`), which **runs RT on a
one-pixel item holding the whole image's two decays** with the dialog's step
(the parameters that reach the response) and reads the response off the stored
step — the operation's own rule, not a second copy of it. Cached on the step
and the decays. Checked against the operation on the dual-detector file, RT and
RT_phasor, 18 steps: the same trace to the last digit.

**The AB-plot's response window (found by that check).** The AB-plot asks for
no live window, and its Gaussian was fitted to the whole axis, the window's
blank ends included — the trap 3.24.0 closed for the fit. On the dual-detector
file RT_phasor's bare step had a fitted Gaussian **1.78 ns wide** (0.29 on RT's
fit path). The response is fitted within the live window on both paths now, for
both models: an RT_phasor step with no response on a window with blank ends
moves for that reason too.

**The closed form's axis (gap 3).** The fit leaves a window's blank or rolled-off
ends out; a phasor is a sum over the period and cannot. Where the live window
cut something the note says so — "the closed form (the AB-plot) is a sum over
the whole decay axis - the recording does not cover the decay axis (bins 0-13
and 217-255 are not a decay): a sum over the whole axis then misreads the
lifetime - long with the pulse early on the axis, short with it late - and the
rotational time by a few per cent" — as do the RT dialog's phasor note and the
RT_phasor dialog's status line. Measured on twins of the dual-detector file's
window (bins 0–8 and 248–255 blank, the three bins inside each edge rolling
off; the true response handed over; no noise; against the whole axis):

| pulse at | τ (3.387 whole) | θ of a 0.144 ns rotor (0.1421) | θ of a 1.5 ns rotor (1.482) | its r∞ (0.0337) |
|---|---|---|---|---|
| 1.0 ns | 3.529 (+4.2 %) | 0.1549 (+9.0 %) | 1.458 (−1.6 %) | 0.0410 |
| 2.15 ns | 3.559 (+5.1 %) | 0.1409 (−0.8 %) | 1.434 (−3.3 %) | 0.0432 |
| 4.0 ns | 3.421 (+1.0 %) | 0.1484 (+4.4 %) | 1.428 (−3.6 %) | 0.0417 |
| 6.0 ns | 2.963 (−12.5 %) | 0.1310 (−7.8 %) | 1.421 (−4.1 %) | 0.0337 |
| 8.0 ns | 2.476 (−26.9 %) | 0.1266 (−10.9 %) | 1.684 (+13.7 %) | 0.0199 |

(With bins 0–12 and 244–255 blank and sharp, TTT01's window: τ 3.601 at
2.15 ns, 2.296 at 8.0 ns.) The rule is RT's own live window, the one that sets
the fit window — not the Phasor analyser's `phasor_recorded_stretch`, which
asks for a level cliff and says nothing on this file, whose window rolls off
over three bins (6 000, 60 000, 176 000 counts, then the plateau).

**Not done here.** RT_phasor's dialog has no *Fit the FIR shift* box (RT's
has): the operation's shift fit on the AB-plot's path would need the same
live-window treatment first (both done at 155f, 0.9.93). The closed form with a response shifted by the
reconvolution's half bin is evaluated half a bin late (ω·dt/2 of phase): not
measured.

*(v3.29.0, RT_phasor 1.10.0, 0.9.83 (increment 154l, 2026-11-13; Kai: "there are some times small time delay, there should be a parameter that can be fixed by user. but default it to zero if you can"): `irf_perp_delay_ns` — the perpendicular response's delay against the parallel one, two measured responses only, default 0. One number, `perp_delay_bins`, read once: added to the perpendicular reconvolver's spectral phase (`build_rec(key, scale, extra_bins)` → `Reconvolver::set_irf`), to the phase of the perpendicular response's transform in the closed form (`chan_phasor(y, w, more_ns)`), and to the responses' peak difference in the peak-order check; the response arrays, the θ floor, the harmonic count and `irf_shift_auto` (fitted on the parallel channel) do not see it. Zero adds 0.0 to each: absent and 0 give the same map plane for plane (the test, and the real file). RT_phasor declares and forwards it and carries RT's note. The dialogs: a *⊥ response delay* box in both (live with two responses; the phasor column, the overlay and RT phasor's readout apply it; sent only when not 0). From the independent review: an AB-plot step reopened in RT's dialog lost the delay — and the FIR shift, since before this increment — because both were restored for a fit only (restored for both now); the peak-order check read its null, which convolves the responses as recorded, at the delayed offset (a true pair with a delay could be told its channels "may be the other way round"); the help text said a χ² scan over the delay is monotone on a model twin, which is false (it has its minimum at the true delay — the text and this manual say what was measured); the box is to 0.1 ps and the note too; `describe_params` says the delay under the AB-plot and not with one response. Tests `RT154l.*` (5); the door on the real file: `rd.cpp`, `rd2.cpp`. v3.28.0, RT_phasor 1.9.0, 0.9.80 (increment 154i, 2026-11-12; Kai's rulings on the closed form after RT_phasor's first look on his dual-detector file): the closed form's automatic θ floor is the fit's, a quarter of the response's width (the full width before — above his rotor); `n_harmonics` defaults to automatic, and automatic is the run's count read off the response (it was 2, and −1 a per-pixel choice that selected on the noise); the result counts the pixels with no θ and says what closes the holes; `incomplete` is in RT_phasor's parameters and dialog; `phasor_theta_ns` beside a fit is the closed form's value, void on a band edge; the fit's seed is as it was, so no fit plane moves. A step that names the floor and a count gives the map it gave. v3.27.0, RT_phasor 1.8.0, 0.9.79 (increment 154h, 2026-11-12; Kai's rulings on 154f and the two asked before building): `tail_threshold` — the tail minimum as a parameter beside the photon threshold, a gate only when set (0, the default, moves no map); the readouts lead with the tail and their first binning line is the tail's; the dialog's automatic fit window, and the tail counted in it, are the operation's (the whole image's), not the shown region's own. v3.26.1, RT_phasor 1.7.1, 0.9.78 (increment 154g, 2026-11-12; Kai's ruling on 154f's first question and his viewer cell on 0.9.77): a response once set is the session's default — a dialog on an item that keeps none comes up with the last pick or the response the last Apply ran on, the rows go on to the next item whatever they hold (a kept response by its file again, else as its counts), an item's own wins, *none* clears it; with two sources a source of one decay gives that one whatever `irf_decay` says (the cell: a single-detector file picked over a kept pair read "not usable"); a kept pair's second row follows a new first pick unless it was picked by hand; a dialog the layout made larger is brought back onto the screen. 0.9.77 (increment 154f, 2026-11-12; the dialogs — RT stays 3.26.0, RT_phasor 1.7.0; Kai's rulings on 154e): Apply writes the rows' response on an item that keeps none; a foil file named para / perp is one detector's — nothing is paired within it; the readout's counts are per fitted curve (I∥, I⊥, I_tot) for one fitted pixel, with the word of Kai's tail rule, the Poisson limit of the lifetime and the binning it asks for — see "The counts per fitted curve, the Poisson line and the binning it asks for". 0.9.76 (increment 154e, 2026-11-11; the dialogs — RT stays 3.26.0, RT_phasor 1.7.0): the response picked by its source in two rows (a decay item of the tree, a file, a text column), paired by block order, written on the data item at the pick, the two rows going with their channels when the channel boxes are exchanged; the gate boxes follow the automatic window; the readout gives the counts in the fit window and its last tenth, the operation's notes on the theta bound and the channel order, and the phasor column on the closed form's own band — see "The dialogs' response rows". 3.26.0, RT_phasor 1.7.0 (increment 154d, 2026-11-11, Kai's rulings on the response): `irf_source` / `irf_par_source` / `irf_perp_source` — the response by its source (an item of the tree by uuid or name, or a file), resampled onto the data's time axis with the counts kept; `irf_pair`, `irf_decay`; `irf_dt_ns`; the response kept with the data item, used when a step names none; the stored step holds the arrays that ran; 3.25.0 (increment 154c, 2026-11-11, Kai's second rulings): the automatic θ floor is a quarter of the response's width; a note when the channel given as parallel reaches its peak after the other; a note when a quarter or more of the fitted pixels came back on a θ bound; `durbin_watson` on the two-response fit — see "Kai's second rulings of 2026-11-11". 3.24.0 (increment 154b, 2026-11-11, Kai's rulings): the automatic θ floor is half the response's width; a periodic window's automatic gate is the baseline before the rise; the two responses of a two-detector fit are scaled to one area (their counts acted as a G); the note says the G a gate gave and when the anisotropy is negative on the whole image's decay. 3.23.0 (increment 154, 2026-11-11, on Kai's dual-detector files of 2025-12-15): the live window — a TAC window's blank or rolled-off ends and a rise at its end are left out of every fit; `fit_t0_ns` honoured with a FIR and `fit_t1_ns` in the one-FIR lifetime fit; `irf_shift_auto` within the window, started from the centre's lifetimes too, zero kept unless the fit gains; the two-detector χ² over the bins that weighed; the window, the fitted shift, a fitted Gaussian response and the incomplete-decay warning in the note. Earlier: v2 backend build 2026-06-09; FIR shift/peak-align v2.3.0; μ/ν cross-talk + analysis GUI v2.4.x; parameter SEs v2.5.0; order selection + fitted bg/scatter v2.6.0 2026-08-23; TR_FAIM parity — data-derived G, bin radius, per-component outputs, global-θ seed v2.7.0 2026-08-24; **fit_rinf (r∞ ≡ 0 option) + G_used output + derived-G readout v2.7.1 2026-08-24**; **global lifetime stage, run-level fit window, measured weighting + a re-weighted residual refinement — MAJOR, the numbers move; plus a physical band for the rotational time, multi-start seeding, an honest NaN when a fit lands on a bound, and a no-FIR warning: v3.0.0 2026-08-31; **closed-form FIR-calibrated phasor anisotropy in the AB-plot path, phasor seeding for the fit: v3.1.0 2026-09-01**; **harmonic weighting in the closed form + an automatic harmonic count, and the dialog adopting the shared analyser frame with controls for every parameter: v3.2.0 2026-09-01**; **measured against the Cramer-Rao bound: the estimators are at the floor on one rotational component, and global_theta=fix is worth 6-10x on two; plus a three-column dialog that fits a screen, pick-off-the-plot time windows, a reconvolved model overlay with fitted I∥/I⊥, and ROI tools beside their own canvas — v3.3.0 2026-09-01**; **the automatic G gate moved off the end of the window — THE NUMBERS MOVE on every gate/gate_map run that did not set an explicit window (measured +17.7% on the plain template, +72% worst case, and r0 tracks G almost 1:1); plus a warning when a gate is combined with a free r∞, a model/algorithm/parameter reference panel in the dialog, a gate manager for the correlation cloud linked to the preview image, and controls for the parameter histogram: v3.4.0 2026-09-02**; **the single-detector path's anisotropy amplitudes were on the wrong intensity scale — THE NUMBERS MOVE on every one-shared-FIR run (r0 measured +13.6 % at NA 1.2, +1010 % at NA 0.3); plus residual strips on both plots, and a parameter form that can no longer abort the application: v3.5.0 2026-09-02**; **a fit END (fit_t1_ns) to exclude a contaminated tail, residual strips moved under their own plots on a shared time axis, press-drag-release for both time windows, and automatic controls that display the value they resolved to: v3.6.0 2026-09-02**; v3.22.3 / RT_phasor 1.6.3 (149b2): the aggregates, bin_r's pool, the gate map and abplot's background leave a missing sample out)*

**Many threads (0.9.6, increment 107b).** A pixel asked the program's memory
manager for working space about 8 700 times — the fits' work, the model's
columns at every evaluation, the phasor solve's 250 trial curves and the Fisher
bars' per-row matrices. It now keeps that work per thread from one pixel to the
next: about 210 requests a pixel remain (the per-pixel setup), the values the
same to the last digit. Sandbox, two threads sharing one heap (as on Windows):
4.86 → 2.26 s for a 32 × 32 two-channel image; one thread 1.15 times faster.

Full technical spec: `docs/FIMAS_RT_Anisotropy_Design.md`. This is the as-built
summary.

**Purpose.** Rotational anisotropy from parallel/perpendicular polarised TCSPC:
the rotational correlation time(s) `θ`, initial/residual anisotropy `r0, r∞`, the
fluorescence lifetime `τ`, on any objective (NA-parameterised).

**Inputs / outputs.** Input: TCSPC with parallel/perpendicular in two channels
(or frames), `n_t > 4`. Output (CHANNEL, TEMPORAL and TCSPC dropped; with the
polarisations on channels an image item's frame 0 is fitted and its other frames
are not read, while photon data pools every frame and every Z plane into one X–Y map):
- `method=fit` (20): `{r0, theta_ns, tau_ns, rinf, chi2, durbin_watson, theta2_ns,
  I_total_peak, theta_ns_se, tau_ns_se, gamma1, theta1_ns, gamma2, G_used,
  phasor_theta_ns, phasor_theta_se, tau1_ns, alpha1, tau2_ns, alpha2}` — the
  per-component triple (v2.7.0) is the TR_FAIM `r01/θ1/r02` parity: component 1
  = the SLOWER θ, component 2 the faster (its θ is `theta2_ns`); `G_used`
  (v2.7.1) is the G actually applied per pixel (manual / gate / map).
  `theta_ns_se` and `tau_ns_se` are **marginal** bars since v3.14.0 — the Fisher
  information of the whole two-channel model at the fitted values, inverted
  once per pixel. Before that `theta_ns_se` was conditional on τ and the amplitudes
  and read 0.6–0.8× the true spread on long rotations with r∞ free, and the
  two-detector path had no τ bar. Under *global fix* τ is shared, so
  `tau_ns_se` is the aggregate's bar on every pixel and `theta_ns_se` is rightly
  conditional on it. It is the Cramér–Rao floor for a correct model; a wrong
  model's error is not in it. ⚠ **A bar you cannot use is now NaN (v3.21.0).**
  A nearly singular Fisher matrix — two lifetimes collapsing onto each other,
  which is what a wrong reconvolution model does — used to come back as a huge
  *finite* number: on M3 fitted linearly, 396 of 1024 pixels reported
  `tau_ns_se > 10⁶` with a maximum of 1.6 × 10³⁷, and because it is a number
  every display inherited it (the map's auto-range ran to 1.76 × 10³⁷, so the
  image was white noise and any histogram or correlation axis it landed on was
  destroyed). The matrix's conditioning is now tested, and a bar wider than the
  measurement window `nt·dt` — which is not a measurement of a time that has to
  live inside that window — is reported as NaN. Same run after: maximum 3.3,
  no pixel above 10⁶, 394 NaN. **No bar that was usable has moved**: the
  regression dump reproduces every one to 9 significant figures.
  ⚠ **Renamed in v3.20.0**: `theta_ns` and
  `theta_ns_se` were `phi` and `phi_se` — the one output whose name did not
  say what it was, beside `theta1_ns`, `theta2_ns` and `phasor_theta_ns` that
  do. The positions are unchanged (1 and 8), so a result saved by an earlier
  version reads by position exactly as before; when its session (or subtree)
  is opened the old names are replaced by the new ones on the result itself,
  so every dropdown, readout and export says `theta_ns` whichever version
  computed it (a line in the log says so per item) — a session already open
  in the viewer keeps the old names until it is reopened or the result is
  recalculated. Only a script that looks the plane up by the old name in an
  unopened file needs the new one.
  ⚠ **`tau_ns` IS THE AMPLITUDE-WEIGHTED MEAN**, Σαᵢτᵢ/Σαᵢ — not either fitted
  lifetime when you fit two. On the sample data's M3 (τ 1.50 / 4.50) it reads
  about 2.5 ns, a number equal to neither. Since **v3.21.0** the components are
  reported beside it: `tau1_ns`/`alpha1` and `tau2_ns`/`alpha2` (planes 16–19),
  **longest first**, with the α as fractions of Σα so they sum to 1. A
  one-exponential fit puts τ in `tau1_ns` with `alpha1` = 1 and leaves the
  second pair NaN. They were **appended**, so planes 0–15 are exactly where
  every saved result left them. The readout shows them as a **τ₂** row and an
  **α₁ / α₂** row, mirroring θ₂ and γ₁/γ₂; both rows are absent on a
  one-lifetime fit.
- `method=abplot` (21): `{r0, theta_ns, tau_ns, rinf, rbar, dPhi, A_par, B_par,
  A_perp, B_perp, I_total_peak, tau_mod_ns, phasor_resid, phasor_g, phasor_s,
  phasor_theta_se, theta2_ns, gamma1, gamma2, aniso_g, aniso_s}` — the first
  eleven are the original set; everything after is appended, never reordered.
  `phasor_g/phasor_s` (v3.1.0) is the FIR-deconvolved, unmixed intensity phasor
  F_I; `aniso_g/aniso_s` (v3.15.0) is the **anisotropy phasor** Q(ω₁) = F_Ir/F_I,
  un-normalised, with `aniso_s = −Im Q` so a rotor draws above the axis — the
  coordinate the RT-phasor analyser's anisotropy plane is drawn from. NaN
  wherever `phasor_g` is (no response to deconvolve by).

**Algorithm (method=fit).**
1. **Aperture weights (§3.2).** `aperture_weights(NA,n)` → `a_p=a_s, b_p, b_s`
   (Axelrod 1979 high-aperture factors), replacing the old ad-hoc `(L1−L3)/L1`.
2. **Magic-angle lifetime.** `S(t)=I∥ + w·G·I⊥` (r-independent, `w=−b_p/b_s`) is
   the total decay; fit for `{α,τ}` with the `core/math/fit` exponential engine
   (`fit_exp`, `n_exp` 1–2). This is the ExpFit pre-stage.
3. **Rigorous r(t).** `r = a_p(I∥−I⊥)/(b_p·I⊥ − b_s·I∥)` (I⊥ G-corrected).
4. **Anisotropy fit.** `aniso_model=exp` (default): intensity-weighted VARPRO fit
   of `r(t)=r∞+Σⱼγⱼe^{−t/θⱼ}` (model A, non-associative + residual; reuses
   `ExpModel` with the offset = r∞), `n_theta` 1–2 → `r0=r∞+Σγ`, `theta_ns`=γ-weighted
   mean θ, `r∞`. `aniso_model=loglin` keeps the fast log-linear seed (r∞≡0).
   Steps 3–4 are the no-FIR ratio path; with a FIR (loaded, or the Gaussian fitted
   by default since v3.12.0) the channels are fitted by reconvolution instead.

**Algorithm (method=abplot).** Fit-free Clayton AB-plot + polar phasor (§8): the
time-domain phasor of I∥,I⊥ at the laser harmonic (via the shared event-native
phasor core, `fimas::math::PhasorAccumulator`) → `abplot_solve` (τ,φ,r0,r∞) and
`polar_observables` (steady-state `r̄`). Optional reference calibration
(`ref_g,ref_s,ref_tau_ns`). Without a FIR this is the single-hindered-rotator
seed; with one, since v3.1.0, it is the closed-form FIR-calibrated solve below.

**Parameters (the v2.7 set; all 53 now are in the *Parameter reference: RT* table above).** `NA, n_immersion, G_factor, g_mode(manual|gate|gate_map),
g_gate_lo_ns, g_gate_hi_ns, bin_radius, mu, nu, pol_source(channel|frame),
par_channel, perp_channel, n_exp, aniso_model(exp|loglin), n_theta,
order_select(none|aic|ftest), order_alpha, fit_bg, fit_scatter, fit_rinf,
model (nonassoc|assoc), global_theta(off|seed|fix — boolean back-compat true=fix),
irf, irf_par, irf_perp, incomplete, irf_shift_ns, method (fit|abplot),
harmonic, t_rep_ns, ref_g, ref_s, ref_tau_ns, bg_threshold, dt_ns`.
`dt` comes from the TCSPC calibration (`dt_ns` is the fallback) so `θ,τ,φ` are ns.

**Model-order selection + fitted bg/scatter (v2.6.0, chunk-10 close).**
`order_select` runs the 1- and 2-component fits of BOTH stages per pixel — the
magic-angle exponentials and (for `aniso_model=exp`) the rotational components
— and picks by **AICc** or a **nested F-test** at `order_alpha` (new shared
helpers in `core/math/fit/model_select.h`: regularised incomplete beta →
F-distribution p-value; AnisoFit carries RSS/n/k for the comparison). It
overrides the fixed `n_exp`/`n_theta`; `theta2_ns` is populated only where the
2-θ model wins, making it a per-pixel homo-FRET selection map. Under
`global_theta` the image-aggregate fit does the selecting and pixels inherit
its order. `fit_bg`/`fit_scatter` implement the §3.3 per-channel
`B_c = bg + scatter·L_c` pre-stage: each RAW channel is fitted with a small
VARPRO model (decay basis — reconvolved when that channel has a FIR, tail-only
bare exponentials otherwise — with one extra rate over `n_exp` so genuine decay
never dumps into bg, plus a constant and, with a FIR, the shifted-FIR scatter
column; amplitudes UNCONSTRAINED because the perpendicular channel is a
difference of exponentials, with only the physical bg/scatter clamped ≥ 0) and
the fitted `B_c(t)` is subtracted before the magic-angle sum and the r(t)/Ir
inversion. Two-detector channels use their own FIRs; `fit_scatter` without any
FIR is ignored.

**TR_FAIM parity (v2.7.0, 2026-08-24).** The four borrows from the 2010 MATLAB
TR_FAIM assessment (`docs/FIMAS_RT_TRFAIM_Assessment.md` §6), all ND + SPC:
- **Data-derived G** (`g_mode`): where r(t) ≈ 0 the measured I∥/I⊥ ratio IS G.
  *gate* = Σgate I∥/Σgate I⊥ on the image aggregate; *gate_map* = the same per
  pixel on the (binned) decays with the aggregate value as fallback. TR_FAIM's
  gate G + per-pixel G map, without its interactive gate picking. ⚠ The default
  window changed in v3.4.0 from the last 10 % of the TCSPC window to the
  flattest post-peak one, and the estimate from a median of per-bin ratios to a
  ratio of sums — the old rule was +3.8 % to +72 % wrong. See the G source entry
  above for why, and for the case (r∞ ≠ 0) where no gate works.
- **Neighbourhood binning** (`bin_radius`): the (2r+1)² neighbours' decays are
  pooled into each pixel before the fit (truncated at the image edge). The SPC
  path gathers the neighbours' CSR photon ranges event-native — no
  densification. Applies to fit and abplot; the gate map uses the binned decays.
- **Per-component outputs** (`gamma1, theta1_ns, gamma2`): each rotational
  component's VARPRO amplitude and time (exp path γⱼ = coeff; reconv/2-FIR
  γⱼ = Σᵢ A_ij/Σα; loglin γ1 = r0). Component 1 = the slower θ.
- **Global-θ seed** (`global_theta`, now `off|seed|fix`): *seed* fits the image
  aggregate once and passes its θ (and τ) to every pixel as INITIAL values only
  — the robustness role TR_FAIM's GA global search played, at none of the cost.
  Boolean values stay accepted (true = fix).

**r∞ constraint + G transparency (v2.7.1, 2026-08-24).** `fit_rinf=false`
drops the r∞ column from all three anisotropy models (exp path via ExpModel's
offset switch; one-detector and two-FIR reconvolution via a flag on the VARPRO
models) and reports r∞ = 0. Motivation, measured on the TR_FAIM template
(θ_slow = 15 ns on a 13.14 ns window, 5% noise, 100-seed Monte-Carlo): with r∞
free the slow θ is nearly degenerate with the offset — 25% of fits collapsed
and every rotational parameter suffered (θ_fast 0.453±0.112, γ_fast
0.380±0.073); with r∞ ≡ 0 the collapse rate is 0/100 and the scatters shrink
2–4× (θ_slow 15.26±2.79, θ_fast 0.491±0.039, γ_fast 0.403±0.017). τ is
unaffected. `G_used` is appended to the fit map (index 13) so the applied G —
manual, aggregate gate, or per-pixel map — is inspectable/histogrammable; the
dialog previews the region-derived gate G live in the readout (and uses it for
the r(t) preview) and gains the "Fit r∞" checkbox. G-determination doctrine
(Kai, 2026-08-24): manual from a free-medium image area or the two detectors'
FIRs, or automatic per pixel — until better alternatives are found; the gate
ratio is computed on RAW decays, so background biases it toward 1 (documented
caveat; an aggregate-bg-corrected gate is a possible future refinement).

**Edge cases.** Sub-threshold pixels (magic-angle peak < `bg_threshold`) → NaN.
Degenerate NA → paraxial fallback. abplot: ill-conditioned phasor → NaN.
Empty per-pixel gate (gate_map) → aggregate G; empty aggregate gate → manual G.

**Remaining at v2.6 (since built).** The §7.1 two-FIR alternating refinement
(`fit_rt_two_irf`, `refine_passes`), the associative model B (`model=assoc`) and
spatially-global θ (§7.3, `global_theta`) are all in the operation now; homo-FRET
is read as a fast second θ (`n_theta=2`) under either model.

**Tests.** `tests/core/test_rt.cpp`: canApply; clean rotor recovery (r∞≈0);
hindered rotation `r∞=0.10` recovered (model-A fit); AB-plot recovery of
`r0,φ,τ,r̄`; sub-threshold → NaN. Backend math in `test_aniso`, `test_phasor_core`.
v2.6.0 adds: order selection keeps 1 θ on a single-rotator (AIC **and** F-test,
Poisson noise) and finds 2 θ on a two-rotator (theta2 ≈ the fast θ); unequal
per-channel backgrounds recovered by `fit_bg` (τ/r∞ beat the uncorrected run);
polarised FIR-shaped scatter + bg recovered by `fit_bg+fit_scatter` on the
one-detector reconvolution path.
v2.7.0 adds: **MATLAB template parity** — the exact `create_template.m` channels
(paraxial 2/3−1/3 model, G=1.2, τ=5/θ=0.5+15 ns, circular FFT convolution with
the embedded measured FIR `template/instr_res.asc`) are recovered EXACTLY
noiseless (`incomplete:true`, paraxial forced via NA>n) and robustly under the
template's 5% noise (the 15 ns slow θ on a 13.14 ns window is asserted
qualitatively — ill-conditioned under noise, the same reason TR_FAIM fixed the
second θ in its sweeps); gate-derived G corrects a wrong manual G (and beats
it); per-pixel gate map corrects two pixels with different true G; bin_radius
lifts a sub-threshold uniform image over the threshold and recovers the same
r0/φ (ND and SPC event-native); per-component γ/θ outputs on the two-rotator;
`global_theta` seed and string-"fix" recover the uniform rotor.
v2.7.1 adds: a collapsing template noise seed recovers the slow θ with
`fit_rinf:false` while the free-r∞ fit collapses (and r∞ reports exactly 0);
`G_used` = the manual G, the gate-derived G, and the per-pixel gate-map values
on the existing G tests (fit map size asserts 13 → 14).

**Scatter-path decision (2026-08-23).** RT stays ND parameter maps (per-pixel
reducing analyser). The AB-plot / polar phasor cloud is a natural future
ScatterTable producer (like Phasor's `output:"cloud"`), but it rides the
per-op scatter sweep, not this increment.


### The closed form's band and its harmonic count (v3.28.0, RT_phasor 1.9.0, 0.9.80, increment 154i)

**Kai's rulings** (2026-11-12, after RT_phasor's first look on his dual-detector file — `cell1_-075um.sdt`, the
two blocks appended along the channel, Bin 8 × 8, the 790 nm foil's two responses, 263 / 223 ps; the fit reads θ
0.146 ns, r₀ 0.352, r∞ 0.031, τ 3.317): on the automatic θ floor of the closed form, after asking why a quarter
should be better than a half — *"ok, quarter it is then"*; on the harmonic count — *"automatic is good"*; on
*Hold* — *"leave this as an option. for images to have too many holes is not good."*

**What the first look found.** As its dialog came up — the floor at the response's full width (0.293 ns: six
bins above half maximum), two harmonics — RT_phasor did not measure this file's rotor: θ NaN on the whole image, a value on 562 of 4 096 pixels
whose median, 0.389 ns, is the upper tail of a distribution that sits under the floor; and nothing in the result
said so (the note's *"median over 4096 pixel(s) with a value"* counted g).

**The floor.** `rt_theta_floor_ns` is one rule now: a quarter of the wider response's width, for the fit (since
3.25.0) and for the closed form — the AB-plot, RT_phasor, the `phasor_theta_ns` plane beside a fit.
Measured on the real item and on twins of it (τ 3.317, r₀ 0.352, r∞ 0.031, G 0.881, the foil's two responses,
53 792 counts a pixel and channel, 4 096 pixels) at six rotational times; each cell is *pixels with a θ · their
median θ (ns)*, 8 harmonics:

| true θ | floor: the full width, 0.289 | half, 0.145 | **a quarter, 0.072** |
| --- | --- | --- | --- |
| the real file (fit: 0.146) | 429 · 0.383 | 2 326 · 0.206 | **3 744 · 0.160** |
| 0.300 | 2 394 · 0.343 | 4 092 · 0.306 | 4 096 · 0.300 |
| 0.200 | 456 · 0.333 | 3 515 · 0.214 | 4 086 · 0.200 |
| 0.146 | 241 · 0.353 | 2 167 · 0.190 | 3 803 · 0.152 |
| 0.100 | 298 · 0.463 | 1 244 · 0.201 | 2 753 · 0.127 |
| 0.075 | 422 · 0.634 | 1 096 · 0.229 | 2 098 · 0.126 |

(the floors as the harness named them — the operation's own quarter on this file is 0.073 ns; the first two
columns with the count the operation chose then, the quarter's with the eight harmonics it uses now.) **A floor does not only blank pixels: it cuts the per-pixel distribution, and the median of what is left
reads high.** One pixel's θ scatters by ±0.04–0.05 ns at these counts, so a rotor reads true only when the floor
is about two of those spreads under it: half the width sits on this file's rotor (47 % of a twin's pixels blank,
the rest +30 %), a quarter keeps 93 % and reads +4 %. A quarter is not the method's resolution — under about
0.1 ns (0.35–0.4 of the response's width) every floor shows numbers that are not the rotor — which is why the
count of pixels on the edge is in the note.

**The harmonic count.** `n_harmonics` is −1, automatic, by default in RT and RT_phasor (it was 2), and
automatic is `phasor_auto_harmonics` (`math/fit/aniso_phasor.h`): of the eight harmonics on the shelf, every one
the response still passes with at least half its first harmonic's modulation, the weaker of two responses
deciding, at least two (three with two rotors). It is read once, off the response; the note says how many ran and
the result's step keeps it (`phasor_harmonics`). Three measurements decided it (`h/c154i/ha`, `hh`, `hi`; twins as
above; *pixels with a θ · median · spread (IQR / 1.349)*, the floor at a quarter):

*A sharp response (the foil's): more harmonics, a better θ, until the rotation is slow.*

| true θ | H = 2 | 4 | 8 |
| --- | --- | --- | --- |
| 0.146 | 2 636 · 0.227 · 0.142 | 3 195 · 0.174 · 0.082 | **3 803 · 0.152 · 0.050** |
| 0.30 | 4 003 · 0.303 · 0.123 | 4 096 · 0.302 · 0.078 | 4 096 · 0.300 · 0.056 |
| 0.50 | 4 096 · 0.501 · 0.108 | 0.501 · 0.081 | 0.503 · 0.068 |
| 1.0 | 0.999 · 0.136 | 1.002 · 0.123 | 1.004 · 0.119 |
| 3.0 | 3.001 · 0.470 | 3.003 · 0.499 | 3.012 · 0.537 |

*A broad response: the high harmonics are divided by a small number and outvote the rest* (the foil's responses
through a Gaussian; a true 1.0 ns):

| response's width | H = 2 | 4 | 8 | the rule takes |
| --- | --- | --- | --- | --- |
| 1.17 ns | 4 096 · 1.001 · 0.149 | 4 096 · 1.005 · 0.147 | 4 094 · 1.021 · 0.217 | 4 |
| 2.25 ns | 4 088 · 1.004 · 0.188 | 3 847 · 1.038 · 0.302 | 823 · 1.31 · 1.24 | 2 |

*A count chosen per pixel selects on the noise.* Until 3.28.0, −1 solved each pixel at two harmonics and
re-solved at H = T / (2πθ) of that pixel's own θ. At an eighth of the counts (6 724 a pixel and channel):

| true θ | that rule | the cap first, then down to the pixel's H | **one count for the run (8)** |
| --- | --- | --- | --- |
| 0.146 | 3 138 · 0.322 | 2 855 · 0.199 | 2 855 · 0.214 |
| 0.30 | 3 982 · 0.361 | 3 965 · 0.259 | 3 965 · 0.308 |
| 0.50 | 4 091 · 0.561 | 4 094 · 0.448 | 4 094 · 0.503 |
| 1.0 | 4 096 · 1.030 | 0.985 | 1.020 |
| 3.0 | 2.988 | 2.983 | 3.044 |

A pixel whose noise reads its rotor slow is given few harmonics and stays slow (+12 % at 0.5 ns, twice the time
at 0.146); choosing downward from the cap reads −10 % and −14 % instead. A count that no pixel chooses has
neither term — which is the rule RT's fit already keeps for its start bin (*never select from the data's own
noise*). What the response's count costs is 14 % of spread on a rotor of 3 ns (0.537 against 0.470 at two
harmonics), none in the median.

**RT's default follows, and no fit moves** — one default for the closed form's *values* wherever they are
written, so RT's AB-plot and RT_phasor are still the same map under the same step, and the `phasor_theta_ns`
plane beside a fit is RT_phasor's θ for that pixel (0.160 ns on 3 722 pixels of the real item, void on an edge; it
held the fit's seed, which read the band's edge — 0.289 ns on all 4 096). The fit's phasor **seed** is another
matter and keeps the band and the count it had (the response's full width and two harmonics unless they are
given): a seed buys no accuracy, and a different start moves a fit. The increment's first build let the seed
follow, and its independent review measured what that does — under 0.07 % in θ on the real item, but with the
Gaussian response RT fits when none is given 684 of 3 108 pixels by more than 10 %, and on twins at an eighth of
the counts pixels across NaN and a two-rotor median by 2–6 %. With the seed as it was, **every plane of every fit
is the base's to the bit** but `phasor_theta_ns` and `phasor_theta_se`.

**The holes are said, and *Hold* stays an option.** The AB-plot counts the pixels it solved and those whose θ
came back on an edge, and the note gives θ's own count, the edge, the two remedies — `global_theta: fix` (the
dialog's *Hold: the rotational time(s)*) and `bin_radius` — and, with a quarter or more on one edge, why.
RT_phasor carries that note, and the note of the count that ran, onto its own result as it carries the tail's.
`op_result_plane_medians` (the median line of RT, RT_phasor, ExpFit and Phasor) gives a plane's own count when it
holds a value on fewer pixels than the first plane, whose count heads the line — *"theta_ns 0.1601 (on 3722)"*,
and `<plane>_pixels` beside `<plane>_median` in the result's facts. (In practice RT_phasor's lines: its first
plane, g, is whole. RT's and ExpFit's lines are headed by a plane that has the holes, and read as they did.) On the real item, RT_phasor as its dialog now comes up with *G source: gate* and *Incomplete
decay*: **θ on 3 722 of 4 096 pixels, 0.160 ns** (the fit: 0.146), r₀ 0.297, r∞ 0.034, τ 3.306; held at the whole
image's, 4 096 and 0.151.

**`incomplete`** was read by RT on RT_phasor's behalf — it decides where an automatic gate reads G — and was
neither in RT_phasor's schema nor in its dialog. It is in both (and in the help, `### incomplete`).

**What moves, and what does not** (`h/c154i/door154i.cpp`: 16 steps on the real item with the base library and
the new, every plane dumped and compared cell by cell):

| step | |
| --- | --- |
| RT_phasor and RT's AB-plot that name `theta_min_ns` **and** a harmonic count (1–8) — seven steps, with a gate, a held θ, two rotors | **the same to the bit** |
| an RT fit: one that names both, the dialog's (neither named), one that names 8 harmonics, and the bare step `{}` (the Gaussian RT fits) | **every plane the same to the bit** but `phasor_theta_ns` / `phasor_theta_se` — the closed form's value now: 0.160 ns on 3 722 pixels where the dialog's step had the edge (0.289) on 4 096 |
| ExpFit | the same to the bit |
| RT_phasor / RT's AB-plot with the foil's responses and nothing else | θ on 3 670 of 4 096 (562), median 0.157 ns (0.389), r₀ 0.240 (0.149) |
| the same with `g_mode: gate`, `incomplete` | θ on 3 722 (582), 0.160 ns (0.390), r₀ 0.297 (0.208), r∞ 0.034 |
| a step that names `n_harmonics: -1` | the rule itself changed: 3 691 · 0.157 (3 706 · 0.163) |

So a stored RT_phasor or AB-plot step, an old macro or a bare batch step that names neither **moves** (Known
Issues, *Results made by earlier builds*: "before 0.9.80") — among them every result of 0.9.79's RT phasor dialog,
whose step holds `n_harmonics: 2` and no floor: run again (as it came up, G 1) it has a θ on 1 968 pixels of the real
item where it had 562, their median 0.21 ns where it was 0.39. `theta_min_ns` at the response's width as the time axis measures it (0.293 ns here: six bins above half
maximum) with `n_harmonics: 2` gives the old map back to six digits (the same 562 pixels); a result made by the old
rules reopens with the new ones in the boxes (*automatic*, *auto: ¼ FIR*).

**The dialogs.** RT phasor: *Solve harmonics* comes up at *automatic* (the line under the groups: "8 (automatic)
harmonics …"), the θ band's box reads *auto: ¼ FIR*, *Incomplete decay* is under the FIR shift, and the readout's
own closed form runs on the operation's band, count and gate rule (it had the full width: "θ on the band edge —
faster than the FIR, not measurable" for this rotor). RT: *Phasor harmonics* at *automatic*; its phasor column on
the same band and count.

**The review** (one independent pass: 62 named steps, 37 automatic and 21 bare ones of its own with the base
library and the new, twenty mutants of the plugin under the tests, both dialogs and the event dialog offscreen):
1 High, 5 Medium, 7 Low. The High was the seed (above: reverted to what it was). Acted on: a step's
`n_harmonics: 0` runs as one harmonic and the dialogs read it as *automatic* — they show 1 now; a fit said nothing
of the automatic count behind its `phasor_theta_ns` — the note and `phasor_harmonics` are there; "(on N)" marked
planes with *more* values than the first (RT's and ExpFit's lines) — fewer only; four mutants the tests let
through (two rotors' least count, the "quarter or more" sentence, the seed, a named floor under the quarter) —
four tests; `phasor_harmonics` drew a validation warning on every stored step — declared in the schemas;
Eventfinder2D's line of a row outlived Calculate's table; RT_phasor's one-line summary could not tell a named
count or floor from automatic. Not changed: an all-zero or flat response gives an empty map whose note says only
the count; the dialog of RT under a fit shows the two-rotor closed form where the operation seeds from one rotor.

**Not settled here.** On the real item the closed form's r₀ is 0.30 where the fit's is 0.352; a twin has it
within 2 %, so the difference is the file's (the dead ends of the TAC window in the phasor's sums, a prompt
component in the parallel channel, or the fit's r₀) — to be measured with a twin whose ends are dead as the
file's. And the dialog's phasor column under *G source: gate* gates the shown region's own decay, where the
operation gates the whole image's (as RT's dialog: 154h's "found, not changed").

**Tests** (`RT154i`, six): the floor (a twin of the file with Gaussian responses of its widths on a pedestal, a
generator of its own so the counts are the same on every platform — 0.146 ns: a θ on at least 80 % of the pixels
and a median within 0.125–0.180, the quarter named is the same map to the bit, the full width named leaves under
40 %; 0.30 ns whole and right; RT's AB-plot the same map), the count (`phasor_auto_harmonics` is 8 / 4 / 2 for the
three widths, the weaker response decides, automatic is the default of both operations and is the named count's
map to the bit, said in the note and kept in the step; two rotors never fewer than three), the fast rotor (automatic against two harmonics; at an
eighth of the counts the median stays under 0.215 ns, where the per-pixel rule read 0.248), the note (θ's count
is the harness's own, the edge, the remedies, `(on N)` in the median line; held: every pixel, no note; a bin
radius: fewer holes; a whole map says nothing; a rotor of 0.075 ns: the "quarter or more" sentence; a floor named
under the quarter is the band), `incomplete` (declared, in the help, reaches the gate, RT's AB-plot the same), and
the fit (`phasor_theta_ns` is RT_phasor's θ pixel for pixel with no cell on the edge; no other plane of a fit
differs between the automatic count and two harmonics named, at an eighth of the counts). `RT.PhasorClosedFormRecoversWithFIR`
asserted that 0.15 ns under a 0.36 ns response is refused; it is inside the band now and comes back, and 0.05 ns
is refused.

### The tail minimum (v3.27.0, RT_phasor 1.8.0, 0.9.79, increment 154h)

**Kai's rulings** (2026-11-12). On 154f's readouts: *"the main photon criterion is the tail end; the total isn't as
useful. The tail end should average a minimum of 2-5 photons per t-bin; make this a parameter alongside the
existing photon count criteria."* Asked before building: the parameter **gates the fit only when it is set** — a
step with no value is 0 = no gate, so stored steps, old macros and the bare batch step give the maps they gave —
and the readout's line is worked at **2 a bin** while it is not set.

**The parameter** — `tail_threshold` (number, default 0) in RT, RT_phasor and ExpFit. The tail is the last tenth of
the fit window's bins (`math/fit/poisson_limit.h`: `tail_bins`, `tail_mean_per_bin`, `tail_minimum_met`), read on
the pixel's decays **as they are fitted** (with `bin_radius`, the neighbourhood's sums) and **as they were
counted** (before `fit_bg` / `fit_scatter` take anything off). RT fits two curves it counts — I∥ and I⊥; I_tot is
their weighted sum — so the gate is on the **weaker** of the two. The window is the run's, one for every pixel: a
reconvolution's from its first fitted bin (`fit_t0_ns`, else where the window is live), a tail fit's from the run's
start (the whole image's peak), to `fit_t1_ns` or the live window's end. A pixel under the minimum returns as a
pixel under `bg_threshold` does — every plane NaN — and is counted; the note says how many, and over how many bins
the tail was read. The gate comes **after** the photon threshold, so the count is of pixels the threshold let
through; the whole image's own decay, which goes through the same fit for the global lifetime, is not a pixel — it
is fitted as it always was, never gated, never counted (the review: "8 pixels" of 7). ⚠ On the routes with **no
response** the lifetime's own tail fit runs from the start to the END OF THE AXIS whatever `fit_t1_ns` or the live
window say (the `ratio` and `combine` estimators; older than this increment, found by its review: a step added
after `fit_t1_ns` moved τ from 2.85 to 5.16 ns) — there the tail the gate reads ends before the fit does. With a
response, which is how Kai's files are fitted, the two are one window. For RT's row.

**The AB-plot and RT_phasor.** The closed form solves over the whole axis and asks for no fit window, but a tail
read over a TAC window's blank end is no tail (Kai's dual-detector files: the last tenth of the axis lies past the
detector window's end). With a tail minimum the AB-plot therefore reads it over the **live part** of the whole
image's decay (`decay_live_window`; from `fit_t0_ns` and to `fit_t1_ns` when they are given) — and nothing else of the AB-plot moves: the live
window is asked for the gate alone. RT_phasor forwards the parameter to RT and carries RT's note of the pixels
left out onto its own result, in its own name (the intermediate RT result is not kept).

**The readouts** (`fit_counts_readout.cpp`, one function for the RT and ExpFit dialogs). The block is headed by
the tail; each curve's line gives the tail's mean count per bin with the rule's word first, then the window's
counts and the Poisson limit. The first binning line is the tail's: the weaker **counted** curve's tail against
the minimum — the box's value when it is set, else 2 — by `binning_for_tail`, which is `binning_for` with **no
slack**: the lifetime's line forgives 2.5 % of a precision, a gate forgives nothing (1.96 a bin against 2 is under
it, and the line says so). The Poisson line is second, as it was.

**The window of the dialog's readout** (found in the viewer cell on 0.9.77, 154g's record). The automatic fit
window shown — and counted over — was `rt_fit_window` on the **shown region's** decay: for a cursor pixel, that
pixel's own live window (0.000–12.452 ns on a dim pixel of `cell1_-075um.sdt` against the operation's
0.684–10.547), so its tail was counted in bins the operation never fits. It is now the whole image's
(`RTDialog::whole_image_decays`, one whole-image sum kept per input, channel pair and frame), and the start of a
tail fit shown is the whole image's magic-angle peak. The start is the live window's wherever the operation's is:
a response in the rows, the Gaussian the operation will fit (the box checked), the AB-plot — the review found a
fresh dialog, no response loaded yet, counting 18 bins of tail from the peak where its own step read 20 from the
live start, and saying *met* where the map had NaN. The sums are read again when the dialog's target changes. The
live seed of the preview still starts at the region's own peak — a seed, not the fit.

**Measured** (`h/c154h/`, the sandbox, on `cell1_-075um.sdt` with the dual foil):

- *No map moves.* RT (the dialog's step: the two foil decays by their sources, periodic, the gate's G, the fitted
  shift), the bare RT step, RT_phasor and ExpFit (a tail fit and a reconvolution) at Bin 8 × 8 and Bin 4 × 4: the
  maps of 3.27.0 / 1.8.0 / 2.6.0 are those of 3.26.1 / 1.7.1 / 2.5.0 **byte for byte** (ten files compared), and
  `tail_threshold: 0` is the step without it to the bit. At Bin 8 × 8 θ reads 0.1456 ns on 3 982 of 4 096 pixels,
  as it has since 154c.
- *The gate is the harness's own count.* RT at Bin 4 × 4 with 19.45: 1 622 of 16 384 pixels NaN in every plane —
  the pixels whose weaker channel's tail over bins 14–216 is under it, counted from the item; the note "1622
  pixels not fitted: the tail of the weaker polarisation channel (the last tenth of the fit window, 20 bins)".
  RT_phasor at 17.75: 817 pixels, over the live part (bins 14–216), the note on its own result. ExpFit on one
  unbinned block (512 × 512) with 2: 155 770 pixels left out, 106 374 fitted (τ 3.041 ns at the median).
- *The dialogs* (offscreen on the real MainWindow, 50 checks, and the review's probes): the box comes up at off and sends nothing; a value
  is in the step and comes back when the result is reopened; a result made without it reopens at off; a dim
  pixel's boxes show the operation's window; the bin radius the tail's line asks for meets the minimum; ExpFit's
  preview of a pixel under the minimum says *tail under the minimum … not fitted*, as the map has it.

**Tests** — `test_poisson_limit` (three new: the tail's mean per bin against `window_counts`, the gate off at 0
and exact at the minimum, the tail's binning without slack); `RT154h.TheTailMinimumGatesOnTheWeakerChannelOnlyWhenSet`
(the fit and the AB-plot: no value and 0 give the bare map to the bit; with 2 the three pixels whose weaker tail is
under it — one of them with a bright parallel channel — are NaN, the rest untouched, the note; a bin radius pools
the tail); `RT154h.RTPhasorGatesTheSameAndCarriesTheNote`; `ExpFit154h` (below).

**The review** (one independent agent; no High, 5 Medium, 11 Low). Its base-against-new comparison of 41 steps
on synthetic data — every RT route, the AB-plot, RT_phasor, `pol_source: frame`, photon data, ExpFit's models —
gave 82 identical files; a `tail_threshold` that is a string, negative, null or 0 is the bare map. Acted on: the
dialog's window with no response loaded (M1), the whole image's decay counted as a pixel (M3), the minimum printed
to three figures in the notes and the readout — 19.45 read "19.4" (M4), a tail at 1.96 against 2 printed "2.0 a
bin … it needs 1 ×" (L1), a region whose mean pixel is exactly at the minimum reading "not fitted … Bin 1 × 1" (L2),
the whole-image sums kept across a change of the target (L6), RT_phasor's tooltip (L7), the AB-plot's `fit_t0_ns`
in the schema (L8), and two cases the tests lacked — a pixel under the photon threshold is not counted, a minimum
nothing reaches counts the pixels alone (L11). Stated, not changed: a **parameter set** saved before 0.9.79 holds
no `tail_threshold` and, like the bin radius, leaves the box as it stands (M2; a set's keys are laid over the
dialog's step); the no-response routes' lifetime fit past the window (M5, above); ExpFit's note counts a pixel
once per channel (L3) and advises `bin_radius` on photon data of several frames, where it is not used (L4); the
box holds two decimals up to 100 000 (L5).

**Not changed, found on the way.** The dialog's **G of a cursor pixel** with *G source: gate* is still the gate of
that pixel's own decay (the dim pixel above: gate 10.50–11.23 ns, G 0.40, against the whole image's 0.68–1.46 ns,
G 0.881, which is what the operation uses for every pixel) — the same kind of difference as the window was; it
decides the preview's r(t) and the worth of I_tot in the readout, not the map. For RT's row. `gate_map`, the
per-pixel G, is the mode in which a pixel's own gate is meant.

### A response once set is the default; a source of one decay; the dialog on the screen (v3.26.1, 0.9.78, increment 154g)

Kai's ruling on 154f's first question (2026-11-12): *"once the FIR file or dataitem has been
selected and set in the dialogue, assume it to be default and pass it onto subsequent analysis
unless the end user changes it"* — wider than the question (a kept file response shown as the
file again). Confirmed with him before building: an item that keeps its own response shows its
own; *none* clears the default.

**The session's default** is one string in the viewer, `IrfSourceRows::session_default()`: the
JSON an item keeps (`irf::Kept` — the decays on their own grids, each with its item's uuid, its
name, its file and which of the source's decays it is). It is set by a pick (`after_pick`:
`rows_json()`; *none* clears it; a pick that gives no decay leaves it) and by Apply
(`keep_at_apply`: the response the Apply ran on — the rows', or the item's own for rows that
read *kept with the item*). `MainWindow::reset_session_ui` clears it (a new session, a session
opened). It is not saved.

**`set_input` on an item that keeps none** (an item that keeps a response: `choices_from_kept`,
as before):

| the rows hold | on the next item |
| --- | --- |
| items of the tree, a file | as they are (as 154e) |
| a text column; a stored step's arrays with no `irf_dt_ns` (bin for bin) | as they are onto the same decay axis (bins and step), else *none* — the review, High: 256 bins sent onto 128 put the peak at twice its time, were kept with the new item's step and became the default |
| a stored step's arrays on a grid of their own | as they are (the operation puts them on the data's axis by time) — until 154g *none* |
| *kept with the item* (the last item's own) | `choices_carried` of what that item kept — until 154g *none* |
| *none* in a NEW dialog (the rows' first item) | `choices_carried` of the session's default |
| *none* in an open dialog; rows naming this very item | *none* (the review: an ExpFit dialog in use as a tail fit became a reconvolution when the selection moved) |

A response is never carried onto its own item — the item a decay was read from, or, for a
response picked as a file, an imported block of that file.

`choices_carried(kept)` names each decay by the best source there is: its **item** when the
uuid is in the session; else its **file** when the file is still there and still holds this
very decay — found by its counts, since a decay kept from an item of a file is numbered within
the item (the dual foil's second block is decay 0 of its item and decay 1 of its file); else
**its counts** (`Kind::Stored`, `carried`: the decay itself on its own grid — `array_of` puts it
on the data's axis by time, the step is sent `irf` or `irf_par` + `irf_perp` with `irf_dt_ns`,
and `rows_json` keeps the decay as it was, name and file with it). Two decays of one source at
the two channels' indices are *paired*; two sources share the one decay box, so they are named
only when the index is the same in both or one of them holds a single decay. A pair kept for
channels that are not the dialog's two is taken in its order (the first is the parallel
detector's). **ExpFit's one row shows one decay of a pair** (the first channel's): while the row
is as it was carried, `carried_json_` holds the pair, and that — not the one decay for every
channel — is what Apply keeps and what the default stays (the review, High: a tail of RT
dialogs came up with the parallel response for both detectors after one ExpFit Apply).

**A source of one decay** (RT 3.26.1, `ops/irf_source.cpp`, `decay_of_two`): with
`irf_par_source` + `irf_perp_source`, `irf_decay` chooses among the decays of a source that
holds several, and a source of one decay gives that one — in `resolve` (the note says which
source gave its only decay, by its item's name; with two sources of one decay each it says the
index was not used) and in `make_kept`; `choices_from_kept` shows such a kept pair as its two items. One source alone still refuses an index it does
not hold. Kai's viewer cell on 0.9.77 found it: on an item that kept the dual foil's pair, a
single-detector file picked in the first row set the decay box to 1, the second row stayed on
the foil's second item (one decay) and the rows read *not usable* — "there is no decay 1". Two
causes, both changed: the index rule above, and `choices_from_kept` counting a kept pair of two
items as picked by hand — it is now only when the second is not the first's own partner
(`partner_of`), so a pair the rows made by block order follows the next pick in the first row
(the file named *para*: *same as the first*), as it did in the dialog that made it.

**The dialog on the screen** (the dialogs' base, `OpDialogBase::refit_to_room`; shared — on phase
B's list): the RT dialog came up on Kai's laptop with its right and lower edges past the screen,
though it fits whole (2 109 × 1 288 device pixels of 2 560 × 1 600, by Qt's own log). The dialog
is placed for the size it has at the first show, and RT's panes take their size after it. A
resize the layout made (not the user) of a window that was whole on the screen before it now
brings the frame back onto the screen at the next refit; a window the user sized, or parked
past the screen's edge, stays where it is (the review: the first form pulled such a window
back on any growth).

Measured — the offscreen cell (`h/c154g/d154g.cpp`, the real MainWindow; `cell1_-075um.sdt`
appended along the channel, Bin 32 × 32, the dual foil and the single-detector day's
`FIR_Alfoil_DGT_para_910nm_010.sdt`): **46 checks, all pass** — a new RT, RT_phasor or ExpFit dialog on an item that keeps none comes up with the
foil pair picked in another dialog (the step names the two items; the arrays are the first dialog's value for value;
ExpFit a reconvolution with the first channel's, "5.81 M counts · FWHM 263 ps"), nothing written until Apply; an
item that keeps its own shows its own; *none* clears the default and Apply on an item's own response sets it again;
a response picked from a file and shown as *kept with the item* goes on as the file, paired, and Apply keeps it
(154f's finding); one with no source anywhere goes on as its counts and is kept as it was (4 096 bins, its name);
a default whose items are gone is answered by their file, the decays found by their counts; the para file picked
over a kept pair: second row *same as the first*, decay box 1, "1.16 M counts · FWHM 227 ps"; a second row picked
by hand stays and the file's decay 1 beside the one-decay item is usable; a session reset clears the default; and
the review's cases — ExpFit's Apply under a pair default keeps the pair and leaves the default the pair; a text
column goes on onto 256 bins and not onto 128, where a new dialog takes the default by time (the peak at bin 15 of
128, bin 30 of 256); an open ExpFit dialog at *none* stays a tail fit under a default set since; a default kept for
channels 0 and 2 gives both responses; the foil's own item is not given the default. The frame
(`h/c154g/scr.cpp`, a 2 560 × 1 600 screen, 7 checks): parked by hand past the edge it stays, also when the layout
then makes it larger; whole on the screen against its edges, a growth the layout makes brings it back on. `IrfSource154g.WithTwoSourcesASourceOfOneDecayGivesItWhateverIrfDecaySays`
(`test_irf_source`) holds the index rule at the operation and in `make_kept`.

### The counts per fitted curve, the Poisson line and the binning it asks for; Apply keeps the response; one detector's file (0.9.77, increment 154f)

Kai's rulings on 154e's questions (2026-11-11, 2026-11-12). Viewer and one core header; no
operation, schema or stored map moves.

**The counts and the limit** (Kai: *"keep the tail photon count and add some type of poisson
stats criteria for binning selection"*; and, of a first form that worked an r∞ error from the
ratio: *"we don't fit on the r(t) curve. it is either I_para(t) or I_perp(t) or I_tot(t), so
the criteria applies to them"*).

- **The numbers are core's** — `core/include/fimas/math/fit/poisson_limit.h` (header only):
  `window_counts` (the window's sum and its last tenth's), `tail_grade` (Kai's rule: under 2
  low, 2–5 just about, 5 and more good), `lifetime_factor` — F in σ_τ/τ = F/√N, the Cramér–Rao
  limit of one exponential of lifetime τ with no background and N photons in a window of length
  T: F = [1 − r² e^−r / (1 − e^−r)²]^−½, r = T/τ (1.90 at 2, 1.41 at 3, 1.10 at 5, → 1) —
  `lifetime_rel_sigma`, `photons_for_lifetime`, `lifetime_grade` (2 % good, 3 % just about),
  `effective_counts` (sum² / variance), `tau_from_mean_arrival` (the likelihood estimate of τ
  from the counts' mean arrival time in the window: no fit, no start value) and `binning_for`
  (f = needed / there; *Bin k × k* with k = ⌈√f⌉, or the least bin radius R with
  (2R+1)² ≥ f·(2r+1)², r the radius the counts already pool). The thresholds are four constants
  at the top of the header — Kai's to change.
- **Held against simulated decays** (`test_poisson_limit`, 7 tests): the mean-arrival estimate
  of simulated photons histogrammed on 256 bins scatters **at** F/√N (T/τ 2, 3, 5); **ExpFit's
  own map** of a simulated one-exponential image scatters at about 1.0 × the limit — measured
  0.93–1.08 over 24 cells (τ 1, 2.5 and 5 ns in a 12.8 ns window, 100 to 20 000 photons a pixel,
  the default weighting and the likelihood; one seed each, a cell's own sampling scatter about
  3 %; the test holds the cell at τ 2.5 ns and 2 000 photons, the review's 60 seeds of it read
  0.93–1.05) — so the limit is one the operation reaches; and **the bin radius asked for
  brings a map to the target** (400 photons a pixel: 5.3–5.6 % as it is over three seeds; the helper
  asks for radius 1; the map with it scatters at 1.8–1.9 %, the limit of its 3 600 photons 1.8 %).
- **One function words it for both dialogs** — `fit_counts_text`
  (`tools/fimas_viewer/src/fit_counts_readout.h/.cpp`). The decay shown is brought to **one
  fitted pixel**: a cursor's is the fit's own gather — ExpFit's cursor decay has its bin radius
  in it, and RT gathers the (2r+1)² neighbourhood of its *Bin radius* for the line (cut at the
  image's edge; the review measured the true pool of radius 2 at 0.88 to 1.18 × 25 pixels of the
  centre's counts on the 8 × 8 image, which a multiplied pixel would have missed) — and a
  region's sum is divided by its pixels and multiplied by the (2r+1)² the radius pools. RT's
  *Bin radius* box now refreshes the readout. A precision within 2.5 % of a target is at it
  (±2.04 % is written "±2 %" and asks for nothing); a binning beyond the image's shorter side
  is said to be more than binning can give.
- **RT: three curves.** I∥ and I⊥ are counts. **I_tot = I∥ + w·G·I⊥** (w the aperture's
  magic-angle weight, G the one in use) is the curve the lifetime is fitted on and is not a
  count — its variance is I∥ + (wG)²·I⊥ — so it is given in the photons it is **worth**,
  (ΣI_tot)² / Σvar: fewer than were counted unless wG = 1 (the dual-detector file at 8 × 8:
  2.086e8 + 2.103e8 counted, worth 4.165e8 at wG 1.16 — w 1.32 at NA 1.2, G 0.881). The binning line is the weakest
  curve's. 0.9.76's line summed I∥ + I⊥ (4.189e8 in the fit window, 154e's cell): the same
  counts, now per curve.
- **The lifetime it is worked at**: the fit's where the readout shows one (ExpFit: the mean of
  several components; RT: the map's at the cursor, the region's median); RT's seed while there is
  no fit — each only from a decay of a hundred photons or more in the window and when it is
  within three windows (`fitted_tau_usable`; the review: 13 photons fitted 0.36 ns in a 2.4 ns
  image and the binning was worked at that); otherwise — a pixel too dim to fit is the very one
  whose binning is being decided — `tau_from_mean_arrival` from the shown decay's peak. The line
  says which.
- ⚠ **What it is not.** A floor for an unbiased fit of one exponential with these photons: a
  background, a second component, a response as wide as the decay or a free shift cost more, and
  I∥ and I⊥ are not single exponentials while r(t) lives (θ ≪ τ on Kai's files: nearly so).
  The photons are taken as even over the neighbourhood: at the dim edge of a cell a bin radius
  gathers more than its share from the bright side. It says how much binning the *statistics*
  ask for — whether θ or r∞ are then well determined is the fit's own error bar
  (`theta_ns_se`, `rt_fisher.h`).

**Apply keeps the response** (Kai: *"keep it is better, as we often deal with the data from the
same set and they are likely to use the same fir"*). `IrfSourceRows::keep_at_apply(trial_set)`:
when the input item keeps no response, the rows' is written on it (`rows_json`, what a pick
writes), and on the trials in play of a set the step ran through that keep none (the same
response, rows that read *kept with the item* included: the item's own; a trial the map failed
on gets it too); the session is marked changed. The set's branch is by construction: no cell
has run a dialog through a set. An item that keeps a response is not touched. The three dialogs call it where
every Apply ends — a new result (`op_applied`), an inspected result updated
(`on_base_result_adopted`), a Calculate's preview admitted (`on_preview_committed`) — and
Calculate alone writes nothing. ExpFit keeps nothing after a synthetic response or a tail fit
(the fit did not run on the row's). "Only a pick writes" now reads: a pick, or an Apply on an
item that keeps none.

**One detector's file** (Kai: *"just duplicate the same fir for both channels"*).
`IrfSourceRows::one_detector_name(path)`: the file's base name holds *para* / *parallel* or
*perp* / *perpendicular* — one of the two, not both — as a word of its own (letters only, any
case: `FIR_Alfoil_DGT_para_910nm_010.sdt`, `cell1-2perp_047.sdt`, `para1.sdt`; not
`comparator.sdt`, not `FIRpara_01.sdt`, not `FIR_Para_Perp_790.sdt`, not a folder's name, on a
Windows path too). Such a file's decays are not the two channels' responses: `partner_of` gives no partner
within it, a two-decay source of it is not *paired* (an imported item only — a derived item
inherits its file's path and holds what its maker put there), and picked as a file the decay
box is set to the file's brightest decay — on the 2025-12-12 foils decay 0 holds 2.9e5 counts
of stray light and decay 1 the 1.17e6 of the detector in use. A second row picked by hand stays;
the decay box is the two rows' own, so a one-detector file picked for the SECOND row beside a
two-detector file in the first takes the box as it stands (Known Issues).

Held by the offscreen cells on the real MainWindow (the record of 154f: 44 checks on RT and
RT_phasor, 22 on ExpFit; 154e's two cells again, 56 and 23) and `test_poisson_limit`.

### The dialogs' response rows, and what the readout says (0.9.76, increment 154e)

The dialogs' half of 154d. **One widget for the three dialogs** — `IrfSourceRows`
(`tools/fimas_viewer/src/irf_source_rows.h/.cpp`): RT and RT_phasor show two rows, ExpFit one.

- **The list**: the session's decay items (a TCSPC axis, data, not the item being fitted;
  response-named ones first — *FIR*, *IRF*, *foil* — then single-pixel ones), *from a file…*
  (`irf::decays_of_file`), *from a text column…* (the loader the dialogs had, last).
- **Pairing at the pick, by block order** (Kai): a picked item whose file gave exactly two
  imported decay items takes the other for the ⊥ row; a source of two decays is *paired* (the
  step sends `irf_source` alone, and decay *j* is channel *j* through the channel boxes); *same
  as the first* sends `irf_pair: one` (with `irf_decay` when the source holds several). A ⊥ row
  picked by hand is not moved by a later pick in the first.
- **Written on the input item at the pick** — `irf::make_kept` into `FIMSDataItem::irf_response`
  (a text column as its values on the data's bins) — and MainWindow marks the session changed.
  **Only a pick writes** (a row, the decay box): restoring a stored step, following the tree onto
  another item and moving the channel boxes do not (an item that keeps a response shows it; one
  that keeps none leaves the rows as they are). A pick that cannot be kept (a source with no
  decay) leaves nothing kept.
- **The channels**: each row's response is for the data channel its box named at the pick. When
  the two boxes are exchanged — one at a time, through a state where both name one channel — the
  rows change places, so the step and the preview follow the channels as a paired source's decays
  do, and what the item keeps (by channel) still holds. Any other change of the boxes (a third
  channel) leaves the rows and the item as they are: pick again.
- **What the step is sent** is the rows' fragment — a source by its uuid (a file by its path),
  not its samples; a text column and a stored step's arrays as numbers (a source row beside a
  text row goes as numbers too, on the data's bins). With *none* on an item that keeps a response
  the step says `irf_source: "none"`. A picked item deleted from the session while the dialog is
  open: the step names nothing and the item's own copy — written at the pick — answers.
- **The preview's arrays are `irf::resolve`'s on that very fragment** on the item's time axis —
  the function the operation calls first (measured: the dialog's two arrays are the batch door's
  stored `irf_par` / `irf_perp` value for value, and Calculate's map the door's on every plane
  and pixel). The time step is the operation's rule down to its last resort, the dialog's *dt
  per bin* box. Where a source cannot be used the caption says so (its tooltip why) and the
  operation refuses the step with the same reason.
- **A result reopened**: the rows are its step's sources when they are in the session; else
  *stored with the result* — the step's own response keys and arrays are sent again as they ran.
  A step that ran on the kept response (`irf_from` "kept with the item…") shows the item's.
  When the kept decays' own items are not in the session the rows read *kept with the item* and
  the step names nothing: the operation reads the item's copy.

With it, from the viewer cells of 154c and 154d:

- **The gate boxes** read back as a hand-set gate whenever they held the automatic window
  (`hi > lo`): with *G source: gate* picked before *Incomplete decay* the readout and the phasor
  column stayed on the first window (11.72–12.45 ns, G ≈ 0.919) while the fit ran on the baseline
  before the rise (0.68–1.46 ns, G 0.881). The preview now asks the automatic flag, as Apply did.
- **The counts** (Kai: *"I often use the photon count in the tail end to judge how much binning
  I need. I would click on the dimmest area of interest and see how much binning I need so that
  pixels in that area can be fitted reasonably"*): the readout's notes give the region's counts
  (I∥ + I⊥) in the fit window and in its last tenth, the tail's per bin, and per pixel for a
  region of several. *(Per fitted curve and for one fitted pixel since 0.9.77: the section
  above.)*
- **The phasor column's band** is the operation's rule for the closed form (the response's full
  width; the quarter is the fit's floor) — it read "on the band edge" where the operation's
  `phasor_theta_ns` plane does not go.
- **The operation's own notes** on the map shown — theta on a bound in a quarter or more of the
  pixels, the channels the other way round — are in the readout, and the failed-fit line names
  the band when the note does (it said "check the FIR shift").

Tests: `RT154e.BoundNoteNamesTheUpperEdgeAndTheLowerEdgeAtAZeroMinimum`,
`RT154e.DurbinWatsonIsNearTwoOnAModelTwin` (the three checks 154c's review asked for, in two
tests). The dialogs are held by the offscreen cells on the real MainWindow (the record of 154e:
56 checks on RT and RT_phasor, 23 on ExpFit) and Kai's viewer cell; no test in the suite drives
the rows.

**From the independent review** (1 High, 6 Medium, 10 Low; the record has the table). A pair
picked from the tree did not follow an exchange of the channel boxes while the same foil picked
as a file did — each detector was then reconvolved with the other's response, and that crossed
pair was written on the item (High: the rows' channels, above). A tail-fit step loaded into an
ExpFit dialog that had come up with a kept response ran as a reconvolution with the synthetic
Gaussian. The decay box's index of the last source was kept for the next. A channel box moved
after a restore, or on a followed item, wrote a response on an item nobody had picked one for.
A picked item deleted under the open dialog made the step fail though the item kept that
response. On an item with no time step the preview had no response and the operation had one
(the *dt per bin* box). An automatic partner outlived a text column picked in the first row.
Smaller: the first row's caption read "none" over two responses; ExpFit's counts stayed from
the last decay shown; a derived item or a file imported twice mis-paired; a width of 1 ns and
more was read from the wrong note; the list is built again each time it opens.

### The response by its source, and kept with the item (v3.26.0, increment 154d)

Kai (2026-11-11, after 154c's viewer cell found that his foil files could not be loaded as a
response at all): *"the fir should be from the data tree, with uuid to specify or select from a
list if human user is doing it manually"*; *"it should resample to the data size. often the fir
has more sampling point than the data"*; pairing a dual FIR's decays with the channels *"would be
ideal. however there are cases, where we have to use the same fir for both para and perp channel
because the fir was not taken on the day with the simultaneous setup"*; on the brief: a uuid **or
a name**, pairing **by block order**; and then *"I am also inclined to keep the fir with the
corresponding data files, as well as a reference to the data item uuid, name or filename"* —
*"we should keep the option of loading the fir from files direct, as the fir is stored with the
data and a filename/location ref would be there."*

**One helper** — `ops/irf_source.h` (`fimas::ops::irf`), for RT, RT_phasor and ExpFit (and
Phasor's `irf`, at its pass):

- `resample_counts` — source bin *i* is the interval `[origin + i·step, origin + (i+1)·step)`;
  its counts go to the target bins it overlaps, in proportion. When the ratio of the two steps
  is a whole number and the axes start a whole number of source bins apart (each to 1e-6) the
  bins are summed whole — exact, no count split. A source coarser than the data is spread
  evenly over the finer bins and the note says the response is no sharper than its own bins.
- `decays_of_item` — an item's decay per channel, summed over pixels, frames and planes; a
  photon item through its micro-time histogram (photons counted, no grid). `decays_of_file` —
  `io::import_file`, then every item of the file with a decay axis and counts, in block order
  (a foil file's FCS / FIDA / MCS blocks have none). `decays_of_source` — uuid, then name, then
  an existing file.
- `resolve` — called first in `execute`, before anything reads a response: (1) the step's
  source parameters; when a named source is not there, the arrays the step stored; (2) arrays
  as given (bin for bin, as every version — or by time when `irf_dt_ns` says they are on
  another grid); (3) the response the item keeps. It **writes the arrays into the step**, so
  everything below reads arrays as it always has (the trick of the fitted Gaussian), and the
  stored step holds what ran. A source that is there but cannot be used (no decay axis, no
  time step, the item being fitted, no counts in the window) is refused with the reason; so
  are `irf_par_source` without `irf_perp_source`, both forms at once, an `irf_pair` that is
  neither word and a decay index the source does not have.
- **The pairing rule** is one line: *decay j of a source is the data's channel j* — block
  order in a file, channel order in an item — read through `par_channel` / `perp_channel`.
  Exchanging the data's channels therefore exchanges the responses with them (tested).
- **Kept with the item**: `FIMSDataItem::irf_response`, JSON of `irf::Kept` (the decays on
  their own grid; `channel` = the data channel each belongs to, −1 for all; uuid, name, file,
  decay index). One optional string dataset `irf_response` in the item's group, beside
  `phasor_rois` (absent on older files; `format_version` unchanged). Inherited at
  `DataStore::link_parent_child` — one place for every operation — by a child with a decay
  axis of two bins or more **and its parent's number of channels**, and not where a file's
  ancestry is rebuilt (`inherit_kept: false` at the three load-time links: a saved item keeps
  what it kept). `make_kept` builds it by `resolve`'s rules (the dialogs' writer, 154e).
- **The batch lanes**: `referenced_item_names()` returns the step's sources, and the executor's
  two look-ups (increment 98, `ops/pipeline.cpp`) match an item's uuid as well as its name.
  **Shared code moved** (for phase B's list): `items/fimas_data_item.h`, `items/data_store.cpp`,
  `io/fimas_io.cpp`, `ops/pipeline.cpp`.

**No map of an existing step moves**: a step without the new parameters on an item that keeps
no response does not reach any new code but one empty-string test.

Measured (sandbox): `cell1_-075um.sdt` 8 × 8 with `irf_source` = the foil file: r₀ 0.3520,
θ 0.1456 ns (3 982), r∞ 0.0311, τ 3.3172, χ² 1.3146, DW 1.4315, G 0.8809, shift −0.005 ns —
the row of the arrays summed by hand, digit for digit. Tests: `test_irf_source` (14): the
resampling (whole ratio to the count, a ratio of 2.6 keeping counts and centroid, a shifted
origin, a window that cuts, a coarser source), the sources (image and photon items, uuid /
name / file, the item itself refused), RT by source = RT by arrays to the bit (two sources,
one source with two decays, the channels exchanged, one for both), a source that is gone,
arrays on another grid, the refusals, the kept response (used, saved and read back, inherited
by Bin's item, not by the fitted map), RT_phasor and ExpFit, a batch lane by uuid and by name.

**From the independent review** (1 High, 7 Medium, 11 Low; the record has the table). A file
source is read under the one io mutex (four batch lanes naming a `.fimas` response crashed —
HDF5 is not thread-safe). The kept response is inherited only with the parent's channels and
never at a load-time relink (a child split to one channel ran the other channel's response;
a session reopened handed a response to items saved without one). A step that ran on the kept
response follows its item when run again (`irf_from` begins "kept with the item"; it used to
carry its first run's arrays to every item it was copied onto). An item's decay per channel
is `channel_summed_decays` (`ops/phasor_window.h`), the sum every fitter uses — a `.spc` read
without its `.set` has routing channels and no channel axis, and a quarter of its photons
were taken. Two sources say which decay of each was taken. **RT's time step is the decay
axis's own first** (as ExpFit's since 2.1.0): `Bin` along t writes the new step on the axis
and leaves the file's in the item's facts, so RT fitted a t-binned item at half the step
(τ 1.28 for 2.44 ns) — and would have had its response placed on the other step. Names
that are not UTF-8 no longer throw when the step is stored; `irf_source: "none"`; the
refusals of a source that is not a string, a negative `irf_decay`, two sources with
`irf_pair: one`, two sources on ExpFit; `irf_from` in the schema; the summaries name a
source. Left: a kept pair does not follow an in-place exchange of the channels (Known
Issues); `Bin` does not write the new time step into the item's facts (its own pass); a file
source is read once per step and lane.

Not done here: the dialogs (154e — the list of the tree's decay items, the pairing at the
pick, the kept response written; until then the dialogs load a text column as before). The
single-detector pair of 2025-12-12 was not re-run with `irf_par_source` / `irf_perp_source`
(its two image files could not be brought to the sandbox this session; that day's foil files
were read: two decays each); `irf_decay` is held by the tests.

### Kai's second rulings of 2026-11-11 (v3.25.0, increment 154c)

**The θ floor is a quarter of the response's width** — *"sure, 1/4 as lower
bound is fine by default."* `rt_theta_floor_ns` is a quarter of the bins above
half maximum, times the bin, of the wider response, never under one bin; it
was half of them in 3.24.0 and all of them before. On `cell1_-075um.sdt` the
wider foil response has six bins above half maximum on the data's 256-bin
axis, so the floor goes from 0.146 ns to 0.073 ns (the "0.13 ns" of the 154b
text was half of 263 ps, the width on the response's own 4 096 bins). With
`{"incomplete":true,"irf_shift_auto":true,"g_mode":"gate"}` and nothing else,
8 × 8 binning: **θ 0.146 ns, r₀ 0.35, r∞ 0.031 on 3 982 of 4 096 pixels**,
χ² 1.31 (3.24.0: 1 912 pixels, their median 0.177 ns); 0.161 ns at 4 × 4
(13 825 of 16 384 pixels, χ² 1.04), 0.145 ns at 16 × 16 (χ² 2.41). A twin of
that answer (θ 0.144) reads 0.143; a twin at θ 0.08 ns, just above the floor,
has a value on 584 of 1 024 pixels and their median reads 0.093 — near the
floor the map is the distribution's upper part, as before. The closed form
(the AB-plot, RT_phasor, `phasor_theta_ns`) keeps the full width *(until 3.28.0: see
"The closed form's band and its harmonic count")*.

**Which channel peaks first** — *"block 0 is usually the parallel port. It is
easy to identify from the whole image trace. the para channel reach peak
before the perp."* The parallel channel loses the anisotropy as it decays, so
it tops out early; the perpendicular one gains what the parallel loses and is
still rising then. One channel peaking before the other *is* I∥ / I⊥ falling
across the top of the decay, and that fall is what `channel_peak_order`
(`math/fit/rt_geometry.h`) measures: a Poisson-weighted line through
ln(I∥ / I⊥) over the run of bins where the two channels' sum is above 80 % of
its peak — the fall from the run's first bin to its last, and its standard
error. The two peak positions themselves are not measured, because a decay's
top is flat: on the dual-detector file (2.2 × 10⁸ counts a channel) a
parabola's vertex moved by half a bin between Poisson redraws and by bins at
2 × 10⁶ counts, while the fall's standard error is what redraws give at every
level from 2 × 10⁸ to 2 × 10⁴ counts. With two responses the perpendicular
channel is first read on the parallel one's clock, by the difference of the
two responses' peaks (`response_peak_bin`; −1.18 bins on the 790 nm foil
file): two detectors have two delays.

⚠ **Two different responses give a fall of their own** (the review of this
increment): an isotropic decay through the two foil responses "falls" −6.9 %,
and a first version of the note fired on correctly ordered twins with a slow
rotor (r₀ 0.35, θ → ∞: −6.9 %), a fluorescent-protein-like one (θ 25 ns:
−2.5 %) and a weak fast one (r₀ 0.05: −3.3 %). `peak_order_null` is that
term — one exponential at the whole image's lifetime (from two halves of the
decay after the peak) through each response, over the same run — and the
verdict is on the fall **net of it**: the ratio must rise 2 % and 8 σ beyond
what the responses alone give (the σ is the counting error; the run's own
jitter is why eight). And the verdict is given **only with two responses**:
with one, or none, two detectors have an unknown delay (−11.8 % on the dual
file read without its responses, in the right order). The ratio's verdict of
3.24.0 (the peak against the gate) is read on every route, and the two share
one note.

| whole image (two responses) | the fall | the responses alone | net | the note |
|---|---|---|---|---|
| `cell1_-075um.sdt`, block 0 as ∥ | +10.2 % (bins 47–77) | −5.9 % | +16.0 % | — |
| the blocks exchanged, the responses with them | −9.4 % | +5.9 % | −15.4 % | both verdicts |
| the blocks exchanged, the responses left | −1.3 % | −5.9 % | +4.6 % | the ratio's |
| twin, right order: r₀ 0.35, θ → ∞ | −6.9 % | −6.3 % | −0.6 % | — |
| twin, right order: τ 2.6, r₀ 0.38, θ 25 ns | −2.5 % | −6.5 % | +4.0 % | — |
| twin, right order: r₀ 0.05, θ 0.144 ns | −3.3 % | −6.3 % | +3.0 % | — |

The single-detector pair of 2025-12-12 (one clock, measured without the
operation's verdict): the ratio falls 17.9 %, and rises 17.9 % exchanged. It
is a note: RT does not exchange the channels, and the dialog does not show the
verdict yet.

**When the band decided the map.** A fitted pixel whose θ comes back on a
bound has no rotational planes. When a quarter or more of the fitted pixels
do, the note says how many and on which bound — the dominant component's
when there are two, and the fit's own lower edge (a hundredth of a bin) when
`theta_min_ns` is 0 — ("theta came back on its lower
bound (0.0732 ns) in 1 293 of 4 096 fitted pixels…" on the dual file with its
blocks exchanged). 3.24.0's map of that file as given was more than half void
and the result said nothing of why.

**Durbin–Watson on the two-response fit.** It was NaN on that path. It is now
the statistic of the two channels' residuals as two runs: the first
bin of the perpendicular channel is not paired with the last of the parallel
one (`durbin_watson_varpro`'s `seam`). 1.43 on the dual file at 8 × 8, 1.83 at
4 × 4, 0.77 at 16 × 16 — beside χ² 1.31, 1.04 and 2.41: the misfit that more
counts a pixel show.

**The single-detector pair** (2025-12-12; Kai: each file holds one channel,
named for it) with the two 910 nm foil files `…para_910nm_010` /
`…perp_910nm_009` as the two responses, block 1 of each: θ 0.367 ns, r₀ 0.233,
r∞ 0.041, τ 3.810 ns, χ² 1.31, G 1.210 from the gate, the shift +0.186 ns
(3.24.0: θ 0.398); with the para response for both channels (`irf`): 0.354,
0.246, 0.048, 3.816, χ² 1.07. No G was measured for either set (Kai): the gate
is the estimate, with the caveat below when r∞ is not zero.

**What moved.** Every fit with a response and an automatic floor: pixels
between the quarter and the half width gain a value, and the rest move in
their last digits (the start ladder spans the band). `durbin_watson` of every
two-response fit (NaN → a value). The AB-plot, RT_phasor and ExpFit: nothing.

### Kai's rulings of 2026-11-11 (v3.24.0, increment 154b)

**Two responses are two shapes.** The two-detector model gives both channels
one set of amplitudes, so the responses' *areas* multiplied into it: `irf_par`
with 1.139 times `irf_perp`'s counts (the 790 nm foil file of 2025-12-15:
5 813 917 and 5 103 798) acted as a G of 1 / 1.139 that nobody had set. Every
number increment 154 reported for "G 0.885" on `cell1_-075um.sdt` was fitted as
G 1.008 would be with the responses at one area. A response's counts are the
foil's brightness, not the detector's efficiency for fluorescence — the same
day's other foil files give 0.69 and 1.11 — so `irf_perp` is now scaled to
`irf_par`'s area and the note says so when they differed. Equal areas are left
alone to the bit; one response (`irf`) scales nothing.

**The θ floor** — *"let the user set the theta boundary for fitting. auto set
the minimum boundary at the instrumental response half width by default."*
`theta_min_ns` / `theta_max_ns` (the dialog's *θ band*) are the band when
given; the automatic floor is `rt_theta_floor_ns` (`math/fit/rt_geometry.h`,
the dialog's rule too): half the bins above half maximum, times the bin, of the
wider response, and never under one bin. On twins made with Kai's two
responses (FWHM 263 / 223 ps) the two-detector fit recovers a 0.10 ns rotor to
−3 % and a 0.20 ns one to −2 % at 54 000 counts a pixel; the full width
(0.26 ns) voided both. The ruling is for the **fit**: the closed form (the
AB-plot, RT_phasor, the fit's `phasor_theta_ns` plane) keeps the full width —
the review measured what half of it does there (every map moved, 7 % in θ with
two rotors, values flipping to and from NaN), and its band is RT_phasor's pass
*(settled in 154i, v3.28.0: a quarter, as the fit's)*
to settle. Because the fit's start ladder spans the band, every fit with a
response and an automatic floor moves in its last digits (≤ 1e-4, typically
1e-6); two rotors move by up to 6 %.

**The gate of a periodic window** — *"look at the baseline period before the
fir peak onset is better. But try to avoid the part where there is no signal
(i.e. the very start of the window) if it exist."* With `incomplete` on,
`auto_gate_window(…, periodic, first_live, onset_cap)` takes the bins from the
live window's first to the one before the rise's foot (the first bin of the
run at or above half the peak, less twice the half-to-peak rise and two bins),
and never past the bin before the response's own onset (1 % of its peak). On
`cell1_-075um.sdt` that is bins 14–30 and G 0.881; the post-peak minimum reads
0.919, because I∥ / I⊥ is still falling at the window's end. With no room
before the rise, under 400 counts in a channel there, or `incomplete` off, the
post-peak rule stands.

**Which channel is the parallel one.** An anisotropy that decays puts I∥ / I⊥
highest at the peak. When the whole image's ratio is lower at the peak than in
the gate (by 2 % and 5 σ), the note says the anisotropy is negative and the two
channels may be the other way round — it needs no G. That file with its two
blocks exchanged: 0.945 at the peak, 1.135 before the rise.

Measured on `cell1_-075um.sdt` (block 0 as ∥, the two 790 nm foil responses as
they come, 8 × 8 binning, `{"incomplete":true,"irf_shift_auto":true,
"g_mode":"gate"}` and nothing else): G 0.881, the shift −0.005 ns, τ 3.317 ns,
χ² 1.32; θ has a value on 1 912 of 4 096 pixels (median 0.177 ns, r₀ 0.32,
r∞ 0.033) — the rest lie under 3.24.0's floor (0.146 ns on the data's axis;
3.25.0's quarter width is above). With `theta_min_ns` 0.05:
**θ 0.144 ns, r₀ 0.35, r∞ 0.031** on 4 078 pixels (χ² 1.31; 0.153 ns at
4 × 4 binning with χ² 1.04, 0.145 ns at 16 × 16). ⚠ G from a gate and a free
r∞ cannot both be right: on a twin of that answer (r∞ 0.03, G 0.881) the gate
reads 0.844 and the fit r∞ 0.045, r₀ 0.36; with G given, 0.030 and 0.344.

**From the review of 154** (its probes are in the kit, `h/rev154/h/`):
a response *fitted* by RT (no FIR loaded, the default) is a response — the
Gaussian is fitted within the fit window and the fit starts where a loaded
response's would (the first run fitted the blank start: a 0.25 ns response came
back 1.38 ns wide, τ −17 %; and a re-run of the stored step, which holds the
fitted response, gave another map); a fit window given the wrong way round or
holding fewer than 16 bins is refused (every weight was zero and the result a
map of start values); χ² is over the bins that weighed on the one-FIR path too
(a perfect fit read 0.22 with 62 of 256 bins); and `decay_live_window` reads the
start's level from the bins nearest the rise and asks for a plateau after the
first live bin (a rise 13 bins after the blank was missed; the leading wing of
a wide response was cut), sums a 32nd of the axis, trimmed of its lowest and
highest bin, and wants the rise to hold in the next such sum (an ordinary
decay on 4 096 bins "rose" in 2 % of draws; one hot or dead bin ended the
window), and leaves a start whose level is under 400 counts a bin alone.

### The live window (v3.23.0, increment 154)

Kai's dual-detector files (`sample_data/BH/sdt/20251215`, an SPC-830, 256 bins
of 48.83 ps, a 12.5 ns period) are a TAC window, and a TAC window is not a
decay from end to end. Summed over the image, `cell1_-075um.sdt` reads:

| bins | what is there |
| --- | --- |
| 0–10 | nothing, then a roll-on: 0, 4, 10 … 562, 6 010, 60 999 counts where the window then holds 220 000 (the previous pulse's tail) |
| 11–13 | the shoulder (176 351, 219 463, 223 779) |
| 14–213 | the decay: the previous pulse's tail, the rise at bin 45–49, the fall (local slope 3.9–4.8 ns) |
| 214–242 | the slope flattens, turns at bin 228 and the counts **rise** 22 % to bin 242 — reversed start-stop puts the TAC's non-linear start at the END of the decay |
| 243–248 | the roll-off (394 398 … 63 701, 520); 249–255 nothing |

Until 3.23.0 every fit weighed all of it. On the two-detector path (periodic
reconvolution) that was fatal in a particular way: the model expects the
previous pulse's tail in bins 0–10, the data hold zero, and the seed fit's
data-derived weight for a zero count is the largest there is. On a synthetic
twin of the file (its own two responses, τ 3.3 ns, θ 0.39 ns, r₀ 0.19, r∞ 0.02,
54 000 counts a pixel, the same blank ends):

| | r₀ (pixels of 1 024) | θ ns | τ ns | χ² |
| --- | --- | --- | --- | --- |
| 3.22.3, the last bins left out by hand, 1 pass | 0.123 (420) | — | **0.21** | 150 |
| … 3 passes | 0.180 (718) | 0.349 | 3.137 | 3.17 |
| … 10 passes | 0.181 (791) | 0.357 | 3.159 | 3.12 |
| 3.23.0, nothing set, 1 pass | 0.181 (949) | 0.390 | 3.276 | 1.01 |
| 3.23.0, nothing set (3 passes) | 0.185 (961) | 0.392 | 3.300 | 0.96 |
| truth | 0.190 | 0.390 | 3.300 | 1 |

The rule is `decay_live_window` in `math/fit/fit_window.h`, on the decay summed
over the whole image and both channels. It cuts only what no decay can do, and
only at the window's ends:

- **the start** — before the rise, the leading bins that lie below 90 % of the
  level the window then holds (the median of the stretch before the rise's
  foot) by more than 5 σ, and two bins more for the shoulder. A window with
  nothing before its rise is left whole;
- **the end**, in the last third after the peak — (a) a *rise*: an 8-bin sum
  above the running minimum of such sums by 2 % and 5 σ; the window then ends
  as far before that minimum as the rise's top lies after it, because the
  distortion begins before the turn (here: minimum 228, top 242, end 214–216);
  (b) a *fall no decay makes*: a bin under 90 % of what the tail's own
  bin-to-bin ratio gives, by more than 5 σ — a sum of decaying exponentials on a
  background is log-convex, its bin-to-bin ratio never falls with time — and
  the window ends two bins before it.

σ is Poisson's, so a dim image and data that are not counts are left whole,
and so is an ordinary decay on its background (twenty Poisson draws at each of
three brightnesses in `RT154.LiveWindowLeavesAnOrdinaryDecayWhole`). On the
real files: dual-detector 14–216, the single-detector set (`20251212`) 14–217,
`TTT01.sdt` 15–241.

What follows from it, on every fit path: the last fitted bin is `fit_t1_ns`,
else the live window's end; with a FIR the first is `fit_t0_ns`, else the live
window's start (bin 0 on a window with nothing to cut). Outside it the weights
are zero — the model still spans the period. Two things were wrong before and
are part of this: **`fit_t0_ns` was read and never used when a FIR was given**
(both reconvolution paths fitted from bin 0 whatever it said), and `fit_t1_ns`
did not reach the one-FIR path's lifetime fit (`fit_exp` took no window; it
does now — `w_first` / `w_last`). A window with nothing to cut and no bounds
given is fitted exactly as before. The two-detector χ² is now over the bins
that weighed (the solver divides by all 2n − p: a window of 203 of 256 bins
read 0.79 for 1).

**A tail that steps up is cut too** — a pedestal over the last quarter, the
fixture of `RT.FitEndExcludesAContaminatedTail`, is a rise in the last third;
the automatic window now ends before it, where 3.22.3 fitted through it (θ 2 %
off). `fit_t1_ns` at the window's end fits it as before.

### The fitted shift, again (v3.23.0)

`irf_shift_auto` ran `fit_irf_shift_bins`: the parallel channel (or the
magic-angle sum), every bin, one start per trial. On the file above it
returned **−9.5 bins (−0.46 ns)** where a scan of the per-pixel fit's own χ²
has its minimum between −0.5 and 0 bins, and −4.7 bins on the twin, whose shift
is 0: the blank bins again, with a scan χ² of 6 × 10⁶. It is now
`fit_irf_shift_windowed` (`math/fit/irf_shift.h`):

- only the fit window weighs;
- each trial starts from the lifetimes fitted at the scan's centre as well as
  from the default, and keeps the lower cost (the centre itself from four
  starts);
- **zero stands unless the fit gains on it** — a drop of the summed χ² of less
  than 4 times its reduced value is no evidence of a shift. θ is far more
  sensitive to the shift than τ: on a twin whose shift is 0, a fitted +0.3 bins
  read θ −10 % and r₀ +6 %.

Measured on twins with a known shift (the parallel channel, one lifetime):
0 → 0 exactly; +0.3 → +0.34; +1.7 → +1.74; −6.2 → −6.17; −0.8 → −0.75 bins. On
the file: −0.11 bins (−0.005 ns). Two things it does not do: it does not use
the perpendicular channel — that channel's anisotropy term is negative, so it
is not a non-negative sum of exponentials (held non-negative it read +0.35 bins
for 0; with free signs 0.5 for 1.7); two detectors' responses are recorded
together, so the pair shares the parallel channel's shift — and with
`n_exp: 2` on a single-lifetime decay the extra component makes the valley
flatter (±0.15 bins). The dialog's *Fit shift* box runs the same routine on the
same window. *(The remaining 0.04 bins: the scan's model is `apply_exp`'s
recurrence and the two-detector fit's is `apply`'s FFT, and at a fractional
shift the two differ by about that much — phase B.)*

### Where the lifetime comes from, and why the numbers moved (v3.0.0, 2026-08-31)

**This release changes RT's default output.** The lifetime is now fitted once on
the image aggregate and held for every pixel, the fit window starts at a
run-level bin instead of each pixel's own peak, and the lifetime fit is weighted
from the model rather than from the observed counts. Re-running an old analysis
will not reproduce its old numbers. Every one of those changes was made because
a measurement said the old behaviour was wrong; the full record with the
harness is `claude/stage3-6-increment5-rt-weighting-findings.md`.

**The metric was the first defect.** RT's low-count bench asserted the MEAN of
the recovered lifetime, and at ~3 counts/bin that estimator is heavy-tailed: over
20 000 realisations at three seeds the mean read +0.36 / −0.14 / +0.41 % with the
RMSE swinging 0.57 / 1.83 / 2.10 at identical n, while the median sat at −2.5 %
to within 0.05 %. A handful of runaway fits per 20 000 were cancelling a real
bias. The bench now asserts the median and the RMSE, and asserts nothing on the
mean.

**Neyman weighting was never unbiased for RT; the weight floor was hiding it.**
`fit_exp`'s Neyman weight is `1/sqrt(max(1.0, y))`, and that floor turns it into
unit weighting wherever the decay falls below one count. Sweep the count rate and
the bias is not even monotonic — median +8.8 / −2.7 / −16.2 / −5.8 % at 3 / 6 /
20 / 100 counts per bin, tracking floor coverage of 50 / 31 / 6 / 0 % of the
window. Lower the floor to 0.05 and it goes to −63 %. Model weighting reads
+0.85 / +0.14 / +0.07 / −0.06 % over the same sweep. The earlier measurement that
kept Neyman had been taken at the one count rate where the two schemes cross.

**The fit start was a selection on noise.** RT began its tail fit at the
individual pixel's brightest bin. At ~3 counts/bin that landed at bin 9.45 on
average, where the true peak is bin 0 — nine of the highest-SNR bins discarded,
and the fit started on a bin chosen *because* it fluctuated high. Controls
separate the causes: the same window LENGTH started at bin 0 does not reproduce
the effect, and a fixed start at bin 9 does not either, so it is the selection
and not the truncation or the position. The MATLAB original never did this —
`op_rt.m` fits the whole `I_tot_3D(:,i,j)` and uses `fit_head:fit_tail` only as
an intensity gate. The start now comes from the whole-image aggregate, which is
self-correcting: measured against pixels pooled, the start bin falls 9.25 → 5.26
→ 2.84 → 1.32 → 0.60 and the lifetime bias −3.48 → −0.81 → −0.19 → +0.13 →
+0.41 % at 1 / 4 / 16 / 64 / 256 pixels. By sixteen pixels it has converged.
Smoothing the aggregate before taking its peak was measured too (−1.8 / −1.6 /
−1.5 % for 3 / 5 / 9-bin means) and **not adopted**: it only half-fixes the
regime that no real image is in, and it risks pulling the start into a genuine
rising edge.

**The global lifetime stage is the largest accuracy term in the analyser.**
Measured over pixels pooled, at ~3 counts/bin, as median bias / RMSE:

| pixels pooled | Neyman | Pearson | Poisson MLE |
| --- | --- | --- | --- |
| 1 | −2.38 % / 0.400 | −0.39 % / 0.275 | −0.80 % / 0.274 |
| 4 | −15.86 % / 0.411 | −0.46 % / 0.134 | −0.53 % / 0.133 |
| 16 | −5.59 % / 0.160 | +0.01 % / 0.067 | +0.00 % / 0.067 |
| 64 | −1.26 % / 0.046 | −0.04 % / 0.034 | −0.03 % / 0.034 |
| 1024 | −0.08 % / 0.0085 | −0.01 % / 0.0084 | −0.01 % / 0.0084 |

Eight times less scatter at 64 pooled pixels, which is why `lifetime` defaults to
`global_fix`. Two things fall out of the same table. Neyman at four pooled pixels
is *six times worse* than at one, because pooling lifts the tail into the 1–3
count range where the floor stops protecting it — that is the binned and
small-ROI regime real work lives in. And Pearson and a true Poisson MLE are
identical from sixteen pixels upward, so once the lifetime is global the
weighting choice stops mattering; MLE was measured and **not adopted** here, being a
wash above ~3 counts/bin. (A 16× RMSE gain at 1.5 counts/bin noted then was not
reproduced; v3.11.0 added it as `weighting=poisson_mle`, measured 2–4 % on RMSE
and 2–5× less bias below ~3 counts/bin.)

The stage runs through `fit_pixel` itself, not through a private magic-angle sum.
The first implementation built its own and was caught by
`RT.FittedBackgroundRecovers`: it bypassed the fitted background/scatter
pre-stage, so `fit_bg` on and off returned an identical 3.7913 ns.

**Poisson weighting assumes counts, and the MATLAB template is not counts.** The
TR_FAIM parity fixture is normalised to O(1) amplitude with 5 % multiplicative
Gaussian noise. The old Neyman weight was clamped to unit by its own 1.0 floor
and read the template correctly by accident; model weighting rises as
1/sqrt(model) into the tail and reads the lifetime 6 % long. Hence the explicit
`weighting` parameter, and hence the template tests asking for `unit`.

### The iterative residual refinement (v3.0.0)

The alternating intensity ↔ anisotropy scheme in `fit_rt_two_irf` is the right
structure, and the two-detector path is the only place it is needed: with one FIR
or none the magic-angle combination cancels the anisotropy exactly, because
`mw ≡ −B_p/B_s` makes the `Ir⊗L` coefficient `B_p + mw·B_s` identically zero, so
the magic-angle sum *is* the isotropic decay. With two different FIRs the
cancellation fails and the alternation is what recovers it.

Its weights, though, were built once from the observed counts and reused across
every pass and all three VARPRO fits. The refinement was therefore making the
lifetime **worse** the longer it ran. Measured, τ = 2.5 ns, 6 × 8×8 pixels,
40 counts at the peak (median bias / RMSE):

| passes | frozen Neyman (old) | re-weighted from the model (now) |
| --- | --- | --- |
| 1 | −11.61 % / 0.299 | −11.61 % / 0.299 (same — the seed pass) |
| 2 | −14.20 % / 0.363 | −0.26 % / 0.107 |
| 3 | −14.31 % / 0.365 | −0.26 % / 0.103 |
| 4, 6, 10 | −14.31 % / 0.365 | −0.23 % / 0.104 |

θ over the same runs: +10.25 % / 0.880 frozen against +3.07 % / 0.633
re-weighted. So the scheme was sound and its weights were not: given correct ones
it goes from −11.6 % to −0.26 % in one extra pass and has converged by the third,
which is where `refine_passes` defaults. Each pass now rebuilds both channels'
model predictions, re-weights from them, and stops as soon as τ and the primary θ
both move by less than 0.1 %. The first pass still uses data-derived weights,
because it needs a model to weight *from* — the same seeding `fit_exp`'s IRLS
uses.

Not measured, and carried forward: the one-FIR path's reconvolved lifetime; the
r(t) ratio estimator in the no-FIR path (a ratio of two small Poisson counts,
whose denominator can approach zero — the two-detector path already avoids it by
fitting both channels jointly, and doing the same in the default path would
remove it); and the sensitivity of the magic-angle cancellation to an error in G.

### The one-detector anisotropy fit was still on Neyman weights (v3.13.0)

**If you have fitted with one FIR — loaded or, since v3.12.0, synthetic — at low
counts, θ moves on re-run, toward the truth.** The Ir fit on the one-detector
path weighted each bin by the counts it recorded, the same defect the lifetime
stage and the two-detector fitter were moved off in v3.0.0, and it was found by
chasing the *combine* estimator's "unexplained" low θ (which is this path with a
delta response). It now re-weights from its fitted model (Pearson/IRLS, two
passes). Measured with the real FIR, 256 pixels per cell, θ bias / σ in % at 50
and 200 peak counts, before → after:

| condition | 50 counts | 200 counts |
| --- | --- | --- |
| θ/τ = 1 | +2.9 / 20.4 → **−0.1 / 17.6** | +0.3 / 9.5 → −0.9 / 9.0 |
| r∞ = 0.20 | +11.0 / 73.8 → **+0.5 / 62.7** | +9.0 / 37.5 → **−0.3 / 33.0** |
| 1 τ, 2 θ | +32 / 106 → **+6.4 / 37** | +6.6 / 35 → **+2.7 / 18** |
| 2 τ, 2 θ | +40 / 139 → **+9.3 / 89** | +8.3 / 39 → **+2.6 / 30** |

Nothing moves at 1000 counts and above. The same pass fixed the no-FIR *joint*
estimator, whose intensity seed ignored Ir and inflated r0 by +30 % at 40 peak
counts while an accidental cancellation kept its θ near the truth — the "joint
is 2× better on θ" claim in earlier notes was that cancellation, and is
retracted. Full account: `docs/FIMAS_RT_Phasor_Split.md` §10.



### A short rotation used to collapse (v3.0.0)

**If you have ever fitted RT with a FIR and got an implausibly large r0 with a
rotational time near zero, this is why, and it is fixed.**

Ground truth generated the way `create_template.m` does was run through all three
fitting paths (`claude/stage3-6-rt-recovery-sweep.md`). With a FIR declared and
the residual anisotropy left free — the defaults — a rotational component of
0.5 ns collapsed completely. Median over 128 independent pixels, truth
τ = 2.5 ns, θ = 0.5 ns, r0 = 0.40, r∞ = 0:

| path | τ | θ | r0 | r∞ |
| --- | --- | --- | --- | --- |
| no FIR (control) | +8.1 % | **+2.3 %** | −33.7 % | 0.006 |
| one FIR, before | +0.0 % | **−99.9 %** | **+139.6 %** | 0.051 |
| two FIRs, before | −1.8 % | **−99.9 %** | **+157.1 %** | 0.050 |
| one FIR, now | +0.0 % | **−1.4 %** | +0.2 % | 0.001 |
| two FIRs, now | +0.0 % | **−1.4 %** | +0.6 % | 0.001 |

θ came back at 0.00052 ns, which is exactly the fit's old lower bound — a pinned
result, not a poor one. The path *without* the FIR recovered the same data
correctly, so the information was there and the reconvolved model was destroying
it: the θ → 0 basis column tends to the FIR itself, and that is degenerate with
the free r∞ column. The optimiser trades between them, pins θ, and inflates r0
to pay for it. 0.5 ns is not an exotic case — the MATLAB template's own θ₁ grid
is 0.1–1.0 ns.

Fixing r∞ ≡ 0 also removes the collapse, but it is not an answer: a real hindered
rotor has r∞ > 0 and you cannot know it is zero in advance. Bounding θ to
[FIR FWHM, 4 × window] fixes it **with r∞ still free**, and changes nothing that
already worked (θ = 2, 8, 15 ns unchanged to ±0.1 %; τ unchanged throughout).

**A fit that lands on a bound is now reported as NaN.** Not as a confident wrong
number — before this, such a pixel claimed r0 ≈ 1.0 against a truth of 0.4. The
lifetime is kept, because it comes from the magic-angle sum, which the rotational
fit never touches; so are χ², Durbin–Watson, the peak intensity and G. The rule
is per component: only a pinned *dominant* component voids r0 and φ, while a
pinned minor one voids just its own θⱼ/γⱼ. And a richer model whose extra
component is pinned no longer wins the AICc / F-test order selection — a
parameter sitting on a constraint is not a free parameter, so the penalty those
tests apply does not describe it.

### One starting guess was not enough (v3.0.0)

Every rotational fit started from a single fixed seed, θ⁰ⱼ = span/(3·(j+1)),
unrelated to the data. On the associative model that fails outright. Measured on
a **noiseless** two-lifetime fixture with a true θ of 1.5 ns:

```
θ free                     θ = 144.95 ns   χ²_red = 0.0377
θ boxed to [1.45, 1.55]    θ =   1.50 ns   χ²_red = 0.0000   ← exact
```

The model was right; the optimiser never visited the truth. Tightening the upper
bound only made things worse (χ² 0.0377 → 0.0443 → 0.1861 → 0.4589 as the bound
came down from 1000 to 6 ns) because it climbs to whatever bound it is given. The
fit now tries a short geometric ladder of starts across the θ band and keeps the
best, and returns θ = 1.5000 with χ²_red = 0.0000.

This had shipped unnoticed because the test covering that model checked r0 and
the χ² ordering but never θ. It does now.

### Fitting without a FIR costs more than you might expect (v3.0.0)

Measured on the same ground truth, withholding the FIR from data that has one:

| | single τ | double τ |
| --- | --- | --- |
| lifetime | **+7.0 %** | **+17.2 %** |
| r0 (short θ) | −30 % to −49 % | −23 % to −30 % |
| φ (two rotational components) | −57 % | −65 % to −70 % |

Both reconvolution paths hold the lifetime to ±0.2 % on the same data. RT now
prints a warning when the decay has a visible rise and no FIR was supplied,
rather than returning those numbers silently. Supply `irf`, or `irf_par` +
`irf_perp` for a two-detector system.

Since v3.12.0 the no-FIR run is no longer this run: with nothing supplied RT
makes a Gaussian response from the aggregate and uses it (`irf_model`:
`gaussian`, centre and width fitted, by default — in v3.30.0 alone the default
was `assumed`, a Gaussian of `irf_fwhm_ps` with its centre fitted — see the
control above, *With no response given* below, and §9 of
`docs/FIMAS_RT_Phasor_Split.md` for the measurements of v3.12.0). The table stays as the
measurement of what `irf_model=none` costs.



### The closed-form route: AB-plot with a FIR (v3.1.0)

Everything the fit does, RT can now also do **without an optimiser**. That is
worth having because every defect the previous release fixed was an optimiser
problem: a rotational time collapsing onto its own bound, a fit returning 145 ns
for a true 1.5 ns because one starting guess was not enough, a model-selection
test rewarding a parameter that had stopped on a constraint. None of those
failure modes can occur in a closed form.

**How it works.** The Fourier coefficient at a frequency is linear in the signal
and turns convolution into multiplication, so dividing each channel by its own
FIR's phasor undoes the instrument response exactly — one complex division. What
is left is a 2×2 complex system in the isotropic decay and the anisotropy
product, and inverting it is arithmetic. ⚠ **Two different detectors cost nothing
extra here** — the two-FIR case that needs the whole alternating residual
refinement in the time domain is the same single division per channel.

The rotational time then falls out as a *difference of rates* between the two
recovered decays. With the residual anisotropy free there are three unknowns, so
RT scans the physical rotational band exhaustively and solves the two amplitudes
in closed form at each step — a scan, so it cannot land in a local minimum.

**Measured, noiseless:** lifetime, rotational time, r0 **and** r∞ all recover to
four decimal places, one detector and two, for rotational times from 0.25 to
8 ns and r∞ of 0 and 0.10 — including 0.25 ns, where the time-domain fit keeps
none of its pixels because that is the instrument response's own width.

⚠ **Use a properly sampled inversion, not the textbook tan(φ)/ω.** The continuum
formula is systematically short — measured **−2.4 % on the lifetime with no noise
at all** on a 256-bin, 13.14 ns grid — because a sampled exponential's phasor is
not the continuous one. RT uses the exact sampled inversion, which costs the
same. This is the same effect documented for the Phasor analyser.

**It refuses what it cannot measure.** A rotation faster than the *broader*
detector's response is not recoverable from that detector pair by any method; the
closed form reports the rotational half as blank rather than the clamp value, and
keeps the lifetime, which is unaffected.

### The harmonics were not equally trustworthy (v3.2.0)

The closed form solves 2H+1 real equations for three unknowns, and it solved them
with **every equation weighted the same**. That is wrong, and it showed: on a
single-component fixture where the model is exact and every harmonic describes
the same rotation, the per-pixel spread on θ went from **10.1 % at one harmonic
to 21.7 % at eight**. Adding information made the answer worse — which is not
something noise can do, and is the signature of a weighting error and nothing
else.

The equations are not equally well measured. Each one is a ratio
Y_h = F_Ir(h)/F_I(h); under photon counting the noise on a Fourier coefficient is
**white in h** (Var(Re F) = Σ y_k cos²(ω_h t_k) ≈ N/2 for every h ≥ 1) while
|F_I(h)| **falls** with h as the intensity phasor spirals inward. So

  Var(Y_h) ≈ σ_F² (1 + |Y_h|²) / |F_I(h)|²,

and with |Y| ≈ r ≈ 0.4 the bracket is near-constant, leaving

  **weight_h ∝ |F_I(h)|²**,

the DC term — the largest coefficient there is — best measured of all. Nothing
has to be estimated or supplied: the coefficients are already in hand.

**Measured after the fix**, per-pixel spread on θ at 200 peak counts:

| condition | H=1 | H=2 | H=4 | H=8 |
| --- | --- | --- | --- | --- |
| θ = τ = 2.5 ns, before | 10.1 | 10.8 | 14.6 | 21.7 |
| θ = τ = 2.5 ns, **after** | 9.9 | **9.5** | 9.6 | 9.9 |
| θ = 0.5 ns, before | 27.4 | 20.5 | 15.0 | 19.6 |
| θ = 0.5 ns, **after** | 29.6 | 20.4 | 15.4 | **14.3** |

The runaway is gone; a harmonic that carries no signal can no longer outvote one
that does. It also removed most of the two-component offset the AB-plot carried:
on a one-lifetime, two-rotation fixture the bias on θ went from −5.3 % to +1.7 %
at two harmonics (and to −0.4 % at three), with the spread down from 13.2 % to
9.1 %. The fit paths get this free too, since the phasor seed runs the same
solve.

⚠ **What it does not fix.** On a fixture with two lifetimes *and* two rotations
the closed form still reads about −22 % on θ, because its lifetime step models
one exponential and its rotational step one rotation. That offset is
*reproducible* — the spread is 8 %, four times tighter than the fit's — so it
still measures differences between regions well while being wrong about the
absolute value. A genuinely two-component phasor solve (a 2-D scan over the two
rotational times, with the amplitudes still linear) was the next step; it is
`n_theta=2` on the phasor path since v3.11.0 (see *Three two-rotor solves* above).
The lifetime step still models one exponential.


---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
