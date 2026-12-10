# Intensity distribution analysis (FIDA)

**What it does.** Fits the photon counting histogram P(k) with a Poisson number of molecules (mean N), each giving a Poisson number of photons per window (mean q, the brightness), all seeing the same excitation — a compound Poisson distribution, computed exactly.

**When to use it.** The number and brightness of one species from the shape of P(k). Read PCH's `kappa2` first: a steady stream has no molecules to count.

**Output.** P(k) in two columns, `empirical` and `model` (`<item>_fida`). `N`, `q` with their standard errors, `chi2_red`, `converged`, `determined` and `windows` are in the note and under `root|result|FIDA|…`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `bin_ticks` | 0 | Window width in macro ticks (overrides bin_time_s) |
| `bin_time_s` | 0.001 | Window width in seconds (used when the clock is known) |
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `max_k` | 0 | Cap the histogram at k counts: the last bin is then 'k or more', in the data and in the model (0 => up to the largest count) |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** Apparent values: a real focus is not a box and a mixture is fitted as one species. q is per window — it scales with the bin. A fit that did not converge, or whose standard errors are over half the values, is said to be so: do not read its numbers.

## At a glance

**What it is for.** A fit of the photon counting histogram P(k) with one species in a box-shaped focus. It returns the apparent number of molecules N and their brightness q, in photons per molecule per window. It takes photon (SPC) event data only.

**When to use it — and when not.** *When to use it* above gives the case. Run `PCH` first and read its `kappa2`: a steady stream has no molecules to count, and the fit then returns N in the hundreds or thousands with q near 0. A mixture of species is fitted as one. The operation refuses data that is not a photon stream, a time range or region that holds no photon, a stream with fewer than two complete windows or no photon in them, and a window that would give more than 16.7 million windows. The reason is shown where the operation was run.

**Choosing the parameters.** The window decides the result: q is per window and scales with the bin. Set `bin_time_s` (default 1 ms) when the clock is known, or `bin_ticks`, which overrides it. The number of windows sets the precision: on synthetic streams of this model, 20 000 windows gave N and q within 2 % and 1000 windows within about 10 %. Leave `max_k` at 0 unless a few very bright windows dominate: a cap discards the shape of the tail. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One item, `<item>_fida`: P(k) against the count k in two columns, `empirical` and `model`. The note gives N and q with their standard errors and the reduced χ²; the metadata carries `root|result|FIDA|N`, `N_se`, `q`, `q_se`, `chi2_red`, `converged`, `determined`, `windows`, `bin_ticks` and `tick_seconds`. `chi2_red` is about 1 when the model describes the histogram. A table whose photons are not in arrival order is put in order first, and the note says so. N and q are not measurements in two cases, and the note says so. With `converged` 0 they are where the fit stopped. With `determined` 0 a standard error is over half its value, which is what a steady stream gives. Even a good fit gives apparent values: a real focus is not a box.

<!-- examples:begin FIDA -->
## Worked examples on the template data kit: FIDA

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f14_stream_brightness.fimas`, item `brightness_stream`** (a compound-Poisson stream: per 50-tick window Poisson(2) molecules of brightness 3 (FIDA / PCH))

```json
{"bin_ticks":50}
```

the brightness fit returns the number and the brightness the stream was made with. It returns: the result's `N` = 2 (within 0.12); the result's `q` = 3 (within 0.15).

<!-- examples:end FIDA -->










<!-- parameters:begin FIDA -->
## Parameter reference: FIDA 2.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bin_ticks` | integer | `0` |  | Window width in macro ticks (overrides bin_time_s) |
| `bin_time_s` | number | `0.001` |  | Window width in seconds (used when the clock is known) |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `max_k` | integer | `0` |  | Cap the histogram at k counts: the last bin is then 'k or more', in the data and in the model (0 => up to the largest count) |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end FIDA -->

<!-- speed:begin FIDA -->
## Speed and threads

**Runs on one core** — the histogram and its fit run on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end FIDA -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** One-species box-PSF FIDA: N and q from the counting distribution.

**Inputs / outputs.** Input: SPC. Output: ND, SPATIAL_FAST (k) × PARAMETER {empirical, model}.

**Algorithm.** The counts of the complete windows (as PCH); `events::fit_pch_compound_poisson`: the compound Poisson pmf by the Panjer recurrence, a Levenberg–Marquardt fit of N and q to the window counts per k (weights 1 / √max(observed, 1)), seeded from the factorial cumulants; with a cap the last bin of both the data and the model is the tail. Standard errors from the fit.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("bin=0.001s ch=all" for the defaults). Through a trial set `tick_seconds`, `bin_ticks` are resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|FIDA|…`.

**Edge cases.** Fewer than two complete windows, or no photon: refused. Not converged: the result is given with `converged` 0 and the note says so. A standard error over half its value: `determined` 0.

**Performance.** O(N) binning; the fit is O(k_max²) per evaluation.

**Tests.** `tests/core/test_fida.cpp`: the pmf, the engine's recovery; `RecoversNumberAndBrightnessThroughTheOp` (20 000 windows: N within 4 %, q within 5 %, χ² under 4, within 6 SE); `ACapDoesNotBiasTheFit` (χ² under 6 — it was 1315–1363; both columns sum to 1); `ASteadyStreamIsNotDetermined`.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** With `max_k`: N and q (the cap no longer biases them — N 2.10, q 2.83 became 1.96–2.03, 2.93–3.08 on the measured case, truth 2 and 3); one window fewer when the stream ends inside one. Measured (m64a, N 2, q 3, 20 000 windows): with `max_k` 6 the fit read N 2.10, q 2.83, χ² 1332 — the data's last bin was the tail, the model's the point probability; now 2.005, 2.993, 0.5. Uncapped it was and is unbiased (N 1.972–2.032, q 2.947–3.048 over 20 seeds; 1000 windows: 1.86–2.13, 2.69–3.17), so the weighted least-squares fit is kept (the design asked for a Poisson likelihood: not needed at these counts — an open question). N and q were on the console only: now with SEs in the note and metadata; a steady stream fitted N 110–10 000 and q under 0.006 as "converged": now `determined` 0. Complete windows; the window shared; the clock; `help_text`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
