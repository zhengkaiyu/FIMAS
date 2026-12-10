# Peak detection (PeakDetect)

**What it does.** Finds peaks by *prominence* — in every element's time trace
(**trace** mode: a pixel of a movie, a single trace, a photon-counting pixel),
or in **space** (**features** mode, op 2.1.0: spots in an image, blobs in a
volume, events in an XYT movie) — and writes **one row per peak** into the
*event table*: when it started, when it peaked, how far it rose, how wide it
was, how long since the previous one; for a feature, where it is to a
fraction of a pixel and how big. It is the same table Eventfinder and
Eventfinder2D write (since increment 48 every column of it, from every
detector), so everything that reads events reads these, and the per-pixel
maps (event count, first event, mean amplitude, mean interval) are one click
away.

**When to use it.** The coarse, shape-free screen: counting transients in an
electrophysiology trace (EPSPs, minis, spikes), in a ΔF/F trace, or in every
pixel of a calcium / voltage / glutamate movie; finding when the first event
happens; measuring firing rate and regularity; seeding the model-based
analysers (PSLocalisation, PSDiffusion2D) with candidate events. And, in
features mode, finding the puncta, beads, boutons or cells in an image, the
blobs in a stack, the localised flashes in a movie — "to detect anomalies and
events in a way so we can refine it later" (Kai): PSLocalisation and GaussFit
fit what this finds. When the transient's shape is known and matters,
Eventfinder is the detector.

**How it decides.** A peak is a local maximum whose **prominence** — how far it
rises above the higher of the two valleys separating it from higher ground —
is at least *k* times the trace's noise σ, whose **half-prominence width** is
within bounds (so a single-frame spike is not a peak), and which is not closer
to a more prominent peak than the **minimum separation**. Nothing about the
transient's shape is assumed.

**Read the note on the result.** It says which σ was used and how many *false*
peaks per 1000 frames per element to expect at your prominence on pure noise.
That number is the honest part of this analyser: a quiet pixel does not read
0 unless the thresholds make it so.

## At a glance

**What it is for.** PeakDetect finds peaks by prominence, with no assumption
about their shape, and writes one row per peak to the event table. In `trace`
mode it works along time in every element; in `features` mode it finds spots in
an image, blobs in a volume or events in an XYT movie. It reads dense data, a
scatter table binned to its grid, and photon (SPC) data as photon counts per
element per frame.

**When to use it — and when not.** It is the coarse screen: counting transients
in an electrophysiology or ΔF/F trace, or in every pixel of a movie, and
seeding `PSLocalisation`, `PSDiffusion2D` or `GaussFit`. When the transient's
shape is known and matters, use `Eventfinder`. It refuses a frame window of
fewer than 3 frames, lengths in `ms` on an item with no frame time
(`units: samples` instead), and `roi_mode: trace` without a region. Features
mode refuses an input that is not an image, `feature_axes: xyz` without a
volume, `xyt` with fewer than 3 frames, and `roi_mode: trace` (a peaks-along-time
mode).

**Choosing the parameters.** `min_prominence` is the threshold in multiples of
the noise σ; choose it by the false-alarm rate the note and the dialog state
(on white noise about 50 per 1000 frames at 3, 5 at 5, 1 at 6, before the other
filters). `min_width` is what buys a low false-alarm rate: a single-frame spike
has a width of about 1. On a bleaching trace where dF/F0 matters, set
`baseline: running` with a `baseline_window` longer than the widest transient
and shorter than the bleach. `channels` keeps the search to the sensor's channel
(a scan's position channels and a morphology dye give peaks of their own). A cell
or a bouton drawn as a region and searched with `roi_mode: trace` is one trace —
its mean — and one row per transient, not one per pixel. In features mode,
`min_extent` is the false-alarm filter. The rest are in the *Parameter reference*
below.

**What you get, and how to read it.** One item: `<name>_peaks` in trace mode,
`<name>_features` in features mode. `T` is the onset and `T_peak` the peak (s),
`amplitude` the prominence, `duration` the half-prominence width (ms),
`criterion` the prominence over σ; *Output* below gives every column in both
modes. The note states the σ used and the false peaks to expect on pure noise
at the chosen prominence. A quiet pixel does not read 0 unless the thresholds
make it so. On a movie the rows are per pixel — or, with `roi_mode: trace`, per
region, at its centroid with its number in `roi`. In features mode `sigma` is an
order of magnitude, the seed for a fit and not the fit.

## Output

The **event table** (a scatter item; shows as a table and as points). Columns:

| column | what |
|---|---|
| `x`, `y`, `z`, `channel` | the element (µm; the grid rides in the bin specs) |
| `T` | the onset — the rising half-prominence crossing, interpolated (s) |
| `T_peak` | the peak's own time, sub-sample (s) |
| `amplitude` | the prominence |
| `F0`, `dF_F0` | the baseline at the peak and amplitude / F0 (blank when F0 ≤ 0) |
| `height` | the peak above F0 |
| `duration` | the half-prominence width (ms) |
| `interval` | time since this element's previous peak (s); blank on the first |
| `area` | Σ (trace − reference) over the half-prominence region (counts·s) |
| `criterion` | prominence / σ |
| `polarity` | +1 upward, −1 downward |
| `sigma` | blank; with `roi_mode: trace` the region's size as a width (µm: R/2 of a disc of its area) |
| `roi` | the row's **footprint** (141): 1-based in the table's ROIs — the element's pixel (on a line scan the x interval its peak covers), or with `roi_mode: trace` the region's number; 0 on a single trace |
| `rise`, `decay`, `p_false` | blank — a shape-free detector does not measure them |

**The maps.** Tick them in the dialog ("After Apply, also make maps") or run
**Bin to grid** on the table yourself: `count` for the peak count, `min` of
`T` for the first peak's time, `mean` of `amplitude`, `mean` of `interval`
(the first peak's blank interval is skipped). Give Bin to grid the source
image's size so the map covers the image, not just the pixels that peaked —
the dialog does this for you, and names them `<table>_event_count`,
`_first_event`, `_mean_amplitude`, `_mean_interval`, the same four every
detector's dialog makes (48).

**Footprints — each peak as an ROI (141).** Kai (2026-10-25): *ROIs are made from the
detected events — the end user extracts from them himself if he wants.* So every row's
footprint is written as an ROI with its table: the element's pixel (the peaks at one pixel
share it); on a **line scan** the x interval of the adjacent pixels whose peaks overlap in
time ([T, T + duration]) — one event seen at each pixel it covers; with `roi_mode: trace`
the region itself; in features mode a **disc** at the feature's centre of its
half-prominence extent (σ·√(2 ln 2), the extent `sigma` was read from); on a single trace
none. The row's `roi` column is its footprint's number. The footprints live on
the table — a result's own ROIs, saved, re-made and exported with it — and the viewer
shows them on the item the detection ran on, in the **ROI Manager** as one group named
after the table (its *Show* list: every ROI, the ones drawn by hand, or one group; right-click
a footprint to show only its group or delete it). There they are ROIs like any other:
*Extract each* gives each footprint's trace, *Copy* / *Paste* puts them on another item of
the same grid (the raw movie, a ΔF/F0 one — a group of their own there, no longer following
the result), and a finder's *the region as one trace* takes one as its region, or (144b) **all of a
table's footprints at once** — the Region list shows each table's footprints as one entry,
"all N footprints of <table>", their union in pixel mode, each as one trace in trace mode
(the footprints-first route by hand: detect per pixel, then trace each footprint), and
lists the footprints themselves under it only while they are 20 or fewer (two tables of one
name — a finder run twice on one item — are two entries, "(1st)" and "(2nd)"; a step that
takes a whole table's footprints records every one of them in its `rois`, about 450 bytes
each: 1.8 MB for a 4 096-footprint table); *all regions*
still means the regions drawn by hand. Each
footprint's note says its events' times (and, for a disc, its criterion, amplitude and
radius); unselected, they are drawn without their labels. A re-tuned or refreshed result
replaces its group — none when the re-run found nothing; a deleted result takes its group
with it; a group deleted from the item stays deleted when its table is refreshed.
`max_event_rois` (each footprint costs a session about 6 KB, twice — the table and the
item it is shown on) is the most footprints a run writes: with more, none are, the rows'
`roi` is 0 and the note says why. Its default, **auto** (−1; 144b, Kai's ruling of
2026-10-26: a fixed 2 000 was too many for a 16 × 17 spiral reconstruction and too few
for a large resonant field), is one footprint per pixel of the searched item's field — x by
y, a line scan its length (272 on the reconstruction, 781 on a 781-pixel line, 16 384 on a
128² bin) — at most 20 000, so a per-pixel run is never cut on a smaller field; 0 = none; a
number = at most that. The dialog's *Footprints* row (under *Where and when*) shows it:
"auto (N here)" says the field's count, 0 reads "(none)"; a table made before 0.9.49 and
re-derived without the key runs at auto, not 2 000.
On a movie, **what a footprint is** is the user's choice (`footprint`, the dialog's
*Footprint kind* row under *Footprints*, 144b): **the pixel found at** (the default, as since 141 — the peaks at
one pixel share it), or **the pixels covered at once** — rows at adjacent pixels (x or y one
apart) of one plane, channel and polarity whose peaks overlap in time (within half a
frame) are ONE event seen at each pixel, as a line scan's rows already are along x, and the
event's footprint is the **outline** of those pixels: a polygon traced along the pixel
edges whose raster is exactly the pixel set (a hole inside it counted in — background the peak surrounds on
every side, corners included; a gap that reaches the outside between two pixels touching at a corner is not; labelled
`px 5-7,5-7 (9)` with its bounding box and pixel count), which draws, saves, pastes and
follows the movie onto another grid as any drawn region does (a mask would not: it holds
a whole-image raster and is not remapped). Every row of the event names it, and *Extract
Events* reads the event once over the whole region (its `rows` column says how many pixels
saw it). On a line scan the footprint is the x interval either way.

⚠ On a movie the rows are **per pixel**: the table holds every analysed
pixel's peaks. Choose a region under *Where* to keep it to the cells that
matter — or search each region as **one trace** (`roi_mode: trace`, 2.2.0): its
mean over its pixels frame by frame, on every plane and channel searched, one
row per peak at the region's centroid.

### Features mode (47b)

The same finder over a block of space — `feature_axes`: **xy** (every frame
and plane on its own: spots per image), **xyz** (every frame's volume:
blobs with a z centre), **xyt** (space × time per plane: an event is one
row) — **auto** picks xyz for a volume, xyt for a movie, xy for an image.
The columns mean, per axes:

| column | xy / xyz | xyt |
|---|---|---|
| `x`, `y` (, `z`) | the sub-pixel centre (µm); `z` the plane for xy | the centre; `z` the plane |
| `T`, `T_peak` | the frame's time | the event's first frame; its peak frame (sub-sample) |
| `duration` | blank | the region's span along T (ms) |
| `amplitude`, `F0`, `dF_F0`, `height` | the prominence; the image's median; amplitude / F0; the peak above F0 | the same |
| `sigma` | the feature's **size** as a Gaussian σ (µm): a Gaussian's half-prominence contour is at r = σ√(2 ln 2), so the half-prominence disc (xy) or sphere (xyz) gives σ | from the region's XY bounding box |
| `area` | Σ (y − reference) over the region (counts × voxels) | the same × the frame time |
| `interval` | blank | since the previous event at the same site (centres closer than the separation, or a pixel) |
| `criterion`, `polarity` | prominence / σ; ±1 | the same |

`sigma` is an order of magnitude (measured on σ 2 px spots at SNR 8–20: 0.17–0.20 µm for
0.2), the seed for a fit, not the fit. The noise is the frame-to-frame
diff-MAD along T for xyt (a bleach or a gradient does not inflate it) and
along x for xy / xyz. **Separation ≥** is in µm per spatial axis (pixels on
an uncalibrated image) and in frames along T (`min_peak_dist`; 5 by default
— before 2.2.0 a features run without the key had none, while the dialog showed
5); **extent ≥ / ≤** bound the
half-prominence region in voxels — the false-alarm filter of features mode
(default 4: a single hot pixel has 1; a σ 1 px spot about 4.4). The note
states the expected false features per 1000 pixels on noise at your
prominence. A region under *Where* drops the features whose centre is
outside it; the `count` map of the table is a feature-density map.

## Dialog

*(136: on the Stage 4 standard frame, as Eventfinder and Eventfinder2D.)* On top, the parameters in three columns
with the picture beside them; in the middle **Copy | Calculate | Apply | Cancel | Close**; along the bottom the trace, with
the result to its right.

**The picture** is the input: a movie with the region tools in a row of their own above it and the **Frame** slider
(a line scan: x against time, a click on it the cursor and the band the bin; a single trace — an electrophysiology
recording — has no picture). Draw a region on it or move one; click it to put the cursor there. The main viewer's
cursor on the input works too, and its cursor bin is the trace's.

**The trace — its peaks found live, by the operation's own code** (peaks along time). *Trace:* **the cursor** — the
pixel, or with a bin the mean of the box about it — or **the region** chosen under *Where* as one trace. The pixel
alone gives exactly the rows Apply writes there; a box or a region is the region as one trace, row for row, as Apply
writes it with *the region as ONE trace*. Choosing *the region as ONE trace* under *Where* moves the trace to the
region; the cursor's trace is still there to look at, and says its peaks are not rows Apply writes. Every peak is a numbered band from its onset over its half-prominence width;
the current one has its prominence drawn as a box, from the level it is measured from to the peak, and its numbers
under the plot. Click or drag on the plot to show that frame in the picture; click a band, or a row of the table, to
make it current; the wheel and a right-drag zoom, *Whole* shows it all; the standard trace tools are beside it. On a
stack the picture's Z slab, or the *plane* box beside the trace, chooses the plane traced (and in features mode the
plane whose block and marks are shown); on a line scan or a single trace with every channel searched a *channel*
box chooses the channel. A pixel outside the region searched (*the pixels inside*) shows its trace and no peaks,
and says so: Apply writes none there. A trace of more than 300 000 samples is searched on Calculate (MINIS01, 118 016
samples, takes 0.23 s a change live).

**The result** beside it: the peaks on the trace, or after **Calculate** every peak of the item (Calculate runs the
whole item on a thread of its own). A row of Calculate's table moves the cursor — the picture's too *(0.9.81; it moved the trace alone)* — to its pixel — a region's row: the
region as one trace — the picture to its plane, channel and peak frame, and makes its peak current.

**One place** *(0.9.82, increment 154k; Kai's ruling of 2026-11-13, as the event finders' dialogs)*: beside
Calculate's table the picture's cursor, the trace and the table's selection are one place — the cursor's pixel (its
box with a bin, a line scan's band) on the plane and channel traced, or the region traced as one.

- **A click on the picture** traces that place and lists and selects the table's rows found there: with **only the
  events here** ticked — as it is when the dialog comes up — the list holds those rows alone; unticked, every row
  stays and the place's are tinted. The line over the list says how many of the table's rows are there (*"5 of the
  164 event(s) are at the pixel (16, 17)"*; none: *"None of the 164 event(s) is at the pixel (0, 0)"*, and how to see
  the whole table). Of several rows the one under the frame shown is selected, else the one that was, else the
  strongest. The cursor stays where it was clicked.
- **A row picked** puts the cursor on its pixel and is the trace's current band, drawn from the table's row.
- **The bands** are the table's rows at the place (`#n`, the table's numbers); the peaks elsewhere are strips along
  the trace's foot (with *Shade: every event* bands, and a click on one picks its row); a grey band in parentheses is
  a peak of this trace's own — the box's or the region's mean, searched here — that is no row of the place.
- When Calculate's table arrives and the cursor is on no peak of it (not placed yet, or on a pixel no peak is at),
  the dialog goes to the strongest peak; a cursor on a peak stays. A table that arrives stale — a parameter was
  changed while Calculate ran — moves nothing. A single trace (a recording with no picture) is one place: its list
  is as it was.
Under the table, what the run says about itself — the noise σ, the expected false peaks at this prominence, how many
local maxima each filter refused — and what Apply writes; under that the maps to make after Apply.

**In features mode** the trace gives way to the result across the bottom: the features of **the shown block** — the
shown frame's plane (*xy*), its volume (*xyz*) or the shown plane's whole movie (*xyt*) — through the operation's own
code, so they are the rows Apply writes for that block; the features of the shown frame and plane are marked on the
picture. A frame step on an *xyt* block only moves the marks (the block is the plane's whole movie). A block of more
than 1 500 000 samples waits for Calculate (the finder takes about 0.6 µs a sample: DF0086's *xyt* block, 1.28 M
samples, 0.75 s a change); while Calculate's table is current its rows are listed and marked and nothing runs live. A
row of Calculate's table shows its frame, plane and channel and puts the picture's cursor on the feature; a click on
the picture selects the feature marked there — on it or on a pixel beside it — in the list *(0.9.82, 154k)*. The
list is always the whole table in features mode (there is no trace, so no place to filter by).

**The parameters.**
- **Detector** — **Mode**: peaks along time (the default on anything with a time axis) or features in space (the only
  mode on a still image or a volume). **Channel**: every channel, or one (2.2.0: a scan's position channels and a
  morphology dye give peaks of their own). **Polarity**: positive (a rise: a sensor, ΔF/F), negative (a fall: a
  mini, an inward current), or both — the finders' one wording (increment 144; it said upward / downward). **Noise σ**: what the thresholds are multiples of — *frame to frame* (median |Δy| / √2, the
  default: a bleach ramp, a drift or a slow oscillation does not inflate it), *MAD of the trace* (the old estimator,
  kept for comparison — on anything that is not sparse it measures the signal: a ramp 1000 → 600 with σ = 10 read 148
  and found nothing), *none* (the thresholds in the data's units) or *given* (the σ beside it; greyed otherwise).
- **Thresholds** — **Prominence ≥ k σ** (default 5) and **Height ≥ k σ** (the peak above F0; off by default — useful
  on a ΔF/F trace, meaningless on a raw current). The line under them is the false-alarm rate at this prominence on
  white noise, per 1000 frames (pixels in features mode), before the other filters: 2σ 115 · 3σ 50 · 4σ 17 · 5σ 4.7 ·
  6σ 1.0.
- **Along time — the lengths** — **Lengths in** ms (the default on a calibrated item: the operation's 5, 3 and 101
  frames at the item's frame time) or frames; switching converts the values, and ms needs a frame time. Beside each
  length, what it comes to in the other unit (*= 2.5 fr*, or *= 10 ms* in frames; increment 144).
  **Separation ≥**: two peaks closer than this are one, the more prominent kept. **Width** (min to max): the
  half-prominence width — the lower bound is what buys a low false-alarm rate, the upper refuses swellings and drifts;
  its two ends move each other (an upper end *off* is no bound), as do the extent's in features mode.
  **Baseline**: what F0 is — the trace's median (detection on the raw trace), the median subtracted, or a **running
  median** (a *local* F0: a transient late in a bleaching trace gets the F0 it sat on; its **Window** longer than the
  widest transient and shorter than the bleach; greyed otherwise). **Accept edge peaks**: a maximum at the first or
  last frame, or beside a missing sample, with its one-sided prominence.
- **Features in space** — **Block** (auto, xy, xyz, xyt), **Separation ≥** in µm or px (the *Lengths* switch beside
  it), **T separation ≥** in frames (xyt), **Extent** (min to max, voxels — the false-alarm filter of features mode),
  accept edge features.
- **Analysed** — the **Frames** analysed, a range row over the frames (each end its frame's time on a calibrated item,
  else its number; an **A** per end — the first frame, and the last recorded as *last*, −1: a recording run on a longer
  movie reads to its end; type an end, or press **P** and drag across the trace), and the **Inner column** on an item
  with an inner axis.
- **Where** — the **Region** searched (the whole image, a region, or every region) and its **Region mode**: *the pixels
  inside, each its own trace* (as without a region), or *the region as ONE trace* (`roi_mode` trace, 2.2.0; peaks along
  time only).

The dialog stays open after Apply, and a table re-opened from the tree (Alt+double-click) re-tunes it in place.

Measured (separation 5 frames; false peaks per 1000 quiet frames / recall of
transients 5× the noise, τ 10 frames):

| | width 0 | width ≥ 2 | width ≥ 3 | width ≥ 4 | width ≥ 5 |
|---|---|---|---|---|---|
| 3σ | 47 / 100 % | 31 / 100 % | 18 / 100 % | 11 / 97 % | 7 / 93 % |
| 4σ | 16 / 100 % | 11 / 100 % | 7 / 99 % | 4.0 / 97 % | 2.8 / 94 % |
| 5σ | 4.8 / 100 % | 3.1 / 100 % | **1.9 / 99 %** | 1.2 / 97 % | 0.7 / 92 % |
| 6σ | 0.8 / 100 % | 0.4 / 99 % | 0.3 / 99 % | 0.2 / 97 % | 0.1 / 94 % |

Transients only 3× the noise are found 88 % of the time at 4σ / width 4 and
58 % at 6σ: the prominence of a noisy peak carries the peak's own noise plus
the valley's, so a 3σ transient reads above 4σ more often than not.

**Tips.** Start from the defaults and read the false-alarm line; on a
photon-counting movie expect the σ estimate to say "quantised counts" at very
low rates (it then uses √λ). For an electrophysiology trace switch the
polarity and consider *MAD of the trace* if the sampling is so fast that
consecutive samples are correlated. For a bleaching movie where ΔF/F₀ matters,
use the running baseline. For a cell or a bouton, draw it and search **the region
as ONE trace**: one row per transient of it, not one per pixel.

<!-- examples:begin PeakDetect -->
## Worked examples on the template data kit: PeakDetect

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f04_events.fimas`, item `event_trace`** (release-like events at known times and sites: a 32 x 32 x 600 movie and a single-pixel trace (five isolated events, then a train of five at 20 Hz))

```json
{}
```

the same ten as peaks by prominence. It returns: the number of rows = 10.

<!-- examples:end PeakDetect -->










<!-- parameters:begin PeakDetect -->
## Parameter reference: PeakDetect 2.5.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `baseline` | string | `"none"` | `none`, `median`, `running` | F0 for height and dF/F0: none = the trace median (detection on the raw trace; prominence is drift-immune anyway); median = subtract it first; running = a running median of baseline_window, the local F0 of a bleaching trace |
| `baseline_window` | number | `101` |  | Window of the running median (samples or ms per units; odd, >= 3). Longer than the widest transient, shorter than the bleach |
| `channels` | array of integer | `[]` |  | The channel(s) searched, 0-based; empty = every channel. A scan's position channels or a morphology dye give peaks of their own: search the sensor's |
| `column` | integer | `-2` |  | An item with a non-temporal inner axis (TCSPC / parameter): -2 auto (parameter -> 0, TCSPC -> sum), -1 sum, >= 0 that column |
| `feature_axes` | string | `"auto"` | `auto`, `xy`, `xyz`, `xyt` | features mode: the block the finder runs over. xy = every frame and plane on its own (spots per frame); xyz = every frame's volume (blobs); xyt = space x time per plane (events, one row per event with its onset and duration). auto = xyz for a volume, xyt for a movie, else xy |
| `footprint` | string | `"pixel"` | `pixel`, `covered` | A per-pixel event's footprint on a movie: pixel - the pixel it was found at (each pixel's events share it); covered - the pixels the event covers at once: the adjacent pixels whose events overlap in time are one event seen at each (a line scan's x-interval rule, in x and y), outlined as one region (a polygon along the pixel edges; a hole inside it - background the event surrounds on every side, corners included - counted in). A line scan's footprint is its x interval either way |
| `frame_range` | array of integer | `[0,-1]` |  | [first, last] frame analysed (-1 = the end): skip a stimulus artefact or a settling period |
| `include_edges` | boolean | `false` |  | Also accept a maximum at the first or last frame, or beside a missing (NaN) sample, with its one-sided prominence |
| `max_event_rois` | integer | `-1` |  | Each event's footprint is written with the table as an ROI (a disc at a release, the pixel of a per-pixel event - or the pixels it covers at once, `footprint` - on a line scan the x interval its event covers, the region of a region traced as one; none on a single trace) and the viewer shows them on the searched item as one group; the row's roi column names it. Up to this many footprints; more than this and none are written (the note says why). -1 = auto: one per pixel of the item's field (x by y; a line scan its length), at most 20000; 0 = none |
| `max_extent` | number | `0` |  | features mode: maximum size of the half-prominence region in voxels; 0 = off. Refuses whole-field brightening and large structures that are not features |
| `max_width` | number | `0` |  | Maximum half-prominence width; 0 = off. Refuses slow swellings and drifts that are not transients |
| `min_extent` | number | `4` |  | features mode: minimum size of the half-prominence region in voxels (pixels, or pixels x frames in xyt); 0 = off. What refuses a single hot pixel: a real spot covers several (a Gaussian of sigma 1 px has about 4.4 pixels above half prominence) |
| `min_height` | number | `0` |  | Minimum height above the baseline (F0) as a multiple of sigma; 0 = off. A second criterion for traces whose baseline is meaningful (dF/F) |
| `min_peak_dist` | number | `5` |  | Two peaks closer than this are one peak — the more prominent is kept (trace mode; along T in features xyt) |
| `min_prominence` | number | `5.0` |  | Minimum prominence as a multiple of sigma. On white noise 3 passes ~50 maxima per 1000 frames, 4 ~17, 5 ~5, 6 ~1 (before the width and separation filters) — the note states the rate for the run |
| `min_separation_um` | number | `0` |  | features mode: two features closer than this (per spatial axis, um; pixels on an uncalibrated image) are one - the more prominent is kept. 0 = off. Along T in xyt the separation is min_peak_dist |
| `min_width` | number | `3` |  | Minimum half-prominence width (interpolated between samples); 0 = off. This is what buys a low false-alarm rate: at 5 sigma, width >= 3 frames cuts the false peaks from 4.8 to 1.9 per 1000 frames while keeping 99 % of 5-sigma transients |
| `mode` | string | `"trace"` | `trace`, `features` | trace = peaks along T in every element's time trace (a trace, a movie pixel by pixel); features = peaks in SPACE: spots in an image, blobs in a volume, or events in an XYT movie (space x time together) - each a row with its sub-pixel centre and its size in the sigma column, the coarse screen a fit refines |
| `noise` | string | `"diff_mad"` | `diff_mad`, `mad`, `none`, `given` | The noise sigma the thresholds are multiples of: diff_mad = 1.4826 * median\|dy\| / sqrt 2 (immune to drift and to structure slower than a frame); mad = of the trace itself (reads a ramp or an oscillation as noise); none = thresholds in the data's units; given = sigma |
| `polarity` | string | `"positive"` | `positive`, `negative`, `both` | positive = upward peaks (a sensor, dF/F); negative = downward (a mini, an inward current); both = either, each row says which |
| `roi_mode` | string | `"pixels"` | `pixels`, `trace` | pixels = the elements inside `rois` each their own trace (as without a region); trace = each region ONE trace, the mean of its pixels frame by frame, its rows at the region's centroid with the region's size as sigma and its number as roi (trace mode only) |
| `rois` | array | `[]` |  | Optional region(s) on the x-y image: with roi_mode pixels only the elements inside are analysed (features: only features whose centre is inside); with roi_mode trace each region is one trace |
| `sigma` | number | `0` |  | The noise sigma when noise = given |
| `units` | string | `"samples"` | `samples`, `ms` | The unit of min_peak_dist, min_width, max_width and baseline_window: frames (samples), or ms through the item's frame time. Absent = samples, which is what runs made before 2.0.0 meant |
<!-- parameters:end PeakDetect -->

<!-- speed:begin PeakDetect -->
## Speed and threads

**Uses every compute thread** — the traces (or the frames) are shared among the threads — one trace is one thread's work, and the region-trace mode (`roi_mode` trace) runs its regions one after another on one core.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end PeakDetect -->

## Design & implementation

*(0.9.82 (increment 154k; the dialog — the operation is unchanged; Kai, 2026-11-13: the event finders' rule here too): beside Calculate's table the place the trace is of (`update_place`: the cursor's box on the plane and channel traced, a line scan's band, the region as one) holds the table's rows by `ops::evplace::rows_at`; `FinderPlace` and `show_place_events` as Eventfinder's (the bands' labels were matched by pixel and onset in the dialog before); the list filtered to the place by default (`EventTableView::set_place_rows`); a row picked is the current band by its row, not by a search of the trace's own peaks for its onset; when the table arrives with the cursor on no row of it the dialog goes to the strongest peak (`finder_start_row`, shared with the two event finders' dialogs, which had the rule for an unplaced cursor only); features: `select_feature_at_cursor`, `feature_marked` (the marks' rule, shared with the click). The cell: `ev154k` (the kit's movie, 164 rows: a row picked 164 of 164, a click at a row's pixel 164 of 164; a line scan; features). The independent review's findings fixed: a stale table moved the cursor; a regions table's caption said its bands were not its rows; a feature past the list's limit cleared the selection. 0.9.81 (with increment 154j; the dialog): a row picked puts the picture's cursor on the peak's pixel, as the event finders' (`show_trace_cursor`); the first size is never the layout's bare minimum (`finder_first_size`). The place rule followed at 154k. op 1.0.0 hardened 2026-06-05; 1.1.0 edges + richer maps 2026-06-08; 2.0.0
§3.6 increment 47, 2026-09-25: the peak table, the core N-D finder, ms, the
dialog; increment 48: the four peak-only columns became every producer's, the
maps through the shared `ops/event_maps.h` / `EventMapsTicks`; 2.1.0
increment 47b, 2026-09-25: features mode; 2.2.0 Stage 4 increment 136,
2026-10-25: `channels`, `roi_mode` trace, one trace and one block through the
op (`ops/peak_find.h`), features' `min_peak_dist` absent = 5, the dialog on the
standard frame; 2.3.0 Stage 4 increment 141, 2026-10-26: every peak's footprint written
with the table as an ROI; 2.3.1 Stage 4 increment 144, 2026-10-28: the run's note is the result's
note, the table in the item's own unit; 2.4.0 Stage 4 increment 144b, 2026-10-28: `footprint` pixel | covered, `max_event_rois` auto with the field; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting); FIMAS 0.9.124 (162g-c), the operation unchanged: the "N sample(s) of the item missing" sentence counts the missing samples of a view child (a reversible step's new item) too — it counted none — `ViewChildren.TheFindersCountAViewsMissingSamples`)*

**149 (2026-11-02, op 2.5.0): a missing sample is bridged** (the event plan's E6, Kai's ruling of 2026-11-02:
a frame that is not a measurement — Align's bad frame, the band a shift uncovers, Detrend's flash or dropout — is
MISSING, NaN in the movie, and every reader leaves it out). The trace mode's 1-D search had no rule for one: on the kit's event movie
(32 × 32 × 600 at 5 ms, ten planted events) two NaN frames — one two frames after an event's onset, one 20 frames
after another's — took all 82 peaks of the first event and half of the second's. A missing sample is now bridged between its finite neighbours (beyond the ends
the nearest finite value) with the trace's own noise by `math/detect/missing_sample.h` (`bridged_view`: a trace with
none is read in place) before the search (`pd_detect`), and a peak on a bridged sample is dropped — Eventfinder's
149 paragraph holds the rule. A straight line pulled the noise estimate down (the review: two missing frames added
65 rows, +5.6 %). With the bridge 86 and 70 rows for the two events (82 and 70 clean); 1 231 rows in all against
1 164 clean and 1 170–1 183 with the two frames re-drawn as fresh noise — a few per cent more noise peaks beside the
missing frames remain (a peak beside a bridged sample is kept; Known Issues). A 20-frame band missing on every pixel
has no peak on it (a peak's `T` is its onset, the half-prominence crossing, which for a peak on the first frame after
the band can fall on the band's last sample). The note counts the missing samples. Tests:
`MissingFrames.PeakDetectKeepsTheEventsAroundAMissingFrame`, `MissingFrames.ALongMissingBandGivesNoRows`
(`test_missing_frames.cpp`).

**144b (2026-10-28, op 2.4.0): the footprints the user's way.** `footprint` pixel | covered (an element's pixel, or the outline of the pixels a peak covers at once — the adjacent pixels whose peaks overlap in time joined as one event, `join_adjacent`), `max_event_rois` −1 = auto with the field, the dialog's *Footprints* row and the Region list's footprint groups — as Eventfinder's 144b (its manual holds the design: the join, `pixel_outline`, the raster rule, the limit, the dialogs). Features keep their discs.

**144 (2026-10-28, op 2.3.1): the combined test's F1, F4, F5.** The run's note IS the
result's note, as the Eventfinders' — it was appended to the note the result inherits from its
input, and printed to the console (`[PeakDetect] …`); now set, then extended by the point table's
grid note, the footprints and the assumed scale. The table's `amplitude`, `F0`, `height` and
`area` carry the item's `value_unit` (`set_event_value_unit`); the dialog's trace axis and table
the item's value label and unit, a single trace's table without x and y. The dialog says
*positive / negative / both* (Eventfinder's words; the values were always these), each length
with what it comes to in the other unit (`FramesNote`), the width's and the extent's two ends
linked (`link_range`), and *the region as ONE trace*'s follow and wording are the shared
`follow_region_as_one_trace` / `region_trace_not_applied`.

**141 (2026-10-26, op 2.3.0): footprints** (the event plan's E1). As Eventfinder's 141
paragraph (`ops/event_footprints.h`): per element `FootprintKind::Pixel` (on a line scan the
x interval of a run of adjacent pixels whose peaks overlap in time), `Region` with
`roi_mode: trace`, `None` on a single trace; features mode `Disk`, the radius σ·√(2 ln 2) —
`sigma` was read from the half-prominence extent as a Gaussian's, so the disc is that
extent (`EventFootprints.PeakDetectsFeaturesAndElementsHaveFootprints`). The live trace and
the live block (`ops/peak_find.h`) have no run to number in: their rows' `roi` is 0. Kai's
DF0163 data: the reconstruction 392 peaks on 161 pixels; the line (channel 0 of its ΔF/F0)
1 203 peaks on 559 x intervals; MINIS01 780 peaks, no footprint.

**Purpose (Kai, 2026-09-25).** "Originally this was designed to detect events
in electrophysiology traces and dF/F type traces … coarser than true event
detection", T only. And: the same operation should serve feature detection in
2-D and 3-D (XY, XYZ, XYT) "to detect anomalies and events in a way so we can
refine it later" — with the **same output type** for both. So the finder is
N-D from the start and the output is the event table; features mode (47b)
is `ops/peak_detect_features.h` — the parameters, the per-axes spec
(separation per axis in samples, the noise axis, the extent bounds), one
block's `PeakResult` → rows (`feature_rows_of`), the summary — shared by the
op (`run_features`: blocks xy per (channel, plane, frame) / xyz per (channel,
frame) / xyt per (channel, plane), in parallel with one workspace per thread,
rows collected per block, the ROI filter on the centre pixel, the interval
per site for xyt) and, since 136, the dialog through `ops/peak_find.h`
`features_at` — the op's own block (`pd_feature_plan` + `pd_feature_block` +
the xyt intervals), so live == Apply for every axes, not only xy. PSLocalisation's own auto-seed finder (an absolute threshold on a
background-subtracted interval image, N brightest) was NOT replaced: its
threshold is not a prominence and the analyser has passed its gate; a
candidate for a later pass.

**What 1.1.0 did, measured (`harness/pd_survey*.cpp`).**
- A threshold with an unstated false-alarm rate: the default prominence ≥ 1σ
  passed 127 noise maxima per 1000 frames, 3σ 47, 5σ 4.5. A quiet pixel never
  read 0, and the manual said "start around 3–5".
- The MAD of the whole trace as noise: a bleach ramp read σ 148 for a true 10
  and found 0 of 8 transients at every setting; a 5σ oscillation read 50; a
  dense train 17. The MAD of the first difference / √2 read 10.1–10.7 on all
  of them.
- Raw values as amplitudes: a ΔF of 50 on baselines 1000 and 2000 read 1050
  and 2050.
- Frames as the unit: the same two transients 200 ms apart were two peaks at
  1 ms frames and one (merged) at 50 ms.
- canApply yes / execute null on SPC; no per-peak output at all (the count
  could not be checked against anything); the dialog showed 2 of 4 parameters
  and could not restore a run.

**The finder — `math/detect/peaks.h`.** Prominence is computed as
*persistence*: the samples are sorted, merged with union-find from the top
down, and a maximum's prominence is its height above the level at which its
island joins one with a higher summit (elder rule). The signal's edge is a
virtual island of infinite height, which is exactly findpeaks' "extend to the
end of the signal" rule, tallest peak included, with no special case; a NaN is
a wall. In 1-D the result matches the walking definition sample for sample
(harness: 16 000 peaks, 0 mismatches, Δprominence 0). Because the definition
needs no "left" and "right", the same function serves 2-D and 3-D (the 3-D
harness finds two events in an XYT movie at their sub-pixel centres). Then:
sub-sample position (parabolic), the half-prominence region by flood fill
(interpolated crossings and width in 1-D, voxel count and bounding box in
N-D), area, height above F0, per-axis separation (an ellipsoid), polarity by
running on −y. The noise: diff-MAD with a grouped-median correction for
integer counts (λ = 2 read 1.39 for √2, uncorrected 1.05) and an RMS fallback
when more than half the differences are 0 (√λ). The false-alarm table
`expected_false_per_1000(k)` was measured on 2·10⁶ samples. A reusable
workspace keeps the per-pixel loop allocation-free (≈ 50 µs per 500-frame
trace, ≈ 100 µs with a running median).

**The op.** ND / binned scatter / SPC (counts per frame through
`spc_counts_grid`) through `ops::AxisSampler` along T; per element
`find_peaks_1d`, rows through `ops::peak_rows_of` (shared with the dialog:
`ops/peak_detect_trace.h`), collected per row so the table's order is fixed
whatever the thread schedule; `make_event_table` — since 48 with `T_peak`,
`interval` (F64 like `T`), `height` and `area` as columns of the event table
itself, written by every detector; the note with the σ, the rate and the
per-element warning. Lengths in ms through the frame time when
`units` is `ms`; the legacy JSON (no `units`) still means samples. 5-arg
execute with progress and cancel.

**BinToGrid 1.1.0** gained `min` / `max` modes, skips non-finite values as
"not measured", and takes `size_x/y/z` so a sparse table bins onto the
source's grid — which is what makes the maps reductions of the table rather
than a second output type.

**2.2.0 (136).** `channels` (the channel(s) searched, Eventfinder's
`evdet::channels_wanted`), both modes. `roi_mode: trace`: each x-y region of
`rois` one trace — the mean of its pixels through the op's sampler (`column`
respected), a NaN sample left out of its frame's mean — per plane and channel
searched; its rows at the region's centroid with its size as `sigma` and its
number (its place in `rois`) as `roi`, the regions through Eventfinder's
`evdet::roi_traces`; refused without a region and in features mode. Features:
`min_peak_dist` absent reads 5, the schema's default (it read 0 — no T
separation — while the dialog showed 5 frames). A length in `ms` that is a
whole number of frames to within rounding is that number of frames, as
Detrend 2.1.1 (5 frames of 0.99968 ms, 4.9984 ms, read 5.000000000000001
frames; on DF0086's own clock, 0.99967998266 ms, the dialog's 3 frames read
2.9999999999999996 — the ms step and the frames step could part at the edge of a
width), and
the dialog records a shown length that is a whole number of frames to within
half its last decimal as exactly that (`recorded_seconds`): the dialog as it
comes up is the bare step to the bit. **One trace through the op**
(`ops/peak_find.h`, defined beside the plugin): `read_region` (a pixel, or a
region's mean through the sampler) + `detect_samples` (`pd_resolve`: the
lengths in samples, the frame window, its time axis; `pd_detect`:
`find_peaks_1d` → `peak_rows_of`, a region's size and number on its rows) —
the per-pixel loop and the trace mode build their rows through the same
`pd_resolve` / `pd_detect`; one block through the op (`features_at`); the
block's size (`feature_block_samples`) for the dialog's live-or-Calculate.

**The dialog (136)** is on the Stage 4 standard frame (see *Dialog*): the
cursor's pixel through `ops/peak_find.h` is the per-pixel run's rows there, a
box or a region the trace mode's on it, row for row; features the shown block
through `features_at`; Calculate's table, its rows taking the cursor, the plane,
the channel and the frame to themselves. It replaced 47's: an "Inspect region"
list beside a plot of the region's MEAN trace — a trace Apply never searched,
it searches each pixel — and the features of the shown plane on a tile of their
own (xy on the shown plane even when Apply ran xyz or xyt). The lengths in ms on
a calibrated item are the operation's 5, 3 and 101 frames at its frame time, so
the dialog as it comes up gives the bare step's rows (the doors, checked on the
kit, s1raw, MINIS01 and DF0086). The maps after Apply through BinToGrid, as
before. The PSLocalisation dialog's own MAD-threshold peak finder was retired
onto the core one (47).

**Tests.** `test_peak_detect` (23: the definition by hand, the edge and NaN
rules, the estimators on white noise / a ramp / quantised counts, the
false-alarm table against a simulation, width / position / area, the running
baseline, polarity, 2-D blobs and separation (its cost, the cells' edges), 3-D,
workspace reuse, degenerate inputs, an open end's rise, half-rise times);
`test_peakdetect` (22: the conformant table, ms vs samples, the legacy JSON,
the rate, polarity, the movie and its maps, the ROI, the running baseline,
SPC, the frame window; 47b — spots in an image with a centre and a size,
xyt events with onset / peak / duration / interval, xy per frame and an xyz
z centre, the ROI and extent bounds, the legacy JSON is trace mode and a
still image refuses it; 136 — `ChannelsChoosesTheChannelSearched`,
`RoiModeTraceIsOneTracePerRegion` (the centroid, the size, the number, the
refusals), `OneTraceThroughTheOpIsWhatApplyWrites` (every pixel of a noisy
two-channel movie under three parameter sets, ms and samples, both
polarities, the running and the median baseline, a frame window, one channel
searched: the one-pixel trace = the per-pixel rows, row for row; a 3 × 3 box =
the trace mode's), `MinPeakDistAbsentIsTheSchemasFive`,
`OneBlockThroughTheOpIsWhatApplyWrites` (xy per frame and xyt with a region
and one channel searched), `MillisecondLengthsOfWholeFramesAreThoseFrames`
(on DF0086's 0.99968 ms clock the ms step is the frames step, row for row)); `test_bin_to_grid` (+2). All random draws come from
the tests' own LCG, never `<random>`'s distributions.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
