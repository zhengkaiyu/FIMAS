# EventReview — the review of an event table, by hand

A finder says where and when it thinks an event happened; you decide. EventReview
is the place where the decision is made and kept: the rows you accept or reject,
an onset or an end you move, a footprint you redraw, rows you merge into one
event or split in two, an event you add by drawing it — written to a **new
table** beside the finder's, with a `review` column, so that *Extract Events*,
*Save Events as Items*, *PS Localisation* and *PS Diffusion 2-D* treat the
result exactly as they treat an automatic one. Kai (2026-10-25): a place to
review candidates and add, reject, merge, split or adjust events by hand, and
have extraction treat them exactly as the automatic ones; his ruling of
2026-10-29: the edits are the operation's parameters, a rejected row stays in
the table flagged, an added event is measured on the data.

## At a glance

**What it is for.** Any event table — Eventfinder, Eventfinder2D (the template
and the matched method), PeakDetect; a movie, a line scan, a single trace — and
a reviewed table too (a second review carries the first's rejections; an
edit on a rejected row puts it back in play). The result
is `<table>_reviewed`: the input's rows and columns in its order, one row per
event in play, plus `review` — `accepted`, `rejected`, `edited`, `added` or
`merged` for each — and the footprints as its ROIs (the input's, then the
redrawn, merged and added ones), copied onto the item the events were found on
as a finder's are.

**A rejected row stays in the table, flagged.** Nothing is lost and the
decision is visible and reversible: the readers of event tables skip it —
*Extract Events* leaves it out (its `keep_rejected` reads them, as `keep_weak`
reads the weak ones), *Save Events as Items* and *PS Localisation*'s event mode
start it unconfirmed, *PS Diffusion 2-D*'s event mode does not fit it.

**The edits are the step's parameters.** The review is recorded in the graph
(re-open the result with Alt + double-click to see and change it), and replays
in a batch lane or with `fimas run` on another file: an edit whose row is not
there — or, when the edit carries the row's onset `T`, whose onset is more than
a frame from it — is left out with a warning and the step carries on (the rule
of increment 69).

**When to use it — and when not.** After a finder, when its table holds rows
you do not believe (the rows at a low `fit_t` of the matched method's kinetics,
a frame-1 object where the recording starts inside a wave), misses an event
you can see, or splits a wave into two objects; before *Extract Events*, which
then reads what you decided. It does not re-detect: the finder's parameters
are where a systematic miss is fixed. It refuses an item that is not an event
table, and an edit it cannot read (a verdict that is neither accepted nor
rejected, an addition without a footprint or a window); an edit that needs
the data (a move, a redraw, a merge, a split, an addition) is left out when the
item the events were found on is not in the session (an imported table), the
verdicts still apply.

## How to use it

**From the viewer**, on an event table or a trial set of them: Analyser ▸
Functional ▸ *Review Events…*, or **Review…** beside Apply on a finder's dialog
(Eventfinder, Eventfinder2D, PeakDetect) once it has a result. The review dialog
(increment 147b) is the finders' frame around the operation: **the list on the
left is the reviewed table** — what Apply will write, one row per event in
play, a rejected row kept and dimmed, an added one green, an edited or merged
one amber, a row measured weak marked so — with a row of **filters** over it (z,
p_false, fit_t, the footprint's pixels, the duration, an object, weak only, a
review state; *Select all shown* then Reject rejects the slice: "every row under
z 60" is a filter and two clicks). Select an event: its **footprint is outlined
on the movie** at its peak (the item the events were found on, with the draw
tools above it), its footprint's **mean trace over the whole recording** is
drawn with every event at that footprint as a band — the current one bright,
its F0 pre window before it, the rejected ones dimmed, the weak ones orange,
the other events of the recording as strips along the foot — and **its
numbers** (every column of the reviewed row, its window, what made it) are
beside the picture, with the edit list under them. **The picture's cursor, the
trace and the selection are one place** *(0.9.82, increment 154k; Kai's ruling of
2026-11-13)*: an event selected in the list puts the picture's cursor on the
event's own pixel, and **a click on the picture selects the event there** — of
the listed events whose footprint holds the pixel, the one under the frame
shown, else the one already on screen, else the strongest — with its trace and
numbers; the cursor stays where it was clicked. Where no listed event's
footprint holds the pixel the line over the picture says so (and how many the
filters hide), and the selection stays. With *Redraw* or *Add* armed a click is
the drawing's; with several rows selected (for a Merge or a Reject) a click on
the picture changes nothing and says so. An edit (and the refill after it)
leaves the cursor where you clicked it. The pooled time course of
every accepted event (ΔF over the footprint's mean from its F0, on the onset,
mean ± SEM; the first 300 with a movie) is along the bottom.

**Exporting the traces (0.9.154).** The pooled plot has the trace tools every
plot has, and its **Export** (CSV, or tab-separated `.txt`) and **Copy values**
write **every event in play** — read at the export, not only the 300 drawn —
as columns: `t_from_onset_ms`, `mean_dF`, `sem_dF`, `n`, then one
`event<k>_dF` (`trial<j>_event<k>_dF` in a set: the list's # and Trial) per
event; the file opens with `#` lines saying what was read (and what was not:
a row with no movie or footprint). Its PNG / TIFF and *Copy picture* are the
plot. **Export traces**, left of *Extract…*, writes the **selected** rows: each
one's ΔF over its window on the onset (from the F0 window before it to its end;
the F0 taken off is in the file's `#` line for the event) to
`<name>_window.csv`, and each footprint's raw mean F over the whole recording
(`t_s`) to `<name>_whole.csv` — or either table copied (tab-separated, a header
row, no `#` lines). Rows on one clock share one x column; rows whose clocks
differ (trials of other lengths or frame times) get an x column each. A
selected rejected row is exported too (its `#` line says so).

**The gestures.** *Accept* / *Reject* the selected rows (keys A, R or Delete in
the list); *Merge* two or more selected rows (M; their footprints must touch);
*Split at cursor* cuts the event on screen where you clicked the trace (S);
*Redraw*, then a region drawn on the picture (rect, ellipse, polygon, freehand)
replaces the event's footprint; *Add…*, then a region on the picture — its
trace is shown at once — and a drag on that trace from the onset to the end
adds an event (on a single trace: the drag alone); **drag the current band's
edges** on the trace to move its onset or its end (snapped to the frame). Each
gesture is one line of the operation's edit list (the list under the numbers:
what the operation made of it — applied, or left out with why; double-click a
line to drop it; *Undo* drops the last, Ctrl+Z) and the whole list is run
through the operation at once, so what the list shows is what Apply writes — a
touched row measured again on the data (*F0 window* is the measurement's pre
window; *Unlisted rows* what a row no edit names is). A row an edit MADE — an
added event, a split's second half — cannot be named by another edit of the
same review (the operation's rule): the dialog says which edit made it and
greys Split and Redraw on it; drop that edit to undo it. **Apply** writes
`<table>_reviewed` under the table and the dialog stays on it: the next Apply
updates it in place, and re-opened on the result (Alt + double-click) the
edits come back; **Extract…** opens *Extract Events* on it. A trial set: one
list over every trial (each edit carries its `trial`), Apply through every
trial in play. The generic parameter dialog (`edits` as JSON, below) still
serves a table the review dialog cannot show. **In a batch**: the step after
the finder and before the extraction, `Copy parameters` from a review you made
by hand carries the edits.

**The edits** — an array, applied in order; `row` 0-based in the input table
(the dialogs show rows from 1); each may carry `T` (the row's onset, s) as a
check and `trial` (the trial of a set it is for):

```
[ {"row": 7, "verdict": "rejected"},
  {"row": 2, "verdict": "accepted"},
  {"row": 3, "onset_s": 14.18},
  {"row": 3, "end_s": 16.0},
  {"row": 5, "footprint": {"type": 1, "vertices": [10, 10, 14, 10, 14, 13, 10, 13]}},
  {"rows": [2, 8], "merge": true},
  {"row": 4, "split_at_s": 21.6},
  {"add": {"footprint": {"type": 1, "vertices": [20, 20, 24, 20, 24, 24, 20, 24]},
           "t0_s": 6.3, "t1_s": 8.1}} ]
```

| edit | what it does |
| --- | --- |
| `verdict` | `accepted` or `rejected`; a rejected row is kept and flagged. `rows` names several at once (`T` then an array, one onset per row). One thing per edit, and the edits apply in order: the last edit of a row has the last word — a move after a rejection puts the row back in play (`edited`), a rejection after a move keeps the move's numbers and rejects |
| `onset_s`, `end_s` | the event's window moved (s on the recording's clock); its numbers measured again over the new window. An onset at or past the end, or an end at or before the onset, or an onset outside the recording, is refused; an end past the recording is the recording's end |
| `footprint` | the ROI (JSON as the viewer saves it, drawn on the item the events were found on; a band on a line scan's x–t picture gives its x range) replaces the row's; the row's position becomes its centre. A region that records it is off its item's x-y plane is refused with the reason *(0.9.143)*, and so is one whose record of it cannot be read - `"sides_moved"` neither true / false nor a number *(0.9.144; until then such a footprint was read as on the plane)* |
| `merge` with `rows` | the rows become one event: the union of their footprints, the earliest onset, the latest end, measured again; the first row by onset carries it, the others leave the table. Rows of different objects may be merged (a wave the finder split) — the footprints must touch: a footprint is one region, so footprints apart cannot be one (reject one, or redraw one footprint over both) |
| `split_at_s` | the event becomes two, [onset, cut) and [cut, end], both measured again, the second on the first's baseline — its F0 and the noise of its pre window, so its weak test is against that noise (one event's baseline for both halves; `t_base` carries it to *Extract Events*, read on the second half's own footprint); the second keeps the first's columns, its detection numbers blank, and a `row` of the same review cannot name it (a second review can) |
| `add` | an event drawn by hand: its `footprint` and its window `t0_s`–`t1_s`; `channel`, `z_um` and `polarity` default to the table's most common. Measured on the data; `criterion` and `p_false` blank; its position the footprint's centre. On a single trace no footprint is needed |

**What a touched row's numbers are.** A row an edit touches is measured again
on the item the events were found on, over its footprint's mean trace in its
window [onset, end], exactly as *Extract Events* reads an event (its reader:
the `pre_ms` before the onset give `F0` — auto 10 frames; the peak searched over
the whole window and its time; the 10–90 % rise, the half-width, the area; the
rise–decay fit): `T_peak`,
`amplitude` (and `height`), `F0`, `dF_F0`, `duration` (the half-width), `area`,
`rise` and `decay` (the fit's where it stands, else the measured rise and a
blank decay) — read twice: once with the peak searched over the whole window,
then at the peak found, so the reader's weak test and the excursion's end
apply as they will when *Extract Events* reads the row; a row measured weak
— its 3-sample average not `weak_sd` noise SDs clear of its F0 (the *Weak
bar* box; *Extract Events*' bar, 5 by default, 0 = no row is weak; set the bar
you will extract with, so what shows weak here is what the extraction will
leave out) — is said so in the note, and a row that could not be measured (its
window on no data) has those numbers blank. On an added or merged row `criterion`,
`p_false` and `threshold` are blank — nothing detected it. A moved or redrawn
row keeps its detection's `criterion`. An untouched row keeps every number.
The other columns of the table (`object`, `fit_t`, a stimulus's `stim`) are
carried by origin: an added row's blank, a merged row's the first member's;
the footprint's own columns (`n_px`, `area_um2`, `extent_um`) of a row whose
footprint the review drew — merged, redrawn, added — are that footprint's.
**The event's end**, for a row the finder wrote, is where *Extract Events*'
reader ends it: its own automatic window past the peak (3 decays; 3 × twice the
duration without a decay; at least ten frames — the reader's `window_frames`,
not a copy of it), **no later than a frame before the next event inside its
footprint** (the first row in play, on its plane and channel, whose position
lies inside the footprint and whose onset comes after its own; never short of a
frame past its own peak; rows of the same footprint at other pixels that start
before it peaks are the same event seen there), and no later than the
recording's last frame. A rejected row cuts nothing; on a single trace every
row is the trace's. A row the review measures again takes its window from its
**measured** peak and decay, cut again and measured again until it stands — the
numbers *Extract Events* will read it with. So a slow bank's three decays no
longer run a row over the footprint's next firings, and the bands of the
dialog show what is read. An end you set (a moved end, a split's cut, an added
event's window) is yours and is not cut; a merge holding a set end and an
automatic one ends at the later of the two. Two differences remain: a row the
reader would leave out as **weak** (its default) still cuts the review's
windows, so the band is the `keep_weak` reading (the reader re-reads the events
a weak one bounded); and the reader joins the rows of one footprint into one
event transitively and holds each pixel once, where the review skips a row of
its footprint at another pixel that starts before it peaks (on Kai's DF0163
line 36 of 4 924 events differ that way) — and an edit on a line-scan row the
reader joins into another row's event (one event seen at several pixels) is
read as that event's, so its moved end does not reach Extract Events. A row that starts on another event's tail — a wave that
follows a wave over the same pixels — reads that tail as its F0 with a short
pre window: set `pre_ms` longer, or move its onset; the finder's fit, which
took its baseline over a longer window, is not re-run.

**The note** says what the review did — rows in and out, the verdicts, the
edits applied and left out with why, the edits of other trials not counted,
the rows measured again, the ones measured weak — and the footprints it
carries.

## Reading the result

- `review` — the verdict per row (its `value_names`: accepted, rejected,
  edited, added, merged). A reviewed table read by *Extract Events* without
  `keep_rejected` gives rows whose `event` column still names the table's row
  (the rejected ones are left out, not renumbered).
- `roi` — the footprint, renumbered into the reviewed table's ROIs: the input's
  footprints come first in their order, so an untouched row keeps its number.
- `t_end`, `t_base` (s; NaN where the reader's own rule applies) — the window
  the review measured a row with, carried to its readers: the end you set (a
  moved end, a split's first half, an added event, a merge holding one), and a
  split's second half's baseline (its first half's onset). *Extract Events*
  (1.3.0) reads each row with them, so it reads what the review showed; a second
  review keeps them.
- The table binds back to the image the finder's does (the same bin specs), so
  it displays, exports and re-derives as any event table.

<!-- examples:begin EventReview -->
## Worked examples on the template data kit: EventReview

No worked example on the kit yet.

<!-- examples:end EventReview -->

<!-- parameters:begin EventReview -->
## Parameter reference: EventReview 1.2.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `default` | string | `"accepted"` | `accepted`, `rejected` | What a row no edit names is: accepted (the usual), or rejected - then only the rows accepted by an edit are in play (a short list picked from a long table) |
| `edits` | array | `[]` |  | The review's edits, in order, each an object: {row, verdict: accepted\|rejected} - a verdict; {row, onset_s} / {row, end_s} - the onset or the end moved (s); {row, footprint: ROI JSON} - the footprint redrawn; {rows: [..], merge: true} - one event (the union of the footprints, the earliest onset, the latest end); {row, split_at_s} - two events, cut there; {add: {footprint: ROI JSON, t0_s, t1_s, channel, z_um, polarity}} - an event drawn by hand. `row` 0-based in the input table; `T` (the row's onset, s) checks it is the same event on another file (more than a frame off: the edit is left out with a warning, the step carries on); `trial` restricts an edit to that trial of a set |
| `pre_ms` | number | `0` |  | A row the review touches is measured again over its window [onset, end]: the frames before the onset its F0 is read over, ms (Extract Events' pre window). 0 = auto: 10 frames. A row that starts on another event's tail reads that tail as F0 with a short pre window |
| `weak_sd` | number | `5` |  | The weak bar a measured row is read at, as Extract Events' weak_sd: its 3-sample average must stand this many of its noise SDs clear of the baseline, or the row is said weak (Extract Events leaves it out unless keep_weak or a lower weak_sd). 5 = Extract Events' default; 0 = no row is weak. Set it to the bar you will extract with, so the review shows what the extraction will keep. |
<!-- parameters:end EventReview -->

<!-- speed:begin EventReview -->
## Speed and threads

**Runs on one core** — the edits apply on one core; a row measured again reads its footprint as EventExtract does. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end EventReview -->

## Design & implementation (1.2.0, Stage 4 increment 151)

*(0.9.154, increment 164, the dialog only (the operation's version unchanged; Kai, 2026-12-08): the traces go out — the pooled plot's trace tools write every row in play (`pooled_table`, read at the export, not the live pool's 300: t from onset, mean, SEM, n, each event's ΔF), and *Export traces* left of *Extract…* writes the selected rows' window ΔF and whole-recording F (`selected_table`), both through `DecayPanel`'s one table writer (`set_export_table` / `table_text`, the panel's Export and Copy values); the window reading is one function for the plot and both exports (`window_dF`, `pool_accepted`, `pool_stats`). Rows in play are now counted on trials whose movie is not in the session too (the placeholder then says so). 0.9.144, 162he-i, the operation's version unchanged: the footprint and add edits read their footprint as an operation reads a region (`roi_for_operation`) - the review of 162hd-g, L-b; 0.9.143, 162hd-g, the operation's version unchanged: a footprint off its item's x-y plane is refused (`evx::footprint_pixels`) - the review of 162hd-f, L-1; 0.9.82, increment 154k (the dialog; the operation is unchanged): a click on the picture selects the listed event whose footprint holds the pixel (`select_at_pixel`, through `ops::evplace::rows_at` on the reviewed rows and their footprints, any plane and channel), and a row selected puts the picture's cursor on the event's own pixel (`evplace::centre_pixel`). The cell: `ev154k` on DF0163's 18 rows — 18 of 18 both ways. From the independent review: the picture sends a click twice (press and release) and the event chosen moves the frame, so the second signal could choose the pixel's other event — the same pixel at the frame the choice left is one click (`click_x_`, `click_frame_`); an edit moved the cursor the user had placed (`cursor_by_click_`); a click replaced a multi-row selection. 1.0.0 2026-10-29, increment 147a: the event plan's E5, the review as an operation; 1.0.1 147b: the review dialog — `Result` carries per output row its input row, the edit that made it, its window's end and whether it measured weak, and per edit whether it was applied; the footprint trace reader `psloc::pixels_trace`; 1.1.0 147c: the end rule, a split's baseline, the footprint columns; 1.2.0 151: `weak_sd`, the weak bar a measured row is read at)*

- **`ops/event_review.{h,cpp}`** — the engine. `parse` (the edits from the
  schema's `edits`, each checked: a verdict that is not accepted / rejected, an
  addition without its footprint and window, a merge of one row, an edit that
  says nothing are errors — the step refuses); `review_table`: the input's
  rows (`read_event_table`) each a `Work` with its verdict (the input's
  `review` where it has one, else `default`), its origin row, its end
  (`row_end_s`: EventExtract's automatic post window, `raw_end`; then `cap`,
  147c) and whether to measure
  it again; the edits in order — a row found by its index and, when the edit
  carries `T`, its onset within a frame (`find_row`; `where` maps an input
  row to its Work: a split moves the rows after it), the verdict, the onset /
  end (refused outside the window), the footprint (the ROI's pixels on the
  searched grid through `evx::footprint_pixels`, the row's position its
  centre), the merge (the union of the members' pixels, 4-connected or refused,
  outlined by `outline_footprint`; the earliest onset's row carries it, the
  others `gone`; a later edit naming a gone row warns), the split (the second
  half inserted after the first), the addition (the table's most common
  channel, plane and polarity unless given); then every Work to measure is
  read through `evx::extract_table` with one probe row (`T_peak`, `rise`,
  `decay` blanked so the reader searches the peak from the onset; `pre_ms`
  auto, `post_ms` the window's length; `keep_weak` on, the weak bar `weak_sd`
  (1.2.0; EventExtract's default 5 until then, which the "measured weak" warning
  named since 0.9.63); no localisation) and its
  `Event` gives the row its numbers; the output through `make_event_table`,
  the input's other columns added by name and filled by origin (`set_cell`
  by the column's type), `review` a U8 column with `value_names`; the
  amplitude unit the input's; `rejected_rows` (the one rule the consumers
  read: 1 per row where `review` is rejected, empty without the column).
- **The end rule (`cap`, 147c)** — the reader's Pass 4 in
  `ops/event_extract.cpp`: an automatic end (`raw_end`, from `evx::window_frames`) is cut a frame before
  the first onset frame after the row's own among the rows in play (not
  rejected, not merged away) on its plane and channel whose position pixel lies
  inside its footprint, floored a frame past `max(onset, peak_s)` (the finder's
  peak; a merge's latest member's); a row of the same footprint at another
  pixel that starts before the row peaks is skipped (the reader's Pass 0). The
  onsets in play are indexed per (plane, channel, pixel) by frame
  (`build_onsets`); a row looks only at the pixels of its footprint's box and
  tests a candidate's pixel with the point form of RoiData's rasterisers (rect,
  square, circle, ellipse, polygon — the same float arithmetic, so the reader's
  pixel set; anything else, or a footprint anchored on another grid, through
  `evx::footprint_pixels` once); a single trace is every row's footprint, a
  row without one reads the disc of its sigma (the reader's fallback). A split
  or a moved onset caps its row before its check (`cap_one`); every row is
  capped once the edits are applied (`cap_all`), clipped to the last frame.
  An end the user gave (`end_s`, a split's cut, an added window) is
  `user_end` and is kept. A footprint whose box holds more pixels than there
  are onsets on its plane gathers the onsets inside it once (a region shared by
  every row of a trace-mode table: 5 000 rows on 512² took seconds a gesture
  scanning the box per row). Cost: ~5 ms a gesture at 16 384 rows.
- **A split's baseline (147c)** — the second half is measured through
  `evx::extract_table` with `RowWindows::t_base_s` = the first half's onset
  (`base_t`: a time, read on the second half's own footprint, so it stands
  whatever happened to the first half after the split): the reader reads F0 and the noise over the first half's pre window
  and tests weak against that noise (before, its own pre window — on the first
  half's peak — gave both, and a re-referral after the reading fixed only the
  F0). The table carries it as `t_base` and the user's ends as `t_end`, so
  *Extract Events* reads the rows the same way. The halves' link (`f0_from`)
  is shifted when a later split inserts a row before it.
- **A measured row's window (147c)** — an automatic end is re-derived from the
  measured peak and decay (`auto_end`), cut again (`cap`) and the row measured
  again while the end or the peak moves by more than half a frame (at most three
  readings; a set end is passed to the reader as `t_end` so the reading stops
  there);
  `user_end` and `raw_end` are kept apart, a merge taking the later of each.
- **`plugins/event_review_operation_plugin.cpp`** — `EventReview` 1.1.0: on
  an event table (a set maps trial by trial, each table taking the edits that
  name its trial or none); the item the events were found on through
  `event_table_source` (the table's node's single input, past an event table);
  the result `finish_op_scatter` + `attach_event_footprints`; every warning
  also an `op_note` (the lane's). Registered in `builtin_plugins.cpp`.
- **The consumers** (147a): `event_table_source` in `ops/event_footprints.h`
  (the mirror and the re-mirror use it: a reviewed table's footprints land on
  the movie, not on the finder's table); EventExtract 1.2.0 leaves the
  rejected rows out before its engine runs (they are no events to the others
  either) and maps each event's `row` back to the table's, `keep_rejected`
  reads them; `psloc_run` carries `rejected` and `psloc_confirmed` starts a
  rejected row off (PSLocalisation 2.5.1, EventItems 1.2.2), `psloc_movie_of`
  walks past an event-table parent; `psd2d_trials` skips rejected rows
  (PSDiffusion2D 4.11.2); `evx::footprint_pixels` and `outline_footprint`
  exposed for the engine (reuse, not duplicate).
- **What is deliberately not here.** A detection: an added event has no
  `criterion`. A mask footprint: a merged footprint is a polygon (it draws,
  saves and remaps; a mask does not), hence the one-region rule. Editing the
  finder's table in place: the graph could not re-derive it. The dialog: 147b.

### Tests (`tests/core/test_event_review.cpp`, 16)

A verdict flags the row and nothing else moves (the finder's table keeps its
rows; the reviewed table's columns equal the input's; `review`'s value names;
the footprints copied; `event_table_source` and the mirror reach the movie;
EventExtract leaves the rejected row out with `event` the table's row, reads it
with `keep_rejected`, says "nothing to do" when every row is rejected;
PSLocalisation's event mode starts it unconfirmed; `psloc_movie_of`); an added
event measured against a planted transient over its drawn 3 × 3 footprint
(`F0`, `amplitude`, `dF_F0`, `T`, `T_peak` inside the window, `criterion`
blank, its own ROI, EventExtract reading it over 9 pixels); a merge of a spot's
two firings (the union footprint, the earliest onset, the absorbed row's later
verdict warning, a merge of footprints apart refused), a split (the halves
side by side, the second's `criterion` blank) and a moved onset, each measured
again; an edit naming a row past the end, or an onset not the row's, left out
with the reason in the note and as the lane's note, the rest applied; bad edit
lists refused; the three doors (dialog = pipeline = the edits replayed) give
one extraction, the session round trip full and lean (the lean re-derivation
replays the edits through the graph) keeps `review` and the ROIs; the schema,
describe and help. 147b: the bookkeeping the dialog reads, `pixels_trace`.
147c: a window ends where the reader ends it (a spot's second
firing cuts the first, an event elsewhere does not, a rejected one does not,
the floor a frame past the peak, a split's second half inherits the cut, a cut
past it refused, a user's end kept) — on a movie, a line scan's band and a
trace; the point form equals the rasteriser's pixel set (120 random rects,
squares, circles, ellipses and polygons against a MASK of the same raster); a
split's second half on the first half's baseline (a cut at a slow event's peak:
not weak, one F0); two splits keep each second half on its own first half; the
footprint columns of a merged, an added and a redrawn row; Extract Events on a
reviewed table reads a split's second half on its first half's F0 and keeps it,
and reads to the user's end; on a trace without decays every untouched row's end
is the reader's `Event::last`.

## Changelog

- **1.0.0 (Stage 4, increment 147a, 2026-10-29)** — the operation.
- **1.1.0 (Stage 4, increment 147c, 2026-10-30)** — Kai's findings on his
  MUnit_1 / MUnit_2 tables through the dialog. **A finder's row ends where
  Extract Events reads it**: the reader's own automatic window (its
  `window_frames`), cut a frame before the next event inside its footprint
  (never short of a frame past the row's peak), at the last frame — not three
  slow decays on over the footprint's next firings (MUnit_2's row 4 ran
  14.96–39.4 s over two more firings, and a split's second half with it); a
  measured row's window from its measured peak and decay, measured again until
  it stands. **A split's second half is read on the first half's baseline** —
  F0 and noise — so it is no longer "measured weak" because its own pre window
  lay on the first half's peak (MUnit_2 row 5, dF/F0 1.5); and two splits keep
  each second half on its own first half. **The table carries the windows**
  (`t_end`, the user's end; `t_base`, a second half's baseline) and Extract
  Events 1.3.0 honours them. **`n_px`, `area_um2`, `extent_um`** of a merged,
  redrawn or added row are its footprint's (MUnit_1's merged row said 124 px
  for the union's 121). The dialog's title on a row of its own (it wrapped into
  four lines beside the seven buttons). An independent review found the first
  version's ends 8–14 frames short of the reader's on a line without decays,
  its re-measured rows cut at the finder's old peak, and Extract Events still
  reading a second half on its own pre window: all fixed here.
- **1.0.1 (Stage 4, increment 147b, 2026-10-30)** — the review dialog
  (`tools/fimas_viewer/src/event_review_dialog.{h,cpp}`: the list of the
  reviewed rows with filters, the footprint on the movie, the footprint's mean
  trace over the whole recording with the bands' edges draggable and the F0 pre
  window shown, the pooled time course, Accept / Reject / Merge / Split at the
  cursor / Redraw / Add / Undo, the edit list, Apply and Extract…, trial sets);
  *Review…* on the finders' dialogs; `Result` gains the per-row bookkeeping
  the dialog reads (`origin`, `made_by`, `end_s`, `weak`; `applied` per edit)
  — the operation's output is unchanged; the whole-recording footprint trace
  is read by `psloc::pixels_trace` (the extraction's reading; `site_trace`
  calls it, and its `Sampler` is one pixel wide on an absent axis — a trace
  with a zero sample crashed it). `parse`: `Edit::source` (the edit's index
  in the array; a verdict naming `rows` is one `Edit` per row), `T` as an
  array (one onset per row of such a verdict), one row per expanded edit
  (not a copy of them all); the input's footprints copied by the copy
  constructor (a JSON round trip was most of a review's time on a
  whole-field table).
- **1.2.0 (Stage 4, increment 151, 2026-11-09)** — `weak_sd`: the weak bar a
  measured row is read at, as *Extract Events*' (5; 0 = no row is weak; refused
  below 0), the *Weak bar* box in the dialog beside the F0 window; the warning
  names the bar ("not 3 noise SDs clear of the baseline"); `describe_params`
  says it when it is not 5. The review measured at the reader's default and a
  bar lowered for a recording (150: Kai's iGlu events read 2–4 SDs on their
  footprint mean) could not be seen in it. Test:
  `EventReview.TheWeakBarIsAParameter` (an event added on noise weak at 5, not
  at 0, every other number the same; −2 refused; the schema, `describe_params`).
  Its pass closes with Eventfinder2D's (151).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
