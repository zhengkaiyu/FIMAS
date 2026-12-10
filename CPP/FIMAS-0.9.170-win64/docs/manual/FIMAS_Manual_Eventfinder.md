# Event finder (Eventfinder)

**What it does.** Finds events — brief rises (or dips) — in a time trace, a
line scan or, pixel by pixel, a movie, and gives one row per event: when (the
onset), where (the pixel), how strong (criterion, amplitude, dF/F0), which
template shape matched (rise, decay), how long it lasted (the measured
half-width) and how likely it is to be noise (p_false).

**How.** *Template* (the default, op 2.x): a [baseline | rise–decay]
**template** is fitted at every position in time, for every decay in a bank of
shapes; the fitted offset is a moving baseline (so bleaching and drift need no
correction), the residual is the local noise, and the criterion is the fitted
scale divided by its own standard error — a t-statistic, comparable between
pixels and recordings. The same sweep on the time-reversed trace gives the
**null control** the `p_false` column comes from. *Threshold* is the original
1.1.0 detector (enter / exit thresholds in baseline standard deviations) —
cheap, for a clean well-sampled trace.

**When to use it.** A single trace, a line scan, electrophysiology (minis:
negative polarity). ⚠ On a MOVIE its rows are per *pixel* — it has no spatial
model, so one release spanning several pixels gives one row per pixel; use
[Eventfinder2D](FIMAS_Manual_Eventfinder2D.md) for one row per release.

## At a glance

**What it is for.** Eventfinder finds events — brief rises or dips — in a time
trace, a line scan or, pixel by pixel, a movie, and writes one row per event to
the event table. It reads dense data, a scatter table binned to its grid, and
photon (SPC) data as photon counts per pixel per frame.

**When to use it — and when not.** It suits a single trace, a region mean, a
line scan or an electrophysiology recording (`polarity: negative` for minis).
On a movie its rows are per pixel; for one row per release use `Eventfinder2D`.
With `overlapping` on, the time on ONE trace has a part that grows as the square
of the number of events on it (about 2.5 s for 10 000 events, 34 s for 40 000 on
a two-thread machine): split a trace with tens of thousands of events in time
first. See `FIMAS_Manual_LargeData.md`.
It refuses an item with fewer than 5 frames. The template method also refuses
an item with no frame time, because its bounds are in milliseconds: set the
frame time, or use `method: threshold`.

**Choosing the parameters.** The parameters describe the shape you expect, in
ms — there are no indicator presets (Kai's ruling of 2026-10-25): the dialog
shows beside each length what it comes to in frames on the item. `rise_ms`
comes from the indicator: a fast sensor rises within a frame, a slow dye over
several; with `max_rise_ms` (op 2.11.0) the rise is a range — from `rise_ms`
to it — for events whose rise is not known or varies (a burst or a wave rises
over hundreds of ms to seconds). A range costs time (a sweep per template; a
ladder holds at most 64 rungs, spread over its bounds when the step asked would
need more), and it makes the null control read high on real events: the
control runs the same bank on the data reversed in time, where the slow-rise
templates match REAL events played backwards (a decay reads as a slow rise) —
on pure noise a range adds almost nothing, on event-rich data `p_false` and the
note's share "explainable by noise" rise (on Kai's DF0163 reconstruction after
Detrend, Eventfinder2D, rises 1 → 1–16 ms: the control's count 5 → 11); the
run's note says so — read the criterion too. On a slow event a single
fast rise comes late or cuts the event into a train — MUnit_2's slow transient
(at 16 ms frames) was found at 6.05 s with rises 50 ms–2 s, as a train from
6.23 s with one rise of 50 ms. `min_decay_ms` and `max_decay_ms` bound the
shapes that are tried, from ms to tens of seconds; check them on the template
bank drawn in the dialog, where a shortest decay of a single frame is fitting
noise. A set of parameters you use often can be saved under a name and loaded
again (the dialog's *Sets*; a set keeps the analysis, not the session's region
or guide item — loading one keeps the dialog's own).
`criterion` is the bar a row must reach: on real data 5 was permissive and 7
strict (default 6). `leave_one_out` stays on for photon-counting movies and
goes off for oversampled electrophysiology. `suppress_ms` is worth setting when
the stimulus interval is known. The rest are in the *Parameter reference*
below.

**What you get, and how to read it.** One item, `<name>_events`: the event
table every FIMAS detector writes. The columns that matter are `T` (the onset,
s), `T_peak`, `amplitude`, `F0`, `dF_F0`, `duration` (ms), `criterion` and
`p_false`; *Output* below lists them all, and what the threshold method leaves
blank. The note says which method ran and what its own noise yielded. Two
readings go wrong. On a movie the number of rows is not the number of events,
and the note carries a PER-PIXEL ROWS warning. A row's `criterion` alone does
not say it is real: read `p_false`, the share of detections at that level that
the same sweep on the time-reversed trace also finds. The per-pixel maps are `BinToGrid` on
the table.

## In detail

**Overlapping events** (`overlapping`, op 2.4.0, §3.6 increment 61, on by
default — Kai: "train-aware detector is useful and we need to for spontaneous
close pairs as spontaneous events are rare and we don't want to lose more
statistics"). The sweep alone loses an event inside another's decay: the
template's flat baseline holds the one before it, and the suppression window
swallows a second closer than 1.5 × (rise + decay). With `overlapping` each
trace is fitted as a SUM of transients — proposals from the sweep and from
the trace deconvolved by the longest decay, one template per cluster of
overlapping events, each event measured with its neighbours' transients
removed, kept by the sweep's own rules — and never reports fewer than the
sweep. Measured on one trace (2.5 ms frames, 14 ms decay, Poisson on 100,
amplitude 200, 40 draws): 5-pulse trains at 20 / 50 / 100 / 150 Hz 200 / 178 /
187 / 167 of 200 pulses (the sweep 196 / 2 / 40 / 40), each pulse's amplitude
0.93–0.99 of its truth at 20–100 Hz and 0.91–1.25 at 150 Hz, 2.7 frames apart
(the sweep's 1.8–2.3 where it found any); the second
of an equal pair 6–50 ms apart 40 of 40 (the sweep 0, 0, 0, 1, 39 of 40), of
a half-size one 25 / 19 / 24 / 31 / 37 of 40 (the sweep 0–21); no event on
400 traces of noise either way. `overlapping: false` is the sweep alone, as
before 61. See the help's `overlapping` for how it works.

**Weak trains** (`overlap_keep`, op 2.6.0, §3.6 increment 63; the dialog's
*keep sub-threshold pulses in the fit*). A pulse that fails the criterion
used to be removed from the fit, and what it had carried moved onto its
neighbours' tails — so in a weak train the next one failed too. Now a pulse
stays in the MODEL from `overlap_keep` × the criterion (0.5) and is REPORTED
only when it passes in full, measured with every other transient removed. One
trace (Poisson on 25, amplitude 40, 2.5 ms frames, 14 ms decay, 1000 pulses):

| rate | before (2.5.1) | kept from 0.5 | + the stimuli proposed | false (before → proposed) |
|---|---|---|---|---|
| 20 Hz | 644 | 674 | 722 | 3 → 4 |
| 50 Hz | 58 | 147 | 294 | 1 → 0 |
| 100 Hz | 326 | 337 | 404 | 16 → 9 |
| 150 Hz | 328 | 335 | 386 | 1 → 0 |

2000 traces of noise: 2 events in every column. The strong train above (200
on 100) goes 200 / 178 / 187 / 167 → 200 / 188 / 190 / 193. `overlap_keep` 1
is the 2.5.1 fit, to the row.

**The stimuli proposed to the fit** (`guide_propose`, 63, **on** in this
finder): with a guide, each stimulus (+ `guide_offset_ms`) is proposed to the
fit as an onset — a proposal, judged by the same rules as any other, so a
stimulus with no response gives no row (noise with proposals: the same events
as without). It is what the third column measures, and costs little on a
trace; on a movie every pixel takes the proposals (Eventfinder2D, where it
measured no gain at 1.2–3 × the time, has it off). Untick *Propose the
stimuli to the fit* for the guide to label only.

**A region** (`rois`, 61): on a movie only the pixels inside are searched;
the map is NaN outside. **A stimulus guide** (`guide_item`, 61): an
electrophysiology or trigger trace, an event table, or a trial set of them —
each row gets `stim` (which stimulus it follows) and `latency` (ms after it +
`guide_offset_ms`); (62) the run note counts the stimuli with and without a
response within `guide_window_ms`, an onset in that window can qualify at a
lower `guide_criterion` instead of `criterion` — an option, off by default
(62c, op 2.5.1; 0 = the criterion everywhere) — and every row records the bar
it reached in `threshold`. All as in
[Eventfinder2D](FIMAS_Manual_Eventfinder2D.md).

**The region as ONE trace** (`roi_mode`, op 2.7.0, increment 95): the same
option as Eventfinder2D's (its manual has the measurement): with a region
chosen, *the region as ONE trace (its mean)* detects the region's mean trace
once with the template detector and gives one row per event at the region's
centroid, `sigma` the region's size as a width, `roi` the region (1-based). The
threshold method is not run in this mode (the note says the template detector
was used); `output: map` is refused. A region drawn round a cell on a movie is
then what this finder was always meant for — "a region mean" — without first
making the mean trace an item.

## Output

**The picture's cursor, the trace and the event selection are one place** *(0.9.81; Kai, 2026-11-13; as
Eventfinder2D's dialog)*. Beside Calculate's table the dialog holds one place — the cursor's pixel with its bin
(on a line scan the band along x), on the plane and channel traced, or the region traced as one:

- **A row picked in the table** puts the picture's cursor on the pixel the event was found on (a line scan: the
  band at its x and a line across the kymograph at its time) and the trace is that pixel's, with the row the
  current band and its template over the trace. A row of a **region traced as one** traces that region *(it traced
  the region's centre pixel)*, and a row on another **plane** takes the trace and the picture to its plane *(the
  trace was plane 0's whatever the row)*.
- **A click on the picture** (a line scan: on the kymograph) traces that place and **selects the table's rows
  that belong there** — tinted in the list, counted in the line over it, one of them selected (on a movie the
  event under the frame shown; else — and on a line scan, whose picture is the whole of T — the one that was
  selected if it is here, else the strongest here); the cursor stays where it was clicked. With a bin the place is the box: the rows found on its pixels. A place with no event selects none.
- An event belongs to a place when its footprint holds it: its pixel — or, with *Footprints: covered* and on a
  line scan, every pixel the event covers at once (the x interval). The trace's bands are the table's rows there,
  numbered as the table numbers them; every other event is a strip along the foot (not a target; with *Shade: every
  event* a band, and a click on it picks its row); an event of a box's or a region's mean that is no row is a grey
  band in parentheses.
- **only the events here** holds the list to the place's rows — ticked as the dialog comes up; unticked, every row
  stays and the place's are tinted. When Calculate's table arrives and the cursor is on no event of it, the dialog goes
  to the strongest event (0.9.82: also when the main viewer's cursor is on a pixel no event is at). A single trace is one place: its list is as it was.

A sort of the list is not a pick (with nothing selected it selects nothing); a click on the row already selected is
one *(0.9.80)*. On a stack the place is of any plane until a row sets the plane shown. A photon item has no picture
in the dialog.

**One output, whichever method: the event table** (op 2.3.0, §3.6 increment
48). Every detector in FIMAS — this one with either method, Eventfinder2D,
PeakDetect — writes the same columns, so PSLocalisation, PSDiffusion2D,
EventInterval, Bin to grid and the dialogs read any of them and you never
meet a different output. What a method does not measure is blank (NaN), and
the note on the result says which method ran and what its columns mean.

| column | template | threshold |
|---|---|---|
| `x`, `y`, `z`, `channel` | the pixel (µm; the grid rides in the bin specs) | the same |
| `T` | the onset of the fitted template (s) | the first frame above the enter threshold |
| `T_peak` | onset + the template's rise-to-peak, rise·ln(1 + decay/rise) | the run's peak frame |
| `amplitude` | the peak height of the fitted template (the fitted scale × the unit template's peak, g_peak), on the raw trace | mean (or peak, `amp_mode`) above the baseline |
| `F0`, `dF_F0` | the fitted baseline; amplitude / F0 | the baseline window's mean; amplitude / F0 |
| `height` | = amplitude | the run's peak above the baseline |
| `area` | the template's integral, (amplitude / g_peak) · decay² / (rise + decay) (counts·s) | Σ (trace − baseline) over the run · dt |
| `duration` | the measured half-width (ms) | the run length (ms) |
| `interval` | time since this pixel's previous event, peak to peak (s); blank on the first | the same |
| `criterion` | the t-statistic | the peak in baseline SDs |
| `rise`, `decay`, `sigma` | the template that won (ms); sigma blank | blank |
| `polarity` | ±1 | +1 |
| `p_false` | from the null control | blank |
| `roi` | the row's **footprint** (141): 1-based in the table's ROIs — its pixel (or, with `footprint` covered, the outline of the pixels its event covers at once: 144b), or on a line scan the x interval its event covers; (95) with `roi_mode` trace the region the row's trace was (its number in `rois`), the row at the region's centroid with `sigma` its size; 0 on a single trace | the same |
| `stim`, `latency` | (61) with a stimulus guide: the stimulus the row follows (1-based; 0 = before the first) and ms after it + `guide_offset_ms` | the same |
| `threshold` | (62) the criterion this row had to reach: `criterion`, or `guide_criterion` inside a stimulus's window | `threshold_factor` |
| `trial`, `trial_item`, `t` | the trial and its item when run through a trial set, else 0; `t` (micro time) 0 | the same |

**Footprints — each event as an ROI (141).** Kai (2026-10-25): *ROIs are made from the
detected events — the end user extracts from them himself if he wants.* So every row's
footprint is written as an ROI with its table: on a movie the pixel it was found at (the
events at one pixel share it); on a **line scan** the x interval of the adjacent pixels
whose events overlap in time — one event seen at each pixel it covers (labelled `x 30-33`,
or `x 10` for a pixel alone); with `roi_mode: trace` the region itself; on a single trace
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
*Footprint kind* row under *Footprints*, 144b): **the pixel found at** (the default, as since 141 — the events at
one pixel share it), or **the pixels covered at once** — rows at adjacent pixels (x or y one
apart) of one plane, channel and polarity whose events overlap in time (within half a
frame) are ONE event seen at each pixel, as a line scan's rows already are along x, and the
event's footprint is the **outline** of those pixels: a polygon traced along the pixel
edges whose raster is exactly the pixel set (a hole inside it counted in — background the event surrounds on
every side, corners included; a gap that reaches the outside between two pixels touching at a corner is not; labelled
`px 5-7,5-7 (9)` with its bounding box and pixel count), which draws, saves, pastes and
follows the movie onto another grid as any drawn region does (a mask would not: it holds
a whole-image raster and is not remapped). Every row of the event names it, and *Extract
Events* reads the event once over the whole region (its `rows` column says how many pixels
saw it); the footprint's note counts the event once too, and says how many rows saw it. On a
line scan the footprint is the x interval either way.

**The maps.** The per-pixel images the old output gave — how many events,
when the first was, how big, how regular — are reductions of the table.
Tick them in the dialog ("After Apply, also make maps") and they are made
by [Bin to grid](FIMAS_Manual_BinToGrid.md) onto the source grid, one
recorded node each under the table, named `<table>_event_count`,
`_first_event` (min of `T`), `_mean_amplitude`, `_mean_interval` — the same
four with the same names under every detector. *Output: map* still gives
the legacy image (count / mean amplitude / the mean decay of the matched
templates, in the plane named `mean_dur`, for the template
method; the same three planes — count, mean amplitude, mean run length in
frames — for the threshold method) for a stored session
that expects it.

**SPC.** A photon-counting item is analysed as its photon counts per pixel
per frame (48); the note says so.

**The dialog** (on the Stage 4 standard frame since increment 134, op 2.8.0).
Three columns of parameters, and beside them **the picture**:

- **Detector** — *Method* (template | threshold), *Output* (table | the legacy
  map), *Channel* (every channel, or one: the op's `channels`), *Polarity*,
  *Candidates* (a speed-up of the template sweep, off);
- **Template — the shape** — *Criterion ≥*, *Rise* (the fastest to the
  slowest; *one rise* at 0, op 2.11.0), *Decay* (min to max), *Bank step*,
  *Baseline run* — each length in ms with what it comes to in frames beside it
  (*= 0.25 – 3 fr*, increment 144); the two ends of a range move each other (a
  minimum typed above the maximum takes the maximum with it, a maximum below the
  minimum the minimum; *one rise* is no bound), committed on Enter or Tab; the
  decays go to tens of seconds (the boxes stopped at 10 s, the rise at 100 ms,
  before 144); beside it **the template bank, drawn live**
  (§3.6 increment 40): every shape the detector will try — the flat baseline
  run, then (1 − e^−t/rise)·e^−t/decay for each decay in the bank, shortest
  (blue) to longest (red), cut where the detector cuts it (three decays; a rise more than 0.4 of its decay its peak
  + 2.5 decays and the return-to-baseline guard's samples past that), with a
  rise range each rise of a decay in that decay's colour — with the minimum
  half-width as an orange band (a legend line per decay while there are at most
  four), and under it how many decays and rises (the templates counted; up to
  six rungs listed — four a ladder with a rise range —, a longer ladder as its
  ends and its count — *decays 500–8000 (5) ms × rises 50–1000 (6) ms*), the
  templates longer than the recording (not tried), and what a frame of this data
  is worth (*"the shortest decay is 2 frame(s)"*; the minimum half-width's frames
  are said beside its box since 144);
- **Template — the guards** — *Return to baseline* (`max_tail_fraction`),
  *Min half-width* (its frames beside it, amber and *ignored* under 3 frames —
  the bound applies only at 3 frames or more, increment 144), *Suppress within*
  (0 = each event's own window),
  *leave-one-out* and *separate overlapping* in one row, and the weak pulses
  kept in the fit (greyed with the overlap tick off). With the threshold
  method these give way to **Threshold (1.1.0)**: *Enter* and *exit* in
  baseline SDs, *Min duration* and *refractory* in frames, *Amplitude*, and the
  *Baseline* window as the standard range row (in seconds on a calibrated item;
  **P**, then a drag across the trace, picks it);
- **Where and when** — the region, the region as ONE trace (choosing it moves
  the trace below to the region: what Apply then writes — increment 144, as
  PeakDetect's), the stimulus guide (its offset and window with their frames).

The two template groups are the same widget in Eventfinder2D (`FinderShape`,
increment 144). The action row's **Sets** (every operation's dialog, increment
144) saves the dialog's parameters under a name and loads a saved set back —
your own sets, kept in `fimas_param_sets.json` in FIMAS's app data folder; no
set is a default.

The picture is the movie, with the ROI tools and the Frame slider; a click on
it puts the cursor there. A line scan shows x against time (no region tools:
a region there is no region of the image); a click on it puts the cursor at
that position along the line, the cursor's ± bin drawn as a yellow band. With
`output: map` the picture shows the map after Calculate.

Along the bottom, **the trace — detected live by the operation's own code**:

- *Trace:* **the cursor** — the pixel clicked in the picture or in the main
  viewer, ± the viewer's cursor bin (the two move together), the mean of its
  box — or **the region (as one trace)** chosen under *Where and when* (with
  *all regions*: the first, said). The channel is the one chosen (*every
  channel*: the one the picture shows — on a line scan or a single trace a
  *channel* box beside the trace; a row of Calculate's table traces its own);
  a stack's plane z 0, said. With the threshold method the cursor traces its
  pixel alone (Apply runs that method per pixel; the bin is greyed). A pixel
  outside the region searched (*the pixels inside*) shows its trace and no
  events: Apply writes none there. The cursor traced while Apply traces *the
  region as ONE trace* says that its events are not Apply's rows (increment 144).
  The trace's axis and the table's amplitude, F0, height and area are in the
  item's own value label and unit (*Im (pA)* on an electrophysiology trace,
  *ΔF/F0 (ratio)* on dF_R's result; *F* and counts when the item names none);
  a single trace's table leaves out x and y (0 on every row), and has no bin
  (increment 144: the combined test's F1, F3).
- Every event on the trace is a **numbered band** from its onset to one decay
  past its peak; the current one is bright, with its template over the trace at
  its own baseline and amplitude, and its numbers under the plot (T, amplitude,
  dF/F0, criterion, p_false, the template, the half-width). The threshold
  method's caption gives the baseline mean ± SD and the enter level.
- **Click or drag on the plot** to show that frame in the picture; **click a
  band** to make it current; **◀ ▶** step through the table; the wheel and a
  right-drag zoom and pan (zoomed, the view follows the current event),
  **Whole** shows it all. The standard trace tools (hold, clear, normalise,
  log-y, export) are beside the plot.
- What the trace finds is what Apply writes for it: **the pixel alone** (bin 0)
  gives the rows the per-pixel run writes at that pixel, by either method —
  only `p_false` differs, because a run pools its null control over every pixel
  searched while one pixel has its own reversed sweep; **a box or a region** is
  the region as one trace (`roi_mode: trace`), row for row, `p_false` included:
  its null control pooled, as the trace mode pools it, over the region's traces
  on every channel searched and every plane, and the template detector whatever
  the method (as the trace mode runs it; the note says so). With *all regions*
  chosen the trace is the first region, and Apply pools `p_false` over every
  region's traces (the title says so).

To its right **the result**: until Calculate, the events on the trace — a row
is the trace's current event; after **Calculate**, every event of the item
(the run's table, its note under it) — a row moves the cursor to the event's
pixel (the picture to its channel and its peak's frame) and makes it the
trace's current event there. A parameter changed after Calculate puts the live
table back (the run is no longer current). **Click a column heading to sort the
list** by that column (time, amplitude, interval …), again to reverse it, and
**#** for the order of the saved table; rows without a value go last. A row
marked **±** shares its onset with an event of the opposite polarity (both
polarities looked for). Under the table, what the run says about itself (the
bar, the null control, what was ignored) and what Apply writes, and the maps
to make after Apply (two by two: event count, first event, mean amplitude,
mean interval). **Apply** saves
the table of the whole item (on a trial set: one per trial, and the button says
so); re-opened from it (Alt+double-click) the dialog re-tunes that table in
place.

A trace longer than 20 000 samples — an electrophysiology recording, where the
cursor's trace IS the whole item — or one whose samples × templates pass 160 000 (a
rise range's bank) is detected on **Calculate** (which runs on
its own thread), not on every change: `MINIS01.ABF`'s 118 016 samples took 1.1 s
a change on the dialog's thread at the defaults, 6.5 s with both polarities.
Until then the plot shows its samples; after it, Calculate's rows (the trace is
the item, so they are its rows). On a movie the trace's samples are read once per
cursor position, region and channel; a parameter change only detects them again.

**Parameters (template).** The same as Eventfinder2D's temporal shape —
**Criterion ≥**, **Rise**, **Decay** (min to max) and **Bank step** (soft
bounds: they bound which shapes are *tried*), **Baseline run**, **Polarity**,
**Return to baseline** (`max_tail_fraction`, the drift guard), **Min
half-width** (`min_duration_ms`, applied only when worth three frames),
**Suppress within** (0 = each event's own window, 1.5 × (rise + decay) of its
matched template — since 40b; it used to be twice the max decay, which
swallowed a 10 Hz train under a 200 ms bank), **leave-one-out**,
**Candidates** (48; off — see below) — see that manual for each, or the Help
panel for the measurements behind every default.

**Speed (48, measured).** The template sweep fits every position; the
leave-one-out decision (the fit refitted without its largest sample) is the
expensive part. Since 2.3.0 a **plain-fit prescreen** runs first and the
leave-one-out fit is made only where the plain fit's criterion is at least
half the threshold: identical rows on every trace measured (120 of 120), 2.5×
faster, always on. A **candidate stage** — fit only within a template's rise
of a prominent peak of the trace (the core prominence finder) — was measured
too and is *off by default*: at 2σ it loses real events (recall of 3.3σ events
29 % → 26 %, because the template's integration finds transients no single
frame shows) and saves less than the prescreen already does. It is there as
`candidates` (σ) for a very long recording where a lossy first pass is
acceptable; the Help panel carries the measurement.

**Parameters (threshold, 1.1.0).** Enter and exit thresholds (×std; exit
below enter for hysteresis), minimum duration and refractory in frames, the
amplitude as mean or peak, and the baseline frame range whose mean and std set
the thresholds.

**The channel searched** (`channels`, op 2.8.0, Stage 4 increment 134 — it
was a Known Issue): every channel (the default, as before), or one. A
Femtonics spiral scan carries two scan-position channels beside the signal,
and a morphology dye beside the sensor has transients of its own; choose the
sensor's channel instead of cropping the item to it. Each row records its
channel; with `output: map` a channel not searched is NaN.

**Tips.** Look at the bank before Calculate: one whose shortest decay is a
single frame is fitting noise. Move the cursor over the picture and watch the
trace: the criterion and the shapes are judged there, on the data, before the
whole item is run. Read `p_false` with the criterion. For an event much slower
than the bank the onset row dominates; sort by criterion.

**On real data** (Stage 4 increment 134, the sandbox, headless and through the
dialog): on Kai's iGluSnFR line scans of 2015-09-20 (four `DfNNNN_line2_`, 458
px × 251 lines × 5 channels at 3.0 ms) the dialog as it comes up gives the
bare step's rows and note (46 / 41 / 32 / 36 rows, every channel, per pixel;
2.0–2.9 s each). Channel 0 is the sensor's: the central 129 px of the line
(the cursor at x 229 ± 64 px) as one trace gives two events on Df0088 (0.609
and 0.708 s, criterion 7.4 and 11.2, dF/F0 0.28 and 0.38) and on Df0089 (0.609
and 0.810 s, criterion 9.7 and 14.0, dF/F0 0.35 and 0.57), p_false 0 — the
release transients dF_R's whole-line z_peak shows there; none at criterion 6
on Df0086 and Df0087. On pCLAMP's `MINIS01.ABF` (miniature synaptic currents,
118 016 samples at 0.5 ms, 59 s): polarity negative, leave-one-out off, decay
2–32 ms, a 10 ms baseline run — 682 events (1.0 s; on Calculate, the trace
being longer than 20 000 samples), the rows Apply writes; the reversed control stops
accounting for rows at criterion 11.2 (481 of the 682 with p_false < 0.25),
the amplitudes' median −530 (10–90 %: −1 039 to −162).

<!-- examples:begin Eventfinder -->
## Worked examples on the template data kit: Eventfinder

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f04_events.fimas`, item `event_trace`** (release-like events at known times and sites: a 32 x 32 x 600 movie and a single-pixel trace (five isolated events, then a train of five at 20 Hz))

```json
{}
```

the trace: all ten events, the train of five at 20 Hz resolved. It returns: the number of rows = 10; the first value of the column `T` = 0.25 (within 0.008); the median of the column `dF_F0` = 0.82 (within 0.15).

<!-- examples:end Eventfinder -->










<!-- parameters:begin Eventfinder -->
## Parameter reference: Eventfinder 2.13.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `amp_mode` | string | `"mean"` | `mean`, `peak` | threshold method: per-event amplitude, mean or peak above baseline |
| `bank_step` | number | `2.0` |  | Ratio between successive decays in the template bank (2 = 4,8,16,32…). Smaller = finer decay resolution, proportionally slower. |
| `baseline_frames` | array of integer | `[0,20]` |  | threshold method: baseline frame range [lo,hi] for mean/std |
| `baseline_ms` | number | `20.0` |  | Quiet run fitted before each candidate. Its fitted level IS the local baseline (F0), so bleaching and drift need no correction. |
| `candidates` | number | `0.0` |  | OPTIONAL speed-up, off by default (0): fit the templates only where the trace has a local maximum of at least this many sigma of prominence (the noise sigma of PeakDetect). Measured (48): 2 sigma candidates cut the recall of 3.3-sigma events from 29 to 26 % and 3 sigma to 21 %, because the template integrates over its window and finds events whose peak barely stands out of the noise; the exact prescreen that is always on already halves the time. Use it only on long, clean traces whose events are large. |
| `channels` | array of integer | `[]` |  | Which channels to search (0-based); empty = every channel. A Femtonics recording's scan-position channels, or a morphology dye beside the sensor, give rows of their own otherwise: search the sensor's. The map is NaN on a channel not searched. |
| `criterion` | number | `6.0` |  | Minimum criterion (scale / its standard error) to report. Measured on real data: 5 is permissive, 6 is where about a third of detections were real, 7 is strict. |
| `exit_factor` | number | `-1` |  | threshold method: exit (hysteresis) threshold in std; <0 = same as threshold_factor |
| `footprint` | string | `"pixel"` | `pixel`, `covered` | A per-pixel event's footprint on a movie: pixel - the pixel it was found at (each pixel's events share it); covered - the pixels the event covers at once: the adjacent pixels whose events overlap in time are one event seen at each (a line scan's x-interval rule, in x and y), outlined as one region (a polygon along the pixel edges; a hole inside it - background the event surrounds on every side, corners included - counted in). A line scan's footprint is its x interval either way |
| `guide_channel` | integer | `0` |  | The guide trace's channel (0-based). |
| `guide_criterion` | number | `0.0` |  | An OPTION, off by default (Kai, 62c: 'allow lower the bar as an option'): 0 = the same criterion everywhere; set it below `criterion` and an onset inside a stimulus's window qualifies at it instead (Kai, 62: 'with known stimulus we could have a response or not. it make sense to have lower threshold to qualify but the threshold must be recorded'). At a known time the search is a few onsets, not every onset of the trace, so the bar costs the share of the trace the windows cover and no more on one trace (40 seed populations of 1000 noise traces x 10 windows: a bar of 4 inside them 0-15 false events against 12-33 for 4 everywhere, 5 inside them 0-2) - but on a movie the scale-space holds many trials in every window: with the stimuli and NO release (raster, 25 photons, 60 stimuli) a bar of 5 gave a false response at 6 of 60 stimuli over the whole field and 4 of 60 inside a 1 um region (a bar of 4: 10 and 7; the run's own criterion 6: 0). Every row records the bar it reached in `threshold`, and the run note says how many rows qualified below the criterion. At or above `criterion` = the same criterion everywhere. |
| `guide_item` | integer | `-1` |  | An item giving the STIMULUS times (-1 = none): an event table (its rows' T - e.g. PeakDetect or Eventfinder run on an electrophysiology trace), or an item with a time axis (an electrophysiology / trigger trace: its marks where it crosses guide_level). Its time axis must be the movie's (the same clock). A trial set, or an item in one, gives the movie's own trial's member. The rows get `stim` (the latest stimulus, 1-based; 0 = before the first) and `latency` (ms after that stimulus + guide_offset_ms). |
| `guide_level` | number | `0.5` |  | A stimulus mark on the guide trace: where it crosses this fraction of the way from its median to its extreme (0.5 = half way: a TTL's edge, an artefact's front). Marks must stand 8 x the trace's noise above its median. |
| `guide_offset_ms` | number | `0.0` |  | The delay from a stimulus mark to the release (ms): 0 when the stimulus is synchronous with the recording; set it when there is a delay (e.g. 10-50 ms). The run note reports where the rows' latencies after the stimuli peak. |
| `guide_polarity` | string | `"positive"` | `positive`, `negative`, `both` | Which way the guide trace's stimulus marks go (a TTL rises; an artefact may fall). |
| `guide_propose` | boolean | `true` |  | With a guide and `overlapping`: every stimulus + offset is PROPOSED to each trace's joint fit, beside the onsets the trace proposes itself - measured and judged like any other (it lowers no criterion). A weak pulse is proposed by the fit only when its deconvolved rise clears 3 sigma, and a train with two of five pulses proposed is fitted by one long template. On one trace (5 pulses, Poisson on 25, amplitude 40, 1000 pulses): 20 / 50 / 100 / 150 Hz 674 / 147 / 337 / 335 -> 722 / 294 / 404 / 386 found, no event more on 2000 traces of noise with five proposals each - ON by default in Eventfinder. On a movie's scale-space the pulses are found on one trace or another without it (raster, 25 photons, 60 pulses at a 15th of the amount, 50 / 100 / 150 Hz: 55 / 43 / 28 with, 54 / 43 / 29 without) for 1.2-3 x the time - OFF by default in Eventfinder2D. |
| `guide_window_ms` | number | `10.0` |  | How long after stimulus + offset a row counts as that stimulus's RESPONSE (ms; from up to two frames before, since an onset is a frame's start): the run note counts the stimuli with and without one (the failure rate), and guide_criterion applies inside it. |
| `leave_one_out` | boolean | `true` |  | Ignore the single largest sample when DECIDING, so one bright frame cannot carry an event. Essential for photon-counting movies (measured: 157 false detections became 1); switch off for oversampled electrophysiology. |
| `max_decay_ms` | number | `48.0` |  | MAXIMUM decay time (ms) — the longest SHAPE looked for. A SOFT bound, measured: an event 3x slower still comes through (criterion 15 where a matched one scored 39), 6x at 8, 20x not at all. What the criterion falling away does not cover, max_tail_fraction does. |
| `max_event_rois` | integer | `-1` |  | Each event's footprint is written with the table as an ROI (a disc at a release, the pixel of a per-pixel event - or the pixels it covers at once, `footprint` - on a line scan the x interval its event covers, the region of a region traced as one; none on a single trace) and the viewer shows them on the searched item as one group; the row's roi column names it. Up to this many footprints; more than this and none are written (the note says why). -1 = auto: one per pixel of the item's field (x by y; a line scan its length), at most 20000; 0 = none |
| `max_rise_ms` | number | `0.0` |  | The SLOWEST rise tried (ms; 144): the bank tries rises from rise_ms to this by bank_step, as it does the decays, so one run can match a fast sensor's rise and a burst's or a wave's (hundreds of ms to seconds). A rise slower than a decay is not tried with that decay (the shape is then the decay's own bump). 0 (or at most rise_ms) = one rise, rise_ms - the bank before 144. Each rise adds a sweep: the time grows with the number of templates. The null control runs the same bank on the data reversed, where slow-rise templates also match REAL events played backwards (a decay reads as a slow rise): with a range, p_false and the note's share explainable by noise read high on event-rich data. |
| `max_tail_fraction` | number | `0.25` |  | Refuse a candidate that has NOT come back to baseline by the end of its own template window, as a fraction of the fitted amplitude. This is what excludes drift and swelling — max_decay_ms does NOT, contrary to what this parameter used to claim: a short template fits the leading edge of a long event perfectly well. Measured under a 4-48 ms bank: real events are untouched (including one riding a +250 drift), an event 10x slower than the bound is refused, and 3x-6x still come through at much lower criteria. 0 = off, which is what reproduces runs made before this existed. |
| `method` | string | `"template"` | `template`, `threshold` | template = the scaled-template detector (moving baseline, a measured minimum duration, max decay plus a return-to-baseline guard, an honest null) emitting an event table; threshold = the original enter/exit detector (both write the event table; `output: map` keeps the legacy per-pixel image). Left unset, template is used EXCEPT when a threshold-only parameter (threshold_factor, exit_factor, min_duration, refractory, amp_mode, baseline_frames) is present, so a stored session or batch file written against 1.1.0 keeps doing exactly what it did. |
| `min_decay_ms` | number | `4.0` |  | MINIMUM decay time (ms) — the shortest event that will be accepted. Below this a one- or two-frame blip is noise, not a release. |
| `min_duration` | integer | `3` |  | threshold method: minimum run length (frames) to count as an event |
| `min_duration_ms` | number | `5.0` |  | MINIMUM event duration (ms), measured on the data as the half-width: the time the excess stays at or above half the fitted amplitude. Refuses transients too brief to be real - Kai's requirement, and the short end nothing guarded before: min_decay_ms is NOT a minimum, for the same reason max_decay_ms is not a maximum (it bounds which shapes are TRIED, and the shortest template fits the leading edge of anything faster than itself). Quantised to the frame time, so the real bound is ceil(min_duration_ms / frame time) samples; a value below one frame cannot discriminate and the note says so. 0 = off, which reproduces runs made before this existed. The measured value is the table's `duration` column. |
| `output` | string | `"table"` | `table`, `map` | table (default, BOTH methods since 2.3.0) = one row per event, the interchange form every event consumer reads; the count / first-event / mean-amplitude / mean-interval maps are BinToGrid on it. map = the legacy per-pixel event_count / mean_amp / mean_dur image, kept for stored runs. |
| `overlap_keep` | number | `0.5` |  | With `overlapping`: an event of a trace's joint fit that fails the criterion but still reaches this fraction of it STAYS IN THE MODEL while its neighbours are judged (it is not reported), and - Eventfinder2D - a trace that resolved a stretch into several events replaces a stronger candidate whose trace saw it as one. A weak train's pulses each sit near the criterion: removing the weakest left its transient in its neighbours' baselines, they failed next, and the train collapsed to one event on the longest template. Measured on one trace (5 pulses, Poisson on 25, amplitude 40, 1000 pulses): 50 Hz 58 -> 147 found, 20 Hz 644 -> 674; a strong train at 150 Hz 167 -> 193 of 200; nothing more on 2000 traces of noise. On raster movies (25 photons, 60 pulses): a 15th of the amount at 50 / 100 / 150 Hz 50 / 34 / 18 -> 54 / 43 / 29, a 5th at 100 / 150 Hz 53 / 49 -> 58 / 58, no scene with more false rows. 1 (or more) = remove every failing event, the finders before 63. |
| `overlapping` | boolean | `true` |  | Separate events whose transients OVERLAP - a stimulated train's pulses, a spontaneous close pair: each trace is fitted as a SUM of transients (the sweep's events and every rise of the trace deconvolved by the longest decay proposed, one template per cluster, each event measured with its neighbours' transients removed, kept by the same criterion, tail and duration rules). Without it the template's flat baseline holds the event before it and the suppression window swallows a second event closer than 1.5 x (rise + decay). Measured on spontaneous raster movies (25 photons, 4 seeds): a second release 10-50 ms after the first at the same site found 24 of 24 (the sweep alone 0-1 of 24 below 50 ms), no more false rows on a movie with no release (22 and 22) nor on isolated releases (5 and 5), in 1.1-1.9 x the time. false = the sweep alone (runs before 61). |
| `polarity` | string | `"positive"` | `positive`, `negative`, `both` | positive = a rising transient (a sensor); negative = a downward event (an electrophysiology mini); both = either. |
| `refractory` | integer | `0` |  | threshold method: dead time (frames) after an event before another can start |
| `rise_ms` | number | `1.0` |  | Rise time of the transient (ms; its time constant: 1 - e^(-t/rise), the 10-90 % rise is 2.2 x it) - the FASTEST rise tried, and the only one while max_rise_ms is 0. The fluorophore decides this: a fast sensor rises within a frame, a slow dye over several. 0 = a step. |
| `roi_mode` | string | `"pixels"` | `pixels`, `trace` | What a region in `rois` means. pixels (default) = the search is restricted to the pixels inside, each pixel (Eventfinder) or the scale-space at each pixel (Eventfinder2D) its own trace. trace = EACH region is ONE trace - its mean over its pixels, frame by frame - detected once with the template detector (the same shape parameters); every event is one row at the region's centroid, sigma = the region's size as a width (the sigma of a uniform disc of its area), `roi` = the region (1-based). For a cell, a bouton or a spine drawn as a region: one event per transient of the region, not a row per pixel. Needs at least one region on the x-y image. |
| `rois` | array | `[]` |  | Optional region ROI(s) on the XY plane (a movie): only the pixels inside are searched (both methods; the map is NaN outside) - or, with roi_mode trace, each region is one trace. Empty = every element. |
| `suppress_ms` | number | `0.0` |  | Two events closer than this are one event. 0 = each event's OWN window, 1.5 x (rise + decay) of the template that matched it (at least one frame; its excess is then under a quarter of the peak): a candidate on an event's tail is not a second event, a real one further on is. Set it when you know the stimulus interval (e.g. 50 ms for a 10 Hz train). Before 40b, 0 meant twice max_decay_ms — which swallowed a 10 Hz train to one row per trial as soon as max_decay_ms was raised to 200 for a slow indicator. |
| `threshold_factor` | number | `2.0` |  | threshold method: enter threshold in baseline std above mean. Its rows carry T = the first frame above it, T_peak, amplitude per amp_mode, height = the run's peak, F0 = the baseline mean, duration = the run length, criterion = the peak in baseline SDs |
<!-- parameters:end Eventfinder -->

<!-- speed:begin Eventfinder -->
## Speed and threads

**Uses every compute thread** — the traces are shared among the threads — one long trace is one thread's work, and the region-trace mode runs its traces one after another on one core.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Eventfinder -->

## Design & implementation

*(0.9.81 (with increment 154j; the dialog — the operation is unchanged; Kai's ruling of 2026-11-13, as Eventfinder2D's): beside Calculate's table the cursor's box (a line scan's band) or the region traced is one place with the trace and the table's selection — the table's rows there the trace's bands (`show_place_events`), tinted in the list and one selected when the place is clicked (`EventTableView::set_place_rows`), by `ops::evplace::rows_at`; a region's row traces its region (`trace_roi_k_`; it traced the centre pixel) and a row's plane is the plane traced and shown (`trace_z_`; it was plane 0). The cell `ev154j` on the kit's event scene: 43 of 43 rows picked on a movie with the cursor, the trace, the band with its model and the selection the row's; a click at (16, 16) the 2 rows found there, with a bin of 1 the 13 of its 3 × 3 box; on the line a click at x 8 the 6 rows covering it; the two regions traced as one 1 and 6 rows, each row tracing its own region. 0.9.80 (with increment 154i; the result table, shared with Eventfinder2D): a click on the row already selected picks it again. 0.9.79 (with increment 154h; the dialog — the operation is unchanged; Kai, 2026-11-12): a row picked in the result table puts the pane's crosshair on the event's pixel (`OpDialogBase::show_trace_cursor`), and on a line scan a line at its time on the kymograph (`KymographView::set_axis_mark`); hardened 2026-06-05; fine pass — refractory + peak amp 2026-06-08; 2.0.0 the
template detector, increment 38; 2.3.0 one output, §3.6 increment 48,
2026-09-25; 2.8.0 `channels`, the dialog on the Stage 4 frame with its trace
detected live through the operation, Stage 4 increment 134, 2026-10-25; 2.9.0
the null control reverses the data, not the templates, Stage 4 increment 138,
2026-10-25; 2.10.0 every event's footprint written with the table as an ROI, Stage 4
increment 141, 2026-10-26; 2.11.0 the rise as a range (`max_rise_ms`), the table in the item's
own unit, the dialog's lengths with their frames, Stage 4 increment 144, 2026-10-28; 2.12.0 `footprint` pixel | covered, `max_event_rois` auto with the field, the region list's footprint groups, Stage 4 increment 144b, 2026-10-28; 2.13.1 (149b) — a guide trace's median, noise and extremes read its measured samples (a missing sample had no order for `nth_element` / `minmax_element`); FIMAS 0.9.124 (162g-c), the operation unchanged: the "N sample(s) of the item missing" sentence counts the missing samples of a view child (a reversible step's new item) too — it counted none — `ViewChildren.TheFindersCountAViewsMissingSamples`)*

**149 (2026-11-02, op 2.13.0): a missing sample is bridged** (the event plan's E6, Kai's ruling of 2026-11-02:
a frame that is not a measurement — Align's bad frame, the band a shift uncovers, Detrend's flash or dropout — is
MISSING, NaN in the movie, and every reader leaves it out). The template sweep, its null and the fits had no rule for one: on the kit's event movie
(32 × 32 × 600 at 5 ms, ten planted events) two NaN frames — one two frames after an event's onset, one 20 frames
after another's — lost every row of the first event (35 → 0) and 24 of the 29 of the second. A missing sample is now bridged between its finite neighbours (beyond the ends
the nearest finite value) **with the trace's own noise** — the robust SD of one sample from its finite successive
differences (1.4826 MAD / √2) times a deterministic unit draw per sample (`bridge_draw`: Irwin–Hall of four splitmix64
uniforms of the index, the same on every compiler, run and thread count) — by `math/detect/missing_sample.h`
(`bridged_view`: a trace with none is read in place; a mask marks the bridged samples) at the sweep's entry points
(`detect`, `detect_reversed` — the reversed copy bridged and masked before its detections are mapped back —
`measure_at`, `measure_events` in `scaled_template.cpp`), and **no row is placed on a bridged sample**
(`drop_bridged`). A straight line had been a noise-free stretch that the template fitted perfectly (the review: a
pixel missing for 20 frames gave 18 false rows, 196 for a pixel missing from frame 400 to the end). With the bridge
205 rows as without the missing frames (34 and 30 for the two events; 35 and 29 clean); a 20-frame band missing on
every pixel gives no row on it (the first version of the bridge: 6). The note counts the missing samples
(`missing_note`). Tests: `MissingFrames.EventfinderKeepsTheEventsAroundAMissingFrame`,
`MissingFrames.ALongMissingBandGivesNoRows` (`test_missing_frames.cpp`), `MissingSample.TheViewBridgesWithTheTracesNoise`
(`test_matched_filter.cpp`).

**144b (2026-10-28, op 2.12.0): the footprints the user's way** (Kai's rulings of 2026-10-26 on 141's
two questions). *The covered footprint.* `FootprintSpec::covered` (`footprint: covered`): 141's line-scan join
generalised to two dimensions — `join_adjacent` in `core/src/ops/event_footprints.cpp` (union-find over the rows,
the cell index over (z, channel, polarity, y, x) with the row padded by two so x + 1 never wraps; a row looks at the
rows of the pixel x + 1 and, on a movie, y + 1, from the first that started within that pixel's longest window before
it; O(n log n) plus the overlapping pairs) gives each row its group; `line_runs` is now that join along x. A group's
footprint is `pixel_outline(pixels)`: each inside pixel's side with an outside neighbour is a directed unit edge
with the inside on its right (top east, right south, bottom west, left north), the edges are chained corner to
corner into loops — at a corner two loops share (two pixels meeting diagonally) the walk turns right, toward the
inside, so no loop crosses itself — the loop of the largest |area| (shoelace) is kept, so a hole is filled (one the
set surrounds on every side, corners included: background that reaches the outside through a diagonal gap is on the
outer loop's far side and stays out — the fill rule is an 8-connected background), and collinear corners go. Its coordinates match `RoiData::rasterise_polygon_` (the scanline at y + ½; a pixel x inside
when ⌈xa⌉ ≤ x ≤ ⌊xb⌋): pixel (i, j) is [i, i + 1 − ε] × [j, j + 1] with ε = 0.01, so every corner on a south-going
(right-hand) edge sits at x = i + 1 − ε — the raster IS the pixel set, holes filled (held by
`TheOutlineOfAPixelSetRastersToTheSetWithItsHolesFilled` on 600 random blobs off the origin, and by a 20 000-set
harness while it was written: 0 mismatches against the 8-connected rule, 771 against a 4-connected one). A POLYGON, not a MASK, because a mask holds a whole-image raster, is not drawn by the
viewer (`ImagePanel::paint_roi_overlays`) and cannot be remapped — EventExtract's `source_up` from a binned movie
needs the remap. Footprints are deduplicated by their pixel set (the sorted indices and the plane as the key; a pixel
or an interval by its corners as before); the label `px x0-x1,y0-y1 (n)`. EventExtract's pass 0 already read the
rows of one footprint at several pixels as one event, generic over x and y (`rows` = the pixels that saw it:
`ACoveredFootprintIsTheRegionAnEventCoversAndExtractsAsOneEvent`, Eventfinder and PeakDetect, 9 of a 3 × 3 event).
*The limit follows the field.* `max_event_rois_auto(dims)` = min(nx × ny, `kMaxEventRoisCap` 20 000);
`max_event_rois_of(p, dims, &is_auto)` resolves −1 / absent to it; `FootprintSpec::max_auto` lets the note name an
auto limit as the field's ("over max_event_rois 272 (auto: one per pixel of the field; …)", or at the cap "(auto: at
most 20000 on a field this large; …)"); the schema's default and
minimum are −1 with the **`min_text`** mark ("auto"), which `SchemaForm` shows at the box's minimum whatever it is
(143's `zero_text` only at 0). *The dialogs.* `FinderWhereWhen` gains the *Footprints* row — a spin box (−1 "auto (N
here)" from `set_field(nx, ny)`, 0 "(none)") and, on the per-pixel finders (`set_footprint_kind_shown`), the kind —
written only away from the defaults, so the dialog as it comes up is still the bare step; its Region list groups a
table's footprints under one entry (`kGroup`, the group's name at `Qt::UserRole + 1`; the footprints listed under it
only up to `kListedFootprints` = 20; the groups keyed by `event_group_key` — the mirror's `group_ref`, the table's
uuid, so two tables of one NAME, a re-run's, stay two groups, told apart by an ordinal), `gives(roi)` / `several()`
say what the choice gives the operation, and the three dialogs' live region traces use them in place of their own
`all` / `uid` tests; `read` recognises a run over a whole group in O(N + M) (the recorded JSON as a set, each ROI
serialised once — a 4 096-footprint group in 0.06 s where a pairwise compare took 20 s). `SchemaOpDialog`'s pickers
(EventExtract) list a group row per table (`kGroupRow`, by the same key, a group's members gathered wherever the item
holds them; ticked = every footprint, written once; a single-region picker lists no group row, and a large table's
footprints are not listed one by one); a restore matches the recorded JSON as a multiset (two tables of one name can
hold footprints of identical JSON) and shows a whole table as its group row alone. The covered branch keeps ONE place
per group with every row pointing at it (the review found a place per row copying the group's pixel list: quadratic
memory, 2 GB at 128² for a field-wide event; now `AFieldWideCoveredEventIsOneFootprintInLinearMemory`, 65 536 rows in
31 ms), and `max_event_rois` 0 joins nothing.
Tests: `test_event_footprints` (the four above and `TheLimitFollowsTheFieldAndTheNoteSaysSo`: the auto rule on the
reconstruction, the line, a 128² bin and 256²; the schema marks of the three finders; a Disk run over the field's
limit names it, one over the cap names the cap; a per-pixel run under auto never cut).

**144 (2026-10-28, op 2.11.0): the general parameters** (Kai's ruling of 2026-10-25: no
indicator presets — the parameters express any shape: the rise as a range, decays from ms to
tens of seconds, every length in ms shown with what it comes to in frames, range boxes that
move the other bound, the user's own saved sets). `max_rise_ms` (shared schema
`kTemplateSchema`, `bank_from`): `math::detect::TemplateBank::max_rise_s` — `rises()` the
geometric ladder `rise_s … max_rise_s` by `step` (the bound always a rung; from a rise of 0,
the step, the ladder is 0 then 0.1 ms … the bound), `decays()` as before, `specs()` the
decays outer and the rises inner, a rise slower than its decay skipped except the fastest (its
shape is the decay's own bump) — so with `max_rise_s` at or below `rise_s` the bank is the
one-rise bank of before, template for template (the test). The sweep and the joint fit index
templates by `bank_index` and read `specs().back()` as the longest decay — unchanged. The two
thread-local bank caches key on `max_rise_s` too. The note says the range and the count of
rises and templates; `describe_params` "rise 50-1000ms". Measured (test
`ASlowRiseIsMatchedByTheRiseRange`): a burst rising over 0.4 s with a 2 s decay at 16 ms frames —
one rise of 50 ms puts the onset late and scores lower; the range matches a 0.4 s rung, the
onset within 4 frames. The table's value columns (`amplitude`, `F0`, `height`, `area`) carry the
searched item's `value_unit` (`set_event_value_unit`, items/event_table.h) — "counts" only
when the item names none (the combined test's F1). The dialog: `FinderShape`
(`finder_shape.{h,cpp}`, shared with Eventfinder2D) builds the shape and guards groups, their
defaults, JSON and notes; `FramesNote` and `link_range` (`op_dialogs_shared.h`); the guide's
offset and window with their frames; the trace follows *the region as ONE trace*
(`follow_region_as_one_trace`, PeakDetect's of 136); a single trace's bin stays hidden after
`trace_row_enable_mode`; the trace's axis and the table's units from the item; the base
dialog's **Sets** (`param_sets.{h,cpp}`). The independent review (one round: no High, 9 Medium, 17 Low)
changed: a ladder past 64 rungs is spread over its bounds (it stopped short, the note naming the typed range); a
template runs to its peak + 2.5 decays when that is longer than 3 decays (`template_span_s`: a rise near its decay
was refused by the return-to-baseline guard on its own match — the default bank keeps its cut sample for sample); a
rise that samples as the one before it is swept once (`TemplateBank::specs(dt)`, the run's note counting the
templates swept); the note warns that with a range the null control counts real events played backwards; the live
trace waits for Calculate once samples × templates pass 160 000 (287 templates blocked the dialog 1.9 s an edit); a
range box stepping up from *one rise* / *off* starts at the other bound; the sets complete and portable
(`param_set_rules.h`); the dialog re-fitted when a growing minimum takes it past the screen. A second
round (no High, 3 Medium, 8 Low): the re-fit shrinks the window only as far as its minimum lets, never into a scroll
area mid-use; a set does not fill the guide's own settings; Eventfinder2D's region-as-one-trace waits for Calculate
with a large bank too; the ladder from a step runs 0, 0.1 ms … its bound (spread over 63 rungs when needed); a
template with a slow rise runs on until the guard's samples lie past the span; the bank's note lists up to four rungs
a ladder with a range (the cut rule in its tooltip). A third round (no High, 2 Medium, 8 Low): the paste banner sits
beside the item's info rather than in a row of its own (on the df0163 line scan the dialog settled 5 px inside an
820 px room and a paste's banner took it to 844), and the window comes back to the room when its minimum relaxes or it
moves to another screen; a window the user
sized stays so; a set saved without a region does not set how the dialog's region is read (`roi_mode`), and the
settings left to the dialog are a list (`param_set_rules::families`: the guide's, the region's) rather than every
`*_roi` / `*_item` prefix, and a box in the item's pixels (`roi_x0` .. `roi_y1`) is left out like a region; a long banner
(a re-open that could not be restored) keeps a full-width row, and a banner's lines count in the minimum (a fourth round: no High, 2
Medium, 3 Low — the re-fit moved a window the user had put part below the screen; a long banner beside the info was
drawn over; a maximise read as the user's size; the box); a slow-rise template runs on exactly until the guard's samples lie past its span
(`template_length`: under the peak rule — a rise more than 0.398 of its decay — the window's last tenth, at least 2
samples, past the span; at most a ninth of the window and 2 samples longer; the bank's picture counts "longer than the
recording" by these samples, as the sweep skips); the bank's picture samples the templates only while that is cheap
(2 million samples), otherwise it draws them *as typed*; the amber note reads "0.31 fr: ignored"; the spread ladder's
step is said in the run's note.

**141 (2026-10-26, op 2.10.0): footprints** (the event plan's E1; Kai's ruling of
2026-10-25 — ROIs from the detected events, carried forward only because they belong to
the detection's result). `ops/event_footprints.h`, shared by the three finders: after the
rows are complete and before the table is made, `event_footprints(rows, dims, spec)` gives
each row its footprint and builds the set — `FootprintKind::Pixel` here (a movie's pixel;
on a line scan, `line_runs`: the rows of one plane, channel and polarity at adjacent pixels
whose windows [T, T + max(duration, a frame)] overlap or meet within half a frame (so two onsets
a frame apart join whatever the rounding of their times) are joined, union-find over the rows,
each pixel's rows sorted by onset — O(n log n) plus the pairs it looks at; the run's [x0, x1] the footprint, a RECT on
the line's one-pixel-high x-y plane, which the viewer draws as a band on the line's x-t
picture), `Region` with `roi_mode: trace` (the run's `rois` in their order, a region the run
left out keeping its place, so `roi` keeps its 2.7.0 meaning), `None` on a single trace.
Footprints are deduplicated by place, numbered in the rows' order; more than
`max_event_rois` and none are written (a per-pixel run on a large movie would otherwise put
tens of thousands of ROIs on it). `attach_event_footprints` puts them on the table item
(`FIMSDataItem::rois`, each in the group named after the table, `RoiData::group`) after the
note, which it extends. The operation never writes into its input (the dialog runs it on a
worker while the viewer draws that input's ROIs): the viewer copies them onto the source
(`mirror_event_rois`, on its own thread, after Apply, a re-applied node, a re-tune in place
or a batch merge) with `RoiData::group_ref` = the table's uuid, so a second mirror replaces
exactly them — or drops them when the table has none now — and deleting the table drops
them (`drop_event_rois`); a footprint the item already holds (the run's own region) is not
copied twice; the mirror says what it copied and dropped (`MirrorResult`), and the viewer
re-reads the item's ROIs whenever it changed something (a dropped ROI is freed). A stale
refresh re-makes the table's footprints with its rows (`OperationGraph::refresh_item` adopts
them, none when it found nothing; an ROI drawn on the table stays; an event table only — any
other result's grouped ROIs are the user's and stay) and the viewer mirrors again the tables it
re-derived, where their group still is (`remirror_event_rois`), and re-reads those tables'
ROIs too (one may be shown, hosting the ROI Manager). A re-mirror puts the group back in its
place; a run through a trial set mirrors each trial's table. The
dialogs read a row's `roi` as its region's number only when the run traced regions
(`rows_are_regions`). The viewer gives every ROI its uid where it is first needed
(`roi_uid.h`: a mirrored or loaded ROI reached a region list with 0, "whole image"). The live trace of
one pixel (`ops/event_find.h`) has no run to number in: its rows' `roi` is 0. Tests:
`test_event_footprints` (`ALineScansEventsAreXIntervalsThatExtract`: the run across four
pixels one interval `x 30-33`, ROI Extract on a footprint the pixel's trace sample for
sample; `ARegionTracedAsOneIsItsFootprint`; `OverTheLimitNoneAreWrittenAndTheNoteSaysWhy`;
the mirror; the session, a lean re-derivation and a stale refresh). On Kai's DF0163 line
(Detrend → dF_R → Eventfinder, channel 0): 647 rows on 441 x intervals; MINIS01 (a single
trace): 687 rows, no footprint.

**138 (2026-10-25, op 2.9.0): a fair null control.** The control used to sweep
the data with every template reversed in time. The fit is symmetric, but the
decision rules are not: the tail guard asks whether a candidate is back at
baseline by the end of its window, and a reversed template's window ends on a
sharp edge. On white noise it counted 135 %, 142 % and 131 % of the forward
detections at criterion 4, 5 and 6 (15 000 traces of 1 000 samples at 2 ms,
the default bank), so `p_false` read high on every recording. Now
`math::detect::detect_reversed` reverses the DATA and runs the ordinary blind
sweep — the same templates, the same rules in the same direction — at the
same cost: 95 %, 96 % and 69 % (1 179 against 1 236 at criterion 4, within the
counts' error). Its onsets come back in the data's own time and a lower bar's
stimulus windows are mirrored with them. Tests:
`ScaledTemplate.TheReversedControlIsFairOnWhiteNoise` (fails on 2.8.0: 1.35),
`ScaledTemplate.TheReversedControlKeepsTheDataTimeAndTheStimulusWindows`. A real
event reversed still feeds the control a little where events are dense
(MINIS01: the combined test's design question); the two-stage detection of the
event plan (E2) is where a sign-flip null for one-sided events is weighed.

**One output (48).** Kai: "the output should be standardised for them, so the
end user doesn't have to deal with different output." The threshold method
used to write a three-plane map while the template method wrote the table;
now both write `items/event_table.h`, with the four columns increment 48
added for every producer — `T_peak`, `interval` (per element, peak to peak,
`fill_event_intervals`), `height`, `area` — and the legacy map only on
`output: map`. The threshold rows come from the same `detect_events` run
(start, duration, peak frame, amplitude per `amp_mode`, the run's peak and
its summed excess), so nothing about the detection changed. The op gained the
5-argument execute (progress, cancel), `parallel_rows` over (channel, plane,
row) with the rows collected per row so the table's order is fixed whatever
the thread schedule, and SPC through `spc_counts_grid`. The shared columns
and helpers live in `core/src/plugins/event_detect_common.h` (with
Eventfinder2D and PeakDetect); the maps in `ops/event_maps.h` (BinToGrid onto
the source grid, the same four names for every producer) behind the viewer's
`EventMapsTicks`.

**Prescreen and candidates (48, `scaled_template.h`).** `DetectParams::
prescreen = 0.5`: the leave-one-out decision fit runs only where the plain
fit's criterion is ≥ 0.5 × threshold (`harness/ef_cand.cpp`: rows identical
to the full sweep on 120 of 120 traces at 40–150 counts on σ 12, 2.5× faster;
the LOO/plain criterion ratio at 375 matched detections measured 0.76–1.01,
so a 0.5 prescreen never drops a row the decision fit would keep).
`candidate_prominence` (`candidates`) runs the core prominence finder first
and fits only within a template's rise of a candidate: measured lossy (2σ:
recall 29.3 → 25.6 % on 40-count events, 42.0 → 40.4 % on 60; 3σ worse; a
20 ms margin recovers the rows but the saving with it) and slower than the
prescreen, so 0 = off by default and documented in the help.

**Purpose (threshold method).** Detect threshold-crossing events (e.g. calcium
transients) in each pixel's temporal trace.

**Inputs / outputs.** Input: an item with a TEMPORAL axis (>4 frames): ND, a
binned scatter, or SPC (48). Output: the event table; `output: map` = the
legacy `RESULT_ND` with TEMPORAL replaced by `{event_count, mean_amp,
mean_dur}`.

**Algorithm.** Baseline mean/σ from `baseline_frames`. An event begins when the
trace exceeds the **enter** threshold `mean + threshold_factor·σ` and ends when
it drops below the **exit** threshold `mean + exit_factor·σ`; runs ≥
`min_duration` count. Amplitude = mean above baseline over the run.

**MATLAB delta + improvement.** MATLAB `op_Eventfinder.m` is an empty stub, so
the C++ is the implementation. Improvement over the prior C++:
- **Hysteresis (Schmitt trigger).** Added `exit_factor`: with `exit_factor <
  threshold_factor` a momentary dip below the enter threshold no longer splits
  one transient into two events. Default (`exit_factor < 0`) keeps exit = enter
  (no hysteresis, backward-compatible).

**Fine pass (2026-06-08).** Added a **refractory period** (`refractory`): a dead
time in frames after an event ends during which a new one cannot start —
prevents a bouncy/ringing decay from being counted as several events. Added
`amp_mode` = `mean` | `peak`: the per-event amplitude is the mean (default) or
the **peak** above baseline (peak is the more common transient metric).
`describe_params` added.

**Parameters.** `threshold_factor` (enter, ×σ), `exit_factor` (exit, ×σ; <0 =
same as enter), `min_duration` (frames), `refractory` (frames), `amp_mode`
(`mean`|`peak`), `baseline_frames` [lo,hi].

**Edge cases.** Baseline window with < 2 valid samples → no events at that
element (the map: count 0, amplitude and duration NaN). Events still
running at the trace end are counted up to the end. `refractory` skips frames
after a counted event only.

**Future (noted).** Robust baseline (MAD) and a sliding baseline (drift/bleach)
as in `dF_R`. Deferred.

**GUI.** `EventfinderDialog` (rebuilt for 2.0.0 in 38d/38e: both methods, the
§8 frame with Calculate and the `EventTableView` preview). Increment 40
(2026-09-23): `FinderTemplateView` (bank only) beside the parameters, drawn
with the detector's own `TemplateBank::specs()`; `FinderEventTrace` beside the
table with the selected row's raw trace and the winning template
(`sample_template` at the data's dt, at the row's `f0` and `amplitude`); the
Help panel; "Apply to all N trial(s)" on a set. Harness `gui40.cpp`.

**GUI (48).** Both methods write the table, so the Output control and the
"also make maps" ticks serve both; `candidates` is a spin box in the template
group with the measurement in its tooltip; `load_params` restores `output`
for either method (a stored 1.1.0 run restores the threshold method). The
event trace beside the table draws a shape-free row's overlay as what it
measured — F0 and F0 + amplitude over the measured span — not a template it
never fitted. Harness `gui48.cpp` (36 checks with Eventfinder2D).

**134 (2026-10-25, op 2.8.0): the channel, and one trace through the
operation.** `channels` — the shared `evdet::channels_wanted` /
`channels_text` / `channels_note` (`event_detect_common.h`; Eventfinder2D's
own copies moved there): the per-pixel loop skips a row of a channel not
searched (its map planes NaN), the trace mode takes the same mask; an index
outside the item is ignored, none left = every channel. **`ops/event_find.h`**
— `detect_region(src, roi, z, c, params, store, input)` (= `read_region` +
`detect_samples`: the samples the dialog caches, then their detection),
`region_trace`, `wants_template` — is ONE trace of this operation for the
dialog's live trace, defined beside the plugin and built by the calls its two
paths make:
the region's pixels and mean through `evdet::roi_traces` /
`roi_mean_trace`, the template rows through `row_from_detection` with this
trace's own reversed sweep for `p_false`, the threshold rows through
`threshold_row` (lifted out of the per-pixel loop; its note through
`ThrPar::note`). A region of one pixel is written as the per-pixel row (the
pixel's position, `sigma` NaN, `roi` 0; either method), a larger one as the
trace mode's: the template detector whatever the method, its null control
pooled over the region's traces on every channel searched and every plane, as
`detect_roi_traces` pools it.
The threshold method's note with a guide no longer says "at a stimulus the
criterion is X" — the lower bar is the template detector's — but says so
(`threshold_guide_note`); the schema's `method` text and the help's map plane
names (`mean_amp`, `mean_dur`) say what the code does. Measured on one long
trace (the fit as a sum, 2 ms frames, an event every 0.2 s): 2 500 / 5 000 /
10 000 / 20 000 events 0.31 / 0.91 / 2.0 / 6.2 s in the sandbox, the counted
work (rounds, verdicts, model samples) linear — the rest is
`TrainFit::decide()`'s whole-trace passes per removal round, handed to phase B
(plan §3.2 B2). **The dialog** (`eventfinder_dialog.{h,cpp}`) on the standard
frame: three parameter columns and the picture (`AnalyserPane`, the draw
tools in their own row; a line scan's `KymographView`, a click the cursor; no
picture for a single trace); the bottom row the trace — `TraceRow` (the cursor
± the viewer's bin, `wire_trace_cursor`; the region of Where and when),
`EventTimeline` through the finders' shared `show_trace_events`
(`finder_template_view`), `TraceControls`, `wire_plot_scrub` — and the result:
`EventTableView` (the live rows, or Calculate's while its preview is current;
a row of Calculate's moves the cursor to its pixel), the notes, the map ticks
two by two (`EventMapsTicks` columns). A trace over 20 000 samples is detected
on Calculate (the review of 134: MINIS01 froze the dialog 1.1–11.6 s a change);
a long single trace then reads Calculate's rows rather than detecting again. The base's *Restrict to selected ROI* is hidden: it replaced
Where and when's region with the viewer's selection on Apply. The dialog stays
open after Apply and follows the tree (`retarget`); Eventfinder is in the
main window's `kAnalysers`, so its table re-opened re-tunes it in place.
Harness `ef134.cpp` (modes doors, live, calc, region, large, line, real,
minis, fit, look).

**95 (2026-10-15, op 2.7.0): the region as ONE trace.** `roi_mode: trace`
(the schema and help shared with Eventfinder2D, `event_detect_common.h`): each
enclosed ROI of `rois` on the x-y picture is one trace — its mean over its
pixels per frame — detected by the template engine per plane and channel
(`evdet::detect_roi_traces`), the rows at the region's centroid with σ =
½·√(area/π) and `roi` = the region's index; the per-pixel path's rows now come
from the same `row_from_detection`. Refused: an uncalibrated frame time, and
`output: map` (the map is per pixel). The threshold method does not run in
trace mode (the note says so); the per-pixel warning and the region line are
pixel mode's. The dialog's Where/when box has the same **Region mode** as
Eventfinder2D's. Test `RoiModeTraceIsOneTracePerRegion`; harness `gui118` A.

**69 (2026-10-06, op 2.6.1): one event is one row; a stated order; the list
sorts.** Found while settling the order of two events at one onset (open
question of increment 68): the pairs at one onset in RESULTS were not a rising
and a falling event but **the same transient twice** — same sign, same
template, same sample, the amplitude split between two rows. A proposal is
made `peel_min_sep_s` (2 samples, or the rise) from every event of its sign
because two closer than that are one event; but each refit may move an onset
a sample, and two neighbours two samples apart — a stimulus proposed two
samples after the event that IS its response, above all — walked onto one
sample. Two copies of one template at one onset cannot be told apart, so the
split followed the fitting order, and that came from `std::sort` by onset
alone: from the standard library. `TrainFit::decide()` now fails the weaker of
two events of one sign closer than the minimum separation; it is removed like
any failing event and the refit gives the survivor the whole transient.
Measured (`inc69/harness/evscore.cpp`, 360 synthetic runs scored against the
planted events): rows at fewer than two samples from another of their sign
15 → 0, second rows of one planted event 207 → 189, planted events found
20 861 → 20 860 of 34 422, rows with no planted event 539 → 538; with rising
events only and no stimuli proposed, no run changes. Every sort of the engine
now names its order in full (`detection_before`: by onset, a rising event
before a falling one at the same onset), so gcc and MSVC give the same rows;
`rows_sharing_an_onset` marks such pairs, the note counts them, and the
dialog's list sorts by any column (`EventTableView::sort_by`, harness
`gui69.cpp`, 31 checks).

**63 (2026-10-04, op 2.6.0).** `overlap_keep` (0.5 → `DetectParams::peel_keep`:
`decide()` keeps a pulse in the model from that fraction of the bar,
`TrainFit::reported()` reports those passing in full) and `guide_propose`
(default on here: `Guide::into()` → `DetectParams::seed_t_s`, proposed in
round 0 of `peel`) — the shared schema, parser and help
(`event_detect_common.h`; `guide_propose_schema(true)`, `guide_from(...,
true)`); the design and the measurements are in Eventfinder2D's manual (63).
Dialog: the *keep sub-threshold pulses in the fit* spin box under the overlap
tick and the *Propose the stimuli to the fit* tick in the shared box — harness
`gui63.cpp`. Test `EventfinderTemplate.TheGuidesStimuliAreProposedOnATrace`.

**62c (2026-10-04, op 2.5.1).** `guide_criterion` is an option, off by default (0 = the criterion everywhere; was 5) — Kai: "allow lower the bar as an option"; the shared schema, parser and dialog (Eventfinder2D's manual).

**61 (2026-10-01, op 2.4.0).** `overlapping` (default on) sets
`DetectParams::peel_passes` (3) through the shared `evdet::par_from`, so this
finder and Eventfinder2D run the same fit as a sum (`scaled_template.cpp`,
`peel` — see Eventfinder2D's manual for the design and its measurements);
`rois` skips the pixels outside (`roi_restrict_mask`, the map NaN there;
RoiContract OptionalRestrict + Mask); the stimulus guide is the shared
`evdet::guide_from` / `apply_guide` (the `stim` and `latency` columns,
`items/event_table.h` `add_stimulus_columns`). The run note says which were
used. Dialog: the *Separate overlapping events* tick in the template group and
the shared *Where and when* box (`FinderWhereWhen`, op_dialogs_shared) —
harness `gui61.cpp`.

**Tests.** `tests/core/test_eventfinder.cpp` (14): canApply; counts two
separated events (+ duration/amplitude); hysteresis merges a dipping
transient; `min_duration` rejects a single-frame spike; **refractory**
suppresses a close second event; **peak amp_mode** reports the peak above
baseline; 48 — the threshold rows are the event table, the legacy map on
request, a movie's rows come per element in a fixed order, SPC photon counts
per frame are the trace; 95 — `roi_mode` trace is one trace per region;
134 — `channels` chooses the channel searched (the rows the every-channel run
gives on it, the map NaN elsewhere, the note, `describe_params`), one trace
through the operation is what Apply writes (every pixel of both channels by
both methods = the per-pixel run's rows there, p_false aside; a 3 × 3 box =
the trace mode's rows, p_false included; the refusals), the threshold method
with a guide says the lower bar is the template's.
`test_detect_template` (61 since 69) covers the template
detector and the prescreen, and since 61 the fit as a sum (trains, close
pairs, nothing from noise, never fewer than the sweep, each of two overlapping
events measured with the other removed) and `overlapping` / `rois` through
this op (`OverlappingAndRoisReachThePerPixelFinder`).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
