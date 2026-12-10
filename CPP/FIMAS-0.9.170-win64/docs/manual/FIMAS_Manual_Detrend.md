# Detrend — take the known artefacts out of a movie

**What it does.** Removes what is not physiology from a movie before a temporal
analysis — single-frame **glitches** (PMT / laser / shutter flashes, cosmic hits,
dropouts), **photobleaching and slow drift**, **heartbeat and breathing rhythms** —
and gives the corrected movie, same shape (a TCSPC decay scaled by its sample's
correction, so the lifetime is kept). Its output is what the analysers that read a
movie *as it is* see: PixelStimLogic, PeakDetect and the event table, YTfit,
ImEntropy's temporal line, DiffusionMap, NCPCA, the display. It is **not**
ΔF/F₀ — dF_R has its own time-varying F₀ from the same core.

Every stage is **analysed** by default; what is **applied** follows Kai's rulings
(2026-09-28):

| stage | by default | the options |
|---|---|---|
| glitches | **flagged** — found and reported, the data left alone | replace (the running median), interp, NaN |
| bleach / drift | **removed** — arPLS baseline, divided out above the detector's black level (estimated per channel) | AsLS, exp, biexp, a running mean, off; subtract; the black level a value |
| rhythms | **analysed** — period, p, amplitude, cycles reported; **not removed** | phase subtraction, notch, reject, aux gating — at your periods, or the detected ones |

The note on the result says what was found and what was done: the noise model,
the glitches (counts, the whole frames), each channel's black level and where it
came from, the bleach of the reference trace — and when its baseline follows the
movie's slow changes —, the neighbourhood sizes used, every rhythm with its p, and
what was removed.

## At a glance

**What it is for.** Detrend takes the known artefacts out of a movie before a
temporal analysis: single-frame glitches, photobleaching and slow drift, and
heartbeat or breathing rhythms. It reads dense movies, photon (SPC) data and
scatter data, and gives the corrected movie in the same shape.

**When to use it — and when not.** Use it before an analyser that reads the
movie as it is, such as `PixelStimLogic`, `PeakDetect`, `YTfit` or
`DiffusionMap`. It is not ΔF/F₀: `dF_R` has its own time-varying F₀. It refuses
an item without a TEMPORAL axis of more than two frames. It also refuses
`bleach_correct: subtract` with the SPC event output, which corrects by
thinning photons and so can only divide (`spc_output: nd` to subtract).

**Choosing the parameters.** With no parameters, glitches are flagged and left
alone, the bleach is divided out on an arPLS baseline, and rhythms are reported
but not removed. `scope` sets where a correction is estimated: the default
`neighbourhood` holds at low counts; `region`, with a drawn region that has no
cells in it, gives the cleanest estimate of a bleach or rhythm common to the
field. `bleach_scale` is the time scale beyond which a change counts as
baseline; shorten it when the bleach is much faster than the default (112
frames). `bleach_correct` is `divide` for a bleach and `subtract` for an
additive drift. `black_level` is the detector's offset the divide acts above:
estimated per channel from the noise by default (the note says what it came to,
or why it was not used), or `value` with `bg_offset`. `periodic` (with
`periods`) removes a rhythm; a regular stimulation is a rhythm to the detector,
so removal is your decision. *Using it* below takes each in turn. The rest are
in the *Parameter reference* below.

**What you get, and how to read it.** One item, `<name>_detrend`, of the same
shape; SPC input gives photon events thinned to the correction by default. With
`companion` a second item, `<name>_detrend_corr`, holds the planes *baseline*,
*removed* and *flag*. The note says what was found and what was done. Read it
before the movie: by default a glitch is flagged, not changed, and a rhythm's p
says "not noise", never "an artefact". With `scope: pixel` below about 3 counts
per frame, samples come out NaN, and the note counts them.

## Using it

**Where a correction is estimated** (`scope`) — the bleach and the rhythm are
estimated on a trace and reach each pixel as a gain (divide) or an additive
drift scaled to the pixel's share (subtract):

- **neighbourhood** (the default, `nb 0` = auto) — each pixel's own trace
  wherever it carries SNR ≥ √3 per frame (3 photon counts for photon data),
  otherwise the smallest k × k sum around it that does — on a line scan (no y) k
  pixels along the line (2.2.0; a sum of n pixels needs n ≥ 3 v / s², s the
  signal above the black level and v its variance; `nb_max`, 31, is a budget of
  nb_max² pixels, along a line too). At 0.3 counts per pixel and frame it picks
  k 3–5 and corrects without a NaN; a fixed `nb` sets k.
- **pixel** — each pixel's trace alone. Below ~3 counts per frame its baseline
  collapses: those samples come out NaN (and the note counts them) rather than
  divided by ~0.
- **region** — a drawn region's summed trace corrects every pixel. Draw one with
  **no cells in it** (a background): the cleanest estimate of a bleach or a
  rhythm common to the field.
- **global** — the whole plane's summed trace corrects every pixel (the
  responders' transients are in it).

**Glitches.** A sample is a glitch when it is more than `spike_nsigma` (5) σ from
its running median — the 10 frames around it, *itself excluded* — σ from the
**noise model** (photon counts for SPC; otherwise estimated from the movie's
frame differences, or your detector's calibration — an analog detector's photon
pulses counted as its noise, and each pixel's own noise where the pixels differ at
one intensity, as on a spiral reconstruction; the note says which, since 2.1.2),
**and** spatially isolated:
fewer than 2 of its 8 neighbours move the same way by more than 2 σ. A cell's
transient has neighbours that move with it; a PMT hit does not. On an analog
detector's channel the bar is at least one **photon pulse**: the noise law's
slope, or — where the law has none, a field of one intensity (2.2.0) — the pulse
read from the pixels' own differences (E[h²]/E[h] of the pulse heights, the note
says it), so single photons are not taken for glitches. On a bright pulse channel
(several pulses a sample) sums of pulses still clear the bar: there the flags are
the pulses' tail, not glitches. A **whole frame**
is a flash (a dropout) when more than 80 % of the pixels sit above (below) their
own running median, for one or two frames, with ordinary frames either side — a
population response or a rhythm stays high in the neighbouring frames and is not
flagged. When more than 5 % of the frames would qualify it is a rhythm: none is
flagged, and the note says so. Flagged isolated samples stay as they are unless
you choose replace / interp / NaN (the dialog marks them; the companion's flag
plane holds them). A flagged **whole frame** is written **missing** (NaN; photon
data: its photons dropped) by default since 2.3.0 — `frame_action` (`nan`,
`flag`, `replace`, `interp`; the dialog's choice beside *whole frames*), Kai's
ruling of 2026-11-02 — so the detectors bridge it as a dropped frame and the
extraction leaves it out; before 2.3.0 it took the spikes' action (flag). The
rule does not see an Align jump (the content moved; only its zero band falls
under the running median) — Align 2.1.0 repairs those itself.

**Bleach / drift.** arPLS (the default) fits a smooth curve under the transients;
its stiffness is a **time scale** (`bleach_scale`, frames or seconds: changes
slower than it are baseline; λ = (scale/2π)⁴; the default is 112 frames, λ ≈
1.01 × 10⁵ — since 2.1.0 the dialog's default and the bare step's are the same
step; `bleach_lambda` is still read when the scale is 0, and a step that set λ
alone keeps meaning that λ). A bleach much faster than the scale,
seen at high SNR (a big neighbourhood, a region, the plane), leaves a few % (the
plane: −4 % for a 30 % bleach with a 50-frame time constant; at scale 60 frames
−0.5 %, measured). AsLS reads high at low counts (+28 % over 1000 frames at 10
counts); exp / biexp are fitted to the whole trace, transients included;
**mean** (2.1.0) is a plain centred running mean over the time scale (±56
frames at the default) — it follows any bleach, a transient lifts it by the
transient's share of the window, and a rhythm slower than about the window
goes into it (the analysis then tests what is left); at the ends, where the
window is clipped, the value is a line fitted to the clipped window (a plain
clipped mean sat 10 % off a 300-frame bleach there; the fitted line within
2 %). It suits a movie with few or no transients.
**Divide** for a bleach (multiplicative); **subtract** for an additive drift —
subtracting a bleach leaves late transients smaller (1.12 → 0.89 across 40 %).
**Black level** (`black_level`, 2.2.0): the detector's offset — a camera's, a
PMT's analog offset — the divide acts on the signal above it and keeps it in the
output (a 100 offset under 30 counts, 40 % bleach: the three transients
1.09 / 0.94 / 0.87 without it, 0.96 / 0.99 / 0.96 with it). It also decides the
auto neighbourhood: an offset read as signal looks like a high SNR, so the pixel
is taken alone. **estimate** (the default) reads it per channel from the noise:
the level where the noise law's variance is zero — an analog detector's offset
(a PMT line on its offset of 129: 128.9 ± 0.09) — used only when it can be
trusted: the law has a slope (a field of one intensity has none), the zero is
above 0 (below 0 it is read noise, not an offset; a camera's read noise puts the
zero σ²/gain under its offset), and the zero with two of its standard errors is
below the lowest 1 % of the pixels' means (inside the data — pixels of a dark
background at the offset itself — the divide above it is undefined on them).
Otherwise the black level is 0, and the note says why. A calibration given
(`noise: manual`) gives its own `offset`; photon counts have none. **value**:
`bg_offset`, the same for every channel (a 2.1.x step that gives `bg_offset`
means that value). On a PMT line on its offset, read at 0, the bleach of the
signal (to 0.65 over the record) stayed (0.66); estimated, 0.97 of it is gone —
the rest is arPLS's: it sits under the photon pulses, so on such a channel the
running mean (`mean`) removes all of it (1.00) and a larger window or the whole
plane most (0.98).

**When the baseline follows the movie.** A bleach falls, a drift moves one way;
a baseline that rises **and** falls by more than eight of its own standard errors
is following the movie's slow changes, and divides (subtracts) them out — slow
physiology with it (an in-vivo wave at the 112-frame default, 1.8 s at 16 ms).
The note says so (2.2.0) — for the reference trace and for the share of the
pixels whose own baseline does it — with the time scale: a longer `bleach_scale`
keeps those events (a 20 % wave of 600 frames: the reference's baseline swings
by 31 % at 112 frames and nearly every pixel's; the bleach alone, or the scale at
5000 frames, says nothing).

**Rhythms.** The reference trace (the plane's, or the region's) is cleaned of
glitches and of its baseline, and its periodogram tested against white noise
(Fisher's g); a significant rhythm is removed from the reference and the next
looked for (`max_rhythms` 2), the period refined by epoch folding. A rhythm is
**reported**; it is removed only when `periodic` is set — at the `periods` you
give (frames or seconds, several removed in turn), at an aux curve's cycles
(`aux_gate`), or at the significant detected ones when `periods` is empty. Why
not by default: sparse transients and a regular stimulation are not white noise
either — three transients 60 frames apart "are" a 60-frame rhythm to any
detector, and removing it took 73 % of them (1.1.0's default); asked to, 2.0.0
removes such a "rhythm" too (0.60 of 1, measured). p says *not noise*, never
*an artefact*. In the dialog, double-click a rhythm to remove it. The removal:
**phase subtraction** (the per-phase median template divided out — subtracted in
subtract mode; keeps aperiodic transients), **notch** (the FFT bins of the
fundamental and harmonics — touches transients: 0.85 of 1, measured), **reject**
(the worst phase bins set NaN), **aux gating** (the phase from an aux curve: a
variable rate).

**SPC data.** The photons are counted on the scan grid, every Z plane and channel
in its own (`spc_counts_grid`). `spc_output: events` (the default) thins the
photons to the correction — one keep scale per channel, so pixels keep their
ratios and the decay is kept — and the note gives the photons kept (a 30 %
bleach: 76 %). An event list is the smaller output only for sparse data (below
~0.2 photons per pixel and frame), and the only one that keeps the decay. `nd`
gives the counts movie (the decay summed). Events correct by thinning: divide
only.

**The companion** (`companion`) — `_corr`: planes *baseline* (the fitted trend at
the pixel, data units), *removed* (input − output), *flag* (1 an isolated glitch,
2 a whole frame, 4 a rhythm-rejected sample).

**The dialog** (0.9.30's arrangement: the standard analyser frame). On top,
the choices in two columns — where, glitches, noise / units / output; bleach,
rhythms — and beside them the picture: the movie, with the ROI tools and the
Frame slider; after Calculate, the corrected movie. A stage switched off (the
bleach off, the rhythm analysis unticked, Remove off) greys its parameters out
rather than hiding them; a mode's own rows (AsLS's p, the aux curve, notch's
harmonics) are shown for that mode. In the middle the Copy ▸ Calculate ▸ Apply
row. Along the bottom, the region's trace across the row: draw a region on the
picture, or move one, and the trace follows at once (the preview computes only
that region) — the region's raw trace, its baseline and the corrected trace,
the region's pixels corrected by the op's own code with the whole-movie
analysis kept, so the curve is Apply's — whole-frame glitches in orange, the
region's isolated glitches in red (2.2.0: a full band where a tenth of the
region's pixels or more are flagged at once, a strip along the bottom where
fewer are — on the whole image every pixel's glitch was a band over the trace),
the standard trace tools beside it; click a
point of the trace to show that frame in the picture. To the right of the
trace, the result: what the choices will do on this item (with the analysis
off and no periods typed, "nothing to remove"), and the rhythms found
(double-click one to remove it). The black level's row has the choice, the
value, and under it what the estimate came to per channel (its tooltip, the
reason where it was not used); switching to a value starts it at the channel's
estimate when one channel is corrected; the row stays live with the bleach off
(the black level also sizes the auto neighbourhood). On a large movie (over 4 M values — an
image's elements, a photon item's grid; `FIMAS_LAZY_PREVIEW_VALUES` in the
environment changes the limit) the live preview does not run on opening — set
the parameters, then Calculate, and the trace is read from the result (the
baseline curve with the companion; the rhythm table stays empty — the rhythms
are in the result's note, shown whole); the result says when the parameters have
moved since. On a **line scan** (x against time, no y) the picture is the line
against time — the movie, the corrected movie after Calculate — and there is
no region to draw: the trace is the whole line's. Lengths — the scale, the
range, the periods — are in **seconds** on an item whose time axis is a real
clock (0.9.30: real time by default; an axis at a step of 1, or in an "index"
unit, is a frame count and stays in frames); the Units choice switches them to
frames and back, the plot rescaling with it, and frames chosen by hand are kept
across items; seconds are shown to a hundredth of a frame and an arrow click
steps one frame; the half-width stays in frames, its time shown beside it. A
step recorded in seconds is the frames step: the dialog records a shown length
that is a whole number of frames to within its last decimal as exactly that
many frames' seconds, and the operation reads a length in seconds that is a
whole number of frames to within rounding as that number of frames (2.1.1).
Apply puts the result in the tree.

<!-- examples:begin Detrend -->
## Worked examples on the template data kit: Detrend

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f20_images.fimas`, item `bleaching_movie`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

A chain, each step on the first output of the one before:

1. `Detrend` `{"bleach":"exp"}`
2. `LinFit` `{"y_scale":"ln"}`

the bleaching divided out: the movie is flat again but for the pulse. It returns: the number of items it gives = 1.

<!-- examples:end Detrend -->










<!-- parameters:begin Detrend -->
## Parameter reference: Detrend 2.3.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `aux_channel` | integer | `-1` |  | aux_gate: the item's aux curve used as the cycle trigger (-1 = the first) |
| `bg_offset` | number | `0.0` |  | black_level value: the detector's black level (data units), every channel; the correction acts above it and keeps it. Given without black_level, it is the value |
| `black_level` | string | `"estimate"` | `estimate`, `value` | The detector's black level the divide acts above: estimate = per channel, the noise law's zero (an analog offset), 0 where it cannot be trusted (the note says why); value = bg_offset |
| `bleach` | string | `"arpls"` | `off`, `arpls`, `asls`, `exp`, `biexp`, `mean` | The bleach / drift baseline (mean: a running mean over the time scale) |
| `bleach_correct` | string | `"divide"` | `divide`, `subtract` | divide: a multiplicative bleach; subtract: an additive drift |
| `bleach_iter` | integer | `30` |  | arpls / asls: reweighting iterations |
| `bleach_lambda` | number | `100000.0` |  | arpls / asls smoothness λ, read only when bleach_scale is 0 (λ 1e5 is a scale of 111.7 frames) |
| `bleach_p` | number | `0.01` |  | asls: the asymmetry |
| `bleach_scale` | number | `112.0` |  | arpls / asls / mean: the time scale in frames — changes slower than this are baseline (arpls / asls: λ = (scale/2π)⁴, 112 frames is λ 1.01e5; mean: the window); 0 = use bleach_lambda |
| `bleach_scale_seconds` | number | none |  | The same in seconds; overrides bleach_scale |
| `channels` | array of integer | none |  | Channels to correct (empty = all); the others are copied |
| `column` | integer | `-2` |  | The inner axis read: -2 auto (a decay summed), -1 sum, ≥ 0 that plane |
| `companion` | boolean | `false` |  | Also output {baseline, removed, flag} planes on the movie's grid |
| `frame_action` | string | `"nan"` | `nan`, `flag`, `replace`, `interp` | A whole frame the rule flags (a flash, a dropout): nan = written missing (photon data: its photons dropped), as a dropped frame is - what the detectors and the extraction leave out; flag: marked, the data left alone; replace: by the running median; interp: between the unflagged neighbours |
| `frame_share` | number | `0.8` |  | The share of pixels above (or below) their running median that makes a whole-frame glitch |
| `gain` | number | `1.0` |  | noise manual: data units per photon |
| `irregular` | boolean | `false` |  | The analysis by Lomb–Scargle on the frame times (SPC macro-time) |
| `max_rhythms` | integer | `2` |  | The analysis: rhythms looked for in turn |
| `min_cycles` | integer | `4` |  | The analysis: a rhythm must fit this many cycles |
| `n_harmonics` | integer | `3` |  | notch: harmonics removed with the fundamental |
| `nb` | integer | `0` |  | neighbourhood: the side k (odd); 0 = auto per pixel (the pixel alone where it holds SNR ≥ √3 per frame) |
| `nb_max` | integer | `31` |  | neighbourhood auto: the largest k (k × k pixels; on a line scan as many pixels along it, nb_max²) |
| `noise` | string | `"auto"` | `auto`, `estimate`, `poisson`, `manual` | The noise model for the glitch rule and the auto neighbourhood |
| `offset` | number | `0.0` |  | noise manual: the detector offset (data units) |
| `p_max` | number | `0.01` |  | The analysis: significant below this p (Fisher's g against white noise) |
| `period` | number | none |  | 1.1.0: one period in frames, read as periods |
| `period_max` | number | `0.0` |  | The analysis: the longest period, frames (0 = the movie / min_cycles) |
| `period_max_seconds` | number | none |  | The same in seconds |
| `period_min` | number | `2.0` |  | The analysis: the shortest period, frames |
| `period_min_seconds` | number | none |  | The same in seconds |
| `periodic` | string | `"off"` | `off`, `phase_sub`, `notch`, `reject`, `aux_gate` | How rhythms are removed (off: analysed only) |
| `periodic_detect` | boolean | `true` |  | Analyse rhythms (reported in the note; removed only when periodic is set) |
| `periods` | array of number | none |  | The periods to remove, frames; empty = the significant detected ones |
| `periods_seconds` | array of number | none |  | The same in seconds; overrides periods |
| `phase_bins` | integer | `16` |  | phase_sub / reject / aux_gate: phase bins per cycle |
| `read_noise` | number | `0.0` |  | noise manual: the read-noise SD (data units) |
| `region` | object | none |  | scope region: the reference ROI (its summed trace corrects every pixel) |
| `reject_frac` | number | `0.1` |  | reject: the fraction of worst phase bins set NaN |
| `scope` | string | `"neighbourhood"` | `pixel`, `neighbourhood`, `region`, `global` | Where a correction is estimated: each pixel, its k × k neighbourhood, a drawn region, the whole plane |
| `spc_native` | boolean | none |  | 1.1.0: read as spc_output (true = events) |
| `spc_output` | string | `"events"` | `events`, `nd` | SPC input: photon events thinned to the correction (decay kept) or the ND counts movie |
| `spike` | string | `"on"` | `on`, `off` | The glitch stage (isolated spikes and whole-frame flashes / dropouts) |
| `spike_action` | string | `"flag"` | `flag`, `replace`, `interp`, `nan` | flag: marked, the data left alone; replace: by the running median; interp: between the unflagged neighbours; nan |
| `spike_coherent` | integer | `2` |  | Neighbours (of 8) with a same-sign z > 2 that make it an event, not a glitch |
| `spike_frames` | boolean | `true` |  | The whole-frame rule: a flash / dropout when most pixels jump together |
| `spike_isolation` | boolean | `true` |  | A glitch must be spatially isolated (a cell's transient is not) |
| `spike_nsigma` | number | `5.0` |  | A sample is a glitch beyond this many σ of the noise model from its running median |
| `spike_win` | integer | `5` |  | The running median's half-width in frames (the sample itself excluded) |
| `spike_win_seconds` | number | none |  | The running median's half-width in seconds; overrides spike_win |
| `thin_seed` | integer | `12345` |  | SPC events: the thinning's random seed |
<!-- parameters:end Detrend -->

<!-- speed:begin Detrend -->
## Speed and threads

**Uses every compute thread** — each pixel's (or neighbourhood's) baseline fit is its own, and they are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: an exponential bleach out of every pixel of a 512 × 512 × 40 movie: 6.88 s on one thread, 1.41 s on 14 (4.9×). On a workstation with 16 cores (32 hardware threads): 6.15 s on one thread, 0.75 s on 32 (8.2×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Detrend -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on x, y and z. When the frame time changes it goes out of date *(0.9.134; Kai, 2026-12-01)*: its note states the baseline's time scale and the rhythms' periods in seconds, and made again it states the new ones — in 0.9.132 and 0.9.133 it was kept unless a length was given in seconds, and went on stating the old ones. See *A calibration passes down* in the main manual.

## Design & implementation (2.0.0, §3.6 increment 55)

*(2.3.0, Stage 4 increment 149, 2026-11-02: a flagged whole frame written
missing by default — `frame_action`, the quality masks of the event plan's E6;
2.1.2, Stage 4 increment 139, 2026-10-25: the shared noise model — photon
pulses on an analog detector, each pixel's own noise; 2.2.0, Stage 4 increment
140, 2026-10-26: the black level estimated, the glitch bar at least one photon
pulse, a line scan's neighbourhood in pixels, the note on a baseline that follows
slow changes; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting); FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on x, y, z, and frames with no length in seconds (`test_calibration_down`); 0.9.134 (162he-b; Kai 2026-12-01, the review of 162he, M-3 (a)), the operation unchanged: not frames any more — the note states the time scale in seconds and a kept item stated the old one)*

**140 (2026-10-26): the black level, the photon pulse, a line's neighbourhood,
slow changes** (Kai's combined test, D2, D4 and N3; his rulings of 2026-10-26 —
the black level is the user's, it varies from rig to rig, and the default is
estimated; the bleach scale stays 112 frames, with a warning).

*The black level (D2).* On a PMT line the channel sits on an analog offset (Kai's
DF0163 UG: 129–130) and the black level was 0, so the offset was read as signal:
the auto neighbourhood saw a high SNR and took each pixel alone (k 1), and a
pixel's arPLS baseline — under its photon pulses, at the offset, which does not
bleach — did not move. The signal above the offset fell to 0.615 over the
record; after Detrend 0.624. `black_level: estimate` (the default) reads each
channel's black level from the noise law's zero, −var0 / gain, where an analog
detector's variance would vanish (an offset, under it by the electronic noise
over the gain), with its standard error (`NoiseModel::zero_se`: the delta method
on the weighted fit's covariance, var(z) = s² Σw (I − z)² / (det g²), s² from
the bins' scatter about the law). It is used only when it can be trusted — the
law has a slope (139b's rule leaves a constant law with no zero), the zero is
above 0 (below it is read noise; a camera's read noise puts the zero σ²/gain
under its offset — Poisson + 100 + read 3 reads 91), and the zero with two of
its standard errors is below the lowest 1 % of the means of the pixels the noise
estimate read (`black_estimate_of`): inside the data the divide above it is
undefined on the dimmest pixels. Otherwise 0, and the note says which test
failed. A calibration (`noise: manual`) gives its own `offset`; photon counts 0.
The estimate is made in either mode (`ChannelReport::black_est`), so the dialog
shows it beside a value and starts a value from it (when one channel is
corrected). Each channel gets its own estimate; a value is one for every channel,
and a value at or above a channel's data (the lowest 1 % of its pixels' means) is
said in the note and the dialog — its correction is undefined there (one
channel's estimate as every channel's value left the other two of DF0163 NaN).
The zero's ± is conservative on a pulse channel (the synthetic PMT: its error's
spread about half the stated one).

| | estimated | 0 |
|---|---|---|
| DF0163 UG line: black level | 128.9 ± 0.09 | 0 |
| DF0163 UG: the signal's bleach above 128.9, in 0.615 | 0.924 (k 5–33), NaN 0.016 % | 0.624 (k 1) |
| DF0163 UR | refused: 111.7 ± 5.1, read over a 2-count range, not below the pixels' 118.8 | 0 |
| synthetic PMT line (offset 129, pulses 16 Exp(1), signal to 0.65) | 128.8 ± 0.16; 0.97, NaN ≤ 0.03 % | 0.66 |
| MUnit_1 (in vivo, resonant, aligned): UG, UR | 135.5 ± 7.3, 102.5 ± 3.5 | 0 |
| DF0163's spiral reconstruction | the zero −53: refused | 0 |

The 0.97 is arPLS's, not the black level's: it sits under the transients by
design, and on photon pulses — skewed, a few a frame in a window — under the
pulses, so its baseline follows the rate's fall a little less than the mean
does (the exact offset, 129, gives 0.974; the plane's sum 0.98; the running mean
`mean` 1.00).

*A line's neighbourhood.* A sum of n pixels holds SNR √3 a frame when
n ≥ 3 v / s² (s the signal above the black level, v its variance); the auto
neighbourhood took k with k² ≥ n, and on a line scan (no y) the window is k × 1:
k pixels, so it held √k too little. With the black level estimated, DF0163's UG
at k 3–7 left 74 % of its samples NaN (the baseline of a few pulses a frame under
its floor). k is now n on a line, and `nb_max` a budget of nb_max² pixels there
too (`Plan::k_max`: 961 at 31): the synthetic line's dim pixels, capped at 31,
were 1.3 % NaN, now ≤ 0.03 %; k is never longer than the image can use (2 n − 1),
and a window the image's edge clips under its need is counted with the capped ones.

*The photon pulse (the pulse bar).* The glitch rule's σ has a floor of one
photon's worth, the law's slope — on a pulse channel E[h²]/E[h] of the pulse
heights (variance λ E[h²] over a level λ E[h]). A field of one intensity gives a
constant law and no floor: 5 σ of it sat under two pulses (DF0163's UR, its law
read on the left of the line in 139's sampling, took 28 538 photon pulses for
glitches; a synthetic flat PMT field 5 986). There the pulse is now read from the
pixels' own differences (`PixelNoise::step`: Σ d² / Σ |d| over the differences
beyond 5 √2 σ of the electronic core, σ² from the median difference; not the
clip's cut, which at 0.1 pulses a sample sits above one pulse — pulses of 72 read
144) — from the pixels whose tail is heavy and white (`white_heavy_tail`, the
bins' rule) and with at least 1 % of their pairs beyond the core
(`kPulseShareLo`): isolated spikes that frequent are the pixel's noise, rarer ones
glitches. One-sample glitches and photon pulses are the same statistic (139), so
this is a trade-off, measured in the reviews: glitches in 0.3 % of a Gaussian
field's samples put 0.6 % of the pairs out there (and a pulse read from them hid
every one of them); pulses of 72 at 0.01 a sample 1.5 %. The channel's
pulse is the median over the sampled pixels when they are most of the pixels with
noise (`PulseTally`, `NoiseModel::pulse_gain`, the note says it). The σ is at least
that pulse **only where the law has no slope** (`sig_spike`), not scaled by the
pixel's factor (the pulse is the detector's); where the law has a slope, the slope
stays the floor. Pulses of 72 read 76, exponential heights of mean 36
(E[h²]/E[h] 72) 78. A flat PMT field: 41 flagged, its 40 injected glitches all
found (139: 5 986). Fields of one intensity, pulses well above the electronic
noise (72 on σ 2.5): none flagged from 0.005 to 0.35 pulses a sample with fixed
heights, from 0.01 to 0.8 with exponential ones; pulses near it (16, 6 σ) only from
0.03 to 0.2. Dimmer, brighter or smaller, they are flagged as before (0.02–0.8 % of
the samples; brighter, the sums of pulses — below). DF0163's channels and
MUnit_1's have slopes: their counts are 139's (DF0163 UG 196, UR 165).
On a bright pulse channel — several pulses a sample, exponential-like heights —
the sums of pulses clear 5 σ of the law far more often than Gaussian noise does
(MUnit_1's UG, raw: 58 122 flagged, the data left alone): a bar from the
compound-Poisson tail is a later step, with dF_R's z_peak.

*When the baseline follows the movie (N3).* At the default scale (112 frames,
1.8 s at 16 ms) MUnit_1's slow wave was taken for bleach and divided out. A
bleach falls and a drift moves one way: a baseline that rises and falls — the
smaller of its largest rise over a running minimum and its largest fall under a
running maximum (`baseline_reversal`, O(n)) over kFollow = 8 of its standard
errors (√(var / neff), the floor's) — follows the movie's slow changes
(`follows_slow_changes`; the baselines with a time scale only: arPLS, AsLS, the
running mean). The reference's is reported as a share of its level
(`ChannelReport::ref_follow`) and the pixels' own (and their windows') counted
(`n_follow_px` of `n_own_px`); the note warns when the reference does or 5 % of
the pixels do, with the scale. Measured: a 20 % wave of 600 frames over a bleach
— the reference 31 %, 994 of 1024 pixels; the bleach alone 0 and 0 of 1024
(three seeds); the scale at 5000 frames none. On MUnit_1 (aligned, UG) the
reference swings 26 % and half the pixels follow at 112 frames, 20 % / 36 % at
465 (a quarter of the record), 3.5 % / 6.6 % at 1860 (the record), none at 60 s.
The scale stays the user's (Kai).

*The dialog.* The black level's row: estimated | value, the value (enabled for
value), and under it what the estimate came to per channel (± its error; the
reason in the tooltip where it was not used); switching to a value starts it at
the channel's estimate when one channel is corrected (a value is every channel's).
The row stays live with the bleach off — the black level also sizes the auto
neighbourhood and the rhythms' divide — and is recorded with it. The readout says
the black level used (and when a value is not below the channel's data), the flags
in the region, and the follow warning, by the operation's own rule. The region's isolated glitches (D4): a full
red band where a tenth of the region's pixels or more are flagged at once, a strip
along the bottom where fewer are — on the whole image every pixel's glitch was a
band (2 834 on DF0163's reconstruction) and the trace was buried. On a large movie
the result's note is shown whole (it was cut at 600 characters, "Glitches
flagg…").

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
In Detrend the pixel's factor scales its glitch σ (`sig_spike`) and its auto
neighbourhood (`auto_k`); a k × k window's variance takes its sum's factor (summed-
area tables of factor·law and law), a plane's or a region's shared correction and
the reference the factor of their own pixels' sum. `Detrend.TheAutoNeighbourhoodFollowsEachPixelsNoise`
(2 counts above the black level: a quiet pixel 3 × 3, a noisy one 7 × 7; with one
law every pixel 3 × 3). Measured
on a synthetic PMT line (200 px × 3 000 lines, 115 + electronic noise 2.5 +
pulses of 72 × Exp(1) at 0.03–0.15 photons a sample): 45 514 isolated glitches
(7.6 %) with the pulses clipped out of the noise, 36 (0.006 %) now; on pixels of
two noises at one intensity (a quarter 9× the variance), 9 177 (1.5 %) with one
law, 4 now. `Detrend.APmtLinesPhotonPulsesAreNotGlitches`,
`Detrend.PixelsOfDifferentNoiseFlagAlike`. On DF0163: UR 217 397 → 165, UG
183 → 196, the reconstruction 2 834 → 437. Where a PMT channel's law comes out a
constant (a field of one intensity) the glitch rule's floor of one photon's worth
(σ at least the gain) is lost and a large single pulse still clears 5σ (UR with
the constant law: 28 538) — a bar for pulse noise is Detrend's own pass (with the
black level from the law's zero).

- **Engine `ops/detrend.{h,cpp}`** (shared by the op and the dialog): `parse`
  (2.0.0 + 1.1.0 keys, notes), `resolve` (lengths in frames or seconds via the
  TEMPORAL axis, λ from the scale), `prepare` (the whole-movie analysis: noise
  models, whole-frame flags, reference sums, rhythms — the dialog's cache),
  `compute` (optionally over a pixel mask with a `Prepared`: the dialog's region,
  bit for bit Apply's). Per (channel, z) plane: stage A — values, leave-one-out
  running medians (`math/detrend/hampel.h`), the glitch flags and the frame
  shares, the cleaned reference sums; stage B — the estimate per pixel (its trace,
  a k × k sum from a summed-area table per frame, or the shared region / plane
  trace), its correction (`correct_trace`: baseline → gain or drift, then each
  rhythm), the output (the spike action, the gain, the decay scaled), the
  companion, the SPC keep probability. Rows in parallel with a reporter.
- **The floor.** A gain is undefined (NaN, counted) where the baseline is not
  above 5 % of its mean and 3 standard errors of its own estimate (the arPLS
  baseline ≈ 2·λ^¼ effective samples) — the per-pixel collapse at 1 count gives
  NaN, not 10⁴.
- **Shared with other ops:** the noise sampler `entropy::estimate_temporal_noise`
  (dF_R 54 now calls the same one), the inner-axis reader `ops/inner_axis.h`
  (dF_R's), `dfr::regions_of`, `spc_counts_grid`, `math/detrend` (the baselines —
  dF_R's F₀ modes — `phase_template` = what `phase_subtract` removes,
  `detect_rhythm`).

### Measured through the op (12 seeds, 16 × 16 px, Poisson counts, 25 % responders)

| | 1.1.0 | 2.0.0 |
|---|---|---|
| `{}`, 3 transients 60 frames apart (λ 30) | 0.27 of 1 (removed as a "rhythm") | 0.99 (the rhythm reported, not removed) |
| `{}`, stimulus every 20 frames + 40 % bleach | 0.07 | 0.90 |
| `{}`, flat noise: NaN | 1.1 % (whole frames) | 0 |
| one-frame transient kept (λ 30 / 300 / 3000, replace) | 42 % / 4 % / 2 % | 100 % |
| glitches (+6 σ + 50 %) fixed | 81–100 % | 86–96 % |
| false flags per 1000 samples (λ 3 / 30 / 300) | 4.3 / 14.7 / 11.4 | 0.75 / 0.03 / 0.003 |
| whole frames flagged per 200: noise / 25 % τ 1 / every pixel τ 2 | 2.3–3.0 / 4.8–9 / 7 | 0 / 0 / 0 (0.08 at 3 counts) |
| ×1.3 flashes found (λ 30 / 300) | 3 / 3 | 3 / 3 |
| bleach at 0.3 counts: NaN / trend | 83 % / +23 ± 83 | 0 / −2.8 % (auto k 3–5) |
| bleach at 100 counts: trend (pixel / auto / region) | −0.3 % (pixel, 300 counts) | −0.2 % / −0.2 % / −0.8 % |
| heartbeat 5 % + breathing 8 %: ripple 0.068 → | 0.065 (auto P 6.3: wrong) | found 7.30 + 40.6; given [7.3, 41] 0.009; the found ones 0.014 |
| SPC 2 Z × 2 C | plane 1 all zeros | nd == the counts grid bit for bit; events: every plane flattened, the decay kept |
| 128² × 400 frames, `{}` | 4.5 s serial | 3.2 s serial, 1.7 s on 2 workers |

### Limits (stated)

- A fast rhythm on every pixel (a period of a few frames) can pass the
  whole-frame rule at its extremes: on 16 × 16 px of Poisson 100 with a 5 %
  ripple of 7.3 frames, about one frame in 4 000 (5 in 100 runs of 200
  frames; none on white noise). Before 2.3.0 that was a flag; with the
  default `frame_action: nan` that frame is written missing, which the
  detectors bridge and the extraction leaves out. `frame_action: flag` keeps
  it (measured, `h149_dt5`).

- A single-frame transient in a pixel-sized cell is indistinguishable from a
  glitch; a cell's edge pixel at a transient's first frame can be flagged when
  fewer than 2 of its neighbours cross 2 σ (2 of 3200 cell samples in the dialog
  check). With `flag` nothing is changed.
- The whole-frame rule misses a flash smaller than about one σ per pixel (a
  ×1.3 flash at 3 counts).
- The default stiffness (112 frames, λ ≈ 1.01 × 10⁵) under-follows a bleach much
  faster than that at high SNR (see above).
- Divided out, the noise scales with the correction: late (bleached) frames are
  noisier in data units.
- On an analog detector's channel arPLS sits under the photon pulses: about 3 % of
  a 35 % bleach of the signal stays (2.2.0, measured); `mean` removes it all.
- The black level is not estimated where the noise law's zero is not below the
  data — a background of pixels at the offset itself (a PMT image's dark
  surroundings), a law read over a narrow range (DF0163's UR) — nor on a
  reconstruction whose empty cells (0) pull the law (its zero below 0): 0 there,
  the note says why; set a value.
- A movie aligned with zero-padding (Align, `wrap` off) has pixels that are 0 in
  the frames shifted out: their baseline is undefined above a black level and
  those samples are NaN (MUnit_1 aligned: 0.7 % at the default, 0.57 % at black
  level 0). Masks for such frames are the event plan's E6.

### Speed and size (0.9.5, increment 107)

Linear in the frames and in the pixels: on a 512 × 512 movie (two threads)
40 frames take 6 s, 160 take 15 s, 640 take 66 s; it holds about 3.4 times the
movie (the values, their running medians and flags). With `bleach: exp` or
`biexp` the time is the exponential fit of every pixel's trace — the fit shared
with ExpFit and RT, which since 0.9.5 reuses each step's basis and factorisation
for the step's Jacobian instead of building them twice: 1.2–2 times faster
(more on long traces), the same values to the last digit. The default `arpls` is
a banded solve, linear in the frames.

The scaling law's Detrend example grows its kit movie by joining it to itself,
so a long movie there is the 200-frame bleach repeated — a sawtooth, not an
exponential. An exponential fit of it gives up after one step up to 200 000
frames and takes 14 at 400 000: the law's 91× for 4× the data (0.9.1) is that,
not a term of Detrend's arithmetic. A real movie's bleach does not repeat.

**Long movies on many threads (0.9.6, increment 107b).** Before 0.9.6 each
pixel's exponential fit asked the program's memory manager for new working space
390–430 times, and at 2560 frames 123 of those requests were for blocks over
16 KB, which Windows serves under one lock for the whole program. On the 16-core
workstation every thread queued there: 640 frames took 9.7 s, 2560 frames 225 s
for 3 540 CPU-seconds, and on 16 threads even a 40-frame movie burnt 2.9 times
the CPU it needed. Since 0.9.6 the fit keeps its working space per thread from
one pixel to the next, so a pixel asks for none (the bleach fit's two
exponentials included); the values are the same to the last digit. Measured in
the sandbox on two threads sharing one heap (as Windows does): 40 frames
1.14 → 0.32 s, two exponentials on 160 frames 2.35 → 0.55 s; on one thread
1.0–1.4 times faster. The workstation's (40 frames, 0.9.6) are in *Speed and threads*.

### Tests (`tests/core/test_detrend.cpp`, 43)

The math core (Hampel, arPLS, exp, the FFT and Lomb detectors, phase subtraction
fixed and gated, the leave-one-out median, the phase template, the rhythm test on
50 seeds); the op on seed populations: the defaults flag and report only, the
glitch rule keeps one-frame transients and fixes glitches, false flags on noise,
the whole-frame rule, the bleach in every scope, the auto neighbourhood at 0.3
counts, rhythms removed only when asked, the black level, the FLIM decay, SPC nd
== the counts grid (2 Z × 2 C), SPC events keep the decay and every plane, 1.1.0
keys, the preview == Apply, the companion, help documents the schema, dF_R's
arPLS F₀, aux gating; a trace or movie with no noise (constant, saturated, a
ramp) is not blanked to NaN — arPLS's baseline of such a trace is the trace, a
constant or saturated movie comes back unchanged and a ramp divided by its own
trend (increment 67); 139: a PMT line's photon pulses are not glitches, pixels of
different noise flag alike, the auto neighbourhood follows each pixel's noise;
140: a PMT line's bleach is removed above its estimated offset (139: 0.66 of a
0.65 bleach kept), a flat analog field keeps its pulses and still finds its
glitches (139: 5 986 flagged), a line's neighbourhood counts its pixels (139: k 3
and 5–7 for about 7 and 27; the line's edge counted capped), the black level is
estimated only where it can be trusted (a camera, no slope, a dark background, a
value — and a value above the data said —, a calibration), the note says when the
baseline follows slow changes, and frequent glitches are not read as photon pulses
(a regression guard from the review: Gaussian and camera fields with glitches in
0.1–0.3 % of the samples, a bright PMT line). In `test_entropy.cpp` (140): a channel's photon
pulse read from its pixels, the law's zero with its error.

History: DECIDED 2026-06-18 (a separate op on `core/math/detrend`); 1.0.0 / 1.1.0
2026-06 (aux gating, Lomb on the macro-time); **2.0.0 2026-09-28** (increment 55);
0.9.5 (increment 107): the exponential bleach fit faster, its values unchanged;
0.9.6 (increment 107b): the bleach fit off the memory manager's lock, the same values;
**2.1.0 2026-10-22** (increment 125, the Stage 4 A.3 pass on Kai's line scans): the default
stiffness is the 112-frame time scale, the dialog's exact default — a bare step and the
dialog as it comes up give the same item (they differed by the dialog's one-decimal
rounding of 2π·(10⁵)^¼, up to 0.25 % at the first frame); a 2.0.x step that set
`bleach_lambda` alone still means that λ; `bleach: mean`, a running mean over the scale;
the note says "nothing to remove" when a removal is asked for with the analysis off and
no periods; `phase_bins`' schema names `aux_gate`. The dialog: the picture on top with the
ROI tools and the Frame slider, the trace under it with the standard trace tools, the
button row under the parameters, a region moved on the picture updating the trace, no
preview on opening a large movie (its trace from Calculate's result), the Remove choice's
effect said where it is made, the companion's tooltip, the controls at their own widths.
**2.1.1 2026-10-23** (increment 126, 0.9.30, Kai's rulings on 125): a length in seconds
that is a whole number of frames to within rounding is that number of frames (11.2 s on a
0.1 s clock is 112 frames, not 111.99999999999999 — arPLS, iterating to a tolerance, came
out 1e-5 apart), so the dialog's seconds step is the frames step to the bit. The dialog on
the standard frame: the parameters in two columns with the picture beside them, the button
row in the middle, the trace across the bottom with the result text to its right; a stage
switched off greys its parameters out; seconds by default on an item with a real clock, the
plot rescaling with the unit (the review: on a 1000/30 ms clock the dialog's 4-decimal seconds
were 111.999 frames, 1.45e-4 from the bare step — the dialog now records a shown length that is
a whole number of frames as exactly that; the kit's "uncalibrated" scene, a step of 1 in an
index unit, came up in fake seconds — the viewer's own rule decides; the result's note keeps
its lines; the standard tool strip in two columns beside the trace, so the dialog's minimum
height is 812, not the strip's 1056).
**2.1.2 2026-10-25** (increment 139): the shared noise model — an analog detector's photon
pulses, each pixel's own noise. **2.2.0 2026-10-26** (increment 140, Kai's combined test D2,
D4, N3): the black level estimated per channel by default (`black_level`), the glitch bar at
least one photon pulse, a line scan's neighbourhood in pixels with a budget of nb_max², the
note on a baseline that follows slow changes; the dialog's black level row, the region's
flags as bands or strips, the result's note whole. **2.3.0 2026-11-02** (increment 149, E6,
Kai's ruling): `frame_action` — a whole frame the rule flags is written missing (NaN; photon
data: its photons dropped) by default, its own action beside `spike_action` (isolated spikes
stay flagged); `spike_out` and the photon thinning choose the action by the flag's kind; the
note says what the whole frames became; the dialog's whole-frames row carries the choice.
Tests: `MissingFrames.DetrendWritesAFlaggedWholeFrameMissing` (`test_missing_frames.cpp`: a
flash written missing, `frame_action: flag` leaving it, an isolated spike left alone).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
