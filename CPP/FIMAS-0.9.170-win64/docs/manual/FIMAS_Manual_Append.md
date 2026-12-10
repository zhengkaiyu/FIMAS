# Append

The inverse of **Split**: stack N items into one along a chosen dimension. Join
a series of acquisitions into one time series, or gather separately-loaded
channels into a multi-channel item.

By default every non-append dimension must match exactly. When they do not, the
`mismatch` mode decides:

- **match** (default) — refuse; the sizes must agree.
- **pad** — zero-fill each source up to the largest size in each dimension.
- **crop** — trim every source down to the smallest.

Prefer `pad` when the sources are genuinely the same field of view recorded at
different sizes, and `crop` when the extra rows are margin you do not want.
Neither is free of consequence: padding invents zeros that later analyses will
average in, cropping throws data away.

Photon lists stay sparse — the append-dimension column of each source is offset
by the running total and the events are merged. In the crop case, photons
outside the output bounds are dropped.

## At a glance

**What it is for.** Append joins two or more items into one along a chosen dimension: acquisitions into one time series, or separately loaded channels into one multi-channel item. It works on dense images, photon data and point tables; the items must all be of one kind.

**When to use it — and when not.** Use it when the pieces belong on one axis. It also prepares arithmetic between two items: joined with `role: CHANNEL`, two images become channels 0 and 1, and Arithmetic then takes `d(0)` and `d(1)`. For two photon items make images first with Intensity. Fewer than two items is refused (in a batch, a lane with one item passes it on with a warning), as are items whose other dimensions differ under `mismatch: match`, and a `role` that is not an axis name.

**Choosing the parameters.** `role` is the dimension to join along: `TEMPORAL` (the default) for time series, `SPATIAL_Z` for Z, `CHANNEL` for channel sets, `TCSPC` for decay windows. It takes the full role names (`SPATIAL_FAST`, `SPATIAL_SLOW`, `SPATIAL_Z`, `TEMPORAL`, `CHANNEL`, `TCSPC`, `PARAMETER`, `GENERIC`) or the short tokens `x`, `y`, `z`, `T`, `ch` (or `C`), `t`, `p`, `n`; case matters, and any other name is refused rather than read as the generic axis. `item_ids` lists the sources in order; in a batch the lane fills it in. `mismatch` is explained above.

**What you get, and how to read it.** One new item named after the first source with `_append` added. Photon data joined along `TEMPORAL` is placed end to end, clock included: an item whose macro clock does not already run on from the one before is moved to start one tick after it, and the note says so. A count trace or a correlation of the joined stream is then that of one long recording. The pieces of a Split, joined again, are left as they are. Photon data joined along `CHANNEL` is re-indexed: the second item's channels follow the first's, so two single-channel items give channels 0 and 1.

## Batch parameters

```json
{ "item_ids": [42, 43, 44], "role": "TEMPORAL", "mismatch": "match" }
```

`item_ids` lists **all** sources in order. The `execute()` input id is not read:
the sources and their provenance links both come from `item_ids`.

<!-- examples:begin Append -->
## Worked examples on the template data kit: Append

No worked example on the kit yet.

<!-- examples:end Append -->










<!-- parameters:begin Append -->
## Parameter reference: Append 1.2.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `item_ids` | array of integer | none |  | All ItemIDs to concatenate, in order |
| `mismatch` | string | `"match"` | `match`, `pad`, `crop` | Non-append dim size handling: match (require equal) / pad (zero-fill to max) / crop (trim to min) |
| `role` | string | `"TEMPORAL"` |  | Dimension to append along |
<!-- parameters:end Append -->

<!-- speed:begin Append -->
## Speed and threads

**Runs on one core** — copying the items together; it moves memory rather than computing. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end Append -->

## Design & implementation

*(v1.1.0 — first manual pass; the op predates it)*

- ND path is a generic clamped copy: each source is written at its offset on the
  append axis and copies `min(source, output)` on every other, so padding leaves
  zeros and cropping ignores the overflow.
- Data types: **ND**, **SPC** (merged, still sparse) and **point tables**
  (rows joined; see below).
- 1.2.0 (increment 67): photon data joined along `TEMPORAL` is placed end to
  end, clock included; joined along `CHANNEL` the later items' channel numbers
  are offset to follow the first's (they used to keep their own while the
  output declared the summed channel count); `role` is read through the axis
  table shared with Split, and an unknown name is refused.
- Append is the only operation that takes a list of sources
  (`OpInputArity::Multi`) — see the note in `docs/FIMAS_Loader_QA_Phase3.md`
  about item-to-item arithmetic.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND: offset copy along the append role; `mismatch` = match (refuse) /
  pad (zero-fill) / crop (trim).
- SPC: append-column re-index + event merge; stays sparse; crop drops
  out-of-bounds photons. Joined along `TEMPORAL` or `SPATIAL_Z` the frame
  counter (frame = t_frame·nZ + z) is moved on in the part the join is along
  and rebuilt on the output's nZ (1.2.0), so the pieces of a photon Z stack
  split along either axis join back into the original.
- Scatter: row union of compatible column sets.

In a pipeline the lane injects its current items into `item_ids` — an
Append step is the lane's reduce.

**Batch:** `{"role":"TEMPORAL","mismatch":"match"}`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
