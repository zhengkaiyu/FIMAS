# Point-source localisation (PSLocalisation)

**What it does.** Finds exactly where a release (or any bright spot) happened
by fitting a 2-D bell shape to it, and reports the centre, how precisely the
centre is known, the width, the brightness and — for events — how the signal
rose and decayed over time.

It works in **two modes**, chosen by what you open it on:

| open it on… | mode | what you get |
|---|---|---|
| an **event table** (the output of the 1-D or 2-D Event Finder), or a **trial set** of them | **events** | every event localised in its own window and time, with its time course; pooled across trials in the dialog |
| a **movie** | **intervals** | stimulus-locked windows; every spot localised in every window |

## At a glance

**What it is for.** PSLocalisation fits a 2-D Gaussian to where a release or a
bright spot happened. It reports the centre, how precisely the centre is known,
the width, the brightness and, for events, the time course. It runs on an event
table, read with the dense movie the table was found on, or on a dense movie.

**When to use it — and when not.** Event mode comes after `Eventfinder` or
`Eventfinder2D`: the finder says that something happened, and this says exactly
where, how big, and how it rose and decayed. Its table is what `PSDiffusion2D`
fits. Interval mode is for stimulus-locked windows on a movie; its dialog also
has **Detect events first** (0.2.182), which runs the finder on the movie — the
whole field, or a region as its pixels or as **one trace** — and opens event
mode on the table, for transients at different places and times (a large field
of cells) where no interval timing is known. On a spiral or
other sparse scan, reconstruct with `ScanReconstruct` first. Event mode refuses
a table with no movie parent: it must be an `Eventfinder` / `Eventfinder2D`
table made from a dense movie in this session. Interval mode refuses data
that is not a dense movie, and a run with no `interval_starts`, each with the
reason.

**Choosing the parameters.** In event mode the defaults size themselves from
the finder's table, and three choices remain. `method` stays at `auto` unless a
single estimator is wanted throughout. `event_max_move` (3 widths) refuses a
fit that walked to another site; 0 keeps every walk. `tc_bin` trades a cleaner
trace for a peak that is a spatial average; a single pixel reads the peak
10–12 % high, and `tc_source: shape` is unbiased for localised events. Two
more (2.6.0) are for **several release sites**: `event_joint` (on) fits the
events released at the same time whose windows reach each other together, and
`max_sources` (1) lets one event's window hold more than its own source — raise
it where the finder may have merged two sites into one event. In
interval mode, `interval_starts` and `interval_dt` come from the stimulus
timing (the dialog's timing tool), `seeds` from clicking each spot, and
`method` is `fit` or `elliptical` when two spots touch. The rest are in the
*Parameter reference* below.

**What you get, and how to read it.** Event mode gives `<table>_psloc` (one row
per event), `<table>_psloc_tc` (every time course), `<table>_psloc_avg`
(their average) and, with `track` (on by default since 2.5.0),
`<table>_psloc_track` — each event's Gaussian **frame by frame**, with the
centre the frames agree on, its drift and its width's growth as columns of the
table. An event that could not be localised keeps its row, with
`fit_ok` 0 and the reason in `fail`; the note says how many were localised.
Interval mode gives `<name>_psloc`, source × interval × parameter, in pixels,
and `<name>_psloc_img` (each interval's image and fitted model).
With `emit_table` it adds a localisation table in µm, and the note and
`root|result|PSLocalisation|localisations` give the number found. Two readings
go wrong. A localised event at `p_false` ≈ 1 can still be noise: read the
finder's `p_false` with the result. When the decay is not determined, A0, the
area and `amount` are blank; the peak is the robust number.

## Event mode — localising the events the finder found

**When to use it.** After Eventfinder / Eventfinder2D. The finder says *that*
something happened, roughly where and when; this says *exactly* where, how big,
and how it rose and decayed. Measured on planted releases, the fitted position
is about **10× more precise** than the finder's own position (0.005 µm against
0.05 µm), and it recovers the release's real width, which the finder cannot
(0.42 µm for a planted 0.42 µm source the finder read as 0.20).

**How each event is measured.**

1. **Where (2-D, spatial).** The frames from the event's onset are averaged,
   the frames just before it are subtracted, and a 2-D Gaussian is fitted in a
   window around the finder's position, every pixel weighted by its own noise.
   The window is sized automatically and grows when the source turns out wider
   than the finder thought. Where the Gaussian does not resolve a point source —
   a bouton that lights up as a whole, say, its ΔF flat across the disc the
   scan visited — the default estimator places the event by the
   **noise-weighted centroid** of the same image instead, and says so (the
   `centroid` column, the *estimator* line in the dialog). A sample the scan
   did not take — a 0 in a reconstructed movie on a pixel that otherwise reads
   far above 0 — is a **missing sample**, not a measurement: it is left out of
   the images and the traces, and a pixel present in fewer than half the frames
   of a span is not used.
2. **When and how much (1-D, temporal).** The event's **time course** is read
   from a little before the onset to well after it — by default at **one pixel,
   the localised centre** (the finder's position when the event could not be
   localised), or averaged over a small **bin** around it — and a rise-and-decay
   curve is fitted to it: the **amplitude**, the **peak**, the **rise** and
   **decay** times, the **onset**, the **area** and **dF/F0**.

**More than one release site (2.6.0, Kai 2026-12-10: "consider that the analysis
could apply to large fov where we will definitely have multiple release sites and
events").** On a large field a stimulus releases at many boutons at once, and two
of them can sit within a window of each other. Fitted one at a time, each event's
Gaussian then takes in its neighbour's light: measured on two sites 0.7 µm apart
released together (σ 0.18 µm), both events came back **between** the two sites
(0.33–0.37 µm off, σ 0.29). Two things fix it:

- **`event_joint`** (on by default) — the events of a table released **at the same
  time** (onsets within half the event's frames, the same plane and channel) whose
  windows reach each other are **fitted together**: each event's fit holds its
  neighbours' Gaussians too, started from their own fits (or their seeds, where a
  fit alone landed between two sites); a neighbour centred outside the window is
  held at its own fit and only the part reaching in is fitted. On the same two
  sites: 5 nm off, σ 0.18. The **shape-weighted trace** solves every source's
  amplitude in each frame together (so a neighbour is not read into the event's
  trace), and the **track** takes the neighbours off each frame before fitting it.
  A *pixel* trace reads whatever is released at the pixel: where a neighbour reaches
  it the note says so — use `tc_source: shape`. Two events closer than 2 widths are
  one site found twice, and are not fitted together. Events released at different
  times are never fitted together. The table's `n_joint` says how many sources each
  was fitted with.
- **`max_sources`** (1–6, default 1) — the sites **one event's window may hold**, its
  own included. Past 1, the fit's residual is searched for a site the finder did not
  report (it merged two into one event): the peak of the residual matched to the
  event's width, and the fit repeated with a source there. The source is **kept only
  when it pays for itself** — the noise-weighted χ² falls by more than its six
  parameters cost (BIC, 6 ln n for a window of n pixels), its amplitude stands 3 SEs
  above 0, and it and every other source pass the event's own checks, 2 widths apart
  at least (closer, two Gaussians sum to one peak); else the search stops. The
  MATLAB original fitted a fixed number of sources (`estimate_nsource`) and past two
  that split a single source into several — a source here must earn its place. Each
  source kept is **localised again as an event of its own** (its own window, the
  event and the other sources as its companions) and becomes a **row of its own**
  after the table's rows: `source` 1, 2, …, `src_row` its event's row, `n_sources`
  its event's count on every one of its rows; in the list it reads 3.1 under event
  3. Measured on two sites 0.8 µm apart found as one event between them: one source,
  σ 0.32 µm between them; `max_sources` 2 or 3, both sites to 5 nm, σ 0.18 each. One
  source stays one: an elongated release (0.35 × 0.15 µm) with three sources allowed
  is one row, by the fit and by the ellipse — and for a release seen **on a curved
  surface** (an ellipse in projection) choose `method: elliptical`, one ellipse
  rather than two Gaussians.

**Opening it.** Select the event table (or the trial set of event tables the
finder made when you ran it through a set) and choose **Analyser → PS
Localisation…**. On a movie the same menu item opens the interval mode instead.

**The dialog.** Everything is in one window: the list on the left, and on the
right the **whole recording** at the event's site, the event's **spatial**
fit, its **temporal** fit, its **track**, and the average of all confirmed
events.

- **The event list** — one row per event, from every trial when opened on a
  set: the **✓** (confirmed), trial, number, onset T, position, the finder's
  criterion and p_false, the **status** (localised, or *why not*), width, decay,
  peak, dF/F0. Sort by any column. **Localised only** hides the events that
  could not be localised.
- **More than one site** *(2.6.0)* — **Fit events released together jointly** and
  **sources per event** in the parameters (`event_joint`, `max_sources`); a source
  found in an event's window is listed under it (3.1, 3.2), its header says so, the
  *model* tile holds every source of the fit (so the residual is what the joint fit
  left) and the properties' *sources* line says what the fit did.
- **Going through them** — click an event, use ↑ / ↓ in the list, or **◀ Prev**
  / **Next ▶** above the plots. The header says which event it is and whether it
  was localised.
- **Whole recording** (top; §3.6 increment 59 — Kai: "show whole trace and
  shade individual events with their properties. we can cycle through the list
  to check") — the trace at the event's time-course pixel and bin (the yellow
  box below) over **every frame of the recording**, with **every event of its
  trial shaded**: the events at this site (the same plane and channel, within
  one bouton of the pixel — max(1.5 px, bin + 1 px, 0.25 µm) — by their
  localised centre) are bands from the onset to one decay past the peak,
  numbered as in the list; the one on screen is **bright**, with its rise–decay
  fit drawn over the trace (a *pixel* trace; with *Trace: shape* the fit is of
  another trace and is not drawn here); an event **not confirmed** is **grey**;
  events elsewhere are **strips along the foot**, and *Shade: every event*
  makes them bands too. **Click a band** to go to that event; **◀ ▶** are the
  list's Prev / Next; the wheel and a right-drag zoom and pan (zoomed in, the
  view follows the event on screen); **Whole** shows the whole recording
  again. The caption: the event's position, peak, dF/F0, decay, amount, image
  significance, criterion, p_false, whether it is confirmed, and how many
  events share its site. Clicking the data image or choosing a bin below moves
  the whole trace with the event's own trace.
- **Spatial** — three small images of the event's window: the **data** (event
  minus background), the fitted **model**, and the **residual** (red = data
  above the model, blue = below). The white circle is the finder's position; the
  cross and the dashed ellipses are the fitted centre and its 1σ / 2σ; the
  **yellow box** is where the time course is read. Below them, the **row and
  column through the centre** (the pixels as points, the fit as a curve), and
  beside them the numbers: position ± precision, how far it moved from the
  finder's position, width, amplitude, the amount of signal under the event,
  the window.
- **Temporal** — the time course as **points** with the fitted rise–decay
  curve as a **line** through them; the grey band marks the background frames
  and the green band the event frames that made the image above. Beside it:
  - **Pixel** — where the trace is read. **Click the data image** to read it
    at any other pixel.
  - **Bin** — average a 3×3, 5×5 … box around that pixel for a cleaner trace
    to fit (*run's* = the bin set under Trace at the top).
  - **Centre** — back to the localised centre and the run's bin.
  - The **fit results**: baseline F0, amplitude A0, peak ΔF and when, dF/F0,
    rise τ, decay τ, onset shift, area, r². A value that could not be pinned
    down is shown as **—** (see below).
- **Track** *(0.2.182; Kai: "localise them in time and also using the time
  info to really localise in space using gaussian fit")* — the event's Gaussian
  **frame by frame**: a free Gaussian is fitted to every frame of the time
  course whose amplitude stands above the **bar** (× the pre-onset noise; the
  *Track through time* box and its bar are in the parameters at the top),
  seeded from the event's fit. The left plot is each tracked frame's **centre**
  relative to the centre the frames agree on (x blue, y orange, with the
  fitted drift as lines); the right plot the **widths** σx and σy; beside them
  the numbers: how many frames were tracked, the agreed centre ± its SE (and
  how far it is from the single-fit centre), the drift (µm/ms), the growth of
  σ² (µm²/ms) and **D (apparent)** = half of it — what a spreading source shows;
  a stationary one reads 0 within its error. The tracked centres are dotted on
  the **data** tile too (early frames pale, late ones bright). Not localised,
  or no frame above the bar: the pane says so.
- **All confirmed events** (bottom, always shown) — the average of every
  confirmed event's time course on its onset, mean ± SEM, with the fit to the
  mean and the per-event mean ± SEM of peak, decay, rise and dF/F0.
- **Several events at once** — Ctrl/Shift-click, or Ctrl+A for all. The
  spatial part then shows where they are (one colour per trial; grey = not
  confirmed or not localised) with a table of every property (mean ± SEM, SD,
  n — the track's drift, dσ²/dt and D among them) and the **position scatter** (compare it with the precision: a scatter much
  larger than the precision means more than one site). The temporal part shows
  the **pooled** time course of the confirmed ones among them, with its fit.
  This is how to pool across trials.

**Confirming and saving events.** The ✓ in the list — or **Confirmed** in the
header, which acts on every selected event — marks the events you accept. The
localised events start ticked. **The ticks are part of the operation** (op
2.3.0, increment 59 — Kai: "we need some manual inspection to automatic
process and identifications"): **Apply** writes them into the table as the
`confirmed` column (every row stays; `fit_ok` still says whether it was
localised), and **PSDiffusion2D fits the confirmed rows only** — so an event
you untick here is out of the diffusion fit, and the review is recorded in the
graph (re-open the result to see and change it). A command-line run has no
review: `confirmed` is then the localised rows.

**PSDiffusion2D's flags** (increment 59b — Kai: "in command line mode, we
cannot stop for review, we should flag it and leave the user to check through
it, and decide which ones to add to a new group"). When PSDiffusion2D has run
below the table (a batch, or by hand), the dialog reads its per-event check
back: the **own Q** column is each event's own amount as a fraction of the
shared one (orange when flagged — under 3 SE, under half the shared
amount, or, since PSDiffusion2D 4.3.0, the site run to its bound: no release
where the table put it), the note says how many were flagged and by which result, the
whole-recording band of a flagged event is orange, its caption says why, and
**Flagged only** lists just those. Nothing is unticked for you: look at each,
untick the ones that are not releases, Apply — a new `_psloc` whose
`confirmed` column is your decision — and run PSDiffusion2D again on it.
**New group** (a name, then **Save as a new group**) saves the confirmed
events as items, as below, and puts them together in a new set of that name,
the group you chose, ready for EventStats and TrialStats.

**Save confirmed events** saves each confirmed
event as an **item of its own, under its trial's event table** (the EventItems
operation): its time course and fit, with every property in its metadata — the
track's agreed centre, drift and D among them — and
the pixel and bin you chose for it. Group those items later — select them in the
tree and make a set (spontaneous, stimulated, one site …) — and run
**EventStats** on the set for its statistics and the onset-aligned average. See
[Event items and EventStats](FIMAS_Manual_EventItems.md).

**Exporting the traces and the numbers.** **Export…** writes what is on screen
to two CSV files for your own analysis — choose the **confirmed**, the
**selected** or **all** events, and one file name; the two files are written
beside each other:

- `<name>_traces.csv` — `t_ms` (from each event's onset), then for every event
  three columns `trial2_event5_data`, `…_fit`, `…_sd` (the trace as read, the
  fitted curve, the SE across the bin's pixels — blank for a single pixel; for
  a shape trace the amplitude's SE from the residual;
  outside a set the columns are `event5_data` …), then `mean`, `sem`, `n` and
  `mean_fit` — the average of the exported traces on their onset and the fit
  to it. Every event of one run sits on the same grid; across trials the grids
  are joined by time, never interpolated, and a cell an event has no sample for
  is blank.
- `<name>_events.csv` — one row per event: `trial`, `event`, `label`,
  `confirmed`, `localised`, then every property the event item carries
  (`T_s`, `x_um`, `y_um`, `precisionx_um`, `sigma_um`, `Amp`, `moved`, `F0`,
  `A0`, `peak`, `rise_ms`, `decay_ms`, `area`, `amount`, `dF_F0`, the pixel and
  bin the trace was read at, …), then `estimator` (quoted), `not_localised`
  (the reason, quoted), `fit_note` and `tc_note`. A value that is not determined is blank.

Both files open in Excel, R, pandas (`pd.read_csv`) or MATLAB (`readtable`)
without any options.

**Settings.**

- **Estimator** — *auto* (the default: the 2-D Gaussian fit, and where the fit
  does not resolve a point source — its centre leaves the window, its width runs
  to its bound, its centre's SE exceeds its width — the noise-weighted centroid
  of the same image with its propagated SE, provided the image has signal of the
  event's sign at all; the `centroid` column says which placed the event),
  *fit* (the Gaussian alone, width reported as one σ), *elliptical* (σx, σy
  and the angle), or *moment* (the centroid always; its width is biased —
  measured +38 % / −12 %). Measured on the 150920 iGlu spiral: a 0.25 µm
  histogram places 15 of 15 train-locked events under *auto* (9 under *fit*);
  the same samples rendered by *scatter* at 0.05–0.25 µm, 16 of 16 under
  *fit*. Precisions come out 30–120 nm either way.
- **Window radius** — the fit window's half-width in pixels; *auto* sizes it
  from the finder's width and grows it when needed. **max** caps it.
- **Max move** — a fit whose centre lies farther than this many *widths* from
  the finder's position is refused (*the fit moved too far from the seed*); the
  width is the larger of the fitted σ and the finder's σ (at least 1.5 px). On
  a sparse scan the window grows and the fit is recentred once, so a faint
  candidate's fit can walk to a brighter site many σ away (measured on the
  iGABASnFR3 spirals: 17–24 µm). That site may be real — but it is not *this*
  candidate's localisation, and the finder will have a candidate of its own
  there if it is. Default 3; *off* (0) keeps every walk. Every event's move is
  shown in its properties and in the `moved` column.
- **Event frames** — frames averaged from the onset for the position; *auto*
  = up to the decay of the template the finder matched.
- **background** — frames before the onset averaged as the background.
- **Time course** with **before / after** — how many frames around the onset
  the time course covers; *auto* = 2× / 5× the longest decay in the table.
- **Trace** — *pixel* (the default; read at the localised centre, or at the
  pixel you pick) or *shape* (the whole event, weighted by its fitted Gaussian —
  only for localised events). **bin** — the box averaged around the pixel for
  every event (one event's own bin, chosen under its trace, wins). Changing
  Trace or bin redoes the time courses at once.

Measured on planted releases (12 realisations, two sites, decay 12 ms):

| trace | peak (truth 126.7 / 70.8) | decay (ms) |
|---|---|---|
| one pixel | 10–12 % high — a single pixel reads the peak of the noise | 12.5 / 12.0, spread 8–19 ms at the dimmer site |
| 3×3 bin | the average over the 3×3 (107.5 / 67.4) | 12.1 / 12.1 |
| shape | 127.7 / 70.7 | 12.2 / 12.3 |

So a bin gives the decay back at the price of a peak that is the spatial
average; the shape trace is unbiased and the least noisy for localised events.

**Calculate / Apply.** The dialog opens with the fits already done at the
current settings. After changing a setting press **Calculate**; **Apply** saves
four things next to the event table: `<table>_psloc` (one row per event),
`<table>_psloc_tc` (every event's time course), `<table>_psloc_avg` (the
average of the localised ones) and, with *Track through time*,
`<table>_psloc_track` (every event's Gaussian per frame). On a trial set Apply runs through every trial
and makes a set of each. The pixels and bins you chose are part of the recipe.

**Precision, honestly.** The position's ± is propagated from the pixels' own
noise (measured on each pixel's trace), for the fit and the centroid alike —
not from a photon count, which a scan's analog means are not (the old
Thompson formula gave ± 0.01 px on the 150920 bouton). On a **smoothed
reconstruction** — ScanReconstruct's *scatter* or *splat*, a binned or
filtered movie — neighbouring pixels share their noise, and every ± is
inflated by √(pixels per correlation cell), measured on the background
frames' differences (about 7× on a 0.05 µm scatter rendering of a 0.45 µm
PSF; the dialog's properties say by how much on the *pixels* line — 2.6.0; until
then the factor was not shown, only the inflated ±). `image_z` is the event's image
summed over the disc against its noise; `n_missing` the samples the two
spans lacked; `chi2_red` the weighted fit's reduced χ² (≈ 1 when the noise
model holds).

**When an event is not localised,** it keeps its row (so the numbering still
matches the event table) and the status says why. Its time course is still read,
at the finder's position, so you can confirm it for its trace alone.

| status | what it means |
|---|---|
| the fitted width is narrower than a pixel | one bright pixel — noise or a scan artefact, not a source |
| the position is not determined | the centre is known no better than the source's own width — a fit to noise |
| the fitted centre left the window | the fit walked off to something else |
| the fit moved too far from the seed | the fit landed more than *Max move* widths from the finder's position — on a brighter site nearby, most likely; the reason says how far |
| the fitted source sits in a gap of the scan | most of the fitted spot lies on pixels the scan never visited |
| too few valid pixels in the window | a sparse scan with too little data here |
| the fitted amplitude has the wrong sign | a dip where the finder reported a rise |
| the fitted width ran to its bound | the source is no narrower than the region the scan visited — under *auto* the centroid stands in when the image has signal |
| no frames before the onset for the background | the event starts on the first frame |

A value in the time course that could not be pinned down — a rise faster than
one frame, an onset that could be anywhere within a frame, a decay whose
uncertainty is larger than itself — is shown as **—**; the fitted curve is still
drawn. **A0 and the area go with the decay**: A0 is the peak divided by the
model's peak factor, and that factor runs to zero when the rise sits on its
upper bound or the decay is undetermined, so A0 runs away (measured: 5e3 ± 1e3
on a 130-count peak). Both are then **—**, and `amount` (made from the area)
with them; the **peak** — the height the curve actually reaches — is the
robust number and always there.

**Tips.**

- Read the finder's **p_false** with the result. A candidate at p_false ≈ 1 is
  as likely to be noise as an event, and most such candidates are refused
  here — that is the tool working, not failing.
- **Spiral and other sparse scans.** Reconstruct with **ScanReconstruct**
  using **source: pattern** for a movie. The mirror (galvo) source places each
  sample exactly, but between sweeps the same point falls in different grid
  cells, so a cell is empty in some frames — since ScanReconstruct 1.5.0 (149c)
  an empty cell is missing (NaN) and every finder leaves it out; in a
  reconstruction saved before that it reads 0, which the finders took for
  events, and PSLocalisation still reads such a 0 as missing. Cells the scan
  never visits are left out of the fits here, not treated as dark.
- **Tune the reconstruction's pixel size to the spiral.** Spirals of different
  size and pitch need different ScanReconstruct pixel sizes (dx, dy): too fine
  and most cells are empty or hold one sample (single-pixel noise, "narrower
  than a pixel"); too coarse and a release is one or two pixels (nothing to fit
  a width to). Try a few sizes and compare the list's status column. On the
  iGABASnFR3 recordings: the bouton spirals (≈ 5 µm across) at 0.4 / 0.6 /
  0.8 µm gave movies of 13 × 14 / 10 × 10 / 8 × 8 pixels and 2 / 3 / 1
  localised events; the 4ws spirals at 0.4 / 0.8 µm gave 46 × 49 / 24 × 26
  pixels, 743 / 239 candidates and 1 / 6 localised. At 0.4 µm most of the 4ws
  candidates are single-pixel noise ("narrower than a pixel", "centre left the
  window").
- **Check every event you keep.** A localised event at p_false ≈ 1 can still be
  noise that happened to look like a spot — the list, the tiles and the trace
  are there to look at each one; untick what you do not believe.
- **Dim data.** When single events are too weak to fit, bin the trace, or
  select them all: the pooled time course averages the noise down. For
  stimulus-evoked responses, the interval mode below is the other route.
- dF/F0 divides by the raw baseline. A detector offset (a PMT reading well
  above zero with no light) makes it smaller than the true dF/F.

## Interval mode — stimulus-locked windows on a movie

**What it does.** Finds the precise location of one or more bright spots in each
chosen time interval, and reports each spot's centre, width, brightness, total
intensity, how precisely the centre is known, and the fit residual.

**When to use it.** Pinpointing release sites or bright puncta over a series of
stimulus intervals — one spot or several at once.

**Detect events first** *(0.2.182; Kai: "probably better to do event detection
first, this should provide a mask for location to further localise in space
and time")*. When the transients are not stimulus-locked — a large field of
cells each flashing in its own time — there are no intervals to type. The box
under the region list runs **Eventfinder2D** on the movie at the **criterion**
you set (5 permissive, 6 the default, 7 strict), over the whole field or, with
a region selected, inside it — **as its pixels** (the scale-space search at
each) or **as one trace** (the region's mean is one trace, one event per
transient of it: a cell, a bouton; `roi_mode: trace`, see the Eventfinder2D
manual). The table goes under the movie in the tree and the **event-mode
dialog opens on it**: every event localised in its own window and tracked
through time, each fit in its own panels, Apply saving them; this dialog stays
open, pointed at the movie. An uncalibrated movie is searched in pixels (σ 1–4
px). The note under the button says what was found or why nothing was.

**Output.** A dense item, `<name>_psloc`, indexed by **source**, **interval**
and parameter, in pixels — not a point table; `emit_table` adds a localisation
table (µm, seconds) beside it. *(0.2.181, op 2.4.0:)* a second item,
`<name>_psloc_img`, x × y × interval × {data, model}, holds what each
interval's fit **saw** — the background-subtracted interval image — and the
Gaussians it **found**, summed over the frame (a quiet interval, skipped, keeps
its image and an empty model); it is what the dialog's Calculate shows, and in
the viewer it is an image with an interval and a data/model navigator. Per spot: centre
(Cx, Cy), width (sigma, or sigmax/sigmay/angle for an elliptical fit), peak
amplitude, integrated intensity, the centre uncertainty (dCx, dCy), the width,
angle (elliptical) and amplitude uncertainties, and the residual. On the *fit* /
*elliptical* estimators the uncertainties come from the fit's own covariance;
the *moment* estimator reports analytic photon-statistics estimates.

The dialog also has a **data-item selector** (with a thumbnail) at the top so you
can switch which movie you analyse, and a **timing trace plot** that shows the
chosen intervals as shaded bands. *(0.2.175, Final Pass Principles §9:)* the
parameters and the seeds stand beside a **Result** box that says what Apply will
localise — the intervals, their length, the sources (found, or seeded) — and the
timing tool's and the seeds' messages; the button row is under them and the
timing tool under the row, taking the rest of the height (the row was at the
bottom of the dialog, under a line of text).

**Choosing the intervals (timing tool).** The timing tool is shared with
PixelStimLogic since §3.6 increment 49 (`StimTimingTool`, one widget for every
stimulus-locked analyser); what you see and do here is unchanged. Pick a
**Source** for the timing trace:

- **Manual** / **Image mean-T** — the movie's own average brightness over time.
- **Aux channel** — an electrophysiology / stimulus / trigger trace recorded with
  the image (listed automatically when the file carries auxiliary channels).
- **Import ASCII…** — load an external 1- or 2-column (time, value) text trace,
  e.g. an ephys recording exported from another program.

Then either type the interval starts directly, click the **detect** icon (finds
the response peaks on the trace and adds a baseline window before the first one),
or turn on the **cursor** icon (*Click the trace to add a start*) and click the
trace to drop a start; the **clear** icon removes them all. The bands update live so you can see exactly which stretch of
the recording each measurement uses. *Detect prominence* and *min spacing* tune
how sensitive the peak finder is.

When the movie carries timing information, the trace, the interval starts, and the
durations are all shown in **real time units** (e.g. ms) rather than frame numbers;
otherwise they fall back to frames. Apply saves a new result the first time; after
that **Apply — update tree** updates the same result in place and **Apply — new**
keeps it and makes another (as in the Phasor dialog).

**Calculate and the interval tiles** *(0.2.181; Kai: "no calculate and cannot
view the detected events in the dialog").* **Calculate** runs the localisation
without saving anything. The **Intervals** column to the right of the timing
tool then shows one row per interval: the **data** tile (the interval's image
with its background taken off, on its own scale) beside the **model** tile
(the fitted Gaussians, on the same scale), every source's centre marked with a
cross and its width with an ellipse in the source's colour; and the **Result**
box lists, under the Apply line, a column per interval × source — Cx, Cy, the
width (σ, or σx, σy and the angle for an elliptical fit), Amp, Int and the
residual; an interval the localisation skipped (quiet) or could not fit shows
dashes. Change a parameter and the result is marked *(parameters changed since
— Calculate again)*; **Apply** keeps what Calculate showed when nothing has
moved, and recomputes otherwise, so what is saved is never something you did not
see. Opened on a saved result (Alt+double-click it in the tree), the same tiles and
numbers show that result; a result made before 0.2.181 has no interval images
— Calculate again to see them.

**Dialog parameters.**

- **Starts** (in the timing tool) — the frames at which each measurement window begins.
- **Interval** — how many frames to average per window.
- **Baseline** — frames before the first interval used as the noise
  reference and the first interval's background.
- **Bg** / **Per-interval background** — when on (default),
  each interval subtracts its own freshly-measured background (this many frames
  just before it), which tracks drift; off uses the single baseline image.
- **Edge (px)** — how many border pixels to ignore (avoids edge artefacts).
- **Estimator** — *moment* (fast centroid, the default here), *fit* (precise round
  Gaussian), or *elliptical* (fits an ellipse with width along x, width along y,
  and angle).
- **Joint fit** (*fit*/*elliptical* with several spots) — what to do when spots
  sit close enough that their fit windows overlap: *auto* (default) fits each
  group of overlapping spots **together** as a sum of Gaussians, so neighbours
  stop stealing each other's photons, while isolated spots keep their own
  independent fit; *on* fits all spots in one joint model; *off* fits every
  window independently (the pre-1.5 behaviour).
- **Auto sources** — how many spots to find automatically when you don't pick any.
- **Window radius (px)** — the box (in pixels) fitted around each spot;
  0 lets it choose (whole image for a single auto spot, otherwise it splits the
  spacing between spots).
- **Region (restrict search)** — pick a region from the list, or draw one
  (Rect / Ellipse / Polygon / Freehand), to look for sources only inside it
  (row 0 = whole image). Useful to ignore a bright structure elsewhere in the field.
- **Source seeds** — the three icon buttons under the seed list *(0.2.181;
  Kai: "iconise buttons"; the words are in their tooltips)*: the **crosshair**
  arms *Pick on image* — click each spot on the picture to drop a numbered green
  marker; those become the spots to localise (overriding the auto count); the
  **curling arrow** removes the last seed; the **bin** clears them all.
  Seeds are places on the x–y image: a click while the panel shows another
  picture of the item (x against T, x against z) is not taken, and the dialog says
  so (until 0.2.172 it was taken with its frame as y).

**Tips.** Brighter spots localise more precisely (smaller dCx/dCy). Keep spots
away from the image edge, or increase the edge allowance. For several spots, pick
them by clicking so each is fitted in its own window; if two spots visibly touch,
use the *fit* or *elliptical* estimator and leave **Joint fit** on *auto* so they
are unmixed in one shared fit. The integrated intensity is
the total signal in the spot; the amplitude is its peak height. If a spot sits on
a noisy or uneven background, raise the noise floor (`noise_floor`, an absolute
level, and/or `noise_k`, a multiple of the background noise; batch-only, below)
so only the real spot is measured.

**Batch-only settings.** `plane` and `channel` choose which plane and channel
of the movie to localise on (a FLIM movie is used as its intensity, summed over
the decay). The interval dialog has no control for them yet and uses the first
of each. `noise_floor`, `noise_k`, `skip_k` and `fix_centre` have no control
either: the dialog runs them at their defaults (no floor, a quiet interval
skipped at 2× the baseline SD, centres free).

<!-- examples:begin PSLocalisation -->
## Worked examples on the template data kit: PSLocalisation

No worked example on the kit yet.

<!-- examples:end PSLocalisation -->










**A missing sample in interval mode** (NaN — Align's uncovered band, a bad frame) is left out *(2.5.2)*:
the interval, background and baseline images are each pixel's mean over the frames that measured it (missing where
none did), the noise reference — the baseline image's SD, which sets `noise_k`'s floor and `skip_k`'s gate — is over
the measured pixels, and a missing pixel is no candidate source and no sample of a fit. Until 2.5.2 one missing pixel
of the baseline made the threshold NaN and every interval came back empty. `noise_k` with a baseline that measured
fewer than 2 pixels is refused with the reason.

<!-- parameters:begin PSLocalisation -->
## Parameter reference: PSLocalisation 2.6.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `baseline_dt` | integer | `100` |  | Frames before interval 0 averaged for the baseline/noise reference (and interval-0 background) |
| `bg_dt` | integer | `20` |  | Frames before each later interval averaged for that interval's background (per_interval_bg) |
| `channel` | integer | `0` |  | Interval mode: the channel of the movie to localise on (event mode uses each event's own channel) |
| `confirm` | array | `[]` |  | Event mode: the review's departures from the default (confirmed = localised), [{trial, row, on}] - row 0-based in the event table, trial 0 outside a set. Written by the dialog's tick boxes; PSLocalisation writes them into the table's `confirmed` column (what PSDiffusion2D fits), EventItems saves the confirmed events |
| `edge_allowance` | integer | `5` |  | Pixels excluded at each image edge |
| `emit_table` | boolean | `false` |  | Also emit a localisation TABLE child (§3.9 producer): one point row per fitted source-interval — x/y in physical um with the source grid in the bin specs, T in seconds, widths/amplitude/SEs as parameter columns with their relations (precisionx = UncertaintyOf x, ...) |
| `event_bg` | integer | `10` |  | Event mode: frames before each onset averaged as that event's background |
| `event_frames` | integer | `0` |  | Event mode: frames averaged from each event's onset for its position; 0 = auto (the frames up to the template's decay, at least 2) |
| `event_joint` | boolean | `true` |  | Event mode: events released at the same time (onsets within half the event's frames) whose windows reach each other are fitted TOGETHER, each with the others' Gaussians in its fit, so a neighbour does not pull its centre or widen it; their shape traces are solved together too. Off: each event alone, as before 2.6.0 |
| `event_max_move` | number | `3` |  | Event mode: refuse a fit whose centre moved more than this many widths (the larger of the fitted and the seed sigma) from the finder's position; 0 = never |
| `event_max_radius` | integer | `25` |  | Event mode: the largest window half-width auto may choose, pixels |
| `event_radius` | integer | `0` |  | Event mode: fit window half-width in pixels; 0 = auto (3 sigma of the seed, grown for a wide source or a sparse scan) |
| `fit_radius` | integer | `0` |  | Per-source window radius in pixels; 0 = auto (whole image for a single auto source, else half the nearest-source spacing) |
| `fix_centre` | boolean | `false` |  | moment mode: hold each source centre at its seed instead of the local centroid |
| `interval_dt` | integer | `20` |  | Frames averaged per interval |
| `interval_starts` | array | `[200,366,466,566]` |  | Frame index of each interval start (first = baseline) |
| `joint` | string | `"auto"` | `auto`, `off`, `on` | fit/elliptical multi-source: fit sources with overlapping windows JOINTLY as a sum of Gaussians (auto = cluster by window overlap; on = one joint fit of all sources; off = independent windows). Ignored for method=moment |
| `max_sources` | integer | `1` |  | Event mode: the release sites one event's window may hold, its own included. Past 1 the fit's residual is searched for more, each kept only when it pays for its parameters (BIC), stands 3 SEs above 0 and lies 2 widths from every other source - and reported as a row of its own (source 1, 2, ...) |
| `method` | string | `"auto"` | `auto`, `moment`, `fit`, `elliptical` | auto = on an event table the fit, and where the fit does not resolve a point source (its centre leaves the window, its width runs to its bound, its centre SE exceeds its width) the noise-weighted centroid of the same image with its propagated SE (40b; the `centroid` column says which) — moment on a movie; moment = noise-weighted centroid/second-moment; fit = NLLS 2D Gaussian (isotropic report); elliptical = NLLS with sigmax,sigmay,angle |
| `n_sources` | integer | `1` |  | Number of sources to auto-locate per interval when no seeds are given |
| `noise_floor` | number | `0.0` |  | Absolute floor: background-subtracted values <= this are excluded |
| `noise_k` | number | `0.0` |  | Noise-relative floor: adds noise_k * std(baseline image) to the floor |
| `overrides` | array | `[]` |  | Event mode: per-event time-course pixel / bin, [{trial, row, x, y, bin}] (x, y in um; row 0-based in the event table; trial 0 outside a set). Written by the dialog when you pick a pixel |
| `per_interval_bg` | boolean | `true` |  | Subtract a fresh background image per interval (bg_dt frames before it); false = subtract the single baseline image |
| `plane` | integer | `0` |  | Interval mode: the Z plane of the movie to localise on (event mode uses each event's own plane) |
| `rois` | array | `[]` |  | Optional region ROI(s) on the XY plane; when present, sources are searched and fitted only inside the mask |
| `seeds` | array | `[]` |  | Explicit source centres [[x,y],…] in pixels; overrides n_sources (N = seed count) |
| `skip_k` | number | `2.0` |  | Skip an interval (all-NaN) when its peak <= skip_k * std(baseline image); 0 disables |
| `tc_bin` | integer | `0` |  | Event mode: box radius around the time-course pixel (0 = the pixel alone, 1 = 3x3, ...) |
| `tc_post` | integer | `0` |  | Event mode: time-course frames after the onset; 0 = auto (5 x the longest template decay, at least 20) |
| `tc_pre` | integer | `0` |  | Event mode: time-course frames before the onset; 0 = auto (2 x the longest template decay, at least 10) |
| `tc_source` | string | `"pixel"` | `pixel`, `shape` | Event mode: the time course read at a PIXEL (the localised centre, else the finder's position) averaged over a tc_bin box, or the whole event SHAPE-weighted by its fitted Gaussian |
| `time_course` | boolean | `true` |  | Event mode: measure each event's time course and fit rise/decay (peak, decay, amount, dF/F0) |
| `track` | boolean | `true` |  | Event mode: TRACK each event through time - a free Gaussian fitted to every frame of its time course whose amplitude stands above track_snr x the pre-onset noise, seeded from the event's fit: the per-frame centres and widths (the `_psloc_track` item), the centre the frames agree on with its SE (track_x, track_y), the drift (drift_x, drift_y, um/ms) and the width's growth (dsig2_dt, um^2/ms; D_track = half of it) in the table |
| `track_snr` | number | `3` |  | Event mode: a frame is tracked when its shape-weighted amplitude is above this many times the pre-onset noise of that amplitude |
<!-- parameters:end PSLocalisation -->

<!-- speed:begin PSLocalisation -->
## Speed and threads

**Runs on one core** — the events are localised one after another on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end PSLocalisation -->

## Design & implementation

### Event mode (op 2.0.0, §3.6 increment 39, 2026-09-23)

**Why a second mode.** Measured before it existed (claude/stage3-6-increment39-
pslocalisation-brief.md, 12 planted realisations of the bouton scene): the only
way to feed events to 1.5.0 was as N intervals × N seeds, and every site was
then also "localised" in the intervals of the *other* events — 57 of 58 such
cells came back finite, 1.6 µm off, indistinguishable from real rows. Fitting
each event in its own window instead gave 0.004 / 0.008 µm against the finder's
0.052 / 0.103 µm, and σ 0.184 / 0.428 µm for a planted 0.18 / 0.42 (finder
seed 0.20 / 0.20).

**Input.** An event table (`items/event_table.h`, `is_event_table`). The movie
is its first ND parent (`psloc_movie_of`); a table without one is refused with
a reason. The event's plane and channel come from its `z` and `channel`
columns (plane = (z − z0)/dz with the finders' fallback dz 1, z0 0 — a z the
movie does not have is refused, not read from plane 0); the inner axis is
summed, so a FLIM movie is localised on its intensity. `trial_mode` stays
**Map**: through a trial set of event tables each member is localised on its
own movie, and pooling across trials is the dialog's (one derived set per
output: four with `track`, three without).

**Engine** — `core/math/detect/event_localise.{h,cpp}` (`fimas::psloc`), no
Qt, no DataStore; the op and the dialog call the same functions.
- `localise_window` — the single-window localiser, **moved verbatim** from the
  plugin (the interval mode now calls it too), plus: non-finite pixels skipped;
  `fit_all_pixels` (event mode) gives the NLLS every valid pixel, negative
  ones included, so the noise is not half-rectified; **the ellipse is reported
  canonically** with θ ∈ (−π/4, π/4], so σx is the width along the axis nearer
  x — (σx, σy, θ) and (σy, σx, θ+π/2) are the same shape, and the optimiser's
  choice depended on its start (measured: a planted 0.30/0.15 µm at 0.6 rad came
  back 0.15/0.30 at −0.99).
- `localise_event` — window = round(seed) ± r, r = ⌈3·max(seed σ, 1.5 px)⌉,
  grown in 2-px steps while it holds < 25 valid pixels, and refitted once
  around the first fit when 3σ_fit > r (the finder's σ runs low for broad
  sources). Image = mean(onset … onset+n_event−1) − mean(n_bg frames before).
  **Valid pixel** (40b) = present in at least half of the event frames and of
  the background frames, a sample being missing when non-finite or 0 on a pixel
  whose visited values sit more than 5 noise SDs above 0 (ScanReconstruct fills
  unvisited cells with 0). Refusals, each with its
  `why`: seed/plane/channel/onset outside the movie; onset 0; fewer than 6
  valid pixels; no signal; centre outside the window; wider than
  `event_max_radius`; the width on its bound (half the valid pixels' span +
  0.5 px, 40b); **narrower than √(1/12)
  px** (a point-sampled Gaussian fitted to anything a pixel integrates cannot
  be narrower — it is one bright pixel); wrong sign for the polarity; **centre
  SE ≥ min(σ_narrow, r/2)** (a fit to noise); **coverage** = Σ_valid g / 2πσxσy
  < 0.25 (a narrow fit centred in a scan gap is supported by its tails alone,
  and the per-frame solve then divides by a tiny Σg²); **moved > `max_move_sigma`
  × max(σ_fit, σ_seed, 1.5 px)** from the seed (increment 40; the reason
  carries the numbers, "… (24.3 px = 12.1 widths)", and `psloc_fail_code`
  matches the reason by prefix). `EventFit::move_px` holds the move for any
  fit.
- Time course — two traces, one reported (`tc_source`):
  - **shape** (localised events only): with the unit-peak model g fixed,
    a_f = Σg·(F_f − B)/Σg² per frame, SE from the residual; F0 = Σg·B/Σg
    (B = background mean). Its fit always gives `amount`.
  - **pixel** (the default; Kai 2026-09-23: "temporal should allow pixel
    selection (default to localised center, but the user may wish to have
    binning to obtain better trace for fitting)"): the mean of F_f − B over
    the valid pixels of a (2·bin+1)² box around the localised centre — the
    finder's position when not localised, or the event's own pixel
    (`EventSpec::tc_px/tc_py/tc_bin`, from `overrides`). SE = the spread over
    the box / √n (none for one pixel). When the pixel was never visited by the
    scan, the nearest visited one within the window's reach is used and
    `tc_note` says so. Every event with a visited pixel has a trace, localised
    or not.
- `fit_timecourse` — VARPRO with nonlinear {t0, τr, τd} (bounds ±3 dt,
  [0.1 dt, span/2], [0.5 dt, 3·span]) and linear {A0, c}; six starts. Model
  a(t) = c + A0(1 − e^−(t−t0)/τr)e^−(t−t0)/τd — the finders' template shape.
  Peak at t0 + τr·ln((τr+τd)/τr); area = A0·τd²/(τr+τd); amount = 2πσxσy·area/dt.
  **Reported NaN** (the model keeps the fitted value, so the curve is still the
  fit; `note` says which): a rise on either bound; a decay on either bound; a
  rise or decay whose SE exceeds it; an onset whose SE exceeds a frame; and
  (increment 40) **A0, dA0 and area when the rise is on its upper bound or the
  decay is NaN** — the peak factor (1 − e^−tp/τr)e^−tp/τd → 0 and A0 = peak /
  factor runs away (5e3 ± 1e3 on a 130-count peak). `A0_fit` keeps the drawn
  value; `peak` stays.
- **More than one source (2.6.0)** — in `localise_event`, after the single fit
  and before auto's centroid (a pair fitted as one Gaussian "does not resolve a
  point source"; the joint fit is what resolves it): the event (from its seed when
  it has companions, else from its fit) and its companions that reach the window
  (`dist(centre, window) ≤ 3σ`; not within `kMinSepSigma` = 2 widths of a source
  already taken) are fitted by `fit_multigaussian2d_held` over the window's valid
  pixels with each pixel's noise as the weight — a companion centred outside the
  window held at its start (only its amplitude), amplitudes non-negative. With
  `max_sources` > 1: the residual's matched-filter peak (the event's width) at least
  one width from every source, the fit repeated with a free source there, kept when
  Δχ²/k² > 6 ln n (k the correlated-pixel factor), A > 3·k·dA, its widths ≥ √(1/12)
  px, inside the window, its position determined, 2 widths from every other source
  and the event still in the window; else the search stops (the note says why). The
  event is the first source (canonical ellipse, SEs × k, `spatial_refusal` again):
  where the joint fit puts off an event the single fit held, the single fit stands
  (said); where nothing is left at a candidate that had walked, *its light is a
  neighbour's*. The other sources' fits are `EventFit::joint` (`joint_kind` 0 held,
  1 free, 2 found) and the found ones `added`. The shape trace solves (GᵀG) a = Gᵀd
  per frame over every source's unit profile (one source: the formula above, to the
  bit); the track subtracts each other source at its frame amplitude before the
  frame's fit. `psloc_companions` (`psloc_event_table.cpp`) pairs the events sorted
  by onset (|Δonset| ≤ half the event's frames; reach `rad_i + 3σ_j`; not within 2
  widths) and gives each companion its spatial-only fit when that stayed within a
  width of its seed, else its seed; `psloc_run` localises each found source as an
  event (companions: the event's fit and that fit's other sources; `max_sources` 1)
  and appends it with `src_row`, `source`; one whose own localisation fails is
  dropped and counted in the note. `psloc_refit` uses the run's spec, so the dialog
  shows the op's fit.
- `pool_timecourses` — mean, SEM and n on the **union** of the traces' spans at
  the finest step (others linearly interpolated; a trial's span is set per
  table, so the first trace's grid would cut the others' ends off), and the
  model fitted to the mean.

**Outputs** — `core/items/psloc_event_table.{h,cpp}` (shared with the dialog):
- `<table>_psloc` — conformant ScatterTable, one row per event (1:1 with `max_sources` 1 — past 1 a source found in an event's window adds a row after the table's — `src_row`
  G2 back to the event table): core x, y (µm, NaN when not localised), z, t
  (constant 0), T (the finder's onset + the fitted shift when determined),
  channel (source names in value_names); `T_detect`, `x_detect`, `y_detect`,
  `criterion`, `p_false` (QualityOf criterion), `fail` (code, value_names =
  the reasons), `fit_ok`, `confirmed` (59: the review — `fit_ok` unless the
  `confirm` departures say otherwise; what PSDiffusion2D fits); `sigma` (WidthOf x) or `sigmax`/`sigmay` (WidthOf
  x / y) + `angle`; `precisionx/y` (UncertaintyOf x / y), `dsigma` (or
  `dsigmax/y`), `Amp`, `dAmp`, `Int`, `res` (QualityOf Amp), `coverage`,
  `moved` (µm from the finder's position, for any fit, refused or not),
  `centroid` (40b: 1 when the centroid placed it), `image_z`, `F0`;
  `peak`, `t_peak`, `rise`, `decay`, `ddecay` (UncertaintyOf decay), `r2`
  (QualityOf decay), `amount` (localised only), `dF_F0` — the time-course
  columns for every event whose trace fitted; *(2.6.0)* `source` (0 the event's
  own; 1, 2, … found in its window, rows after the table's), `n_sources` (its
  event's count), `n_joint` (the other sources it was fitted with); `tc_x`, `tc_y`, `tc_bin`, `tc_n`
  (where the trace was read); `trial`, `trial_item` constant (copied from the
  event table; an empty table keeps them).
- `<table>_psloc_tc` — every event's trace (not only the localised ones):
  PARAMETER {data, model, sd} × event (SPATIAL_FAST) ×
  TEMPORAL (ms, origin −n_pre·dt so 0 is the onset). One grid per run: n_pre /
  n_post auto from the longest template decay in the table (2× / 5×, ≥ 10 /
  ≥ 20, ≤ 400). An empty table gives one NaN event.
- `<table>_psloc_avg` — PARAMETER {mean, sem, model, n} × TEMPORAL over the
  localised events.
- *(2.5.0)* with `track`, the table also carries `track_x`, `track_y` (µm; the
  1/SE²-weighted centre of the tracked frames), `track_x_se`, `track_y_se`
  (UncertaintyOf), `drift_x`, `drift_y` (µm/ms, a line through the centres
  against t), `dsig2_dt`, `dsig2_dt_se` (µm²/ms, a line through σx·σy),
  `D_track` (= dsig2_dt / 2) and `track_n` (frames accepted; NaN columns when
  no frame was) — and `<table>_psloc_track`: PARAMETER {x, y, sigmax, sigmay,
  angle, amp, x_se, y_se, ok} × event (SPATIAL_FAST) × TEMPORAL (ms from the
  onset, the `_psloc_tc` grid), NaN where a frame was not tracked. The track
  (`event_localise.cpp`, block c): the frame's amplitude bar is the SD of the
  shape-weighted amplitude over the pre-onset frames (≥ 3, else the trace's
  own sd); a frame above `track_min_snr` × bar with ≥ 6 valid pixels is fitted
  by `localise_window` from the event's centre (isotropic or elliptical as the
  event's fit), accepted when it converged inside the window with a width
  under half of it and a positive amplitude; `fimas::fit::fit_line`
  (`line_fit.h`) gives the drift and the growth with their SEs.
- The run note (on the table): events, localised, the refusals by reason, how
  many are confirmed and what the review changed ("2 confirmed (the review: 1
  localised rejected, 1 not localised confirmed)", or "(= localised: no
  review)"), the time-course span, the average's fit.
- `confirm` (59) is defined once with the other event-mode keys
  (`psloc_event_schema_members`), so PSLocalisation and EventItems read the
  same ticks; the dialog's `build_params` carries them.
- **CSV export** (`psloc_export_csv`, increment 40): `<base>_traces.csv` on the
  union of the chosen events' grids (matched by time to 1e-6·dt, never
  interpolated; blank where an event has no sample) with the pooled mean / SEM
  / n / fit, and `<base>_events.csv` from `psloc_event_properties` — the same
  map the event item's metadata is filled from, so the three carry the same
  numbers. Blank for NaN, text quoted; `std::runtime_error` names the file that
  could not be written.

**Parameters (event mode).** `method` (`auto` = the fit here, the centroid
where it does not resolve a point source; 40b), `event_frames`
(0 auto), `event_bg` (10), `event_radius` (0 auto), `event_max_radius` (25),
`event_max_move` (3 widths; 0 = never refuse for the move), `time_course` (true), `tc_pre`, `tc_post` (0 auto), `tc_source` (`pixel` |
`shape`), `tc_bin` (0), `overrides` ([{trial, row, x, y, bin}] — one event's
own pixel in µm and bin; `trial` is the event table's trial number, so one
parameter set carries the choices for every trial of a set). The event-mode
members of the schema and their help are ONE definition
(`psloc_event_schema_members`, `psloc_event_help_sections`) shared with
EventItems. `help_text()` documents every key of both modes (the pipeline
contract test).

**Dialog** — `PSLocalisationEventsDialog` (`tools/fimas_viewer/src/
pslocalisation_events_dialog.{h,cpp}`), chosen by the launcher when the input
is an event table or a trial set whose first trial in play is one; a movie
still gets `PSLocalisationDialog`. §8 frame (Calculate runs the real op as the
preview of the first trial; Apply maps through the set). Second pass (Kai,
2026-09-23: "cycle through them to manually check the fitting in 2D (spatial)
and 1D (temporal) … the time course should sit in the same dialogue but a
different axis"): one window — the list (✓ column, extended selection), a
header (Prev / Next, the event, Confirmed), and a vertical splitter of five
group boxes: Whole recording, Spatial (data / model / residual tiles, x / y profiles, the
properties), Temporal (the trace as points + the fit as a line, the background
and event-frame bands; beside it the pixel, this event's bin, Centre, and the
fit results), Track and All confirmed events (mean ± SEM + fit, per-event stats). The
text columns scroll rather than clip. The dialog runs `psloc_run` over every
listed table at open, on Calculate and when Trace / bin change (0.4–0.6 s on
the real recordings), and re-runs the selected event with `psloc_refit(…,
keep_images)` for the tiles — the calls the ops make. A click on the data tile
or a bin change stores an override keyed (the table's trial number, row) and
refits that row into the run, so the list, the pools and the average follow;
`build_params` = the global settings + `overrides`, so Apply's recipe replays
the traces on screen. The ✓ state is stored as set by the user (not as a
departure from the default), so it survives a recompute that changes what is
localised; **Save confirmed events** runs EventItems synchronously on the
dialog's input (the set, or the table) with `build_params` + `confirm` and
emits `op_applied`. It refuses while the settings are stale (what is saved must
be what is on screen) and asks before adding a second copy beside event items
already under the tables.

**Measured (sandbox, 2026-09-23).** 12 planted realisations, events from
Eventfinder2D: position error 0.0055 / 0.0087 µm (reported precision 0.0048 /
0.0087), σ 0.179 / 0.419 µm (0.18 / 0.42), decay 12.2 / 12.3 ms (12), rise 0.98
/ 1.07 ms (1), peak 127.7 / 70.7 (126.7 / 70.8), amount and dF/F0 within 1 %;
24 of 32 finder rows localised — all 24 planted events, none of the 8 extras.
With every third column unvisited: 0.008 / 0.012 µm. The time-course sources
(same realisations): one pixel reads the peak 10–12 % high and the decay at
12.5 / 12.0 ms with the dimmer site spread over 8.1–18.6 ms; a 3×3 bin gives
12.1 / 12.1 ms and a peak that is the 3×3 average (107.5 / 67.4); the shape
trace 127.7 / 70.7 and 12.2 / 12.3 ms. iGABASnFR3 spirals
(Femtonics, 2026-02-26 and 03-06): Eventfinder2D at defaults on the pattern
reconstruction finds 32 candidates over the six bouton trials and 743 over the
three 4ws trials, nearly all at p_false ≈ 1; 1 and 1 are localised. The
evoked response in those recordings is visible only pooled over the whole
spiral (z ≈ 6 on bouton trials 1–2). With Eventfinder2D max σ 3 µm on the
bouton trials: 34 / 25 / 17 candidates at 0.4 / 0.6 / 0.8 µm pixels, 2 / 3 / 1
localised; 4ws at the finder's defaults, 0.4 / 0.8 µm: 743 / 239 candidates,
1 / 6 localised — the spirals need their reconstruction tuned, as Kai said.
The dialog redoes every run of the 743 in about 3 s (the engine, 1 s per
trial of ~250 events). The list is sized once per fill: with the columns on
ResizeToContents every inserted cell re-measured its whole column, O(n²) —
168 s to refill those 743 rows.

**Tests** (`tests/core/test_pslocalisation.cpp`, event mode): canApply on a
table; each event in its own window against planted truth (position, σ, decay,
peak, dF/F0, amount, fitted T, the three outputs, src_row, trial constants,
relations); the elliptical angle (event and interval mode); unvisited pixels
excluded; refusals keep their row and say why, and an empty table; a table
without its movie refused; time-course bounds are not estimates; pooling on the
union grid; the pixel, bin and shape traces against planted truth; the
interval mode reads its channel and sums the inner axis; a ring of data around
a gap; one bright pixel (refused, its trace still read at the seed); noise
candidates report nothing undetermined; EventItems (each confirmed event a
child with its trace and properties; confirmations and own pixels recorded and
replayed, an override for another trial ignored; through a set each trial's
events under its own table); EventStats (the table and the onset-aligned
average; localised_only; a set that is not events refused). Each was shown to
fail with its fix removed. The dialog: the offscreen harness `gui39.cpp`, 53
checks, three of them mutation-checked.

### Interval mode

*(bug-fixed 2026-06-05; noise floor 2026-06-08; backend fit v1.2.0 2026-06-09; fine pass v1.3.0; rich GUI + ROI restriction v1.4.0 2026-06-17; joint overlapping-PSF fit + Hessian covariance SEs v1.5.0 2026-08-23; **2.0.0 2026-09-23: plane / channel / inner-axis sum, the shared core localiser, canonical ellipse angle, `method: auto`**; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting); a step that leaves out `per_interval_bg` or `edge_allowance` re-opens at the operation's defaults, on and 5 (the dialog read off and 0); 0.9.111 (160g, the review of 160f; the operation unchanged): a recorded `plane`, `channel`, `fix_centre`, `noise_floor`, `noise_k` or `skip_k` other than its default re-opens "Not fully restored", naming it, and *Apply — update tree* asks (the form has no field for them); moved from one result onto another whose step has the same text (a batch's `{}`), the dialog restores the second - it kept the form edited on the first, under "restored", and the update rewrote the second with no question)*

**Purpose.** Localise one or more point sources (synaptic release sites / bright
blobs) per time interval by fitting a 2-D Gaussian → centre, width, amplitude,
integrated intensity, localisation precision, and a fit residual.

**Inputs / outputs.** Input: XYT (>3 in X, Y, frames). Output is a parameter
table with a **dedicated source axis**:
`PARAMETER(P) [inner] × source(N) [SPATIAL_FAST] × interval(ni) [TEMPORAL]`,
read as `out->at(k, 0, 0, ii, 0, p)` (source k, interval ii, parameter p). All
centres/widths are in **pixels** (datainfo dX/dY carry the physical scale).
- isotropic (`moment`/`fit`, P=10): `Cx Cy sigma Amp Int dCx dCy dsigma dAmp res`
- elliptical (`elliptical`, P=14, v1.5.0 — `dangle` inserted before `dAmp`, so
  `dAmp`/`res` moved from 11/12 to 12/13):
  `Cx Cy sigmax sigmay angle Amp Int dCx dCy dsigmax dsigmay dangle dAmp res`

**Algorithm.** Per interval: average its frames; subtract a **background image**
(per-interval — `bg_dt` frames before each interval, MATLAB's behaviour — or a
single global baseline when `per_interval_bg=false`); optionally **skip** quiet
intervals whose peak ≤ `skip_k·σ_baseline` (MATLAB's 2× gate). Then localise each
source on its window:
- **moment** (default in this mode): centroid `Cx,Cy`, `Int = Σ(v−bg above floor)`,
  `σ = √(⟨r²⟩/2)`, `Amp = Int/(2πσ²)`.
- **fit**: core/math/fit 2-D Gaussian NLLS (`fit_gaussian2d`), reported isotropic
  (`σ = √(σxσy)`).
- **elliptical**: the same NLLS, reporting `σx, σy, angle`.

**Sources.** `seeds:[[x,y],…]` names explicit per-source centres/windows
(N = seed count); the localiser refines from each seed inside its window
(`moment + fix_centre` holds the centre at the seed). With no seeds, the N
brightest well-separated local maxima are auto-detected (`n_sources`). Each
source gets a window (`fit_radius` px; 0 = auto: whole image for a single auto
source, else half the nearest-source spacing).

**Joint overlapping-PSF fit (v1.5.0, `joint`, fit/elliptical only).** Sources
whose windows overlap can no longer be fitted independently — each single
Gaussian would absorb its neighbour's photons. With `joint:"auto"` (default) the
windows are clustered by rectangle overlap (union-find) and each ≥2-member
cluster is fitted **jointly** as a sum of elliptical Gaussians over the union
pixel set (each shared pixel entering once): `MultiGaussian2DModel` in
`core/math/fit/gauss_models.h` — 5 nonlinear params per source
(x₀,y₀,σx,σy,θ), the K amplitudes linear via VARPRO with **non-negativity** (so
overlapping sources cannot cancel). Per-member initial values are the window's
weighted centroid + second moments. Isolated sources keep the single-source
path unchanged; `"on"` forces one joint fit of all sources; `"off"` restores
fully independent windows. A failed joint fit falls back to the independent
fits for that cluster. `res` for a jointly fitted source is the RMS over its
own window against the **summed** cluster model.

**Standard errors + residual (v1.5.0).** On the fit/elliptical paths
`dCx,dCy,dσx,dσy` (and `dangle`) are the fit's **Hessian covariance** SEs —
`FitStatus.se = √(diag((JᵀJ)⁻¹)·χ²_red)` from the LM at the solution (the
`want_se` hook shared with ExpFit) — and `dAmp` comes from the VARPRO
**linear-solve covariance** `√(χ²_red·diag((AᵀA)⁻¹))`, A = WΦ at the solution
(new `VarproResult.coeff_se`; conditional on the fitted nonlinear parameters,
so slightly optimistic). The isotropic report propagates
`dσ = ½σ·√((dσx/σx)²+(dσy/σy)²)`. Any SE the solver cannot estimate (degenerate
fit, χ²_red = 0) falls back to the analytic photon-statistics (CRLB/Thompson)
estimate from N = Int — `dCx,dCy = σ/√N`, `dσ = σ/√(2N)`, `dAmp = Amp·√(3/N)`
isotropic (`√(2/N)` elliptical) — which is also what the **moment** path always
reports. `res` is the RMS of (model − data) over the window.

**MATLAB delta + earlier bug fixes.** MATLAB `op_PSLocalisation` does an fmincon
2-D-Gaussian fit (`gauss2dsimplefunc`/`general`) with multi-source + Hessian SEs;
as of v1.5.0 this op covers the full surface (moment fast path + NLLS +
elliptical + multi-source + per-interval bg + residual + **joint overlapping
fitting + Hessian covariance SEs**) — the formal close of the migration.
Three 2026-06-05 fixes stand: `σ` was √2× too
large (RMS radius `√⟨r²⟩`, now `√(⟨r²⟩/2)`); `Int` double-counted (`Σv·2πσ²` →
`Σv`); `Amp` was the raw max pixel (→ model-consistent `Int/(2πσ²)`).

**Parameters.** `interval_starts`, `interval_dt`, `baseline_dt`, `bg_dt`,
`edge_allowance`, `noise_floor`, `noise_k`, `skip_k`, `method`
(auto|moment|fit|elliptical — `auto` = moment here), `plane`, `channel` (2.0.0;
before, plane 0, channel 0 and the first micro-time bin were read), `joint` (auto|off|on, v1.5.0 — ignored for moment),
`n_sources`, `seeds`, `fix_centre`, `fit_radius`, `per_interval_bg`, `rois`
(v1.4.0 — region ROI(s) on the XY plane via the shared `roi_restrict_mask`;
sources are searched + fitted only inside the mask, empty = whole image). Fully
batch-drivable; `describe_params` summarises
intervals/method/joint/sources/bg/floor.

**Edge cases.** No signal / quiet interval → all-NaN for that interval (or
source). Fewer real peaks than `n_sources` → trailing sources NaN. `σ ≈ 0`
(single bright pixel) → `Amp`/`res` NaN. A window narrower than 2 px → skipped.
A joint cluster with too few above-floor pixels (< 6 per source) or a failed
joint fit → that cluster falls back to independent fits.

**Scatter output.** The op keeps its ND parameter table (source × interval ×
param). `emit_table` (§3.9) adds a per-localisation ScatterTable child; from
2.0.0 its z and channel are the plane and channel it was run on.

**GUI (v1.4.0 comprehensive; round-2 refinements 2026-06-17).**
`PSLocalisationDialog` stays open after Apply and pulls together the patterns used
across the other analysers. **Round-2 changes:** the interval-timing tool now works
in **real time units** (the trace x-axis, the interval starts line, and the
interval/baseline/bg/min-spacing durations are all in the image's TEMPORAL unit
when calibrated — `td->step`/`origin` — falling back to frames when not; the GUI
converts to integer frame indices for the op in `build_params`). It uses the
standard compute/analysis Apply flow (`retarget()` → "Apply — save to tree", then
"Apply — update tree" + "Apply — new" after the first result, like Phasor). Layout
reorganised: a **tall preview** with the **region-ROI controls to its right**;
**narrow parameter boxes** with the **seed list beside them**; the Detect /
add-by-click / clear-intervals buttons are **iconified** (`make_detect_icon`,
`make_roi_icon("cursor")`, `make_roi_action_icon("clear")`). The building blocks:
- **Data-item selector + preview** — `OpDialogBase::enable_item_selector()` adds the
  dropdown of every item the op `canApply`s to + a thumbnail; switching rebuilds the
  per-item widgets. Also follows the active item via `scene_changed`.
- **Interval-timing tool (the headline; since increment 49 the shared
  `tools/fimas_viewer/src/stim_timing_tool.{h,cpp}`, this dialog keeping only
  the interval length and the baseline-interval rule through the tool's
  `detect_post` hook)** — a `DecayPanel` shows the timing trace
  with the chosen intervals drawn as gate bands (baseline grey, APs blue). The
  **source** combo picks where timing comes from: *Manual*, *Image mean-T* (the
  spatial-mean intensity per frame), *Aux channel* (an electrophysiology / stim /
  trig trace from `datainfo.aux_channels`), or *Import ASCII…* (a 1-/2-column text
  trace). Time-stamped sources are resampled onto the image frame axis (via the
  TEMPORAL calibration; proportional fallback when uncalibrated). The **detect**
  icon runs a MAD-prominence + min-spacing peak finder on the trace and
  prepends a baseline interval (`first_AP − baseline_dt − bg_dt`, MATLAB-style);
  the **cursor** icon (*Click the trace to add a start*) appends a start by clicking the trace; the starts line edit
  stays hand-editable. *Design note:* detection lives in the GUI and writes explicit
  `interval_starts` frame indices into params, keeping the op batch-pure (mirrors
  MATLAB resolving `'auto'` before `calculate_data`).
- **Region ROI** — a list (row 0 = whole image) + Rect/Ellipse/Polygon/Freehand
  draw buttons (via `draw_tool_requester_`); the chosen ROI injects `rois` to scope
  the search/fit, highlighted on the image via `roi_highlighter_`.
- **Fitting model + sources** — estimator (moment/fit/elliptical), the **Joint
  fit** combo (auto/off/on, enabled only for the NLLS estimators; v1.5.0),
  auto-source count, per-source window radius, per-interval-bg toggle, edge.
- **Click-to-seed** — "Pick on image" arms `ImagePanel::PickSeeds`; each click adds a
  numbered marker + seed (via `OpDialogLiveBus::seed_picked` +
  `seed_pick_requester_`/`seed_marker_setter_`). Markers clear + tools disarm on close.

**Tests.** `tests/core/test_pslocalisation.cpp`: canApply; moment recovers a
known blob's `Cx,Cy,σ` (√2 fix), `Amp`, `Int ≈ 2πσ²A`, small `dCx`; noise floor
trims the skirt; backend `fit` recovers the blob; **seeds** localise two blobs on
a source axis of size 2; **elliptical** recovers `σx≠σy`; **per-interval bg** vs
a global baseline; residual small + `dσ/dAmp` finite. v1.5.0 adds: **joint**
recovers an overlapping pair (2.5σ apart) with a much smaller residual than the
independent fits; `joint:"auto"` is **identical** to `"off"` when the windows
are disjoint; Hessian SEs finite/positive on the fit path under deterministic
pseudo-noise; the elliptical **dangle** column (P=14 layout).

## Changelog

- **2.6.0 (2026-12-10, Stage 4 increment 178 — A.4, PSLocalisation)** — event mode
  holds **more than one release site** (Kai: "release model in PSLocalisation use
  to have multiple site option ... if it can be made multiple site, please do so.
  consider that the analysis could apply to large fov where we will definitely have
  multiple release sites and events"). `event_joint` (on): events released at the
  same time whose windows reach each other fitted together (`psloc_companions`,
  `EventSpec::companions`, `fit_multigaussian2d_held` in `math/fit/gauss_models.h`),
  their shape traces solved together, the track peeling them; `max_sources` (1): the
  residual searched for more sites, each kept by BIC and the event's checks and
  localised as a row of its own (`EventFit::added`, `PslocRun::specs / src_row /
  source`); the table's `source`, `n_sources`, `n_joint`; the refusal *its light is a
  neighbour's* (a candidate whose light is all a neighbour's once that is fitted —
  before, *the fit moved too far*); the events dialog's two controls, the sources in
  the list and the model tile. Tests `EventsReleasedTogetherAreFittedTogether`,
  `MoreThanOneSourceInAnEventsWindow`, `OneSourceStaysOneSource`; `AFitThatWalks…`
  now reads the new refusal with `event_joint` on and the old one off.

- **2.5.2 (2026-11-04, Stage 4 increment 149b3)** — interval mode leaves a
  missing sample out (Kai's ruling of 2026-11-02): the interval and background
  images over each pixel's measured frames, the baseline SD over the measured
  pixels, a missing pixel no candidate peak (a NaN key broke the sort's order)
  and no fit sample, the residual RMS over the measured pixels; `noise_k`
  without a measured baseline refused with the reason. Finite movies: the same
  results to the bit (the sweep, the record).
- **2.5.1 (2026-10-29, Stage 4 increment 147a)** — event mode on a reviewed
  table (EventReview): the rows the review rejected start **unconfirmed** (the
  tick can still be set); the movie is found behind a reviewed table
  (`psloc_movie_of` walks past an event-table parent).
- **2.5.0 (2026-10-15, increment 95)** — event mode **tracks each event
  through time**: `track` (default on) and `track_snr` (3); a free Gaussian
  per frame of the time course above the bar, seeded from the event's fit
  (`EventOptions::track`, `EventFit::track` / `track_x` … `track_D`,
  `event_localise.cpp` block c, `fit_line` of `math/fit/line_fit.h`); the
  table's `track_x`, `track_y` (± SE), `drift_x`, `drift_y`, `dsig2_dt` (± SE),
  `D_track`, `track_n`; the fourth output `<table>_psloc_track`
  (`make_psloc_tracks`); the event item's properties carry them. The events
  dialog: *Track through time* and its bar in the parameters, the **Track**
  pane (the centres' walk, the widths, the drift lines, the numbers), the
  tracked centres dotted on the data tile, the group table's drift / dσ²/dt /
  D rows. The interval dialog: **Detect events first** (criterion, the region
  as pixels or as one trace, `OpDialogBase::begin_side_execute` running
  Eventfinder2D with the Apply machinery) and the event-mode dialog opened on
  the table. Kai's feedback (2026-10-15, 6b–f): "multiple localisation in
  space and time … do peak detection / event detection first"; "roi select
  event regions and then localise through time"; "display each fit in the
  subpanels"; "apply would save each event as a child". Tests
  `TrackedThroughTimeTheFramesAgreeOnTheSite`, `TheWidthsGrowthReadsTheSpread`.
- **2.4.0 (2026-10-15, increment 94)** — interval mode gives a second item,
  `<name>_psloc_img` (x × y × interval × {data, model}: what each fit saw and
  the Gaussians it found; meta `root|result|PSLocalisation|interval_images`),
  so `emit_table`'s table is the node's third output. The interval dialog has
  **Calculate** (the analyser frame's: the result as transient items, Apply
  admits it), the **Intervals** tile column to the right of the timing tool
  (`MarkedTile` pairs, data | model, the sources' crosses and ellipses) and the
  per-interval × source numbers under the Apply line of the readout, with the
  stale tag; opened on a saved result it shows that result. The seed buttons
  are icons (`make_pick_icon`, `make_undo_icon`, `make_delete_icon`). Kai's
  feedback (2026-10-15): "no calculate and cannot view the detected events in
  the dialog"; "iconise buttons". Test `IntervalImagesShowWhatTheFitSaw`.
- **2.3.0 + 59b (2026-09-30)** — the dialog reads PSDiffusion2D's per-event
  check below the table (`psd2d_flags_below`): the own-Q column, Flagged only,
  orange bands and captions, the note; **New group**: the confirmed events
  saved as items AND grouped in a new set. The op is unchanged.
- **2.3.0 (2026-09-29, §3.6 inc. 59)** — the review reaches the downstream
  analysis: `confirm` (the dialog's ticks, the same key EventItems reads —
  now one definition) is written into `_psloc` as the **`confirmed`** column,
  which PSDiffusion2D fits (localised = confirmed without a review); the run
  note counts them. The dialog: the **whole recording** pane (the trace at the
  event's site over every frame, every event of its trial shaded and numbered,
  the current one with its fit, grey = not confirmed, a band picks its event,
  ◀ ▶ step the list — the shared EventTimeline widget, also in Eventfinder and
  Eventfinder2D; core `psloc::site_trace`), and Apply records the ticks.
  EventItems 1.2.1.

- **2.2.1 (2026-09-24, §3.6 inc. 40c)** — the events CSV's `estimator` cell no
  longer doubles the name ("centroid — centroid — …"): a centroid's note is the
  dialog's estimator line and stands alone. Found in the 40b walk-through by mouse.
- **2.2.0 (2026-09-24, §3.6 inc. 40b)** — from the 150920 iGlu walk-through: a
  0 on a visited pixel of a reconstructed scan is a **missing sample** (the
  images average the present frames; a pixel present in fewer than half of
  either span is not used; `n_missing`); the fit is **noise-weighted** (each
  pixel's noise from its own trace), centre bounded to the valid pixels ± 1 px
  and width to half their span, `chi2_red`; the moment's SEs propagated from
  the same noise instead of the photon CRLB; **`method: auto`** = the fit, and
  the centroid where the fit does not resolve a point source and the image has
  signal (`image_z` ≥ 2) — `centroid` column, *estimator* note, the run note
  counts them; a width on its bound is a refusal of its own and does not
  regrow the window; SEs inflated for **correlated pixels** (scatter / splat /
  filtered movies) by √(pixels per correlation cell) from the background
  frames' differences. EventItems 1.2.0, EventStats 1.0.2.
- **2.1.0 (2026-09-23, §3.6 inc. 40)** — `event_max_move` (refuse a fit that
  walked more than N widths from the finder's position; default 3) and the
  `moved` column; A0 / dA0 / area reported NaN when the rise is on its upper
  bound or the decay is undetermined (the peak stays); the dialog's **Export…**
  (confirmed / selected / all events to `<name>_traces.csv` +
  `<name>_events.csv`, `psloc_export_csv`), its Max move control, the Help
  panel (every dialog), "Apply to all N trial(s)" on a set; from the 39
  walk-through (39s): menu entries for the reduce ops, no "Trial 0" prefix on
  a lone table, a diverged fit is not drawn.
- **2.0.0 (2026-09-23, §3.6 inc. 39)** — event mode (event-table input, the
  three outputs, the event browser dialog: list, spatial and temporal fits in
  one window, the time-course pixel / bin per event, confirmations saved as
  event items); `tc_source` / `tc_bin` / `overrides`; `method: auto` (fit on a table,
  moment on a movie — the interval mode's default is unchanged); interval mode
  reads `plane` / `channel` and sums the inner axis; the localiser moved to
  core and shared by both modes; the ellipse reported canonically (θ in
  (−π/4, π/4]); `help_text()`. MAJOR: a new input kind with its own default
  estimator and new outputs.
- 1.5.0 (2026-08-23) — joint overlapping-PSF fit; Hessian covariance SEs.
- 1.4.0 (2026-06-17) — region ROI restriction; the rich interval dialog.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
