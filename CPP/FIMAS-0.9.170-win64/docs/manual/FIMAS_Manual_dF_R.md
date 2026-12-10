# ΔF/F₀, ΔG/R and ΔR/R₀ (dF_R)

**What it does.** Turns a fluorescence movie into the indicator's **change relative
to its resting level F₀**, so a response reads the same in a dim cell and a bright
one: per pixel (a movie of the same size) and per drawn region (one trace per
region). It is the normalisation stage of functional imaging — its output is what
Eventfinder, PeakDetect, PixelStimLogic and YTfit, and your eye, read.

| mode | value | for |
|---|---|---|
| **ΔF/F₀** (`dff`) | (F − F₀)/F₀ | single-wavelength indicators: GCaMP, OGB-1, Fluo-4 / 5F, GEVIs |
| **ΔG/R** (`dgr`), classic | (G − G₀)/R | a green indicator over a red dye that does not respond (Alexa 594, tdTomato): the compartment's volume divides out; the MATLAB op and the spine-imaging convention |
| **ΔG/R**, ratio | G/R − (G/R)₀ | the same, unchanged by a focus / volume drift common to both channels |
| **ΔR/R₀** (`ratio`) | ΔF/F₀ of the channel ratio F_a/F_b | ratiometric indicators (Fura-2, FRET sensors), where both channels move |

A baseline frame reads about 0; a doubling of the indicator's signal reads 1
(for ΔG/R, G₀/R).

## At a glance

**What it is for.** dF_R expresses a fluorescence movie as the indicator's
change relative to its resting level F₀: ΔF/F₀, ΔG/R or ΔR/R₀, per pixel (a
movie of the same size) and per drawn region (one trace per region). It reads
dense movies, photon (SPC) data as photon counts, and scatter data.

**When to use it — and when not.** Use it to normalise a functional movie
before `Eventfinder`, `PeakDetect`, `PixelStimLogic` or `YTfit`. It does not
find events; that is `Eventfinder`'s job. On a bleaching movie, use
`baseline: arpls`, or run `Detrend` first and then a window. It refuses an item
without a TEMPORAL axis of more than one frame, `f_ch: -1` in any mode but
`dff`, `dgr` or `ratio` without a reference channel `r_ch` other than `f_ch`,
`output: traces` or `both` with no region in `rois`, and `background: roi`
without `bg_roi`.

**Choosing the parameters.** `mode` follows the indicator: `dff` for a
single-wavelength indicator, `dgr` for an indicator over a reference dye that
does not respond, `ratio` when both channels move. `background` follows the
recording: `none` for photon counts or corrected data, `dark` only when the
frames in `bg_frames` really were recorded dark, `roi` for an off-cell region,
`offset` for a camera's bias. `baseline` sets F₀: the default `robust` needs no
window; `window` (`f0_frames`) is exact when the marked frames are quiet;
`percentile` and `sliding` read low on noisy data. At low counts, sum a
neighbourhood first (`bin_radius`) or use region traces (`output`). *Using it*
below takes each in turn. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** `<name>_dFF0` (`_dFR` for ΔG/R, `_dRR0`
for the ratio): a movie in which a baseline frame reads about 0 and a doubling
reads 1 (ΔG/R: G₀/R). `output: traces` gives `_traces` in place of the movie
(`both`: beside it), with one region per X position.
`error: true` adds the companion `_err` with planes peak, noise, snr, z_peak, p
and F0. The note records the mode, background, F₀, the noise model and the
floor count. Two readings go wrong. A NaN inside the analysed region is a
denominator that failed the floor (`floor_z`): a dark pixel, not an absent
response. A silent pixel's snr grows with the movie's length, so compare snr
only between equal lengths; z_peak does not.

## Using it

**The signal.** Pick the mode and the channels. *Every channel* (ΔF/F₀ only) gives
each channel its own ΔF/F₀ with the channel axis kept. For ΔG/R, *R smooth* boxes R
over a few frames (R carries no signal, so this only removes its noise; MATLAB
used 10).

**The background** — what is subtracted from F (and R) first:

- **none** (the default) — photon counts, or data already corrected.
- **dark frames** — frames recorded dark (before the shutter opens): each pixel's
  own dark level, or one whole-image level per channel (the MATLAB behaviour).
- **a background region** — the mean of an off-cell region, per frame and per Z
  plane, subtracted from every pixel.
- **an offset** — a constant (a camera's bias).

⚠ dF_R 1.5.0 subtracted each pixel's frames 0–19 by default. On a recording
without dark frames that makes F₀ noise: a transient of 1 read **14.5** (measured).
Choose *dark frames* only when the frames really are dark.

**The resting level F₀.**

- **robust** (the default) — the mean of the frames within 2.5 σ of F₀, iterated
  from the median, σ from the noise model; no window to choose. Unbiased on silent
  data from 0.3 to 1000 counts per frame; with 15 % of the frames in a transient it
  reads 1–2 % high from 3 to 1000 counts per frame, the figure the operation's
  help gives, and about 4 % high at 1 count (at a few counts a transient's
  shoulders cannot be told from noise).
- **window** — the mean over quiet frames you mark (exact when the window is quiet).
- **percentile** / **sliding** — a low percentile of the trace (whole, or rolling).
  ⚠ On noisy data a low percentile sits ~1.4 σ *below* the resting level: F₀ −40 %
  at 10 counts per frame (every value ×1.7), −23 % at 30, −4 % at 1000; all NaN at 1.
- **arPLS** — a smooth curve under the transients, from the same core as Detrend:
  the one that **follows a bleach** (a 30 % bleach: peaks 0.99 / 0.97 / 0.97, where a
  fixed early window reads 0.89 / 0.73 / 0.58). Needs ≳ 10 counts per value (bin).
- **AsLS** — reads low on noisy data, like a percentile. **exp / biexp** — an
  exponential fitted to the whole trace, transients included (it rides above the
  resting level when they are many).

*Time* shows and records the windows and lengths as **frames** or **seconds**
(the time axis): a recording in seconds re-runs on another movie at the same times.

**Noise, floor, significance.** The noise model (photon counts for SPC; otherwise
estimated from the movie's frame-to-frame differences, photon counting recognised,
an analog detector's photon pulses counted as its noise, each pixel's own noise
where the pixels differ at one intensity — the note says which, since 2.0.3; or
your detector's gain / offset / read noise) drives the robust F₀, the **floor** —
the denominator must be 3 standard errors of its own estimate above 0, so a dark
pixel reads NaN instead of noise divided by noise — and **z_peak**.

**Neighbourhood.** Sum F (and R) over a small XY / Z / frame neighbourhood first:
the resolution is kept, the noise falls. A missing sample (NaN — an aligned
movie's uncovered band, a frame written missing) is left out of a neighbourhood
and of a region's sum, missing only where none was measured *(2.0.5)*. **`partial`**
says how a partly missing window reads: **scaled** (the default, Kai's ruling of
2026-11-02) — the measured samples' mean × the window's count, so a window on a
moving edge band keeps its level from frame to frame and ΔF/F₀ stays continuous
(it is a ratio to the window's own baseline; the noise grows where few samples
were measured, and the noise model counts the measured samples); **measured** —
the sum of the measured samples (the faithful count of Bin's and ROI Extract's
default), which reads lower at the frames the window is partly missing, its
background scaled to the measured share. In the dialog: *measured sum* beside
Bin XY. A missing frame of the background region takes its neighbours' level. Until 2.0.4 one missing sample made every
later x of its row and every later frame of its pixel NaN (the running sums).

**Output.** *map* — the per-pixel movie; *traces* — one trace per **selected region**
(the region's SUMMED signal with its own F₀: the ratio of the region's means, not
the mean of its pixels' ratios, which is biased at low counts); *both*. *Restrict*
also masks the map to the selected regions. **The companion** adds per pixel (and per
region): **peak** (max − median), **noise** (1.4826·MAD), **snr** = |peak|/noise as in
1.5.0, plus **z_peak** and **p** — the most extreme frame against the largest noise
frame expected in a trace that long — and **F0** (per pixel and frame for an
intensity). A silent pixel's snr grows with the movie's length (≈ 3 at 100 frames,
4 at 1600); its z_peak is ~N(0, 1) at any length (z > 3 ≈ 1 in 740). z_peak says
whether a pixel responded at all; finding the events is Eventfinder's job.

**The dialog** (the standard frame, 2.0.2). The parameters stand in two columns
— the signal, the neighbourhood (*Bin XY*, *Z*, *frames* in one row, *Lengths* µm | px
under it) and the output; the background, F₀ with *Time* (frames | seconds), the noise
and the floor — with the **picture** beside them: the movie, with the ROI tools and the
**Frame** slider (a line scan: x against time, no draw tools — a click on it is the
cursor, its ± bin a yellow band), the result after **Calculate**. Copy | Calculate | Apply | Cancel sit in the middle. Along the bottom,
the **trace**, live through the op's own code:

- **Trace: the cursor** (the default) — the pixel clicked in the picture or in the
  main viewer, ± the *bin* (the viewer's cursor bin: the two move together): its box
  summed and normalised as **one region with its own F₀**. That is the map's value at
  that pixel when *Neighbourhood bin XY* is the same bin and *Bin Z* is off (a test
  holds it to the last digit, for every background, F₀ and a frame bin).
- **Trace: the current region** — the current row of the table (a click on a row
  traces it).

*Plot* shows the value, the signal (per pixel) with its F₀, or the raw F (and R) per
pixel, with the dark window (orange) and the F₀ window (blue) shaded. A click or a
drag on the plot shows that frame in the picture (the Frame slider moves the plot's
marker); the standard trace tools sit beside it. To its right, the **result**: the
table traces the whole image and every region of the item — each row's F₀ per pixel,
peak, z_peak and p — and **its selected rows** (Ctrl / Shift for several) are the
traces Calculate and Apply output and the map's restriction; under it, what the
choices do (the plan, the noise model, the frames under the floor, what Apply
writes). Draw or move a region on the picture and the table and the plot follow.
The **dark window** and the **F₀ window** are range rows *(0.2.177; sliders until
then)*: the first and last frame (or their times, in *Time* seconds) and the width;
type them, or press the row's **P** and drag across the plot (the nearest frames are
taken; one P is down on it at a time). Lengths and the plot are in **seconds on a
calibrated item** (*Time* switches them, the plot rescaling with it). On a movie of
more than 4 M values the whole image is traced on **Calculate** only (at the parameters
it ran with); the cursor and the drawn regions stay live. **Apply** puts the result in
the tree. Recorded runs (2.0.x and 1.5.0) re-open with every setting.

**Tips.** Low counts: bin (a 5 × 5 neighbourhood makes 1 count per pixel 25) or use
traces of regions. A bleaching movie: arPLS, or Detrend first and then a window.
Voltage sensors that dim on depolarisation: *Response: negative* (the operation's `down`; or both) for z_peak — the
dialog says *positive / negative / both*, the finders' words, since increment 144.

<!-- examples:begin dF_R -->
## Worked examples on the template data kit: dF_R

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f04_events.fimas`, item `event_movie`** (release-like events at known times and sites: a 32 x 32 x 600 movie and a single-pixel trace (five isolated events, then a train of five at 20 Hz))

```json
{}
```

dF/F0 per pixel: the resting level is found without being told where it is; the largest event peaks near 1.2. It returns: the max = 1.2 (within 0.35); the median = 0 (within 0.03).

<!-- examples:end dF_R -->










<!-- parameters:begin dF_R -->
## Parameter reference: dF_R 2.0.5

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `background` | string | `"none"` | `none`, `dark`, `roi`, `offset` | What is subtracted from F (and R) first |
| `baseline` | string | `"robust"` | `robust`, `window`, `percentile`, `sliding`, `arpls`, `asls`, `exp`, `biexp` | How F0 is estimated |
| `baseline_lambda` | number | `100000.0` |  | arpls / asls: the smoothness λ |
| `baseline_pct` | number | `8.0` |  | percentile / sliding: the percentile |
| `baseline_win` | integer | `0` |  | sliding: the window in frames (0 = auto ≈ nf/8) |
| `baseline_win_seconds` | number | none |  | sliding: the window in seconds; overrides baseline_win |
| `bg_frames` | array of integer | `[0,19]` |  | background dark: the dark frames [lo, hi] |
| `bg_mode` | string | none | `per_pixel`, `global`, `none` | 1.5.0: per_pixel / global = background dark (pixel / global); read when background is absent |
| `bg_offset` | number | `0.0` |  | background offset: per pixel and frame |
| `bg_roi` | object | none |  | background roi: the region whose mean per frame is subtracted |
| `bg_seconds` | array of number | none |  | background dark: the dark window in the time axis unit (s); overrides bg_frames |
| `bin_frame` | integer | `0` |  | The neighbourhood half-width along T in frames |
| `bin_frame_seconds` | number | none |  | The neighbourhood half-width along T in seconds; overrides bin_frame |
| `bin_radius` | integer | `0` |  | Sum over a (2r+1)² XY neighbourhood first, full resolution kept |
| `bin_x` | integer | `0` |  | The neighbourhood half-width along X (overrides bin_radius) |
| `bin_y` | integer | `0` |  | The neighbourhood half-width along Y (overrides bin_radius) |
| `bin_z` | integer | `0` |  | The neighbourhood half-width along Z |
| `column` | integer | `-2` |  | The inner axis: -2 auto (a decay summed, a result's plane 0), -1 sum, ≥ 0 that plane |
| `dark_scope` | string | `"pixel"` | `pixel`, `global` | background dark: each pixel's own dark level, or one whole-image level per channel |
| `dgr_form` | string | `"classic"` | `classic`, `ratio` | ΔG/R as (G − G0)/R (MATLAB) or G/R − (G/R)0 (unchanged by a drift common to G and R) |
| `error` | boolean | `false` |  | Also output the companion: peak, noise, snr, z_peak, p, F0 |
| `f0_frames` | array of integer | `[20,100]` |  | baseline window: the frames [lo, hi] |
| `f0_seconds` | array of number | none |  | baseline window: the window in seconds; overrides f0_frames |
| `f_ch` | integer | `0` |  | The functional channel (0-based); -1 = every channel (dff) |
| `floor_z` | number | `3.0` |  | The denominator must exceed this many standard errors of its estimate (0 = off) |
| `gain` | number | `1.0` |  | noise manual: data units per photon |
| `min_f0` | number | `0.0` |  | A floor on the denominator (F0, or R for dgr): at or below → NaN (0 = off) |
| `mode` | string | `"dff"` | `dff`, `dgr`, `ratio` | dff: (F − F0)/F0; dgr: ΔG/R of f_ch over r_ch; ratio: ΔR/R0 of the ratio f_ch / r_ch |
| `noise` | string | `"auto"` | `auto`, `estimate`, `poisson`, `manual` | The noise model (robust F0, the floor, z_peak) |
| `offset` | number | `0.0` |  | noise manual: the detector offset (data units) |
| `output` | string | `"map"` | `map`, `traces`, `both` | The per-pixel movie, one trace per region of `rois`, or both |
| `partial` | string | `"scaled"` | `scaled`, `measured` | A neighbourhood or region with missing samples (NaN: an aligned movie's uncovered band): scaled = the measured samples' mean x the window's count (dF/F0 is a ratio to the window's own baseline - the default keeps it continuous), measured = the sum of the measured samples (the window reads lower where samples are missing) |
| `polarity` | string | `"up"` | `up`, `down`, `both` | The direction z_peak looks for a response in: up (an increase; the dialog's positive), down (a decrease; negative), both |
| `r_ch` | integer | `-1` |  | The reference channel (dgr) or the ratio's denominator (ratio) |
| `r_smooth_T` | integer | `1` |  | dgr: box length on R in frames (1 = off) |
| `r_smooth_seconds` | number | none |  | dgr: box length on R in seconds; overrides r_smooth_T |
| `read_noise` | number | `0.0` |  | noise manual: the read-noise SD (data units) |
| `restrict` | boolean | `true` |  | Whether `rois` also restrict the map (outside → NaN) |
| `robust_k` | number | `2.5` |  | robust: frames within this many σ of the noise are averaged |
| `rois` | array | none |  | Regions: the map's restriction and the traces' regions |
<!-- parameters:end dF_R -->

<!-- speed:begin dF_R -->
## Speed and threads

**Uses every compute thread** — each pixel's F0 and ΔF/F0 are its own, and the pixels are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: ΔF/F0 of every pixel of a 512 × 512 × 400 movie: 7.42 s on one thread, 1.11 s on 14 (6.7×). On a workstation with 16 cores (32 hardware threads): 5.14 s on one thread, 0.58 s on 32 (8.8×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end dF_R -->

## Design & implementation

*(rough-built 2026-06-05; bg_mode 06-08; FLIM sum + finish_op + perf 1.3.0 06-17;
bins + none + min_f0 + ROI + error + arPLS 1.5.0 06-18; **2.0.0 2026-09-28, §3.6
increment 54**; 2.0.1 increment 86; **2.0.2 2026-10-24, Stage 4 increment 132** — the
dialog on the standard frame, the operation's results unchanged; **2.0.3 2026-10-25,
Stage 4 increment 139** — the shared noise model; **2.0.4 2026-10-28, Stage 4 increment 144** — the
result says what its values are; **2.0.5 2026-11-02, Stage 4 increment 149b** — a missing sample left out of the windows (a missing count beside each running sum: the sum of the measured samples, NaN only where none was), the region traces and the background region; `partial` — a partly missing window scaled (the measured mean × its count, the default) or the measured sum (its background scaled to the measured share); the F0 standard error over the measured frames; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting))*

**144 (2026-10-28, 2.0.4): the result's value label** (the combined test's R1 and F1). Every
output names its values: `value_label` ΔF/F0, ΔG/R or ΔR/R0 by `mode`, `value_unit` "ratio"
(the `_err` companion stays unnamed: its planes are different quantities). A finder run on the result then labels its trace *ΔF/F0 (ratio)*
and writes its table's amplitude, F0, height and area in "ratio" (it said "F" and "counts").
The numbers do not move.

**139 (2026-10-25): the shared noise model** (`core/include/fimas/math/entropy.h`,
`fit_noise`, `estimate_temporal_noise`; Kai's combined test, D1 and D3). Two
things the one-law estimate got wrong on real data. *An analog detector's photon
pulses are its noise.* On a PMT channel one photon is a large step on a small
electronic noise, at a few hundredths of a photon a sample; the clip that rejects
glitches (a χ²₁ 0.999 cut, iterated) put its cut under one photon's step in the
dim bins and dropped the whole pulse population at once, so the variance read the
electronic noise alone: on Kai's DF0163 line the UR channel's law was
5.48·I − 647 (σ ≈ 3) where each pixel's own variance follows 72·I − 8 254
(σ 17–28), and every photon was a 5σ "glitch" (217 397 of them, 8 % of the
samples). Now two measures decide, bin by bin. The share of the variance samples
beyond the final cut: Gaussian and Poisson noise leave about 0.1 % there, a frame
of glitches in a thousand 0.2 %, a PMT bin 3–15 %; the bar is 0.3 %
(`NoiseModel::kHeavyTailShare`). And whether that excess is white: a photon pulse
adds as much to the differences two frames apart as to consecutive ones, a
transient (a rise and a decay over frames) about twice as much (`tail_is_white`:
the lag-2 excess over the clipped mean within 1.2× the lag-1 one; six 10σ events
at a fifth of the pixels read 1.9, a PMT twin 0.98–1.02). With both, the tail is
the noise and the bin's variance is the plain mean; a transient keeps the clip.
Before that, the frame steps where the pixels jump together — a flash, a dropout,
a stimulus artefact — are left out (photon pulses are independent between pixels,
so their share beyond the clip changes only as the light does, over many steps; a
step 6 SD and twice above the share of its neighbours, 2–6 steps either side
(at least the movie's share), in a run of at most eight, is not noise: four 30σ
flash frames in 2 000 would have read the variance 2.8×; a response that raises
the pulse rate over 50 frames is not cut; every bin is examined, photon counts
under 20 with their plain mean's cut), and the note counts them. A movie with
fewer than 20 pixels in a step, or flashes in more than about a tenth of the
frames, gets no such protection. Bins of no variance at all (pixels that never
change: a reconstruction's empty corners, a saturated pixel) are left out of the
law's fit: their weight pinned the law through 0. Nor is a slope a law over an
intensity range no wider than the pixels' means spread by their own noise (4.1 SD
of the noisiest bin's mean): the samples are sorted by those means, so the noisiest
pixels fill both ends of the range (pixels of two noises at one level read a slope
of 3–7 over 0.7 counts, the law's zero 1–2 counts under the data, and dF_R's
z_peak −38 and −4 where the transform clamped every frame below it; Kai's MSVC
build drew such a scene for `DFR.PixelsOfDifferentNoiseShareOneZ`, now run on four
seeds). What cannot be told from a photon
pulse is a one-sample glitch, or a transient that decays within a frame: above the
share they are counted as noise (isolated 20σ glitches at 0.2 % of the samples:
the variance 1.8×; at 0.5 %, 2.9×). A movie's frame differences only: in one
image's neighbour residual the tail is the image's edges. The intensity a
difference is sorted by leaves out the lag-2 partner's frame now, as it left out
the pair's own (a pulse there moved its sample into a brighter bin: the two lags
differed 0.8–1.3× bin by bin), on a movie of 8 frames or more; the lag-2 partner
is the next finite frame, so a movie with frames missing keeps the test. The note
says so, and gives the law's zero where the law has a slope (an analog offset's
estimate: 129 on the UG channel, 112 on UR — whose pixels span two counts of
intensity: a sample of the first 304 pixels of the line, as the regular stride
and the cap took it, spanned one, and the law came out a constant). *One law for every pixel does not always hold.* A
spiral reconstruction's pixels average different numbers of samples (DF0163's:
0–4.3× around the law at one intensity). Each pixel's own frame-difference
variance is measured (`pixel_noise`, `pixel_variance`: the plain mean where its
own tail is heavy and white, the clipped mean otherwise, and where its differences
grow with the lag — its own signal, a drift — the lag-weighted (4 q₁ − q₂) / 3
when lower, which cancels a linear drift) and taken as a factor on the law at its mean, the law floored at the
smallest bin's variance (a dark pixel at the law's zero gets a factor on its own
noise, not on ~0). The factors are kept when their spread (the 10–90 % range of
their log over 2.563) is over 0.15 and over three times what their own estimates'
error explains (`pixel_factors_of`) — decided on the pixels the law was sampled
from — spread over the image in the order k·G mod n, G near n/φ and coprime with
it, so a pattern of the pixels (every 4th one, a two-ADC camera's odd columns) is
seen as a regular stride would not — so a movie where one law holds is read once;
only then is every pixel read again (`attach_pixel_factors`). What reads a factor
reads it on the same floored law (`NoiseModel::law_sum`). The note says "ONE LAW DOES NOT HOLD" and how far
it spreads. A SUM's factor is Σ factor·law / Σ law over its pixels
(`NoiseModel::factor_add`): its variance is the sum of theirs. A pixel's own
signal raises its own estimate (events in a third of its frames: 1.1–1.2×), so
the factors are only kept where the pixels' noise spreads beyond the law. Tests:
`Entropy.AnAnalogDetectorsPhotonPulsesAreTheNoise` (a PMT twin: the 137 estimate
read 14 for a true 265; Gaussian, a camera, photon counts at 30 and a scaled
Poisson stay clipped), `Entropy.TransientsAreNotAHeavyTail`,
`Entropy.FlashFramesAreLeftOutOfTheNoise`, `Entropy.TheFlashRuleCutsFlashesNotResponses`,
`Entropy.ConstantPixelsAreNotNoise`, `Entropy.TheSampleSeesAPatternOfThePixels`,
`Entropy.TheWhitenessWithFramesMissing`,
`Entropy.ADimAnalogDetectorsLawHoldsOverItsRange` (0.002–0.2 photons a sample),
`Entropy.PerPixelFactorsWhereOneLawDoesNotHold`, `Entropy.ASumsFactorIsWeightedByTheLaw`.
In dF_R an element's factor (its bin's sum, `box_factor`, or its region's) scales
what reads the model: the noise floor, the robust F0's clip and the z_peak's
Anscombe law — on a PMT channel they now see the pulses' variance where they saw
the electronic noise alone (the SNR is the output's own: |peak| over the MAD, not
the model's). `DFR.PixelsOfDifferentNoiseShareOneZ` (a quarter of the pixels 3× the
σ: with one law the noisy pixels' z_peak median 5.2 and the quiet ones' −3.9; now
both a silent pixel's).

**Layout.** `core/include/fimas/ops/dfr.h` + `core/src/ops/dfr.cpp` — the engine,
shared by the op and the dialog's live table (one core: the dialog's number is the
op's): `parse(json)` → `Params` (2.0.0 keys and 1.5.0's), `resolve(Params, dims)` →
`Plan` (frames from frames or seconds via `stim::time_base_of`, the channels, the
inner axis), `compute(src, Params, Plan, counts, reporter, details, models)` →
`Output` {map, map_err, traces, traces_err, the noise models, counts, per-region
`Detail`}. The plugin (`dfr_operation_plugin.cpp`) is the schema, the help, the note.

**Sources.** ND through a reader (a decay summed, a result's PARAMETER plane
picked — `column`); **SPC through `spc_counts_grid`** (the photon counts per
(x, y, z, T, c), the frame counter decoded with `spc_split_frame`); a scatter table
on its default grid. 1.5.0's SPC path read the raw frame counter as the frame: with
2 Z planes plane 1 was empty and plane 0 read −0.47 for +1 (measured). Now SPC ==
the ND counts grid of the same photons, bit for bit (on the same noise model: SPC
is photon counts, an ND copy is estimated unless `noise: poisson`).

**The element.** A pixel's (binned) sum or a region's sum over its pixels:
background (none / its own dark mean / the global dark level × the samples summed /
the background region's per-frame per-plane mean × the pixels summed / the offset ×
the samples) → the signal S (F; F/R for the ratio and ΔG/R-ratio forms; R boxed for
ΔG/R) → F₀ of S → the value, with the floor → the companion. Binning is a row
gather: the (y, z) window summed per row, a running sum along x, a prefix along T.
Parallel over rows (and regions) with a reporter, bit-for-bit the serial result.

**The noise model** (`math/entropy`, 53): σ²(I) = gain·I + var0 per raw sample;
a sum of n samples: gain·ΣI + n·var0. Estimated from sampled pixels' frame-to-frame
differences (`add_temporal_line`, `fit_noise`), photon counting snapped; SPC =
Poisson; manual = the detector's calibration. The dialog reuses the op's estimate
(`Models`) while its inputs hold.

**Robust F₀.** From the median (the mean if the median is degenerate), iterate the
mean of the frames within k·σ(F₀) (symmetric: either polarity). For photon counts
under 50 per value the clip cuts the skewed Poisson tail unevenly, so the kept mean
is corrected for the truncation — E[X | a ≤ X ≤ b] = λ·P(a−1 ≤ X ≤ b−1)/P(a ≤ X ≤ b),
solved for λ (without it: −23 % at 0.3 counts, −6 % at 1; NumPy, 1500 traces).

**The floor.** Where the denominator (F₀ for ΔF/F₀ and ΔR/R₀; R for ΔG/R) is not
`floor_z` (3) standard errors of its own estimate above 0 → NaN: SE² = σ²(F₀)/n_base
(+ the dark level's variance / the dark frames, when each element measured its
own), n_base = the frames averaged (robust: kept; window: its length; sliding: its
window; arPLS / AsLS: the smoother's span ≈ 2·λ^¼). `min_f0` is a user floor on top.
1.5.0's arPLS at one count divided by ~0 (values of 10¹²); now none above 10³.

**z_peak.** Per frame the upper (lower) tail of the value under the noise at F₀(t);
the most extreme frame's tail p_min → p = 1 − (1 − p_min)^n_eff (Šidák; n_eff = the
finite frames ÷ (2·bin_frame + 1); ×2 for both directions) → z = Φ⁻¹(1 − p), signed by
the direction. Photon counts (ΔF/F₀ on a Poisson model): the exact mid-p Poisson tail
(`entropy::poisson_tail`) of the raw count at F₀(t) + background, over the 4 largest
candidates. A detector with a signal-dependent variance: the tail after the
generalised Anscombe transform, its mean corrected to second order (a Gaussian tail
read a silent camera pixel +0.3 … +0.6 — the counts' skew). Otherwise Gaussian
(σ of the value by the delta method for ratios).

**Outputs.** `<name>_dFF0` (`_dFR` ΔG/R, `_dRR0` ratio): X, Y, [Z], T, [C every
channel]; `_err`: X, Y, [Z], [C], PARAMETER {peak, noise, snr, z_peak, p, F0};
`_traces`: X = region (unit index — the tXT convention, so per-element analysers run
per region), [Z], T, [C]; `_traces_err`: X = region, [Z], [C], PARAMETER. The note
says the mode, background, F₀, the noise model, the floor count, the regions with
their pixel counts, the photons, and how 1.5.0 keys were read. The analyser pane
gained a Frame slider and a Channel picker for movie / multi-channel results
(`AnalyserPane::frame_slider`, `EmbeddedImageView::set_fixed_index`).

**Measured through the op** (12 seeds, 16 × 16 px, 200 frames, a transient of 1 at
frame 100 with τ 10 frames unless stated):

| scenario | 1.5.0 | 2.0.0 |
|---|---|---|
| the defaults, λ 30, no dark frames | peak 14.5, noise SD 25.8 | 0.96, SD 0.177 (theory 0.183) |
| robust F₀ vs counts (quiet frames; peak) | percentile: +0.68 / 2.36 at λ 10, NaN at 1 | −0.04 / 0.91 at λ 1 · −0.03 / 0.93 at 10 · −0.02 / 0.96 at 30 · −0.004 / 0.99 at 1000 |
| silent counts λ 0.3 … 1000 (mean ΔF/F) | — | 0 within ±0.01 (the truncation correction) |
| dark frames 0–19 (offset 100, read 5), λ 30 | 0.98 (percentile: 13.3) | dark pixel / global / offset 0.95; window 0.98 |
| a 30 % bleach, three transients | window 0.89 / 0.73 / 0.58 | arPLS 0.99 / 0.97 / 0.97 (late quiet 0.00); exp 0.86 / 0.84 / 0.82 |
| ΔG/R, G 30 over R 60 (truth 0.5) | 0.51 | classic 0.50, ratio 0.51 |
| a 30 % drift common to G and R: late quiet frames | −0.15 | classic −0.11, ratio −0.004 |
| FRET-like (R −25 % as G doubles): ratio change 1.667 | 0.69 | ratio mode 1.66 |
| SPC 2 Z × 2 C (truth 1 / 2 with a window) | −0.47 / plane 1 empty | = the ND counts grid, bit for bit |
| silent pixels: z_peak median / fraction > 3 (counts, λ 10; 100 / 400 / 1600 frames) | snr 2.97 / 3.37 / 4.05 | −0.01 / −0.09 / −0.11; ≤ 0.002 |
| responders A 1 at λ 100 | — | z 8.4 |
| a camera, the model estimated on a flat field | — | z median +0.2 … +0.6 (a flat field gives no slope for the skew; with a range of intensities the transform applies) |
| 128² × 400 frames, serial | window 0.34 s, arPLS 2.1 s | window 0.30 s, robust 0.49 s, + companion 0.68 s, arPLS 2.3 s |

Offscreen dialog: a region's live row (F₀ 20.07, peak 0.984, z 38.0) equals
Calculate's `_traces_err`; a round trip through `load_params` is identical (with
seconds and a background region); a 1.5.0 ΔF/R recording opens as ΔG/R classic,
dark frames per pixel, window; the Frame slider shows the responding cell at
frame 60.

**Tests** (`tests/core/test_dfr.cpp`, 36): 1.5.0's 15 on noise-free fixtures (their
background default named, the small fixtures with the floor off) and 19 for 2.0.0
on Poisson movies over seed populations: the defaults on a normal recording; robust
unbiased on silent counts 0.3 … 1000; the percentile's bias; a bleach (arPLS vs a
window); ΔG/R classic vs ratio under a common drift; the ratio mode = ΔF/F₀ of the
channel ratio bit for bit; SPC == ND with Z × C; z_peak calibrated (and SNR's length
dependence); a camera offset; the dark-frame backgrounds; a background region
(exact); region traces = ΔF/F₀ of the region's sum (exact); seconds = frames; every
channel; the floor (dark pixels NaN, no arPLS blow-up at one count); a result's
planes picked; parallel == serial; 1.5.0 keys; help `###` per schema property;
(increment 88) a region drawn on x against T left out of the regions, and
said in the note; and (132) the box of a bin r about a pixel, traced as a region,
equal to the map's value there with `bin_radius` r — the dialog's cursor trace — for
the backgrounds, a window, a frame bin and ΔG/R, at a corner and in the middle.

**The dialog (2.0.2).** `tools/fimas_viewer/src/dfr_dialog.{h,cpp}` on the standard
frame (as Detrend, Filter, Shading): the shared `TraceRow` (the cursor | the current
region; along t only), `wire_trace_cursor` (the viewer's cursor and bin, or a click on
the picture), `wire_plot_scrub` (none on a line scan, whose picture is the whole of
T), `wire_pane` (a region moved updates the table), `TraceControls`, a
`ReadoutPanel`. The table is computed through `ops::dfr::compute` with `output:
traces` over its rows (each row's region tagged so the engine's kept regions map back
to their rows) and cached by the parameters and the regions; the cursor's box is a
second call on one region, so a cursor move reads the box's pixels (and, with one dark
level per channel, the dark frames; with every channel, each channel's box — the engine
computes them all). The caches are keyed by the input's data as it stands (its array and
modified time: an edit in place renews them). The noise estimate is the op's, reused
while its inputs hold. Over `lazy_preview_values()` the whole-image row waits for
Calculate, and is traced after it (on the GUI thread: about 0.5 s at 52 M values).
A line scan's picture is a `KymographView` (clickable since 132; `set_band` marks the
cursor's box); `AnalyserPane::set_result_view_on(false)` sends a movie's pictures to
the canvas again after a line scan (Detrend too).

**MATLAB lineage.** `op_dF_R.m` ("dG/R"): one global background per channel over a
T window, F₀ the mean over a T window, R binned 10 frames, (G − G₀)/R or F/F₀ − 1;
`dF_Ffunc.m` / `dF_Rfunc.m`: a background from background pixels (the `roi`
background here).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
