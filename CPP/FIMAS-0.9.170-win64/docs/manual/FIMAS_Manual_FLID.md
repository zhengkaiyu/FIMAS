# Lifetime–intensity distribution (FLID)

**What it does.** Cuts the stream into windows; for each takes its photon count and the mean arrival time of its photons after the laser pulse, and counts the windows in each (count, arrival time) cell.

**When to use it.** States that differ in brightness and lifetime — a quantum dot's on and off states, a bright short-lived and a dim long-lived species — show as separate islands, with no model.

**Output.** A 2-D map (`<item>_flid`): intensity (photons per window) across, the window's mean arrival time up (ns when the TCSPC bin is calibrated), the value the number of windows.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `bin_ticks` | 0 | Window width in macro ticks (overrides bin_time_s) |
| `bin_time_s` | 0.001 | Window width in seconds (used when the clock is known) |
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `intensity_cap` | 256 | The largest count on the intensity axis; windows with more go in its last column |
| `lifetime_cap` | 0 | The largest TCSPC bin on the arrival-time axis; later means go in its last row (0 => from the data, at most 4096) |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** The mean arrival time is measured from the start of the TCSPC range: the lifetime plus the position of the instrument response; a window of mostly background sits near the middle of the range. Use windows of tens of photons: with a handful the arrival time scatters by lifetime / √count. Windows with no photon are not in the map (the note counts them).

## At a glance

**What it is for.** A two-dimensional histogram of time windows, by the photon count of each window and the mean arrival time of its photons after the laser pulse. It takes photon (SPC) event data with a TCSPC axis.

**When to use it — and when not.** *When to use it* above gives the case: states that differ in both brightness and lifetime. Without a TCSPC axis the operation is not applicable; `PCH` gives the distribution of the counts alone. For the decay of the whole stream use `DecayStats`. The operation refuses data that is not a photon stream, a time range or region that holds no photon, a stream with no complete window that holds a photon, and a window that would give more than 16.7 million windows. The reason is shown where the operation was run.

**Choosing the parameters.** The window decides the result: `bin_time_s` (default 1 ms) when the clock is known, or `bin_ticks`, which overrides it. Choose it so that a window holds tens of photons; with a handful the arrival time scatters by lifetime / √count. The `mean` of `PCH` at the same window is the photons per window. `intensity_cap` (default 256) and `lifetime_cap` limit the two axes: raise a cap when the note reports windows over it. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One map, `<item>_flid`: intensity (photons per window) across, the mean arrival time up (ns when the TCSPC bin is calibrated, bins otherwise), the number of windows as the value. The note gives the complete windows, the window used, the windows with no photon, any windows over a cap and the clock's source; the metadata carries `root|result|FLID|windows`, `empty_windows`, `bin_ticks` and `tick_seconds`. A table whose photons are not in arrival order is put in order first, and the note says so. Two readings go wrong, both in *Tips* above. The arrival time is measured from the start of the TCSPC range: it is the lifetime plus the position of the instrument response. A window of mostly background sits near the middle of the range.

<!-- examples:begin FLID -->
## Worked examples on the template data kit: FLID

No worked example on the kit yet.

<!-- examples:end FLID -->










<!-- parameters:begin FLID -->
## Parameter reference: FLID 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_ticks` | integer | `0` |  | Window width in macro ticks (overrides bin_time_s) |
| `bin_time_s` | number | `0.001` |  | Window width in seconds (used when the clock is known) |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `intensity_cap` | integer | `256` |  | The largest count on the intensity axis; windows with more go in its last column |
| `lifetime_cap` | integer | `0` |  | The largest TCSPC bin on the arrival-time axis; later means go in its last row (0 => from the data, at most 4096) |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end FLID -->

<!-- speed:begin FLID -->
## Speed and threads

**Runs on one core** — one pass over the photons. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end FLID -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** The empirical joint distribution of window intensity and window mean micro time.

**Inputs / outputs.** Input: SPC with a TCSPC axis. Output: ND, SPATIAL_FAST (count) × SPATIAL_SLOW (mean arrival time), windows.

**Algorithm.** `events::mcs_window_stats` (count and micro-time sum per window, one pass), `drop_partial_window`, each populated window into its cell; counts above `intensity_cap` in the last column, means above `lifetime_cap` in the last row. The window: `bin_ticks`, else `bin_time_s` over the clock, else span / 1000.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable, nor is a stream whose TCSPC axis has fewer than two bins (`canApply` answers by kind and that axis). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("bin=0.001s ch=all" for the defaults). Through a trial set `tick_seconds`, `bin_ticks` are resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|FLID|…`.

**Edge cases.** No complete window with a photon: refused. No TCSPC axis: not applicable (every window fell in row 0).

**Performance.** O(N).

**Tests.** `tests/core/test_flid.cpp`: two populations land in their cells (49 of the second: the stream ends inside its 100th window); `NeedsAMicroTimeAxisAndSaysWhatItCounted`.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** One window fewer when the stream ends inside one. A stream without a TCSPC axis is no longer accepted. Complete windows; `canApply` needs the TCSPC axis; the y axis named "mean arrival time" (it said "lifetime"); the note (windows, empty windows, what the caps clamped) and metadata; the window shared across a trial set; the clock; `help_text`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
