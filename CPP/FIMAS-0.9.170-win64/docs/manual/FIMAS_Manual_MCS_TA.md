# MCS-TA (trigger-accumulated scaler)

The stimulus-locked companion of **MCS**. Instead of one long trace on absolute
time, photons are binned by **time since the most recent sweep start** and summed
over every sweep — the peri-stimulus histogram SPCM calls MCS-TA.

This is what makes a response measurable that no single sweep contains: the
response adds with the sweep count while the shot noise adds only with its
square root, so 100 sweeps buy a factor of 10 in signal-to-noise. If you are
looking for a small evoked change on a large resting fluorescence, this is the
view that finds it.

Currently available as a **live monitor pane** in the Live & Acquisition dock,
next to the kymograph.

## Controls (the pane's ⚙)

| Control | What it does |
| --- | --- |
| **Sweep from** | `Frame clock` (every scan frame — works with nothing wired up) or `External trigger` (the marker input, as SPCM uses). |
| **Sweep length** | How much time after each sweep start is accumulated. |
| **Bin time** | Resolution within the sweep. Finer bins resolve a faster response but need more sweeps before the shape is readable. |
| **Per sweep (mean)** | Divide by the sweep count so the curve's height means the same at every glance. Off shows raw accumulated counts, which climb for as long as the run continues. |
| **Sweeps kept** | Accumulate only the newest N sweeps. 0 = the whole run — which also means re-reading every retained photon on each update, the slowest setting by far. |

The pane's y-axis label carries the **sweep count**, because that is the number
that tells you whether the trace is yet worth reading.

## Things worth knowing

- **A photon belongs to exactly one sweep** — the last sweep start at or before
  it. Setting a sweep length longer than the interval between sweeps therefore
  does not double-count; it just leaves the later bins empty.
- **Only complete sweeps are accumulated.** A sweep whose window has not closed
  yet is skipped whole. Without that rule the early bins of a live trace would
  carry one more sweep than the late ones, and the mean-per-sweep curve would
  show a step that is an artefact of when the display happened to update.
- **Nothing appears until sweeps arrive.** If the pane stays on its placeholder,
  either nothing is wired to the trigger input (switch the source to the frame
  clock) or no frame has completed yet. The y-axis label says which it is
  waiting for: *0 sweeps — waiting for the external trigger* / *the frame
  clock*. (Until 0.2.158 the pane kept whatever it last drew — switching the
  source to a trigger that never came left the frame-clock trace on screen.)

## Design & implementation

*(v1.0.0 — new in the Stage 2 Block B pass)*

- Engine: `fimas::events::mcs_ta_bin` in `core/math/events/mcs.h` — one merged
  O(N + M) walk over the arrival column and the sweep marks, with the sweep index
  only ever moving forward (a binary search per photon would not keep up at live
  rates). Channel filter and micro-time gate select inside the same pass, and
  neither changes the sweep count — dividing a gated trace by a gate-dependent
  sweep count would make the per-sweep curve meaningless.
- `LiveEventTable` now RECORDS the macro-time of each frame clock and trigger
  (`sweep_marks`), not just their count: one uint64 per sweep, not per photon,
  capped and trimmed like the photon buffer, and cleared on re-arm so one run's
  sweeps never accumulate onto the next.
- Data types: **SPC** (event-native).
- Not yet available as an offline operation on a stored photon list (Known Issues
  ▸ Acquisition); the engine and its tests are already in core.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
