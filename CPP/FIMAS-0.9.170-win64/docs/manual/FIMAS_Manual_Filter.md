# Filter — the common filters, per axis

Smooth, average, median, sharpen, take the background out of or
frequency-filter an image item along any of its axes: x and y (an image), z
(a stack), T (a movie's frames) and the decay axis (a FLIM item's time bins),
or over x and y together in the complex plane — the filter tools of an image
program (Kai,
2026-10-23: "a lot of common filter tools already exist with imaging analysis
software such as ImageJ or tools such as Photoshop"), on FIMAS's items and
with FIMAS's units. The axes not chosen are left alone: a Gaussian in x and y
smooths every frame of a movie on its own; a Gaussian on T alone smooths every
pixel's time course and leaves the picture sharp.

## At a glance

**What it is for.** Taking noise out before something is measured on the
picture (a segmentation, a threshold, a peak), taking a glitch out (a median),
smoothing a time course, or taking a frequency band out of one — a heartbeat
at 0.77 s from every pixel's trace, a scan-line ripple from an image;
sharpening edges (an unsharp mask), picking out spots of a size (a difference
of Gaussians), taking an uneven ground out from under the structures (a
top-hat — ImageJ's subtract background), or taking a periodic pattern out of
an image by its peaks in the spectrum (the FFT over x–y with regions).

**When to use it — and when not.** Use it when the thing to remove is a
*scale* (noise finer than the structures, a rhythm at a known period, a slow
drift) and the axes it lives on are known. For the artefacts Detrend knows —
glitches found by their statistics, a bleach, rhythms found and tested —
use [Detrend](FIMAS_Manual_Detrend.md): it decides what to remove; Filter
removes what it is told. For uneven illumination across the field or along z
use [Shading](FIMAS_Manual_Shading.md). A filter changes values everywhere
(a Gaussian spreads a transient, a mean lowers a peak): an analysis of
amplitudes is better run on the unfiltered data, with the filter's result as
the guide.

**Choosing the parameters.** `type`: **gaussian** (the width is σ; its full
width at half maximum is 2.355 σ, the kernel reaches ± 3σ), **mean** (a box of
± the radius — radius 1 is 3 × 3, 2 is 5 × 5 — a running sum), **median** (the
median over the box of the chosen axes *together*: a 3 × 3 median is axes x, y
and width 1; a glitch pixel goes, an edge stays where it was), **unsharp**
(the unsharp mask: the image plus `amount` times what a Gaussian of σ takes
out, I + amount · (I − G) — 1 doubles the detail, 0.5 is gentle), **dog** (a
difference of Gaussians, G(σ) − G(`ratio` · σ): what lies between the two
sizes, the ground at 0 — 1.6 approximates a Laplacian of Gaussian), **tophat**
(the image less its background: the background is the opening by the box of
the radius — the largest values a box or a disc of that size fits under, a
flat ball rolled under the image — so structures smaller than the box stay
and the ground goes; `objects` **dark** for dark structures on a bright ground
— the closing less the image; `output` **background** gives the background
itself; `presmooth`, on by default as in ImageJ, finds it on the image
smoothed by ± 1 sample first, so noise does not pull it down), **fft** (a
transfer function along each chosen axis: `pass` **low** keeps what is slower
or larger than the cut-off length, **high** what is faster or smaller — the
mean is kept, so the values stay in their range — **band** what lies between
the cut-off length and `band_ratio` times it (half amplitude at each), and
**notch** takes out a band of ± `notch_bw` about it; `edge` **gaussian** is
half amplitude at the cut-off with no ringing, **butterworth** of `order` is
sharper; the line is mirrored to twice its length for the transform, so ends
that differ — a bleach, a ramp — do not ring). A mean's, a median's or a
top-hat's box has its x–y part a square, or with `shape` **circle** ImageJ's
disc (a pixel is in it when dx² + dy² ≤ r² + 1: radius 1 is the 3 × 3 square,
2 the 21-pixel disc in 5 × 5, 3 the 37-pixel disc in 7 × 7); along z, T and
the decay the box is a run of ± the radius. `border`: what a kernel reads past
the item's edges — **renormalise** (nothing; the weights of the samples there
renormalised, so a constant stays a constant to the edge: 1.0's rule),
**mirror** (the item mirrored about its edge, half a sample out) or **zero**
(the edge darkens).

**The FFT over x–y** (`fft_mode` **xy**) is the 2-D transform of every x–y
plane — x and y together, the complex plane — and the way to take a periodic
pattern out of an image: an interference, a scan's ripple, a grid. The `pass`
is radial there (the x and y widths are the cut-off lengths, an ellipse in the
plane; **none** leaves the regions alone), and `regions` of the spectrum are
each **kept** (only what is kept passes) or **taken out**, each mirrored
through the origin — a real image's spectrum is symmetric, so a pattern's peak
has its twin across the centre — and soft-edged by a Gaussian roll-off of
`soft` bins (0: a hard edge, which rings). The shapes: an **ellipse** (u, v
its centre, ru, rv its radii), a **rect** (u0, v0, u1, v1), a **polygon** (its
points), a **wedge** (an angle range a0 to a1 in degrees as seen on the
spectrum — 0 to the right, 90 up, counter-clockwise — and the radii r0 to r1
it spans: stripes at right angles to it) and an **annulus** (radii r0 to r1: a
band of sizes in every direction). u is the frequency along x, v along y — v
grows down the picture, as y does — in cycles/µm through the pixel size
(`freq_unit` **px**: cycles per pixel, for an item without one), so a step
drawn on one item serves another of another size. The mean passes whatever the
mask says (`keep_mean`; off, a region kept away from the mean gives the
pattern alone about 0). The radial pass runs on the plane mirrored to twice
its size each way, so its edges do not wrap (a ramp stays a ramp to its ends,
as along an axis); the regions act on the plane's own transform, so what they
cover goes — a pattern periodic in the plane goes exactly; a region on an axis
also takes out the share of the plane's edges there, and the edges may ring a
little. Real stripes are not periodic in the plane, and leak at its edges
whatever is done: the interior is where the result is to be read. z, T and the
decay are left alone — filter them in a step of their own. `axes`: any of x, y, z, T,
decay; an axis the item lacks is skipped (so one step serves an image and a
stack). `width` is the width on every chosen axis in samples — px, planes,
frames, bins; `width_um` is the spatial axes' width in µm through each
axis's pixel size and `width_seconds` T's in seconds through the frame time
(each overrides `width` on its own axes, the other axes keep `width`); an
axis's own width (`width_x`, `width_x_um`, `width_T_seconds` …) overrides
them all. A length in seconds that is a whole number of frames to within
rounding is that number of frames, as in Detrend; a mean's, a median's or a
top-hat's radius is rounded to whole samples, and the note says the number
used and the x–y box or disc it makes. A NaN sample is left out of its
neighbours' sums and stays NaN (the FFTs fill it with the line's or the
plane's mean for the transform and put it back). `channels`: those filtered (the others are
copied). A photon item is filtered as its counts grid, the decay summed
(`spc_decay` keep filters every decay bin's image instead — a FLIM array, as
large as the grid).

**What you get, and how to read it.** One float item of the input's shape,
`<name>_filter`, with a note that says the step in words ("gaussian x σ 2 px,
y σ 2 px"; "median x ±2 px, y ±2 px; the disc of 21 px in x-y"; "fft over x-y
the regions alone; 1 region of the spectrum (1 taken out, in cycles/µm,
mirrored through the origin, edge 2 bins)"). A median of an integer image is
still whole numbers, in a float item. The values of a high-pass, a band-pass
or a notch keep the line's mean, so a picture stays a picture; a difference of
Gaussians and a top-hat sit about 0 (the ground taken out); what was taken out
is the input minus the result (Arithmetic), which the dialog shows as its
*difference* picture.

**The dialog** (the standard analyser frame; 1.0.1 in increment 129, 1.1.0 in
130, 1.1.1 in 131). On top the choices — the filter and its own rows (unsharp's amount, the
second σ, the top-hat's structures, result and smoothing; the shape for a
mean, a median or a top-hat; the border), one row per axis the item has with
its tick and its width (px or µm by the Units switch at the head of the axes —
a radius of whole samples in px by default, until the switch is used; frames
or seconds for T, seconds by default on a real clock) and **beside each width
what it means** (a Gaussian's FWHM and reach, a box's run across, what an FFT
keeps — "keeps > 2 px", "keeps 2 px – 20 px"), under them **the x–y box or disc** in a line
("the disc of 21 px (in 5 × 5)"); the FFT's direction (each ticked axis, or
x–y together), pass, edge and band; with the FFT over x–y the **regions**:
*+ wedge*, *+ annulus*, *remove*, *clear*, a small table of the
regions (each one's shape, keep or take out, and its numbers to type in, in
the unit the legend under it says), the edge in bins and *keep the mean*; the
channels, a photon item's decay, and the plane shown (the frame and z each
with a slider beside the number) — beside them the picture: the plane chosen (frame, z, channel) **filtered live** through the
operator's own engine on the block of the movie its filter reaches (the plane
whole in x and y; along z, T and the decay the kernel's window about the
plane, the whole axis for an FFT), so what is shown is what Apply makes (a
channel not among those filtered is shown as the input, which is what Apply
leaves it); the input or the difference by the Picture choice. With the
FFT over x–y a second picture stands beside it, **the spectrum** of the plane
shown, with the draw tools (ellipse, rectangle, polygon, freehand, select /
move) above it: its log power, the mean at the centre, u across and v down,
drawn at its physical aspect — Δu by Δv — so an angle on it is the angle a
wedge records; the regions are drawn on it, moved and resized with the select
tool, the table follows, and the plane beside it is filtered through them
live. Its *Show* choice gives **the spectrum through the mask** instead (what
passes, the mirrors, wedges, annuli and soft edges all in it). It is shown on
a plane of any size, before and after Calculate, and before any region (the
plane beside it then the input); it is computed once per plane and choice
(stepping the plane after Calculate, once the steps pause), its contrast the
picture's own (no LUT strip), and the dialog widens to hold both pictures
(within the screen). Regions in cycles/µm cannot be drawn on an item without a
pixel size: the spectrum's axes are then in cycles/px and the readout says to
clear them first. A block over 4 M values shows the input at the plane shown until Calculate; a line
scan's picture is the line against time. The regions are in cycles/µm on an
item with a pixel size and in cycles/px on one without; drawn on one item and
followed to another without a pixel size, they cannot be drawn there (the
dialog says so) until they are cleared, when the next is in cycles/px. A
number typed into the table that makes a region none (a radius of 0, a wedge
of no angle) is not taken, and the readout says why. After Calculate the picture is the whole
result at the plane shown — the Frame / z / Channel spins step through it,
the pane's own pickers stay hidden — until a parameter moves, when the live
plane returns. A median's live plane is computed on that plane alone (the
rest of the block is copied, not filtered): a median with z ± 3 costs its
plane's 3 × 3 × 7 boxes, a seventh of filtering the whole block. With no axis
ticked there is nothing to filter, and the dialog says so (Apply refuses: the
step's empty axis list would read as x and y). In the middle Copy ▸ Calculate ▸ Apply. Along the bottom the
**trace** before (grey) and after (blue): at the cursor ± a bin (the pixel
clicked in the picture or in the main viewer; the bin is the viewer's cursor
bin, the two kept in step), in the selected regions of the ROI list, or the
medians — along the axis chosen (the first filtered one until you choose;
traced along z or t, a click or a drag on the plot shows that plane or frame
in the picture, which the row says beside the axis while the plot shows a
trace — and, traced across x or y, it offers *along z* (a stack) or *along t*
(a movie) as a link; a line scan's picture is the whole of T, so it has no
frame to choose and no Frame row) —
through the engine on the block the trace needs before Calculate, from the
result after it; with the standard trace tools, and to its right the result:
the step in words, the block the live plane was filtered on and its time, the
result's note after Calculate. Apply puts the result in the tree.

## Batch parameters

```json
{"type":"gaussian","axes":["x","y"],"width_um":1.0}
{"type":"median","axes":["x","y"],"width":1}
{"type":"fft","axes":["T"],"pass":"notch","width_T_seconds":0.77,"notch_bw":0.2}
{"type":"mean","axes":["T"],"width_T":2}
{"type":"median","axes":["x","y"],"width":2,"shape":"circle"}
{"type":"unsharp","axes":["x","y"],"width_um":1.0,"amount":0.6}
{"type":"tophat","axes":["x","y"],"width_um":5.0}
{"type":"fft","axes":["x","y"],"pass":"band","width":2,"band_ratio":20}
{"type":"fft","fft_mode":"xy","pass":"none","regions":[{"shape":"ellipse","action":"remove","u":1.25,"v":1.25,"ru":0.3,"rv":0.3}]}
```

A bare step `{}` is a Gaussian of σ 1 px in x and y — the dialog as it comes
up. The dialog records only what its kind uses (an unsharp step its
`amount`, a top-hat its `objects`, `output` and `presmooth`, the FFT over
x–y its `regions`), and the defaults it leaves out are the schema's.

<!-- examples:begin Filter -->
## Worked examples on the template data kit: Filter

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f20_images.fimas`, item `radial_pattern`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

```json
{"type":"gaussian","axes":["x","y"],"width":2}
```

the radial pattern smoothed by a 2-D Gaussian of σ 2 px: the peak of 1000 comes down to the weighted mean of its surroundings, the field's mean is kept but for the edges. It returns: the max = 628.4 (within 0.05); the mean = 77.95 (within 0.01).

**`f20_images.fimas`, item `striped_field`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

```json
{"type":"fft","fft_mode":"xy","pass":"none","regions":[{"shape":"ellipse","action":"remove","u":2.5,"v":2.5,"ru":0.3,"rv":0.3}]}
```

a cell under stripes of ±20: the FFT over x-y with the stripes' peak taken out of the spectrum (an ellipse at (2.5, 2.5) cycles/um, mirrored by itself) leaves the cell on its ground - its peak of 150 the brightest again (the stripes' crests reached 167), the mean the cell's on the ground. It returns: the max = 150 (within 0.5); the mean = 100.92 (within 0.005).

<!-- examples:end Filter -->

<!-- parameters:begin Filter -->
## Parameter reference: Filter 1.1.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `amount` | number | `1.0` |  | unsharp: how many times the detail the Gaussian takes out is added back (0-100; 1 = 100 %) |
| `axes` | array of string | `["x","y"]` | `x`, `y`, `z`, `T`, `decay` | The axes filtered: x, y, z, T (frames), decay (the TCSPC axis); an axis the item lacks is skipped |
| `band_ratio` | number | `10.0` |  | fft band: the long cut-off as a multiple of the width (what lies between the width and band_ratio x the width is kept; 1.01-1000) |
| `border` | string | `"renormalise"` | `renormalise`, `mirror`, `zero` | What a kernel reads past the item's edges: nothing (the weights of the samples there renormalised), the item mirrored about its edge, or zeros (not the FFT: it mirrors the line along an axis, and the plane for the pass over x-y) |
| `channels` | array of integer | none |  | The channels filtered (empty = all); the others are copied |
| `edge` | string | `"gaussian"` | `gaussian`, `butterworth` | fft: the shape of the transfer function's edge — half amplitude at the cut-off either way; gaussian has no ringing, butterworth (of `order`) is sharper |
| `fft_mode` | string | `"axes"` | `axes`, `xy` | fft: along each chosen axis on its own, or over x and y together (the 2-D spectrum of every plane: a radial pass with the x and y widths as the cut-off lengths, and the regions) |
| `freq_unit` | string | `"um"` | `um`, `px` | fft xy: the regions' unit — cycles/um (through the pixel size: a step that serves items of other sizes) or cycles/px |
| `keep_mean` | boolean | `true` |  | fft xy: the mean (the zero frequency) passes whatever the regions and the pass say, so the values stay in their range |
| `notch_bw` | number | `0.2` |  | fft notch: the stop band's relative half-width (0.2 = the cut-off frequency +/- 20 %) |
| `objects` | string | `"bright"` | `bright`, `dark` | tophat: bright structures on a darker ground (the image less its opening) or dark ones on a bright ground (the closing less the image) |
| `order` | integer | `2` |  | fft butterworth: the order (1-8) |
| `output` | string | `"corrected"` | `corrected`, `background` | tophat: the image with the background taken out, or the background itself |
| `pass` | string | `"low"` | `low`, `high`, `notch`, `band`, `none` | fft: low-pass keeps what is slower / larger than the cut-off length, high-pass what is faster / smaller (the mean is kept), notch takes out a band about it, band keeps what lies between it and band_ratio x it; none (fft_mode xy): the regions alone |
| `presmooth` | boolean | `true` |  | tophat: find the background on the image smoothed by a mean of +/- 1 sample first, so the noise does not pull it down (the image itself is what it is taken from) |
| `ratio` | number | `1.6` |  | dog: the second Gaussian's sigma as a multiple of the first's (1.01-100; 1.6 approximates a Laplacian of Gaussian) |
| `regions` | array of object | none |  | fft xy: regions of the spectrum, each kept or taken out (mirrored through the origin): {"shape":"ellipse","action":"remove","u":1.25,"v":1.25,"ru":0.3,"rv":0.3}; rect u0 v0 u1 v1; polygon points [u0,v0,...]; wedge a0 a1 (degrees) r0 r1; annulus r0 r1 — in cycles/um (freq_unit) |
| `shape` | string | `"square"` | `square`, `circle` | mean, median, tophat: the box's x-y part a square (2r+1 x 2r+1) or a disc (ImageJ's: radius 1 = 3 x 3, 2 = 21 px, 3 = 37 px); along z, T and the decay it is a run of +/- the radius |
| `soft` | number | `2.0` |  | fft xy: the regions' edge, a Gaussian roll-off of this sigma in bins of the spectrum (0 = a hard edge, which rings) |
| `spc_decay` | string | `"sum"` | `sum`, `keep` | A photon item: its counts grid with the decay summed (an image movie) or kept (a FLIM array, large) |
| `type` | string | `"gaussian"` | `gaussian`, `mean`, `median`, `fft`, `unsharp`, `dog`, `tophat` | The filter: a Gaussian (width = sigma) or a mean (width = the radius of the box: 1 = 3 x 3) along each chosen axis in turn; a median over the box of the chosen axes (the radius); an FFT transfer function along each chosen axis or over x-y (width = the cut-off length: a period, a structure size); unsharp: the image plus `amount` times what a Gaussian of sigma takes out; dog: a Gaussian of sigma less one of `ratio` x sigma; tophat: the image less its background, the opening by the box (the radius) |
| `width` | number | `1.0` |  | The width on every chosen axis, in samples (px, planes, frames, bins): sigma for gaussian, the half-width for mean / median, the cut-off length for fft |
| `width_T` | number | none |  | T alone, in frames |
| `width_T_seconds` | number | none |  | T alone, in seconds |
| `width_decay` | number | none |  | The decay axis alone, in bins |
| `width_seconds` | number | none |  | The width in seconds on T, through the frame time; overrides width there (the other axes keep width) |
| `width_um` | number | none |  | The width in um on the spatial axes (x, y, z), through the pixel size; overrides width there (the other axes keep width) |
| `width_x` | number | none |  | x alone, in px (overrides width) |
| `width_x_um` | number | none |  | x alone, in um |
| `width_y` | number | none |  | y alone, in px |
| `width_y_um` | number | none |  | y alone, in um |
| `width_z` | number | none |  | z alone, in planes |
| `width_z_um` | number | none |  | z alone, in um |
<!-- parameters:end Filter -->

<!-- speed:begin Filter -->
## Speed and threads

**Uses every compute thread** — every line along the axis being filtered is its own, and the lines are shared among the threads in bands (a median: the lines along the contiguous axis; a disc: one row of one plane each; the FFT over x-y: one plane each, so a single image runs on one thread).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Filter -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on each axis whose width is in pixels, frames or bins; a width in µm (`width_um`, `width_x_um` …), or Fourier regions recorded in cycles/µm (`freq_unit` not `px`), put it out of date when a pixel size changes, a width in seconds when the frame time does. See *A calibration passes down* in the main manual.

## Design & implementation (1.0.0, Stage 4 increment 127; 1.1.0, increment 130)

*(FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on an axis whose width is in pixels, frames or bins (`test_calibration_down`))*

- **Engine `math/filter.{h,cpp}`**: the line filters along one axis of a dense
  float array. A `Lines` names the lines — the length, the stride, the offset
  of each — so one implementation serves every axis of any array
  (`lines_along` for an NDimArray and a role, or for a plain grid: `segment`'s
  `gaussian_smooth` runs on it now). `gaussian_along` (3σ, renormalised at the
  edges and around a NaN), `mean_along` (a running sum and count of the finite
  samples), `median_box` (an n-D box clipped at the edges, nth_element on the
  finite samples, the true median of an even count), `fft_along` (one r2c /
  c2r plan pair under the planner lock, executed on each worker's own
  buffers; the line mirrored to twice its length — the FFT is circular, and a
  line whose ends differ rang at both: a notch on a bleaching time course
  swung up at its end in the dialog's own trace — the NaN samples filled with
  the line's mean and put back; `transfer()` is the dialog's and the tests'
  view of the response). Every one runs the lines across the pool.
- **`ops/filter.{h,cpp}`**: `parse` (the keys above; an unknown token is a
  note), `resolve` (the widths in samples through the pixel size and the
  frame time, a mean's or a median's rounded; the plan's axes said in the
  order x, y, z, T, decay — the passes are separable, so the order does not
  change the result; a channel not on the item refused), `compute` (one F32
  copy, one pass per axis through two buffers with one progress bar over the
  passes; the median over the box; a channel not chosen put back from the
  input). Shared by the plugin and the dialog, so the live plane is the
  result.
- **Bands**: a pass along a strided axis (y of an image, T of a movie)
  walks the lines in bands of consecutive offsets — a row or a plane of lines
  at once, tap by tap, contiguously — rather than one line at a time (every
  tap a cache miss: 6× slower along y than along x on 512 × 512 × 100 in the
  review of 127); a band holds at most 65 536 lines (16 bytes of
  accumulators a line). The median walks the lines of the contiguous axis.
- **The dialog's block**: the plane shown and, along each filtered axis other
  than x and y, the kernel's window about it (the whole axis for an FFT) —
  copied out, filtered, the centre plane taken. Identical to the whole
  item's result at that plane, because every tap the plane's samples need
  is in the block.
- Data types: **ND** (any element type; F32 out), **SPC** (the counts grid),
  **scatter** (the binned view).

### 1.1 (increment 130, Kai's feedback of 2026-10-24)

- **The border** (`math::filter::Border`): the Gaussian loops over every tap
  with the index mirrored (`reflect_index`, half-sample symmetric — the FFT's
  padding) or the tap's weight counted with no value (zero); renormalise is
  1.0's clipped loop, unchanged. The mean's running window enters and leaves
  through one tap rule, so renormalise sums in 1.0's order to the bit.
- **The disc** (`disc_widths`: ImageJ's (dx/rx)² + (dy/ry)² ≤ 1 + 1/(rx·ry),
  each row's half-width): the median skips the box offsets outside it; the
  mean (`disc_mean_xy`) and the erosion / dilation (`disc_minmax_xy`) run one
  output row of one plane per iteration of the pool — for each row of the
  disc a prefix sum (the mean) or a running min / max (van Herk) along x,
  combined; O(nx · ny · (2·DY + 1)). Along z, T and the decay the passes are
  the runs as for the square.
- **`minmax_along`** (the square's erosion / dilation, the runs along the
  other axes): van Herk / Gil–Werman — the line padded by the border rule,
  cut into blocks of 2h + 1, each block's prefix and suffix extremes, every
  window the extreme of a suffix and a prefix: three comparisons a sample
  whatever h. A NaN counts as absent.
- **The kinds**: unsharp = G through the Gaussian passes, then I + k (I − G);
  DoG = two Gaussian sequences (σ and ratio · σ) and their difference;
  top-hat = the ± 1 mean (presmooth), then an erosion and a dilation (bright:
  the opening; dark: a dilation and an erosion — the closing) over the box,
  then I − B or B − I or B. Each keeps the input aside (one copy).
- **The band-pass**: transfer = low(f / fc) · (1 − low(f · ratio / fc)), the
  mean kept — a half at both cut-offs.
- **The FFT over x–y** (`fft_xy`): FFTW's 2-D r2c / c2r on each plane (the
  plan sets under the planner lock, executed on each worker's own buffers);
  the plane gathered, its NaN filled with its mean. Two passes, each with the
  boundary its transfer allows: the **radial pass** — the transfer at
  g = |(fx·Lx, fy·Ly)| (the cut-off at 1), symmetric in u and in v — on the
  plane mirrored to 2nx × 2ny, so a ramp's edges do not wrap; the **regions**
  — of any shape and orientation — on the plane's own nx × ny transform, so
  what they cover goes. The mean is 1 in both with `keep_mean`, else the
  radial pass's limit (1 for low and notch, 0 for high and band) and the
  regions' value at 0. The regions' mask: the kept regions' union (1 with
  none) times one minus the removed ones', each region's membership
  max(m(u, v), m(−u, −v)) — 1 inside, e^(−d²/2s²) at d bins outside (the
  ellipse along its ray, the rectangle and the polygon exactly, the wedge's
  angle and radii and the annulus's radii in the bins' geometric mean).
  `xy_mask` is the two together on the plane's grid (the dialog's masked
  spectrum). `spectrum_xy` is the dialog's picture: log10(1 + |P|² / N),
  centred, P the plane's periodic part (Moisan 2011: the boundary image v —
  each edge sample gets the jump to the opposite edge — gives the smooth part
  S = V / λ, λ = 2 cos 2πq/ny + 2 cos 2πk/nx − 4, and P = U − S), so the
  edges do not streak the picture along its axes.
- **Why not filter the periodic part alone** (tried in 130, measured, and
  dropped): with P through the mask and the smooth part added back, a
  pattern's own share of the smooth part survives — a wedge along an axis
  (destriping) left 4.7 of stripes of 10 inside the plane against 0.05 on the
  plane's own transform, and a periodic pattern a trace of 3 at the edges; on
  real data (stripes not periodic in the plane, cells, a ramp) the two were
  within 5 % inside and at the edges alike. Mirroring the plane for the
  regions would need every region symmetric in u and v separately (it is not:
  a peak at 45° would take its twin at −45° with it).
- **The Nyquist row and column** (an even size): the bin is both +½ and −½
  cycles per pixel — the picture's top row and left column are −½ — so the
  regions' value there is the mean over the bin's aliases (a region drawn on
  the top row acts there, on half the bin; the radial pass is the same at
  either alias).
- **The dialog**: the spectrum of the plane shown is a transient item whose
  axes are in the regions' unit (origin −nx/2 bins), in a pane of its own
  beside the plane (1.1.1; in 1.1.0 it was a Picture choice of the one pane)
  drawn at its physical aspect (the panel's square-pixel mode); that pane's
  own draw tools draw on it, the dialog the regions' host (the pane is not
  wired to the ROI list, so nothing reaches the item's); it is computed once
  per item, plane, *Show* choice and unit (the mask's step too when masked),
  a plane stepped after Calculate refreshing it once the steps pause, and its
  item (like the live plane's) is removed only while it is still a transient
  preview (`OpDialogBase::remove_transient`: the main window also closes the
  operator dialogs on New / Open session, whose ids start again); a drawn ellipse, rectangle or polygon becomes
  a region (the panel draws a coordinate X at the centre of pixel X, the
  index i is the frequency (i − nx/2) bins) and stays an editable overlay; a
  moved one updates its numbers; the table's cells type them, an edit that
  makes the region none refused (`region_of_json` on it). The step records
  the regions in cycles/µm (or cycles/px with the item's or the step's
  `freq_unit`), to 6 significant digits. **The live block's reach** along
  each axis is the kernel's own (`kernel_reach`: a Gaussian's and an unsharp
  mask's 3σ, a DoG's at its second σ, a mean's and a median's radius, a
  top-hat's 2r + 1 — the ±1 smoothing, the erosion and the dilation — an
  FFT's whole axis), so the live plane and the trace are the whole item's
  result there to 0 for every kind. **A median's live plane** (1.1.1) is
  computed on that plane alone: `compute(…, only)` passes the plane's (z, T)
  indices in the block to `median_box`, which copies the input and computes
  just the samples where every given axis is at its index (a line off the
  plane is skipped whole) — each output sample of a median being its own
  box's, they are the whole block's to the bit (a test says so). Kai's case,
  512 × 512 with z ± 3: from 1.5 s to the one plane's share, a seventh.
- **Memory**: the FFT over x–y makes a worker's buffers when it takes its
  first plane (a single image: one set, not one per thread); a top-hat that
  gives the background keeps no copy of the input; a DoG's second Gaussian
  runs in the input's copy. A disc's minimum or maximum reaches each row of
  the plane once at its widest (a radius far past the plane under mirror
  costs no more than the plane's rows); a run's half-width past its line is
  the line's own extreme.

### Tests (`tests/core/test_filter.cpp`, 23)

A delta through the Gaussian is the kernel, a constant stays constant to the
edge, σ 0 copies; the mean's running sum equals the direct sum with NaN left
out and kept; the median takes a spike out, keeps an edge and the corners; a
slow and a fast sinusoid through low, high and notch at known cut-offs (the
mean kept; within 6 % RMS — a sinusoid's mirror has a cusp), a ramp through a
low-pass still a ramp at its ends, the transfer a half at the cut-off, a NaN
put back; the lines of
every axis reach every sample once, a plain grid's lines start where they
should, segment's smoothing of a delta is symmetric and keeps its mass; parse
and resolve (µm, seconds, the snap, per-axis widths, the skipped axis, the
short axis refused, the notes); a 2-D Gaussian on a movie equals the line
passes on each frame and leaves T alone; a channel not chosen is copied and a
median takes the glitch; a photon item is its counts grid filtered; describe
and help. 1.1 (130): the mirror and zero borders and the reflection against
the direct sums; the disc's sizes (ImageJ's 9, 21, 37) and its mean, minimum,
maximum and median against a brute-force window on a random image with NaN
for three pairs of radii and every border; the running min / max against the
direct one for half-widths 1 to 80; the band-pass's two half points and a
three-sinusoid line, each sinusoid at the transfer's value; the FFT over x–y
— no mask the identity (within 2e-3), a cell under stripes with the stripes'
peak taken out back to the cell edges and all (within 0.05 of 20), the mirror
and the soft edge's e^(−1/2) two bins out, a kept region the stripes alone
with the mean kept or (off) the mask's own value there, a wedge taking one
orientation and keeping the other (both ways), an annulus both, a polygon its
rectangle value for value, a ramp through the radial low-pass not wrapping at
its edges and its periodic spectrum free of the axis streak; the ops — an unsharp step's overshoot
equal to what the Gaussian took, amount 0 the input, a DoG's sign across a
step and 0 on the ground, the top-hat on a spot on a ramp (the spot within
2 of 50, the ground 0, the background exact; square and disc, the box's words),
dark structures; the regions' JSON round trip and the shapes refused; the
plans refused with their reasons (another axis ticked over x–y, nothing to
filter, none along an axis, a top-hat of radius 0, cycles/µm without a pixel
size); the disc mean through the op; the kit's worked example through the
op; the review of 130: each kind's reach (the top-hat's 2r + 1, DoG's wider
σ, the FFT's axis), a polygon of no area refused, the Nyquist row's two
aliases (a region on the top row acting on half its bin), a disc of radius
30 on a 23 × 17 plane under every border against the brute-force minimum.
1.1.1 (131): a median over x, y, z and T (the box, the disc under mirror, x
and z under zero) computed on one (z, T) plane alone equals the whole
computation there to the bit, NaN and all, at three planes, the rest the
input; and with the line's own axis fixed (one column of x).

History: **0.9.110 (160f, the review of 160e; the operation unchanged)**: a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting). **1.0.0 2026-10-23** (increment 127, Stage 4): the operator, with Kai's
go of 2026-10-23. **1.0.1 2026-10-24** (increment 129): the dialog on the shared
frame — the µm | px switch at the head of the axes, the trace at the cursor /
in the regions / the medians along any axis, the plot scrubbing the plane,
the plane-shown spins driving the pane; the operation unchanged. **1.1.0
2026-10-24** (increment 130, Kai's feedback of 2026-10-24): the disc (square or
circle) for the mean, the median and the top-hat; the border (renormalise /
mirror / zero); the unsharp mask, the difference of Gaussians, the top-hat;
the FFT band-pass; the FFT over x–y with keep / remove regions of the
spectrum (ellipse, rectangle, polygon, wedge, annulus — Kai: keep both kinds),
mirrored and soft-edged, in cycles/µm; the dialog's spectrum picture with the
draw tools on it and the regions' table; each width's meaning beside it, a
radius in px by default. **1.1.1 2026-10-24** (increment 131, Kai's check of
1.1.0): the dialog — the spectrum in a picture of its own beside the plane
whenever the FFT is over x–y, its draw tools above it and a *Show* choice
(the spectrum, or through the mask) — in 1.1.0 it was a Picture choice he did
not find; the frame and z with a slider beside the number; the trace row says
how the plot chooses the plane shown (traced along z or t, a drag on it;
across x or y on a stack, a link to trace along z); a median's live plane
computed on that plane alone (1.5 s on a 7-plane block before); the width
notes and the regions' legend in the text's colour (they were all but
invisible on a dark theme); no axis ticked refused (it read as x and y); the
operation unchanged.

**A number written as text** *(0.9.115)*: Filter reads `amount`, `band_ratio`, `notch_bw`, `order`, `ratio` and `soft` from text too (`"3"` as 3 — `num()` in `ops/filter.cpp`), so a step holding such a number as text ran with it and no note says otherwise (`reads_number_text`; until 0.9.115 the note said it ran at the default). The widths (`width`, `width_x` …, their `_um` and `_seconds`) and `channels` are read as numbers only: a text width ran at the default, and the note says so.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
