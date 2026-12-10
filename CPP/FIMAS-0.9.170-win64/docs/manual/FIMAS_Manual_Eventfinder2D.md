# 2-D event finder (Eventfinder2D)

**What it does.** Finds release events — brief, local rises (or dips) — in a
movie, and gives one row per event: where (x, y, to a fraction of a pixel),
when (the onset), how strong (criterion, amplitude, dF/F0), how wide (a rough
σ), which template shape matched (rise, decay), how long it lasted (the
measured half-width) and how likely it is to be noise (p_false).

**How.** *Template* (the default, op 2.x): each frame is smoothed with a
Gaussian at every scale in a bank (the **scale-space**), and on every smoothed
pixel a [baseline | rise–decay] **template** is fitted at every position in
time, for every decay in a bank of shapes. Smoothing at the scale that matches
a source is the best spatial filter for it, so the sweep both finds a dim
source and says how wide it is. The criterion is the fitted scale divided by
its own standard error — a t-statistic, comparable between pixels and
recordings — and the same sweep run on the time-reversed movie gives the
**null control** the `p_false` column comes from. *Matched* (op 2.14.0,
increment 145) is the linear road to the same events, in seconds where the
template takes minutes: every pixel's trace referred to its own baseline and
noise, filtered in space (the scales) and in time (the bank's shapes as
matched kernels) into a **z volume**, its peaks joined into **event objects** —
a release a few pixels, a wave the field it crossed — one row each with the
pixels it covered as its footprint, at a **false-discovery rate** against the
same filter's null. *Correlation* is the original 1.1.0 detector (a pixel's
frame-to-frame change counts if enough XYT neighbours share it) — cheap, and
it needs no frame time.

**When to use it.** Any movie in which something lights up locally: iGluSnFR
/ iGABASnFR release sites, calcium puffs, minis (negative polarity). For a
trace or a line scan use [Eventfinder](FIMAS_Manual_Eventfinder.md), which is
the same temporal detector without the spatial scale-space. The table this
makes is what **PS Localisation** and **PSDiffusion2D** read.

## At a glance

**What it is for.** Eventfinder2D finds release events — brief, local rises or
dips — in a movie and writes one row per event: where (to a fraction of a
pixel), when, how strong, roughly how wide, and how likely it is to be noise.
It reads dense movies, a scatter table binned to its grid, and photon (SPC)
data as photon counts per pixel per frame.

**When to use it — and when not.** It suits any movie in which something lights
up locally. For a trace or a line scan use `Eventfinder`. For a fitted width
and a more precise position, run `PSLocalisation` on the table. On a spiral or
other sparse scan, reconstruct first with `ScanReconstruct`. The template
method refuses an item with no frame time (`method: correlation` needs none),
and `sigma_unit: um` on an image with no pixel size (set it, or use
`sigma_unit: pixel`). A stimulus guide that cannot be read fails the run.

**Choosing the parameters.** `min_sigma` and `max_sigma` are the spatial scales
tried: set the minimum at or below the PSF; the maximum is what excludes
whole-field brightening. `rise_ms`, `min_decay_ms` and `max_decay_ms` follow
the indicator — the shape you expect, in ms, with no indicator presets (Kai's
ruling of 2026-10-25); with `max_rise_ms` (op 2.12.0) the rise is a range, as
in [Eventfinder](FIMAS_Manual_Eventfinder.md), and the decays go to tens of
seconds. The dialog shows beside each length what it comes to in frames, and
its *Sets* save and load your own parameter sets. Check both on the two pictures in the dialog (a shortest decay
of one frame, or a scale under half a pixel, does nothing), and move the
cursor over a release: the trace along the bottom shows the sweep's
candidates at that pixel, at every scale, as you change the boxes. `criterion` is the bar a
row must reach: on real recordings 5 was permissive and 7 strict (default 6).
With a morphology channel beside the sensor, set `channels` to the sensor's.
`rois` limits the search to a drawn region and removes background rows. The
rest are in the *Parameter reference* below.

**The matched method** (`method: matched`). Choose it for a long or a large
movie, for waves (one row per wave, its extent in `extent_um`, its pixels in
`n_px` and `area_um2`, its onsets' spread in `lifetime_ms`), and when the
template method's minutes are too many: the same bank of shapes and scales
runs as a linear filter, and the events come out as objects. Its bar is
`fdr` (0.05): the false-discovery rate — the smallest z at which the null's
objects expected at or above it are at most that share of the forward ones,
the null being the same filter on the data sign-flipped (or, with
`polarity: both`, on each pixel's trace rotated in time); the note says the z
it came to and the null's strongest object. `fdr: 0` uses `criterion` as a
fixed z instead. `min_px` drops specks, `join_frames` joins a wave's marching
onsets (auto: the slowest rise), `footprint_fraction` sets the footprint at
the object's half-maximum region (0.5) — always ONE region: a wave's pixels at
half its peak z are several pieces, and they are joined through the object's
own strongest pixels, the fraction lowered for that object to where they meet
(148; the note counts them), `baseline_window_ms` the window of
each pixel's running baseline (auto: 20 × the slowest decay, at most a quarter of the recording, at least 1 s). The
template's guards (`suppress_ms`, `min_duration_ms`, `max_tail_fraction`, the
overlap options, `null_fraction`, `suppress_radius`, `candidates`) are not
this method's. In the dialog the trace at the cursor shows the pixel's matched
response z(t) at a scale, with its peaks at or above the objects' floor as
bands — before the join, the null and the threshold, which Calculate does over
the whole movie. A trace that is one pulse after another faster than the
bank's decays comes out pulse by pulse (the kit's train of five at 20 Hz), a
slow transient inside the baseline window (a recording settling at its start)
as an object with `duration` at the bank's slowest decay — read that column.
**The bar on an event-rich movie.** The null is the sign-flipped data, so the
events' own other sides are in it (a wave's return to baseline is a rise to
it): on a movie of waves the null's top objects are the events, not the noise,
and the bar the rate comes to rests on them — on Kai's MUnit_1 (aligned, binned
4 × 4, detrended) 39 of the 94 null objects lay inside a stronger forward
object's footprint and time; the bar came to 454 for 4 objects where the null
without them gives 180–210 for 8–9; with another alignment of the same movie
(the current Align's jump repair) the null had 15 objects and the bar 124 for 4.
The note says how many null objects the tail stands on — under 20 it warns —
and `p_false` says how each row stands against the null; `fdr: 0` with
`criterion` is the bar that holds still between recordings. Since 2.18.0 the
tail is fitted on at least 10 null objects (at most half the null): a tail on
one object's excess (a 15-object null) set the bar at 286 for 2 objects where 7
objects give 124 for 4 — the fit before it was no fit. Since 2.19.0 stage 2 is
a function of the data alone (the join's unions strongest link first, a
candidate sharing a pixel with the stronger object's own pixels — since 2.20.0
with their 4-neighbours too, so a one- or two-pixel fragment the join refused
beside an event's edge is the event's, not a row of its own): the same
movie mirrored gives the mirrored objects, to the z volume's float noise (the
blur's sums run the other way; a pair of near-equal links can swap). Until then
it followed the pixel order, and a wave movie's rows at 2.19.0 differ from 2.18.0's (Known Issues'
"before 0.9.65" row); the fragments beside an event were rows until 2.20.0 (the
"before 0.9.66" row).

**Stage 3 of the matched method (146).** Stages 1 and 2 place an object in
space, time and noise units; what it looks like they name from the bank.
`kinetics` (on by default) runs the template fit — the trace engine, as *the
region as one trace* runs it — on each object's **footprint trace** (the mean
of its footprint's pixels) over the object's window, and where the fit finds
the event (a t of 3 on that trace at the object's peak or onset, the `fit_t`
column) the row's `T`, `T_peak`, `rise`, `decay`, `duration`, `amplitude`,
`F0`, `dF_F0` and `area` are the fit's; a weaker pulse that rode on a
stronger one's tail — past the kernel's half-width — and was merged into it
by stage 2 is resolved into its own row when the fit finds it at
`fit_criterion` (6; the fit decides there: a noise bump on the tail is merged
the same way and must not earn a row), each pulse with its own amplitude and
its own peak z as `criterion`, the rows sharing `object` (the event object's
number, in time order); a pulse within the half-width of the stronger one's
peak is its shoulder, one row. A propagating object (a wave: its onsets'
spread past the half-width) keeps `T` at its earliest onset, the onset map's
zero, where the fit's onset on the mean trace lies later by the front's
crossing. A missing sample in the trace is bridged for the fit (the note
counts them); the fit's guards run at their defaults unless given in the step. An object the fit finds nothing in at its own peak or onset keeps
the kernel's shape for its own event, its amplitude read on the footprint trace,
`fit_t` blank — beside the merged pulses that did fit (148: on a wave's field-wide
footprint trace the own transient is diluted below the bar while a pulse merged
into it fits; the object's own row stays). Every amplitude is then
on the footprint's mean trace (lower than the strongest pixel's by the
footprint's shape); off, the amplitude is the raw excess at the strongest
pixel and rise / decay the kernel's. `threshold`, `p_false` and `sigma` are
the object's whatever the tick (the rate's z, its false rate, the winning
scale), and `criterion` the object's z except on a merged pulse's row (its own).
`onset_map` (off by default) writes a second item beside the table,
`<name>_onsets` (always, when asked — one plane "none" of NaN with no object):
one plane per object, named by its number, each footprint pixel's onset in ms
after the object's earliest onset, NaN elsewhere — a wave's propagation map
(the front's arrival across the field), a spot a patch of about 0. `footprints_first` is the sites road for a bouton or cell that
fires repeatedly: the objects whose footprints share a pixel are one site,
and each site's mean trace over the whole recording is searched as one trace
by the template detector (`fit_criterion` its bar, its null the trace reversed) —
one row per event, the site's footprint, `object` the nearest event object
or 0 for an event the pooled trace found that no object did (the weaker
events this road is for); not for waves. The note says what ran and the time
each stage took.

**What you get, and how to read it.** One item, `<name>_events2d`: the event
table (and, with the matched method's `onset_map`, a second, `<name>_onsets`). The columns that matter are `x`, `y` (µm), `T` (the onset, s),
`amplitude` (measured on the raw pixel), `dF_F0`, `sigma` (µm), `criterion` and
`p_false`; *Output* below lists them all. The note says which method ran. Two
readings go wrong. `sigma` is an order of magnitude, not a fitted width. A
movie with no event still gives rows at the default criterion, so sort by
`criterion` and read `p_false`: a row at `p_false` ≈ 1 is as likely noise.
With `null_fraction: 0` there is no `p_false` to read (blank since 2.9.0;
it read 0 — "certainly real" — before).

## In detail

**Which channel** (`channels`, op 2.4.0, increment 58 — Kai: "let the user
choose"; the dialog's *Channel* row). Every channel is searched by default and
each row records the channel it was found on. A release sensor beside a
morphology channel — iGluSnFR in UG, Cal-590 or jRGECO in UR — should be
searched on the sensor's channel: the red dye's calcium transients in the
bouton are events too (4–17 UR rows per simulated movie in the survey), and
they are not releases. PSDiffusion2D fits only the rows found on its own
`channel` in any case.

**Overlapping events** (`overlapping`, op 2.5.0, §3.6 increment 61, **on by
default** — Kai: "train-aware detector is useful and we need to for
spontaneous close pairs as spontaneous events are rare and we don't want to
lose more statistics"; the dialog's *separate overlapping* tick). The sweep
alone loses an event inside another's decay: the template's flat baseline run
holds the one before it, and the suppression window (1.5 × (rise + decay))
swallows a second one closer than that — a stimulated train came out as its
first pulse. With `overlapping` every smoothed trace is fitted as a SUM of
transients (the help's `overlapping` says how), two candidates at one site
inside the stronger one's window stay two rows when the stronger one's own
trace separated them, and each row's amplitude is read on its raw pixel with
the transients of the rows near it removed. Measured on raster movies
(iGluSnFR3, 25 photons, 2.5–3.5 ms frames, 4 draws; a row within 1.5 frames and
0.6 µm of a release):

| scene | the sweep alone | `overlapping` |
|---|---|---|
| 3 trains of 5 at 20 Hz | 58 / 60 | 60 / 60 |
| … at 50 Hz | 5 / 60 | 58 / 60 |
| … at 100 Hz | 2 / 60 | 55 / 60 (60 / 60 within 1.5 µm) |
| … at 150 Hz | 2 / 60 | 60 / 60 |
| a second spontaneous release at one site 5 ms (1.4 frames) after the first | 0 / 24 | 6 / 24 |
| … 10 / 20 / 30 ms after | 0 / 0 / 1 of 24 | 24 / 24 / 24 |
| … 50 ms after | 24 / 24 | 24 / 24 |
| a second release 0.5 µm away, 10 ms later | 0 / 24 | 24 / 24 |
| … at the same moment | 0 / 24 | 0 / 24 (closer than the optics separate) |
| false rows: a movie with no release (4 movies) | 22 | 22 |
| 8 isolated releases (4 movies): found, false rows | 32 / 32, 5 | 32 / 32, 5 |
| the time | | 1.1 × (no release), 1.4 × (isolated, pairs), 1.5–1.9 × (trains) |

Two equal releases 6 ms apart read 1.11 and 0.88 of a lone release's
amplitude (read alone, each window holding the other: 1.54 and 1.38).
⚠ At the frame limit — pulses 2–3 frames apart on a raster — a release whose
rise was split between two frames (the lines scanned before it and after) can
give a second row a frame later, and an onset can sit a frame early.
`overlapping: false` is the sweep alone, as before 61.

**Weak trains** (`overlap_keep`, op 2.7.0, §3.6 increment 63; the dialog's
*Keep weak pulses*). 61 and 62 carried an open item: a
stimulated train at a 15th of the amount gave 34 of 60 pulses — "the fit, not
the bar". Measured: the traces between them found 57 of the 60, and two
things lost them.

- *In a trace's fit.* A weak train's pulses each sit near the criterion. The
  fit removed the weakest failing event and fitted again; its transient then
  sat in its neighbours' baseline runs, they failed next, and the train
  collapsed to one event on the bank's longest template. Now an event that
  fails the criterion but still reaches `overlap_keep` × it (0.5) stays in
  the trace's MODEL while the others are judged. It is not a row: a row is
  still an event at or over its criterion with every other transient
  removed.
- *In the merge.* On the traces where no pulse reaches the criterion alone,
  the longest template fits the whole train as one event, which integrates
  every pulse — so its criterion was the highest at the site (12.4 against
  12.2 / 11.9 / 9.5 / 6.9 for the pulses on the trace that separated them),
  it won the merge, and its 73 ms window held the train. Now a candidate
  inside a stronger one's window is also kept when its own trace RESOLVED
  that window (two or more events at least three frames apart, with at least
  the stronger one's evidence, on a shorter template) while the stronger
  one's trace saw one event there — and the unresolved one is dropped. Two
  guards, each from a measured cost: the three frames (a close pair split by
  a weak trace), and the stronger one not being the far field of a much
  stronger row (the cloud of a full-amount train a micrometre out).

Raster movies (iGluSnFR3, 25 photons, 2.5 ms frames, 3 trains of 5, 4 movies;
found of 60, false rows):

| amount, rate | before (2.6.1) | 2.7.0 |
|---|---|---|
| a 15th: 20 / 50 / 100 / 150 Hz | 60 / 50 / 34 / 18; false 2 / 4 / 3 / 1 | 60 / 54 / 43 / 29; false 2 / 3 / 3 / 1 |
| a 5th | 60 / 59 / 53 / 49; 4 / 3 / 2 / 2 | 60 / 59 / 58 / 58; 4 / 3 / 2 / 2 |
| the full amount | 60 / 60 / 57 / 57; 5 / 3 / 12 / 35 | 60 / 60 / 57 / 59; 4 / 3 / 11 / 33 |
| no release; 8 isolated releases; pairs 5 / 10 / 20 / 50 ms apart; pairs 0.5 µm apart | | to the row as before |

What is still lost at a 15th in a dense train is the pulse that reaches the
criterion on no trace at all, or only on a trace that found it alone — a
weak pulse 10 ms after another is marginal by the statistic itself (on one
trace, measured with its onset known and its neighbours removed, a third
reach 6 and most reach 4): `guide_criterion` is the tool for those.
`overlap_keep` 1 is the 2.6.1 finder, to the row.

**Where** (`rois`, 61 — Kai: "spatial boundaries for event detection as well,
as this could reduce spurious ones from the noisy background"; the dialog's
*Where and when → Region*, any area ROI drawn on the movie). Only the pixels
inside are searched and a row whose refined centre falls outside is dropped;
the smoothing still sees the whole frame, so an event inside is found exactly
as without the region, and the null control runs over the same pixels. On a
raster movie with no release (texture, 25 photons, 4 movies): 22 background
rows over the field, 4 inside a 1 µm circle round the bouton, 2 inside 0.6 µm;
with 8 isolated releases all 32 still found and the false rows 5 → 1 → 0; the
run 4 × faster. A map output is NaN outside — the correlation method's too
since 2.9.0 (it was 0, "no change") — and on a channel not searched. The
correlation method flags only inside.

**The region as ONE trace** (`roi_mode`, op 2.8.0, increment 95 — Kai:
"Event detection need to have roi mode that treat the whole roi as one trace
instead of pixel-wise detection"; the dialog's *Where and when → Region mode*).
With a region chosen, *the pixels inside, each its own trace* is the search
above; *the region as ONE trace (its mean)* makes the region's mean over its
pixels, frame by frame, one trace and runs the template detector on it once,
with the same shape parameters. Every event is one row at the region's
centroid; `sigma` is the region's size as a width (the σ of a uniform disc of
the region's area — half its equivalent radius, what PSLocalisation's event
mode takes as its seed window); the new `roi` column says which region (1-based;
0 on every per-pixel row, and in every table written before 95); `p_false` is
the same trace reversed. Draw a cell, a bouton or a spine as a region and you
get one event per transient of it, not a row per pixel or a blob the
scale-space has to find — a large field of GCaMP cells with one region each
gives one table with each cell's events under its `roi`. *All N regions* in the
Region combo runs every enclosed region as its own trace (in pixel mode it is
their union). The scale-space and the correlation detector are not run in this
mode (the correlation method's shape parameters are ignored and the note says
the template detector was used); `output: map` is refused (it is per pixel);
a region drawn on another picture of the item (x against T) is left out and
said. Measured: a 20 × 20 × 300 movie with a cell-wide transient (uniform over
a disc of radius 5 px, two events, noise σ 8 on 500) and a rectangle round the
cell — per pixel: rows at the scale-space's places; as one trace: exactly two
rows at (1.0, 0.9) µm, σ 0.31 µm, `roi` 1 (`RoiModeTraceGivesOneRowPerEventOfTheRegion`).

**When: a stimulus guide** (`guide_item`, 61 — Kai: "The electrophysiology or
other event trigger guide will another data item in the list which we can
point to. The timing of the T should match closely."; *Where and when →
Stimulus guide*). Another item gives the stimulus times on the movie's clock:
an **electrophysiology or trigger trace** (its marks where it crosses
`guide_level` of the way from its median to its extreme — a TTL's edge, an
artefact's front), an **event table** (its rows' T: PeakDetect or Eventfinder
run on the trace with whatever settings it needs), or a **trial set** of
either — each movie of a trial set takes the guide's member with its own
trial number. Each row gets `stim` (the stimulus it follows) and `latency`
(ms after that stimulus + `guide_offset_ms`). **`guide_offset_ms`** is the
delay from the mark to the release (Kai: "there are cases where the stimulus
is synchronise, but there are also cases where there would be delays in the
range of 10-50ms"); the run note says where the rows fall after the marks —
with a 30 ms delay and the offset at 0, "27.5–30 ms after a stimulus mark".
Measured on the trains above: every matched row given its own stimulus (55 /
55 and 60 / 60 at 100 and 150 Hz; 59 / 59 and 56 / 57 at 10 photons). The
stimuli label the rows. They can also be PROPOSED to each trace's fit
(**`guide_propose`**, 63; *Propose the stimuli to the fit*) — a proposal is
measured and judged like any other, it lowers no criterion. Here it is **off
by default**: on a movie's scale-space the same pulse is seen by many traces
and one or another proposes it (a 15th of the amount at 50 / 100 / 150 Hz: 55
/ 43 / 28 of 60 with the proposals, 54 / 43 / 29 without; a 5th 59 / 59 / 57
against 59 / 58 / 58; the full amount 60 / 57 / 57 against 60 / 57 / 59) and the
proposals cost 1.2–3
× the time. On a single trace they find more of a weak train (twice as much at
50 Hz), and
Eventfinder has them on. A guide that cannot be read fails the
run rather than being dropped; a trace with no mark says so.

**Responses, failures and a lower bar at a stimulus** (62, op 2.6.0 — Kai:
"with know stimulus we could have a response or not. it make sense to have
lower threshold to qualify but the threshold must be recorded for user to
compare later"; "failure rate would be helpful if it don't complicate the
tools too much ... this release probability belong to event detection tool").
A stimulus has a *response* when a row falls within **`guide_window_ms`**
(10 ms) after stimulus + offset (from up to two frames before); the run note
counts them — "15 stimuli; 14 with a response within 10 ms, 1 without
(failure rate 7 %)" — and the `stim` column carries the per-stimulus detail
(a response is a row anywhere in the search: set a region for one bouton).
Inside that window an onset can qualify at a lower bar, **`guide_criterion`**,
instead of `criterion` (6) — **an option, off by default** (62c, op 2.6.1,
Kai 2026-10-04: "allow lower the bar as an option"; 0 = the same criterion
everywhere), the null control applying the same rule; every row records the
bar it reached in **`threshold`**, and the note says how many rows qualified
below the criterion. Measured (m62g, m62pop over 40 seed
populations): on one trace of Gaussian noise the bar costs the share of the
trace its windows cover and no more — 1000 traces × 10 windows of 14 ms (a
quarter of the trace): a bar of 5 (62's default) at the stimuli 0–2 false events
per population (about 1 in 20 000 windows), a bar of 4 at the stimuli 0–15
(mean 6) where 4 everywhere gave 12–33 (mean 22); a weak second event (0.35 of
the first, 10 ms on) found 15–30 of 60 times against 5–15 at 6 everywhere,
more in every population. On a raster movie with the stimuli and NO release
(25 photons, 60 stimuli) a bar of 5 gave a false response at 6 of 60 stimuli
over the field and 4 of 60 inside a 1 µm region (4: 10 and 7; 6: 0) — the
cost a failure rate read with it carries, which is why the bar is off unless
set (and 5 rather than 4 on a movie when it is). The lower bar is for isolated
weak responses (a release a 25th of a strong one: 49 of 60 movies against 15
in the test's scene); what a weak stimulated TRAIN lost at 2.6.1 (34 of 60 at
a 15th of the amount, 36 with a bar of 4) was lost in the fit and the merge,
not at the bar — see *Weak trains* above.

## Output

**The picture's cursor, the trace and the event selection are one place** *(0.9.81; Kai, 2026-11-13: "when click
cursor on the preview image, we should load the events belong to that roi including the trace for it. when we click
on the event found in the table we should move the cursor to that location and update the trace plot as well")*.
Beside Calculate's table the dialog holds one place — the cursor's pixel on the plane and channel traced, or the
region traced as one — and its three views agree on it:

- **A row picked in the table** puts the picture's cursor on the event's own x, y (its plane, its channel and its
  peak's frame with it) and **the trace is that pixel's**, on the scale nearest the row's width. The row is the
  trace's current band, drawn **from the table's row** — its onset to one decay past its peak — whether or not the
  pixel's own sweep has a candidate there: on a real movie of weak events it often has none (DF0163's
  reconstruction: it has one for 6 rows of 18 and none for 12), because the sweep found the event at another pixel
  and the table lists its refined centre. Where the pixel's sweep does hold it, the template that won on this trace is drawn over it. *(0.9.80
  traced the pixel the row was detected at — for row 11 of that table the far corner of the field, seven pixels
  from the cursor — and searched for it for up to eight seconds; the search is gone.)*
- **A click on the picture** (or the main viewer's cursor moved onto the item) traces that pixel and **selects the
  table's rows that belong there**: they are tinted in the list, counted in the line over it (*"15 of the 18
  event(s) are at the pixel (8, 8): tinted"*), drawn on the trace as bands numbered as the table numbers them, and
  one of them is the selection — the event under the frame shown (the strongest of them), else the row that was
  selected if it is here too, else the strongest here. The cursor stays where it was clicked: a selection the
  place made is not a pick. A pixel no event covers selects nothing and says so.
- **An event belongs to a place when its footprint holds it** — the footprint the table carries for the row (a
  disc of its half-maximum region, an object's shape with the matched method, a region traced as one): the events
  listed at a place are the events *Extract Events* would read there. On DF0163's reconstruction 146 of the 272
  pixels hold no event and the release site's pixels hold up to all 18; by the sweep's reach instead, every pixel
  would hold 13 to 18. A row with no footprint (none written) reaches as far as the sweep's suppression did.
- The rest of the table is still in the picture: **every other event is a strip along the trace's foot**. A strip
  is not a target — a click on the plot shows that frame, as ever; with *Shade: every event* they are bands, and a
  click on one picks its row (the cursor and the trace go to it). The pixel's own candidates that went into no row
  here are grey bands numbered in parentheses; a click on one makes it the current event.
- **only the events here** (the tick under the line over the list) holds the list to the place's rows — **ticked as
  the dialog comes up** *(Kai, 2026-11-13: "have it on by default")*; unticked, every row of the table stays and the
  place's are tinted. Your choice is kept while the dialog is open.
- A row of a **region traced as one** traces that region, and the region's rows are the place's. On a **stack** the
  picture shows every plane until a row sets one: a click then finds the events of any plane there, and the selected
  row's plane becomes the plane traced and shown (a row picked does the same). A long movie, whose scale-space at
  the pixel is not computed, shows the raw pixel with the table's rows on it.
- When Calculate's table arrives and the cursor is on no event of it — not placed yet, or the main viewer's cursor
  on a pixel no event is at — the dialog **goes to the strongest event**: the cursor, the trace and the list on it
  (the list would be empty, which reads as "nothing found"). A cursor that is on an event stays *(0.9.82: until
  then only an unplaced cursor moved)*. A photon item has no picture in the dialog (the trace, its bands and the list still agree).

A sort of the list is not a pick (with nothing selected — a place no event covers — it selects nothing); a click on
the row already selected is one (0.9.80). The main viewer's cursor is not moved. The dialog comes up with room for the trace and the table *(0.9.81: on a 2 880 × 1 800 screen at 100 %
its layout's minimum, 1 581 × 927, was larger than the size it asked for, so it came up at that minimum with the
table a row high)*.

**One output, whichever method: the event table** (op 2.3.0, §3.6 increment
48) — the same columns Eventfinder and PeakDetect write, so PSLocalisation,
PSDiffusion2D, EventInterval, Bin to grid and the dialogs read any of them.
What a method does not measure is blank (NaN), and the note on the result
says which method ran and what its columns mean.

| column | template | correlation |
|---|---|---|
| `x`, `y` | the intensity centroid of the raw excess, sub-pixel (µm) | the \|ΔI\|-weighted centroid of the coherent region |
| `z`, `channel` | the plane and channel | the same |
| `T` | the onset of the fitted template (s) | the first flagged frame |
| `T_peak` | onset + rise·ln(1 + decay/rise) | the last flagged frame (the rise has ended) |
| `amplitude` | the peak height of the fitted template (the fitted scale × the unit template's peak, g_peak) on the raw pixel at the centre | the total rise at the pixel that rose most |
| `F0`, `dF_F0` | the fitted baseline; amplitude / F0 | that pixel's level over the three frames before the onset; amplitude / F0 |
| `height` | = amplitude | = amplitude |
| `area` | the template's integral, (amplitude / g_peak) · decay² / (rise + decay) (counts·s) | Σ (F − F0) over the flagged frames · dt |
| `duration` | the measured half-width (ms) | the flagged span (ms) |
| `sigma` | the scale at which the criterion peaked (µm, an order of magnitude) | the \|ΔI\|-weighted RMS radius of the region (µm) |
| `interval` | time since the previous event at the same **site** — the pixel the centroid lands in — peak to peak (s); blank on the first | the same |
| `criterion` | the smoothed t-statistic | the strongest change over its threshold (1 = just at it) |
| `rise`, `decay` | the template that won (ms) | blank |
| `polarity` | ±1 | the sign of the change |
| `p_false` | from the null control | blank |
| `stim` | with a stimulus guide: the stimulus the row follows (1-based; 0 = before the first) | the same |
| `latency` | with a stimulus guide: ms after that stimulus + `guide_offset_ms` (a row up to two frames before counts as the stimulus's) | the same |
| `threshold` | (62) the criterion this row had to reach: `criterion`, or `guide_criterion` inside a stimulus's window — one value (stored once) unless a guide lowered it for some rows | 1 (the criterion is relative to its threshold) |
| `roi` | the row's **footprint** (141): 1-based in the table's ROIs — a disc at the event's centre; (95) with `roi_mode` trace the region whose mean trace the row came from (its number in the run's `rois`) — such a row is at the region's centroid, `sigma` the region's size, its amplitude, F0 and criterion those of the mean trace | the same; the disc of the region's area |
| `trial`, `trial_item`, `t` | the trial and its item when run through a trial set, else 0; `t` (micro time) 0 | the same |

**The matched method's columns (145, 146).** The shared columns as the template method's,
with these readings: `criterion` the object's peak **z** (noise units), `threshold` the z the
false-discovery rate came to (each polarity's own with `polarity: both`), `p_false` the null's
expected objects at or above the row's z over the forward ones, `sigma` the winning spatial
scale, `x`, `y` the object's z-weighted centroid, `T` its earliest onset. With `kinetics` (the
default) `T`, `T_peak`, `rise`, `decay`, `duration`, `amplitude`, `F0`, `dF_F0` and `area` are
the template fit's on the object's **footprint trace** (the mean of its footprint's pixels) —
blank `fit_t` means nothing was fitted at the bar of 3 and the row kept the kernel's rise, decay
and half-width with the amplitude read on that trace; with `kinetics: false` the kernel's shape
and the raw excess at the strongest pixel. Its own columns: `n_px` (the footprint's pixels),
`area_um2`, `extent_um` (the footprint's box diagonal), `lifetime_ms` (the spread of the
object's onsets across its footprint — a wave's crossing time; blank in `footprints_first`),
`object` (the event object's number in time order: the rows of a resolved train share it; the
onset map's plane) and `fit_t` (the fit's t on the footprint or site trace). With
`footprints_first` the rows are the sites' events through the template detector: `criterion`,
`threshold` and `p_false` are then that detector's (the t on the site's trace, the
`fit_criterion` bar, its reversed-trace null), `fit_t` = `criterion`, and `object` the nearest
event object (0 = none). With `kinetics` a merged pulse's row carries its own peak z as
`criterion`; a propagating object's `T` stays its earliest onset. The row's footprint (`roi`) is the object's pixel set outlined (or the site's).

**A footprint is one region (148).** The pixels at `footprint_fraction` × the object's peak z
are not always one piece: a wave's crest reaches the half-maximum at a different place along
its front, and on Kai's MUnit_1 waves object 1's 199 px at half its peak were pieces of 83,
60 and smaller. Everything that reads a footprint — its outline (the loop of the largest
area), its trace, the review, Extract Events — read one piece while `n_px` said the whole.
So when the pixels at the fraction are several 4-connected pieces, the fraction is lowered
*for that object* to the **saddle**: the highest level at which the object's pixels at or
above it hold every piece in one region; the footprint is that region (the one holding the
peak pixel, its holes filled — a filled hole may hold a pixel that is not the object's),
closed through the object's own strongest pixels rather than a geometric hull: the level
never goes below the object's weakest pixel (every one of them above the objects' floor). On
a wave the pieces are patches scattered across the field, so the joined footprint is a large
part of it (Kai's MUnit_1: 640–2 330 of 4 096 px, the fraction down to 0.02–0.18) and the
kinetics then read the field-wide mean — a lower amplitude than one patch's; Kai accepted
this knowingly (2026-11-01). The row's `T`, `lifetime_ms` and the onset map's zero stay the
asked fraction's pixels' — the join adds no onset, a weak pixel's peak sitting where noise
put it. A spot's footprint is one piece and unchanged; with `footprints_first` the waves'
joined footprints overlap and pool into one site. `n_px`,
`area_um2`, `extent_um`, the onset map's plane, a site and the footprint trace then say the
same pixels; the note says how many footprints were joined and the lowest fraction it came
to (Kai's ruling (b) of 2026-11-01, inclusive: draw a smaller region inside it in the review
if the whole is more than you want).

**Footprints — each event as an ROI (141).** Kai (2026-10-25): *ROIs are made from the
detected events — the end user extracts from them himself if he wants.* So every event's
footprint is written as an ROI with its table: a **disc at its centre**, of the radius of
its **half-maximum region** — the pixels, connected to the centre, whose excess over the
quiet run before the onset (the event's frames' mean minus the baseline's, on the raw data,
as the centroid reads it) is at least half the centre's — and never smaller than its
`sigma` (the template method; the correlation method's disc has its region's area, again
at least its RMS radius); with `roi_mode: trace` the region itself. Each is labelled
`ev <n>`, its note giving the onset, channel, criterion, amplitude and the radius with
what bounded it. The row's `roi` column is its footprint's number. The footprints live on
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
number = at most that. The dialog's *Footprints* row (under *Where and when*) shows it (this finder's footprints are discs — no kind to choose):
"auto (N here)" says the field's count, 0 reads "(none)"; a table made before 0.9.49 and
re-derived without the key runs at auto, not 2 000.

A correlation *region* is the same-sign flagged voxels connected within the
coherence neighbourhood [dx, dy, dt] itself — the detector already judged
those voxels coherent with each other — so a one-frame gap does not split an
event, and two sites the neighbourhood cannot separate are one row (that is
this detector's resolution). A rise and the fall after it are two rows of
opposite polarity. With no frame time one frame counts as 1 s, and the note
says so.

**The maps.** Tick them in the dialog ("After Apply, also make maps") and
[Bin to grid](FIMAS_Manual_BinToGrid.md) makes them onto the source grid,
each event counted at the pixel its centre is nearest to: `<table>_event_count`,
`_first_event` (min of `T`), `_mean_amplitude`, `_mean_interval` — the same
four with the same names under every detector. *Output: map* still gives the
legacy image (`event_count` / `mean_amp` / `mean_sigma` for the template
method; the signed +1 / −1 / 0 XYT map for the correlation method), NaN where
nothing was searched (outside the region, a channel not searched).

**SPC.** A photon-counting item is analysed as its photon counts per pixel
per frame (48); the note says so.

**The dialog** (on the Stage 4 standard frame since increment 135, op 2.9.0 —
as Eventfinder since 134). Three columns of parameters, and beside them **the
picture**:

- **Detector** — *Method* (template | correlation), *Output* (table | the
  legacy map), *Channel* (every channel, or one), *Polarity*, *Candidates* (a
  speed-up of the template sweep, off);
- **Template — the shape** — *Criterion ≥*, *Rise* (the fastest to the
  slowest; *one rise* at 0), *Decay* (min to max), *Bank step*, *Baseline run*
  — Eventfinder's group (`FinderShape`, increment 144): each length with its
  frames beside it, a range's two ends moving each other, the decays to tens of
  seconds; with the correlation method **Neighbourhood
  coherence (1.1.0)** in its place: the neighbourhood ± x, y (px or µm) and t
  (frames), the neighbours agreeing (%), the ΔI threshold, the smallest region;
- **the template bank | the scale-space** — two pages, drawn as you change
  the boxes (§3.6 increment 40): every shape the detector will try in time —
  the flat baseline run, then (1 − e^−t/rise)·e^−t/decay for each decay in the
  bank, shortest (blue) to longest (red), cut where the detector cuts it (three
  decays; a slow rise its peak + 2.5 decays and the guard's samples past that), the minimum
  half-width as an orange band, and what a frame of this movie is worth (*"the
  shortest decay is 2 frame(s)"*; the minimum half-width's frames beside its box,
  since 144); and every spatial scale — the Gaussian of every σ rung with
  one pixel as a grey band, so a scale under half a pixel (it smooths nothing)
  shows at once;
- **Template — the guards** — *Return to baseline* (`max_tail_fraction`),
  *Min half-width* (amber and *ignored* under 3 frames), *Suppress within* (0 =
  each event's own window), *leave-one-out* and *separate overlapping*, the
  weak pulses kept in the fit
  (greyed with the overlap tick off);
- **Spatial scale-space** — *Sigma* (min to max, its two ends moving each
  other, what they come to in pixels under them — *= 0.4 – 2 px*; in µm when
  the boxes are in pixels), *Lengths* — the **µm | px** switch for the sigmas
  and the correlation neighbourhood — with the correlation method it moves into
  that method's group, beside the neighbourhood (on an image with no pixel size
  the sigmas are in pixels and the switch is hidden), *Sigma step*, *Suppress radius*, and
  the *Null control* fraction (off: no `p_false`) — increment 144 put the switch
  beside the lengths it changes (Kai's ruling of 2026-10-24) and the null control
  with the sweep it samples: the guards' column was the tallest, and the dialog
  came up 824 px tall on an 820 px screen;
- **Where and when** — the region, the region as ONE trace (choosing it moves
  the trace below to the region — increment 144, as PeakDetect's; the cursor
  traced then says its candidates are not Apply's rows), the stimulus guide
  (its offset and window with their frames).

The trace's axis and the table's amplitude, F0, height and area are in the
item's own value label and unit (*ΔF/F0 (ratio)* on dF_R's result; *F* and
counts when the item names none — increment 144, the combined test's F1).

The picture is the movie with the ROI tools and the Frame slider; a click on
it puts the cursor there. With `output: map` the picture shows the map after
Calculate.

Along the bottom, **the trace — computed live by the operation's own code**
(`ops/event_find2d.h`):

- *Trace:* **the cursor** — the pixel clicked in the picture or in the main
  viewer (the viewer's cursor bin is greyed: the scale-space *is* the spatial
  smoothing). With the template method the plot is **the pixel's trace
  smoothed at a scale of the bank** — *scale:* where this pixel's criterion
  peaks (the default), or a rung chosen — with **the sweep's candidates
  there** as numbered bands, the current one's template over the trace and its
  numbers under the plot. The table on the right lists **every rung's
  candidates** at the pixel (the `sigma` column says which); a row of another
  rung puts the plot on its scale. With the correlation method the plot is the
  pixel's own trace and the bands are its **flagged runs** (frames flagged
  +1 or −1 within dt of each other). Or **the region (as one trace)** chosen
  under *Where and when* (with *all regions*: the first, said).
- What the cursor shows is what the operation computes at that pixel, to the
  float: every rung's trace is the movie smoothed by the sweep's own blur
  there, its candidates the detector's on it (with the run's shape, guide and
  guards), the flags the operation's mask (`OnePixelThroughTheOpIsTheSweepThere`,
  `CorrelationFlagsAtAPixelAreTheMasks`). They are **candidates, not rows**:
  what Apply writes needs the whole image — the suppression across pixels and
  scales keeps one candidate of a release, and the row's criterion is that
  candidate's, `float` for `float` (on a two-release movie the strongest
  within three pixels of the centre at its onset; a weak row's own candidate
  can sit four or five pixels from its refined centre) — its centre is refined to a fraction of a pixel, its
  width read at the centre, its amplitude re-measured on the raw pixel there
  (a candidate's amplitude is the smoothed trace's — about half a matched
  blob's), and `p_false` comes from the null control over the image (blank on
  a candidate). A correlation row is a region joined across pixels and frames;
  with `min_event_size` on, its per-frame erasure looks at the whole image (the
  note says so). **The region as one trace** is what `roi_mode: trace` writes
  for it, row for row, `p_false` included (the template detector whatever the
  method, as the trace mode runs it) — with *all regions* chosen, the region a
  row of Calculate's names (the first until then), and `p_false` there over
  that region's traces where Apply pools it over every region's (the title
  says so).
- On a stack the trace reads plane z 0, and a row of Calculate's its own
  plane (the title says which).
- A pixel outside the region searched (*the pixels inside*) shows its trace and
  no candidates: the sweep detects nothing there.
- **Click or drag on the plot** to show that frame in the picture; **click a
  band** to make it current; **◀ ▶** step through the table; the wheel and a
  right-drag zoom and pan, **Whole** shows it all. The standard trace tools
  are beside the plot.

To its right **the result**: until Calculate, the candidates at the pixel (or
the region's rows) and what they are; after **Calculate**, every row of the
item (the run's table, its note under it) — a row moves the cursor to the
pixel where the sweep detected the event (its own candidate: its onset,
polarity and criterion, at its centre or ring by ring about it out to six
pixels, on a thread of its own and given up when you click elsewhere — the
refined centre can sit a few pixels away, and the trace then says so), the
picture to its channel and its peak's frame, and the trace to that
candidate's rung, and makes it current; each band then carries **the number of the row it went into** (`#n`:
a row of the table at this onset whose centre is within its reach of the
pixel; `(n)`: none — a candidate the suppression merged into a stronger one
elsewhere, or one Apply refused). A parameter changed after Calculate puts
the live table back. **Click a column heading to sort the list**, **#** for
the saved order. Under the table, what the run says about itself and what
Apply writes, and the maps to make after Apply (event count, first event,
mean amplitude, mean interval). **Apply** saves the table of the whole item
(on a trial set: one per trial, and the button says so); re-opened from it
(Alt+double-click) the dialog re-tunes that table in place.

**The scale-space at a pixel runs on a thread of its own.** It is the fit as a
sum at every rung: on Kai's DF0086 line scan reconstructed into a 20 × 22 ×
2 900 movie (1 ms frames) it took 0.5–2 s a pixel at the defaults in the
sandbox, 16 ms with *separate overlapping* off. The dialog stays live: the plot
keeps the last pixel until the new one is there, the trace's title says it is
computing, and a cursor that moved on meanwhile is computed next (the pixel in
between is skipped). A pixel that took under 60 ms is computed at once. A row
of Calculate's table looks for its own candidate the same way. A long movie —
more than 120 000 frame × scale samples at the pixel (24 000 frames with the
default 5 rungs), or whose widest kernel reads more than 2 × 10⁷ samples about
the pixel over the frames (a 1 µm σ on 0.05 µm pixels reads 121 × 121 a frame)
— waits for **Calculate**: until then the plot shows the pixel's raw trace. The region's trace (a region read as ONE trace) is computed
at once, and waits for **Calculate** past 20 000 frames or once frames × templates pass 160 000, as Eventfinder's.

**Parameters — the temporal shape** (shared with Eventfinder):

- **Criterion ≥** — the minimum t-statistic to report. Measured on real
  recordings: 5 is permissive, 6 is where about a third of detections were
  real, 7 is strict. Read it with `p_false`, not on its own.
- **Rise** — the transient's 10–90 % rise; the fluorophore decides it. Under a
  frame it is a step.
- **Decay** (min to max) **/ Bank step** — the decays tried: min, min×step, …
  up to max (max itself always included). Both bounds are **soft**: they bound
  which shapes are *tried*, not which events get through — a short template
  fits the leading edge of a long event. What excludes drift is the criterion
  falling away (3× slower still comes through at a much lower criterion, 20×
  not at all) and **Return to baseline**.
- **Baseline run** — the quiet run fitted before each candidate; its fitted
  level *is* F0, so bleaching and drift need no correction.
- **Polarity** — positive (a sensor), negative (a mini), both.
- **Return to baseline** (`max_tail_fraction`) — refuse a candidate that has not come back to
  baseline by the end of its own window (as a fraction of the amplitude). This
  is the drift guard. 0 = off.
- **Min half-width** (`min_duration_ms`) — refuse events whose measured half-width (the
  time the excess stays above half the amplitude) is shorter. Only applied
  when it is worth at least three frames — the picture's note says when it is
  ignored. 0 = off.
- **Suppress within** — two events closer than this are one; 0 (the default)
  = each event's *own* window, 1.5 × (rise + decay) of the template that
  matched it, by which time its excess is under a quarter of the peak. Set it
  when you know the stimulus interval (50 ms for a 10 Hz train). Before 40b, 0
  meant twice the max decay — which swallowed a 10 Hz train to one row per
  trial as soon as the max decay was raised to 200 ms for iGlu (decays
  32–64 ms).
- **Leave-one-out** — the single largest sample is ignored when *deciding*, so
  one bright frame cannot carry an event (measured: 157 false detections
  became 1). Switch off for oversampled electrophysiology.
- **Candidates** (48) — off by default. Fit only within a template's rise of a
  prominent peak of the smoothed trace. Measured lossy on the 1-D detector
  (at 2σ the recall of 3.3σ events fell from 29 % to 26 %) and it saves less
  than the always-on plain-fit prescreen (2.5×, identical rows) already does;
  see the Eventfinder manual.

**Parameters — the spatial scale-space:**

- **Sigma** (min to max) **/ Sigma step** (a ratio) — the scales tried, in
  µm (needs a calibrated pixel; refused otherwise) or pixels: the dialog's
  **Lengths: µm | px** switch (0.2.188; in the Detector box from 135, under the
  sigmas since 144) sets
  `sigma_unit` and converts the two sigmas. On an image with no pixel size the
  sigmas are pixels and the switch is hidden (135; the dialog used to keep µm
  there and every template run was refused). Set min at or below your PSF; max
  is what excludes whole-field brightening.
- **Suppress radius** — how far an accepted event silences its neighbours, as
  a multiple of its own smoothed skirt (1 = exactly that; measured right, a
  fixed 2σ turned one blob into seven rows).
- **Null control** (in the scale-space group since 144) — the fraction of positions the
  time-reversed control runs at (it estimates a distribution, so a sample is
  enough; since 2.10.0 it is compared with the forward run's candidates at the
  same positions, merged the same way). 0 = not run: `p_false` is blank on every
  row of the sweep and the note says the control was not run (2.9.0; it read 0
  before — "certainly real" on every row). The region as one trace runs its own
  control on the regions' traces whatever this is.

**Correlation (1.1.0) parameters.** Neighbourhood (dx, dy, dt), the percentage
of neighbours that must agree, the ΔI threshold (as a fraction of the pixel's
temporal mean), and the minimum connected size (8-neighbour, per frame).

**Tips.** Look at the pictures before Calculate: a bank whose shortest decay
is one frame, or a scale under half a pixel, is doing nothing. Move the cursor
onto a release and watch its candidates as you change the criterion and the
bank: the scale where they peak is the width the sweep will read there. Sort the table by
criterion and read `p_false`; a row at p_false ≈ 1 is as likely noise. The
`sigma` column is an order of magnitude, not a fit — run PS Localisation on the
table for the width and a position 10× more precise. On a spiral or other
sparse scan, reconstruct first (ScanReconstruct, source *pattern*) and tune its
pixel size to the spiral, see the PS Localisation manual's tips.

<!-- examples:begin Eventfinder2D -->
## Worked examples on the template data kit: Eventfinder2D

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f04_events.fimas`, item `event_movie`** (release-like events at known times and sites: a 32 x 32 x 600 movie and a single-pixel trace (five isolated events, then a train of five at 20 Hz))

```json
{"criterion":12}
```

the movie: ten events with their sites (um) and onsets (s). It returns: the number of rows = 10; the first value of the column `T` = 0.25 (within 0.008); the max of the column `x` = 4.8 (within 0.2).

**`f04_events.fimas`, item `event_movie`** (release-like events at known times and sites: a 32 x 32 x 600 movie and a single-pixel trace (five isolated events, then a train of five at 20 Hz))

```json
{"method":"matched"}
```

the matched method (145): the same ten as event objects at a false-discovery rate of 0.05, the train of five resolved pulse by pulse, in a fraction of the time; each row's footprint the pixels it covered. It returns: the number of rows = 10; the first value of the column `T` = 0.25 (within 0.008); the max of the column `x` = 4.8 (within 0.2); the median of the column `n_px` = 55 (within 12).

**`f04_events.fimas`, item `event_movie`** (release-like events at known times and sites: a 32 x 32 x 600 movie and a single-pixel trace (five isolated events, then a train of five at 20 Hz))

A chain, each step on the first output of the one before:

1. `Eventfinder2D` `{"criterion":12}`
2. `EventExtract` `{"pre_ms":20}`

then EventExtract (142, 150): every event of the table read on the movie over its own footprint (the finder's disc) - two tables, one row per event with F0, dF/F0, the kinetics, the fit and the localisation as columns, and one row per event and sample (its trace). pre_ms 20 ms, shorter than the train's 50 ms gaps, so each pulse's F0 is the frames just before it (the automatic 10 frames reach the previous pulse's peak and read the last two pulses as weak); dF/F0 on the disc's mean is about half the strongest pixel's; the train's fits are cut at the next pulse. It returns: the number of items it gives = 2; the number of rows = 10; the max of the column `weak` = 0; the median of the column `peak` = 0.45 (within 0.15); the sum of the column `localised` = 9 (within 1); the max of the column `decay` = 44 (within 6).

<!-- examples:end Eventfinder2D -->










<!-- parameters:begin Eventfinder2D -->
## Parameter reference: Eventfinder2D 2.20.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bank_step` | number | `2.0` |  | Ratio between successive decays in the template bank (2 = 4,8,16,32…). Smaller = finer decay resolution, proportionally slower. |
| `baseline_ms` | number | `20.0` |  | Quiet run fitted before each candidate. Its fitted level IS the local baseline (F0), so bleaching and drift need no correction. |
| `baseline_window_ms` | number | `0` |  | matched method: the window of each pixel's running baseline (the noise's centre: the mean of the samples within 3 noise sd of the block's median), ms. 0 = auto: 20 x the longest decay, at most a quarter of the recording, at least 1 s; a window longer than the recording is one baseline for the whole trace. Short enough to follow a drift, long compared with the events: a slow transient inside the window (a recording settling at its start) is an object. |
| `candidates` | number | `0.0` |  | OPTIONAL speed-up, off by default (0): fit the templates only where the trace has a local maximum of at least this many sigma of prominence (the noise sigma of PeakDetect). Measured (48): 2 sigma candidates cut the recall of 3.3-sigma events from 29 to 26 % and 3 sigma to 21 %, because the template integrates over its window and finds events whose peak barely stands out of the noise; the exact prescreen that is always on already halves the time. Use it only on long, clean traces whose events are large. |
| `channels` | array of integer | `[]` |  | which channels of the movie to search (0-based); empty = every channel. A release sensor beside a morphology channel: search the sensor's (a red calcium dye's transients in the bouton are events too, and they are not releases) |
| `criterion` | number | `6.0` |  | Minimum criterion (scale / its standard error) to report. Measured on real data: 5 is permissive, 6 is where about a third of detections were real, 7 is strict. |
| `delta_dim` | array of integer | `[3,3,2]` |  | correlation method: neighbourhood half-extents [dx,dy,dt] |
| `fdr` | number | `0.05` |  | matched method: the false-discovery rate the threshold is set at - a rate of EVENTS: the smallest z at which the null's objects at or above it (the same filter and join on the sign-flipped data; polarity both runs each polarity on its own null) are at most this fraction of the forward objects there. 0 = a fixed z instead, `criterion`. The note says the z the rate came to, the null's strongest object and its tail (an exponential fitted to its top objects - the top tenth, at least 10, at most half: beyond them the tail, not the count, sets the bar - a lone strong null object does not; under 20 null objects the note says the bar rests on few). |
| `fit_criterion` | number | `6` |  | matched method, stage 3: the template fit's bar (a t on the footprint or site trace) for a pulse the suppression merged into an object to earn its own row (kinetics), and the sites' trace detector's criterion (footprints_first). The object's own event is measured at a t of 3 whatever this is. `criterion` stays the fixed z of fdr 0. |
| `footprint_fraction` | number | `0.5` |  | matched method: an object's footprint (its ROI, n_px, area_um2, extent_um) is the pixels whose peak z is at least this fraction of the object's peak - 0.5 = its half-maximum region, as the template method's disc - as ONE region: pixels in several pieces (a wave's crest) are joined through the object's own pixels, the fraction lowered for that object to where they meet, holes filled (the note says; T and the lifetime stay the asked fraction's). 0 = every pixel above the threshold (a strong event's skirt reaches far at a large scale). The join and the suppression use every pixel either way. |
| `footprints_first` | boolean | `false` |  | matched method, sites first: the event objects' footprints that share a pixel are one SITE (a bouton or cell that fires repeatedly), and each site's mean trace over the whole recording is searched as ONE trace by the template detector (the region-as-one-trace road: criterion, p_false with its null the trace reversed) - one row per event found there, the site's footprint, `object` the event object nearest in onset (0 = an event the pooled trace found that no object did). Pooling a site's pixels finds the weaker events the objects' rate did not admit; not for waves. Off: one row per object (or per fitted event with kinetics). |
| `guide_channel` | integer | `0` |  | The guide trace's channel (0-based). |
| `guide_criterion` | number | `0.0` |  | An OPTION, off by default (Kai, 62c: 'allow lower the bar as an option'): 0 = the same criterion everywhere; set it below `criterion` and an onset inside a stimulus's window qualifies at it instead (Kai, 62: 'with known stimulus we could have a response or not. it make sense to have lower threshold to qualify but the threshold must be recorded'). At a known time the search is a few onsets, not every onset of the trace, so the bar costs the share of the trace the windows cover and no more on one trace (40 seed populations of 1000 noise traces x 10 windows: a bar of 4 inside them 0-15 false events against 12-33 for 4 everywhere, 5 inside them 0-2) - but on a movie the scale-space holds many trials in every window: with the stimuli and NO release (raster, 25 photons, 60 stimuli) a bar of 5 gave a false response at 6 of 60 stimuli over the whole field and 4 of 60 inside a 1 um region (a bar of 4: 10 and 7; the run's own criterion 6: 0). Every row records the bar it reached in `threshold`, and the run note says how many rows qualified below the criterion. At or above `criterion` = the same criterion everywhere. |
| `guide_item` | integer | `-1` |  | An item giving the STIMULUS times (-1 = none): an event table (its rows' T - e.g. PeakDetect or Eventfinder run on an electrophysiology trace), or an item with a time axis (an electrophysiology / trigger trace: its marks where it crosses guide_level). Its time axis must be the movie's (the same clock). A trial set, or an item in one, gives the movie's own trial's member. The rows get `stim` (the latest stimulus, 1-based; 0 = before the first) and `latency` (ms after that stimulus + guide_offset_ms). |
| `guide_level` | number | `0.5` |  | A stimulus mark on the guide trace: where it crosses this fraction of the way from its median to its extreme (0.5 = half way: a TTL's edge, an artefact's front). Marks must stand 8 x the trace's noise above its median. |
| `guide_offset_ms` | number | `0.0` |  | The delay from a stimulus mark to the release (ms): 0 when the stimulus is synchronous with the recording; set it when there is a delay (e.g. 10-50 ms). The run note reports where the rows' latencies after the stimuli peak. |
| `guide_polarity` | string | `"positive"` | `positive`, `negative`, `both` | Which way the guide trace's stimulus marks go (a TTL rises; an artefact may fall). |
| `guide_propose` | boolean | `false` |  | With a guide and `overlapping`: every stimulus + offset is PROPOSED to each trace's joint fit, beside the onsets the trace proposes itself - measured and judged like any other (it lowers no criterion). A weak pulse is proposed by the fit only when its deconvolved rise clears 3 sigma, and a train with two of five pulses proposed is fitted by one long template. On one trace (5 pulses, Poisson on 25, amplitude 40, 1000 pulses): 20 / 50 / 100 / 150 Hz 674 / 147 / 337 / 335 -> 722 / 294 / 404 / 386 found, no event more on 2000 traces of noise with five proposals each - ON by default in Eventfinder. On a movie's scale-space the pulses are found on one trace or another without it (raster, 25 photons, 60 pulses at a 15th of the amount, 50 / 100 / 150 Hz: 55 / 43 / 28 with, 54 / 43 / 29 without) for 1.2-3 x the time - OFF by default in Eventfinder2D. |
| `guide_window_ms` | number | `10.0` |  | How long after stimulus + offset a row counts as that stimulus's RESPONSE (ms; from up to two frames before, since an onset is a frame's start): the run note counts the stimuli with and without one (the failure rate), and guide_criterion applies inside it. |
| `join_frames` | integer | `-1` |  | matched method: peaks at 4-adjacent pixels within this many frames of one another are ONE object (a wave's front marches a pixel in about its rise). -1 = auto: the slowest rise of the bank in frames, at least 1. |
| `kinetics` | boolean | `true` |  | matched method: the template fit on each event object's footprint trace (the mean of its footprint's pixels) over the object's window - its onsets and the peaks merged into it, a template before and two after. Where the fit finds an event (a t of 3 on the trace at the object's peak or onset, `fit_t`), the row's T, T_peak, rise, decay, duration, amplitude, F0, dF/F0 and area are the fit's, and a pulse the suppression merged into a stronger one (on its tail) that the fit finds at `fit_criterion` becomes its own row with its own peak z as criterion, the rows sharing `object`; an object with nothing fitted at its own peak or onset keeps the kernel's shape for its own event (fit_t blank) - beside the merged pulses that did fit (148). Off: 145's row per object - the kernel's rise, decay and half-width, the raw excess at the strongest pixel. Not run with footprints_first (the fit is the detection there). |
| `leave_one_out` | boolean | `true` |  | Ignore the single largest sample when DECIDING, so one bright frame cannot carry an event. Essential for photon-counting movies (measured: 157 false detections became 1); switch off for oversampled electrophysiology. |
| `max_decay_ms` | number | `48.0` |  | MAXIMUM decay time (ms) — the longest SHAPE looked for. A SOFT bound, measured: an event 3x slower still comes through (criterion 15 where a matched one scored 39), 6x at 8, 20x not at all. What the criterion falling away does not cover, max_tail_fraction does. |
| `max_event_rois` | integer | `-1` |  | Each event's footprint is written with the table as an ROI (a disc at a release, the pixel of a per-pixel event - or the pixels it covers at once, `footprint` - on a line scan the x interval its event covers, the region of a region traced as one; none on a single trace) and the viewer shows them on the searched item as one group; the row's roi column names it. Up to this many footprints; more than this and none are written (the note says why). -1 = auto: one per pixel of the item's field (x by y; a line scan its length), at most 20000; 0 = none |
| `max_rise_ms` | number | `0.0` |  | The SLOWEST rise tried (ms; 144): the bank tries rises from rise_ms to this by bank_step, as it does the decays, so one run can match a fast sensor's rise and a burst's or a wave's (hundreds of ms to seconds). A rise slower than a decay is not tried with that decay (the shape is then the decay's own bump). 0 (or at most rise_ms) = one rise, rise_ms - the bank before 144. Each rise adds a sweep: the time grows with the number of templates. The null control runs the same bank on the data reversed, where slow-rise templates also match REAL events played backwards (a decay reads as a slow rise): with a range, p_false and the note's share explainable by noise read high on event-rich data. |
| `max_sigma` | number | `1.0` |  | Largest spatial scale to try. This is what excludes whole-field brightening: a scale-space that stops at 1 um cannot match a 20 um drift. |
| `max_tail_fraction` | number | `0.25` |  | Refuse a candidate that has NOT come back to baseline by the end of its own template window, as a fraction of the fitted amplitude. This is what excludes drift and swelling — max_decay_ms does NOT, contrary to what this parameter used to claim: a short template fits the leading edge of a long event perfectly well. Measured under a 4-48 ms bank: real events are untouched (including one riding a +250 drift), an event 10x slower than the bound is refused, and 3x-6x still come through at much lower criteria. 0 = off, which is what reproduces runs made before this existed. |
| `method` | string | `"template"` | `template`, `correlation`, `matched` | template = the scaled-template detector over a Gaussian spatial scale-space (the source width in the sigma column, a null-control p_false); correlation = the original 1.1.0 XYT neighbourhood-coherence detector (cheap, needs no time base; one row per coherent region of the signed change map); matched (145) = two-stage detection: every pixel's trace referred to its own baseline and noise, filtered in space (the sigma bank) and time (the template bank as matched kernels) into a z volume, the peaks thresholded at a false-discovery rate (fdr) against the same filter's null, joined into EVENT OBJECTS - a spot or a whole wave is one row, its footprint the pixels it covered. All three write THE event table. Left unset, template is used EXCEPT when a correlation-only parameter (delta_dim, percent_neighbour, threshold, min_event_size) is present, so a stored session or batch file written against 1.1.0 keeps running the method it did. |
| `min_decay_ms` | number | `4.0` |  | MINIMUM decay time (ms) — the shortest event that will be accepted. Below this a one- or two-frame blip is noise, not a release. |
| `min_duration_ms` | number | `5.0` |  | MINIMUM event duration (ms), measured on the data as the half-width: the time the excess stays at or above half the fitted amplitude. Refuses transients too brief to be real - Kai's requirement, and the short end nothing guarded before: min_decay_ms is NOT a minimum, for the same reason max_decay_ms is not a maximum (it bounds which shapes are TRIED, and the shortest template fits the leading edge of anything faster than itself). Quantised to the frame time, so the real bound is ceil(min_duration_ms / frame time) samples; a value below one frame cannot discriminate and the note says so. 0 = off, which reproduces runs made before this existed. The measured value is the table's `duration` column. |
| `min_event_size` | integer | `0` |  | correlation method: drop events whose connected (8-neighbour, per frame) region is smaller than this many pixels (0 = off) |
| `min_px` | integer | `1` |  | matched method: an object whose footprint has fewer pixels than this is dropped (1 = every object; 2-3 removes single-pixel specks on a movie whose events are wider than a pixel) |
| `min_sigma` | number | `0.2` |  | Smallest spatial scale to try. A source narrower than this is still found, but at the wrong scale, so set it at or below your PSF. |
| `null_fraction` | number | `0.25` |  | Fraction of positions at which the time-reversed NULL CONTROL is run. The control estimates a distribution, which converges from a sample, so running it everywhere doubles the cost of the operation for no extra information; p_false is the control's rate on that sample (the forward candidates at the same positions, merged the same way). 1 = everywhere (slowest); 0 = skip it: p_false is blank (NaN) on every row of the sweep and the note says the control was not run. roi_mode trace runs its own control on the regions' traces whatever this is. |
| `onset_map` | boolean | `false` |  | matched method: also write `<item>_onsets` under the same step - an image of the field with one plane per event object (named by the table's `object` number; the first 1000 by time), each footprint pixel's onset in ms after the object's T, NaN elsewhere: a wave's propagation across its footprint. A spot's plane is a patch of about 0. |
| `output` | string | `"table"` | `table`, `map` | table (default) = one row per event - THE event table every consumer reads, the same columns from either method; the count / first-event / mean-amplitude / mean-interval maps are BinToGrid on it. map = the legacy image: the per-pixel event_count / mean_amp / mean_sigma stack (template) or the signed XYT change map (correlation); NaN where nothing was searched (outside `rois`, a channel not in `channels`). |
| `overlap_keep` | number | `0.5` |  | With `overlapping`: an event of a trace's joint fit that fails the criterion but still reaches this fraction of it STAYS IN THE MODEL while its neighbours are judged (it is not reported), and - Eventfinder2D - a trace that resolved a stretch into several events replaces a stronger candidate whose trace saw it as one. A weak train's pulses each sit near the criterion: removing the weakest left its transient in its neighbours' baselines, they failed next, and the train collapsed to one event on the longest template. Measured on one trace (5 pulses, Poisson on 25, amplitude 40, 1000 pulses): 50 Hz 58 -> 147 found, 20 Hz 644 -> 674; a strong train at 150 Hz 167 -> 193 of 200; nothing more on 2000 traces of noise. On raster movies (25 photons, 60 pulses): a 15th of the amount at 50 / 100 / 150 Hz 50 / 34 / 18 -> 54 / 43 / 29, a 5th at 100 / 150 Hz 53 / 49 -> 58 / 58, no scene with more false rows. 1 (or more) = remove every failing event, the finders before 63. |
| `overlapping` | boolean | `true` |  | Separate events whose transients OVERLAP - a stimulated train's pulses, a spontaneous close pair: each trace is fitted as a SUM of transients (the sweep's events and every rise of the trace deconvolved by the longest decay proposed, one template per cluster, each event measured with its neighbours' transients removed, kept by the same criterion, tail and duration rules). Without it the template's flat baseline holds the event before it and the suppression window swallows a second event closer than 1.5 x (rise + decay). Measured on spontaneous raster movies (25 photons, 4 seeds): a second release 10-50 ms after the first at the same site found 24 of 24 (the sweep alone 0-1 of 24 below 50 ms), no more false rows on a movie with no release (22 and 22) nor on isolated releases (5 and 5), in 1.1-1.9 x the time. false = the sweep alone (runs before 61). |
| `percent_neighbour` | number | `25` |  | correlation method: min percent of neighbours that must share the sign of the change |
| `polarity` | string | `"positive"` | `positive`, `negative`, `both` | positive = a rising transient (a sensor); negative = a downward event (an electrophysiology mini); both = either. |
| `rise_ms` | number | `1.0` |  | Rise time of the transient (ms; its time constant: 1 - e^(-t/rise), the 10-90 % rise is 2.2 x it) - the FASTEST rise tried, and the only one while max_rise_ms is 0. The fluorophore decides this: a fast sensor rises within a frame, a slow dye over several. 0 = a step. |
| `roi_mode` | string | `"pixels"` | `pixels`, `trace` | What a region in `rois` means. pixels (default) = the search is restricted to the pixels inside, each pixel (Eventfinder) or the scale-space at each pixel (Eventfinder2D) its own trace. trace = EACH region is ONE trace - its mean over its pixels, frame by frame - detected once with the template detector (the same shape parameters); every event is one row at the region's centroid, sigma = the region's size as a width (the sigma of a uniform disc of its area), `roi` = the region (1-based). For a cell, a bouton or a spine drawn as a region: one event per transient of the region, not a row per pixel. Needs at least one region on the x-y image. |
| `rois` | array | `[]` |  | Optional region ROI(s) on the XY plane: events are searched only at the pixels inside, and a row whose refined centre falls outside is dropped - the noisy background outside never reaches the table. The smoothing still sees the whole frame, so an event inside the region is found exactly as without it; the null control (p_false) is run over the same pixels. With roi_mode trace, each region is one trace instead. Empty = the whole image. |
| `sigma_step` | number | `1.4` |  | Ratio between successive scales (1.4 = 0.2, 0.28, 0.39...). Scale-space is multiplicative, so this is a ratio and not a step. |
| `sigma_unit` | string | `"um"` | `um`, `pixel` | Units of min_sigma/max_sigma. um needs a calibrated pixel size; pixel is the honest fallback for an uncalibrated image. |
| `suppress_ms` | number | `0.0` |  | Two events closer than this are one event. 0 = each event's OWN window, 1.5 x (rise + decay) of the template that matched it (at least one frame; its excess is then under a quarter of the peak): a candidate on an event's tail is not a second event, a real one further on is. Set it when you know the stimulus interval (e.g. 50 ms for a 10 Hz train). Before 40b, 0 meant twice max_decay_ms — which swallowed a 10 Hz train to one row per trial as soon as max_decay_ms was raised to 200 for a slow indicator. |
| `suppress_radius` | number | `1.0` |  | Scales how far an accepted event suppresses its neighbours. 1 = exactly as far as its own smoothed skirt could still clear the criterion, which is computed from the event's own strength and width — measured to be the right rule (a fixed 2-sigma radius turned one planted blob into seven rows). Lower it only for sources packed closer than the optics can separate. |
| `threshold` | number | `0.1` |  | correlation method: min \|delta\| as a fraction of the per-pixel temporal mean |
<!-- parameters:end Eventfinder2D -->

<!-- speed:begin Eventfinder2D -->
## Speed and threads

**Uses the threads for part of its work** — every pixel's template sweep is its own, and the pixels are shared among the threads; the smoothing of the frames at each scale runs on one core, and so do the correlation method and the region-trace mode. The matched method: the pixels' baselines, noise and FFT correlations are shared among the threads (the frames' blur at each scale too); the join, the suppression, the rate and the kinetics' fits (object by object) run on one core.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: template detection on every pixel of a 256 × 256 × 100 movie: 12.5 s on one thread, 3.03 s on 14 (4.1×). On a workstation with 16 cores (32 hardware threads): 12.1 s on one thread, 1.89 s on 32 (6.4×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Eventfinder2D -->

## Design & implementation

*(0.9.81 (with increment 154j; the dialog — the operation is unchanged; Kai's ruling of 2026-11-13: the picture's cursor, the trace and the event selection are one place): beside Calculate's table the trace is the cursor's pixel (the search for a row's detection pixel, its rings and its time budget are gone: `find_`, `found_`), the table's rows at the place are its bands — each from its row, the pixel's own candidate giving the model where it has one (`show_place_events`, `PlaceEvents` in `finder_template_view`), the rest of the table strips at the foot (picked only as bands, with *Shade: every event*), the pixel's own candidates that are no row grey; the place's state and rule are `FinderPlace` (`finder_template_view`), shared with Eventfinder's dialog; a click on the picture (the place moved by the user) tints the place's rows in the list and selects one quietly (`EventTableView::set_place_rows`, `select_quietly`, the tick *only the events here*); which rows belong to a place is `ops::evplace::rows_at` (`ops/event_place.h`, core, tested in `test_event_footprints`: by the row's footprint as `evx::footprint_pixels` reads it, by its centre's pixel, or — no footprint — by the sweep's reach); a row's plane is shown (`AnalyserPane::show_z_plane`); the first size is never the layout's bare minimum (`finder_first_size`). Measured on DF0163's reconstruction (16 × 17 px, 3 449 frames, 18 rows; the cell `ev154j`): a row picked — the crosshair, the trace's pixel, the current band and the table's selection the row's for 18 of 18 (0.9.80: the trace on the detection pixel), the slowest pick 0.4 s (0.9.80: up to 8 s); a click at a row's centre with the frame on its peak selects that row for 18 of 18 and moves no cursor; the pixel's own sweep holds the row's event at its centre for 6 of 18. 0.9.80 (with increment 154i; the dialog — the operation is unchanged; Kai's ruling of 2026-11-12): the pane's crosshair stays on the picked row's own x, y — the pixel job no longer moves it to the detection pixel, where the trace still goes, and the line under the trace names both; the job's search reaches twelve rings and stops on a time budget of eight seconds (six rings missed row 11 of DF0163's reconstruction, detected seven pixels from its centre), and says so when it finds nothing; a click on the row already selected is a pick (`EventTableView`'s event filter). Measured on DF0163's reconstruction (16 × 17 px, 3 449 frames, 18 rows): the crosshair on the row's centre pixel for 18 of 18 (3 on 0.9.79), the trace's current event the row's for 18 (17). 0.9.79 (with increment 154h; the dialog — the operation is unchanged; Kai, 2026-11-12): a row picked in the result table puts the pane's crosshair on the event (`OpDialogBase::show_trace_cursor` on the trace cursor `select_row` sets; again where the pixel job finds the row a pixel away); hardened 2026-06-05; fine pass — min event size 2026-06-08; 2.0.0 the
scale-space detector, increment 38; 2.3.0 one output, §3.6 increment 48,
2026-09-25; 2.5.0 overlapping events, the region, the stimulus guide, §3.6
increment 61, 2026-10-01; 2.6.0 responses and failures, a lower bar at a
stimulus recorded per row, §3.6 increment 62, 2026-10-01; 2.6.1 the lower
bar an option, off by default, 62c, 2026-10-04; 2.9.0 the findings of the
documentation audit, the dialog on the Stage 4 frame with the scale-space at
the cursor computed live through the operation, Stage 4 increment 135,
2026-10-25; 2.10.0 the null control calibrated — compared on its own sample,
the data reversed — Stage 4 increment 138, 2026-10-25; 2.11.0 every event's
footprint written with the table as an ROI, Stage 4 increment 141, 2026-10-26; 2.12.0 the
rise as a range, the table in the item's own unit, the dialog on Eventfinder's shape group,
Stage 4 increment 144, 2026-10-28; 2.13.0 `max_event_rois` auto with the field, the region list's footprint groups, Stage 4 increment 144b, 2026-10-28; 2.14.0 the matched method — two-stage detection, the event plan's E2 — Stage 4 increment 145, 2026-10-29; 2.15.0 the matched method's stage 3 — the kinetics, the onset map, sites first — Stage 4 increment 146, 2026-10-29; 2.16.0 a matched object's footprint one region, the pieces joined at the saddle, Stage 4 increment 148, 2026-11-01; 2.17.1 (149b) — a guide trace's median, noise and extremes read its measured samples (a missing sample had no order for `nth_element` / `minmax_element`); 2.18.0 the matched method's stage 2 the same on every build — the suppression's candidates in a total order — and the null's tail on at least 10 objects, Stage 4 increment 151 (the exit), 2026-11-09; 2.19.0 stage 2 a function of the data alone — the join's unions strongest link first, the sharing on the stronger object's own pixels; the same movie mirrored gives the mirrored objects — increment 152, 2026-11-09; 2.20.0 the sharing on the stronger object's own pixels and their 4-neighbours — a one-pixel fragment beside an event is the event's — increment 152b, 2026-11-09; FIMAS 0.9.124 (162g-c), the operation unchanged: the "N sample(s) of the item missing" sentence counts the missing samples of a view child (a reversible step's new item) too — it counted none — `ViewChildren.TheFindersCountAViewsMissingSamples`)*

**152b (2026-11-09, op 2.20.0): the suppression's touch dilated by one (Kai's go on 152's open point).** The
own-pixels rule of 2.19.0 merged less than the chain had, and what it left were 1–2-pixel rows beside large ones: the
join refuses a fragment whose pixel fired twice within `join_frames`, the fragment touches the event's skirt object but
not the event's own pixels, so it stood — two of DF0163's reconstruction's fifteen rows (0.070 s, z 63.6, 1 px, 0.74 µm
and 4 ms from the 35-px object at 0.066 s; 0.182 s, z 43.3, 2 px, 0.29 µm and 16 ms from the 44-px object at 0.166 s).
`suppress_within_span` now reads "shares a pixel" on the stronger object's own pixels **and their 4-neighbours** — the set
dilated once, before any merge, so it still never grows with a merge (no chain) and is still a function of the data alone
(the dilation is symmetric under a mirror; 4-connected as the join is, so a diagonal neighbour is as far as the join read
it). The rule's scope is wider than its motivating case: **any weaker object whose pixels abut the stronger one's without
overlap, within the time gates** (the half-width, or the envelope within the longest kernel), is the stronger one's — a
fragment the join refused, or a neighbour it did not reach. Measured: the reconstruction **13 rows at the same bar 30.79**
(the two fragments absorbed; the 13 others identical to the value but `object` / `roi` renumbered, `interval` on the row
whose site's previous event was a fragment, and `p_false`); the mirror test 13 / 13, every T, `n_px` and z identical;
**the null's objects merge the same way, so every matched table's null count and `p_false` move** (the reconstruction's
null 238 → 159 objects; the bar stands where the weakest kept row's own z is, 30.79 here; where the FDR's step falls
between rows it can move — a seeded scene 6.93 → 7.86); Kai's MUnit_1 items keep their rows and bars (**7 at 487, 5 at
139**), the null 24 → 18 (the note's small-null warning appears) and 46 → 30, `p_false` with it, and one resolved pulse's
`criterion` 78 → 56 (its merged peak is another object's now); the kit's train 10 of 10 to the value (the null 575 → 427);
a seeded 128² × 1000 scene of 300 transients (the fast bank, fdr 0.05) **320 rows with 62 matching no event and 259 found
→ 292 with 35 false and 260 found** (152's session measured 85 of 309 → 69 of 292 on its own scene). The suppression
test's geometry moves two pixels off (C shares a pixel with B only and is two pixels from A — not merged; a one-pixel
fragment beside A's edge, and below it — merged; two pixels off, or on the diagonal — not; with B in the field a G that B
holds two pixels off stays: the set does not grow; at the field's edge an object in the last column and a fragment in the
next row's first column — adjacent in index, not in the field — are not merged). The test fails on 2.19.0's engine, and on
a chained or an 8-connected variant; the version pin.

**152 (2026-11-09, op 2.19.0): stage 2 a function of the data alone (Kai's ruling on 151's §3).** Two changes in
`math/detect/matched_filter.cpp`, measured in 151 as V8 and shipped unchanged. (1) `join_peaks` gathers every pair of
4-adjacent peaks within `join_frames` of the same sign as a link and tries the unions in order of the weaker peak's z
(the strongest links first; ties by the stronger's z, then the nearer in time, then the peaks' indices): the
one-peak-per-pixel refusal then falls the same way whatever order the pixels come in — in pixel order it gave 129 /
129 / 134 objects on DF0163's reconstruction as is / mirrored in x / in y with the suppression off, and 59 / 66 / 103
on MUnit_1's current chain. (2) `suppress_within_span` reads "shares a pixel" on the stronger object's OWN pixels,
before any merge: a merge no longer extends them, so the set merged into an object is the candidates that touch it,
whatever order they are met in. Together the three runs of a movie (as is, in x, in y) give the mirrored objects, to
the z volume's float noise (stage 1's sums run the other way, max |Δz| 9e-5 on MUnit_1; two links within that of each
other can swap, which matters only when they compete for a refusal — the slow bank's waves, a merged pulse or two) —
DF0163's reconstruction 15 / 15 / 15 identical, MUnit_1 3 / 3 / 3 on both chains (one null object at the floor
within float noise), the test scene of a train, a neighbour on its skirt and a wave to the pixel. The wave scene of
`test_matched_filter` is ONE object of 701 pixels now (two, joined through noise second-peaks, before); the kit's train
10 of 10 with two centroids moved 0.02–0.1 µm. The rows move where the order decided (Known Issues' "before 0.9.65"
row): the reconstruction 15 → 15 with 12 in common (the bar 27.2 → 30.8: the null 156 → 238 objects, its tail on 23; the
0.066 s, 0.178 s and 0.424 s objects in, 0.336 s, 0.480 s and 1.645 s out), MUnit_1 (Kai's item) 4 objects / 8 rows → 3 / 7
at a bar of 487 (the null 94 → 24: the strongest-first unions make larger objects on both sides; the 1-px z 454 object
at 16.6 s out, the 721-z wave of 20.03 s read on 120 px for 1 673 with its T at 23.55 s — the wave's pixels go to the
component its strongest link joins), MUnit_1 through the current Align 4 / 5 → 3 / 5 at 139 (the null 15 → 46). The
chained alternatives 151 measured (every candidate revisited, the strongest or the nearest first) stay dropped: with
the canonical join they still emptied MUnit_1's null (2 objects). Tests: `TheSuppressionMergesTheCandidatesThatTouchTheObjectWhateverOrderTheyComeIn`
(B touching A merged, C touching B alone not, on either side and in every input order; a C touching A merged) and
`TheSameMovieMirroredGivesTheMirroredObjects` (the whole partition at a fixed z 3, three runs, every object's frame, z,
footprint size and mirrored peak pixel) — both fail on 2.18.0; the version pin.


**151 (2026-11-09, op 2.18.0): the exit — stage 2 the same on every build, the null's tail on enough objects.** Two
things the per-operation exit found. (1) The dialog on Kai's Windows build and the bare step `{"method":"matched"}` in
the sandbox gave tables that differed by one object of 15 on DF0163's reconstruction (0.424 s, z 41.2, 35 px against
0.480 s, z 61.7, 9 px; the other 14 the same objects, with `p_false` on six of them and one `lifetime_ms` moving with
the exchanged one): the suppression met an object's candidates in the order `std::sort` had left objects of one peak
frame in, which differs between standard libraries — reversing the tie order in the sandbox reproduced the Windows
table to the cell. The candidates are now met in a total order (by peak frame, then by peak pixel, then by index; the
objects strongest first with a total order too; `join_peaks`' and the kept objects' orders a third key), so the bare
step is the dialog on every build — the Linux order, so a table made on Windows is the one that moves. The result is
still one pass's — a merge adds the weaker object's pixels to the stronger, so a candidate met later that shares a pixel
only with the merged one is merged too, one met earlier is not — and **that order reads the pixel index (until 2.19.0):
the same recording mirrored in x or y gives another table** (the review of 151: MUnit_1's 4 objects become 0 or 3; the
reconstruction keeps 15 with one exchanged — the Windows one), and so does the join (its one-peak-per-pixel refusals
follow the pixel order: 129 / 129 / 134 objects on the reconstruction without any suppression). The canonical
alternatives measured — revisiting the candidates until none merges (the closure), the strongest candidates first, the
nearest in time first, a coincidence test on the footprints — each chained MUnit_1's weaker objects into the strongest
through shared pixels with the slow bank (rise 50 ms–2 s, decays 1–8 s: the envelope reaches most of a 30 s record when
τ_max is 8 s, and a wave's pixel set touches most objects), the null down to fewer than 10 objects, the rows 5 / 5 / 10 /
5 against 8; a canonical join (the unions in order of their weaker peak's z, strongest first) with the sharing read on
the stronger object's own pixels alone is mirror-symmetric to the object and does not chain, keeps the wave scene one
object and the kit's train ten, and moves the real rows (MUnit_1 8 → 7 rows, the 721-z wave's footprint 1 673 → 120 px;
the reconstruction 15 → 15 with 12 in common, the bar 27.2 → 30.8) — a stage-2 design ruling for Kai (151's record §3),
not an exit fix. (2) On a 15-object null the tail was fitted on ONE object (the top tenth: `n / 10`): Kai's MUnit_1
through the current Align read `beta` 82 from one excess and the bar 286 for 2 objects, where 7 objects give 15 and 124
for 4. The tail stands on at least 10 objects now (at most half the null, none under 6: `NullTail::tail_count` — `n / 10`
from 100, 10 at 20–99, half at 6–19, the pseudo-tail under 6; at an even count the median excess is the mean of the two
middles); a 94-object null keeps its rows (the tail on 10 objects for 9, the bar 454 either way, `p_false` on every row
moving with β 81.7 → 77.7), DF0163's reconstruction (156) unchanged to the value. The note says the tail's objects
("its top 7 of 15 objects") and warns under 20; the help says what the null holds on an event-rich movie. Measured (`/root/h/c151/real.cpp`): the
dialog's full default form = the bare step headless, every value; the pipeline = the direct run; the session round trip
identical; the template method's `{}` = the dialog's template form, its `p_false` blank at `null_fraction` 0; the bouton
trials through a set 2 / 3 / 3 rows; the line scan, the electrophysiology trace and the 2-frame photon image refused
with the one reason at both doors, the lane carrying on. Tests: `test_matched_filter`
(`TheSuppressionMeetsItsCandidatesInOneOrderWhateverOrderTheObjectsComeIn` — three input orders, a C met after B
merged, a C' met before it not; `TheNullsTailStandsOnAtLeastTenObjectsAndAtMostHalfTheNull` — `tail_count` at 3…156
and the fit on MUnit_1's 15-object null to the value), the version pin.


**149 (2026-11-02, op 2.17.0): a missing sample is bridged for the template method** (the event plan's E6, Kai's
ruling of 2026-11-02: a frame that is not a measurement — Align's bad frame, the band a shift uncovers, Detrend's
flash or dropout — is MISSING, NaN in the movie, and every reader leaves it out). The template method's sweep, its
null and its fits had no rule for one: on the kit's event movie two NaN frames lost the event two frames before one
of them (11 rows → 10). The shared bridge (`math/detect/missing_sample.h`; 146's kinetics' `bridge_missing` moved
there) runs at the sweep's entry points with the trace's own noise and a mask, and no row is placed on a bridged
sample — Eventfinder's 149 paragraph holds the rule (a straight line is a noise-free stretch the template fits
perfectly: 20 rows against 11 for a band missing to the end of the record, the review); 11 rows with the two missing
frames as without them. The kinetics keep the linear bridge (`noisy` false: the fit of one footprint trace, its
missing samples few). The matched method read a missing sample as z 0 already and is unmoved (8 rows either way).
The note counts the missing samples (the template and matched methods and the ROI traces; not the correlation
method's). Tests: `MissingFrames.Eventfinder2DTemplateKeepsTheEventBeforeAMissingFrame`,
`MissingFrames.TheMatchedMethodIsUnmoved` (`test_missing_frames.cpp`).

**148 (2026-11-01, op 2.16.0): a matched object's footprint is one region.** Found through
147c's review dialog on Kai's MUnit_1 table: `n_px` 199 against the 83 pixels its outline
rasterised to — `set_footprint` thresholded the object's pixels at `footprint_fraction` ×
its peak z with no connectivity, and `pixel_outline` keeps the loop of the largest area. Now
`set_footprint` (`math/detect/matched_filter.cpp`; `nx` passed to it and to the suppression)
counts the 4-connected pieces of the thresholded set (union-find over the object's pixels,
a neighbour a binary search in the sorted `pixels`) and, when there are several, lowers the
level for that object to the saddle by Kruskal's descent — the pixels taken in order of z,
equal z together, 4-neighbours united, the components that hold a piece counted until every
piece is in and they are one — and takes the component holding the peak pixel at that level
(a piece that only appears at the lower level stays out unless the region encloses it),
and fills the region's holes through `fill_holes` (new, shared with a site's union of
footprints: a pixel enclosed by the set, whether an object pixel or not — a flood from the
bounding box's border), so `n_px` is exactly the pixels the outline rasterises to — on
MUnit_1's waves the outline had read a few more than the level set (907 against 902), and a
3 × 3 ring's centre was read and not counted. The object's pixel set is 4-connected by
construction (the join unites 4-adjacent pixels, a merge needs a shared pixel), so the
descent ends at or above the object's weakest pixel, above the floor: a morphological
closing of the pieces was measured as the fallback the handover named (r = 7–11 px on three
of MUnit_1's waves, two not joinable within 12 px) and not used. The onsets' spread (`T`
when the object propagates, `lifetime_ms`, the onset map's zero, the kinetics' window) is
read on the pixels at the asked fraction before the descent — the review found the joined
set moving the strongest wave's `T` from 14.2 to 2.6 s (a pixel at 0.09 × its peak z, its
noise-placed peak 12 s early) and its lifetime to 25 of 30 s. `EventObject::footprint_frac`
(the level, as a fraction of the peak) and `footprint_pieces` (the pieces at the asked
fraction) say what happened; the note counts the joined footprints and the lowest fraction.
`n_px`, `area_um2`, `extent_um`, the onset map (a hole pixel without a peak NaN; a joined
pixel's onset may lie before `T`, negative there), the sites and the outline all read
`footprint`, so they follow. O(n log n) in the object's pixels (a 512² whole-field object
74 ms). Tests: `test_matched_filter` (`AFootprintInPiecesIsJoinedIntoOneRegionAtTheSaddle`:
a dumbbell — two ends joined by a bridge at a third of their amplitude — is one object whose
half-maximum region is two pieces; its footprint holds both ends and the bridge, is
4-connected, came down to the bridge's level and not the skirt, and its `T` / lifetime are
the half-maximum pixels'; a 3 × 3 ring's centre filled; through the operation the row's
outline rasterises to exactly `n_px` and the note says; a lone release keeps 0.5 with one
piece), the version. The review's round 2 found the kinetics dropping a wave's own row when
its own anchors fitted nothing on the diluted field-wide trace while a merged pulse did
(MUnit_1's z 783 wave left with one row 13 s before its onset): the kernel row for the own
event is now written in that case beside the merged rows (measured on MUnit_1: 10 rows, the
wave's own row back; a synthetic test of it is Eventfinder2D's own exit's).

**146 (2026-10-29, op 2.15.0): stage 3 of the matched method** — the kinetics, the onset map
and the footprints-first (sites) mode, all in `run_matched` on the objects `detect_matched`
forms; the module gains only `EventObject::merged_t` / `merged_z` (the peaks of the objects
`suppress_within_span` merged into one, so a fit's window reaches a pulse that rode on the tail).
The objects of every channel and plane are gathered first and numbered in time order (the
`object` column; the onset map's planes). **Kinetics** (`kinetics`, default on): the object's
footprint trace (`pixel_set_trace`: the NaN-aware mean of its footprint's pixels, frame by frame; its missing
samples bridged for the fit by `bridge_missing` — linear between the finite neighbours, the fit
has no missing-sample rule and one NaN frame near an onset lost the fit, measured — the note
counts them) over the window [the earliest anchor − the longest template, the latest + 2
templates], `math::detect::detect` with the bank and `par_from(p)` (`overlapping`,
`leave_one_out`, `max_tail_fraction` as given or at their defaults — the dialog writes none for
this method; `threshold` 3, `min_duration` 0 — a measuring bar on an object that exists), the
window's own `t0_s`. The **anchors**: the object's own peak and first onset (not its latest
onset: a skirt pixel's late noise peak joined into a spot put `t_last` 74 frames on and a bump
of t 3.2 there became a row, measured), and the peaks `suppress_within_span` merged into it that
are not another object's own peak (the kit's train reported each pulse from four objects whose
merged skirt fragments pointed at it), not within the kernel's half-width of the own anchors (a
shoulder: the own event's), and one per half-width among themselves (a merged shoulder 0.3 s
after a bouton's peak took the sum fit's secondary template at t 6.6 on MUnit_2). **One row per
anchor**: the strongest unused detection of the object's sign within the half-width — at the
own anchors the bar of 3; at a merged anchor `fit_criterion` (6), the detections within the own
half-width excluded (the suppression merges a pulse on the tail and a noise bump alike, both
under the envelope: at a merged peak the fit decides) — not every detection near it (the fit as
a sum laid two slow templates 48 ms apart on one transient of MUnit_2, both within a half-width
of seconds: 40 rows from 13 objects). The row: `evdet::row_from_detection` (T, T_peak at the
template's own peak, rise, decay, duration measured, amplitude, F0, dF/F0, area), then the
object's `threshold`, `p_false`, `sigma`, x, y, and `criterion` — the object's z, or on a merged
pulse's row its own peak z (`merged_z`); a propagating object (its onsets' spread past the
half-width) keeps `T` at `t_first`, the onset map's zero (the fit's onset on the mean trace
of a 40-frame wave lay 16 frames later, measured). None: 145's row, measured on the footprint
trace (`raw_excess`, the running baseline over the kernel's span), `fit_t` NaN. The cost is one
sweep per object over its window, said in the note; the progress message names the object. **Onset map** (`onset_map`): after
`attach_event_footprints` (so the footprints go to the table alone), an ND child of the same
node — PSLocalisation's time-course pattern — of dims X × Y × PARAMETER (the field's two
spatial axes alone — an input's inner axis must not come along, two inner axes do not validate;
one plane per object, at most 1 000 or 256 MB, named "object k"; always written when asked, one
plane "none" of NaN without an object, so the step's output count is the recipe's — the graph's
re-derivation refuses a run whose count differs from the recorded), each footprint pixel's
`(onset_t − t_first) × dt` in ms, NaN elsewhere; `value_unit` ms. **Sites first** (`footprints_first`): union-find over the objects
whose footprints share a pixel (one channel and plane), the site's pixel set the union, its mean
trace (missing samples bridged) through `ops::evfind::detect_samples` with a `RegionSamples`
built by hand (the pooled list the one trace, the centroid, σ of a uniform disc of the site's
area — as `read_region` makes a region's), `method` set to `template` for the engine's note and
`criterion` to `fit_criterion` (the fixed z of `fdr: 0` is not a t); its rows carry the
site's footprint (every row of a site one `FootprintKind::Shape`, deduplicated by pixel set),
`object` the member object nearest in onset within the longest kernel (0: none), `fit_t` the
row's criterion, `lifetime_ms` NaN. The dialog: one spanning row in the objects group — the ticks *kinetics*, *onset map*, *sites*
and the *fit ≥* box (`fit_criterion`; live while the kinetics or sites run; the Criterion box
stays the fixed z, greyed at FDR > 0); sites greys the kinetics tick; build / load round trip;
the door the bare step; the layout 1360 × 797 of the 1373 × 820 room (two rows of ticks had
widened the dialog past the room and the spin box in the field column too). An independent
review (1 High, 5 Medium, 7 Low; the record) found the generated block not regenerated, the
map's inner axis, the data-dependent output count, the NaN frame, the wave's T against the map,
and `criterion` carrying three meanings — all acted on.
`tests/core/test_matched_filter.cpp` (the merged pulse resolved, the onset map's slope, the
site's three rows); the kit's `f04_events` recipe holds (ten rows: the train resolved at stage 2
is confirmed by the fits one by one).

**145 (2026-10-29, op 2.14.0): the matched method** (the event plan's E2; Kai's rulings of
2026-10-29: a third method of this operation, the footprint the union of the pixels over the
object's lifetime, one row per object, the FDR the default criterion). `math/detect/matched_filter.{h,cpp}`:
`detect_matched` is the whole detection — stage 1 a z volume: every pixel's trace referred to its
own baseline (`running_baseline`: the mean of each block's samples within 3 noise sd of its median,
linear between the blocks; `baseline_window_ms`) and its own noise (`robust_noise_sd`: the MAD of
its frame differences), blurred at each scale with a unit-energy Gaussian (edge-clamped, each pixel
divided by its own effective energy, so a border pixel's noise is unit too), each shape of the
bank as a POSITIVE unit-energy kernel (`matched_kernel`: the template from its onset) correlated
by FFT (fftwf, `FftwPlanLock`), each kernel's response referred to its own quiet level (the median
of r_k over the trace — a positive filter over N voxels reads an offset of c sd as c √N, and skewed
noise sits its median 0.1 sd below its mean: z 11 at every voxel of Kai's DF0163 reconstruction
before this), the signed largest |r| over kernels and scales kept with the winners; stage 2 the
peaks of z along time at every pixel (`trace_peaks`, over ± `join_frames`), the positive side
forward and the negative the sign-flip null (or both sides of the volume of the data with every
pixel's trace rotated by its own hashed offset — the shift null — with `polarity: both`), joined
into objects (`join_peaks`: union-find over 4-adjacent pixels within `join_frames`, ONE peak per
pixel in an object — a pixel firing again is a new event, so a train resolves and a wave, whose
pixels each fire once, joins across the field), one event seen again merged into itself
(`suppress_within_span`: a weaker object sharing a pixel with the stronger's OWN pixels within the
stronger's half-maximum width, or within the longest kernel's length and under the envelope
z e^(−|dt|/τ_max) + 3 — a positive kernel's response is exponential either side of the onset; the
objects taken strongest first; since 2.19.0 a merge does not extend the pixels a later candidate may
share, so the merged set is the candidates that touch the object whatever order they come in — until
2.18.0 it was the scan's order; since 2.20.0 "touch" = share one of the object's own pixels or a
4-neighbour of one, the set fixed before the scan, so a one-pixel fragment the join refused beside
the object's edge is the object's — and the join's unions were tried in pixel order: `join_peaks` tries
them strongest link first now, the weaker peak's z, then the stronger's, then the nearer in time, so
its one-peak-per-pixel refusals fall the same way on the movie mirrored), the footprint the pixels at or above
`footprint_fraction` × the peak z (`set_footprint`; T and the lifetime read on it), `min_px` on the
footprint; the rate read on the OBJECTS (one release is a hundred correlated pixel peaks): forward
and null objects formed above a floor of z 3, the threshold the smallest z at which the null's
expected objects at or above it over the forward ones is at most `fdr` — the null's count beyond
its strongest object extrapolated along an exponential tail fitted to its top objects (`NullTail`:
the top tenth, but at least 10 and at most half the null — `tail_count`; without a tail the
strongest forward object was a discovery whenever it beat every null object, half the time on noise
alone) — `p_false` that ratio at the row's z. Two designs were tried and
measured on the way: a zero-mean kernel (an anticipation lobe ahead of a train stronger than any
pulse, z −54 against 27–53, and the next pulses cancelled) and a 20th-percentile baseline (0.84 sd
low: z −0.08 at every sample through the blur). `matched_pixel_at` is the volume's own value at one
pixel, every scale, for the dialog (tested equal). The operation (`run_matched`, `matched_setup`
shared with `plan_pixel` / `run_pixel`): one row per object — the z-weighted centroid, T the
earliest onset on the footprint, T_peak at the winning kernel's peak, `criterion` the peak z,
`threshold` the z the rate came to, `sigma` the winning scale, rise / decay the winning kernel's,
`duration` its half-width, amplitude / area the raw excess at the strongest pixel — the columns
`n_px`, `area_um2`, `extent_um`, `lifetime_ms`, the footprint a `FootprintKind::Shape` (the pixel
set outlined by 144b's `pixel_outline`; `event_footprints.{h,cpp}`); `output: map` refused. The
dialog: a third method, the objects group in the guards' place, the live trace the response z(t)
per scale (the rows its peaks at or above the floor; `large_trace` as the template's), the door
the bare matched step; `tests/core/test_matched_filter.cpp`, the kit's `f04_events` recipe.
Measured: the kit's ten events (the train of five resolved) in 0.25 s against the template method's
1.4 s; 128² × 1000 frames, 8 kernels × 3 scales, in 4.7 s; noise alone no object at the rate.

**144b (2026-10-28, op 2.13.0): the limit follows the field.** `max_event_rois` −1 = auto (one per pixel of the field, at most 20 000; the default in place of 2 000), the note naming an auto limit as the field's, the dialog's *Footprints* row and the Region list's footprint groups — as Eventfinder's 144b (its manual), where the covered footprint of the per-pixel finders is described too; this finder's footprints stay discs.

**144 (2026-10-28, op 2.12.0): the general parameters.** `max_rise_ms` is the shared
template schema's (Eventfinder's manual has the bank's rises — `TemplateBank::rises()` — and the
measurement); here every smoothed trace sweeps the larger bank. The table's value columns carry
the item's `value_unit` (`set_event_value_unit`). The dialog's shape and guards groups are
`FinderShape` (`finder_shape.{h,cpp}`, shared with Eventfinder: one wording, the lengths with their
frames, the ranges linked); the sigma range linked too (`link_range`) with its note in pixels (`FramesNote::set_unit_names`:
µm boxes say px on the item's pixel size, px boxes say µm); the µm | px switch beside the method's
own lengths (the sigmas in the scale-space group; the neighbourhood in the correlation group —
`sync_method` moves it) and the null control in the scale-space group; the trace follows *the region as ONE trace*
(`follow_region_as_one_trace`).

**141 (2026-10-26, op 2.11.0): footprints** (the event plan's E1; Kai's ruling of
2026-10-25: "a mask / ROI per event on the source item", Eventfinder2D's "the detected
extent, at least a disc of sigma"). The template path keeps, for every row it writes, the
radius of the event's half-maximum region: `half_max_pixels` reads the excess image —
the mean over the event's frames (its decay, as `raw_centroid`) minus the mean over the
quiet run before the onset, signed by the polarity — in the centroid's own box,
2√2 sigma (a Gaussian's half maximum is at 1.18 sigma; 2 to `kHalfMaxBox` = 64 pixels
either side), around the refined centre's pixel (not read with `max_event_rois` 0), flood-fills
(4-neighbour) from it over the pixels at or above half the centre's own excess, and the
count n gives the disc's radius √(n·dx·dy/π). O(box² × (event + baseline frames)) a row;
the centroid reads the same frames. The correlation path keeps its region's area (the
distinct pixels of its connected component). `ops/event_footprints.h` (`FootprintKind::Disk`)
makes each disc — a CIRCLE at the row's centre (a pixel's centre is index + 0.5 in ROI
coordinates), an ELLIPSE where the pixels are not square, of the larger of that radius and
`sigma`, never under half a pixel's diagonal so it holds its centre's pixel — on the
event's plane, anchored to the item's calibration; `roi_mode: trace` the run's regions
(`Region`). Then as Eventfinder's 141 paragraph: on the table, the group, the limit
(`max_event_rois`), the viewer's mirror onto the source with its `group_ref`, the refresh.
Measured: a planted narrow release (sigma 1.5 px) came back with the scale's sigma, 1.96 px
(the half-maximum 1.77 px is under it); a broad one (sigma 3 px) a half-maximum disc within
35 % of 3.53 px (`EventFootprints.Eventfinder2DWritesADiscPerEventOfItsHalfMaximumRegion`).
Kai's DF0163 reconstruction (Detrend, then Eventfinder2D as it comes up): 20 rows, 20
discs of 1.0–5.2 px, ten bounded by their half-maximum region; the mirror and ROI Extract
on a disc take milliseconds. The pixel-by-pixel scale-space at the cursor
(`ops/event_find2d.h`) has no run to number in: its rows' `roi` is 0. What a disc cannot
say — a wave's or a dendrite's shape — is the space-time objects' (E2, 144).

**138 (2026-10-25, op 2.10.0): the null control calibrated** (Kai's combined
test, finding N1: `p_false` 1 on every row of his GCaMP6f movies). Two causes,
both fixed. (1) *The sample was scaled after the merge.* The control runs at
every `1/null_fraction`-th position; its candidates are merged across
neighbours like the forward ones, so a candidate several pixels wide — a noise
blob after the smoothing, or an event — is sampled several times and counts
about once, and multiplying the merged count by 4 overstated it by up to 4.
Now the forward candidates at the SAME positions go through the SAME path as
the control (pass 1, the position, pass 2, the region — no siblings, no
raw-pixel check, which the control has not got either), and `p_false` is the
ratio of the two on that sample (`evdet::NullSample`; `run_note` states both
counts once, and its ladder applies the sample's rate to the rows). The rows'
own path keeps the siblings and the raw-pixel check, so the rows are, if
anything, cleaner than their `p_false`. The sample is staggered, `(x + y) %
stride` (the raster `pix % stride` took whole columns when the width was a
multiple of the stride, so a region three columns wide could hold no sampled
position and every row in it read `p_false` 0); a sample that holds no forward
candidate gives no `p_false` (blank, and the note says why), not 0. The
control's position is refined in ITS direction of time: a detection on the
reversed data is given at the data's own sample, with its event running back
from there, so its centroid weighs the frames before that sample against the
quiet run after (`raw_centroid(..., time_reversed)`; read the forward way, the
excess was negative and pushed candidates out of a region — about 8 % low near
a region's edge). (2) *The templates were reversed, not
the data* — Eventfinder 2.9.0's change (`detect_reversed`), which removes the
tail guard's 131–147 % on white noise. Measured on pure noise, 48 × 48 px of
0.5 µm × 500 frames of 2 ms, scales 0.5–1 µm, criterion 3.5 (where every row is
noise and the control should account for about all of them): 2.9.0 read 353
reversed for 196 forward rows at full sampling (1.80) and "about 564" at the
default 1-in-4 (2.88); 2.10.0 reads the control's rate on its comparison list
(252 against 229 at every position, 119 against 105 on the 1-in-4 sample)
as 216 (1.10) and 222 (1.13) for the 196 rows. On a synthetic
movie of twelve 1.5 µm blobs (48 × 48 px at 0.5 µm, 600 frames at 2 ms,
scales 0.5–2 µm, criterion 4.5) the 1-in-4 sample said "about 148" where the
full control found 79 — now 39 against 38. Test:
`Eventfinder2DTemplate.TheNullControlAccountsForPureNoiseAtAnySampling` and
`Eventfinder2DTemplate.ANarrowRegionIsSampledByTheNullControl` (a strip of three
columns on pure noise: mean `p_false` 0 on 2.9.0), both failing on 2.9.0.

**135 (2026-10-25, op 2.9.0): the audit's findings, and one pixel through the
operation.** *The findings* (`claude/stage4-input-code-findings.md`, §1 #17
and §2): `null_fraction: 0` wrote `p_false` 0 — "certainly real" — on every
row and a note whose control "fired only 0 time(s)"; no control run is now no
`p_false` (NaN) and `evdet::run_note(..., control_run)` says the control was
not run instead of the ladder. The legacy maps are NaN where nothing was
searched: the correlation map outside `rois` (it was 0, "no change"; the
template map has been NaN there since 61) and, both methods, on a channel not
in `channels`. The correlation note's " | trial 0" on every run is " | trial N"
on a trial only, as `run_note`'s. The speed note says the smoothing of the
frames at each scale, the correlation method and the trace mode run on one
core (it listed the op as using every thread throughout); the schema's and
help's map plane names are `mean_amp`. The dialog's #17 — the template method
refused on every movie with no pixel size, the hidden sigma unit left at µm —
is the dialog's sigmas in pixels there. **`ops/event_find2d.h`** —
`pixel_at(src, x, y, z, c, params, store, input)`, `sigma_rungs`,
`wants_template` — is ONE pixel of this operation for the dialog's live
trace, defined beside the plugin. The template method: the box about the
pixel read once per frame (edge-clamped, as `blur_frame` reads a frame) and
every rung's value there by `math::detect::blur_at` — the same sums in the
same order as `blur_frame`, so the same float (`BlurAtIsBlurFrameAtThePixel`:
every pixel of a 17 × 13 frame, corners included, four kernels) — then the
sweep's own `math::detect::detect` on each with the run's bank, guards and
guide (`guide.into`); its rows through `row_from_detection` at the pixel with
the rung's σ, `p_false` NaN (the null control is the image's). They are the
sweep's candidates there, before the suppression across pixels and scales,
the refined centre and width, the raw-pixel amplitude and the null — measured
against the operation: each row of a two-release movie has the criterion of
the strongest candidate within three pixels at its onset, `float` for `float`
(`OnePixelThroughTheOpIsTheSweepThere`). The correlation method: the pixel's
temporal mean summed as the op sums it and the changes of the [dx, dy] box,
through `corr_flag` — the per-voxel test lifted out of `run_correlation`'s
loop, which now calls it — so the flags are the mask's
(`CorrelationFlagsAtAPixelAreTheMasks`: every pixel and frame of an 11 × 11 ×
12 movie against `output: map`); a run of flags of one sign within dt is a row
at the pixel (`min_event_size`'s whole-image erasure said, not applied). The
region as one trace is Eventfinder's engine, `ops/event_find.h`, with the two
settings this operation's trace mode has: `read_region(..., as_region)` (a
region of one pixel is still a region) and `detect_samples(...,
guide_propose_default = false)` — row for row what `roi_mode: trace` writes
(`ARegionAsOneTraceThroughTheOpIsWhatTraceModeWrites`: three boxes, one of a
single pixel). `plan_pixel` / `run_pixel` are its two halves: the parameters resolved once for
the source (the operation's refusals, the bank and its kernels, and the stimulus
guide and the trial read from the store) on the caller's thread, then the pixel
from the source and the plan alone — what lets the dialog run it on a thread of
its own (`QThread::create`, one job at a time, the result kept only for the
request it answers: 0.5–2 s a pixel on DF0086 at the defaults, nearly all of it
in the fit as a sum, `TrainFit::fit_all`). **The dialog** (`eventfinder2d_dialog.{h,cpp}`, rewritten) on
the standard frame, as Eventfinder's of 134 — three parameter columns (the
detector with the length switch hosted in it; the template's shape or the
correlation neighbourhood; the bank and the scale-space as two pages of one
`QTabWidget` — `FinderTemplateView` gained `with_bank` — over the guards, the
null control among them; the spatial scale-space over Where and when), the
picture, and along the bottom the trace — `TraceRow` with a *scale* combo
(where the pixel's criterion peaks, or a rung), `EventTimeline` through
`show_trace_events`, `TraceControls` three across (the strip's `columns` 3) —
and the result (`EventTableView`: every rung's candidates, the region's rows,
or Calculate's; the bands labelled with the row of Calculate's each went into;
the map ticks in one row). `FinderEventTrace`, `show_finder_event` and
`show_finder_timeline` — the close-up and the whole recording at a row's pixel —
went with it (no other user). Shared: `FinderWhereWhen`'s guide rows two to a
row where they belong together (the guide's channel and marks, the offset and
the window; *Bar at a stimulus*), so the worst case — the guide open — stays
under 800 px; `OpDialogBase::hold_param_minimum` keeps the parameters' minimum
height at what their word-wrapped notes need (the root column split the height
by stretch alone when the preview's notes asked for more: Eventfinder's
columns were 6 px under their minimum at 1389 × 820, this dialog's 29). The
dialog stays open after Apply and follows the tree (`retarget`; Eventfinder2D
in `kAnalysers`). Harness `ef135.cpp`.

**Many threads (0.9.6, increment 107b).** Every pixel sampled the template
bank afresh — the same shapes for every pixel of a movie — and each sweep built
its per-onset tables new: 239 requests to the memory manager a pixel, and on a
1600-frame movie 11 of them for blocks over 16 KB (which Windows serves under
one lock). The bank is now sampled once per thread and the tables kept: 49
requests a pixel, none large; the same events to the last digit, 1.1–1.25 times
faster in the sandbox.

**One output (48).** Kai: "the output should be standardised for them, so the
end user doesn't have to deal with different output." The correlation method
used to write the signed XYT map while the template method wrote the table;
now both write `items/event_table.h`. The mask is computed exactly as 1.1.0
computed it (the coherence test, the per-frame `min_event_size` erasure), and
`run_correlation` then consumes it into regions by a flood fill within the
coherence neighbourhood (zeroing visited voxels, so no label array the size of
the movie) and writes one row per region as the table above lists; the map
only on `output: map`. Both methods' rows carry the four columns 48 added for
every producer (`T_peak`, `interval`, `height`, `area`); `interval` is per
**site** for this detector — the pixel the refined centroid lands in
(`intervals_per_site`, shared by both methods) — since a release site fires
again within a pixel, not at the identical sub-pixel position. SPC through
`spc_counts_grid`; the correlation path reports progress and honours cancel.
The maps in `ops/event_maps.h` behind the viewer's `EventMapsTicks`; on a
source grid BinToGrid now bins a coordinate to its nearest pixel (1.1.1), so
two events of one bouton at 0.98 and 1.02 µm count 2 in one pixel rather than
1 + 1 in neighbours (found by `gui48` D).

**Purpose (correlation method).** Spatiotemporally-coherent event detection
in XYT data: register a frame-to-frame change only where neighbouring
pixels/frames agree on the trend — rejecting isolated single-pixel noise that
the 1-D `Eventfinder` would keep.

**Inputs / outputs.** Input: XYT (>1 in X and Y, >2 frames): ND, a binned
scatter, or SPC. Output: the event table; `output: map` = the signed XYT map
(+1 increase, −1 decrease, 0 none), same dims, per channel and z.

**Algorithm.** Per pixel/frame: `Δ = I(f)−I(f−1)`; candidate (sign ±1) if
`|Δ| ≥ threshold · max(1, mean_t I)`; registered if ≥ `percent_neighbour`% of
the `(±dx,±dy,±dt)` neighbours share the same-sign Δ.

**MATLAB delta + improvements.** Matches MATLAB `op_Eventfinder2D` (neighbour
trend-agreement; MATLAB sums signed neighbours via convolution, the C++ counts
same-sign agreement per candidate — equivalent intent). Improvements over the
prior C++:
- **All channels and z-slices** are processed (was channel 0 / z 0 only —
  multi-channel or z-stack data lost everything else).
- **Stable threshold reference.** The candidate threshold now scales by the
  per-pixel **temporal mean** intensity (closer to MATLAB's `mean·threshold`)
  instead of the current frame's value, which rises during a transient and
  skewed the threshold.

**Fine pass (2026-06-08).** Added `min_event_size`: after the coherence test, the
signed map's same-sign pixels are grouped per frame into **8-connected
components** and any region smaller than `min_event_size` pixels is erased —
removing tiny coherent specks and providing the connected-component pass as a
by-product. Default 0 = off. `describe_params` added.

**Parameters.** `delta_dim` `[dx,dy,dt]` neighbourhood, `percent_neighbour`
(agreement %), `threshold` (Δ as a fraction of mean intensity), `min_event_size`
(min connected region in px).

**Edge cases.** Borders use the available (clamped) neighbours. A single-frame
step (Δ in one frame only) needs the temporal neighbours to agree too, so brief
isolated changes don't register — by design.

**Future (noted).** ROI export of detected events (needs the ROI subsystem);
pre-binning before differencing; net-signed (vs same-sign) agreement.
Deferred. (The connected-component labelling with per-event statistics is
what 48's regions-as-rows are.)

**GUI.** `Eventfinder2DDialog` (rebuilt for 2.0.0 in 38d/38e: both methods,
the §8 frame with Calculate and the `EventTableView` preview). Increment 40
(2026-09-23): `FinderTemplateView` beside the parameters draws the bank with
the detector's own `TemplateBank::specs()` and the scale-space with
`sigma_bank()`, refreshed from every spin box; `FinderEventTrace` beside the
table shows the selected row's raw pixel (`inner_sum`) with the winning
template sampled at the movie's dt (`sample_template`) at the row's `f0` and
`amplitude`; `EventTableView::on_row_selected` reports the SOURCE row (the
table is shown sorted) and selects the strongest row on fill; the dialog's
`help_markdown()` puts a note on the pictures in front of the op's
`help_text()` in the frame's Help panel; on a trial set the Apply button reads
"Apply to all N trial(s)". Harness `gui40.cpp`.

**40b (2026-09-24, op 2.2.0, from the 150920 iGlu walk-through).** The
suppression's default time window is each event's own (1.5 × (rise + decay)
of its matched template, `suppress()`'s `window_of`; the 1-D detector's NMS
does the same per winner) instead of twice the bank's longest decay; a
candidate whose raw-pixel amplitude (`measure_at` at the refined centre) has
the wrong sign for the polarity is refused — a smoothed blob with no support
under it (measured on the spiral at criterion 4–5: four rows with amplitude
−25…−134 under polarity positive). Tests: `ATrainOnOneBoutonIsOneRowPerStimulus`,
`ARowWhoseRawPixelHasTheWrongSignIsRefused` (test_detect_template.cpp).

**GUI (48).** Both methods write the table, so the Output control and the
"also make maps" ticks serve both; `candidates` in the shape group;
`load_params` restores `output` for either method (a stored 1.1.0 run
restores the correlation method). The event trace beside the table draws a
correlation row's overlay as what it measured — F0 and F0 + amplitude over
the flagged span — not a template it never fitted. Harness `gui48.cpp`.

**95 (2026-10-15, op 2.8.0): the region as ONE trace.** Kai: "Event
detection need to have roi mode that treat the whole roi as one trace instead
of pixel-wise detection". `roi_mode: pixels | trace` (`kRoiModeSchema` /
`kRoiModeHelp` in `event_detect_common.h`, shared with Eventfinder):
`run_roi_traces` takes each enclosed ROI of `rois` that is on the x-y picture
(`evdet::roi_traces`: its pixels, its centroid, σ = ½·√(area/π) — the width
of a uniform disc of the region's area; an ROI drawn on another picture is
noted and left out), reads its mean over those pixels per frame
(`roi_mean_trace`, a NaN pixel left out of that frame's mean) and runs the
template detector on that one trace per plane and channel (`detect_roi_traces`
— the same `math::detect::detect` / `detect_reversed` as the per-pixel path, so
p_false is the reversed-time null of the traces); every event is a row at the
region's centroid with the region's width and `roi` = its 1-based index
(`row_from_detection`, the one 48-column row builder; `EventRow::roi`, the
table's `roi` column — constant 0 in pixel mode, absent in tables made before
95 and read as 0). The correlation method does not run in trace mode (the note
says so); the time must be calibrated. The dialog: the Where/when box's
**Region mode** (`FinderWhereWhen::roi_mode`, `<prefix>_roi_mode`), live when
a region is chosen, and **all N regions** (`kAllRegions`) when two or more
enclosed ROIs are drawn — in trace mode each is its own trace, in pixel mode
their union; `merge_into` writes `roi_mode: "trace"` and every ROI, `read`
restores them. Test `RoiModeTraceGivesOneRowPerEventOfTheRegion`; harness
`gui118` A.

**61 (2026-10-01, op 2.5.0): overlapping events, the region, the stimulus
guide.** *The fit as a sum* (`math/detect/scaled_template.cpp`, `peel`, behind
`DetectParams::peel_passes`, which `evdet::par_from` sets to 3 when
`overlapping` is on): the sweep and the sweep without its tail guard come from
one set of fits (`sweep(..., &no_tail)`); proposals are the latter's events and
the local maxima over 3 robust σ of the residual deconvolved by the longest
decay (z_i = r_i − γ·r_{i−1}, γ = e^{−dt/τ_max}; on noise-free data a
thousandth of z's range stands for σ); `TrainFit` holds the events, the model
(each event's template continued to 8 decays) and the out-of-date flags: a
cluster of overlapping events is refitted only when one of its events is out
of date (an event added or removed near it, or a cluster before it refitted
to something else) — refitting the whole trace after every removal was what
made the first guide runs take minutes; one template per cluster by least
squares, Gauss–Seidel amplitudes by `measure_sampled` (measure_at on a
template already sampled: the fits re-sampling their templates were a fifth of
the cost), each onset ±1; failing events alone in their cluster removed
together, otherwise the weakest, and refitted; rounds 1–3 on the residual
near the events kept; the plain sweep's events within `min_sep` (2 samples or
the rise) of none kept added back. Measured on one trace in the help.
*The merge* (`suppress`): a candidate at one site inside a stronger one's
window is kept when the stronger one's own trace (its pixel at its scale) has
an event within a sample of the candidate's onset and they are at least
`min_sep` apart (`Cand::sib_off/sib_n` into each image row's list of onsets);
either trace's was tried — a weaker pixel's trace splits one release's rise
over the two frames its lines were scanned in, and carried 9 / 14 / 22 false
rows at 20 / 100 / 150 Hz against 2 / 9 / 20. Limiting the centroid's windows
by the neighbours' onsets was tried and measured no better (55 → 49 of 60 at
100 Hz within 0.6 µm). *The amplitude*: `measure_events` on the raw pixel with
every row within 3√2 × σ and the baseline run + 8 of the longest decays (`m61amp`).
*The region*: `roi_restrict_mask` (RoiContract OptionalRestrict + Mask), the
pixel loop skips outside, `cf` and the control's `cr` drop rows whose refined
centre is outside, the map NaN there. *The guide*: `evdet::guide_from` (the
item, its trial-set member, the marks: level crossing with re-arming at half
the level, 1 ms merge, 8 × MAD floor; the core peak finder at 4 σ found 184
marks for 15 TTLs on a 10 kHz trace), `evdet::apply_guide` → `items/event_table`
`add_stimulus_columns` (the assignment window min(2 frames, the shortest
interval − a frame)) and the note's row-mark correlogram. Proposing the
stimuli to the fit (`DetectParams::seed_t_s`) was built, measured (m61g:
the same pulses found, 1.3–1.7 × the time) and removed. *GUI*: the tick in
the shape group; the shared `FinderWhereWhen` box (op_dialogs_shared: the
input's area ROIs, the session's traces / event tables / trial sets, the
trace settings shown only for a trace; `merge_into` / `read`, a recorded
region or guide that is gone said in the restore banner); the parameter
groups keep their height and the column scrolls. Harness `gui61.cpp` (25
checks).

**Tests.** `tests/core/test_eventfinder2d.cpp` (17): canApply; on `output:
map` a coherent block ramp registers (+1) while an isolated single-pixel
spike is rejected (0) and constant background → 0; **min_event_size** erases
an under-sized region (no rows); 48 — the coherent block is ONE row of the
event table with every column (centroid, first / last flagged frame, the
rise at the pixel that rose most, F0, area, the region's RMS radius by hand),
the interval per site and the polarity of a fall, SPC photon counts per frame
are the movie, an uncalibrated frame time reads as frame indices, and the
template method's rows carry T_peak / height / area and the interval per
site; 58 — `channels` restricts the search; 95 — `roi_mode` trace gives one row
per event of the region; 135 — `NullFractionZeroLeavesPfalseBlank`,
`TheMapsAreNaNWhereNothingWasSearched`, `TheTrialIsNotedOnATrialOnly`,
`BlurAtIsBlurFrameAtThePixel`, `OnePixelThroughTheOpIsTheSweepThere`,
`CorrelationFlagsAtAPixelAreTheMasks`,
`ARegionAsOneTraceThroughTheOpIsWhatTraceModeWrites`. `test_detect_template` (61 since 69) covers the template method's detection
contract; since 61: `OverlappingSeparatesTwoReleasesAtOneSite` (12 ms apart,
6 draws: the second found 5+ of 6 with `overlapping`, at most 1 without),
`EachOfTwoOverlappingReleasesIsMeasuredWithTheOtherRemoved` (6 ms apart
against a lone release, 8 draws, each within 25 %), `RoisRestrictTheSearch`
(two boutons and one on the region's edge; the map; the correlation method),
`TheGuideLabelsEachRowWithItsStimulus` (a TTL trace with a 30 ms delay, offset
30 and 0; an event table as the guide), `AGuideThatCannotBeReadFailsOrSaysSo`,
`AGuideSetGivesEachTrialItsOwnMember`, and the 1-D fit as a sum (trains, close
pairs, noise, never fewer than the sweep, `measure_events`).

---

**69 (2026-10-06, op 2.7.1).** The trace engine reports one event as one row
(an event the joint fit brought closer than the minimum separation to a
stronger one of its sign is removed and the survivor refitted — see
Eventfinder's manual, 69, for the finding and its measurements) and takes
events at one onset in a stated order. The dialog's list sorts by any column.

**63 (2026-10-04, op 2.7.0): weak trains.** The carried item (62: 34–36 of
60 pulses at a 15th of the amount at 100 Hz, "the fit, not the bar"). Measured
first (m63w): the traces between them held 57 of the 60; the loss was two
steps. *(a) The fit as a sum* removed the weakest failing pulse and refitted,
and the amount it had carried moved onto its neighbours' tails, so the next
one failed: `DetectParams::peel_keep` (0.5; parameter `overlap_keep`) keeps a
pulse in the MODEL from that fraction of the criterion — `passes(a,
bar_scale)` in `decide()`, the shape rules in full — and `TrainFit::reported()`
reports only those that pass in full with every other transient removed. One
trace (Poisson on 25, amplitude 40, 2.5 ms frames, 14 ms decay, 1000 pulses,
m63d): 644 / 58 / 326 / 328 at 20 / 50 / 100 / 150 Hz → 674 / 147 / 337 / 335,
false 3 / 1 / 16 / 1 → 3 / 0 / 17 / 1, noise (2000 traces) 2 events either
way; 1 (or more) is 62's fit to the row. *(b) The merge*: a lone candidate
from the longest template (criterion 12.4 on the whole train) swallowed the
resolved pulses of a shorter one. `suppress()` now lets the candidate through
and drops the kept row when (i) the candidate's decay is under ⅔ of the kept
row's, (ii) the candidate's own trace has two or more events in the kept
row's window, at least `kResolveGap` (3) samples apart — two closer than that
are one release's rise split over two frames — while the kept row's has one,
(iii) those events' criteria in quadrature reach the kept row's, and (iv) no
kept row over 1.5 × the kept row's criterion sits in its window within twice
the skirt's reach (the far field of a strong release resolves into ripples).
The siblings carry their criterion (`Sib{at, crit}`), `trace_in_window`
counts; the rule is off when `overlap_keep` ≥ 1. Without (iv) the strong
scenes gained false rows (100 / 150 Hz at the full amount 11 / 33 → 12 / 49),
without the gap pairs 5 ms apart 31 → 35; with both every spontaneous scene
is 62c's to the row. (iii) changed no row of that battery (on a strong single
release it kept 4 rows in 400 test movies from being doubled). The guards are
the raster's — a movie whose pixels are sampled together shows neither — so
the tests pin the rule (48 movies: 170–183 pulses of 240 with it, 112–132
without) and the battery pins the guards (`exp/bat9.sh`, the final code with
each part switched off). A rule "a clearly different onset is a different event"
(O) was tried and rejected (150 Hz at the full amount 35 → 67 false).
(c) 1 pulse in 34 fails the raw-pixel sign check — left. Raster movies (4 × 15
pulses, found / false, m62g): a 15th 60/2, 50/4, 34/3, 18/1 → 60/2, 54/3,
43/3, 29/1; a 5th 60/4, 59/3, 53/2, 49/2 → 60/4, 59/3, 58/2, 58/2; the full
amount 60/5, 60/3, 57/12, 57/35 → 60/4, 60/3, 57/11, 59/33. *Proposals*:
`DetectParams::seed_t_s` (removed in 61 as no gain) is back behind
`guide_propose` — `Guide::into()` hands the stimuli (+ the offset) to the
fit, round 0 proposes each as an onset (skipped within `min_sep` of an event;
the template of the nearest event; judged like any other). One trace: 722 /
294 / 404 / 386, above the events fitted with their onsets known at 100 and
150 Hz (285 / 222: the fit also moves each onset ±1). On a raster it measured
no gain (a 15th: 55 / 43 / 28 against 54 / 43 / 29 without) at 1.2–3 × the
time — every pixel's trace at every scale takes the proposals — so the
default is per finder (`guide_propose_schema(bool)`, `guide_from(...,
propose_default)`): on in Eventfinder, off here. *GUI*: the spin box "keep
sub-threshold pulses in the fit" under the overlap tick
(`make_overlap_keep_spin`), the tick "Propose the stimuli to the fit" in
`FinderWhereWhen` (its default per finder; a run without the key restores as
that finder ran). Harness `gui63.cpp` (53 checks). Tests (`test_detect_template`,
57): `AWeakTrainsSubThresholdPulsesStayInTheModel`,
`KeepingSubThresholdPulsesFindsMoreOfADenseTrain`,
`ProposedOnsetsAreJudgedLikeAnyOtherProposal`,
`AWeakTrainIsItsPulsesNotOneLongEvent`, `TheGuidesStimuliCanBeProposedToTheFit`,
`TheGuidesStimuliAreProposedOnATrace` — bounds from 40 seed populations (1-D,
m63pop) and 20 blocks of movies (2-D, m63pop2); 61's and 62's inherited
bounds, which sat at their population minima under the new fit, re-set from
m63pop / m63pop3.

**62c (2026-10-04, op 2.6.1).** Kai: "allow lower the bar as an option" —
`guide_criterion` defaults to 0 (the criterion everywhere; was 5); the
schema, `guide_from`, the dialog (its spin box reads "off (the criterion)" at
0) and the help. A 61 run (no key) reads as no bar, as it ran; a 62 run wrote
its value. Test `TheLowerBarIsAnOptionOffByDefault` (the schema's default, a
guided run without the key = one with 0, every row at the criterion, the note
naming no bar; with 4 it does).

**62 (2026-10-01, op 2.6.0).** `Detection::threshold` / `EventRow::threshold`
(the `threshold` column, constant unless mixed); `DetectParams::low_t0_s /
low_len_s / low_threshold` and `threshold_at()` — the sweep's acceptance,
its prescreen, the joint fit's `passes()` and `measure_sampled` all read the
bar at the onset; `Guide::into()` builds the windows (the assignment
tolerance before, `guide_window_ms` after); `apply_guide` counts the
responses. Tests: `ALowerBarAtAKnownStimulusIsRecordedAndCostsOnlyItsWindowsOnNoise`,
`TheReversedControlFollowsTheLowerBar`,
`TheGuideCriterionQualifiesAResponseAndIsRecorded` — their bounds set from
seed populations (m62pop, m62pop2), not one draw: MSVC's
`normal_distribution` draws differ from libstdc++'s, and the first bounds,
read from one gcc draw, failed there; the round trip's `threshold`.
Harnesses m62g (m61g + the amount scale, a region, the rows under the
criterion), m62cal, m62pop, m62pop2.

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
