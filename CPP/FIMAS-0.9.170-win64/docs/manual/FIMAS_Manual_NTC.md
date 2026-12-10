# Normalised Total Count (NTC)

**What it does.** Gives a fast, fit-free measure of decay "slowness" for each
pixel: it finds the decay peak, scales the decay so the peak is 1, and averages
the result over a window after the peak. A slower decay (longer lifetime) leaves
more signal in the tail, so NTC is higher. For lifetime-sensitive calcium dyes
this tracks activity without any exponential fitting.

**When to use it.** Quick lifetime-style contrast or calcium readout, especially
when you want speed and robustness rather than an explicit lifetime. Pairs well
with Phasor (also fit-free) and ExpFit (explicit lifetimes).

## At a glance

**What it is for.** NTC gives one fit-free number per pixel for how slowly the
decay falls. The decay is divided by its peak height and averaged over a window
after the peak, so a slower decay gives a higher value. It works on dense
images and on photon (SPC) data that have a TCSPC (decay) axis. Every other
axis is kept.

**When to use it — and when not.** Use it for fast lifetime-style contrast, or
a calcium readout with a lifetime-sensitive dye, at photon counts too low to
fit — but not at counts so low that the peak bin sits at the threshold: `ntc`
is divided by that one bin, and there it reads low (*How precise is it?*
below; the result's note says when). For explicit lifetimes use `ExpFit`;
`Phasor` is the other fit-free view.
The operation refuses an item with no TCSPC dimension, point tables included.

**Choosing the parameters.** `metric` decides what the number is: `ntc` (the
default), `mean_arrival` for a more lifetime-like number in ns, or `ratio` for
the early/late count ratio. The peak is searched within an interval you set,
`peak_search_t0_ns` to `peak_search_t1_ns`; with none given the search runs
from `fit_t0_ns` (0.3 ns) over half of the decay that is left (for `per_pixel`,
at most 256 bins of it).
`fit_t1_ns` is the length of the window after the peak (9 ns); keep it comfortably
longer than the lifetime. Check both on the decay preview, where the detected
peak is marked and the window is shaded. Keep `peak_mode` at `global` unless
the peak really shifts across the field; at low counts `per_pixel` can lock
onto a noise spike, and at any count its `ntc` reads low. When two detectors'
decays peak at different bins, `peak_scope` `channel` finds one peak for each.
Set `bg_mode` when the decay sits on a flat pedestal: `pre_rise` takes each
pixel's mean over the recorded bins before the pulse rises, `value` a level
you give. Which pixels get a value is the gate: `bg_threshold` on the peak
value, and — each only when you set it — `window_threshold` on the window's
total and `tail_threshold` on the tail's mean count per bin. Every window is a
time in ns; each has a bins form (`peak_search_t0_bins`, `fit_t1_bins`, …) for a step
that should hold bin numbers instead, which is what the dialog records under
*Times in: bins*. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One new item with the decay axis replaced
by a single plane named by the metric: `NTC`, `mean_arrival_ns` (ns) or
`ratio`. With `peak_map` a second item holds `norm_value` and `peak_ns` for
each pixel, to confirm that peak finding and scaling worked across the field.
Pixels whose raw peak is below `bg_threshold` (or under a `window_threshold` or
`tail_threshold` you set), and pixels outside the `rois`, are NaN. The value is a contrast, not a lifetime: `mean_arrival_ns` only
approaches the lifetime over a long window. A flat background that is not
subtracted inflates `NTC` and pulls `mean_arrival_ns` toward the window centre.
A decay axis is expected to carry its time step. On one that has none the
`*_ns` parameters are read as bin indices — the defaults too, 0.3 and 9 bins,
as Exp Fit, Gated Intensity and Phasor read theirs — and the note says so: set
the item's time step, or give the bins forms. The neighbourhood bin (`bin_radius` and the other `bin_*`) is not
applied to photon data, and the note says that too. The result's **note** says
what ran: the peak and where it was searched, the integration window as bins
and ns, how many pixels reached `bg_threshold`. *How precise is it?* below
gives the measured per-pixel noise and where the number stops being
trustworthy.

## In detail

**Output.** A single value per pixel: `NTC`, `mean_arrival_ns`, or `ratio`
depending on the metric — one per (x, y, Z plane, frame, channel), for image
data and for photon (SPC) data alike. Optionally a second **peak /
normalisation map** image (the per-pixel normalisation value and peak position)
for quality-checking. Point (scatter) data has no decay and is refused.

**Live preview.** The dialog shows the chosen region's summed decay with the
peak marked and the integration window shaded, plus the resulting value
— so you can tune the window, threshold and background and see the effect before
you Apply. The number is the operation's own *(0.9.97)*: with **Cursor pixel**
chosen it is that pixel's cell of the map Calculate and Apply make — on an
image of one plane (any frames and channels, the shown one) and on photon data
of one frame and one detector with the viewer's bin at 0. It is not the cell
on a Z stack (the shown decay pools the planes), with a Z or frame bin set in
the form, or on photon data with two detectors or the viewer's bin above 0:
there it is the number of the decay that is drawn. The peak
marked under `Auto (global)` is therefore the **item's** peak — the one bin the
whole map uses — not the shown decay's own; the status line says which (*the
item's peak*, *this decay's own peak*, *manual peak*). **Click or drag on the decay to place the peak yourself** (this
switches Peak mode to Manual), and **drag the shaded window band's edges** to set
the integration window directly (in `After peak` mode this also makes the band's start a Manual peak). Each window the dialog takes over the decay —
the peak search interval, the absolute gate, the reference window — is the
standard **range row**: its start and end (each a bin's time, ns) and its width
after them; type them, or press the row's **P** and drag across the decay from
one end of the window to the other (the nearest bins are taken; one P is down
on the decay at a time). The search interval is drawn as a grey strip along the
decay's bottom, the reference window as a green band, and the bins a
`pre-peak` or `before the rise` background is averaged over as an amber band
marked *bg* *(0.9.100)*. Under the status line a second line gives the **tail**
*(0.9.100)*: the mean count per bin over the last tenth of the integration
window, for the decay shown and for one map pixel, with the binning that would
bring a map pixel to the minimum (the tail gate's when it is set, otherwise 2 a
bin). It is there to choose the binning by — click the dimmest area of interest
and read it; it never sets or moves the window. Pick **Cursor pixel** (follows the pixel you
hover over the image, summed over the neighbourhood-bin radius), **Whole image**,
or an enclosed ROI in the *Region (source)* list beside the source's picture (or
draw a new one on that picture with the tools above the list — **rectangle /
ellipse / polygon / freehand**).

**Two pictures, two sets of regions, one cursor** *(0.9.99, increment 157 — the
design of Exp Fit's dialog, now the same in both).* Beside the decay, top right,
is the **source's intensity** as NTC reads it (every pixel's decay summed, for
the frame and channel the decay is read at); under the action row is the **NTC
map** — the result you opened, or the last Calculate. Each picture has its own
draw tools and its own region list:

- a region drawn on the intensity picture is a ROI **of the source** and joins
  the *Region (source)* list (Cursor pixel / Whole image / the source's ROIs) —
  it is on the main viewer and in the ROI Manager too;
- a region drawn on the map is a ROI **of the map** and joins the *Region (map)*
  list. It stays with the map: on a Calculate preview it is kept when Apply keeps
  the result, and carried to the next Calculate's map until then.

The region **picked last, in either list**, is the one the decay and the readout
are of. The *source* list always keeps its selection — it is **Apply's scope**
(Whole image, or inside the selected source ROI) and what the preview goes back
to; a pick in the map list only takes over the *preview* (the status line says
*the summed decay of the map region …*), and a click in the source list, on the
row already selected too, takes it back. A region's number is a **preview** of
one summed decay — the map is always computed per pixel, and a map region never
restricts Apply. The **cursor is the main viewer's**: it is drawn on both
pictures, and a click on either moves it (and the main panel's crosshair with
it). Right-click a list to **copy, paste or delete** — the application's ROI
clipboard, so a region of the map can be pasted onto the source and one of the
source onto the map. On **Whole image** the region no longer moves by itself
*(0.9.99)*: the ROI the Manager has selected is taken when the dialog opens on
an item (a re-opened result keeps the region of its own step), and after that
only when you select a ROI in the Manager. With the **peak / normalisation
map** on, the map pane's selector shows either output; the regions are one set
for both (kept on the NTC map), whichever is shown. On a movie or an image of
several channels the source's picture and the decay follow the main viewer's
frame and channel; the map pane's Channel selector follows the decay's channel
*(0.9.102)*, and its frame picker is its own — set it to the same frame to
read the cursor's cell off the map.

**Calculate, then Apply.** The dialog has the standard analyser frame: the
parameters, then the action row (**Copy parameters · Paste parameters ·
Calculate · Apply · Apply — new · Close**), then the result. **Calculate**
runs the real analysis and shows the NTC **map** in the pane below the action
row — and the peak / normalisation map beside it when that output is on —
without saving anything to the tree; the map is the result, not yet admitted.
**Apply** admits it (or recomputes first if you changed a parameter since, so
what is saved is always what you saw); **Close** throws it away. A region
drawn on the map belongs to the *map* *(0.9.99; until then it was made a region
of the source)* — to compute inside a region, draw it on the source's picture
(or the main image) and pick it in *Region (source)*. The dialog stays open after Apply, which shows a
**progress bar you can cancel** for large images or photon files.

**Apply behaves by what you selected.** Open the analyser on a **raw FLIM image**
and Apply *saves a new* NTC result to the tree. Open it on (or click) an
**existing NTC result** and the dialog switches to *analysis* mode: the preview
runs on that result's source image and Apply reads **Apply — update tree** (with
**Apply — new** beside it), so re-tuning the parameters updates the *same* tree item in place instead
of piling up siblings. (Enabling the peak/normalisation map while updating an
existing result instead reveals a fresh result set, since that changes the
output shape.)

**Dialog parameters.**

- **Times in** — `time (ns)` (the default) or `bins`: how the rows, the boxes
  and the decay's axis show every window, and what the step records — the
  `*_ns` parameters, or their `*_bins` forms and `peak_bin`. Changing it keeps
  the bins. A step in ns covers the same stretch of time on a file of another
  bin width; a step in bins does not. An item with no time step shows bins and
  the list is greyed.
- **Peak search interval** — where to look for the peak: a row of its first and
  last bin, recorded as `peak_search_t0_ns` and `peak_search_t1_ns` (inclusive)
  *(0.9.100; until then as a start, `fit_t0_ns`, and a width,
  `peak_search_ns`, which a step may still hold)*. Its start is also the
  pre-peak background's boundary. The dialog's row comes up from 0.3 ns to the
  middle of the decay axis.
- **Integration window** — `After peak` (a duration after the detected peak,
  the default; its box) or `Absolute` (a fixed gate: its row — typed, picked
  with P, or by dragging the band's edges on the decay).
- **Gate** *(0.9.100)* — which pixels get a value. **peak ≥** (`bg_threshold`,
  10; this box was *BG threshold*): pixels whose raw peak value is below it are
  blank (NaN). **window ≥** (`window_threshold`) and **tail ≥**
  (`tail_threshold`, counts a bin over the last tenth of the integration
  window) are off until you set them, and each then blanks the pixels under it.
  They can be used together, or instead of the peak's (set **peak ≥** to 0).
  See *Which gate?* below.
- **Peak averaging** — average the peak over a few bins instead of one, to
  reduce noise sensitivity (0 = single bin).
- **Metric** — `NTC` (normalised tail average); `Mean arrival` — the mean photon
  arrival time after the window start (ns), which approaches the lifetime over a
  long window; or `Ratio` — the early/late window count ratio (set the early
  `split`), another fit-free lifetime/calcium proxy.
- **Normalise by** (NTC) — divide by the `Peak` height (default) or by the mean
  over a fixed `Reference window` (its row) — a stabler denominator when the
  peak is noisy.
- **Peak mode** — `Auto (global)` uses one peak bin from the whole summed decay
  (robust, the default; searched within the peak search interval, as the
  per-pixel peak is); `Auto (per pixel)` finds each pixel's own peak (with
  optional smoothing) — useful when the peak shifts across the field; `Manual`
  lets you fix the peak yourself: **click or drag directly on the decay plot**,
  or type the position in the box (switching to Manual seeds it from the current
  auto peak). The status line shows the raw **peak value** (`peak @ t = N cts`) —
  the divisor when normalising by the peak with no background — so you can confirm the peak and scaling are right.
  **one per channel** *(0.9.100; `peak_scope` `channel`)* — with `Auto (global)`
  on an item of several detector channels: one peak for each channel, found on
  that channel's own summed decay, instead of one for the whole item. The
  marked peak is then the shown channel's, and the status line says so.
- **Background** — subtract a background before the metric: `none`; `pre-peak`
  (each pixel's mean of the bins before the search start, from bin 0 — the
  blank first bins of a TAC range are averaged in as zeros); `before the rise`
  *(0.9.100; `pre_rise`)* — each pixel's mean over the **recorded** bins ahead
  of the pulse's rise, which the operation finds on the summed decay and the
  decay shows as the *bg* band; or a `fixed value`.
  Removing a flat offset de-biases the mean-arrival number especially.
- **Neighbourhood bin** — sum each pixel's decay over a small window before
  analysis (XY radius, plus Z / frame half-widths — those two boxes are live
  only while the item has that axis), to boost counts without a separate Bin
  step. Keeps full resolution. (Image data only.)
- **Region** (preview) — what the decay preview samples: the **Cursor pixel**
  (the hovered pixel + neighbourhood-bin radius), the **Whole image**, or an
  enclosed **ROI**. A selected ROI also restricts Calculate and Apply (pixels
  outside it are NaN); Cursor pixel and Whole image compute the full per-pixel map.
- **Peak / normalisation map** — also output a second image of the per-pixel
  normalisation value and peak position, to confirm peak finding and scaling
  worked across the whole field.

**Tips.** For noisy/low-count data, raise peak averaging or the neighbourhood
bin a little and prefer `Mean arrival` for a more lifetime-like number. If your
decay sits on a dark/afterpulse pedestal, use a background subtraction. Keep the
window comfortably longer than the lifetime so the metric isn't cut short.

**How precise is it?** Measured on a 32×32 field of independent Poisson draws
(τ 2.5 ns, 12.5 ns / 256 bins, 300 counts at the peak, defaults): NTC 0.273 ±
0.015 per pixel, so two pixels need to differ by about **0.04** (2.77 σ) to be
told apart; mean arrival 2.22 ± 0.016 ns (resolves ≈ 0.04 ns); the early/late
ratio 6.03 ± 0.14 (resolves ≈ 0.4). The medians sit on the noiseless values
(bias < 0.001 of the σ scale) and the photon path gives the same number as the
image path in every pixel.

**Where it stops being trustworthy** *(measured at 0.9.97)*. On a twin of an
SPC-830 decay (3.3 ns, a 170 ps response, 256 bins of 48.8 ps; every pixel its
own Poisson draw; the truth is the noiseless twin through the same step):

| counts in the peak bin | pixels with a value | `ntc`, the default | `ntc`, `per_pixel` peak | `mean_arrival` | `ratio` |
| --- | --- | --- | --- | --- | --- |
| 990 | all | +0.1 % | −2 % | 0.0 % | 0.0 % |
| 250 | all | 0.0 % | −6 % | 0.0 % | +0.1 % |
| 62 | all | +0.1 % | −14 % | 0.0 % | 0.0 % |
| 15 | 94 % | −1.4 % | −29 % | −0.1 % | +0.2 % |
| 8 | 25 % | **−30 %** | −40 % | −0.9 % | +1.5 % |

The default is unbiased while every pixel passes the gate. Where the peak
value is at `bg_threshold` the pixels that pass are the ones whose peak bin
counted high, and `ntc` is divided by that bin. `per_pixel` reads low at every
count, because the largest bin of a noisy decay is larger than the true peak.
`mean_arrival` and `ratio` hardly move. On real data: one unbinned block of a
512 × 512 SPC-830 image (`cell1_-075um.sdt`, about 9 counts in the peak bin of
a pixel) reads `ntc` 0.366 on 43 % of its pixels, where the same block binned
8 × 8 reads 0.448 on all of them and `bin_radius` 2 reads 0.448; its
`mean_arrival` is 3.03 ns unbinned and 3.04 ns binned. The operation counts
the pixels whose peak value is within two standard deviations above the
threshold (of the peak value's own noise: a mean over `peak_avg`'s bins is
quieter than one bin) and, when they are a quarter or more of those that
reached it, says so
in the note and as the batch lane's warning. Bin first, or use `mean_arrival`.

**Which gate?** *(measured at 0.9.100.)* The gate on the peak value picks
pixels by the one bin `ntc` is divided by; a gate on the window's total or on
the tail does not. On the same unbinned block (binned 8 × 8 it reads 0.448):

| gate | `ntc`, median | pixels with a value |
| --- | --- | --- |
| peak ≥ 10 (the default) | 0.366 | 113 287 of 262 144 |
| tail ≥ 1 a bin, peak ≥ 0 | 0.455 | 228 488 |
| tail ≥ 2 a bin, peak ≥ 0 | 0.457 | 20 444 |
| no gate | 0.456 | 262 013 |

and on a Poisson twin of that block's decay (truth 0.447) at 8 counts in the
peak bin: peak ≥ 10 reads 0.321; tail ≥ 1 reads 0.449; tail ≥ 2 reads 0.459 on
the 0.4 % of pixels that pass (a gate that few pass selects high too). At 60
counts every gate reads 0.448. The tail's count is first of all a measure of
whether the pixels are binned enough: at tail ≥ 2 a bin only 8 % of the
unbinned block's pixels qualify, which says to bin it — the dialog's tail line
gives the binning.

**A floor before the pulse** *(measured at 0.9.100.)* The same block binned
8 × 8 holds about 49 counts a pixel in each bin before the pulse, under a peak
of 585. With no background `ntc` reads 0.448; `pre_peak` (bins 0 to 5 there,
which are nearly blank) also 0.448; `pre_rise` (bins 11 to 37) 0.397. On a twin
with the same floor (truth 0.396): 0.448 with none, 0.395 with `pre_rise`,
0.397 with the floor given as a `value`.

**Two detectors** *(measured at 0.9.100.)* The file's two blocks appended as
two channels peak at bins 49 and 52. One peak for the item (bin 50) reads
0.443 and 0.463; one per channel reads 0.448 and 0.452 — what each block reads
alone.

<!-- examples:begin NTC -->
## Worked examples on the template data kit: NTC

No worked example on the kit yet.

<!-- examples:end NTC -->










<!-- parameters:begin NTC -->
## Parameter reference: NTC 2.2.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `abs_t0_bins` | integer | none |  | Absolute integration window start as a bin index. When set it runs instead of abs_t0_ns |
| `abs_t0_ns` | number | `0.0` |  | Absolute integration window start in ns (window_mode=absolute) |
| `abs_t1_bins` | integer | none |  | Absolute integration window end as a bin index, inclusive. When set it runs instead of abs_t1_ns |
| `abs_t1_ns` | number | `0.0` |  | Absolute integration window end in ns (window_mode=absolute) |
| `bg_mode` | string | `"none"` | `none`, `pre_peak`, `pre_rise`, `value` | Background subtracted before the metric: none; pre_peak = per-pixel mean over the bins before the peak search; pre_rise = per-pixel mean over the recorded bins before the pulse's rise; value = fixed (bg_value) |
| `bg_threshold` | integer | `10` |  | Min raw peak photon count (signal gate); below -> NaN |
| `bg_value` | number | `0.0` |  | Per-bin background level when bg_mode = value |
| `bin_frame` | integer | `0` |  | Neighbourhood bin half-width along frame/T. ND only. |
| `bin_radius` | integer | `0` |  | Neighbourhood bin radius (XY isotropic): sum each pixel's decay over the (2r+1)x(2r+1) window before analysis. Full resolution kept. ND only. |
| `bin_x` | integer | `0` |  | Anisotropic neighbourhood bin half-width along X (overrides bin_radius for X). ND only. |
| `bin_y` | integer | `0` |  | Anisotropic neighbourhood bin half-width along Y (overrides bin_radius for Y). ND only. |
| `bin_z` | integer | `0` |  | Neighbourhood bin half-width along Z. ND only. |
| `fit_t0_bins` | integer | none |  | fit_t0_ns as a bin index. When set it runs instead of fit_t0_ns |
| `fit_t0_ns` | number | `0.3` |  | Peak search start in ns (also the pre-peak background boundary). peak_search_t0, when set, runs instead |
| `fit_t1_bins` | integer | none |  | Integration duration after peak as a count of bins. When set it runs instead of fit_t1_ns |
| `fit_t1_ns` | number | `9.0` |  | Integration duration after peak in ns (relative window mode) |
| `metric` | string | `"ntc"` | `ntc`, `mean_arrival`, `ratio` | ntc = normalised total count; mean_arrival = mean photon arrival time after the window start (ns); ratio = early/late window count ratio |
| `norm_hi_bins` | integer | none |  | Reference window end as a bin index, inclusive. When set it runs instead of norm_hi_ns |
| `norm_hi_ns` | number | `0.0` |  | Reference window end in ns (norm_mode=window) |
| `norm_lo_bins` | integer | none |  | Reference window start as a bin index. When set it runs instead of norm_lo_ns |
| `norm_lo_ns` | number | `0.0` |  | Reference window start in ns (norm_mode=window) |
| `norm_mode` | string | `"peak"` | `peak`, `window` | Normalisation denominator: peak = the peak height; window = mean over a fixed reference range (norm_lo_ns..norm_hi_ns) |
| `peak_avg` | integer | `0` |  | Average peak value over peak+/-N bins (0 = single bin, MATLAB-faithful) |
| `peak_bin` | integer | `0` |  | Manual peak position as a bin index (peak_mode=manual; used when peak_ns is not set) |
| `peak_map` | boolean | `false` |  | Also output a 2nd image: per-pixel normalisation value + peak position (ns), to QC peak finding & scaling |
| `peak_mode` | string | `"global"` | `global`, `per_pixel`, `manual` | global = one peak bin from the summed decay (robust); per_pixel = each pixel's own peak (MATLAB); manual = a fixed user-set peak (peak_ns / peak_bin) |
| `peak_ns` | number | none |  | Manual peak position in ns (peak_mode=manual). When set it runs instead of peak_bin; not set, peak_bin runs |
| `peak_scope` | string | `"item"` | `item`, `channel` | peak_mode=global: item = one peak for the whole item; channel = one peak for each detector channel (its own summed decay) |
| `peak_search_bins` | integer | none |  | The older width as a count of bins. When set above 0 it runs instead of peak_search_ns |
| `peak_search_ns` | number | `0.0` |  | Older form of the search's end: its width after the start, in ns. Runs above 0 when peak_search_t1 is not set (0 = not given: half the remaining decay; per_pixel at most 256 bins) |
| `peak_search_t0_bins` | integer | none |  | Peak search interval: its start as a bin index. When set it runs instead of peak_search_t0_ns |
| `peak_search_t0_ns` | number | none |  | Peak search interval: its start in ns (also where the pre_peak background ends). When set it runs instead of fit_t0_ns |
| `peak_search_t1_bins` | integer | none |  | Peak search interval: its end as a bin index, inclusive. When set it runs instead of peak_search_t1_ns |
| `peak_search_t1_ns` | number | none |  | Peak search interval: its end in ns, inclusive. Not set: the older width (peak_search_ns) when given, else half the remaining decay (per_pixel: at most 256 bins) |
| `peak_smooth` | integer | `0` |  | per_pixel peak: moving-average half-width (bins) before the argmax |
| `ratio_split_bins` | integer | none |  | Early-window duration as a count of bins for metric=ratio. When set above 0 it runs instead of ratio_split_ns |
| `ratio_split_ns` | number | `0.0` |  | Early-window duration in ns for metric=ratio (0 = half the integration window); late window is the remainder |
| `rois` | array | `[]` |  | Optional ROI shape(s) on the XY plane; pixels outside read NaN (empty = whole image) |
| `tail_threshold` | number | `0` |  | Min mean count per bin in the last tenth of the integration window (the fitters' tail minimum); below -> NaN. 0 = no such gate |
| `window_mode` | string | `"relative"` | `relative`, `absolute` | Integration window: relative = fit_t1 after the peak; absolute = a fixed [abs_t0_ns, abs_t1_ns] gate |
| `window_threshold` | number | `0` |  | Min total count in the integration window; below -> NaN. 0 = no such gate |
<!-- parameters:end NTC -->

<!-- speed:begin NTC -->
## Speed and threads

**Uses every compute thread** — the pixels are shared among the threads (photon data: passes over the photons, on one core).

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 256 × 256 FLIM image of 256 bins: 0.061 s on one thread, 0.032 s on 14 (1.9×: one pass over the data). On a workstation with 16 cores (32 hardware threads): 0.081 s on one thread, 0.039 s on 32 (2.1×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end NTC -->

**A missing sample** (NaN — Align's band, a bad frame) is left out *(2.0.1)*: the global peak's summed decay is the measured photons' (one missing pixel no longer moves every pixel's peak), `bin_radius` pools the measured photons beside a missing pixel, and a pre-peak background with nothing measured is missing, not 0.

## Design & implementation

*(rough-built + improved 2026-06-05; fine pass — event-native SPC + ROI 2026-06-08; re-pass — finish_op + per-pixel peak + bg subtraction + anisotropic bin + live GUI 2026-06-17; GUI peak/normalisation completion — manual + click-on-decay peak pick + norm readout 2026-06-19; round 3 — reference-window normalisation + absolute window + ratio metric + peak/norm map output 2026-06-19; GUI language pass — toggle-button rows + SlabSlider/decay-band windows + square toggle + Apply progress bar 2026-06-19; v1.3.0; **§3.6 fine pass, increment 34, 2026-09-15 — v2.0.0**; 2.0.1 (149b2): a missing sample left out of the global peak's decay (Phasor's sum, reused) and bin_radius's pool; an empty pre-peak background NaN; **v2.1.0 (156, 0.9.97, the Stage 4 pass on real data)** — every time parameter has a bins form, the rule for one decay in `ops/ntc_engine.h` shared with the dialog's readout, the note and the lane's warnings, `peak_ns` with no schema default, the dialog's *Times in*; no map moves; 0.9.99 (increment 157, 2026-11-17; the dialog only — NTC stays 2.1.0, no number moves): the source's intensity picture with the source's regions, the map's own regions, one cursor — Exp Fit's design of 153c, from the dialog base; **v2.2.0 (157b, 0.9.100, Kai's rulings of 2026-11-17)** — the peak search an interval (`peak_search_t0` / `peak_search_t1`), to the middle of the axis when no end is given; `bg_mode` `pre_rise`; `peak_scope` `channel`; `window_threshold` and `tail_threshold`, gates only when set; a missing sample no candidate of the smoothed search; the dialog on them, with the tail line. The defaults stay 0.3 ns and 9 ns. Numbers move on a long axis with no search end given, and for `per_pixel` + `peak_smooth` on missing samples; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting); v2.2.1 — 162he-c (0.9.136; the review of 162he-b, H-1): the bin width is the decay axis' own step (`FIMSDataItem::decay_step_ns`), not the item's record of it — an image binned along its decay before 0.9.136 recorded the unbinned width, and its windows given in ns were read on bins too narrow by the bin factor; the dialog reads the same value; no value of any other item moves)*

### v2.2.0 — what 156 found, settled (157b, 2026-11-17, 0.9.100). Two things move; neither on a file of up to 512 bins without missing samples.

Kai's rulings of 2026-11-17 on the questions 156's pass left, and his answers
of the same evening on the measurements below (shown before staging):

- **The peak search is an interval** ("peak search should be a interval being
  set by end user. Use similar tools as any other time intervals parameter").
  `peak_search_t0_ns` / `peak_search_t1_ns` (inclusive) and their `_bins`
  forms. They have no schema default and run when a step holds them, over the
  older start and width (`fit_t0`, `peak_search`), which still run when the
  interval is not given — so a step written before 2.2.0 gives its map from
  every door, the Batch table included (the table sends `fit_t0_ns`'s default
  with every step; had the new start carried the default instead, an older
  step's `fit_t0_ns` would have lost to it there). The dialog's row records the
  interval; a re-opened older step shows the same bins and records them as the
  interval (the same map, cell for cell: the offscreen cell).
- **With no end given the global search covers half the remaining decay** —
  it was that, at most 256 bins. **This moves numbers** only for the global
  peak, on an axis where half the remaining decay is more than 256 bins (more
  than about 512 bins), and only when the summed decay's largest bin lay
  beyond the old search: on the foil's 4 096-bin decays
  (`FIR_Alfoil_noDGT_790nm_002.sdt`, true peaks at bins 718 and 698) the bare
  step searched bins 98 to 353, took noise at bins 283 and 325 as the peak and
  read `ntc` 19.2 and 9.09; it searches to bin 2 096 now, finds 718 and 698
  and reads 0.034 and 0.029. Where half the remaining decay is 256 bins or
  fewer the search is the one 2.1.0 ran, whatever the start: on Kai's 256-bin
  files it is bins 6 to 130 as before, and every map is identical to 2.1.0's
  to the bit — 133 maps (nineteen steps on seven items from his four files,
  one of them both unbinned and binned 8 × 8), the 32 maps the review ran on
  block 0 of each file and the photons (five of its eight steps per-pixel),
  and 45 199 of the review's
  47 125 synthetic runs (1 885 steps on 25 items; the other 1 926 are this
  move, 1 924, and the next one, 2). **The per-pixel search keeps its 256
  bins**: the photon path holds a search histogram for every pixel (pixels ×
  search bins × 4 bytes), and a step that ran must not come to need eight
  times the memory. So a per-pixel step with no search end on a long axis
  still searches 256 bins and can miss the pulse (the foil's decays under
  `per_pixel`: 19.2 and 9.09, as before). It is **said** now: where the summed
  decay's largest bin lies beyond that search, the note and the lane say so
  and name `peak_search_t1_ns`. A photon run the memory refuses says what it
  asked for and what narrows it (it ended as a bare "out of memory").

  *What the review caught here.* The build shown to Kai ended the default
  search at the middle of the axis for both searches. That is two bins
  shorter than 2.1.0's on a 256-bin file started at 0.3 ns, and far shorter
  for a later start; it moved per-pixel maps on his own files (12 cells of
  262 144 on `cell1_-075um.sdt` block 0, 806 on `cell1-para_045.sdt` under
  `mean_arrival` with `bg_threshold` 1) and a global step started past the
  pulse's half (`fit_t0_bins` 100 on a pulse at bin 150: every pixel lost its
  value), and on 4 096-bin photon data it asked eight times the memory and
  refused a step 2.1.0 ran. "No map moves on his 256-bin files", as he was
  told, was true of the nineteen steps measured and false of per-pixel
  steps. Withdrawn before staging: the rule above is the old one with only
  the global search's 256 taken off.
- **An interval that ends before it starts is refused**, saying so (a manual
  peak, which is not searched for, runs).
- **The defaults stay 0.3 ns and 9 ns, in the schema** (Kai: "t axis should
  always have real time unit … why not use them as default?"). A first build of
  2.2.0 took the two defaults out of the schema so that a step with no window
  could run the dialog's window on an axis with **no** time step; that is
  withdrawn. A decay axis is expected to carry its step. On one that has none
  the times are read as bins, the defaults too, as before and as Exp Fit,
  Gated Intensity and Phasor read theirs; the note and the lane say which
  times ran as bins and what to do (set the item's time step, or give the bins
  forms). The dialog on such an item records bins, as it did.
- **`bg_mode` `pre_rise`** ("OK. but keep the option for end user to chose").
  `pre_peak` averages from bin 0, and the first bins of a TAC range are blank
  or nearly so: on Kai's binned block its bins 0 to 5 hold almost nothing and
  it takes off nothing. `pre_rise` takes each pixel's mean over the recorded
  bins before the rise, which `ntc::pre_rise_window` finds once on the summed
  decay (each channel's under `peak_scope` `channel`): from the first bin that
  holds four fifths of the median level before the peak, to the bin before the
  last one ahead of the peak still within 2 % of the peak's height above the
  lowest level in between. (The first rule tried — "the first bin that holds a
  count" — took bins 1 to 8 on his block, the TAC's ramp of a few counts, and
  subtracted nothing; the four-fifths rule gives bins 11 to 37.) The step
  fails with the reason when there are no such bins: *no recorded bin before
  the rise* (the bins before the rise hold no counts, the trace starts on the
  pulse, or the pulse is weak against the floor's noise) or *the summed decay
  does not rise to the peak from a lower level before it* (the search does
  not hold the pulse). A detector channel that recorded nothing — no bin of
  its summed decay above zero — is not a reason: it gets no background, and
  the note says *nothing (it recorded nothing)* for it. **It is a rule for one pulse on a flat
  floor.** The review's adversarial decays: a rise that takes more than half
  the bins before the peak gives one bin part-way up it; an earlier pulse is
  averaged in; a ramp longer than the floor is partly taken. The bins are in
  the note and drawn on the dialog's decay so that this is seen; give the
  floor as a `value` there. Numbers: *A floor before the pulse*, above.
- **`peak_scope` `channel`** ("give both as options"). One global peak per
  detector channel, each the argmax of that channel's own summed decay
  (`channel_summed_decays`, Exp Fit's). It is a choice of the global peak:
  `per_pixel` and `manual` do not read it — with `pre_rise` too, whose bins
  are then found on the item's summed decay, ahead of the earliest channel's
  rise. (As first built it still set `pre_rise`'s bins per channel there,
  which the dialog did not record: a re-opened step gave another map. The
  review.) Numbers: *Two detectors*, above.
- **The gate** ("keep the options and let the end user decide to use which
  mode"; and on the tail: "the tail criteria is to help adjust pixel bin size
  … it is not to use to determin the fit time interval"). `bg_threshold` on
  the peak value stays the default. `window_threshold` (the window's total)
  and `tail_threshold` (the mean count per bin of its last tenth —
  `math/fit/poisson_limit.h`, the fitters' tail minimum) are each a gate only
  when set, so they combine and no stored step moves. Neither touches the
  window: both are tests of the counts in it. The tail's first use is the
  readout: the dialog's tail line (`fit_counts_readout.h`, the fitting
  dialogs' — given the words *integration window*, *a map pixel*, *no value*;
  the fitting dialogs' own text is unchanged, compared over 96 cases) says the
  tail of the decay shown and of one map pixel and the binning that reaches
  the minimum, whether or not the gate is set. Numbers: *Which gate?*, above.
- **A missing sample is no candidate of the smoothed per-pixel search**
  ("you can skip"): with `peak_smooth` a bin whose own sample is missing was
  given its neighbours' mean and could win. **This moves numbers** only on
  decays with missing samples under `per_pixel` + `peak_smooth`: on a twin with
  bin 50 missing in every third pixel, 3 594 of 4 096 pixels had a value and
  4 096 have.

**One resolve for the operation and the readout.** `ntc::resolve_on_sums`
takes the step resolved on the axis and the item's summed decay(s) and returns
one `Cfg` per channel (or one) with the global peak and the `pre_rise` bins
set — the plugin and the dialog's readout both call it, so the readout of a
cursor pixel is its cell of the map with the new options too (the offscreen
cell: 49 of 49 cursor pixels, `pre_rise`, a tail gate, one peak a channel on
either channel shown). A step that would give no result (no bin before the
rise) shows the operation's reason in the readout, over the decay.

**Tests.** `test_ntc` 48 → 58: the interval and the older forms; a search with
no end on a long axis, and on axes of up to 512 bins the search 2.1.0 ran for
five starts and both searches; the defaults from every door (bare step,
untouched Batch table, the step that names them) on an axis with a step and
on one without; `pre_rise` (image and photons, its bins in the note, both
reasons, each pixel's own peak, the TAC's ramp); one peak a channel (photons,
a window cut on one channel only, not read by `per_pixel` or `manual`, an
empty detector); the gates on the window (photons at the threshold and just
over a pixel's tail, both gates); the smoothed search's missing sample; the
interval's edges; a photon run the memory refuses; a pulse beyond the
per-pixel search. Offscreen: 156's cell
re-based on the new keys with the 157b section (62 checks), 157's cell (73, on
three files), Exp Fit's (59).

**The independent review** (its own harnesses; nothing of the author's
re-used). Two HIGH: the default search's end (above), and the per-pixel
photon search's memory and refusal that came with it — both withdrawn by
keeping 2.1.0's rule but for the global search's 256. MEDIUM: `peak_scope`
read by `pre_rise` under `per_pixel` / `manual` and not recorded by the dialog
(now not read there); the gate boxes rounding a re-opened threshold (0.25 came
back 0.3: the boxes hold three and two decimals now); `pre_rise` refusing with
one reason for several causes, and an empty channel failing the step (two
reasons; an empty channel is passed over); `pre_rise`'s window on decays that
are not one pulse on a flat floor (said, above and in the help). LOW, done: a
stale sentence in this manual; the older width in the step's summary; a
reversed interval; `peak_search_ns` beside a bins form of 0 in the no-step
note; the "step holds this time" test written three times (`ntc::holds_time`).
LOW, said and left: image and photons differ under `per_pixel` + `peak_smooth`
in pixels whose peak is at an edge of the search (2.1.0's code; in the help
and Known Issues). Its mutants: 34 against `test_ntc`, 13 survived — the tests
above were added for them (the two on the 4 GB guard went with the guard). On
the review's own harnesses after the fixes: 0 of 47 125 runs outside the two
declared moves; its real-file per-pixel steps identical to 2.1.0; of 450
random steps re-opened in the dialog, the 2 that still differ are intervals
that end before they start, which the operation refuses and the row cannot
hold (the restore says so). A threshold finer than the gate boxes' decimals
(three for the tail, two for the window) is still rounded on a re-open.

**Its second pass, on the fixes.** No HIGH. MEDIUM: the note printed "bins
[0, -1]" for a channel passed over as empty (it says *nothing (it recorded
nothing)* now, and the readout its own words); the per-pixel search on a long
axis kept its silent miss (the caution above; an open entry in Known Issues).
LOW, done: `pre_rise`'s two reasons re-cut by what the decay does (rising with
no clear floor before it; not rising to the peak at all) — a rise out of
empty bins had been given the weak-pulse wording; the refusal of a reversed
interval made before the item is summed; the memory message's size of the
counts (48 bytes a cell, 56 with the tail gate); a width of under half a bin
no longer shown in the summary. LOW, left: a detector channel whose signed
values sum to exactly zero in every bin is passed over as empty (difference
images); an interval reversed on an axis shorter than its start is clamped
and runs. Its mutants on the fixed lines: 17, 7 survived — one equivalent,
four now pinned (the manual exemption, an end one bin before the start, the
counts-only memory message, the empty channel's note), two left (the
pass-over's test on a negative sum; which of `bad_alloc` and `length_error`
the test's item throws differs by platform, and one test cannot pin both).

### 0.9.99 — the dialog on the two pictures (157, 2026-11-17). NTC stays 2.1.0; no number moves.

Kai, 2026-11-17, on the audit of the analyser dialogs against 153c's design
("two pictures, two sets of regions, one cursor": only Exp Fit had it): *"The
cursor/ROI design should be consistent throughout … selection of cursor/roi in
the preview images should match as well as corresponding traces and plots."*
Until 0.9.99 NTC's dialog had no picture of the source, the map pane's draw
tools made regions **of the source** (so a region drawn while looking at the map
became Apply's scope), the map had no regions of its own, and the viewer's
cursor was neither drawn on the map nor moved by a click on it.

**The design is the dialog base's now.** Exp Fit's code of 153c moved, as it
was, into `OpDialogBase` (`tools/fimas_viewer/src/op_dialog_pictures.cpp`;
`enable_two_pictures(PicturesSpec)` with the two `AnalyserPane`s, the source
list and the cursor row's uid). The base owns: the source's picture
(`refresh_source_image` — `region_intensity_shared`, the picture of what
`region_decay_shared` reads), the map and its host (`show_map`, `map_host()`),
both lists against their items (`sync_region_lists`, `pictures_scene_changed`),
the last pick (`on_region_picked`, `picked_map_roi()`), the outlines, the one
cursor (`wire_shared_cursor`), the lists' clipboard (`wire_region_clipboard`),
the carry of a dropped preview's regions and pick to the next map
(`keep_map_carry` / `apply_map_carry`), and the frame's hooks for a dialog whose
map is the frame's own preview (`pictures_preview_ready`, the defaults of
`on_base_result_adopting / adopted` and `on_preview_committed`,
`pictures_result_applied` for a direct Apply's result, `pictures_target_changed`
for `on_target_changed`). A dialog gives what is its own through six virtuals
(`pictures_result`, `source_picture`, `refresh_source_roi_list`,
`pictures_region_changed`, `pictures_region_is_roi`, `pictures_plane`). Exp Fit
overrides four of them (its result is `result_id_`, its list its own, a drag
recomputes without the histogram); NTC two.

**NTC's dialog.** The main row is the decay, its controls, and the source's
picture with *Region (source)* (the dialog's region list, now the pane's own —
the four draw buttons and the old list column are gone); the map pane has
*Region (map)*. `recompute_preview` reads `picked_map_roi()` first: its mask on
the grid the map shares with the source, the decay summed, the engine's number
of that decay (`ops/ntc_engine.h`, as 156) — a preview region only;
`step_params(true)` is unchanged, so the step never carries a map region.

**Four things behave differently, none a number:**

1. A region drawn on the map is the map's. (Until now: the source's.)
2. On *Whole image*, a rebuild of the list no longer takes the ROI Manager's
   selection (`RoiListSpec::provider_fallback` on every rebuild: a region drawn
   on the map — any change to the item's regions — moved the region, and
   **Apply's scope**, onto the Manager's ROI). It is taken when the list is
   first built for an item; a new selection in the Manager is followed.
3. In the base, for Exp Fit too: the selection the Manager **already has**
   when the dialog opens, or when its target changes, is noted and not
   followed (`note_manager_selection`); the first selection made after that
   is. Until now the selection first *seen* was followed at the first scene
   change after the dialog opened, whatever caused that change — in the cell,
   a result removed from the tree. The source is `input_id_` (a dialog on the
   base's `retarget` has no `parent_id_` in compute mode, so the Manager was
   not followed there at all).
4. A result that is not a Calculate's preview — re-opened, or made by a direct
   Apply — is shown with its node's other maps on the same grid in the pane's
   selector (the peak / normalisation map). Until now the pane showed a
   Calculate only.

**Checked** offscreen on the viewer's own objects with the real `MainWindow`
(sandbox harnesses, not in the repository): 153c's Exp Fit cell unchanged —
59 of 59 before the move and after; 156's NTC cell (the readout is the map's
cell; the bare step; restore) 30 of 30; a new NTC cell of 57 checks on TTT01
(the picture sums to the whole image's decay; the cursor both ways; a source
region listed, outlined on the picture and the main panel, in the step's
`rois`; a map region owned by the result, listed, its decay the sum of its
3 760 pixels, not in the step; the last pick; copy and paste across; the carry
and the pick across a second Calculate and across an Apply that recomputed; the
kept map equal to the operation's on the dialog's step **to the bit**; *Apply —
update tree* and Recalculate in analysis mode; the Manager's selection; the
result re-opened with its map at once; the source deleted under the dialog).

**The independent review** (its own harnesses on the viewer's objects, the
lifetime paths under valgrind with no error, 26 mutants of the two files
against the cell). No High. Three Medium, all fixed: the first ROI selected in
the Manager after the dialog opened was ignored (the selection was noted at the
first scene change, and that selection *was* the first change — now noted when
the dialog is built and when its target changes); with the peak / normalisation
map shown, any scene change put the pane's selector back on the NTC map
(`map_bound_` was the first output's array — now `map_bound_of_` says whose);
a draw tool armed and put down left `pick_newest_src_` set, so a ROI pasted
later in the Manager became the dialog's region and Apply's scope (153c's code,
and NTC's `roi_select_newest_` before it). Low, fixed: a region drawn on a
Calculate's map after the inspected result was deleted from the tree went to
the deleted item (`map_host()`); the empty map pane kept its tools on after a
preview was dropped; a cursor move re-summed the map region's decay under a map
pick; the duplicates the move left in Exp Fit (`on_base_result_adopting`,
`preview_plane`, the outlines at close) and NTC (`roi_list_built_for_` — the
rule is `RoiListSpec::fallback_first_build_only` in the shared list code).
The cell grew to 73 checks for them (the first Manager selection, the dialog
opened with a ROI selected, the tool put down, the selector, the dropped
preview's pane, a direct Apply's result with both outputs listed, the deleted
result, the outlines at close) and runs on TTT01, on the photon stream
`cell1_c17.spc` and on `cell1_-075um.sdt`; the review's own harness passes on
the fixed code but for one line that counted one region where two had been
drawn.

**Left as they are** (the review's Low, each a design choice or the pane's):
*Apply — new* after a Recalculate leaves the regions drawn on the scratch map
with the result that was inspected (they were drawn on its map); a region
drawn while the peak map is shown is one of the set's (the first output's);
the map pane's frame picker is its own and starts at 0 (its Channel selector
follows the decay's channel since 0.9.102, increment 158b); the dialog's
content is about 1 400 px high, so on a laptop screen it scrolls and the two
pictures are not seen whole together (Exp Fit scrolls there too). The review's
mutants not pinned by the cell: the carry refused onto a map of another source
or grid or one that has regions already (the code is 153c's), the `op_applied`
guards, the source picture's cache key.

### v2.1.0 — the Stage 4 pass (156, 2026-11-17, 0.9.97). No map moves.

Run on Kai's files through the dialog's form, the bare step and `fimas run`:
both blocks of `cell1_-075um.sdt` (SPC-830, 512 × 512 × 256 bins; unbinned and
binned 8 × 8), `cell1-para_045.sdt`, `TTT01.sdt` (SPC-150) and
`cell1_c17.spc` as photons. Nineteen steps on each (every metric, peak mode,
background, window, the peak map, `bin_radius` serial and on the pool, a
region): every map identical to 2.0.1 to the bit, and the dialog's form as it
comes up = the bare step = `fimas run`, cell for cell. (The one exception is
a time of about 10⁹ ns or more, which no step means: see the cast below.)

- **Times or bins** (Kai: "time in ns with bins as the option, as GatedInt").
  Each of the eight time parameters has a bins form (`fit_t0_bins`,
  `fit_t1_bins`, `peak_search_bins`, `norm_lo_bins`, `norm_hi_bins`,
  `abs_t0_bins`, `abs_t1_bins`, `ratio_split_bins`); the manual peak already
  had `peak_bin`. A bins form has no default and **runs when the step holds
  it**. The other way about — the time winning, as GatedInt's does — fails at
  the Batch window: its parameter table sends every default the schema
  declares, a time has one, and a step in bins that went through the table
  would run the default time. (GatedInt's `gate2_ns` has no default, so its
  rule is safe there.) The manual peak keeps its older rule, `peak_ns` when
  the step holds it, and `peak_ns` lost its schema default: until 2.1.0 the
  table sent `peak_ns: 0` beside a `peak_bin`, and a manual peak given as a
  bin — what the dialog records on an axis with no time step — ran at bin 0
  from the Batch window (measured on 2.0.1: every pixel NaN).
- **One rule for one decay.** `ops/ntc_engine.h` (`resolve`, `global_peak`,
  `find_peak`, `window_of`, `compute_pixel`) holds what the plugin's loops
  held; the dialog's readout calls it. The readout had its own arithmetic: its
  peak was the shown decay's own argmax where the operation takes the item's,
  and a missing sample counted as a number. On Kai's binned block the readout
  of a cursor pixel differed from the map's cell at 40 of 49 pixels (up to
  0.068 on 0.45); it is the cell now at 49 of 49, every metric and peak mode,
  with the viewer's bin as the neighbourhood bin. A re-opened step is read by
  the same `resolve`, so a bare step comes up at the operation's defaults (the
  search row kept whatever it held; a recorded `peak_search_ns: 0` came up as
  a one-bin window).
- **The note.** The result says the peak and where it was searched, the
  integration window as bins and ns (and when the trace cut it), the reference
  window, and how many pixels reached the gate. Four cautions go to the note
  and, through `op_note`, to the batch lane and the command line: a map with
  no value (`cell1_c17.spc` under the default threshold: every pixel NaN
  without a word, the largest peak value 3); a gate cutting inside the peak
  bin's counting noise (above: *Where it stops being trustworthy*); a
  neighbourhood bin asked of photon data; the times that ran as bins on an
  axis with no step, by name (a time a form sent beside a bins form did not
  run and is not named). The last two went to the console only. The note
  counts the pixels that reached the gate and, where it differs, those that
  have a value.
- **A count of bins from a double is clamped before the cast**
  (`round_clamp`): a time far beyond any trace overflowed the integer it was
  cast to, and what ran depended on the compiler and the bin width (one bin,
  or the whole trace). It is the end of the trace now, everywhere; the bins
  forms are rounded and clamped the same way.
- The speed note says the photon path is one core. `peak_search_ns`'s
  description says it bounds the global search too.

**Found and not changed** (each moves a number, or is another operation's):

- *The gate and the divisor are one bin* — the table above. A gate on
  something other than the divisor (the window's own counts) would remove the
  selection; it changes which pixels have a value.
- *The bare step on an axis with no time step* runs 0.3 and 9 **bins** (a
  nine-bin window); the dialog as it comes up there runs the rest of the
  trace. The note now says so.
- *The bare step's search is capped at 256 bins*, the dialog's row runs to the
  middle of the axis: on a 4 096-bin axis a peak later than 0.3 ns + 256 bins
  is outside the bare step's search and inside the dialog's.
- *`pre_peak` background* averages the bins before `fit_t0_ns`; on the
  SPC-830 files those bins (0 to 8) are blank, so it subtracts nothing, while
  the decay sits on about 40 counts a bin before the pulse (binned 8 × 8).
- *One global peak for every channel*: on an item of two detectors whose
  decays peak at different bins the later channel is normalised off its own
  peak (the twin: +1.8 %). Kai's SPC-830 files import one item per detector,
  each with its own peak (bins 49 and 52), so they are not affected.
- *`per_pixel` on photon data* allocates channels × planes × pixels ×
  search bins × 4 bytes (385 MB on `cell1_c17.spc`, a 5 MB file).
- *A missing sample can win the smoothed per-pixel search*: with
  `peak_smooth` a NaN bin between two high neighbours has a mean and can be
  the peak; its peak value is then missing and the pixel fails the gate.
- *The decay the dialog draws* pools the planes of a Z stack and the
  detectors of photon data (the shared region gather), which the map keeps
  apart — the limits of "the readout is the map's cell" under *Live preview*.
- *Alt + double-click on an NTC map* (the code findings' "opens as an
  operator: Apply makes a sibling") does not hold on 0.9.96: the map re-opens
  in analysis mode and Apply updates it in place (the result rides along with
  the operator route).

**The independent review** (its own harnesses; 64 mutants of the engine and
the plugin, 36 of which the first ten tests did not notice) found: a duration,
a split and a manual peak multiplied by the bin width after the dialog had
passed through an item with no time step; the dialog's summed decay kept
after the item was changed in place; "pixels with a value" counting passes of
the gate; the gate's caution blind to `peak_avg`; the times-as-bins caution
fired by a step in bins from the Batch table; `peak_search_bins` and
`ratio_split_bins` not rounded and clamped as the rest; the summary line
naming a split that did not run. All corrected, with five more tests.

**Tests** (`NTC156.*`, fifteen; 48 in all): each bins form by its own rule
(precedence, 0, rounding, the clamps, a non-number), the per-pixel and the
global search to the bin, the note's counts on image and photon data and in
a region, the gate's caution at its quarter and its two standard deviations
with `peak_avg`, the times that ran as bins by name; and the first ten: a step in bins = the step in ns of
those bins, to the bit, every window; the bins form runs beside a time, the
manual peak's pair by its own rule; a step in bins through the Batch table's
form (`schema_form::sent_params`) is that step, and the untouched table sends
no bins form and no `peak_ns`; a window in ns follows the bin width and one in
bins does not; the note's sentences; a map with no value; the gate at the
noise (the median 30 % low, said; `mean_arrival` not said); what was not done;
a duration of 1e12 ns; `ntc::compute_pixel` on a pixel's decay = the map's
cell, seven steps.

### v2.0.0 — the §3.6 pass (2026-09-15). Numbers move; here is where.

The op version is bumped MAJOR because three classes of input get different
numbers from 2.0.0 than from 1.3.0. On everything else — a single-plane,
single-detector image or photon file — the result is byte-identical
(measured on `TTT01.sdt` and `cell1_c17.spc`, six parameter sets, every pixel).

- **SPC with a Z axis.** A photon's single frame counter carries both the
  temporal frame and the Z plane (`frame = t_frame·nZ + z`,
  `spc_split_frame`). 1.3.0 read it as a bare frame: every photon whose
  counter exceeded `n_frames` was dropped and the rest were written into
  plane 0 — on the 3-plane / 2-frame fixture, 60 of 468 photons kept and
  planes 1–2 reading **0.0**, a legitimate-looking NTC. 2.0.0 keeps every
  photon in its own plane (per-plane sums 108 / 156 / 204 = 468).
- **SPC with more than one detector.** 1.3.0 never read the channel column:
  both detectors were pooled into channel 0 and channel 1 was left unwritten
  (0.0). 2.0.0 keeps channels separate, one value per (x, y, z, frame,
  channel) as the image path always did.
- **`fit_t0_ns` truncated instead of rounding.** Every other ns key mapped to
  a bin with `round(ns/dt)`; the search start used `int(ns/dt)`. The dialog
  writes its slab bin as ns at 3 dp, so bin 5 of a 12.5 ns / 256-bin axis
  ("0.244") ran at bin 4 — one bin early at 126 of the 256 positions on that
  axis (510 of 1024, 2046 of 4096 on the finer BH settings), moving the
  search start, the pre-peak baseline and the search-window end, and making
  the preview disagree with Apply by a bin. 2.0.0 rounds. The default 0.3 ns
  lands on the same bin either way at 256 and 4096 bins (not at 1024: bin 24 → 25), which is why the real-data
  fingerprints did not move.
- **NaN bins are absent, not fatal.** One NaN bin inside the window used to
  make the pixel NaN; now every sum and mean counts the finite bins only
  (nanmean, as GatedInt), a NaN never wins the peak search, and a decay with
  no finite bin in the peak region fails the signal gate. Zero stays a
  measurement — nothing treats NaN as 0.
- **Uncalibrated axis.** With no bin width the ns keys are read as bin
  indices (what the dialog writes in its " bins" mode), where 1.3.0 ignored
  them and fell back to defaults.
- **Manual peak with neither `peak_ns` nor `peak_bin`** now means bin 0 (the
  schema default) rather than the search start; the dialog always writes one
  of the two.

**Time axis — decided.** Every ns parameter maps to a bin as `round(ns / dt)`
on the bin·dt axis, with no axis origin; `peak_ns` and `mean_arrival_ns` are
reported on the same axis. The dialog writes its slab bins the same way, so a
bin chosen on screen is the bin the op runs at for any dt above a few ps.
GatedInt maps its gates through the TCSPC descriptor's origin; NTC does not —
a deliberate choice (Kai, 2026-09-15: bin·dt is the more flexible reading of
the data), stated here so a batch that mixes the two ops on an axis whose
origin is not zero knows the two read `*_ns` differently.

**Per-pixel peak on SPC** is one peak per (x, y, z, channel) with the frames
collapsed — pulse timing does not change from frame to frame, and collapsing
bounds the search histogram to `nc·nz·ny·nx·search_bins`. The image path
finds each frame's own peak. On data whose peak really moves between frames
the two differ; on the fixtures they are bit-identical.

**What was measured (tests/core/test_ntc.cpp, `NTC36.*`, 14 tests; 33 in all).**
On the fixtures36 geometric decay (256, 128, 64, … — every gate sum an exact
rational): every element of a 3×2×2-plane×2-frame×2-channel image equals
255/1024 exactly; SPC on the same photons equals ND bit-for-bit per pixel for
eight parameter sets (each metric, each mode, the peak map included); every
mode against its closed form (mean arrival `Σ(t−t₀)I/ΣI`, ratio 384/126,
reference window 63.75/96, absolute gate `geo_mean(2,5)/256`, fixed and
pre-peak background, manual peak in ns and in bins, `peak_avg`, the bounded
search window); per-pixel peaks on six differently shifted decays (ND and
SPC); the neighbourhood bin sums (XY 24 gains, Z 3 planes, frames 3, `bin_x`);
SPC-Z every plane; two detectors separate; the 3-dp round trip at every bin of
the BH axis; uncalibrated ns-as-bins; NaN bins; single pixel, bare decay,
single bin, off-image region, all-zero, the gate at equality; scatter refused;
the Poisson field above (σ, RMSE, MRD, median bias, SPC = ND per pixel); the
batch contract (26 keys, each with default + description + `###` heading;
every key reaching the computation from JSON; `describe_params` naming every
mode).

**The dialog (step 5).** On the §8 analyser frame: `enable_analyser_frame()`,
an `AnalyserPane` under the action row for the map Calculate produces
(`on_preview_ready`), the pane's ROI host pointed at the input. Everything
item-dependent is now re-derived in `on_target_changed()`: dt, bin count,
slab limits and the ns boxes (33/33b), **and** the slab ranges + duration
default — reset to the defaults for the new axis only when the bin count
changed (constructed on a result they were [0,0] until a restore landed;
across a retarget to an item with another bin count they were stale bins), a
same-item refresh keeping what the user or the restore set; the Z / frame bin
boxes are always built and enabled only while the target has that axis
(`build_params` emits an enabled box only; `load_params` refuses a `bin_z` /
`bin_frame` recording onto an item without that axis, saying why); the
preview is discarded on every retarget. The ratio metric's default split in
the preview is now the op's (half the requested window, not half the window
clamped to the decay end). `load_params` unchanged otherwise (33), the
region-refusal wording as in 33b.

**34b — what the walk-through of 0.2.91 found (2026-09-16; app 0.2.92, no
operation change).** Three things the harness had not measured, all seen on
the real dialog with the mouse:

- *A region drawn on the map did not appear in the dialog's region list until a
  second one was drawn.* It had landed on the source (the main viewer and the
  ROI Manager showed it at once); the dialog's `scene_changed` handler decided
  whether to rebuild its list by row count — `rows != n + 1` — and this list
  has a **cursor row**, so n regions are n + 2 rows and the test is silent
  exactly when one region has just been added. GatedInt has the same row and
  the same test. Both now ask `roi_list_stale_shared()` in the base, which
  walks the item's regions and the list's rows by **uid** under the refresh's
  own enclosed-only filter; a row count never decides again. Measured
  (`output/agent/harness/ntc_gui34b.cpp`): one region drawn → one row, both
  dialogs, before the fix FAIL, after ok; a replaced region with the same
  count → the new uid shown; all deleted → the special rows only.
- *The map was a thumbnail.* The pane's tool row (32 px) and LUT strip
  (154 px) come off the top of its height, and its 220 px minimum left the
  image ~30 px at the dialog's minimum size (the decay row above cannot drop
  below the trace-control strip's 406 px, so the pane sat at its minimum).
  The minimum is 400 (NTC and GatedInt): 207 px of image at the minimum size,
  measured; the dialog's minimum height goes 1146 → 1326 (`fit_to_screen`
  scrolls it on a shorter display, as before).
- *An autosave tick while the dialog held a Calculate preview saved the
  preview.* The restore then showed a second `…_ntc` and `…_ntc_peakmap` under
  the source with no Apply behind them. `FIMSDataItem::transient_preview` says
  "never persisted"; nothing in `save_session` honoured it. Now
  `session_ids_to_save` drops such items unconditionally — autosave or explicit
  save (`tests/core/test_operation_graph.cpp` `SessionSaveSkipsTransientPreviews`,
  4 items saved before the fix, 2 after). This is a §8-frame-wide fix: every
  analyser with Calculate had it. The op node behind a dropped preview is still
  written (as for a live item) and is inert on load.

Also seen and left as is: a region drawn in a dialog is named `Scan N` by the
shared `RoiPanel::add_prepared_roi` (its default label for a prepared region),
where the main viewer names its own `Rect N` — a naming choice in the ROI
manager, not this dialog; and the trace-control strip's 406 px minimum, which
is what sets the analyser dialogs' height, belongs to that shared widget.

**Purpose.** A fit-free lifetime-shape proxy from a FLIM decay, used as a
calcium readout for lifetime-sensitive dyes (e.g. OGB-1). NTC is the mean of the
peak-normalised decay over a window after the peak — larger NTC = more area in
the normalised tail = longer effective lifetime.

**Inputs / outputs.** Input: any TCSPC item (ND or SPC). Output: `RESULT_ND`,
TCSPC removed, a single PARAMETER (`NTC`, `mean_arrival_ns` or `ratio`, by
metric).

**Algorithm.** Find the peak bin (global from the summed decay, or per-pixel —
see `peak_mode`), searching from `fit_t0_ns`; per pixel, take the peak value
(mean over peak ± `peak_avg` bins), threshold on the raw value, then
`NTC = mean((decay−bg)/(peak_value−bg))` over `[peak, peak + round(fit_t1/dt) − 1]`
(`bg` from `bg_mode`, default 0).

**MATLAB delta (`op_NTC.m`) + improvements.** The core matches MATLAB
(peak-normalise, mean over the post-peak window). Differences/additions:
- *Global vs per-pixel peak (`peak_mode`).* MATLAB finds each pixel's peak by
  spline-smoothed search; FIMAS **defaults** to one global peak bin from the
  summed decay. For FLIM the peak is set by the pulse/FIR timing and is
  essentially common across pixels, so the global peak is **more robust at low
  photon counts** (a per-pixel search can lock onto a noise spike). The re-pass
  added `peak_mode:"per_pixel"` for MATLAB fidelity: each pixel's own peak,
  searched in a bounded window after `fit_t0` (`peak_search_ns`), optionally
  de-noised first (`peak_smooth`). The same window bounds the **global** search
  too (the schema text names per_pixel only): the global peak is the largest
  bin of the summed decay in `[fit_t0, fit_t0 + peak_search_ns)`. For SPC this is event-native (see Re-pass).
- *Robust peak value (`peak_avg`).* MATLAB normalises by the single peak bin
  (and has a commented-out 3-bin average). Exposed as `peak_avg` (0 = single
  bin, default/faithful; >0 averages peak±N to cut noise).
- *`mean_arrival` metric (new).* An optional, more principled fast lifetime
  proxy: the **first moment** `Σ(t−t_peak)·I / ΣI` over the window (ns). It needs
  no normalisation and is strong at low photon counts / short lifetimes (see
  `docs/FIMAS_Fitting_Design.md` on moment methods); for a mono-exponential over
  a long window it approaches τ.

**Fine pass (2026-06-08).**
- **Event-native SPC.** The SPC path previously built a per-pixel micro-time
  histogram (`n_t × n_pixels × n_frames` floats). Rewritten to one photon pass
  accumulating, per pixel, only the three counts the metric needs — peak-region
  count (→ peak value), window count, and the first-moment sum — so
  `NTC = N_window/(peak_value·n_window_bins)` and
  `mean_arrival = moment/N_window`. `O(N_pixels)` memory, results identical to
  the binned path. This is the plan's "SPC-native first-moment".
- **ROI restriction** (`OptionalRestrict` + `Mask`) on both ND and SPC.
- **Batch contract.** `describe_params` added.

**Re-pass (2026-06-17, v1.2.0).**
- **`finish_op` migration.** Output wiring moved to the shared `finish_op()`
  helper, which re-derives axis calibration from the OUTPUT dims — fixes a latent
  bug where the dropped-TCSPC result kept the input's `dt` (now zeroed for the
  intensity-style map). Brings NTC to the LineProfile/RadialProf standard.
- **Per-pixel peak (`peak_mode:"per_pixel"`).** ND: per-pixel (optionally
  smoothed) argmax in the bounded search window. SPC: **event-native** — a first
  photon pass histograms only the BOUNDED search window (the single axis range
  the criterion needs, never the full decay) per **spatial** pixel (collapsed
  over frames, since the peak is frame-independent timing → robust + bounds
  memory to `ny·nx·search_bins`); a second pass accumulates the metric counts.
- **Background subtraction (`bg_mode`).** `none` (default) | `pre_peak`
  (per-pixel mean of the bins before `fit_t0`) | `value` (fixed `bg_value`). The
  metric becomes `(decay−bg)/(peak−bg)` (NTC) and the first moment of `(decay−bg)`
  (mean_arrival). The signal gate stays on the **raw** peak count, so background
  changes the value not the validity. SPC computes it event-native from a
  pre-peak count accumulator + closed-form window sums. Closes the noted-future
  bias item — a flat offset pulls `mean_arrival` toward the window centre.
- **Anisotropic neighbourhood bin.** `NeighbourhoodView` extended to per-axis
  half-widths; `bin_x`/`bin_y`/`bin_z`/`bin_frame` (with `bin_radius` the XY
  isotropic shorthand) realise the MATLAB `bin_dim [t,X,Y,Z,T]` (the inner/TCSPC
  axis is never binned). ND only (SPC stays event-native; bin ignored, with a line on stderr only — NTC
  writes no note on its result).
- **Live GUI** — see below.

**Parameters.** `fit_t0_ns` (peak-search start / pre-peak bg boundary),
`fit_t1_ns` (relative window after peak), `bg_threshold` (min raw peak counts),
`peak_avg`, `metric` (`ntc`|`mean_arrival`|`ratio`) + `ratio_split_ns`,
`peak_mode` (`global`|`per_pixel`|`manual`) + `peak_ns`/`peak_bin` +
`peak_search_ns` + `peak_smooth`, `norm_mode` (`peak`|`window`) +
`norm_lo_ns`/`norm_hi_ns`, `window_mode` (`relative`|`absolute`) +
`abs_t0_ns`/`abs_t1_ns`, `bg_mode` (`none`|`pre_peak`|`value`) + `bg_value`,
`peak_map` (2nd output), `bin_radius` (XY) + `bin_x`/`bin_y`/`bin_z`/`bin_frame`
(anisotropic, ND-only), `rois` (restriction).

**Edge cases.** Raw peak value < threshold → NaN (equality passes). NTC with
`peak−bg ≤ 0` (bg ≥ peak) → NaN. `mean_arrival` with no timing (`dt ≤ 0`) →
arrival in bins (warning), and every `*_ns` key read as bins. Window clamped
to the decay. ROI-excluded pixels → NaN; an empty region → all NaN. NaN bins
skipped; a pixel with no finite bin at the peak → NaN. All-zero decay → NaN
for every metric, never 0 or ∞. SPC neighbourhood bin requested → ignored
(a stderr line; nothing on the result), event data stays event-native. Scatter → refused by `canApply`.

**Performance.** ND: one peak pass + one per-pixel pass (per-pixel peak adds a
tiny bounded argmax). SPC global peak: one peak pass + one photon pass,
`O(N_pixels)` memory. SPC per-pixel peak: a second photon pass + a bounded
`O(nc·nz·ny·nx·search_bins)` search histogram (frames collapsed).

**Round 3 (2026-06-19, v1.3.0) — decoupled window / normalisation / metric.** The
metric core was refactored (`compute_pixel` + `resolve_window`) so the three choices
are independent, which also keeps the SPC path event-native:
- **Reference-window normalisation** (`norm_mode:"window"`, `norm_lo_ns`/`norm_hi_ns`):
  divide by the mean over a fixed bin range instead of the peak height — a stabler
  denominator. SPC adds a `cntNorm` accumulator over the (absolute) range.
- **Absolute integration window** (`window_mode:"absolute"`, `abs_t0_ns`/`abs_t1_ns`): a
  fixed `[t0,t1]` gate instead of `fit_t1` after the peak; the peak is still found (gate +
  normaliser) but the window is constant, and `mean_arrival`'s moment origin = the window
  start. The SPC integration window is hoisted unless it tracks a per-pixel peak.
- **Ratio metric** (`metric:"ratio"`, `ratio_split_ns`): early/late window count ratio, a
  third fit-free proxy (early = first `ratio_split` of the window, late = the rest; default
  = half). SPC keeps `cntEarly`/`cntLate`.
- **Peak / normalisation map** (`peak_map:true`): an opt-in 2nd output image
  (PARAMETER `{norm_value, peak_ns}`) to QC peak finding + scaling across the field;
  ND + SPC, emitted via `finish_op_multi`.

**Future (noted).** A more principled background could come from a fitted
constant offset via the shared `core/math/fit` backend (the current `pre_peak`
estimate assumes a flat pre-rise baseline). SPC per-pixel-peak memory is bounded
but still `nc·nz·ny·nx·search_bins`; tiling would remove even that for huge fields.

**GUI (live, 2026-06-17; peak/normalisation completion 2026-06-19).** `NTCDialog`
is a live-preview dialog (mirrors RadialProf/LineProfile): pick "Whole image" or
an enclosed ROI; the `DecayPanel` plots that region's summed decay with the
detected peak marked and the integration window shaded, refreshing live.
Completion focused on the op's two decisive quantities — the **peak** and the
**normalisation value**: peak mode is `Auto (global)` | `Auto (per pixel)` |
`Manual`, and the user can **click or drag directly on the decay** to place the
peak (`DecayPanel::set_pick_marker` + `marker_moved`, a reusable opt-in left-drag
marker; switches the mode to Manual and drives `peak_ns`/`peak_bin`), or type it
in the position box; switching to Manual seeds the box from the current auto
peak. The status line shows the **normalisation value** (`peak @ t = N cts`) so
the divisor is explicit. Other controls: peak search start, integration window
(after-peak duration or absolute gate), BG threshold, peak averaging, metric
(NTC / mean arrival / ratio + split), peak smoothing, normalisation (peak or
reference window), background subtraction, neighbourhood bin (XY / Z / frame),
and a peak/normalisation-map output. The preview mirrors every mode. Keep-open
after Apply.

**GUI language pass (2026-06-19).** Brought the dialog to the app's widget
vocabulary: every mode selector (metric, peak mode, normalisation, window,
background) and the peak/normalisation-map output are **square monochrome
icon-toggle buttons** (no text — the tooltip names each), via
`fimas_ui::make_toggle_icon` (the shared 32px blue-when-checked button, factored
from `make_toggle`) + per-option painted glyphs (`ntc_glyph()`), grouped in
`QButtonGroup`s. This replaces the dropdowns; see the icon-language rule
(`FIMAS_Final_Pass_Principles.md` §2.1). The two absolute windows (the absolute integration
gate and the reference-normalisation window) used a **`SlabSlider`** over the
TCSPC axis (min/max boxes + a draggable band, ns thickness readout; the standard
range row since 90d), shown only
in their respective modes — and the window band can **also be dragged directly on
the decay plot** (`DecayPanel::set_window_editable` + `window_edge_moved`; a
reusable opt-in edge-drag that takes priority over the marker pick). Apply shows a
**progress bar with cancel**: the op overrides the progress-aware 5-arg `execute`
and reports over the ND pixel loop / SPC photon passes (`set_progress` +
`is_cancelled`; cancel returns no output, surfaced as a silent abort).

**Layout reorg (2026-06-19).** Controls grouped in logical order: **Peak**
(peak-search window, peak mode, peak averaging + BG threshold) → **Integration
window** → **Metric** → **Normalise-by** (Background to its right on the same
row) → output (peak/norm map, neighbourhood bin). The integration window's
duration box and absolute-gate slab live in a `QStackedWidget` swapped in place,
so toggling relative⇄absolute never reflows the row. Two-control rows use the
horizontal space. **"Peak search from" became "Peak search window"** — a
`[start, end]` `SlabSlider` (`slab_search_`; the range row `search_rng_` since
90d) instead of a single start value;
the op now **bounds the global-peak argmax to that window** (`[t0, t0+search_bins)`,
matching per-pixel), so the search-window end is honoured for every mode
(`build_params` maps the slab → `fit_t0_ns` + `peak_search_ns`). The relative-
duration glyph is two bars + a double arrow; the absolute glyph is bars on a
time-axis baseline.

**Region + target modes (2026-06-26).** Three closing GUI items brought NTC to
the Phasor/ExpFit interaction standard. (1) The ROI draw buttons are now
**icon-only `QToolButton`s** (`fimas_ui::make_roi_icon` rect/ellipse/polygon/
freehand), matching the app's no-text vocabulary. (2) A **Cursor pixel** region
(row 0 of the region list, sentinel uid `kNtcCursorUid`) follows the free cursor
(`OpDialogLiveBus::cursor_moved` + `cursor_provider_`): the preview samples a
`(2r+1)²` window around the hovered pixel where `r` is the neighbourhood-bin
radius (kept in sync with the viewer's binned cursor), exactly like ExpFit's
cursor mode. (3) **Compute vs analysis target** (`set_target` /
`input_is_ntc_result` / `do_apply`, mirroring `ExpFitDialog`): selecting a raw
image keeps COMPUTE mode (Apply saves a new result); selecting an existing NTC
result (its op-graph node is the `NTC` op) switches to ANALYSIS mode — the preview
re-points to the result's parent and the apply button reads **"Recalculate →
update tree"**, recomputing on the parent and copying the new map + node params
into the existing item **in place** (then discarding the throwaway), so re-tuning
never piles up siblings. NTC keeps the base's single apply button (its `DecayPanel`
already serves as the live preview, so it needs no transient preview *item* like
ExpFit/Phasor) — the ctor disconnects `apply_btn_` from the base `on_apply` and
points it at `do_apply`, which replicates the progress-dialog + ROI-restrict
handling. In-place update is taken only for a single output; a multi-output
recompute (peak/norm map on) shares one source node and instead reveals a fresh
set. `scene_changed` routes re-targeting through `set_target`, which also re-limits
the TCSPC slabs to the new source. (Item 3 was superseded in increment 34, v2.0.0
above: the target modes are the base's `retarget` / `input_is_own_result` /
`on_target_changed`, Apply is the shared frame's `on_apply`, labelled **Apply —
update tree** in analysis mode, and `do_apply` is gone.)

**Tests (1.3.0 set, kept).** `tests/core/test_ntc.cpp`: canApply; NTC vs an independent reference
on a known mono-exp; `mean_arrival` vs its reference first moment (and < τ for a
truncated window); below-threshold → NaN; **SPC event-native NTC** (deterministic
photon bins → 0.18); **ROI restricts** to the mask; **finish_op** drops TCSPC +
zeroes dt; **per-pixel peak** (ND + event-native SPC, peaks at different bins);
**SPC mean_arrival** (analytic moment); **background subtraction** (pre_peak
de-biases mean_arrival; SPC fixed value); **anisotropic bin** (`bin_x`,
`bin_frame` lift a sub-threshold pixel/frame above the gate); **manual peak**
(honours the user-given bin over the auto peak); **reference-window norm**,
**absolute window**, **ratio metric** (deterministic SPC bins → exact values);
**peak_map** (2nd output present, PARAMETER {norm_value, peak_ns} correct).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
