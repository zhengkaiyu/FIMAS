# Photon counting histogram (PCH)

**What it does.** Cuts the stream into windows, counts the photons in each, and gives P(k): the fraction of windows holding k photons — with the model-free reading of its excess over Poisson from the factorial cumulants.

**When to use it.** Brightness and number without a model: a steady source gives a Poisson P(k); molecules passing through a focus a broader one. κ2 > 0 says the signal fluctuates; `eps_app` = κ2 / κ1 is the apparent brightness, `n_app` = κ1² / κ2 the apparent number (the number FCS reports).

**Output.** P(k) (`<item>_pch`). `mean`, `kappa2`, `eps_app`, `n_app` and `windows` are in the note and under `root|result|PCH|…`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `bin_ticks` | 0 | Window width in macro ticks (overrides bin_time_s) |
| `bin_time_s` | 0.001 | Window width in seconds (used when the clock is known) |
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `max_k` | 0 | Cap the histogram at k counts: the last bin is then 'k or more' (0 => up to the largest count) |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** Only complete windows are counted. When κ2 is not above 0 the apparent brightness and number are not defined (blank). A window in seconds that would leave fewer than 64 windows is shortened and the note says so. With `max_k` the last bin is "max_k or more".

## At a glance

**What it is for.** P(k), the fraction of counting windows that hold k photons, with a model-free reading of its excess over Poisson: an apparent brightness and an apparent number of molecules. It takes photon (SPC) event data only.

**When to use it — and when not.** *When to use it* above gives the reading. To fit a model to the same histogram use `FIDA`. For Mandel's Q over a sweep of bin times use `CountStats`. The operation refuses data that is not a photon stream, a time range or region that holds no photon, a stream shorter than one window, and a window that would give more than 16.7 million windows. The reason is shown where the operation was run.

**Choosing the parameters.** The window decides the result, because the brightness is photons per molecule per window. Set `bin_time_s` (default 1 ms) when the clock is known, or `bin_ticks`, which overrides it and is used exactly as given. A window in seconds that would leave fewer than 64 windows is shortened, and the note says so. Use the same window in `FIDA` to fit the same histogram. `max_k` caps the histogram, the last bin then being "`max_k` or more"; the cumulants are of the counts themselves and do not change. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One histogram, `<item>_pch`: P(k) against the count k. The note gives the complete windows, the window used, the mean, κ2, the apparent brightness and number, and the clock's source; the metadata carries `root|result|PCH|mean`, `kappa2`, `eps_app`, `n_app`, `windows`, `bin_ticks` and `tick_seconds`. A table whose photons are not in arrival order is put in order first, and the note says so. Three readings go wrong. A blank `eps_app` or `n_app` means no excess over Poisson (`kappa2` not above 0), not a brightness of 0. The values are apparent: the shape of the focus is folded into them. `eps_app` belongs to the window used, so check the note for a shortened window before comparing two results.

<!-- examples:begin PCH -->
## Worked examples on the template data kit: PCH

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f10_stream_steady.fimas`, item `steady_stream`** (a steady (Poisson) photon stream, 200 000 photons at a mean gap of 7.3 ticks of 50 ns: no correlation, Q = 0)

```json
{"bin_ticks":50}
```

Poisson counts: no excess variance - the second factorial cumulant is 0 within noise (the apparent brightness, kappa2 / mean, is given only when it is positive). It returns: the result's `kappa2` = 0 (within 0.2); the result's `mean` = 6.84932 (within 0.1).

**`f14_stream_brightness.fimas`, item `brightness_stream`** (a compound-Poisson stream: per 50-tick window Poisson(2) molecules of brightness 3 (FIDA / PCH))

```json
{"bin_ticks":50}
```

the model-free cumulants: apparent brightness q, apparent number N. It returns: the result's `eps_app` = 3 (within 0.15); the result's `n_app` = 2 (within 0.12).

<!-- examples:end PCH -->










<!-- parameters:begin PCH -->
## Parameter reference: PCH 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_ticks` | integer | `0` |  | Window width in macro ticks (overrides bin_time_s) |
| `bin_time_s` | number | `0.001` |  | Window width in seconds (used when the clock is known) |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `max_k` | integer | `0` |  | Cap the histogram at k counts: the last bin is then 'k or more' (0 => up to the largest count) |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end PCH -->

<!-- speed:begin PCH -->
## Speed and threads

**Runs on one core** — one pass over the photons. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end PCH -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** The empirical photon counting distribution and its factorial-cumulant readout.

**Inputs / outputs.** Input: SPC. Output: ND, SPATIAL_FAST (k), probability.

**Algorithm.** `events::mcs_bin` at the window (`event_window`: `bin_ticks`, else `bin_time_s` over the clock, else about one photon a window; an automatic or seconds window shortened to leave 64 windows), `drop_partial_window`, the histogram normalised to the window count, `events::factorial_cumulants` of the counts.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("bin=0.001s ch=all" for the defaults). Through a trial set `tick_seconds`, `bin_ticks` are resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|PCH|…`.

**Edge cases.** No complete window: refused. κ2 ≤ 0: `eps_app`, `n_app` NaN. The cumulants are of the counts, not of the capped histogram.

**Performance.** O(N).

**Tests.** `tests/core/test_pch.cpp`: the cumulants exact, Poisson (blank or small), the histogram; `CompleteWindowsOnlyAndTheCumulantsAreInTheResult`; `NoExcessOverPoissonIsBlank`; `AShortenedWindowAndACappedBinAreSaid`.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** One window fewer when the stream ends inside one (the histogram and the cumulants); the cumulants are blank where there is no excess (they were 0); the window a `bin_time_s` resolves to, as MCS. Complete windows only; the cumulants from the console into the note and metadata, NaN when there is no excess (they were 0); the shortened window and the capped bin said; the window shared across a trial set; the clock; `help_text`. (The manual said FIDA "resolves multiple species": it fits one.)

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
