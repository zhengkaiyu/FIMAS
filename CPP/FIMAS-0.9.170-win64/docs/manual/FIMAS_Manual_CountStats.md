# Counting statistics (CountStats)

**What it does.** Cuts the stream into windows of a bin time T, counts the photons in each, and gives the mean, the variance, Mandel's Q (variance / mean − 1) and the Fano factor (variance / mean) of those counts — for a sweep of bin times.

**When to use it.** The model-free fingerprint of a fluctuating signal, before any fit: Q is 0 for a steady (Poisson) stream, above 0 when the signal is bunched (diffusion, blinking, bursts), below 0 when it is sub-Poissonian (antibunching, dead time). Q against T rises up to the time scale of the fluctuation.

**Output.** A table (`<item>_countstats`): one row per bin time (the axis: the width actually used, seconds when the clock is known), columns `mean`, `variance`, `mandel_q`, `fano`, `windows`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `bin_ticks_list` | [] | Sweep of bin times in macro ticks (overrides bin_times_s) |
| `bin_times_s` | [0.0001,0.0003,0.001,0.003,0.01,0.03] | Sweep of bin (sampling) times in seconds (used when the clock is known) |
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** Only complete windows are counted. Q's own noise on a steady stream is about √(2 / windows) — 0.14 with 100 windows, 0.45 with 10: read the long bin times with the `windows` column beside them. What is not defined is blank (NaN), not 0.

## At a glance

**What it is for.** The statistics of the photon counts per window — mean, variance, Mandel's Q and the Fano factor — for a sweep of window widths (bin times). It takes photon (SPC) event data only.

**When to use it — and when not.** *When to use it* above says what Q shows. The operation is model-free and comes before any fit. For the whole distribution of the counts at one window use `PCH`; to fit that distribution use `FIDA`; for the trace itself use `MCS`. The operation refuses data that is not a photon stream, a time range or region that holds no photon, and a bin time that would give more than 16.7 million windows. The reason is shown where the operation was run.

**Choosing the parameters.** `bin_times_s` is the sweep in seconds, used when the clock is known; the default runs from 0.1 ms to 30 ms. `bin_ticks_list` gives the sweep in ticks and overrides it. Q rises with the bin time up to the time scale of the fluctuation: choose a sweep that reaches it. The longest bin time must still leave enough windows: Q's own noise is about √(2 / windows), 0.14 with 100 windows and 0.45 with 10. Bin times that round to the same number of ticks give one row. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One table, `<item>_countstats`: one row per bin time, with the columns `mean` (photons per window), `variance`, `mandel_q`, `fano` and `windows`. The axis is the width actually used, in s when the clock is known and in ticks otherwise. The note gives the number of bin times, the range of complete windows and the clock's source. The statistics are in the table; the only number the operation adds to the metadata is `root|result|CountStats|tick_seconds`. A table whose photons are not in arrival order is put in order first, and the note says so. Two readings go wrong. A Q at a long bin time comes from few windows: read it with `windows` beside it. A blank (NaN) value is not defined and is not 0: the variance, Q and Fano with fewer than two windows; Q and Fano with no photon in any window.

<!-- examples:begin CountStats -->
## Worked examples on the template data kit: CountStats

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f10_stream_steady.fimas`, item `steady_stream`** (a steady (Poisson) photon stream, 200 000 photons at a mean gap of 7.3 ticks of 50 ns: no correlation, Q = 0)

```json
{"bin_ticks_list":[100,1000]}
```

a steady stream is Poisson at every bin time: Mandel Q 0. It returns: the first value of the plane `mandel_q` = 0 (within 0.06); the first value of the plane `mean` = 13.6986 (within 0.2).

**`f11_stream_diffusion.fimas`, item `diffusion_stream`** (photons from molecules diffusing through a Gaussian focus: a correlation curve with known N and tau_D)

```json
{"bin_ticks_list":[400]}
```

diffusion bunches the counts: Mandel Q > 0 at a bin of tauD. It returns: the first value of the plane `mandel_q` = 30 (within 29).

<!-- examples:end CountStats -->










<!-- parameters:begin CountStats -->
## Parameter reference: CountStats 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_ticks_list` | array of number | `[]` |  | Sweep of bin times in macro ticks (overrides bin_times_s) |
| `bin_times_s` | array of number | `[0.0001,0.0003,0.001,0.003,0.01,0.03]` |  | Sweep of bin (sampling) times in seconds (used when the clock is known) |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end CountStats -->

<!-- speed:begin CountStats -->
## Speed and threads

**Runs on one core** — one pass over the photons per bin time. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end CountStats -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** Mean / variance / Q / Fano of the counts per window against the window, the model-free precursor of PCH and FIDA.

**Inputs / outputs.** Input: SPC. Output: ND, SPATIAL_FAST (bin time, non-uniform) × PARAMETER {mean, variance, mandel_q, fano, windows}.

**Algorithm.** Per sweep point `events::mcs_bin`, `events::drop_partial_window` (complete windows only: `(span) / bin` of them from the first photon) and `events::counting_stats` (the unbiased n − 1 variance). The sweep (`countstats_sweep`): `bin_ticks_list`; else `bin_times_s` (default 0.1 ms … 30 ms) over the clock; else, with no clock, span / 1000, 300, 100, 30, 10 — each a whole number of ticks, a repeated width kept once.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("sweep=default ch=all" with no sweep given; "sweep=6 (s) ch=all" for the default sweep as a dialog writes it). Through a trial set `tick_seconds`, `bin_ticks_list` are resolved once, on the first trial. The result's note says what was done. The statistics are in the table, one row per bin time; the only number it adds to the metadata is `root|result|CountStats|tick_seconds`.

**Edge cases.** No complete window: every statistic NaN. One window: the mean, the rest NaN. No photon in any window (an empty channel): mean and variance 0, Q and Fano NaN. More than 2^24 windows at any sweep point: refused.

**Performance.** O(N) per sweep point.

**Tests.** `tests/core/test_countstats.cpp`: `ThePartialLastWindowIsNotCounted` (1005 regular photons in windows of 10: 100 windows, variance 0); `ASteadyStreamHasMandelQZeroAtEveryBinTime` (|Q| under 0.25 / 0.45 / 0.8 on the first three rows; populations −0.07…0.07, −0.10…0.15, −0.18…0.33); `WhatIsNotDefinedIsBlank`; `TheAxisIsTheWidthUsed`; the engine on Poisson counts.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** Q, the Fano factor and the variance (complete windows only: on a steady stream Q falls by about mean count / windows — to 0), a fifth column `windows`, the axis (the width used). Measured (m64a): on a steady stream of 200 000 photons the default sweep read Q = 2, 20, 222 and up to 2000 at 300, 100, 30 and 10 windows — `mcs_bin`'s partial last window, nearly empty, adds mean / windows to Q. Complete windows only; the NaN policy (the zeros were confident: `mean = 0` gave Q = 0 and Fano = 0 at once); the axis is the width used (it was the width requested); the `windows` column; the sweep shared across a trial set; the default sweep declared in the schema; the clock; `help_text`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
