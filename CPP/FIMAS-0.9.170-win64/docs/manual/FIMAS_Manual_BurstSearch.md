# Burst search (BurstSearch)

**What it does.** Finds bursts — runs of at least `min_photons` consecutive selected photons, each within an inter-photon-time threshold of the one before — and gives one row per burst.

**When to use it.** Single molecules crossing a focus on a sparse background: the start of burst-wise analysis.

**Output.** A table (`<item>_bursts`): `start` (from the first photon used: the stream's first, or the first inside the time range or region given), `size`, `duration`, `rate`, `mean_lifetime` (the mean micro time: an arrival time, not a fit). The number of bursts and the threshold are in the note and under `root|result|BurstSearch|…`; the note also says how the threshold was chosen.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `max_ipt_s` | 0.0 | Inter-photon-time threshold in seconds (used when the clock is known); 0 = automatic |
| `max_ipt_ticks` | 0 | Inter-photon-time threshold in macro ticks (overrides max_ipt_s); 0 with max_ipt_s 0 = automatic |
| `min_photons` | 20 | Minimum photons for a run to count as a burst |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's own times then count from the first photon used, and its note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** With no threshold given it is automatic: the longest gap for which a steady stream of the same mean rate would string fewer than 0.05 runs of `min_photons` together. It fails when bursts fill most of the recording (the mean rate is then the bursts' own): set the threshold from the gaps inside a burst.

## At a glance

**What it is for.** A search of a photon stream for bursts — dense runs of photons on a sparse background — giving one table row per burst. It takes photon (SPC) event data only.

**When to use it — and when not.** *When to use it* above gives the case. Look at the trace with `MCS` first. The automatic threshold does not suit a recording that bursts fill: with bursts over three quarters of the time it found none. The operation refuses data that is not a photon stream, a stream of fewer than two photons, a time range or region that holds no photon, and — with the automatic threshold (`max_ipt_ticks` 0, and `max_ipt_s` 0 or no clock) — a selection (after `channel` and `gate_bins`) of fewer than two photons or all in one tick, or `min_photons` 1 (the automatic threshold needs runs of two). Finding no burst is also a refusal: the message names the threshold used and suggests a larger threshold or a smaller `min_photons`. The reason is shown where the operation was run.

**Choosing the parameters.** Leave `max_ipt_ticks` and `max_ipt_s` at 0 for the automatic threshold: the longest gap for which a steady stream of the same mean rate would show fewer than 0.05 runs of `min_photons` in the whole recording. When bursts fill most of the recording, set the threshold from the gaps inside a burst. `min_photons` (default 20) is the fewest photons a run must have: larger rejects more background at the cost of dim molecules, and lengthens the automatic threshold. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One table, `<item>_bursts`, one row per burst: `start`, `size` (photons), `duration`, `rate` (size / duration) and `mean_lifetime`. `start` and `duration` are in s when the clock is known and in ticks otherwise; `mean_lifetime` is in ns, or in bins without a TCSPC calibration. The note gives the number of bursts, the threshold and how it was chosen, and the photons in bursts; the metadata carries `root|result|BurstSearch|bursts`, `max_ipt_ticks`, `photons_in_bursts` and `tick_seconds`. A table whose photons are not in arrival order is put in order first, and the note says so. Three readings go wrong. `mean_lifetime` is a mean arrival time, not a fitted lifetime. `start` counts from the first photon used, so with a time range it is not the time in the whole recording. A blank `rate` is a burst of no duration.

<!-- examples:begin BurstSearch -->
## Worked examples on the template data kit: BurstSearch

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f12_stream_bursts.fimas`, item `burst_stream`** (a steady background with 100 bursts of 60 photons)

```json
{}
```

the automatic threshold finds the 100 bursts and nothing else. It returns: the result's `bursts` = 100 (within 1); the median of the plane `size` = 62 (within 6).

<!-- examples:end BurstSearch -->










<!-- parameters:begin BurstSearch -->
## Parameter reference: BurstSearch 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `max_ipt_s` | number | `0.0` |  | Inter-photon-time threshold in seconds (used when the clock is known); 0 = automatic |
| `max_ipt_ticks` | integer | `0` |  | Inter-photon-time threshold in macro ticks (overrides max_ipt_s); 0 with max_ipt_s 0 = automatic |
| `min_photons` | integer | `20` |  | Minimum photons for a run to count as a burst |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end BurstSearch -->

<!-- speed:begin BurstSearch -->
## Speed and threads

**Runs on one core** — one pass over the photons. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end BurstSearch -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** Inter-photon-time burst search and raw per-burst aggregates.

**Inputs / outputs.** Input: SPC (two photons at least). Output: ND, SPATIAL_FAST (burst) × PARAMETER {start, size, duration, rate, mean_lifetime}.

**Algorithm.** `events::burst_search`: one pass growing a run while the gap to the previous selected photon is within the threshold. The threshold: `max_ipt_ticks`; else `max_ipt_s` over the clock; else `events::burst_auto_ipt` on the SELECTED photons — p from n (1 − p) p^(L − 1) = 0.05 (a run of L photons needs L − 1 gaps ≤ ipt, each with probability p = 1 − exp(−ipt / mean gap), after a longer one), ipt = −ln(1 − p) × mean gap.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("ipt=auto min=20 ch=all" for the defaults). Through a trial set `tick_seconds`, `max_ipt_ticks` are resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|BurstSearch|…`.

**Edge cases.** No burst: refused, the message naming the threshold used. A burst of no duration: rate NaN. `start` is relative to the first photon used — the stream's first, or the first inside the time range or region given; the note says "start is from the first photon used" (the MCS trace's origin; an absolute tick lost precision in the result's single precision beyond 1.6·10⁷ ticks).

**Performance.** O(N).

**Tests.** `tests/core/test_burst.cpp`: the engine, the burst table; `TheAutomaticThresholdIsTheFalseBurstBound`; `ASteadyStreamHasNoBurstsAtTheAutomaticThreshold` (four streams of 200 000 photons: 3 at most; the old default 8–25 each); `BurstsOnABackgroundAreFoundAtTheAutomaticThreshold` (100 bursts of 40: 97 found at least, 3 false at most; populations 100 and 0–1).

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** With `max_ipt_ticks` 0 (the default): which bursts are found — the automatic threshold replaces the mean gap (8–25 false bursts per 200 000 steady photons became 0–1). `start` counts from the first photon used. Durations in seconds as MCS. Measured (m64a): the default threshold — the mean gap — found 8–25 "bursts" in 200 000 photons of a steady stream (a gap is under the mean with probability 0.63, and 0.63¹⁹ × the stream is a dozen runs). The automatic threshold is the false-burst bound above: 0–1 on the steady streams, all 100 of 100 planted bursts 10–25 × denser than the background; with bursts over three quarters of the recording it finds none (said in the help). `start` from the first photon; NaN rate; the threshold shared across a trial set; the note and metadata; the clock; `help_text`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
