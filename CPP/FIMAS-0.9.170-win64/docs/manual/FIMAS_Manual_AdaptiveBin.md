# AdaptiveBin

Bin by **how much signal is there**, not by a fixed factor. Each output element
grows its own box over the axes you allow — any of {X, Y, Z, T}, each with its
own size cap — until a criterion is met. Bright regions keep full resolution;
dim regions grow until they have enough photons to analyse. This is the
operation to reach for when a fixed `Bin` either blurs the structure you care
about or still leaves the background too sparse to fit.

**Three output shapes:**

- **Pool** — the output is the same size as the input; every element is the
  pooled value of its own grown box. You also get a **bin-size map** as a second
  item, which is worth looking at: it shows where the data was starved. Use this
  when you want a lifetime image at full spatial resolution.
- **Partition** — one axis is genuinely cut into variable-width bins, giving a
  smaller output on a non-uniform axis. Use this when you want fewer, fairer
  samples rather than a smoothed image.
- **Connected** — a quad-tree (in 3-D, oct-tree) split of the data into
  homogeneous regions; `target` is then the homogeneity tolerance.

**Five criteria.** The first three are the stop rules of pool and partition, all
evaluated on intensity:

- **total** — grow until the box holds `target` counts. The plain answer.
- **tail** — count only photons inside a micro-time window `[tail_t0, tail_t1)`.
  Use this when the late decay is what limits the fit — the tail is what a
  lifetime fit is actually starved of, not the peak.
- **variance** — grow until the relative standard error of the mean drops to
  `target`. Use this when you want a stated precision rather than a stated count.
  Under `connected` it is the homogeneity measure instead (spatial CV).
- **entropy** / **decay_entropy** — homogeneity measures for the `connected`
  output: on the intensity, or on the decay (FLIM).

SPC input stays a photon list for **pool** and **partition** with `total`,
`tail` or `variance`: the criterion reads intensity only, so the decay is never
expanded. It is histogrammed to a dense array first for the `connected`
output and the two entropy criteria, which need the decay itself, and for a
partition along Z, a partition with no axis to cut, a `variance` partition
whose intensity grid would pass 64 million cells, or a pool that would
replicate more than 10⁹ photons (or does not fit in memory).

## At a glance

**What it is for.** AdaptiveBin gathers signal where it is weak and keeps resolution where it is strong: each element grows its own box until a criterion is met or a cap is reached. It works on dense images and photon data that have both an x and a y axis; a point table is first put on its recorded default grid.

**When to use it — and when not.** Use it when the counts per pixel vary a lot, so that a fixed factor either blurs the bright structure or leaves the dim regions too sparse to fit. Use Bin when one fixed factor serves the whole item.

**Choosing the parameters.** `output` and `criterion` are described above. `target` is read in the criterion's terms: counts for `total` and `tail`, the largest relative standard error of the mean for `variance`. Set it to the counts the later analysis needs in each element. `grow_x`, `grow_y`, `grow_z` and `grow_t` choose the axes a box may grow along; `cap_x`, `cap_y`, `cap_z` and `cap_t` limit how far. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** On an image `pool` gives two items: the pooled data (`_abin`) and the bin-size map (`_binmap`). Photon data under `pool` or `partition` with `total`, `tail` or `variance` stays a photon list and gives `_abin` alone, except in the cases listed above, which give the image result. There the box of a pixel is grown once, on its photon count summed over every frame, plane and channel, and the same box pools all of them — so a photon movie keeps one resolution map through time. That box is square in x and y whatever `grow_*` says, and its half-width stops at the largest of `cap_x`, `cap_y` and `max_radius` (12 unless given), so a smaller cap has no effect there. An image of the same data grows a box for each frame, plane and channel separately, and the two results differ wherever the item has more than one of those. Neighbouring elements of a pooled result share photons, because their boxes overlap. An element that reaches its cap stops growing whether or not the target was met.

## Batch parameters

```json
{ "output": "pool", "criterion": "total", "target": 100,
  "grow_x": true, "grow_y": true, "grow_z": false, "grow_t": false,
  "cap_x": 12, "cap_y": 12, "cap_z": 4, "cap_t": 8,
  "tail_t0": 0, "tail_t1": -1, "min_count": 4 }
```

The legacy `{"mode":"spatial","target":…,"max_radius":…}` form is still accepted.

<!-- examples:begin AdaptiveBin -->
## Worked examples on the template data kit: AdaptiveBin

No worked example on the kit yet.

<!-- examples:end AdaptiveBin -->










<!-- parameters:begin AdaptiveBin -->
## Parameter reference: AdaptiveBin 2.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `cap_t` | integer | `8` |  | max growth along T, in frames (as cap_x; used when grow_t is on) |
| `cap_x` | integer | `12` |  | max growth per axis (pool half-width / partition width-1) |
| `cap_y` | integer | `12` |  | max growth along Y (as cap_x) |
| `cap_z` | integer | `4` |  | max growth along Z (as cap_x; used when grow_z is on) |
| `criterion` | string | `"total"` | `total`, `tail`, `variance`, `entropy`, `decay_entropy` | pool/partition: total/tail/variance stop rule. connected: variance (spatial CV) / entropy (intensity) / decay_entropy (FLIM) homogeneity measure |
| `grow_t` | boolean | `false` |  | grow over T (frames) |
| `grow_x` | boolean | `true` |  | grow over X (fast spatial) |
| `grow_y` | boolean | `true` |  | grow over Y (slow spatial) |
| `grow_z` | boolean | `false` |  | grow over Z |
| `min_count` | integer | `4` |  | variance: min samples before it may stop |
| `output` | string | `"pool"` | `pool`, `partition`, `connected` | pool = per-element box (same size + bin-size map); partition = cut one axis into variable bins; connected = quad/oct-tree split into homogeneous regions |
| `tail_t0` | integer | `0` |  | tail window start (inner index) |
| `tail_t1` | integer | `-1` |  | tail window end (exclusive); <0 = to end |
| `target` | number | `100` |  | counts (total/tail); max CV-of-mean (variance); or homogeneity tolerance (connected) |
<!-- parameters:end AdaptiveBin -->

<!-- speed:begin AdaptiveBin -->
## Speed and threads

**Uses the threads for part of its work** — the pool mode (each element's grown box) is shared among the threads; the partition and connected modes run on one core.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: pooling a 512 × 512 × 50 movie to a total: 1.59 s on one thread, 0.51 s on 14 (3.1×; its repeats spread 1.5×). On a workstation with 16 cores (32 hardware threads): 1.53 s on one thread, 0.38 s on 16 or 32 (4.0×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end AdaptiveBin -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on x, y, z and frames: its windows grow in pixels and frames (a change of the decay bin width puts it out of date). See *A calibration passes down* in the main manual.

## Design & implementation

*(v2.0.0 — first manual pass; see docs/FIMAS_Adaptive_Bin_Design.md §10; v2.1.0 — 149b, Kai's ruling of 2026-11-02: a missing sample (NaN) is left out — an element's signal is the sum of its measured samples (one NaN poisoned the summed-area tables, every box beyond it and the growth and homogeneity tests: on the kit's FLIM image with a 3-column missing band every output was NaN); an element with nothing measured is left out of the counts (the Variance and CV tests count the measured elements) and stays missing (NaN) in the output and the bin map; a pooled bin with nothing measured is NaN; 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting); a re-opened step's target is set after the criterion's range (a variance step's 0.1 was clamped to 1); FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on x, y, z, frames (`test_calibration_down`))*

- One engine covers axes × output shape × criterion; the older spatial-only
  form maps onto it.
- The variance criterion builds an intensity map, not a full decay histogram per
  candidate box — that was the P1.4 efficiency fix.
- Data types: **ND**; **SPC**, event-native for pool / partition with
  total / tail / variance and histogram-first for `connected` and the entropy
  criteria (see above); **point tables** through their recorded default grid.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: direct (pool / partition / connected × total / tail / variance /
  entropy criteria).
- SPC: pool and partition with total / tail / variance are event-native —
  the child is still a photon list and the intensity map drives growth (one
  x-y box per pixel from the count summed over frames, planes and channels —
  a stated difference from the image route, which grows per element);
  `connected` and the entropy criteria histogram the photons first, each
  photon in its own frame and plane (frame = t_frame·nZ + z; until increment 67
  that histogram dropped the planes of a photon Z stack).
- Scatter: bin-first through the recorded default grid; the child notes
  the grid spec.

**Batch:** `{"output":"pool","criterion":"total","target":200}`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
