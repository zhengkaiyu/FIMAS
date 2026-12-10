# Inter-photon intervals (EventInterval)

**What it does.** Histograms the time between each selected photon and the one before it, and gives the mean interval, the rate and the coefficient of variation (SD / mean).

**When to use it.** To see what kind of stream it is without a model: a steady (Poisson) stream gives an exponential with CV 1; bunching (diffusion, blinking, bursts) an excess of short intervals and CV > 1; a regular or dead-time-limited one a deficit of short intervals and CV < 1.

**Output.** The histogram (`<item>_interval`): counts against the interval, seconds when the clock is known. The mean interval, rate, CV, the bin and the number of intervals beyond the histogram's range are in the note and under `root|result|EventInterval|…`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `bin_ticks` | 0.0 | Interval bin width in macro ticks (overrides bin_time_s); 0 = automatic |
| `bin_time_s` | 0.0 | Interval bin width in seconds (used when the clock is known); 0 = automatic |
| `channel` | -1 | -1 = all; >=0 = intervals within one detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `n_bins` | 200 | Number of linear interval bins |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** The bin is a whole number of ticks (a fractional one makes a comb of whole-tick intervals). Intervals longer than the range are counted in the note and are in no bin. Bin 0 holds photons in the same tick: on a coarse clock it is about half its neighbour — the clock, not antibunching.

## At a glance

**What it is for.** The distribution of the gaps between consecutive photons of a stream, with the mean interval, the rate and the coefficient of variation (CV). It takes photon (SPC) event data only.

**When to use it — and when not.** *When to use it* above gives the three signatures: CV 1, above 1 and below 1. The histogram is linear and covers `n_bins` × the bin, so it shows the short gaps. For how a fluctuation grows with the time scale use `CountStats`; for the correlation curve, `FCS`; for antibunching, `G2Corr` on two detectors. The operation refuses data that is not a photon stream, and a selection (time range, region, channel and gate) with fewer than two photons. The reason is shown where the operation was run.

**Choosing the parameters.** Leave `bin_time_s` and `bin_ticks` at 0 for the automatic bin: five mean intervals of the selected photons spread over `n_bins` (default 200), which holds 99.3 % of an exponential. Set `bin_ticks`, or `bin_time_s` when the clock is known, to fix the range yourself; a fractional request is rounded up to whole ticks. `channel` restricts the intervals to one detector. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One item, `<item>_interval`: counts against the interval, in s when the clock is known and in ticks otherwise. The note gives the number of intervals, the mean interval, the rate, the CV, the bin and the clock's source; the metadata carries `root|result|EventInterval|mean_interval`, `rate`, `cv`, `intervals`, `overflow`, `bin_ticks` and `tick_seconds`. With a clock the mean is in s and the rate in Hz. A table whose photons are not in arrival order is put in order first, and the note says so. Two points are misread, both in *Tips* above. Intervals longer than the range are in no bin: they are counted in `overflow`. Bin 0 on a coarse clock is about half its neighbour, which is the clock and not antibunching.

<!-- examples:begin EventInterval -->
## Worked examples on the template data kit: EventInterval

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f10_stream_steady.fimas`, item `steady_stream`** (a steady (Poisson) photon stream, 200 000 photons at a mean gap of 7.3 ticks of 50 ns: no correlation, Q = 0)

```json
{}
```

the intervals of a steady stream are exponential: CV 1, and the rate is the stream's. It returns: the result's `cv` = 1 (within 0.02); the result's `rate` = 2.73973e+06 (within 30000).

<!-- examples:end EventInterval -->










<!-- parameters:begin EventInterval -->
## Parameter reference: EventInterval 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_ticks` | number | `0.0` |  | Interval bin width in macro ticks (overrides bin_time_s); 0 = automatic |
| `bin_time_s` | number | `0.0` |  | Interval bin width in seconds (used when the clock is known); 0 = automatic |
| `channel` | integer | `-1` |  | -1 = all; >=0 = intervals within one detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `n_bins` | integer | `200` |  | Number of linear interval bins |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end EventInterval -->

<!-- speed:begin EventInterval -->
## Speed and threads

**Runs on one core** — one pass over the photons. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end EventInterval -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** The inter-arrival distribution of the selected photons and its first two moments.

**Inputs / outputs.** Input: SPC (at least two photons in the selection). Output: ND, SPATIAL_FAST (interval), counts.

**Algorithm.** `events::interval_histogram`, two O(N) passes: the moments of the selected photons' intervals, then the histogram. The bin is `ceil` of the request (`bin_ticks`, else `bin_time_s` over the clock), or — automatic — five mean intervals of the SELECTED photons over `n_bins`, rounded up. An interval at or beyond `n_bins × bin` is counted in `n_overflow`, not in the last bin. CV from the population variance.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("n=200 bin=auto ch=all" for the defaults). Through a trial set `tick_seconds`, `bin_ticks` are resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|EventInterval|…`.

**Edge cases.** Fewer than two selected photons: refused. CV is NaN with fewer than two intervals or a mean of 0. A table whose photons are not in arrival order is sorted first (the note says so), so no photon is skipped as a straggler.

**Performance.** O(N), two passes, no interval list stored.

**Tests.** `tests/core/test_eventinterval.cpp`: regular spacing, engine CV 0 and 1; `TheBinIsAWholeNumberOfTicks` (mean gap 73 ticks: bin 2, the comb measure under 0.15 — it read 0.50–0.53 at 1.825 ticks over 20 populations; a fractional request and a seconds request rounded up); `IntervalsBeyondTheLastBinAreCountedApart`; `TheAutomaticBinIsFromTheSelectedPhotons` (a sparse detector beside a dense one); `MeanRateAndCvAreInTheResult`.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** The bin (a whole number of ticks), the automatic range (from the selected photons), the last bin (it no longer holds the overflow); the time axis as for MCS. Measured (m64a): with a mean gap of 73 ticks the automatic bin was 1.825 ticks — neighbouring bins 1.5 × apart; the last bin stood 23–77 × over its neighbour (the overflow piled in); the automatic bin came from the unfiltered stream. All three fixed; the scalars moved from the console into the note and the metadata; the bin shared across a trial set; the clock; `help_text`. The op takes photon streams (the manual said it also took EventFinder lists: `canApply` never did).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
