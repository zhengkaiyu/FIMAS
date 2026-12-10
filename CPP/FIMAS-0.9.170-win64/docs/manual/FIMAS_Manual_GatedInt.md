# Gated intensity (GatedInt)

**What it does.** Collapses each pixel's decay into a single number using one or
two time windows ("gates"). With one gate it reports the intensity in that
window; with two gates it reports the **late/early ratio**, a quick lifetime
contrast that needs no fitting — longer lifetimes put relatively more signal in
the late gate, so the ratio rises.

**When to use it.** For fast lifetime-style contrast across an image, live
previews, or when photon counts are too low for a fit. The two-gate ratio is
the classic "rapid lifetime determination" readout.

## At a glance

**What it is for.** GatedInt reduces each pixel's decay to one number: the mean
or sum of the counts in a time window (a gate), or the ratio of two gates. It
works on dense images and on photon (SPC) data that have a TCSPC (decay) axis.
Every other axis is kept.

**When to use it — and when not.** Use it for fast, fit-free lifetime contrast,
including at photon counts too low for a fit. For lifetimes in ns use `ExpFit`;
for a fit-free lifetime plot use `Phasor`. The operation refuses an item with
no TCSPC dimension (point tables included), and refuses a `gate2` that selects
no bin of the decay axis, saying which window was asked of how many bins.

**Choosing the parameters.** `gate2_ns` is the numerator and by convention the
late window, down the tail. `gate1_ns` is optional; giving it turns the result
into the ratio, and by convention it is the early window near the peak. Place
both by eye on the decay preview in the dialog. On data with no time
calibration use `gate2_bins` and `gate1_bins`.

**The gates when none is named** *(1.5.0)*. They are time windows measured from
the peak of the item's summed decay: **gate 2 is peak + 3 ns to peak + 9 ns**
(cut at the end of the trace) and **gate 1 is the peak to peak + 3 ns** - the
late window over the early one, with no bin in both (in whole bins: 3 ns and
9 ns each rounded to a number of bins, gate 2 starting on the bin after gate 1's
last). A step that names no gate
2 runs that gate 2; `ratio: true` with no gate 1 divides it by that gate 1. The
note names the peak, the bins and their times. Because the peak is each item's
own, a step that leaves the gates out follows each file of a batch. Where the
windows cannot be said in time - the axis has no time step, its bins are
coarser than 2 ns, or the trace ends before peak + 3 ns - the stretch from the
peak to the end is split 1 : 2 instead, and the note says so and which. Two
edges: an item with no counts has no peak, and bin 0 is taken (the note says
so); with the peak on the very last bin there is one bin for both gates, and a
`ratio` then reads 1 - the note and the batch log say that too. The peak is the
whole item's, every frame and channel summed, also when `rois` restrict the
map; two detector blocks of one file each have their own (on
`cell1-para_045.sdt` bins 46 and 47, so their gates lie a bin apart). *(1.4.0 took bins 35 % to 85 % of the axis for
gate 2; on SPC-830 recordings whose decay peaks at bin 47 of 256 the dialog's
gate 1, bins 13 to 38, lay before the pulse.)* Keep `reduce` at `mean` for a
ratio, so that the result does not depend on the gate widths; choose `sum`
when photon counts are wanted. Turn `error` on when counts are low. Raise
`bin_radius` when the map is too noisy to read (image and photon data alike
since 1.6.0). The rest
are in the *Parameter reference* below.

**What you get, and how to read it.** One new item with the decay axis replaced
by a single plane: `gate2` (the average per bin with `mean`, the integrated
count with `sum`) or `gate2/gate1` (a ratio). With `error` a second plane,
`rel_err`, holds the Poisson relative error from the raw gate counts. The note
records the gates as resolved bin numbers and any substitution the operation
made. Three things are commonly misread. `normalise` has no effect on a ratio.
A blank (NaN) ratio means the early gate had no signal. A `gate1` that covers
no bin of the decay axis is dropped, and the result is the single-gate `gate2`,
not a ratio; the note says so in words ("this is the SINGLE-gate value, not a
ratio") and the plane is named `gate2`. See *Tips* below.

## In detail

**Output.** A new data item, `<input>_gated_int` or `<input>_gated_ratio`, with the
decay axis replaced by one plane: `gate2` (one gate) or `gate2/gate1` (ratio), plus
`rel_err` with **Error** on. Every other axis, channels included, is kept.

**Dialog parameters.**

- **Gate 2 / Gate 1** — the time windows (in ns, or bin indices if timing isn't
  calibrated). Gate 1 is optional: press **Ratio ÷ gate 1** to show its row and
  get the ratio. Typically gate 1
  is an early window near the peak and gate 2 a later window down the tail.
- **Normalise** — `none`, `total` (divide by the pixel's total counts), or
  `peak` (divide by the peak-bin value). This only affects the single-gate
  output; in ratio mode it cancels out.
- **Reduce** — `mean` (default) averages the counts within each gate, which
  makes the ratio independent of how wide you make the gates; `sum` gives the
  raw integrated photon count instead.
- **Error** — when on, the result carries a second value, the relative error
  (noise) of the gated value or ratio, worked out from the raw photon counts.
  Use it to judge which pixels are trustworthy, or to threshold out noisy ones.
- **Neighbourhood bin** — sum each pixel's decay over a square window before
  gating, the same trick as binning the cursor but without a separate Bin step;
  the picture keeps its full resolution. The first thing to reach for when a
  gate map is too noisy to read. On photon data the photons of the window are
  counted *(1.6.0; until then the bin was ignored on photon data and the result's
  note said so)* — on sparse photon data it is also what gives most pixels a
  ratio at all. *(0.9.105)* It is the same value as the **main
  viewer's cursor bin**: set it here and the viewer's binned cursor follows,
  change the cursor bin in the viewer and this row — and the live map —
  follow, so the decay under the cursor is always the one the map's pixel is
  made of. The dialog comes up with the viewer's cursor bin as it stands. A
  result you re-open keeps the bin it was made with, whatever the cursor's.
- **Region (source)** — beside the source's picture: *Cursor pixel*, *Whole
  image*, or a ROI of the source. The row picked is the region the decay and
  the readout are of; a ROI picked there also restricts the calculation
  (everything outside comes back blank). **Region (map)** — beside the map: the
  map's own regions, for looking at the decay behind a part of the map (see
  *Two pictures* below).

Because Normalise does nothing to a ratio, the three Normalise buttons grey out
as soon as you turn the ratio on, with a line saying why — they are live again
the moment you go back to a single gate.

**Setting a gate** *(0.9.85)*. Each gate row is `[start] – [end] [A] [P]`. On
**A** the row shows the operation's own gate for this item (above) and the step
does not name the gate at all. Three ways to set one, each of which puts A up:
type into the boxes (they stay live on A); press **P** and drag across the decay from one end of the
gate to the other; or drag an **edge of the gate's band** on the decay where it
stands (the blue band is gate 2, the amber one gate 1). Tick A again to go back
to the operation's gate. **Gates in:** says how a gate you set is shown and
recorded - *time (ns)*, the default, records it as a window in ns, so the step
gates the same stretch of time on data of another bin width (and the dialog
keeps the window when it follows the tree to such an item); *bins* shows bin
numbers on the rows and on the decay's axis and records bin numbers. An axis
with no time step has only bins.

**Two previews, and they answer different questions.** The trace at the top of
the dialog is the *source* region's decay with the gate bands drawn on it: that
is how you choose the gates. Beside it is the source's intensity, where you
choose the region. The image at the bottom is the *gated map* those
gates produce. With **Live map** ticked (it is, as the dialog comes up) the map
is recalculated a moment after the gates and the options stop changing; untick
it on data where that takes long, and press **Calculate** instead. That map is
the real result, not a sketch of it; it simply has not been added to the tree
yet, which is why it does not appear there until you press Apply. Adjust a gate
as often as you like. **Apply** keeps what you are looking at (and if you moved
a parameter since the last Calculate it quietly recomputes first, so you never
save a picture you did not see). **Close** throws it away.

**Two pictures, two sets of regions, one cursor** *(0.9.105, increment 160 — the
design of Exp Fit's, NTC's, Barycentric Mapping's and NC-PCA's dialogs).* Beside
the decay, top right, is the **source's intensity** as Gated Intensity reads it
(every pixel's decay summed, for the frame and channel the decay is read at);
under the action row is the **gated map** — the result you opened, or the map
of the gates as they stand. Each picture has its own draw tools and its own
region list:

- a region drawn on the intensity picture is a ROI **of the source** and joins
  the *Region (source)* list (Cursor pixel / Whole image / the source's ROIs) —
  it is on the main viewer and in the ROI Manager too;
- a region drawn on the map is a ROI **of the map** and joins the *Region (map)*
  list. It stays with the map: it is carried from one live map to the next, and
  kept with the result when Apply keeps it. *(Until 0.9.105 a region drawn on
  the map was a region of the source, and the map had none of its own.)*

The region **picked last, in either list**, is the one the decay and the readout
are of. The *source* list always keeps its selection — it is **the step's
region**: Whole image, or inside the selected source ROI, for Apply and for the
live map alike — and it is what the preview goes back to. A pick in the map
list only takes over the *decay* (the line under it says *the summed decay of
the map region …*); the map does not change, and a click in the source list, on
the row already selected too, takes the decay back. The **cursor is the main
viewer's**: it is drawn on both pictures, and a click on either moves it (and
the main panel's crosshair with it). On an item with several detector channels
the decay, the source's picture and the map are of the channel the main viewer
shows; the map's own *Channel* box follows it, and can be moved by hand.
Right-click a list to **copy, paste or delete** — the application's ROI
clipboard, so a region of the map can be pasted onto the source and one of the
source onto the map. On **Whole image** the region does not move by itself: the
ROI the Manager has selected is taken when the dialog opens on an item, and
after that only a selection you make in the Manager, or a pick here, changes it.

**The number under the decay** *(0.9.105)* is the operation's own rule on the
decay shown — the same function the map's pixels go through. Under **Cursor
pixel** it is *this pixel's value on the map of these settings* whenever the decay shown is one
map pixel's own: that is so as the dialog computes, on image and on photon data, because the
viewer's cursor bin and **Neighbourhood bin** are one value — and, *(0.9.106)*, on an image with missing
samples and on non-integer data too: the cursor's window is pooled by the operation's own sum. Where it is not,
the line says how the decay differs from the map's pixel: a re-opened result
whose bin is not the cursor's; a stack's planes (an image's are summed; of a photon stack one plane is read);
the channels of photon data. Under *Whole image*, a ROI or a map region it is the
value of that region's **summed** decay, a preview — the map is always computed
per pixel. With **Normalise peak** the decay is divided by its value at the
highest bin of the *item's* summed decay, as each pixel of the map is *(until
0.9.105 the line used the shown decay's own highest bin, and divided a decay
with no counts by 1 where the map has no value)*. Gated Intensity takes no
response (FIR), so the dialog has no FIR rows.

**Re-opening a saved map.** Double-clicking a result in the data tree just
displays it. **Alt**+double-click displays the image it was computed *from* and
re-opens this dialog with the gates it ran with, ready to re-tune. (It is the
source that comes up, because that is what the gates are judged against and what
the regions belong to. Alt rather than Ctrl, because Ctrl+click is how you
multi-select in the tree.) On a re-opened map **Apply — update tree** recomputes that map in place and
**Apply — new** saves the recomputation as a new item beside it; after *Apply — new* the dialog is on the new
item, so a further *Apply — update tree* re-tunes that one. If the new run does not start, is cancelled or
fails, the dialog stays on the map it was opened on *(0.9.107)*.

**Tips.** Prefer `mean` for ratios so changing a gate's width doesn't change the
contrast. If a ratio comes out blank, the early gate had no signal — widen it or
move it onto the rising/peak region. Turn on **error** when photon counts are low
to see where the ratio is reliable. A pixel with no photons at all comes back
blank (not zero) when you normalise, so a dark background is left out of any
average you take later rather than pulling it toward zero. Every result records
the gates that produced it in its note, in resolved bin numbers — so a saved map
answers "which gates was this?" without reopening the dialog.

<!-- examples:begin GatedInt -->
## Worked examples on the template data kit: GatedInt

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"gate2_bins":[0,1],"reduce":"sum"}
```

the first two decay bins summed: 1 + 3001. It returns: the first value = 3002.

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{"gate1_ns":[1.5,3.5],"gate2_ns":[3.5,5.5]}
```

the ratio of two 2 ns gates 2 ns apart: about exp(-2/tau) = 0.37 (the background lifts it a little). It returns: the median of the plane `gate2/gate1` = 0.367879 (within 0.03).

<!-- examples:end GatedInt -->










<!-- parameters:begin GatedInt -->
## Parameter reference: GatedInt 1.6.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_radius` | integer | `0` |  | Neighbourhood bin radius in pixels: each pixel's decay is summed over the centred (2r+1)x(2r+1) window before gating (like cursor bin) - no separate Bin step. Output keeps full resolution. Image data and photon data alike (photons since 1.6.0: the photons of the window are counted). |
| `error` | boolean | `false` |  | Add a 'rel_err' parameter: Poisson relative error of the value/ratio from raw gate counts |
| `gate1_bins` | array of integer | none |  | Gate 1 as inclusive bin indices (for an axis with no time step, or when the dialog's gates are in bins) |
| `gate1_ns` | array of number | none |  | Gate 1 window [lo, hi] in ns (optional, for ratio) |
| `gate2_bins` | array of integer | none |  | Gate 2 as inclusive bin indices (for an axis with no time step, or when the dialog's gates are in bins). A window wholly off the axis is refused |
| `gate2_ns` | array of number | none |  | Gate 2 window [lo, hi] in ns. With no gate 2 given (neither this nor gate2_bins): the summed decay's peak + 3 ns to peak + 9 ns, cut at the end of the trace - the dialog's gate as it comes up |
| `normalise` | string | `"none"` | `none`, `total`, `peak` | Scale each pixel's decay before gating: none (raw counts), total (divide by that pixel's summed counts - the gate value becomes a FRACTION of the pixel's photons) or peak (divide by that pixel's value at the image-wide peak bin; ND only, SPC falls back to total). Affects a SINGLE-gate result only: in ratio mode both gates are divided by the same per-pixel scalar, so it cancels exactly. A pixel whose denominator is not positive (dark, or all-NaN) yields NaN, not 0 |
| `ratio` | boolean | `false` |  | With no gate 1 named: divide gate 2 by the operation's own gate 1, the summed decay's peak to peak + 3 ns. A named gate 1 always makes a ratio |
| `reduce` | string | `"mean"` | `mean`, `sum` | Per-gate reduction: mean (width-independent ratio, MATLAB-faithful) or sum (integrated photons) |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end GatedInt -->

<!-- speed:begin GatedInt -->
## Speed and threads

**Uses every compute thread** — the pixels are shared among the threads (photon data: one pass over the photons, on one core).

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: two gates and their ratio on a 256 × 256 FLIM image of 256 bins: 0.029 s on one thread, 0.004 s on 14 (7×); on 20 million photons 0.18 s on any number. On a workstation with 16 cores (32 hardware threads): 0.036 s on one thread, 0.003 s on 32 (11×); the photons 0.16 s on any number.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end GatedInt -->

**A gate and the axis** *(1.4.0)*. A gate is the part of the window you gave
that lies on the decay axis; a window wholly off the axis is no gate, and a key
that begins `gate` and is not one of the four (`gate2_bin`, say) is refused by
name rather than read as "no gate given". For gate 2
the step is then refused ("gate2 [300, 400] bins selects no bin of this item's
decay axis (256 bins, …)"); for gate 1 the result is the single-gate value and
the note says so. This holds for windows in ns and in bins alike. It matters
when a step recorded on one item is replayed on another: until 0.9.85 the dialog
recorded its gates in bins, and before 1.4.0 a recorded gate beyond the end of a
shorter decay axis ran on that axis's last bin without a word. A gate recorded in
bins is also not a time window: replayed on data with a different bin width it
covers a different stretch of time - which is why the dialog records ns unless
*Gates in: bins* is chosen. On an axis with no time step the ns forms
are read as bins, and the note says so. What a run did other than what the step
asked - a ratio that came out a single gate, `normalise: peak`
on photon data, ns read as bins - is in the result's note (which also names `bin_radius` when one was used,
*1.6.1*) and, in a batch or at
the command line, the lane's warning.

**A missing sample** is left out of a gate *(1.3.1)*: `reduce: sum` over a gate whose every bin is missing is missing, not a measured 0; `bin_radius` pools the measured photons.

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on x, y, z and frames. When the decay bin width changes it goes out of date, however the gates were given *(0.9.134; Kai, 2026-12-01)*: its note states each gate's window in ns, and made again it states the new one — in 0.9.132 and 0.9.133 an image with both gates in bins was kept and went on stating the old window. See *A calibration passes down* in the main manual.

## Design & implementation

*(rough-built 2026-06-05; fine pass — Poisson error 2026-06-08; Stage 3 §3.6
analyser fine pass 2026-08-30, v1.3.0; first adopter of the shared analyser
frame 2026-08-31 — see `FIMAS_Final_Pass_Principles.md` §8; v1.3.1 (149b2): a summed gate of missing bins NaN; bin_radius pools the measured photons; ±Inf missing; v1.4.0 (155, Stage 4's A.2 pass, 0.9.84): a gate given in bins and lying wholly off the axis is no gate (each end was clamped on its own, so it became the last bin and ran); a step with no gate 2 is the dialog as it comes up, bins 35 % to 85 % of the axis (`default_gate2`, `ops/gate_bins.h`, one function for the operation and the dialog); the no-time-step reading of ns gates in the note; the step of the axis read as the dialog reads it; the result's calibration through `sync_calibration_from_dims`; v1.5.0 (155b, 0.9.85, Kai's rulings of 2026-11-14 - "the gate is peak to peak+3ns and second gate is peak+3ns to peak+9ns", "use the time in ns instead of bin. but keep the bin option", "click and drag to chose the interval ... allow like preview"): the gates a step does not name are time windows from the summed decay's peak (`default_gates`, replacing 1.4.0's `default_gate2`), with the 1 : 2 split where time cannot say it; `ratio`; each gate's times in the note; the dialog: the rows on A, *Gates in* time or bins, a band's edge dragged, the live map, a set gate's time window kept across a change of item; 0.9.105 (160, 2026-11-19; the operation stays 1.5.0 and no number moves): the dialog on the two pictures - the source's intensity with Region (source), the map with its own Region (map), one cursor - and the readout through the operation's rule for one decay, which moved from the plugin into `ops/gate_bins.h` (`gate_value`, `gate_norm`, `gated_value`); Neighbourhood bin one value with the main viewer's cursor bin on image data, and off on photon data - superseded before staging by v1.6.0 (160, Kai, 2026-11-19: "we should have pixel bin for photon counting data ... The bin for display should work on any data type, as well as operators and analysers"): `bin_radius` on photon data - each pixel counts the photons of its (2r+1)² window, plane by plane, cut at the edge (it was ignored there, with a note); the row on and linked to the viewer's cursor bin on photon data as on an image; image data and every step without `bin_radius` untouched; v1.6.1 (160b, 0.9.106, the independent review of 160): the note and the one-line summary name `bin_radius`; the radius cut to the image's larger side (a crash at 2 147 483 646); an unassigned photon (position 0xFFFFFFFF) left out; the dialog's cursor readout through the operation's own pool, so it is the map's cell on images with missing samples and on non-integer data; the box no longer takes the viewer's cursor bin during *Apply — new* on an inspected result; 160c (0.9.107, the review of 160b; the operation unchanged): an *Apply — new* ends on the new result, or back on the inspected one when nothing was made; the box before a click takes the bin of the panel that shows the item; the tests' gaps closed; 160d (0.9.108, the review of 160c; the operation unchanged): a run in flight lands where it was started when the dialog is pointed at another result meanwhile; a hidden panel's cursor bin is not taken; three assertions the review's mutants passed; 160e (0.9.109, the review of 160d; the operation unchanged): no hidden panel's bin before a click on any route; the batch warning tested; 0.9.108's claims corrected; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on x, y, z, frames; the decay bin width with both gates in bins (`test_calibration_down`); 0.9.134 (162he-b; Kai 2026-12-01, the review of 162he, M-3 (a)), the operation unchanged: not the decay bin width any more — the note states the gates' windows in ns and a kept item stated the old ones)*

**Purpose.** Gated intensity / gate-ratio imaging: reduce each pixel's TCSPC
decay to one number from one or two time windows ("gates"). A two-gate ratio
(late/early) is a fast, fit-free lifetime contrast — the classic
rapid-lifetime-determination readout.

**Inputs / outputs.** Input: any TCSPC item (ND or SPC; SPC counts events per
gate in one `O(N_photons)` pass). Output: `RESULT_ND` with the TCSPC axis
replaced by a single PARAMETER named `gate2` (single gate) or `gate2/gate1`
(ratio).

**Algorithm.** Per pixel: optional normalise (`none` / `total` = ÷Σbins /
`peak` = ÷value at the global peak bin), reduce each gate to one value
(`mean` = average per bin, default; `sum` = integrated counts), then output
`gate2` or `gate2/gate1`. Normalisation cancels in ratio mode, so it only
affects single-gate output. Gates may be given in ns (`gate2_ns`/`gate1_ns`) or
directly as bin indices (`gate2_bins`/`gate1_bins`); ns takes priority, and
falls back to bin indices when timing is uncalibrated. `resolve_gate`
(`ops/gate_bins.h`, shared with the dialog) keeps the part of either form that
lies on the axis and marks a window wholly off it invalid; `gate_given` tells a
gate that was not named (`default_gates`, from the summed decay's peak) from one that was named and
is unusable (refused, never replaced by the default).

**MATLAB delta (`op_GatedInt.m`).** Two correctness fixes brought the C++ into
line with the reference:
1. *Reduction was `sum`, MATLAB uses `nanmean`.* With sums, the two-gate ratio
   depends on the gate *widths* (`ratio_sum = ratio_mean · w2/w1`). `mean` is
   width-independent and is the physically meaningful "counts per unit time"
   ratio. Now `reduce` selects `mean` (default, MATLAB-faithful) or `sum`
   (integrated photons, the old behaviour).
2. *`peak` normalisation divided by a single global scalar* (the brightest
   pixel's total). MATLAB divides each pixel by *its own* value at the global
   peak bin. Fixed: a pre-pass finds the global peak bin from the summed decay,
   and each pixel is normalised by its value there.

**Fine pass (2026-06-08).**
- **Poisson error propagation.** `error:true` adds a second PARAMETER `rel_err`:
  the relative error of the value/ratio from the **raw** gate photon counts
  (independent of `normalise`/`reduce`) — single gate `1/√N2`, ratio
  `√(1/N2 + 1/N1)`. Gated-ratio FLIM is often photon-starved, so per-pixel SNR
  matters; this lets you threshold or weight by it. ND and SPC both supported.
- **Batch contract.** `describe_params` added, e.g.
  `g2=[5.000000,12.000000]ns g1=[0.500000,1.500000]ns (ratio) mean norm=none +err`.

**Parameters.** `gate2_ns` or `gate2_bins` (with neither, peak + 3 ns to peak + 9 ns
since 1.5.0; neither is marked required) / `gate1_ns` or `gate1_bins` (optional,
enables ratio), `ratio` (1.5.0: the ratio over the operation's own gate 1 when none is named), `normalise`
(`none`|`total`|`peak`), `reduce` (`mean`|`sum`), `error` (bool).

**Edge cases.** A `gate1` that was given but selects no bin of the decay axis →
the single-gate `gate2` result, and the note says it is not a ratio. `gate1`
sum/mean ≤ 0 → ratio is NaN (MATLAB, which only maps
±inf to NaN, would return a finite negative ratio from a negative early gate —
reachable only on background-subtracted data, and recorded here rather than
changed). Uncalibrated timing (`dt_ns ≤ 0`) → ns gates are treated as bin
indices (warning). A normalisation denominator that is not positive (a dark or
all-NaN pixel) → **NaN**, matching MATLAB's 0/0; before v1.3.0 the divisor was
replaced by 1 and the pixel read a confident 0, which drags any mean over a dark
background toward zero. SPC `peak` normalisation is unsupported (needs a full
histogram) → falls back to `total`, stated in the result's note and, in a batch, as the
lane's warning (1.4.0; no longer on stderr). ROI restriction emits NaN (both params) outside the index set. Zero
counts in a gate → `rel_err` NaN. One TCSPC bin, and an entirely NaN decay, are
both covered by tests.

**Performance.** Single pass over pixels (`O(N_pixels·n_t)`); SPC is one pass
over photons, and with `bin_radius` a separable window sum of the two or three
count grids (`box_sum_xy`: `O(cells)`, whatever the radius — on the 768 × 1018
`cell1_c17.spc` 8 to 20 ms more at any radius since 1.6.1, which sums the total's
window only where a value divides by it). No heavy maths — nothing flagged
for the optimisation pass.

**Future (noted).** `gate-from-FIR` — auto-place gate1 relative to the FIR/decay
peak (an `irf_peak` gate reference) when the FIR infrastructure lands.

**GUI.** `GatedIntDialog` is a live dialog: an item selector, both gate windows
as the standard range row over the TCSPC bins (0.2.174; `SlabSlider`s until then)
— `[start] – [end] [A] [P] = width` (0.9.85: the **A**, `RangePick::AutoMode::Both`), the boxes in ns (each bin's
time, stepped by a bin) or in bin numbers (*Gates in*), the width the bins they take × dt; **P**, then a drag across the decay
below sets the gate (one **P** down at a time), or an edge of a band dragged (`DecayPanel::set_window_editable_any`,
added for this dialog: the press takes the nearest edge of any band; a host that names one band is as before); a row on A
shows `default_gates` for the item (`put_auto_gates`; the peak from `phasor_summed_decay` + `decay_peak_bin`, one pass,
kept per item and per edit of it - the item's `last_modified`) and is not written into the step; a set gate is written as
its first and last bin's times with fifteen significant digits, which `ns_to_bins` turns back into exactly those bins (the
dialog cell checks every bin of TTT01's axis and of a 4096-bin axis of 3 ps; at ten digits 321 of the 4 096 bins of the
latter came back a bin short); a gate set in time goes back to A when the dialog follows the tree across the line between
an axis with a time step and one without; the unit is the user's (`user_bins_`: a pick in *Gates in*, or the unit of a
reopened step), which an item with no step does not change; the live map is a debounced press of Calculate (350 ms after
the last change; never while this dialog or any other runs an operation, while a P waits for its drag or a mouse button
is down, and only on an item with a decay axis); a P pick puts the plot's edge editing back for one band, so any-band
mode is set again as each P comes up; the ratio toggle, Normalise / Reduce / Error
as icon toggles, a neighbourhood-bin spin, and a `DecayPanel` preview of the region-summed decay with the gate bands
shaded, beside the source's picture and its region list (0.9.105: the base's two pictures, below; a region list with
ROI draw icons until then).
`load_params` restores every one of those from a recorded result, so
Alt+double-clicking a GatedInt result re-opens the operation as it ran (§3.6 — the
first analyser dialog that actually does; see below).

**Stage 3 §3.6 (2026-08-30, v1.3.0).** The pass that put the *number* on trial.

1. **The arithmetic is right.** The gate ratio of a known mono-exponential
   matches the closed form to 7.3e-8 relative — F32's limit. Pinned by
   `RatioMatchesClosedFormOnKnownDecay` against the `fixtures36.h` decay, whose
   every gate mean is an exact rational rather than a golden number.
2. **★ The SPC path assumed z = 0.** A photon carries ONE frame counter, and
   with a Z axis it encodes both the temporal frame and the plane
   (`frame = t_frame·nZ + z`, the convention `SPCEventTable::decompose_frame`
   states). `gated_int_spc` read it as a bare frame, dropped every photon whose
   counter reached `n_frames`, and wrote every result into plane 0: measured on
   a 3-plane fixture, **60 photons of 468 survived — 12.8%** — with planes 1 and
   2 left empty and nothing reported. Fixed by splitting the counter through the
   new shared `spc_split_frame()` (`ispc_event_table.h`), so the counters and the
   output are both indexed by z.
   *Not reachable from today's loaders* — both SPC loaders build XY/XYT scan
   dims only, `Permute` refuses a T→z relabel with no Z axis, and
   `scan_dims_mutable()` is documented as origin/label, never sizes — so this is
   latent until a Z-capable photon source lands. **The same hole is open in
   `Intensity`, in `SPCEventTable::to_ndim_array()` (which keeps all the photons
   but also piles every plane into z=0, so the densified and event-native paths
   give two different wrong answers), and in the `at(x, y, 0, f, c)` shape used
   by NTC, dF_R, ExpFit, ImEntropy, Detrend and AdaptiveBin** — a cross-cutting
   §3.6 item, each in its own increment (all since closed: each now splits the
   counter with `spc_split_frame()`).
   *Why it survived:* `fixtures35.h` has no SPC case with a Z axis. `fixtures36.h`
   adds one.
3. **A normalised empty pixel now reads NaN, not 0** — see Edge cases.
4. **`normalise` does nothing in ratio mode**, measured (none/total/peak return
   bit-identical ratios) and pinned by `NormaliseDoesNotChangeARatio`. Now said
   in the schema, in `help_text`, in the result note, and shown by greying the
   row in the dialog.
5. **First `help_text()` of the 28** — a `### ` section per schema property, and
   the batch contract is exercised (`BatchContractIsComplete` drives every
   property from JSON alone and fails if a property has no heading), not assumed.
6. **`GatedIntDialog::load_params`** — every control build_params writes is read
   back, ROI matched structurally, and a recorded ROI that no longer exists
   returns false so the honest amber banner shows.

### 0.9.105 — the dialog on the two pictures, and the bin on photon data (160, 2026-11-19). GatedInt 1.6.0.

Two things, kept apart: the dialog on the design moves **no number** (first four points; measured against 0.9.104
to the bit); `bin_radius` on photon data **moves the photon steps that hold a `bin_radius`** and nothing else
(last point).

Kai, 2026-11-17, on the audit of the FLIM analysers' dialogs (only Exp Fit had the design of 153c): *"The cursor/ROI
design should be consistent throughout. The function of the cursor/roi selection and creation is clear for preview
and assessment. So selection of cursor/roi in the preview images should match as well as corresponding traces and
plots (scatter)."* Gated Intensity is the fifth dialog on it (Exp Fit 153c, NTC 157, Barycentric Mapping 158b,
NC-PCA 159b); Phasor and RT / RT phasor follow.

- **The base's two pictures** (`OpDialogBase::enable_two_pictures`, `op_dialog_pictures.cpp` — no code of the
  design is the dialog's own): the source pane (`src_pane_`, an `AnalyserPane` with the LUT hidden) beside the decay,
  its list the dialog's `roi_list_` under *Region (source)*; the frame's map pane with *Region (map)*;
  `pictures_scene_changed()` in the scene handler, `pictures_target_changed()` in `on_target_changed`,
  `pictures_preview_ready(ids)` in `on_preview_ready`, `drop_picture_outlines()` on close; the hooks
  `refresh_source_roi_list` (the list's own shape: Whole image on a fresh target, the Manager's selection only when
  the list is first built for an item — `fallback_first_build_only`, as NTC since 157) and `pictures_region_changed`
  (the decay and the readout again, and the live map: a pick in the source list is the step's `rois`, a pick in the
  map list is not in the step, so the map shown is still current and nothing is recalculated).
- **The live map and the map's regions.** Every live recalculation drops the Calculate preview and makes another:
  the base carries the map's regions and the pick from the dropped preview to the next (`keep_map_carry` /
  `apply_map_carry`), so a region drawn on the map survives a moved gate. The pane's hint follows *Live map*
  (`map_hint`).
- **The decay of a map region** is its pixels' decays summed on the source (the map keeps the source's x-y grid);
  `picked_map_roi()` is read first where the preview region is built, then the cursor row, then the source ROI.
- **The readout is the operation's rule** (the Developer Guide's standing line for a readout that must be the map's
  cell): `gate_value` (verbatim), `gate_norm` and `gated_value` in `ops/gate_bins.h` are the body of
  `gated_int_nd`'s pixel loop, moved; the plugin calls them and so does `update_gate_overlay`. `normalise: peak`
  divides at the highest bin of the item's summed decay (`norm_peak_bin`: `phasor_summed_decay`, the same sum in
  the same order as the operation's own pass, then the first maximum — not `decay_peak_bin`, which smooths);
  photons read `peak` as `total`, as the operation does. Measured before staging: 144 stored steps on Kai's
  `cell1_-075um.sdt` (both blocks unbinned and binned 8 × 8, the two detectors as channels), `TTT01.sdt`,
  `cell1_c17.spc` and two twins — every value and every note identical to 0.9.104 to the bit; the dialog's own steps
  (15 states of the form on four items, 60, the viewer's cursor bin at 0) the same strings and the same maps as
  0.9.104's dialog in 59, the sixtieth the bin on photons (next point).
- **Neighbourhood bin is the main viewer's cursor bin** (Kai, 2026-11-19, asked whether it should follow as in NTC,
  Exp Fit and Phasor: "yes"). Exp Fit's and Phasor's link, both ways: a value set in the dialog goes to the viewer
  (`cursor_bin_setter_`, `bin_syncing_` against the echo); the viewer's comes into the box and the slider at every
  cursor move, when the dialog opens and when it takes up another image (`follow_cursor_bin`), and the live map
  follows; not while a result is inspected (the box is the stored step's `bin_radius`); a restored step's
  `bin_radius` is set quietly — 0 when the step holds none, which until 160 left the box as it was — and, when
  the dialog computes, given to the viewer so that the next cursor move does not put the old one back. **So a
  step made from the dialog holds `bin_radius` = the viewer's cursor bin**: with the cursor bin at 0, as the
  viewer comes up, the dialog's steps are 0.9.104's (measured: 59 of 60, below); at 2, the step as the dialog
  comes up is `{"normalise":"none","bin_radius":2}`. On photon data the link is the same (next point).
- **`bin_radius` on photon data — GatedInt 1.6.0** (Kai, 2026-11-19, on the row being off there: *"we should have
  pixel bin for photon counting data ... The bin for display should work on any data type, as well as operators
  and analysers."*). Until 1.6.0 `gated_int_spc` ignored the parameter and the note said "bin_radius ignored (ND
  only)". Now, after the one pass that counts each pixel's photons in gate 2, in gate 1 and in all, the count grids
  are window-summed plane by plane (`box_sum_xy`, in `ops/box_sum.h` since 0.9.112 and shared with Phasor 1.12.0:
  separable prefix sums, the window cut at the edge; a frame, a Z
  plane and a detector channel never mix), and the value is formed from the window's counts as it was from the
  pixel's. Counting is linear, so this is the gate of the window's pooled decay without a decay ever being built —
  the event-domain rule — and it is what the image path's `RowBoxBinner` gives on the image of the same photons.
  As on the image path the window takes every pixel, in a ROI or not; the ROI decides where a value is written.
  The `rel_err` plane is of the window's raw counts. In the dialog the row is on and is the viewer's cursor bin on
  photon data too, and the readout under *Cursor pixel* is the map's cell there as well.
  **What moves:** a photon step that holds `bin_radius` > 0 (its map was the unbinned one, with the note; it is
  now the binned one, without). Nothing else: the default is 0, and image data does not go through this code.
  **Measured before staging.** (a) Against 0.9.104, `m160 bits`: 141 of the 144 stored steps identical in value
  and note; the three that move are the three photon steps with a `bin_radius` (`cell1_c17.spc`). (b) On a photon
  twin with known truth (64 × 64 pixels, 2.5 ns from bin 47, 20.3 photons a pixel), on the photon path: the
  default ratio (truth 0.19682) reads a mean of +7.6 % with a pixel-to-pixel spread of 58 % at `bin_radius` 0 —
  the bias of a ratio of small counts — and −0.2 % with 9.5 % at 2, −0.25 % with 4.8 % at 4; `normalise: total`
  and `reduce: sum` within 0.4 % of the closed form at every radius, the spread falling roughly as 1/(2r+1); the
  `rel_err` plane's median 0.51 at 0 and 0.099 at 2 (the spread measured at 2: 0.095). The image of the same
  photons under the same step: 0 of 4 096 pixels differ, to the bit, at radius 0, 1, 2 and 4, three forms.
  (c) On Kai's `cell1_c17.spc` (768 × 1 018, 163 938 photons, 0.21 a pixel): the default ratio holds a value in
  7.9 % of the pixels at 0, 41.7 % at 1, 68.9 % at 2, 91.9 % at 4 and 99.2 % at 8; 16–20 ms at 0, 35–55 ms at any
  radius. Against **Bin**, the event-native operator, at the block centres (the window of radius r centred on a
  block of 2r + 1 is that block), **with every photon of the file put on channel 0** (on the item as imported
  Bin keeps channel 0 alone — the last point — and 30 280 of the 86 784 centres differ; this clause was missing
  until 160b): radius 1, 2 and 4 against Bin 3 × 3, 5 × 5 and 9 × 9, three forms each —
  86 784, 31 059 and 9 605 centres, every one identical to the bit. (d) The dialog offscreen: 89 checks, 0 FAIL;
  its 60 steps the same strings as 0.9.104's dialog, 59 maps identical and the sixtieth the photon step with
  `bin_radius` 2.
  *Not in this increment:* Phasor and NTC still do not apply the neighbourhood bin to photon data (each says so
  in its result's note); they are their own passes. And found by (c), outside this increment: `cell1_c17.spc`'s
  photons carry two routing channels (37 005 on channel 0, 126 933 on channel 1) while the item, imported with no
  `.set`, has no channel axis — Gated Intensity counts both in its one plane, **Bin** keeps channel 0 alone and
  drops the other 77 % (Known Issues).

### 0.9.106 — the review of 160 (160b, 2026-11-20). GatedInt 1.6.1; no value of a map on in-range data moves.

The independent review of 160 (a fresh agent, its own harnesses, after Kai's commit; one High, six Medium, seven
Low) and what was done about each. Kai: "complete them here."

- **H1 / M1 — the cursor readout through the operation's own pool.** Under *Cursor pixel* the dialog gathered the
  cursor's window with the base's region gather, which adds the window's decays bin by bin: one missing sample
  made the bin missing, and the gate then left the whole bin out, where the operation's `RowBoxBinner` leaves
  out the missing sample alone; and it added in another order. So on an image with missing samples and a bin
  > 0 the line said "this pixel's value on the map of these settings" over a number that was not the cell (the
  reviewer's harness: 108 of 144 readouts, e.g. 97.4545 against 81.125), and on non-integer data it differed
  in the last bits (34 of 144). Now, on one plane of an image with a bin, the window's decay comes from a
  `RowBoxBinner` of the same radius (`cursor_window_decay`) — the very sum each map pixel is made of. The
  reviewer's harness after: 0 of 144 on each. (`row_box_binner.h`: a lambda named `emit` renamed — a Qt macro,
  and the viewer includes the header now.)
- **M3 — *Apply — new* and the viewer's cursor bin.** `OpDialogBase::on_apply_new` clears `analysis_mode_` for
  the run, so a cursor event during it put the viewer's bin into the box that showed the stored step's, under
  the green banner. The base has `inspecting_result()` (`analysis_mode_ || base_result_id_` set), and Gated
  Intensity, Exp Fit and Phasor ask it. Measured on Gated Intensity (a result of bin 3, the viewer at 6, a
  cursor event during the run: the box 3, where it became 6); Exp Fit and Phasor changed by the same one word
  and not measured.
- **M5 — a radius no image has.** `box_sum_xy` cuts the radius to the plane's larger side (`x + r + 1`
  overflowed at 2 147 483 646 and the step crashed; 0.9.104 had ignored it on photons); the image path cuts it
  the same way before the binner is built (it crashed there since before 160). A window wider than the image is
  the whole plane, so no value moves.
- **M6 — the note names the gather.** A result made with `bin_radius` N says "bin_radius=N (each pixel gathered
  over the (2N+1) x (2N+1) window, cut at the image's edge)", on image and photon data, and `describe_params`
  ends "binN". **This is the one thing a stored step shows differently:** against 0.9.105, 144 stored steps on
  the nine items of 160's measurement — 117 identical; **0 differ in value**; the 27 that hold a `bin_radius`
  differ in the note alone.
- **An unassigned photon.** A photon whose position is 0xFFFFFFFF was read as x = −1, passed the range check and
  was counted one cell before its row (or before the grid). The check is unsigned now, as in Bin. No photon of
  `cell1_c17.spc` is one (its maps are unchanged to the bit).
- **L5** — the total's window is summed only where a value divides by it: on `cell1_c17.spc` at radius 2 the
  ratio takes about 5 ms less (34 against 38 ms, the least of 21 runs each) and a single gate about 10 ms less
  (22 against 33). *(Until 160c this line said "28 ms where it took 55": two single runs under different load —
  the review of 160b measured it.)*
- **M4 — the tests** (29 → 32). *TheMapsCellByPlainArithmetic*: the expectation by plain loops in the test (the
  160 test computed it with the header's own functions), on an image whose every pixel peaks at its own bin, with
  missing samples in both gates (at the item's peak bin only since 160c — below), a gate 1 of zeros, a gate 1 and a gate 2 of missing samples.
  *PhotonsOfAStackAreBinnedPlaneByPlane*: three planes, two frames, radius 0, 1, 2, unassigned photons, and
  radii of 100 000, 2 147 483 646 and 2 147 483 647. *ARadiusWiderThanTheImageIsTheWholePlane*: the image path.
  Control — the reviewer's 27 mutants of the plugin and the header on the 32 tests: 26 caught, 25 by an assertion
  and one by the test binary crashing (the five that
  passed 160's tests among them: `peak` at the decay's own maximum, `total` keeping NaN, a gate 1 of 0 allowed,
  the planes beyond the first left unbinned, the planes run together); the one left is the reviewer's
  equivalent mutant.
- **L1** — the box comes up with the viewer's cursor bin whether or not a pixel has been clicked (it took it at
  the first click). **L2** — on a photon stack the line says "of one plane of the stack": the photon gather
  reads one frame counter, where an image's sums the planes. **L3** — a restored `bin_radius` is read as the
  operation reads it (2.0 is 2; it was 0), and one beyond the row's 64 is said under the amber banner (it showed
  64 under the green one). **L4** — the stale comments and the tooltip's "cost scales with window area".
  **M2, L6** — the documents: the Bin comparison's missing clause above; `FIMAS_GatedInt_Analyser.md`; the
  inventory; GaussFit, LinFit and dF_R apply the bin on photon data (Known Issues and the plan's §7.1 said "not
  established").
- **Not done:** setting the bin under *Cursor pixel* still reads the decay twice (L5's second half); photon
  `normalise: total` counts photons whose micro time is beyond the axis, where the image of the same photons
  does not (L7, older — it would move numbers on such a table); the unsigned position was not audited in other
  operations' photon loops.
- **Measured.** The dialog offscreen: 89 checks, 0 FAIL; its 60 steps the same strings and the same values as
  0.9.105's, four differing in the note (the `bin_radius` step on each item). The photon twin and
  `cell1_c17.spc`: every number of 160's measurement again.

### 0.9.107 — the review of 160b (160c, 2026-11-20). GatedInt stays 1.6.1; no number moves.

The independent review of 160b (a fresh agent, its own harnesses, after Kai's commit): no High, four Medium,
seven Low. Kai: "yes" to completing them. The operation's code is unchanged; the dialog base, two dialogs'
headers, this dialog, the main window and the tests are.

- **M1 — where an *Apply — new* ends** (the base; a regression of 160b in Exp Fit and Phasor).
  `on_apply_new` clears `analysis_mode_` so that the run saves a new item. A dialog on the base's targeting
  (this one) is then put onto the new result by `retarget`; Exp Fit and Phasor, which have their own
  `set_target`, were left with `analysis_mode_` off and `base_result_id_` still naming the OLD result — for
  good: the button read "Apply — update tree" and made a new item, and since 160b's `inspecting_result()` their
  Neighbourhood bin box no longer followed the viewer's cursor bin. And in every dialog an *Apply — new* whose
  run did not start, was cancelled or failed left the same half-state. Now the base keeps `apply_new_run_`
  from the click (or from "new item" in the overwrite / trial-set box) and settles it in one place,
  `end_apply_new`: with a new result the dialog is on it (`retarget`, or the dialog's `inspect_new_result` —
  Exp Fit's and Phasor's call their `set_target`); with nothing made it is inspecting the result it was on
  again. `on_apply` settles it at any return that started no run. Measured offscreen on the real MainWindow, in
  **all three dialogs**: after the run `analysis_mode_` on, the new result the dialog's, the two rules agreeing;
  *Apply — update tree* then updates that result and makes no item (Exp Fit: the store 5 → 5 where it went
  5 → 7); the Data list put on the raw item gives compute mode with the link on; *Recalculate* then
  *Apply — new* (a preview committed, no run) the same; the three exits with nothing made (cancelled, failed,
  no result) and an *Apply — new* the dialog's own check refused: inspecting the same result, the button
  "Apply — update tree". 0 FAIL in each.
- **L2 — the box before a click.** Since 160b the box comes up with the viewer's cursor bin before any pixel is
  clicked; that bin was the panel's that changed last, which can be the other panel's (panel A showing the
  item at bin 4, panel B set to 9 last: the dialog came up with 9, its live map and step with it). The main
  window now answers "the cursor bin of the panel that shows this item" (`OpDialogBase::cursor_bin_of_`), and
  the dialog asks that while no pixel has been clicked: 4.
- **M2, M3 — the tests** (still 32). The missing sample of *TheMapsCellByPlainArithmetic* is at the item's peak
  bin now (160b put it at bin 7; the peak bin is 11), in four early-peaking pixels, asserted not to move the
  peak. *PhotonsOfAStackAreBinnedPlaneByPlane*: unassigned photons by their line as well as their pixel; photons
  whose frame counter is beyond the stack; the note's window text; `describe_params`' "binN";
  `normalise: peak` with a bin against `total` with it. *ARadiusWiderThanTheImageIsTheWholePlane*: a wide and a
  tall image, and the photons of each. Control — the second reviewer's mutants that passed 160b's tests: the
  check on the pixel alone and the frame's upper bound alone (both now crash the test binary), a frame beyond
  the stack counted in the last plane, the radius cut to `nx` on either path, the note's window off by one,
  "binN" dropped or off by one, the total's window not summed under `peak`, `peak` dividing by 1 where the
  sample at the peak bin is missing — all caught. Left: the radius cut to the side minus one and the total
  always summed (both give every value the same), and the version string (held by the manual's generated
  blocks in `test_kit_sweep`).
- **M4 and the documents** — the timing sentence above; "26 caught" counts a crash; the inventory's "Last";
  the plan's §7.1 (its heading, and YTfit: it applies the bin on photon data — measured by the review);
  `CLAUDE.md`'s list.
- **Not done** (for Kai to place): `bin_radius` beyond the int range, or given as a string or a boolean, read by
  the shared `param_int` (every operation); Phasor's box at open (with Phasor's dialog on the design); Gated
  Intensity run directly on a lazy BIN or SCALE_INTENSITY view (unconfirmed by the review).
- **Measured.** Full build, `fimas_kit --manuals` (no block changed), the suite; the cell of 160 again — 89
  checks, 0 FAIL; the dialog's 60 steps identical to 0.9.106's in step, value and note; the reviewer's readout
  harness on images with missing samples and non-integer values — 1 350 readouts, 0 differ.

### 0.9.108 — the review of 160c (160d, 2026-11-20). GatedInt stays 1.6.1; no number moves.

The independent review of 160c (a fresh agent, its own harnesses, after Kai's commit): two High, three Medium,
four Low. Kai: "Take your own recommendation" (a run in flight lands where it was started; the dialog moves at
once, as it did). No operation's code is changed: the dialog base, three dialogs, the main window, the tests.

- **H1 — Barycentric Mapping** (160c's own regression; its manual): after *Apply — new* that dialog went back
  to the OLD result and *Apply — update tree* replaced it. 160c changed the base every dialog stands on and
  measured three of them.
- **H2 — a run in flight and another result activated** (every version up to 0.9.107; this dialog too). A dialog
  follows the viewer's active item, also while its own run computes, and the run's result went into whatever
  the dialog was inspecting when the run ENDED: with another result of the operation activated meanwhile, that
  result was replaced by this run's maps - another item's, of another size - with no message; an *Apply — new*
  made no item; a *Calculate*'s preview of the item the dialog had left was shown as the new target's, and
  *Apply* then wrote it into the new target's result. Now the base records what the run was started on
  (`run_input_`, `run_base_`, `run_adopt_into_`): the result is adopted into the result that was being updated,
  or kept as a new item; a preview of an item the dialog has left is dropped - one still computing, and one
  already held (`preview_input_` / `preview_base_`: `retarget()` drops it, Apply never keeps it; Segment's
  dialog kept it across the move and Apply wrote the left item's map into the new target's result); the worker
  reads its input by value. The dialog itself moves at once, as before. *(Corrected in 0.9.109: this said the
  dialog then "stays where it was put". When an* Apply — new *ends the main window shows the new item, and a
  dialog that follows the viewer's active item follows it there - 19 of 22 in the review of 160d; Phasor and
  NC-PCA, which do not follow the viewer, stay.)*
- **M1** (Exp Fit, Phasor - their manuals) and **M2**: `apply_new_run_` is settled at every exit of
  `finish_apply` (it was left set by H2's exit, and a later ordinary Apply then flipped Exp Fit / Phasor).
- **L1 — a hidden panel's bin.** Before a pixel is clicked the Neighbourhood bin box takes the bin of the
  panel that shows the item (160c); a panel that is hidden counted too (panel B is hidden until the layout
  shows it), so the box could come up with a bin the user cannot see (the review: 4, the hidden panel's, where
  the visible panel had 1). The main window asks `isHidden()` now: 1.
- **M3 — the tests** (still 32). *PhotonsOfAStackAreBinnedPlaneByPlane* holds the whole clause of the note
  ("…window, cut at the image's edge)") and that `normalise: peak` on photons says "(peak is ND-only; total was
  used)" in its note and `total` does not; *TheMapsCellByPlainArithmetic* has a pixel whose gate 1 sums to a
  NEGATIVE number (no ratio there). Control - the three mutants the review found alive: the note without
  ", cut at the image's edge", the note without the peak clause, the ratio taken where gate 1 is "not zero" for
  "positive": each caught now (`h/c160d/mut3.py`). The two that are caught only by the test binary crashing
  (the unsigned check on the pixel alone, the frame's upper bound alone - an out-of-bounds write) are as they
  were: g++ aborts; another allocator need not.
- **Measured** (offscreen, the real MainWindow, each against the saved 0.9.107 viewer as control;
  `h/c160d/gui/d1_body.cpp`): every registered operation's dialog, one process each - 104 runs over the 81 operations (the FLIM analysers on an
  image and on photons; Barycentric Mapping on a multi-channel image and on a phasor result; the event dialogs on a
  finder's table; an operator whose default form does nothing run again with its manual's first worked example
  pasted). 52 dialog classes open. 29 went through the whole life - compute Apply, re-open, update, *Apply — new*,
  the button after it, a real cancel, Calculate then *Apply — new*, the overwrite box's two answers, closed in
  flight; 9 close on Apply and were driven to there; 14 made nothing on the harness's items or have no analysis
  mode and were not driven further (Align, Append, Arithmetic, ColourSpace, Flip, GaussFit, LinFit, Permute,
  Rotate90, ScanReconstruct, Shift, YTfit, and the event-table dialogs of PS Diffusion 2-D and PS Localisation).
  *(Corrected in 0.9.109: ColourSpace, ScanReconstruct and YTfit have the whole life; the review of 160d drove
  them through it on the kit's items.)*
  Another result of the same operation, of a smaller item, put under the dialog while its run was in flight (58
  runs each for an update and an *Apply — new*, 41 for a Calculate) and after a Calculate had finished (41):
  **0.9.107 wrote the run's result into the other item's result 138 times** (42 of them in the 15 dialogs that
  follow the viewer's item by themselves; the others pointed there by `retarget()`), 6 more in Phasor pointed by
  its `set_target()`, **and the Reconstruct and Spines & boutons dialogs crashed; 0.9.108: 0, no crash.**
  *(Corrected in 0.9.109: the dialogs that follow the viewer by themselves are 17, not 15; and "no crash" was
  true of that route only - the two dialogs still crashed after Calculate then Apply — update tree, or a second
  Calculate, on 0.9.108 as before: the cause, fixed in 0.9.109, is below.)* The
  harness's checks failing: 305 on 0.9.107, 6 on 0.9.108 - Shading's four asks and two late cancels, the same on
  both (Known Issues). The reviewer's `k1` / `k2` on this build: Barycentric Mapping's old result untouched (it
  was rewritten); Exp Fit and Phasor re-opened on a bare step's result 0 FAIL (4 each); the other item's result
  still 14 wide (it became 700 / 220), the flag clear; the hidden panel: box 1 (4). Full build; `fimas_kit
  --manuals`: no block changed; ctest 181 of 181.
- **Not done**: the review's unconfirmed suspicions (a region picked on the map dropped by the flip in Exp Fit
  and Phasor; a second open dialog retargeted onto another dialog's new result); Known Issues has what the
  sweep found and left (Shading asks at every update; a cancel that comes too late).

### 0.9.109 — the review of 160d (160e, 2026-11-20). GatedInt stays 1.6.1; no number moves.

The independent review of 160d (two fresh agents one after the other, their own harnesses, after Kai's commit):
four High, two Medium, six Low. Kai chose how a dialog behaves when it is pointed at another item while it is on
a result: **"option a"** - it leaves the result and computes for that item. No operation's code is changed: the
dialog base, Exp Fit, Reconstruct (Spines & boutons with it), the main window, the tests.

- **A result is only ever updated from its own input (H2-H4).** Re-opened on A's result and pointed at another
  item B, two routes kept the dialog in analysis mode on A's result with B as its input, and *Apply — update
  tree* wrote B's result into A's: Exp Fit's own source route (another FLIM item clicked) and the base's Data
  item row in a dialog whose row does not retarget (Line Profile). Every version to 0.9.108; in 0.9.108 also
  with a Calculate held (160d's preview check dropped A's preview and the update recomputed from B) and with no
  question after an *Apply — new* (`form_made_` not forgotten on that route) - 160d's two regressions. Now
  both routes leave the result (`leave_result()`; Exp Fit through its own `set_target` - which, as 0.9.109 shipped, left
  the result but not its header, banner or restored flag: 0.9.110), and the base holds to
  it as the last line: `on_apply` leaves a result that is not of the dialog's input, and `adopt_into` never
  writes a run of another input into a result (each says so on stderr, as a defect to be found).
- **The crash in Reconstruct and Spines & boutons (H1)** - every version to 0.9.108, and 0.9.108's notes said it
  was gone. The pane drew the tree's branches from the preview item's regions by raw pointer; `on_preview_ready({})`
  showed the input again without letting go of them, and the base then freed the preview. The next paint read
  freed memory: after Calculate then *Apply — update tree*, or a second Calculate. The pane lets go first now
  (and, as 0.9.109 shipped, drew none of the input's regions in their place: 0.9.110).
- **A recorded `{}` (M1).** The base never counted the bare step as restored, so a result of a bare step, and
  every result of a dialog whose default form records `{}` (Shading, Intensity), asked "could not restore - not
  what made it" at every update, which was not true. A form that sets nothing but the operation's schema
  defaults restores `{}` now (`form_is_bare_step`) - not yet in twelve dialogs whose form shows an automatic
  value resolved: 0.9.110.
- **M2, L3 - corrected sentences and counts** (above, in the 0.9.108 section; the Developer Guide; the Phasor
  manual).
- **L1** - with no shown panel holding the item, the Neighbourhood bin box before a click takes the first shown
  panel's bin, not the bin last changed anywhere (which could be a hidden panel's). **L2** - the batch lane's
  warning "peak is ND-only; total was used" is asserted (said once for `peak`, not for `total`). **L4** - a close
  asked while a run computed closes the dialog however the run ends (an operation that did not look at the
  cancel ran to its end and the dialog stayed open). **L5** - not changed: a moved update does not keep the
  response it ran on (Known Issues). **L6** - cosmetic, not changed.
- **Measured** (offscreen, the real MainWindow, each against the saved 0.9.108 viewer as control): my sweep over
  every dialog class (104 tags), with a new scenario - a dialog re-opened on its result, pointed at another item by
  the viewer and by its Data item row, with and without a Calculate held, then Apply as labelled: in 0.9.108, 52
  routes moved the dialog and 5 of them wrote into the result (Exp Fit, image and photons, the viewer route with
  and without a Calculate held; Line Profile, the Data row); in 0.9.109 the same 52 moved and none wrote - each
  made new items for the other item and left the result untouched. A dialog that did not move updates the result it
  is on, as before (68 routes; 64 in 0.9.108, where Reconstruct and Spines & boutons crashed before the scenario,
  rc 139 - rc 0 now). The `{}` restore: 27 tags differ only in it (a re-opened result now counted as restored),
  with 7 overwrite boxes fewer, and none asked about a result the form made (Shading's 4 FAIL and Intensity's box
  gone). No other line differs, and the two last-line guards in `on_apply` / `adopt_into` were not reached in any
  run (no route got that far). The reviewers' harnesses: d2 (Barycentric, the bin box, Exp Fit's swap,
  `form_made_`) 0 FAIL against 4 in 0.9.108 - its Phasor case fails 3 on both (the harness expects Phasor to follow
  the viewer; it follows its Data list); d3 (the pane's regions) no dangling region and 8 runs rc 0, against
  dangling regions after an update or a second Calculate and 3 crashes; d4 (Exp Fit in flight, held, made-held) 0
  FAIL against 3; d5 (the base Data row) Line Profile leaves the result and makes 2 new items for B (0.9.108
  rewrote A's result after the box), Radial Profile the same on both; d6 (dialogs opened on a trial set, 12
  operations x 3) and d7 (one trial of a derived set) identical on both. `test_gatedint` 32 passed.
- **Not done**: L5 (keeping the response a moved update ran on needs the response recorded at the click, in four
  dialogs); the review's unconfirmed suspicions; PS Diffusion 2-D's event dialog (it timed out in the
  reviewer's harness too).

### 0.9.110 — the review of 160e (160f, 2026-11-21). GatedInt stays 1.6.1; no number moves.

The independent review of 160e (one fresh agent, its own harnesses, after Kai's commit): one High, two Medium,
four Low. Kai's word: "go ahead", and L2 "do it now". No operation's code is changed: the dialog base, Exp Fit,
Phasor, Reconstruct (Spines & boutons with it), Line Profile, and the ten dialogs of L2.

- **A recording sets every parameter (H1, older).** Exp Fit re-opened on one result and pointed at another of its
  results (the viewer, its Data list) set only the keys the second result's step held and kept the first one's
  restored flag: a setting the step leaves out - an `offset` - stayed the first result's, and *Apply — update
  tree* rewrote the second result with it, with no question; on a result of the bare step `{}` the form's fit
  window was [0, 0]. Every version to 0.9.109 (Phasor's own Data list the same, by reading). Now a recording is
  restored through the base's `restore_params`, and a dialog that can fills its form from the bare step first
  (`fill_from_bare_step`): a key the recording leaves out is the operation's default; the flag and the banner
  follow the outcome.
- **The header, the banner and the flag follow the target (M2).** Exp Fit's and Phasor's own `set_target` forget
  the last restore on any change of target (`forget_restore`, as `leave_result` does) and end on the header of
  what they are pointed at; Exp Fit's compute-mode source switch refreshes the header too. Kai saw it in 160e's
  cell: the dialog had left the result, the header still named it and the green banner stayed.
- **Reconstruct and Spines & boutons draw the input's regions again (M1, a regression of 160e).** 160e's crash
  fix let go of the preview's regions with nothing in their place; the input's live ones take their place now
  (`sync_pane_host`), and the pane re-syncs them when a region is drawn, moved or deleted (`scene_changed`): a
  region deleted while the dialog was open stayed in the pane as a freed pointer (every version to 0.9.109).
- **A result of `{}` re-opens restored in twelve more dialogs (L2).** Adaptive Bin, Detrend, Filter, FluxMap,
  ImEntropy, NTC, PS Localisation, PeakDetect, Phasor, RT, dF_R (and Exp Fit) fill their form from `{}` as the
  operation reads it - an automatic value shown resolved (NTC's peak search, Phasor's time zero "auto" as the
  peak, PeakDetect's lengths in samples) - and the restore counts that form as `{}`. RT's operation stores a bare
  run's step with what it fitted (the response, `run_level`) and no `method`, which the dialog refused: it reads an
  absent `method` as `fit` now. No dialog's default form changes. PS Localisation's restore read an absent `per_interval_bg` as off and `edge_allowance` as
  0 (the operation: on, 5); Adaptive Bin's took a target before the criterion's range (a variance step's 0.1 was
  clamped to 1).
- **L1** - a recorded `{}` that is not restored says "Not fully restored" (the previous result's green banner
  stayed up). **L4** - Line Profile's title names the item picked in its Data item row. **L3** - the sentences
  above, the Exp Fit, Line Profile and Phasor manuals' "after 'Overwrite a stored result?'" (no box was shown:
  the form had been restored), the Developer Guide, Known Issues.
- **Measured** (offscreen, the real MainWindow, each against the saved 0.9.109 viewer as control). The 160e
  reviewer's harnesses, rebuilt against both: e6 (H1) - re-opened on r1 (a fit with `offset`), pointed at rb (B's
  fit by `{}`, or by a step without `offset`), *Apply — update tree*: rb's 288 values the same after it on all three
  routes (in 0.9.109 rb gained the offset plane: 288 -> 384 values, no question); e1 / e1b (M2) - Exp Fit's viewer
  route (plain, held, after *Apply — new*) and Exp Fit's and Phasor's own Data lists (image and photons): 0 FAIL
  against 4 / 4 / 4 and 4 / 2 / 4 / 2 (the stale header, banner and flag); e2 (M1) - Reconstruct raw and re-opened,
  Spines & boutons: the input's region drawn, 0 px missing, against 520 / 520 / 391-504; e7 - no dangling region at
  any step on both; e8 - a region deleted while open: the pane and the list follow it (0.9.109 drew none and listed
  it still); Line Profile's title after the Data row names B (A in 0.9.109). e3 (L2, L1; a `{}` result re-opened,
  then updated, 65 dialogs): 14 restored now where 0.9.109 asked (Exp Fit and Phasor on both kinds, NTC, dF_R,
  ImEntropy, Filter, Detrend, PeakDetect, FluxMap, Adaptive Bin, PS Localisation, RT), each update with no box and
  the values unchanged (0.9.109's Exp Fit update changed 1 152 of 1 153 - the [0, 0] window); the rest as before;
  those that still ask (FRAP, Line Profile, MapFunc, PS Diffusion, Radial Profile, Align) now say "Not fully
  restored". My 160e sweep (104 dialog / kind tags, every scenario incl. `swap`): 86 identical, 17 differ only in
  the restored flag of a re-opened result (0 -> 1), RT on photons takes the worked example's step that names no
  `method`; FAIL counts equal. Full build, `fimas_kit --manuals` (no block changed), ctest 181 of 181.
- **Not done**: the other dialogs keep, for a key a recording leaves out, what the form held (a partial recording
  only - a dialog's own are complete; not measured); Align still asks on a `{}` result (an operator, outside L2).

**Tests.** `tests/core/test_gatedint.cpp` (32; 160e: the batch warning said once for peak and not for total; 160d: the note's whole clause, the peak clause, a negative gate 1 - above; 160b: the map's cell by plain arithmetic, a photon stack binned plane by plane, a radius wider than the image - above; 160, 1.6.0: photons count the neighbourhood as an image does - two frames and two detector channels, radius 0, 1 and 2, each normalise x reduce, one gate and the ratio, every pixel against the rule on the window's pooled histogram and the error plane against the window's counts; the image of the same photons under the same step to the bit, with and without a region; 160: the rule for one decay is the map's cell - every pixel of an image with bright, dim, dark and partly missing decays, each normalise x reduce, one gate and the ratio, to the bit, and a photon pixel's histogram through the rule; 155b rewrote the default's test: the gates from the peak on a dozen axes - rounding against truncating, the edge of "the trace reaches peak + 3 ns", bins too coarse, the peak on the last bin, no counts - and a sweep over (bins, step, peak) for a gate off the axis, an empty gate 2 or a shared bin; the bare step against the named gate in bins and in ns, `ratio` dense and as photons cell for cell, a named gate 1 under `ratio`, a `ratio` that is not true or false, an axis with an origin, a decay that starts late, an axis with no step; the seven of 155: what the step did not do as the lane's warning, gates far off the axis with misspelt keys and nulls, the step read from the descriptor else the item, a bins gate wholly off the axis, the bare step against the named default gate on both kinds, ns gates on an axis with no step, the result's calibration): canApply; output name (single vs
ratio); **ratio width-independence** (mean → width-independent, sum → width
ratio); single-gate mean vs sum; `normalise=total`; `normalise=peak` divides by
the peak-bin value; **Poisson error** (single `1/√N2`, ratio `√(1/N2+1/N1)`);
origin-aware ns→bin; NaN bins skipped; SPC single-gate sum and per-channel
split. §3.6 adds: closed-form ratio; the gate fraction; empty-pixel NaN;
normalise-cancels-in-ratio; SPC≡ND on the same decay; **the Z-stack photon
census, per plane and per cell**; single bin + all-NaN; the batch contract; the
result note.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
