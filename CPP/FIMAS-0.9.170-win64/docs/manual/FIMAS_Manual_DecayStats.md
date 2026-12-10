# Decay statistics (DecayStats)

**What it does.** Histograms the micro (TCSPC) time of every selected photon — the fluorescence decay of the whole stream — and gives its model-free moments.

**When to use it.** A quick look at the decay of a point measurement or a region: where the peak is, the mean arrival time, whether two measurements differ. Use the lifetime analysers for a lifetime.

**Output.** The decay (`<item>_decay`) on the TCSPC axis. `photons`, `peak`, `mean_arrival`, `mean_from_peak` and `sd` are in the note and under `root|result|DecayStats|…`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it; the decay stays on the input's TCSPC axis. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** `mean_from_peak` is about the lifetime for a single-exponential decay on a narrow response (0.95 of it at 10 bins: the micro time is the bin's start; shortened further by the end of the TCSPC range, lengthened by background).

## At a glance

**What it is for.** The decay histogram of a photon stream — the micro (TCSPC) time of every selected photon — with its model-free numbers: the peak, the mean arrival time and its standard deviation. It takes photon (SPC) event data with a TCSPC axis.

**When to use it — and when not.** *When to use it* above gives the cases: a quick look, or a comparison of two measurements. The numbers are not a fit. For a lifetime use a lifetime analyser such as `ExpFit`. For the arrival time window by window, against the brightness, use `FLID`. The operation refuses an input that is not photon data, an empty table, a stream with no TCSPC axis, a selected channel with no photon, and a time range or region that holds no photon. The reason is shown where the operation was run.

**Choosing the parameters.** There is no bin to choose: the histogram is on the input's own TCSPC axis. The three parameters only select photons. `channel` takes one detector (`-1`, the default, takes all). `time_range_s` or `time_range_ticks` keeps a stretch of the recording, read off the `MCS` trace. A region of a scanned image is set with *Restrict to selected ROI* in the dialog; see *A stretch of the recording* above.

**What you get, and how to read it.** One item, `<item>_decay`: counts against the TCSPC axis, in ns when it is calibrated and in bins otherwise. The axis keeps the input's origin. The note and the metadata carry `root|result|DecayStats|photons`, `peak`, `mean_arrival`, `mean_from_peak` and `sd`, in the unit of the axis. A table whose photons are not in arrival order is put in order first, and the note says so. Two readings go wrong. `mean_arrival` is a position on the axis, not a time after the peak. `mean_from_peak` is about the lifetime only for a single-exponential decay on a narrow response: the end of the TCSPC range shortens it and background lengthens it (see *Tips* above). A micro time beyond the axis is counted in the last bin.

<!-- examples:begin DecayStats -->
## Worked examples on the template data kit: DecayStats

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f16_stream_decay.fimas`, item `decay_stream`** (a point decay: 20 000 photons, delta response at bin 20 of 256 (50 ps bins), lifetime 25 bins = 1.25 ns)

```json
{}
```

the mean arrival time after the peak is the lifetime (a delta response). It returns: the result's `mean_from_peak` = 1.25 (within 0.05); the result's `peak` = 1 (within 0.051).

<!-- examples:end DecayStats -->










<!-- parameters:begin DecayStats -->
## Parameter reference: DecayStats 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end DecayStats -->

<!-- speed:begin DecayStats -->
## Speed and threads

**Runs on one core** — one pass over the photons. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end DecayStats -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** The stream's decay histogram and arrival-time moments.

**Inputs / outputs.** Input: SPC with a TCSPC axis. Output: ND, TCSPC, counts.

**Algorithm.** `events::decay_stats`: one pass — the histogram, the sum and sum of squares of the micro time (the unbiased variance), the fullest bin.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind).

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("ch=all" for the defaults). The result's note says what was done and the headline numbers are in its metadata under `root|result|DecayStats|…`.

**Edge cases.** No photon in the selected channel: refused. A micro time beyond the axis is counted in the last bin. The output axis keeps the input's origin.

**Performance.** O(N).

**Tests.** `tests/core/test_decaystats.cpp`: the moments exact, the channel filter, the output on the TCSPC role; `TheMomentsAreInTheResult` (τ 10 bins: `mean_from_peak` 0.90–1.00 τ; populations 0.940–0.967); `TheAxisKeepsTheInputsOrigin`.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** The origin of the TCSPC axis (kept from the input; it was reset to 0). The decay and its moments are unchanged. The moments from the console into the note and metadata; the TCSPC origin kept (it was dropped); `canApply` needs more than one TCSPC bin; `help_text`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
