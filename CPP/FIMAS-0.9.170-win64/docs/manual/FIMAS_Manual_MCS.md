# Intensity trace (MCS)

**What it does.** Counts the photons of a stream in equal windows of the macro (arrival) time: the trace I(t) of a point measurement. Each value is the number of photons in that bin.

**When to use it.** First, on any photon stream: is the signal steady, bleaching, blinking, bursting? It is also where to read off the time range to analyse with the other event analysers. On scanned data a region is visited once per frame — use a bin of a few frame periods, or the frame period beats against the bin.

**Output.** A time trace (`<item>_mcs`): one row per bin, one column per detector with `per_channel`. The time axis is in ms when the clock is known, else ticks. The trace runs from the first photon to the last, so the last bin is usually partial — the note gives the fraction it covers.

**Parameters.** The Help panel (F1) has each in full.

| parameter | default | what it is |
|---|---|---|
| `bin_ticks` | 0 | Window width in macro ticks (overrides bin_time_s). With neither given on an uncalibrated item the stream is cut into about 1000 bins |
| `bin_time_s` | 0.001 | Window width in seconds (used when the macro clock is known) |
| `channel` | -1 | -1 = all channels summed; >=0 = one detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `per_channel` | false | Emit one trace column per detector channel (TEMPORAL x CHANNEL) |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else the axis is in ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's own times then count from the first photon used, and its note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** Counts per bin, not a rate: divide by the bin for counts per second. Leave the last bin out of any statistic of the counts (CountStats, PCH and FIDA do so themselves). A bin so short that the trace would exceed 16.7 million points is refused.

## At a glance

**What it is for.** The count trace I(t) of a photon stream: the number of photons in each equal window of the macro (arrival) time. It takes photon (SPC) event data only; dense images and point tables are not applicable.

**When to use it — and when not.** The situations it suits are in *When to use it* above. For statistics of the counts rather than the trace, use `CountStats` (mean, variance and Mandel's Q against the bin time) or `PCH` (the distribution of the counts per window). The operation refuses data that is not a photon stream, a time range or region that holds no photon, a `bin_time_s` that is not positive, and a bin so short that the trace would have more than 16.7 million points. The reason is shown where the operation was run.

**Choosing the parameters.** `bin_time_s` (default 1 ms) sets the bin when the clock is known. `bin_ticks` overrides it and is the way to set a bin on a stream with no clock; left at 0 there, the trace gets about 1000 bins. On scanned data use a bin of a few frame periods, or the frame period beats against the bin. Leave `tick_seconds` at 0 and read the clock's source in the note. When it is "acquisition time / tick span" and the photons do not cover the whole collection time, the ticks come out too long: set `tick_seconds` from the instrument. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One item, `<item>_mcs`, described in *Output* above. The note gives the number of bins, the bin, the clock's source and the fraction of a bin the last one covers; the metadata carries them as `root|result|MCS|bins`, `bin_ticks`, `tick_seconds` and `last_bin_fraction`. A table whose photons are not in arrival order is put in order first, and the note says so. Two misreadings are common. The values are counts per bin, not a rate: divide by the bin width for counts per second. The last bin is usually partial and reads low: leave it out of any statistic of the counts.

<!-- examples:begin MCS -->
## Worked examples on the template data kit: MCS

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f10_stream_steady.fimas`, item `steady_stream`** (a steady (Poisson) photon stream, 200 000 photons at a mean gap of 7.3 ticks of 50 ns: no correlation, Q = 0)

```json
{"bin_ticks":1000}
```

the intensity trace: 1000 / 7.3 photons a bin. It returns: the median = 136.986 (within 3).

<!-- examples:end MCS -->










<!-- parameters:begin MCS -->
## Parameter reference: MCS 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_ticks` | integer | `0` |  | Window width in macro ticks (overrides bin_time_s). With neither given on an uncalibrated item the stream is cut into about 1000 bins |
| `bin_time_s` | number | `0.001` |  | Window width in seconds (used when the macro clock is known) |
| `channel` | integer | `-1` |  | -1 = all channels summed; >=0 = one detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `per_channel` | boolean | `false` |  | Emit one trace column per detector channel (TEMPORAL x CHANNEL) |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else the axis is in ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end MCS -->

<!-- speed:begin MCS -->
## Speed and threads

**Runs on one core** — one pass over the photons. Settings ▸ Performance ▸ Threads does not change its speed.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: 10 million photons: 0.03 s on any number of threads. On a workstation with 16 cores (32 hardware threads): 0.03 s on any number of threads.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end MCS -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** The count trace of a photon stream, and the reference time axis of the event family.

**Inputs / outputs.** Input: SPC. Output: ND, TEMPORAL (× CHANNEL with `per_channel` on a multi-detector stream), counts per bin (DataClass MCS_TRACE).

**Algorithm.** `events::mcs_bin` — one O(N) pass over the macro-time column into `(last − first) / bin + 1` windows from the first photon; the channel filter and the micro-time gate are applied in the same pass. The bin: `bin_ticks`, else `bin_time_s` over the clock (rounded to whole ticks), else span / 1000.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("bin=0.001s ch=all" for the defaults). Through a trial set `tick_seconds`, `bin_ticks` are resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|MCS|…`.

**Edge cases.** A `bin_time_s` that is not positive on a calibrated stream is refused; more than 2^24 windows is refused (it used to be allocated). `per_channel` on a single detector gives one trace and the note says so. One photon is a trace of one bin.

**Performance.** O(N), one allocation of the trace; with `per_channel`, one pass over the photons per detector channel (O(N × channels)), each giving one column.

**Tests.** `tests/core/test_mcs.cpp`: exact counts per bin, the per-channel split, the micro-time gate; `TheResultSaysItsBinsAndThatTheLastOneIsPartial` (the note, `bins`, `bin_ticks`, `last_bin_fraction`; `per_channel` on one detector said). `test_event_ops`: the clock, the shared bin, the window guard.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** The time axis in seconds, and the bin a `bin_time_s` resolves to, for a file that records its macro clock and whose photons do not span the acquisition time. The counts of a bin given in ticks are unchanged. The file's macro clock before acquisition time / span; the result note and its numbers in the metadata (`root|result|MCS|bins`, `bin_ticks`, `tick_seconds`, `last_bin_fraction`); the window guard; `help_text`. The description said "count-rate trace": the values are counts per bin.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
