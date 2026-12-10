# Event items and their statistics (EventItems · EventStats)

*Operations `EventItems` 1.3.0 and `EventStats` 1.0.2 (first built as 1.0.0 in
§3.6 increment 39, 2026-09-23; see the Changelog).*

**What they do.** **EventItems** saves each *confirmed* event of an event
table as an item of its own, under that table: the event's time course and its
fit, with every property of the event in its metadata. **EventStats** takes a
set of such items — events you have grouped however you like — and gives their
statistics and their average time course, aligned on the onsets.

**Why.** Each trial has its own events, and they often have to be grouped by
something the finder cannot know: spontaneous or stimulated, one release site or
another, before or after a drug. Kai (2026-09-23): *"we should store each
confirmed event as a child dataitem with all the appropriate information related
to this event, so that later grouped, we could perform set statistics."*

## At a glance

**What it is for.** `EventItems` saves each confirmed event of an event table, or of every event table in a trial set, as an item of its own. An event table is the point table that `Eventfinder` or `Eventfinder2D` writes. `EventStats` takes a set of such items and gives a table of their properties and their time courses averaged on the onsets.

**When to use it — and when not.** Use the pair when events must be grouped by something the finder cannot know (see *Why* above). The usual way to run `EventItems` is the **Save confirmed events** button of the `PSLocalisation` event dialog. For element-by-element statistics across the trials of a set use `TrialStats`. `EventItems` refuses an item that is not an event table or a set of them, and a run with nothing to save. `EventStats` refuses an item that is not a set, and a set with a member that is not an event item.

**Choosing the parameters.** `EventItems` takes the event-mode parameters of `PSLocalisation`, and the dialog writes them from what is on screen: set them there, by eye. `confirm` lists the departures from "localised = confirmed" and comes from the dialog's ticks. `method` (`auto` when the key is left out, and the dialog's first choice — the fit, and the centroid where the fit does not resolve a point source — or `fit`, `elliptical`, `moment`) is how each position and width are estimated. The schema still gives `fit` as the default and does not offer `auto`, so the *Parameter reference* below and a batch step say `fit`, and a batch step runs `fit`. `tc_source` and `tc_bin` say where the time course is read: a larger `tc_bin` trades position for a less noisy trace. `EventStats` has one parameter: `localised_only` leaves out events saved without a localisation. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** `EventItems` gives one item per confirmed event, `<table>_ev001`, … under its own table: `data`, `fit` and `sd` against time in ms, with 0 at the onset, and every property in the metadata under `Event|…`. `EventStats` gives `<set>_events`, one row per event (position in µm, onset T in s and every property), and `<set>_event_avg`: `mean`, `sem`, `fit` and `n` against the time from the onset in ms. Its note carries the mean ± SD (SEM, n) of the main properties; the outputs have no `root|result|…` entries. Three things go wrong. Saving twice saves two copies. An event confirmed without a localisation has no position. `A0` and the area are blank when the decay is undetermined or the rise is slower than the trace: the peak is the robust number.

## EventItems

**Where to find it.** The usual way is the **Save confirmed events** button in
the PS Localisation event dialog (see [PSLocalisation](FIMAS_Manual_PSLocalisation.md)),
which runs it with what is on screen: the settings, your ticks, and the pixel
and bin you chose for each event. It is also an operation on its own (and in
pipelines), applied to an event table or to a trial set of event tables.

**What is saved.** One item per confirmed event, named
`<table>_ev001`, `<table>_ev002`, … after its row in the event table (a site
found in an event's window with PSLocalisation's `max_sources` — 2.6.0 — is
`<table>_ev003s1`, event 3's first more source; `event_joint` and `max_sources`
act as there), as a
child of **its own trial's table** (through a trial set too — the number of
events differs from trial to trial, so this is not a map through the set).

- **The data**: the time course — `data`, `fit` and `sd` against time in ms,
  with **0 at the onset**. It opens as a trace.
- **The metadata** (`Event|…`, searchable in the metainfo panel and kept with
  the session): trial and event number; onset T (and the finder's), onset
  shift; position x, y ± precision, z, channel, and the finder's position;
  the finder's criterion and p_false; localised (1 / 0); width (σ, or σx, σy,
  angle); amplitude, coverage, how far the fit moved from the finder's
  position (`moved`, µm); whether a centroid placed it
  (`centroid`: 1 where auto's centroid stood in for the fit, and for every event
  under `moment`), `image_z`, `chi2_red`, `n_missing`; baseline F0; the temporal
  fit — amplitude A0 ± SE, peak and its time, rise ± SE, decay ± SE, r², area
  (A0 and the area are NaN when the decay is undetermined or the rise is slower
  than the trace — the peak is the robust number); amount; dF/F0; the track
  through time (`track_x_um`, `track_y_um` ± SE, `drift_x_um_ms`,
  `drift_y_um_ms`, `dsig2_dt_um2_ms` ± SE, `D_track_um2_ms`, `track_n`); where
  the trace was read (x, y, bin, pixels); the frame time and window; the source
  table, the movie, the estimator, the trace source; and any note (why it was
  not localised, what could not be determined).

**Confirmed** = localised, unless you say otherwise. An event that was not
localised can be confirmed for its time course alone: it is saved without a
position.

**Parameters.** `method` and every event-mode parameter of PSLocalisation
(`event_frames`, `event_bg`, `event_radius`, `event_max_radius`,
`event_max_move`, `time_course`, `tc_pre`, `tc_post`, `tc_source`, `tc_bin`,
`track`, `track_snr`, `overrides`, `confirm`), among them:

- `confirm` — the departures from "localised = confirmed":
  `[{"trial": 2, "row": 4, "on": false}, …]`. `row` is 0-based in the event
  table; `trial` is the table's trial number (0 when it is not in a set). The
  dialog writes it from its ticks.

Saving twice saves two copies; the dialog asks first. Delete the old items from
the tree if they are superseded.

## EventStats

**How to use it.** Select event items in the tree — from any trials and any
tables — make a set of them (right-click → **Make a trial set from these N
items…**), and apply **EventStats** to the set.

**Output.**

- `<set>_events` — a table, one row per event: position (x, y, z), onset T,
  channel, and every property the items carry, with the member number and the
  item. Precision is linked to position, SE to its value (A0, rise, decay), r²
  to the decay and p_false to the criterion, so Scatter View shows them as
  such; it opens as a map, and LocCluster can cluster it into release sites.
- `<set>_event_avg` — the time courses averaged **on their onsets**: mean,
  SEM, the fitted rise–decay model and n at every time point. Events from
  trials with a different frame time or span are put on one common axis (the
  union of their spans, at the finest step).
- The note on both: how many events from how many trials, and the mean ± SD
  (SEM, n) of width, peak, rise, decay, dF/F0 and amount, with the position
  centroid and scatter, and the fit to the average.

**Parameters.**

- `localised_only` (off) — leave out events saved without a localisation.

A set that holds anything other than event items is refused, with the member
named.

<!-- examples:begin EventItems -->
## Worked examples on the template data kit: EventItems

No worked example on the kit yet.

<!-- examples:end EventItems -->










<!-- parameters:begin EventItems -->
## Parameter reference: EventItems 1.3.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `confirm` | array | `[]` |  | Event mode: the review's departures from the default (confirmed = localised), [{trial, row, on}] - row 0-based in the event table, trial 0 outside a set. Written by the dialog's tick boxes; PSLocalisation writes them into the table's `confirmed` column (what PSDiffusion2D fits), EventItems saves the confirmed events |
| `event_bg` | integer | `10` |  | Event mode: frames before each onset averaged as that event's background |
| `event_frames` | integer | `0` |  | Event mode: frames averaged from each event's onset for its position; 0 = auto (the frames up to the template's decay, at least 2) |
| `event_joint` | boolean | `true` |  | Event mode: events released at the same time (onsets within half the event's frames) whose windows reach each other are fitted TOGETHER, each with the others' Gaussians in its fit, so a neighbour does not pull its centre or widen it; their shape traces are solved together too. Off: each event alone, as before 2.6.0 |
| `event_max_move` | number | `3` |  | Event mode: refuse a fit whose centre moved more than this many widths (the larger of the fitted and the seed sigma) from the finder's position; 0 = never |
| `event_max_radius` | integer | `25` |  | Event mode: the largest window half-width auto may choose, pixels |
| `event_radius` | integer | `0` |  | Event mode: fit window half-width in pixels; 0 = auto (3 sigma of the seed, grown for a wide source or a sparse scan) |
| `max_sources` | integer | `1` |  | Event mode: the release sites one event's window may hold, its own included. Past 1 the fit's residual is searched for more, each kept only when it pays for its parameters (BIC), stands 3 SEs above 0 and lies 2 widths from every other source - and reported as a row of its own (source 1, 2, ...) |
| `method` | string | `"fit"` | `fit`, `elliptical`, `moment` | How each event's position and width are estimated (as PSLocalisation's event mode) |
| `overrides` | array | `[]` |  | Event mode: per-event time-course pixel / bin, [{trial, row, x, y, bin}] (x, y in um; row 0-based in the event table; trial 0 outside a set). Written by the dialog when you pick a pixel |
| `tc_bin` | integer | `0` |  | Event mode: box radius around the time-course pixel (0 = the pixel alone, 1 = 3x3, ...) |
| `tc_post` | integer | `0` |  | Event mode: time-course frames after the onset; 0 = auto (5 x the longest template decay, at least 20) |
| `tc_pre` | integer | `0` |  | Event mode: time-course frames before the onset; 0 = auto (2 x the longest template decay, at least 10) |
| `tc_source` | string | `"pixel"` | `pixel`, `shape` | Event mode: the time course read at a PIXEL (the localised centre, else the finder's position) averaged over a tc_bin box, or the whole event SHAPE-weighted by its fitted Gaussian |
| `time_course` | boolean | `true` |  | Event mode: measure each event's time course and fit rise/decay (peak, decay, amount, dF/F0) |
| `track` | boolean | `true` |  | Event mode: TRACK each event through time - a free Gaussian fitted to every frame of its time course whose amplitude stands above track_snr x the pre-onset noise, seeded from the event's fit: the per-frame centres and widths (the `_psloc_track` item), the centre the frames agree on with its SE (track_x, track_y), the drift (drift_x, drift_y, um/ms) and the width's growth (dsig2_dt, um^2/ms; D_track = half of it) in the table |
| `track_snr` | number | `3` |  | Event mode: a frame is tracked when its shape-weighted amplitude is above this many times the pre-onset noise of that amplitude |
<!-- parameters:end EventItems -->

<!-- examples:begin EventStats -->
## Worked examples on the template data kit: EventStats

No worked example on the kit yet.

<!-- examples:end EventStats -->










<!-- parameters:begin EventStats -->
## Parameter reference: EventStats 1.0.2

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `localised_only` | boolean | `false` |  | Leave out member events that were saved without a localisation (confirmed by hand for their time course) |
<!-- parameters:end EventStats -->

<!-- speed:begin EventItems -->
## Speed and threads — EventItems

**Runs on one core** — each event's time course is cut out on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end EventItems -->

<!-- speed:begin EventStats -->
## Speed and threads — EventStats

**Runs on one core** — the statistics of the set on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end EventStats -->

## Design & implementation

- `core/src/plugins/event_items_operation_plugin.cpp` — `TrialMode::Reduce`,
  Irreversible. For each table (the item, or every member in play of a set):
  the movie through provenance (`psloc_movie_of`), `psloc_run` with the same
  parameters as the dialog (overrides keyed by the table's trial number), and
  `make_psloc_event_item` for each row where `psloc_confirmed` and there is a
  trace; `link_parent_child(table, item)`. One node, input the set / table,
  outputs every item. Nothing to save → an error that counts rows, confirmed,
  traceless and movieless tables.
- `core/include/fimas/items/psloc_event_table.h`, `core/src/items/psloc_event_table.cpp` — `make_psloc_event_item`,
  `psloc_event_item_keys()` (the numeric keys, in order, with units — what
  EventStats tabulates), `is_psloc_event_item` (ND data + `Event|T_s`).
  PARAMETER {data, fit, sd} × TEMPORAL (step = dt, origin = the first sample's
  time, so 0 = the onset).
- `core/src/plugins/event_stats_operation_plugin.cpp` — `TrialMode::Reduce` on
  a set; the table is built through `finish_op_scatter` (conformant: core
  columns by role, relations G1); the average through `pool_timecourses`. The
  outputs' metadata is cleared (the members' `Event|` keys would otherwise be
  inherited from the first).
- Registered in `builtin_plugins.cpp` (declared there, not in the header).
- Trial sets of event **items** pass `trial_compat_error` (same PARAMETER size,
  TEMPORAL free). Two event **tables** with different events do not today — a
  table's binned extent follows its rows — so tables meet in a set as the
  derived set Eventfinder2D makes when it is run through a set of movies.

**Tests** (`tests/core/test_pslocalisation.cpp`): `EventItems.*` — each
confirmed event a child of its table with its trace ({data, fit, sd}, TEMPORAL
step = dt, origin < 0) and properties agreeing with PSLocalisation's table
(position, decay, dF/F0; A0 ≥ peak, area > 0); confirmations and an event's own
pixel and bin recorded, replayed and not applied to another trial's table;
through a derived set each trial's events under its own table (1 + 2).
`EventStats.*` — the table (core columns, relations, trial and member) and the
onset-aligned average with n = 3 at the onset; `localised_only`; a set of movies
refused. Mutation-checked: the override's trial key, the confirmations, the bin
box, the union grid, the parent link, `localised_only`.

## Changelog

- **EventItems 1.3.0 (Stage 4 inc. 178, 2026-12-10)** — PSLocalisation 2.6.0's
  `event_joint` and `max_sources` reach it through `psloc_run`: events released
  together are fitted together, and a site found in an event's window is an item of
  its own, `<table>_ev003s1` (event 3, source 1).
- **EventItems 1.2.2 (Stage 4 inc. 147a)** — on a reviewed table (EventReview)
  the rows the review rejected are not confirmed by default (through
  `psloc_run`), so they are not saved unless ticked.
- **EventItems 1.2.1 (§3.6 inc. 59)** — `confirm` is defined with the shared
  event-mode keys (PSLocalisation reads it too).
- **EventItems 1.2.0, EventStats 1.0.2 (§3.6 inc. 40b)** — EventItems: the
  centroid / image_z / chi2_red / n_missing properties and the estimator
  note. EventStats: the table gains centroid / image_z.
- **EventItems 1.1.0, EventStats 1.0.1 (2026-09-23, §3.6 inc. 40)** —
  `event_max_move` (from the shared event-mode schema) and the `moved`
  property (a column of EventStats' table); A0 / dA0 / area NaN when the decay
  is undetermined. The properties come from one function,
  `psloc_event_properties`, shared with the dialog's CSV export.
- **1.0.0 (2026-09-23, §3.6 inc. 39)** — both operations.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
