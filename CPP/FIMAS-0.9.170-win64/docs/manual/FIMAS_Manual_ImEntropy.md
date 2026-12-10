# Image entropy (ImEntropy)

*Operation `ImEntropy` 2.0.2. Since 2.0.0 (§3.6 increment 53, 2026-09-27) the
entropy is measured in units of the NOISE and reported as its excess over a
uniform region of the same brightness — 0 for pure noise at any count level.
The 1.8.0 methods stay as choices.*

**What it does.** Measures how much information the measured values carry, as a
Shannon entropy, for two kinds of question (both are one machine — you pick the
*sample* axes):

- **Within the frame** — the samples are the pixels of a window around each
  pixel (a **texture / heterogeneity map**: edges, puncta, filaments, clustered
  or aggregated signal read high, a uniform region reads 0), or of a whole
  region (**one value per region**, to compare cells or conditions). 2-D, or 3-D
  voxels through a stack.
- **Across time** — the samples are one pixel's values over the frames (the
  whole movie, or a sliding window of frames): a flat pixel reads 0, a pixel with
  transients reads above it.

Also available: the entropy of each pixel's **decay** (FLIM), and any set of
sample axes you choose.

## At a glance

**What it is for.** *What it does* above gives it in full: a Shannon entropy of
the measured values, as a texture map within the frame, one value per region, or
each pixel across time. It takes dense images, photon data (as photon counts)
and point tables (on their binned grid).

**When to use it — and when not.** Use it to find or compare structure (edges,
puncta, clustered signal, pixels with transients) against what noise alone would
give. For a fit-free lifetime map use `Phasor` or `NTC`: the decay entropy is
biased low by the photon count. When only the fast changes across time matter,
run `Detrend` first; slow drift and bleaching are information across time too.
An empty point table is refused, as is a request with no axis to take the
samples over and an item with no axis of more than one element (or no image,
photon or point data), each with the reason. Only an input item that is not
found gives no result and no reason.

**Choosing the parameters.** `axes` sets the question: `["x","y"]` with a
`window` for a map within the frame, `["frame"]` for each pixel across time,
`["tcspc"]` with `method: distribution` for a decay. Left out, a movie is read
across time and a single image within the frame (radius 2, except for
`distribution`); a `window` above 0 or a `radius_um` without `axes` maps within
the frame. `window` is the radius in
pixels: 2 gives a 5 × 5 window, 3 × 3 has little room, and `0` takes the whole
axis, which with `rois` gives one value per region. Given `axes` and no
`window`, the whole axis is taken (one value, as in 1.8.0). Leave `noise` at `auto` for photon counts and for
movies; for a detector of known gain, offset and read noise, set `noise: manual`
and give `gain`, `offset` and `read_noise`. The rest are in the *Parameter
reference* below.

**What you get, and how to read it.** One item named `<input>_entropy`. For
`structure` it has the planes `H_excess`, `H`, `H_noise`, `z` and `mean`, read
as in *How to read it* below; the other methods give one plane, `Entropy`.
Values are in nats unless `base` is `bit`. The note states what was measured,
the noise model found, the number of cells and how many are NaN; for `structure`
it warns when no sample set holds 25 samples. Two readings go wrong. `H_excess`
grows as structure becomes resolvable above the shot noise, so compare regions
measured at similar counts, or compare `z`. On a single image the noise is
estimated from the residual about the neighbour mean, where fine texture can
pass for noise; the excess then reads low, never high.

## In detail

**How to read it (the structure method, the default).** The values are put in
units of their noise — photon counts are Poisson; anything else gets a noise
model **estimated from the data** (or your detector's gain / offset / read noise)
— and binned at a fixed width (1 σ). The result is compared with what a
**uniform** region of the same mean brightness would give for the same number of
samples:

| plane | meaning |
|---|---|
| `H_excess` | H − H_noise: **0 = no structure above the noise**; the more structure, the higher |
| `H` | the entropy of the samples' histogram (nats, or bits) |
| `H_noise` | what a uniform region of the same brightness gives for the same number of samples |
| `z` | H_excess / its SD under noise alone: \|z\| > 3 = structure |
| `mean` | the samples' mean (data units) |

Why: the classic gray-level entropy (still available as `levels`) reads mostly
the photon count — a uniform region 1.27 nats at 1 count per pixel and 3.97 at
1000 (a 9 × 9 window) — and a region's value changes when a bright object
appears elsewhere in the image (1.9 → 0.7 for the same flat region, measured).
The structure method reads the same flat region −0.01…+0.02 at every count level
from 0.3 to 1000 and +0.02 beside the bright object.

**What the numbers look like** (measured, 64 × 64, 12 seeds, a 5 × 5 window):

| texture | H_excess |
|---|---|
| uniform, any brightness (photon counts or a camera) | −0.01 … +0.02 (the mean over seeds; one seed ±0.07) |
| a 3:1 step edge at 10 / 30 / 1000 counts | 0.48 / 0.60 / 0.59 |
| a blob's flank (peak 2λ on 0.1λ) at 30 / 100 / 1000 counts | 0.45 / 0.80 / 1.46 |
| across time: a pixel doubled for 10 of 100 frames, ≥ 30 counts / frame | 0.29 (z ≈ 4); a flat pixel 0.00 |
| a whole 64 × 64 region with a 3:1 step, 10 / 100 counts | 0.54 / 0.69 (z ≈ 50 / 62) |

Structure reads MORE as it becomes resolvable above the shot noise (the blob's
flank rises with the counts) — H_excess is the information above the noise, not
a property of the object alone. Compare regions measured at similar counts, or
compare z.

**The dialog.** *What to measure*: a map within the frame, one value per region,
each pixel across time (whole movie or a sliding window), the decay, or custom
axes (tick the sample axes; every other axis is kept, summed or picked — a
result's parameter planes are picked by default, summed only when asked). *Window*: the radius (µm or px
by the dialog's **µm | px** switch, 0.2.188 — `radius_um` or `window`, the value
converted; 2 px = 5 × 5), the frames, the edges. *Measure*: the method, the noise model,
the bin. On the right, **every region of the item as one value, live**, through
the op's own code (the table), and the selected region's histogram in noise
units with a uniform region's drawn over it — wider than the overlay means
structure. The selected region is also what Calculate / Apply compute over.
Calculate shows the map below; pick its plane (H_excess, z …) in the pane.

**Tips.**
- 3 × 3 windows have little room (ln 9 = 2.2); 5 × 5 or 9 × 9 read better.
- On a movie the noise model comes from frame-to-frame differences (the best
  estimate); on a single image from the residual from the neighbour mean, where
  fine texture can pass for noise (the excess then reads low, never high).
- Slow drift or bleaching over a movie is information across time too: Detrend
  first if only the fast changes matter.
- For a fit-free lifetime map use Phasor / NTC: the decay entropy is ≈ ln(mean
  delay) + const and is biased low by the photon count (see below).

<!-- examples:begin ImEntropy -->
## Worked examples on the template data kit: ImEntropy

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f20_images.fimas`, item `shifted_frames`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

A chain, each step on the first output of the one before:

1. `Align` `{}`
2. `ImEntropy` `{"method":"levels"}`

and the aligned movie is as ordered as one frame of it. It returns: the number of items it gives = 1.

<!-- examples:end ImEntropy -->










<!-- parameters:begin ImEntropy -->
## Parameter reference: ImEntropy 2.0.3

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `axes` | array of string | none |  | The sample axes: x, y, z, frame, channel, tcspc. Default: a movie → frame (across time); otherwise x,y(,z) (within the frame); distribution: the decay, else frame |
| `base` | string | `"nat"` | `nat`, `bit` | Entropy in nats or bits |
| `bg_threshold` | number | `0` |  | A sample set whose sum is below this is NaN (0 = off) |
| `bin_sigma` | number | `1` |  | structure: the bin width in units of the noise SD |
| `channel` | any | none |  | keep \| sum \| <index> for the channels when they are not a sample axis |
| `column` | integer | `-2` |  | The inner axis when it is not a sample axis: -2 auto (a result's plane 0, a decay summed), -1 sum, >= 0 that plane / bin |
| `edge` | string | `"shrink"` | `shrink`, `mirror` | Window at the border: shrink (fewer samples) or mirror (reflected, full size) |
| `frame` | any | none |  | keep \| sum \| <index> for the frames when they are not a sample axis |
| `gain` | number | `1` |  | noise=manual: data units per photon |
| `levels` | integer | `256` |  | levels: the number of gray levels |
| `method` | string | `"structure"` | `structure`, `levels`, `distribution`, `gamma` | structure = the histogram in noise units and its excess over noise; levels = classic gray levels over a global range; distribution = values as probabilities (a decay); gamma = a fitted Gamma's differential entropy |
| `miller_madow` | boolean | `false` |  | levels / distribution: add the plug-in bias (occupied − 1)/(2N) |
| `noise` | string | `"auto"` | `auto`, `estimate`, `poisson`, `manual` | structure: the noise model. auto = photon counts for SPC, else estimated from the data (photon counting recognised); estimate; poisson = the values are photon counts; manual = gain / offset / read_noise |
| `normalize` | boolean | `false` |  | levels / distribution: divide by ln(categories) → [0,1] |
| `offset` | number | `0` |  | noise=manual: the value at zero light |
| `radius_um` | number | `0` |  | Physical radius (µm) on x / y / z, converted per axis from the steps (overrides window) |
| `range` | array of number | none |  | levels: [lo, hi] of the gray levels (default the data's min..max) |
| `read_noise` | number | `0` |  | noise=manual: the read-noise SD (data units) |
| `rebin` | integer | `1` |  | distribution: pool N adjacent categories |
| `rois` | array | none |  | Restrict the cells and the samples to these ROIs (XY) |
| `tcspc` | any | none |  | 1.8.0: sum \| <index> for the decay (column replaces it) |
| `window` | integer | `-1` |  | Radius (px) of the window on x / y / z sample axes; 0 = the whole axis (one value); -1 = auto (2 for a spatial map, else 0) |
| `window_t` | integer | `-1` |  | Radius (frames) of the window when frame is a sample axis; 0 = the whole movie; -1 = auto |
| `x` | any | none |  | keep \| sum \| <index> for X when it is not a sample axis |
| `y` | any | none |  | keep \| sum \| <index> for Y when it is not a sample axis |
| `z` | any | none |  | keep \| sum \| <index> for Z when it is not a sample axis |
<!-- parameters:end ImEntropy -->

<!-- speed:begin ImEntropy -->
## Speed and threads

**Uses the threads for part of its work** — the windows' entropies are shared among the threads; gathering the values and binning them run on one core, and on a large movie that is most of the time.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: the levels method on a 512 × 512 × 100 movie: 1.33 s on one thread, 1.27 s on 14. On a workstation with 16 cores (32 hardware threads): 1.04 s on one thread, 0.95 s on 32.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end ImEntropy -->

## Design & implementation

*(hardened 2026-06-05; rebin + ROI 2026-06-08; event-native SPC v1.3.0; user-selectable axes + levels + keep/sum/pick v1.4.0; neighbourhood "entropyfilt" v1.5.0; n-D voxel window + progress/cancel v1.6.0; integral fast path + anisotropic/physical radius + mirror/NaN v1.7.0; gamma method + levels sliding-histogram 2026-06-17 v1.8.0; GUI done; **2.0.0 2026-09-27 (§3.6 increment 53): the structure method — the histogram in noise units and its excess over a uniform region, the noise model given or estimated from the data (core math/entropy); within the frame / across time as sample axes reduced or slid; `column` for a result's planes; SPC through the photon columns with every Z plane and channel; signed data; the engine shared with the dialog (ops/imentropy); the dialog on the §8 frame**; 2.0.3 2026-10-25 (Stage 4 increment 139): a movie's noise estimate takes an analog detector's photon pulses as noise where the variance samples' tail says so (the shared noise model, `core/include/fimas/math/entropy.h`: bin by bin, more than 0.3 % of the samples beyond the glitch clip — Gaussian and Poisson noise leave 0.1 % — and that excess white, as much two frames apart as one, and the bin's variance is the plain mean; the frame steps where most pixels jump at once - a flash, a dropout - left out first; a difference sorted by an intensity that leaves out its lag-2 partner's frame too); an image's estimate is unchanged; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting))*

**Purpose (Kai, 2026-09-27).** "One function is information within the frame and
the other is across time." The MATLAB `op_imEntropy.m` is a 5-line stub of the
Gamma differential entropy (`S=k+log(theta)+log(gamma(k))+(1-k)+psi(k);` — the
`+psi` a typo for `*psi`), never wired; 1.8.0 was a generic entropy engine whose
readings were photon-count meters (below).

**What 1.8.0 read (the 53 survey, through the op, 12 seeds).** A flat Poisson
field, gray levels: 1.07 / 1.77 / 2.04 / 2.20 (3 × 3) and 1.27 / 2.46 / 3.37 /
3.97 (9 × 9) at λ 1 / 10 / 100 / 1000; the same flat region 1.92 alone and 0.68
beside a bright spot (the global range); gamma ≈ ½ ln(2πeλ); the distribution
method near-blind to texture (2.181 for 20 % noise vs 2.197 flat); the per-pixel
temporal entropy moved 0.01–0.03 nats for a 2× transient in 10 % of frames; the
decay entropy of 100 photons of a 4 ns decay 4.22 against 5.22 (a 2 ns decay at
10⁴ photons reads 4.69). Defects: the default SPC path read the photon frame
counter as the frame (every Z > 0 plane dropped) and ignored the channel column
(channel 1's photons in channel 0); a result's parameter planes summed; a signed
map all NaN (the threshold on the window's SUM, default 10).

**The structure method (core `math/entropy`).**
1. *The noise model* σ²(I) = gain·I + var0. SPC: photon counts (Poisson). ND,
   `noise: auto`: estimated from the gathered values — per consecutive frame
   pair q = (v[f+1] − v[f])²/2 against the mean of the OTHER frames (a movie), or
   q = r²/1.25 with r the residual from the 4-neighbour mean against the mean of
   the ring around them (the 5 × 5 box less the 3 × 3 centre) — independent
   local means, because a mean that includes the pixels of q biases the bins it
   sorts q into (measured: Fano factors 5 … 0.5 across the bins of a flat field
   at 0.3 counts); 24 intensity-quantile bins, in each a clipped mean of q (a χ²₁
   0.999 cut, iterated, corrected 1/0.9883 — off for integer data under 20 counts,
   whose Poisson tail is far heavier than χ²₁); a weighted straight line (weights
   n/var²); a slope that moves the variance by under 20 % over the range → a
   constant variance. Integer data whose POOLED variance equals the pooled mean
   within 15 % are photon counts: the exact Poisson reference (the slope at a few
   counts is diluted by the noisy local means, 0.82 at λ 3 over 20 frames — the
   pooled Fano factor is not). `manual`: gain, offset, read noise →
   var0 = read² − gain·offset. Per channel when the channels are kept.
2. *The transform*: Anscombe 2√(I + 3/8) for counts, the generalised Anscombe
   (2/g)·√(g·I + 3g²/8 + var0) otherwise (I/√var0 when g = 0): unit noise. Bins
   of `bin_sigma` σ on floor(T(v)/h) — a fixed grid, nothing else in the image
   enters.
3. *The reference*: the exact expected plug-in entropy of n draws from the
   binned noise distribution, Σ_b Σ_j Binom(j; n, p_b)·(−(j/n) ln(j/n)) (each
   bin's sum over ±10 SD of its binomial; Miller–Madow above n = 4096), and its
   asymptotic SD √((Σ p ln²p − H²)/n) (within 6 % of Monte Carlo at n = 9, exact
   by 81). Poisson: the binned counts of Poisson(m) at the window's own mean,
   tabulated per n over m = 10⁻³ … 10³ (32 points per decade), the Gaussian
   limit above; linear: the binned unit Gaussian averaged over the bin phase
   (the phase moves E[H] by ≤ 0.0002 at h ≤ 1, ±0.02 at h = 2 — measured).
4. The planes: H = ln n − Σ c ln c / n, H_noise = E[H], H_excess, z, mean.

Measured in `test_entropy` (3000 windows per point): a uniform Poisson region's
excess ±0.006 at λ ≥ 3 for n = 9, 25, 81 (+0.04–0.05 for 3 × 3 under one count
per pixel: the reference is taken at the window's own mean), a camera model
±0.013; the reference SD within ~5 % of the observed spread at λ ≥ 3 (it
over-states it below one count — z is conservative there).

**The engine (`ops/imentropy`, shared with the dialog).** Every role becomes a
SAMPLE axis — REDUCED (radius 0: its whole extent is in each sample set and it
leaves the output) or SLID (radius r: a ±r window, it stays) — or keep / sum /
pick; the inner axis takes `column` (−2 auto: a result's plane 0, a decay
summed). One gather V[keep][dist] (ND through `inner_at` spans; SPC through the
photon columns with `spc_split_frame`, photons outside the scan dims counted,
never the full grid); the ROI marks every slot whose (x, y) set holds no region
pixel NaN (so a region summed over is summed over the region only, and nothing
outside is a sample or a result). Three reduction paths: a sliding histogram
for structure / levels (the entering face added, the leaving one dropped, Σ c ln c
kept up to date — a window costs its faces, not its volume, and no bin scan; ROI
handled through the NaN slots), the 1.7.0 integral image for distribution
windows, and a general gather (gamma, mirror edges, one-cell region values,
which also return the region's histogram and the uniform region's expected
counts for the dialog's picture). Rows run in parallel (`parallel_rows`) with a
progress reporter; serially in a batch.

**Parameters.** `method` (structure | levels | distribution | gamma; `histogram`
= 1.8.0's name for levels), `axes`, `window` (px; −1 auto: 2 for a spatial map
without `axes`, else 0), `window_t` (frames; −1 auto: 0, or `window` for a
1.8.0 recording), `radius_um`, `edge`, `noise` (auto | estimate | poisson |
manual) with `gain` / `offset` / `read_noise`, `bin_sigma`, `levels` / `range`,
`x` `y` `z` `frame` `channel` (keep | sum | index), `tcspc` (1.8.0) and `column`,
`bg_threshold` (on the sample set's SUM; 0 = off, the 2.0.0 default — was 10),
`base`, `rebin`, `normalize`, `miller_madow`, `rois`. The defaults without
`axes`: a movie → across time (the whole movie); otherwise the spatial plane
(with Z: voxels) with a radius-2 window; `distribution` → the decay, else the
frames (1.8.0's). A 1.8.0 recording with `axes` and no `window` means the whole
extent, as it did.

**The other methods.** `levels` (gray levels over the data's range or `range`,
the sliding path, Miller–Madow and normalise optional); `distribution` (p = v/Σv;
NaN when a sample is negative or the sum 0 — 1.8.0 returned 0 for an empty
pixel with bg 0; a decay's entropy: ≈ ln(mean delay) + const, biased low by
≈ (occupied − 1)/(2N); Miller–Madow halves the bias at 300–1000 photons, not at
100; the only shape information beyond the mean delay, the KL deficit from the
mono-exponential of the same mean, is 0.11 nats for a 0.5 / 3.5 ns 50:50
bi-exponential and 0.018 for 1 / 3 ns — below the count bias at any practical
N); `gamma` (the moment-fitted Gamma's differential entropy, NaN for a uniform
set or negative samples).

**Timings** (sandbox, one thread): 512² structure r2 80 ms, r4 100 ms; levels
r4 50 ms (1.8.0 160); distribution r4 24 ms; gamma r4 178 ms; mirror r4 227 ms
(1.8.0 442); 256² × 32 3-D structure r2 1.0 s (1.8.0 levels 2.0 s); a 128² × 200
movie across time 0.25 s; FLIM 256² × 256 decay entropy 0.31 s.

**Tests.** `tests/core/test_entropy.cpp` (5: the plug-in helpers, the exact
expectation vs Monte Carlo, the transforms give unit noise, the noise-model
estimate on Poisson and camera movies / images, uniform regions read 0 at every
count level for Poisson and a camera). `tests/core/test_imentropy.cpp` (38: the
27 of 1.8.0 with `"method":"distribution"` named, and for 2.0.0 over 12 seeds:
a flat Poisson field reads 0 at λ 0.3–1000 and says "photon counting"; a step's
edge > 0.4 and a blob's flank > 0.6; the flat region's value does not move with
a bright spot elsewhere (the classic levels drop > 0.8); across time a transient
pixel > 0.22 with z > 3 and a flat pixel 0; region values with an ROI and RECT
bounds inclusive; a camera's estimated and stated noise both read 0; SPC == ND
with 2 Z planes × 2 channels; a result's plane picked; a signed map; the
defaults and 1.8.0 keys; the parallel path bit for bit the serial one).

**Shared.** AdaptiveBin's `EntropyIntensity` criterion computes its entropy
through `entropy::plugin`. The analyser pane gained a *Plane* picker for results
with several named planes (its intensity preset summed them).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
