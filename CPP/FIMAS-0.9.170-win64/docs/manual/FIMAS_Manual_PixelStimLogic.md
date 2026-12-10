# Stimulus-locked activity map (PixelStimLogic)

**What it does.** You have a functional movie — ΔF/F₀, ΔG/R or plain intensity
— and you know *when* the stimuli were given: a test pulse at 96 s, a tetanus at
191 s, a drug from 150 s. For every pixel and every one of those epochs it
measures the response against that pixel's own level and noise just before the
epoch, decides whether the pixel responded, and combines the decisions across
the epochs: which pixels respond to the second stimulus but not the first, to
both, to neither. The result is a map with the movie's own pixels, whose logic
planes are also **masks** for further processing.

**When to use it.** Mapping responses to a known protocol across a field of
view. It is the supervised counterpart of the event finders: Eventfinder2D
finds events at *unknown* times and writes an event table; this one measures
at *known* times and writes a map. Two entry points, one core.

**Before it.** Make the movie you want to map first: dF_R for ΔF/F₀ or ΔG/R
(ratio), and **Detrend** for bleaching and periodic / semi-periodic movement —
neither is corrected here. A local baseline handles most of a slow drift on its
own (see *Baseline* below), but a trend running *through* an epoch window reads
as a response, and Detrend is where it is removed.

**Output.** One parameter item, `<item>_stimlogic`, with the movie's spatial
dimensions (and Z and channel) and one plane per quantity:

| plane | meaning |
|---|---|
| `<label>_dF` | the readout minus F0 (mean: the level over the window; peak: the extreme sample; area: Σ(F − F0)·dt) |
| `<label>_dFF0` | `<label>_dF` / F0; NaN where F0 ≤ 0 or below *Min F0* |
| `<label>_z` | the response against the pixel's own null (its baseline noise): the decision statistic |
| `<label>_resp` | 1 where the pixel responded to that epoch (z beyond the threshold in the chosen polarity), 0 otherwise |
| `F0` | the pre-stimulus level (the mean of the epochs' baselines) |
| `noise` | the baseline SD (the mean over epochs) |
| `trend` | the pre-stimulus slope, in units per frame — a diagnostic of drift through the window, not a correction |
| `code` | Σ 2^e over the epochs the pixel responded to: 1 = the first only, 2 = the second only, 3 = both… |
| `n_resp` | how many epochs the pixel responded to |
| `logic` | the *Logic* expression evaluated on the response flags (only when one is given) |

`<label>_resp`, `n_resp`, `code` and `logic` are the **logic maps**. To use one
as a region: the dialog's **Mask ROI onto the source** button thresholds a
`_resp`, `n_resp` or `logic` plane (≥ 0.5) into a MASK ROI on the source movie
through the ROI manager, or use the ROI
manager's own *Threshold mask* on any displayed plane. The note on the result
lists the epochs as resolved (seconds and frames), the fraction of pixels that
responded to each, and every warning (an epoch outside the movie, a clamped
baseline, a baseline that overlaps the previous epoch's window).

## At a glance

**What it is for.** PixelStimLogic takes a functional movie and a protocol of
stimuli at known times. For every pixel and every epoch it measures the
response against the pixel's own pre-stimulus level and noise, decides whether
the pixel responded, and combines the decisions across the epochs. It reads
dense movies, a scatter table binned to its grid, and photon (SPC) data as
photon counts per element per frame.

**When to use it — and when not.** Use it when the stimulus times are known.
For events at unknown times use `Eventfinder2D`, which writes an event table.
Bleaching and periodic movement are not corrected here: run `Detrend` first,
and `dF_R` first for a ΔF/F₀ or ΔG/R map. It refuses a run with no `onsets`, a
`logic` expression that does not compile, and a movie of fewer than 5 frames.

**Choosing the parameters.** `onsets` (in `units`) come from the protocol, or
from an aux TTL channel through the dialog's timing tool. `durations` and
`readout` go together: `mean` with a long window for a sustained response,
`peak` with a short one for a brief transient. `baseline` is the length before
each onset that gives F0 and the noise: at least 3 frames, 10 or more for a
sound noise estimate, 30 or more for the peak readout, and short enough not to
reach into the previous epoch's window. `z_threshold` is the decision: 3 is
about 1 false response per 740 quiet pixel-epochs one-sided, and more with a
short baseline. `logic` is needed only for a combined mask such as
`stim2 & ~stim1`. *Dialog* below takes each in turn. The rest are in the
*Parameter reference* below.

**What you get, and how to read it.** One item, `<item>_stimlogic`, with the
planes listed under *Output* above: per epoch `<label>_dF`, `<label>_dFF0`,
`<label>_z` and `<label>_resp`, then `F0`, `noise`, `trend`, `code`, `n_resp`
and `logic`. The note gives the epochs as resolved, the fraction of pixels that
responded to each, and every warning. Three readings go wrong. With
`readout: peak`, `dF` on a quiet pixel is the noise's own maximum; the decision
is in `z`. An epoch outside the movie gives NaN planes, not "no response". A
trend running through an epoch window reads as a response; the `trend` plane
shows it.

## Dialog

**Units.** Seconds on the movie's frame time, or frames. A movie with no frame
time has only frames, and a recording in seconds cannot be restored on it
(amber banner).

**Epochs.** One row per stimulus: a *label* (an identifier: it names the
planes, `hfs_dF`, and is a symbol of the logic expression), the *onset*, and
the *duration* of the window read after it (0 = up to the next onset, or the
end of the movie). Add and remove rows, or press **← from timing** to take the
timing tool's starts (labels stim1, stim2, …, the *duration* box).

**Stimulus timing** (right). The shared timing tool: a trace in real time from
the *image mean* per frame, an *aux channel* recorded with the movie (a TTL, an
electrophysiology trace), or an *imported ASCII* file; **Detect** runs the core
peak finder on it (prominence in units of the trace's noise, a minimum spacing);
click the trace to add a start; the starts line stays editable. Every epoch's
baseline (grey) and window (blue) are drawn on the trace exactly as the
operation will read them.

**Baseline (F0 and noise).** *local* — each epoch's F0 is the mean, and its
noise the SD, of the *Before each onset* window just before that epoch. This is
the default because a movie bleaches: measured on a 5-minute slice recording
losing ~20 %, a global window at the start read the tetanus response as −4.6 %
(median pixel) where the local window read +7.2 %. *global* — one window for
every epoch (the 1.1.0 behaviour, kept for stored runs). At least 3 baseline
frames; 10 or more make the noise estimate sound.

**Readout.** *mean* — the level over the window, for a sustained response.
*peak* — the extreme sample, for a brief transient: `dF` is that sample minus
F0, which on a quiet pixel is the noise's own maximum (+2.5 σ over a 100-frame
window, +1.5 σ over 10 — the 1.1.0 defect: every quiet pixel "responded"), so
`z` is the equivalent normal quantile of the *exact* tail of that maximum
(p = 1 − Φ(u)ⁿ): a quiet pixel reads z ~ N(0, 1) and the threshold keeps one
meaning for every readout; `dF` shows what was read, and the note states the
expected maximum. Give the peak readout 30 or more baseline frames — its false
responses come from the noise estimate (measured at z ≥ 3: 4.5 % from 10
frames, 0.8 % from 30, 0.4 % from 50; the note warns below 30). *area* —
Σ(F − F0)·dt.
Measured on a 5-frame +8 σ transient in a 50-frame window: peak reads dF ≈ 8 σ,
the mean reads 0.8 σ — the readout chooses what `dF` means, and both decide
(the mean's null over 50 frames is 0.2 σ).

**Polarity.** An increase (one-sided z), a decrease, or either (two-sided).

**Responds at |z| ≥.** The decision. One-sided, 3 is 1 false response per 740
quiet pixel-epochs for a known noise; with the noise estimated from the
baseline the null is a t rather than a normal — measured on a quiet 128×128
movie (mean readout, z ≥ 3): 0.77 % from 10 baseline frames, 0.29 % from 30,
0.21 % from 50. 4 is about 1 per 31 000.

**Min F0 for dF/F0.** A dark pixel's ratio is noise: dF/F0 is NaN below this.

**Logic.** An expression over the epoch labels with MATLAB operators — `&`,
`|`, `~`, `<`, `<=`, `>`, `>=`, `==`, `~=` and the functions `and`, `or`,
`xor`, `not` — evaluated per pixel on the response flags: `hfs & ~test` is the
mask of pixels that respond to the tetanus but not to the test pulse. The
symbols available are listed under the box; an epoch outside the movie makes
the plane NaN, not false.

**Region mean through the op.** The table under the parameters reads the mean
trace of the ROI manager's selected region (or the whole image) through the
operation's own core function: its F0, dF, dF/F₀, z and decision are exactly
what Apply computes per pixel. Tick *Restrict to selected ROI* to compute the
map inside the region only (NaN elsewhere).

**Calculate / Apply.** Calculate shows the map in the pane without saving it;
Apply saves it (or updates the result in place when the dialog was opened on
one). **Mask ROI onto the source** turns the chosen logic plane (≥ 0.5) into a
MASK ROI on the source movie, at the displayed Z when there are several.

**Tips.** Give the epochs real names — the planes and the logic read better.
Use the aux TTL channel for the onsets when the file has one. Keep the baseline
short enough not to reach into the previous epoch's window (the note warns if
it does). For a slow response after a tetanus use *mean* with a long window;
for a single AP-evoked transient use *peak* with a short one.

<!-- examples:begin PixelStimLogic -->
## Worked examples on the template data kit: PixelStimLogic

No worked example on the kit yet.

<!-- examples:end PixelStimLogic -->










<!-- parameters:begin PixelStimLogic -->
## Parameter reference: PixelStimLogic 2.0.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `baseline` | number | `10.0` |  | Local baseline: the length before each onset used as that epoch's F0 and noise, in units |
| `baseline_mode` | string | `"local"` | `local`, `global` | local = the `baseline` before each onset (bleaching-safe); global = one window (`global_range`) for every epoch |
| `column` | integer | `-2` |  | A non-temporal inner axis (TCSPC / parameter): -2 auto (decay summed to intensity, parameter plane 0), -1 sum, >= 0 that plane |
| `durations` | array of number | `[]` |  | Length of each epoch's window from its onset, in units; one value applies to all; 0 or absent = up to the next onset (or the end of the movie) |
| `global_range` | array of number | `[0,0]` |  | The global baseline window [lo, hi) in units (baseline_mode = global) |
| `labels` | array of string | `[]` |  | Name of each epoch (an identifier: it names the planes and is a symbol of `logic`); absent = stim1, stim2, ... |
| `logic` | string | `""` |  | Optional expression over the epoch labels, e.g. stim2 & ~stim1 — a 1/0 plane `logic` (NaN where an epoch is unmeasured) |
| `min_f0` | number | `0.0` |  | dF/F0 is NaN where F0 is below this (and wherever F0 ≤ 0): a dark pixel's ratio is noise |
| `onsets` | array of number | `[]` |  | Onset of each epoch (stimulus), in units |
| `polarity` | string | `"positive"` | `positive`, `negative`, `both` | Direction of a response: an increase, a decrease, or either (two-sided z) |
| `readout` | string | `"mean"` | `mean`, `peak`, `area` | What is read in the window: the mean (a sustained response), the extreme sample (a transient; dF includes the noise's maximum, z is the exact tail of that maximum), or the area Σ(F−F0)·dt |
| `rois` | array of object | `[]` |  | Restrict to these regions (the viewer's Restrict to selected ROI); elsewhere the planes are NaN |
| `units` | string | `"s"` | `s`, `frames` | Unit of every time below: seconds on the frame-time calibration, or frame indices |
| `z_threshold` | number | `3.0` |  | A pixel responds to an epoch when its z is beyond this (3 ≈ 1 false response per 740 quiet pixel-epochs one-sided) |
<!-- parameters:end PixelStimLogic -->

<!-- speed:begin PixelStimLogic -->
## Speed and threads

**Uses every compute thread** — the pixels are shared among the threads.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end PixelStimLogic -->

## Design & implementation

*(rough-built 2026-06-05; fine pass — reduce mode 2026-06-08; **2.0.0 — §3.6
increment 49, 2026-09-26: seconds, local baseline, noise + decision, the logic
planes, the shared core and timing tool, the dialog**)*

**Purpose (Kai, 2026-09-26).** "An activity map that is pixel based on a
timelapse of df/f0, dg/r or just df" — not dissimilar to Eventfinder2D, which
makes an event scatter table, whereas this makes a same-dimension *logical* map
that can serve as a mask for further processing. Two different purposes, two
entry points. Bleaching and periodic / semi-periodic movement are Detrend's
corrections, not this operation's.

**Core.** `core/include/fimas/ops/stim_response.h`, shared by the op and the
dialog (live == Apply): `Params` (the protocol), `resolve()` (the protocol onto
the frame axis — half-open windows `[onset, onset + duration)`, the baseline
`[onset − baseline, onset)`, clamping and every warning), `respond()` (one
element's trace → per epoch F0, SD, the readout, dF, dF/F0, z, p, the flag, the
pre-stimulus slope), `planes_of()` / `write_planes()` (the output layout, the bit
code, the count, the logic), and `max_of_n_normals(n)` — the mean and SD of the
maximum of n standard normals by quadrature of the order-statistic density
(E₁₀₀ = 2.5076, E₁₀ = 1.5388), quoted in the note. The z of the mean / area
readouts is (mean − F0) / (sd √(1/n_w + 1/n_b)); the peak's is the equivalent
normal quantile (`normal_quantile_of_tail`, Acklam + one Newton step) of the
exact tail of the maximum, p = 1 − Φ(u)^n_w with u = dF / (sd √(1 + 1/n_b))
(`max_tail_p`; the two-sided form for polarity *both*) — a Gaussian z on the
maximum, (dF − E_n·sd) / (sd √(V_n² + 1/n_b)), was measured first and fired on
1.5 % of quiet pixel-epochs at z ≥ 3 with a 50-frame baseline (skewed tail +
the E_n-amplified sd error); the exact tail brings it to 0.42 %, the rest being
the sd estimate (0.21 % for the mean readout, a t49 tail). The logic expression is
`ops/expr_eval.h`'s `Program` over the epoch labels — increment 49 added
comparison and logical operators to that shared evaluator with MATLAB
precedence (`|` < `&` < comparisons < `+ −` < `* /` < unary < `^`); comparisons
are false on NaN (IEEE), the connectives propagate NaN. MapFunc inherits them.

**Operation (2.0.0).** 5-arg `execute` with progress and cancel; rows (c, z, y)
in parallel through `parallel_rows`; the trace per element through `AxisSampler`
along T (a FLIM decay summed to intensity, a parameter axis at plane 0, or
`column`); ND, a binned scatter table (§3.9), or SPC through the photon counts
per element per frame (`spc_counts_grid`); ROI restriction (`rois`, NaN
outside; RoiContract OptionalRestrict / Mask); `help_text` with a heading per
parameter. A stored 1.1.0 run (`stim_starts` in frames, `stim_duration`,
`baseline_range` [lo, hi] *inclusive*, `reduce`) is read as the same protocol in
frames with the global baseline [lo, hi + 1) — the planes are the new ones, so
the version is MAJOR. Output name `<item>_stimlogic` (unchanged).

**What the 1.1.0 survey measured** (`claude/stage3-6-increment49-…`): the global
baseline on a bleaching movie (−4.6 % vs +7.2 % for the HFS epoch); `peak`
reading +2.5 σ on every quiet pixel over 100 frames and +56 % dF/F₀ median on
the real movie; no noise and no decision; two window conventions in one op
(baseline inclusive, stimulus half-open); the defaults on a 200-frame movie
giving four all-NaN maps in silence; `normalise` leaving F0 = 0 un-normalised
and flipping the sign under F0 < 0; no help, no ROI, no SPC, a dialog without
the `reduce` control or `load_params`. All addressed above. Also measured, and
NOT done here: a per-epoch linear extrapolation of the pre-onset slope makes
the ramp worse (a 50-frame slope run 100 frames ahead amplifies noise: 27 → 49 %
of pixels falsely negative), and the existing Detrend's default arPLS removes
the HFS response along with the ramp (41.5 → 1.7 % responding) while its
exp / biexp modes leave the ramp — a *protocol-aware* bleach fit (the epochs
excluded) is Detrend's item.

**Dialog.** `PixelStimLogicDialog` on the §8 frame: the protocol (units, the
epoch table, baseline, readout, polarity, threshold, min F0, the logic line
with live validation), the live readout table (the region's mean trace through
`ops::stim::respond`), the shared `StimTimingTool` (right; the bands from
`ops::stim::resolve`), the `AnalyserPane` for the map, and the Mask ROI action
through `OpDialogBase::roi_mask_creator_` (the same sink as Phasor's *Make
ROI*). `load_params` restores a 2.0.0 or a 1.1.0 recording and returns false on
seconds without a frame time or a logic expression that does not compile.
Object names `pixelstimlogic_units/epochs/dur/blmode/baseline/glo/ghi/readout/
polarity/zthr/minf0/logic/live/status/mask_plane/mask_btn`, and the tool's
`pixelstimlogic_src/aux/starts/detect/prom/mindist/trace`.

**The shared timing tool.** `tools/fimas_viewer/src/stim_timing_tool.{h,cpp}`
— PSLocalisation's interval-timing group (source combo, aux, ASCII import, the
trace, Detect with the core peak finder, add-by-click, clear, the starts line,
prominence and spacing) lifted into one widget used by both dialogs;
PSLocalisation keeps its own meaning of an interval (its length) and prepends
its baseline interval after Detect through the tool's `detect_post` hook.
Behaviour unchanged there (harness: default starts, typed starts, Detect + the
prepended baseline, `load_params` — all through the tool).

**Tests.** `tests/core/test_pixelstimlogic.cpp` (12): canApply; a 1.1.0
recording means the same protocol; the window conventions in seconds, duration
0, broadcast, labels; local vs global on a bleaching trace (+ the `trend`
plane); the null false-response rate for mean and peak (< 0.6 % / < 1 % at
z ≥ 3 on 12 288 quiet pixel-epochs — measured 0.21 % and 0.45 % on 49 152 —
median z at 0, the peak dF's median at E₅₀·σ); a 5-frame transient through peak and mean; the logic planes and an
expression, a bad expression refused; an epoch outside the movie reported;
min F0, F0 ≤ 0, polarity negative / both; ROI restriction; SPC == ND; help
headings and describe_params. `tests/core/test_expr_eval.cpp` +2 (the logic
operators, batch == scalar). Sandbox harness gui49 (35 checks): the dialog's
widgets, live == core on the mean trace, Apply → planes, Mask ROI onto the
source, load_params round trip / a bad logic / a 1.1.0 recording, the timing
tool's Detect → *from timing*, an uncalibrated item, and PSLocalisation through
the shared tool.

**Open.** Trial sets (the same protocol over trials → pool the per-trial
responses); a protocol-aware bleach fit in Detrend.

**History.** 1.0 (2026-06-05) — per-stimulus mean minus a global baseline,
frames, `normalise`. 1.1.0 (2026-06-08) — `reduce` = mean | peak. 2.0.0
(2026-09-26) — as above.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
