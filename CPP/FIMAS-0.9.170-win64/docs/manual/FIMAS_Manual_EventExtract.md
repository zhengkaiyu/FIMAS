# EventExtract — every event's time course and numbers, from any event table

The finders (Eventfinder, Eventfinder2D, PeakDetect) say **where and when**
an event happened and write its footprint as an ROI with their table (0.9.45).
EventExtract reads each event **on the data**: the mean over its footprint,
frame by frame, in a window around it, with its baseline, dF/F0 and dG/R, its
kinetics and — on an x-y movie — its localisation. Kai (2026-10-25): ROIs are
made from the detected events and the user extracts from them; the windows
are his, case by case, in ms; dF/F0 and dG/R; localisation an added column,
never a filter.

## At a glance

**What it is for.** One extraction for every event table, whatever found it
and whatever it was found on: an x-y movie (a spiral reconstruction, a
resonant scan), a line scan, or a single trace (an electrophysiology
recording). Automatic and hand-made events alike: an event table is all it
needs. Two tables come out — one row per event (its properties) and one row
per event and sample (its trace, in long format) — the two shapes a CSV
export needs.

**When to use it — and when not.** After a finder, when you want each
event's amplitude, baseline, kinetics or trace. *Save Events as Items*
(EventItems) remains PSLocalisation's path: it saves each event PSLocalisation
can place as an item of its own, for EventStats; EventExtract reads every
event, localised or not, of any kind of data, into two tables. dF_R on a
movie normalises every pixel against its whole recording; EventExtract
normalises each event against the frames just before it. It refuses an item
that is not an event table or a set of them, a table whose source is not in
the session, and a parameter it cannot read; an empty table is nothing to do
(a batch lane carries on).

**Choosing the parameters.** `footprint`: `event` (default) reads each row's
own footprint — Eventfinder2D's disc, a per-pixel event's pixel or, on a line
scan, its x interval, a region traced as one; `disc` a disc of `radius_um`;
`rois` each of your regions, every event read from every region (an event
weak in a region left out for it, unless `keep_weak`). `pre_ms`
and `post_ms` set the window [onset − pre, peak + post] in ms — F0 is the
mean over the pre window: they are yours to set, case by case (left at 0 —
the dialog shows "auto" — 10 frames before, and three times the row's decay
after, at least 10 frames, and the result's note says AUTO for each window
not set). `background` `annulus` takes the neighbourhood off (`bg_gap_um`,
`bg_width_um`; the other footprints left out; `bg_scale` 1 by default, about
0.7 for a neuropil correction), `roi` a region of yours. `r_channel` turns on
dG/R (G is the channel F is read on: `channel`, by default each event's own;
`r_smooth_ms` the box R is smoothed over, one window for both forms: auto
5 frames). Weak events — those the noise lets no excursion be told on, their
3-sample average never `weak_sd` noise SDs clear of the baseline (5 by
default; lower it on a hard recording, 0 = no event is weak) — are left out
unless you tick `keep_weak`. On a table a review made (EventReview,
0.9.52) the rows it rejected are left out the same way, unless `keep_rejected`;
the `event` column still names the table's row. Its windows are read as the
review measured them (1.3.0): a row whose end the review set is read to that
end, and a split's second half on its first half's baseline (F0 and noise).
`source_up` 1 reads the item one step up the chain — events found on a binned
or filtered copy, read on the movie before it.

**What you get, and how to read it.** `<table>_extract`: `id`, `event` (the
row in the finder's table), `rows` (how many of the finder's rows it stands
for: a line scan's per-pixel finder writes a row per pixel an event covers,
read here as one event), `trial`, the footprint read (`roi` — the table's
footprint, 0 for a disc or one of your regions —, `region`, `n_px`,
`n_bg_px`), the finder's own `finder_criterion`, `finder_p_false`,
`polarity` and `T_peak`, the window (`t_lo`, `t_hi`, ms from the onset), `F0`,
`bg0`, `R0`, `noise` (dF's SD before the onset), `peak_dF` and `peak`
(dF/F0), `t_peak`, `snr`, `rise_10_90`, `half_width`, `area_dF` and `area`,
`peak_dGR`, the fit (`A0`, `fit_peak`, `rise`, `decay` with SEs, `r2`,
`onset_shift`), the localisation (`x_loc`, `y_loc`, `precisionx`,
`precisiony`, `sigma_loc`, `localised`), `neighbours`, `peak_cut` and `weak`.
`<table>_traces`: one row per event and sample — `id`, `event`, `trial`,
`t_rel` (ms from the onset), `T` (s), `F`, `bg`, `R`, `dF`, `dF_F0`, `dG_R`,
`fit`. Export either as CSV (File ▸ Export As ▸ CSV). Five things to know:
dF/F0 is blank where F0 does not stand above 0 by three of its standard
errors — on a current (an electrophysiology trace's holding level) read `dF`;
`neighbours` > 0 means another event starts inside this one's window on its
footprint, so the measures stop at it (and its own F0 may hold this one's
tail); `peak_cut` 1 means the trace had not fallen below half its peak by the
next event or the window's end, so the peak, area and fit may be short (or
hold the next event); weak events are not in the tables unless `keep_weak`
is on, and then `weak` 1 means the noise lets no excursion be told — read
`fit_peak`, not `peak_dF`; and `localised` 0 is not a rejection — the row is
there.

## How to use it

Select the event table (or a trial set of event tables) in the tree, then
**Analyser ▸ Functional ▸ Extract Events (traces, dF/F0, dG/R)…**. The dialog
is the operation's parameter form (lengths in µm or pixels with the dialog's
switch). Apply writes the two tables under the input. On a trial set of
tables, the two tables hold every trial's events with their `trial` number,
each trial read on its own movie.

In a batch, put the step after the finder: a lane over a file runs the finder
and then EventExtract on its table, whose movie is in the lane. A lane over
an event table alone has no movie to read and is refused.

### The footprint and the background

- `event`: the finder's own footprint (the table's ROI the row's `roi`
  names). A row without one — a table made before 0.9.45, or one run with more
  footprints than `max_event_rois` — is read as a disc (`radius_um`, or the
  row's sigma, or its pixel), and the note counts them.
- `disc`: a disc of `radius_um` at the event's position; on a line scan, the
  x interval within `radius_um`.
- `rois`: the regions given in `rois` (ROI JSON): each event is read from
  each region, one row per pair. A region drawn on a line scan's x-t picture
  gives the x range it covers.
- A single trace is its own footprint.
- A region or a footprint that records it is off its item's x-y plane (x or y
  exchanged with another axis since it was drawn) is refused with the reason,
  never read as pixels of this plane *(0.9.143; the table's footprints were
  read without asking until then - and until 0.9.144 the table's own
  footprint was refused as "its footprint has no pixel on the item read",
  the reason dropped)*. A table's own footprint that cannot be placed for
  another reason (drawn on another picture, a mask of another size) says that
  reason too *(0.9.144)*.
- `annulus`: the pixels round the footprint between `bg_gap_um` and
  `bg_gap_um + bg_width_um` from its edge (centre to centre), the run's other
  footprints left out (`bg_exclude`). `roi`: the region `bg_roi`. F is the
  footprint's mean minus `bg_scale` × the background's, frame by frame; R
  (dG/R) the same on the reference channel.

Every mean goes through the missing-sample rule: a reconstructed scan's cell
the beam did not visit in a frame is a missing sample, not a 0, and a pixel
that drops in and out does not step the trace (the reading of PSLocalisation's
site trace, shared).

### The window, F0, dF/F0 and dG/R

The window runs from `pre_ms` before the onset (the row's `T`) to `post_ms`
after its peak (the row's `T_peak`), cut at the record's ends. F0 is the
mean of F over the frames before the onset; dF = F − F0 in the item's own
unit, dF/F0 = dF / F0 where F0 stands above 0 by three of its standard
errors. With `r_channel`: `classic` dG/R = (G − G0) / R(t); `ratio` G/R −
(G/R)0, which a drift common to the two channels does not move — dF_R's two
forms. The background is taken off R as off G (as dF_R does). R carries no
signal, so it is smoothed over `r_smooth_ms` first (centred, read past the
window's ends), one window for both forms (Kai, 2026-10-27): auto 5 frames.
A smoothed R cancels only changes common to G and R slower than the box: for
the ratio form to cancel a fast common change (laser power, focus) frame by
frame, set `r_smooth_ms` to one frame time (on a noisy reference many frames
are then blank). The `R` column is what G is divided by. R must stand above three times
its own noise — R's frame-to-frame noise read from its successive differences
over the window (R carries no signal, and a bleach does not enter a
difference); R0 against that over the root of the frames it averages, each
frame against its own: where R0 does not — a
uniform red reference minus its own surround, which an annulus gives — dG/R
is blank and the note counts the events (read dG/R without a background, or
with a dark region, `background: roi`); a single frame of R under that level
is blank.

### The kinetics and the fit

Measured on dF, by the row's polarity (a falling event's peak is its
minimum). The window runs on past the peak, so the **event's own part** of it
is found first:

- its **peak** is the largest sample of its first excursion. The excursion
  is told on dF averaged over 3 samples (a single noise sample is not where
  an event peaks or ends), against that average's own noise: it is looked
  for from the onset at least to a frame past the finder's peak (a finder's
  onset-to-peak span can be short — a template's rise, a run of flagged
  frames — or missing), then on until the average has fallen below half its
  largest, and by three of its noise SDs, for as many samples running as it
  took to rise to it from half of it (at least 3: a dip on a slow event's
  plateau is not its fall; the largest standing `weak_sd` — 5 — noise SDs
  clear of the baseline). A **weak** event — its average not `weak_sd` noise
  SDs clear 10 frames past the finder's peak, or a tenth of the window after
  it if that is longer (the window is your measure of the event's time, so a
  slow event sampled fast is not taken for weak on its rise) — has no
  excursion the noise lets one tell: its peak is the largest sample near the
  finder's (to one onset-to-peak span past it, at least 2 frames), not the
  window's largest noise sample, and its measures run to the window's end or
  the next event. Weak events are **left out** of the tables by default (Kai,
  2026-10-27: dropped unless the end user chooses to see them) — the note
  counts them, they are no events to the others either (not a neighbour,
  not the end of another's measures: the events they touched are read again
  without them), they are not fitted or localised (nothing would read it;
  1.4.0), and a run whose events are all weak is nothing to do (no result;
  the dialog's message or the batch lane's warning says why); with
  `keep_weak` they are kept, `weak` 1, and `fit_peak` is their amplitude to
  read. **The bar is yours** (`weak_sd`, 1.4.0): weak is a verdict on the
  noise in the event's window against that bar. On Kai's iGlu spiral
  reconstructions (16 × 17 px at 2 ms, F0 about 140 counts, the footprint's
  noise 1–4 counts) most of the finder's rows at the events he marked by eye
  read 2–4 noise SDs here (the template method's 12 rows: 0.5–7.7, seven at
  his marks; the matched method's 15: 0.8–5.4), and the bar of 5 kept 1 of 12
  and 2 of 15; the bar of 3 kept 7 of each, four of them at his marks; and
  the longer the pre window the more reads as noise (his usual 50 / 100 ms
  windows: 1 of 15 kept, against 2 with the automatic windows). Lower
  `weak_sd` to what the recording supports and read `snr` on the rows kept,
  or tick `keep_weak` to see every row flagged;
- the event **ends** at the next event the table has inside this footprint,
  or where dF, having fallen, rises again above half its peak by three noise
  SDs — and above its lowest sample since by three SDs of a difference — for
  2 samples running (another event the table does not have: the end is that
  lowest sample), or at the window's end. A slow tail that lingers about half
  its peak, or comes back from a dip, does not end it by chance. Without a
  noise estimate (fewer than 2 frames before the onset: `snr` blank, the note
  counts them) a rise cannot be told from noise, and the event ends at the
  window's end or the next event.

The rules count samples (3, 10) and noise SDs: on a filtered trace (the
Filter operator, an amplifier's low-pass well below the sampling) the noise
is not white and `weak_sd` SDs of the 3-sample average are fewer than they say. A
missing sample (a reconstructed scan's unvisited cell, read through the
missing-sample rule) is read across — on the straight line between the
samples either side — by the area and the level crossings; the peak and the
excursion use the samples present.

Then: `peak_dF` and its time `t_peak`, the 10–90 % rise and the half-width
(interpolated between samples, a crossing being two samples on its far side,
so one noise sample is not the crossing; blank where the trace does not
cross before the end), the area from the onset to the end (the whole tail:
the noise averages out of it, where stopping at the first sample under the
baseline would cut it short), and `snr` (the peak over dF's SD before the
onset). `peak` and `area` are the same in dF/F0. With `fit`, the rise–decay
model c + A0 (1 − e^−t/τr) e^−t/τd is fitted to dF up to the event's end
(seeded from the row's template): `A0` and `fit_peak` in the item's unit,
`rise`, `decay` with their SEs, `r2`, `onset_shift`; a value the data do not
determine is blank — and so is a fit whose peak lies on the wrong side of the
baseline for the row's polarity (1.4.0: the fit knows no polarity; a wave's
rise of seconds under a window of a few decays, or a train's late pulse on
the train's tail, can converge below the baseline — Kai's MUnit_1 waves read
`fit_peak` −99 on a rise of +196 counts, MINIS01's minis +902 on a −1 299 pA
event; the note counts them, `peak_dF` is the number to read there). The
traces table keeps the whole window; its `fit` column
stops at the event's end.

An event the next one starts on before it has fallen below half its peak is
marked `peak_cut` (its peak is looked for a frame past the finder's peak
whatever comes next, so it is never 0; but what it reads holds both). An
event's F0 is the frames before its own onset, so on a train the second
pulse's F0 holds the first one's tail — or its peak, if the pulses are closer
than the pre window (on a train 12 ms apart: an area of −0.50 where the pulse
alone reads +0.43): set `pre_ms` shorter than the gaps, and read
`neighbours`. On
noisy data the largest sample stands above the true peak (and the half-width
sits higher, so reads short); `fit_peak` and the fit's rise and decay are the
numbers the noise does not bias.

### One event at several pixels

A per-pixel finder on a line scan writes a row for each pixel an event covers,
all with the run's x interval as their footprint. Rows of one footprint (and
plane, channel and polarity) are read as **one** event when one starts before
another has peaked (its `T_peak`, at least a frame after its onset; without
one, within its duration) — and an event holds each pixel once: a row at a
pixel the event already has is the next event there (a train, a second
release), and so is every row joined to it. The event's onset is the first,
its window runs to the last peak, its peak is looked for past the peak of the
row with the highest criterion (a late-peaking member — a weak edge pixel —
does not carry the search past the next event), its other numbers are that
row's (`event` names it), and `rows` says how many. `neighbours` counts
events, not rows: an event seen at four pixels is one neighbour. A pixel's
second row within one event (the per-pixel finder re-triggering on a noisy
pulse) cannot join it and is read as an event of its own, which then bounds
the first (`peak_cut`); rare on real tables (DF0163's line: 893 rows, 892
events).

### The localisation

On an x-y movie, with `localise` (default on), PSLocalisation's event
localisation is run once for each row (the fit, the centroid where the fit
does not resolve a point source): `x_loc`, `y_loc`, `precisionx`, `precisiony`,
`sigma_loc`, and `localised` 1. An event it cannot place keeps its row with
these blank and `localised` 0.

<!-- examples:begin EventExtract -->
## Worked examples on the template data kit: EventExtract

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f04_events.fimas`, item `event_movie`** (release-like events at known times and sites: a 32 x 32 x 600 movie and a single-pixel trace (five isolated events, then a train of five at 20 Hz))

A chain, each step on the first output of the one before:

1. `Eventfinder2D` `{"criterion":12}`
2. `EventExtract` `{"pre_ms":20}`

then EventExtract (142, 150): every event of the table read on the movie over its own footprint (the finder's disc) - two tables, one row per event with F0, dF/F0, the kinetics, the fit and the localisation as columns, and one row per event and sample (its trace). pre_ms 20 ms, shorter than the train's 50 ms gaps, so each pulse's F0 is the frames just before it (the automatic 10 frames reach the previous pulse's peak and read the last two pulses as weak); dF/F0 on the disc's mean is about half the strongest pixel's; the train's fits are cut at the next pulse. It returns: the number of items it gives = 2; the number of rows = 10; the max of the column `weak` = 0; the median of the column `peak` = 0.45 (within 0.15); the sum of the column `localised` = 9 (within 1); the max of the column `decay` = 44 (within 6).

<!-- examples:end EventExtract -->

<!-- parameters:begin EventExtract -->
## Parameter reference: EventExtract 1.4.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `background` | string | `"none"` | `none`, `annulus`, `roi` | What is taken from F: none, an annulus round the footprint (bg_gap_um, bg_width_um), or the region in bg_roi - times bg_scale. Not on a single trace |
| `bg_exclude` | boolean | `true` |  | annulus: leave the run's other footprints out of the ring (other events are not background) |
| `bg_gap_um` | number | `0` |  | annulus: the gap from the footprint's edge to the ring (0 = the ring touches it) |
| `bg_roi` | object | none |  | background roi: the region (ROI JSON) |
| `bg_scale` | number | `1` |  | F = footprint - bg_scale x background (1 = plain subtraction; a neuropil correction often uses about 0.7) |
| `bg_width_um` | number | `0` |  | annulus: the ring's width; 0 = auto (the footprint's radius, at least 2 pixels) |
| `channel` | integer | `-1` |  | The channel read as F (dG/R's G); -1 = the channel each event was found on |
| `dgr_form` | string | `"classic"` | `classic`, `ratio` | dG/R: classic (G - G0) / R(t), or ratio G/R - (G/R)0 (unchanged by a drift common to G and R) - dF_R's two forms |
| `fit` | boolean | `true` |  | Fit the rise-decay model to each event's dF (the item's unit): amplitude, rise, decay with their SEs |
| `footprint` | string | `"event"` | `event`, `disc`, `rois` | What each event is read over: event = its own footprint (the ROI its finder wrote: a disc, a pixel, a line's x interval, a region traced as one; a row without one is read as a disc), disc = a disc of radius_um at its position, rois = each region in `rois` (every event read from every region; an event weak in a region is left out for it unless keep_weak). A single trace is always its own footprint |
| `keep_rejected` | boolean | `false` |  | Read the rows a review rejected too (a reviewed table's `review` column); off = left out, as the review decided (the note counts them) |
| `keep_weak` | boolean | `false` |  | Keep the weak events - those whose excursion the noise does not let one tell (not weak_sd noise SDs clear of the baseline) - in the tables, flagged in the weak column; off = left out (the note counts them) |
| `localise` | boolean | `true` |  | On an x-y movie, PSLocalisation's estimate of each event's centre and width as columns - a column, never a filter: an event it cannot place keeps its row |
| `post_ms` | number | `0` |  | The window after the peak (the row's T_peak), ms; 0 = auto (3 x the row's decay, at least 10 frames; the result's note says AUTO) |
| `pre_ms` | number | `0` |  | The window before the onset, ms - F0 is its mean; 0 = auto (10 frames; the result's note says AUTO) |
| `r_channel` | integer | `-1` |  | dG/R's reference channel R, read over the same footprint and background; -1 = no dG/R |
| `r_smooth_ms` | number | `0` |  | dG/R: the box R is smoothed over, ms, for both forms (R carries no signal: the box takes only its noise off, but a smoothed R cancels only slow changes common to G and R); 0 = auto (5 frames); one frame time = frame by frame |
| `radius_um` | number | `0` |  | The disc's radius (footprint disc, and a row without a footprint); 0 = the row's sigma, or its pixel when it has none |
| `rois` | array | `[]` |  | footprint rois: the regions (ROI JSON, drawn on the x-y image; on a line scan a band on its x-t picture gives its x range) |
| `source_up` | integer | `0` |  | Read the item the events were found on (0), or the one it was made from (1), and so on up its chain - e.g. found on a binned or filtered copy, read on the movie before it; the footprints follow by position, the times by time |
| `weak_sd` | number | `5` |  | The weak bar: an event is weak when its 3-sample average never stands this many of its own noise SDs clear of the baseline within 10 frames (or a tenth of the window) past the finder's peak; 5 by default, lower on a hard recording (3: a clear event by eye on an iGlu spiral scan reads 2-4); 0 = no event is weak |
<!-- parameters:end EventExtract -->

<!-- speed:begin EventExtract -->
## Speed and threads

**Uses every compute thread** — the events are shared among the threads (each one's footprint, window, fit and localisation).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end EventExtract -->

## Design & implementation (1.0.0, Stage 4 increment 142)

*(0.9.144, 162he-i, the operation's version unchanged: a table's own footprint that gives no pixel says why - the review of 162hd-g, L-a; 0.9.143, 162hd-g, the operation's version unchanged: `roi_pixels` refuses a region off its item's x-y plane - the review of 162hd-f, L-1; 1.0.0 2026-10-26, increment 142: the event plan's E4; 1.1.0 143; 1.2.0 147a; 1.3.0 147c; 1.4.0 150, the pass closed)*

- **`ops/event_extract.{h,cpp}`** — the engine. `parse` (the schema's keys,
  an unknown choice an error); `window_frames` (pre and post in frames, auto
  10 frames and 3 × the row's decay, at least 10); `extract_table`: (0) the
  rows that are one event (one footprint, a row starting before another has
  peaked, each pixel once per event: union-find over the rows of each
  footprint by onset, each group holding its sorted pixels and a union
  refused when they meet); (1) every
  event's window and footprint — the table's ROI copied through its JSON (the
  shared ROI's cached raster is never touched: a viewer drawing it meanwhile
  is not raced), re-anchored onto the source's grid when its anchor differs,
  rasterised; a disc from the source's calibration (anisotropic pixels
  allowed; a line scan's x interval); footprints cached by ROI and plane;
  (2) the background — the annulus by the distance to the footprint's edge
  pixels over the ring's bounding box, the run's footprints (per plane) left
  out, the auto width the footprint's radius (a line's interval: half its
  length), at least 2 px; (3) the missing-sample rule (`math/detect/missing_sample.h`,
  `zero_rule`) decided once per pixel read, in parallel; (4) `neighbours` —
  the other rows (not the event's own group) by onset, binary-searched into
  the window and tested against the footprint's sorted pixels, counted by
  their groups; the first such onset after the event's ends what is measured
  (never short of a frame past its own peak); (5) each event,
  in parallel (`ops/pixel_parallel.h`, cancellable): F, the background and R
  by `compensated_mean` (the reading of `site_trace`, moved into
  `missing_sample.h` and shared; each pixel referred to the event's
  baseline; R read half a box past the window, its noise from its successive
  differences, box-smoothed), F0, dF, dF/F0 behind the 3-SE floor,
  `measure_kinetics` (gaps read across; the first excursion's peak told on a
  3-sample average, weak events, the event's end — with noise margins and
  runs of samples —, the area to the end, `peak_cut`), `fit_timecourse` on
  dF up to the end, dG/R behind the R floor; (6) `psloc::localise_event` (method auto, no
  time course) once per row, in parallel; the note.
- **The weak bar and the cost of a weak event (1.4.0, 150)** — `Params::weak_sd`
  (schema `weak_sd`, 5 by default, `minimum` 0, `zero_text` "never") is the
  factor on the 3-sample average's noise in `measure_kinetics` (its last
  argument; both places: the excursion's end and the weak verdict), so 5 is the
  rule as 143 built it to the bit and 0 makes no event weak. A weak event that
  is left out (`keep_weak` off) is not fitted in pass 5 and its row is not
  localised in pass 6 — nothing would read either; on the DF0163 line (1 413
  PeakDetect rows, 857 weak) that is 6 fits in 10 saved. The rows kept are
  read exactly as before (the skip touches only the weak ones). **A fit of
  the wrong sign is blank**: `psloc::fit_timecourse` knows no polarity, so a
  converged model whose `peak` has the wrong sign for the row's
  (`Event::fit_wrong_sign`) is marked not ok before anything reads it — the
  columns and the `fit` trace blank, the note's count. Old against new on the
  matrix cells (every column of every row): the only differences are these
  blanks — 68 of the DF0163 line's 1 403 events with `keep_weak` (66 weak), 9
  of MINIS01's 780 (+106 to +902 pA on events of −107 to −1 299, four of them
  not weak), 6 of the reconstruction's 15 matched objects, 1 of the line's 535
  kept events (−349 on a peak of +23, r² 0.02: a fit the noise took the other
  way, not a slow rise). The re-read after the weak events are known runs
  until the weak set stands (the review's F8: an event read to a longer
  window can itself turn weak — 12 of the line's 1 403 did, over three
  rounds, 24 readings — and the events it bounded are then read again too;
  before 150 one pass: the line kept 535, now 534, and the reconstruction's
  kept object at 0.206 s is read to its window's end, no weak neighbour cutting
  it — its area 0.099 → 0.141).
- **A reviewed table's windows (1.3.0, 147c)** — `extract_table` takes an
  optional `RowWindows` (per row: `t_end_s`, `t_base_s`), which the plugin
  fills from a reviewed table's `t_end` / `t_base` columns
  (`evrev::row_windows`, the rejected rows' entries left out with them).
  `t_end` sets the event's `hi` and marks it `user_end`: its measured part runs
  to it (`last = hi`), the next event inside its footprint does not cut it.
  `t_base` sets `base_on` / `base_lo` (that onset's pre window, at least 2
  frames): the footprint is read from `base_lo` with each pixel referred to that
  window (as the first half itself was read), F0 and the noise of ΔF are taken
  over it, and the event's own window is the rest. `Event::last` is the frame
  its measured part ends at. EventReview measures a touched row through the
  same call, so what it writes is what Extract Events reads.
- **`plugins/event_extract_operation_plugin.cpp`** — `TrialMode::Reduce`
  (as EventItems: a set's trials have different numbers of events); the
  source of each table is its node's single input (else its first parent with
  data), `source_up` steps further up its chain; the source read as the
  finders read it (an image; a photon item's counts per element per frame; a
  point table's binned grid); the two point tables (`_extract` with the
  relations precision → x_loc, SEs → their values, r2 → decay,
  finder_p_false → finder_criterion; `_traces` long format); `id` joins
  them; the outputs keep no metadata keys, value label or ROIs of the table.
  The finder's statistics are `finder_criterion` / `finder_p_false`, not
  `criterion` / `p_false`: that pair is what makes a table an event table
  (`is_event_table`), and an extraction must not be taken for one by
  PSLocalisation, PSDiffusion2D, EventItems or the viewer's footprint
  mirror.
- **Shared code changed** (for phase B): `math/detect/missing_sample.h`
  gains `compensated_mean`; `psloc::site_trace` now calls it (its result is
  unchanged).

### Tests (`tests/core/test_event_extract.cpp`, 31)

A movie with a level across the field and a known transient over a
footprint: F0 the footprint's own mean, dF/F0 the planted 0.8 k(t) sample for
sample, the window [onset − 20 ms, peak + 60 ms], the traces table's rows and
times, the rise, half-width, fit decay and localisation, and neither output an
event table; localisation a column (a row at an empty place kept, `localised`
0; localise off changes nothing else); an unvisited cell (a bright footprint
pixel at 0 in every other frame) a missing sample — the baseline flat, the
missing samples counted; photon counts per frame read exactly; the annulus takes a common neuropil swing off exactly (F0 =
the cell over its surround), a neighbour cell's event dents the trace only
when the other footprints are not left out, `neighbours`; a line scan's
interval reads its four pixels' mean, a disc on the line three pixels; a
trace of currents: dF in pA, dF/F0 blank, the fit's decay, no background
said; dG/R ratio = 2 × 0.5 k(t) under a common drift, classic recomputed from
the footprint means, R0, and blank (not thousands) where an annulus leaves a
red reference near 0; regions × events; `source_up` from a 2 × 2 bin to
the movie (four times the pixels, F0 over the remapped footprint); a trial
set's tables in one pair, `trial` 1 and 2, each read on its own movie;
refusals with their reasons and an empty table as nothing to do; the batch
door (a pipeline Eventfinder2D → EventExtract) equal to the dialog's; the
kinetics of a triangle and the auto window; a row's peak, area and fit its
own with a larger event 60 ms later on its footprint and not in the table; a
line scan's event at four pixels one row (`rows` 4) and two events at one
pixel two; the help's region template working as given, a row with a NaN
position refused, `roi` 0 with regions. The dG/R floor is checked on a
reference whose pre-window mean passes 3 of its SEs while single frames sit
near 0. Round two of the review: isolated events at peak/sd 5, fast and slow
(no `T_peak`, or one 2 frames on), read to their window's end — the area
0.95 of the planted, the decay found and right, the half-width not cut at a
noise dip, no peak search stopped on the rise, none `peak_cut` — and weak
events (peak/sd 2) whose peaks stay near the finder's (all but the few
whose noise lifts them clear); a dip on a slow event's plateau not its
fall; a row whose span says 2 ms reads its event's own
peak at 19 ms, and a second row a frame later leaves the first non-zero,
`neighbours` 1, `peak_cut` 1; a train at one place with a late-peaking edge
row two events (5 rows and 4), two releases side by side two, `neighbours`
by events, the merged rows counted with region 1 left out; dG/R on a
reference at 5 ± 1.5 a frame read for every event near the planted 10 with
under 1 % of frames blank; a line's automatic ring half its interval wide.
Round three: a weak event's end not tested against its near peak (weak
events at peak/sd 2 read to the end, area 0.95); a slow event sampled at
0.5 ms with a fast finder's row read on its excursion (not weak; area 0.95;
decays found), and a slower one still rising a tenth of the window on read
as weak and to its end; the train's first event reading its own peak with a
late-peaking edge row in its group; a triangle with every third sample
missing keeping its area, rise and half-width, and with no noise estimate a
later rise not taken for another event; dG/R with one frame before the onset
read (R's noise from the window) and a reference of 0 ± 1.5 with two frames
before the onset no reference, in both forms; the ratio form cancelling a
fast change common to G and R frame by frame (with `r_smooth_ms` one frame;
not with the default box, which is the classic form's too). 143: weak events
left out by default and counted (a trace of 20 strong and 20 weak events),
each trace's `id` joining its own row, kept and flagged with `keep_weak`, a
table of rows where nothing happened nothing to do and said; a weak row left
out neither the neighbour of the event it sits in nor the end of its measures
(its area as without the row); the automatic windows said AUTO in the note
(each one not set, not one set) and marked `zero_text` "auto" in the schema.
150: the weak bar as a parameter — the 143 scene at `weak_sd` 5 (the default,
and the same rows as no parameter), 1 (more of the 1.5-SD events kept), 0
(every row, none flagged, no weak sentence in the note), 3 (the note names
the bar); −1 refused with the reason; the schema's default, minimum and
`zero_text`; `describe_params` says "weak < 3 SD" and nothing at 5; and the
engine's events: a weak event left out has no fit and no localisation, kept
it is fitted, and every kept event reads the same numbers either way. The
kit's worked example (`f04_events`: Eventfinder2D at criterion 12, then
EventExtract with `pre_ms` 20 — 10 events, none weak, 9 localised, dF/F0 on
the finder's disc about 0.45, the isolated events' decay near the scene's
40 ms — with no parameters the automatic 50 ms pre window reaches the train's
previous pulse and 2 of its pulses are weak) runs in `test_kit_sweep` and is
the macro `fimas_kit` writes for it. A rising row over a dip: every fit
column and the `fit` trace blank, the note's "wrong sign" and "fit 0 of 1",
the measured peak standing; the falling row the dip is: fitted, its decay the
planted. The re-read until the weak set stands: a strong event, then two bumps
the noise hides 4 and 8 frames on — the first bump is cut by the second before
its verdict, turns weak once the second is dropped, and the strong event is
then read to the window's end, its area as alone (31 tests).

## Changelog

- **1.4.0 (Stage 4, increment 150, 2026-11-08 — the pass closed)** — `weak_sd`:
  the weak bar as a parameter (5 as before; 0 = no event is weak) — on Kai's
  iGlu spiral reconstructions most of the finder's rows at the events he marked
  read 2–4 noise SDs on their footprint mean and the bar of 5 kept 1 of 12 (3
  kept 7, four at his marks); a weak event left out
  is not fitted or localised (nothing read it); a fit whose peak has the wrong
  sign for the row's polarity is blank (MUnit_1's waves, MINIS01's minis); the
  kit's worked example (Eventfinder2D then EventExtract); the note names the bar.
- **1.3.0 (Stage 4, increment 147c, 2026-10-30)** — a reviewed table's windows
  honoured (EventReview 1.1.0 writes them): a row whose end the review set
  (`t_end`: a moved end, a split's first half, an added event's window) is read
  to that end, not cut by the next event; a split's second half (`t_base`) is
  read on its first half's baseline — F0 and the noise over the first half's
  pre window — and so is not left out as weak because its own pre window lay on
  the first half's peak (Kai's MUnit_2 row 5; on MUnit_1 two such halves were
  left out). The note counts both. A finder's table is read as before.

- **1.2.0 (Stage 4, increment 147a, 2026-10-29)** — on a reviewed table
  (EventReview) the rows the review rejected are left out, as the weak ones
  are — no events to the others either, the note counts them — unless
  `keep_rejected` (new); the `event` column still names the table's row. The
  item the events were found on is found behind a reviewed table
  (`event_table_source`).
- **1.1.0 (Stage 4, increment 143, 2026-10-27)** — Kai's rulings on 142's
  questions: windows not set are the automatic ones and said so (the note's
  AUTO, the dialog's "auto" — the schema's new `zero_text` mark); `source_up`
  stays (batch-safe); one smoothing window on R for both ΔG/R forms (auto 5
  frames); weak events left out unless `keep_weak` (new).
- **1.0.0 (Stage 4, increment 142, 2026-10-26/27)** — the operation (three
  review rounds before its first release).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
