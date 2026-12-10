# The Event Analyser workspace, and the event analysers' dialog

**What it is.** Two windows on a photon (SPC / TCSPC) stream:

- the **Event Analyser workspace** (*Analyser → Event Analyser (photon stream)…*): the stream's intensity trace, a gate under it, a region, and six panes that each show one event analyser — FCS, FCCS, FLCS, G2Corr, PCH, FIDA, CountStats, EventInterval, DecayStats, MCS, FLID, BurstSearch — on the **same photons**, side by side. It is for looking;
- each analyser's **own dialog** (*Open in dialog* on a pane, or Alt + double-click on a saved result): the same gate, **Calculate** and **Apply**. It is for the result you keep.

Both run the registered operation itself: what a pane shows for some parameters is what the dialog computes and saves for them, and what a batch or a recording replays.

**When to use it.** First, on any photon stream: is the signal steady, bleaching, bursting — and which stretch of it is worth analysing? Then read several statistics of that stretch at once (a correlation with its brightness histogram and its decay), choose the parameters, and send the one you want to its dialog.

## The workspace

**1. Which photons.** Every pane works on the selection made at the top:

- **the gate** — the slider under the intensity trace. The whole trace (as it opens) is the whole stream; drag the ends in to keep a stretch. It is the operations' `time_range_ticks`: counted from the first photon, both ends included;
- **the region** (a scanned image only) — *Whole image*, one of the item's **area ROIs** (the list mirrors the ROI Manager; the draw buttons arm the main viewer's tools), or the **pixels under the cursor** (the cursor button follows the main viewer's cursor and its bin; a click on the preview picks a pixel). It is the operations' `rois`: only the photons recorded inside are used. The preview image shows the photons in the gate, with the region outlined.

The line under the top row says what is selected, how many photons the gate holds, and **the clock** — where a tick's length comes from (the file's own macro clock, else acquisition time / the photons' span, else none: the axes are then in ticks).

**2. The panes.** Each has a picker (any of the twelve analysers), the analyser's own parameter table (hover a name for what it is; **?** opens its Help page beside the panes), and its result:

| the result | shown as |
|---|---|
| FCS, FCCS, EventInterval, PCH, DecayStats, G2Corr, MCS | a curve (correlation lags on a log axis; G2Corr's delay on a linear one, through zero) |
| FLCS with patterns, MCS per detector | one curve per species / detector, each in its colour |
| FIDA; FCS, FCCS and FLCS without `patterns`, with `fit_model` | the measured P(k) or correlation with the fitted one over it |
| CountStats | one column at a time — Mandel's Q first; the picker has mean, variance, Fano, windows |
| FLID | a map (intensity across, mean arrival time down) |
| BurstSearch | a table, one row a burst |

Above it is the **readout**: the sentence the operation writes on its result — what it did, its headline numbers (g at the shortest lag; N and q with their errors; g2(0) ± SE; the mean arrival time; …), the clock, and the selection ("time range: … ; region: 1 ROI(s); 4980 of 20000 photons"). In a pane it keeps to three lines and scrolls (its tooltip has all of it); in the dialog it is shown whole.

**When a pane shows no result it says why**, in the operation's own words: "FCCS needs two detector channels (this stream has 1)", "BurstSearch: No burst: no run of 20 photons with gaps <= 4 tick(s) (the automatic threshold…)", "No photon inside the region in the time range".

**3. A live look.** The panes recompute a quarter of a second after the gate or the region stops moving. To stay live they run on at most **600 000 photons**: when the selection holds more, each pane says so ("A live look at the first 600 000 of the 3 200 000 photons in the gate") and its readout counts the photons it used. The dialog uses them all.

**4. Open in dialog.** Hands the pane's analyser, its parameters and the gate to the analyser's own dialog on the item. A listed region is selected on the main viewer, so the dialog's *Restrict to selected ROI* applies it; the pixels under the cursor are not an ROI of the item and are **not** carried (the dialog's banner says so — draw an ROI to keep such a region).

## The dialog

The parameters (built from the operation's own schema; Help / F1 for each), beside the stream's trace with the gate. **The gate and the form's `time_range_ticks` are the same thing** — drag the gate and the numbers follow; type the numbers (or `time_range_s`, in seconds) and the band follows. The exact numbers are the form's, and the line under the trace words exactly those; the band shows them to the slider's step (1/512 of the stream).

With ROIs selected on the item when the dialog opens, ***Restrict to selected ROI*** appears, ticked, under the parameters and the Result box, above the button row: only the photons recorded inside are used.

**Calculate** runs the operation and shows the result without saving it: the sentence the operation writes on it in the **Result** box beside the parameters, above the button row (0.2.175, Final Pass Principles §9 — it was under the row, over the curve), and its curve, map or table under the row; **Apply** saves the result shown (or computes it first). If the operation gives no result, the message says why. Array parameters left empty (`gate_bins`, `patterns`, a time range) are left out of the recording: empty means "not given".

Re-opening a saved result (Alt + double-click) puts its parameters and its gate back.

## Tips

- On a **scanned image** a region is visited once per frame: its photons come in runs a frame apart. A correlation or an interval histogram of a region shows the scan period first; a bin shorter than a frame only sees inside one visit.
- PCH and FIDA count in windows of `bin_time_s` (1 ms) when the clock is known — set it (or `bin_ticks`) to the time scale of the fluctuation; their readout gives the window used.
- The preview image and the trace are pictures to choose on (sampled when there are many millions of photons); the numbers are the operations'.

## Design & implementation

*(§3.6 increment 65, 2026-10-05; the workspace was built view-only in 2026-06, design `FIMAS_Event_Analysers_Design.md` §12)*

**Purpose.** The GUI half of the event-domain block: the design's "pure front-end — every control maps to an op's `(name, params_json)`", which the first workspace was not.

**What was wrong (found by reading the code against the operations of increment 64, then by the offscreen harness).**

| | before | now |
|---|---|---|
| the selection | the workspace copied the gated / region photons into a scratch stream of its own — capped at 600 000, uncalibrated, with no metadata — and ran the ops on that. Nothing an operation could be asked for again: the workspace was view-only because there was nothing to record | the gate is `time_range_ticks`, the region is `rois`; the panes run the registered operation on the item with them (`event_selection`, `core/src/plugins/event_op_common.h`) |
| the clock | the workspace's own (acquisition time / span), injected into six ops; PCH / FIDA deliberately left without one, so `bin_time_s` in their table did nothing | the operation's (`event_clock`: the file's macro clock first); the trace is drawn on the same one |
| DecayStats — a default pane | "result is not a curve" (its axis is TCSPC; only SPATIAL_FAST / TEMPORAL were drawn) | its decay |
| FLID, BurstSearch, CountStats | not offered (a map, a table, a table of different quantities) | a map, a table, a column picker |
| FLCS species, CountStats columns | the second column drawn as a "model" over the first | species as curves; only a column named `model` (FIDA's) is an overlay |
| G2Corr | on a log axis: the negative half of the delay, and zero, not drawn | a linear axis |
| a failure | "<op>: no result" | the operation's reason (the reporter's message, `event_fail`) |
| the numbers | on the console | the readout (the result's note) |
| the cap | silent | said, per pane, with the count |
| the gate at opening | the middle third of the stream | the whole stream |
| the dialog | its own live curve from a scratch run on every keystroke — the whole item even with *Restrict to selected ROI* ticked, which Apply then used; a 2-D result drew nothing | the analyser frame: Calculate goes through Apply's route |

**Structure** (`tools/fimas_viewer/src/`).

- `event_gate_strip` — the trace + the gate. `write_range` / `read_range` are the only two places a gate becomes a parameter and back: ticks from the first photon, `[floor(lo/512·T), floor((hi+1)/512·T) − 1]` for slider bins lo..hi of a stream of T ticks; the full range writes nothing.
- `decay_panel` (the shared plot): an x tick label that would run into the one before it is left out (seven decades of lag on a pane a third of a window wide wrote "1e-071e-061e-05…").
- `event_result_view` — a result in the form it has, decided from its axes (two spatial axes: a map; BurstSearch's burst × column: a table; else a curve along SPATIAL_FAST / TEMPORAL / TCSPC, the columns of a PARAMETER or CHANNEL axis as curves), with the per-operation choices (which column first, points or a line, the y label) in one table. The readout is the last part of the result's note (an operation appends to the note its input carried).
- `event_gui_common` — the twelve with their glosses, `run_event_op_scratch` (the operation on a shallow copy in a throwaway store, the 5-argument `execute` with a reporter that keeps the last message), what an item lacks for an operation, the schema without the selection keys.
- `event_analyser_pane` — picker + `ParamTable` + `EventResultView`; `run_params()` = the table's parameters with the workspace's selection written over them.
- `event_analyser_workspace` — the selection (`selection()`, and `live_selection()`: the same with the range ending at the tick of the 600 000th photon of the selection — found by one pass over at most 12 million photons of the gate when a region is in play); the region's pixels come from `roi_restrict_mask`, the function the operations use.
- `event_analyser_dialog` — `OpDialogBase`'s analyser frame; `build_params` drops empty arrays.
- `OpDialogBase::launch_op_with_requester` (+ `OpDialogLauncher::launch_with(…, route_note)`) — a dialog opened with parameters from another window, its banner saying from where.

**The same result everywhere.** A pane, the dialog's Calculate, Apply, a recording replayed and a batch all call `OperationPlugin::execute(name, params_json)`; the selection is in the parameters. The offscreen harness (`gui65`) checks pane == operation and Calculate == operation value for value, for the whole stream, a gate, and a gate with a region.

**Edge cases.** A stream in one tick: no gate (the strip says so). An ROI not drawn on the image plane: the region stays the whole image and the status line says why. A region with no photon in the gate: each pane gives the operation's "No photon inside the region in the time range". The slider has 512 steps: a recorded range is shown to the nearest step and kept exactly in the form.

**Performance.** A gate or region change costs one pass for the preview image, one for the live cut (with a region), and six operations on at most 600 000 photons, 250 ms after the last change. A change of the scene that leaves the region's pixels as they were recomputes nothing.

**Not built.** A save from the workspace itself (it goes through the dialog, which has the frame, the progress and the undo); the design's linked τ axes and method tree; live acquisition into the panes.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
