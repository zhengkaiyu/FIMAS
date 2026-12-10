# ShowAux

Pull a Femtonics **auxiliary channel** out of the metadata and into a real 1-D
data item you can plot, measure and analyse. Port of MATLAB `data_showauxch`.

The MES loader parses `AUXi*`, `AnI*`, `PC*`, `Sh*`, `Stim*` and `Trig*`
channels (and any other x/y trace struct), the MESC loader its `Curve_<n>`
groups (named `<Name> (Curve_<n>)`, or `Curve_<n>` when the group names
nothing), into `datainfo.aux_channels` as typed
records. Until you run this op they are metadata — listed in the Metadata panel
(under `aux`) and previewed in this op's dialog, but not an item you can plot.
ShowAux turns each selected one into a standalone trace item (value vs its own
time or index axis), which the viewer then plots like anything else. MATLAB's separate
"displaytrace" step is implicit here: the new item *is* the plot.

The usual reason to run it is to line a stimulus or trigger trace up against an
imaging trace — put both in the two display columns and the timing relationship
is immediate.

## At a glance

**What it is for.** ShowAux extracts an auxiliary input channel recorded
alongside a Femtonics scan (`AUXi`, `AnI`, `PC`, `Sh`, `Stim`, `Trig` on MES,
`Curve_<n>` on MESC) from the
item's metadata into a 1-D trace item: the channel's value against its own time
or index axis. It works on any kind of item: the traces are held in the
metadata.

**When to use it — and when not.** Use it to plot or measure a stimulus or
trigger trace, most often to line it up against an imaging trace. It applies
only to items whose import carried auxiliary channels; an item with none is
refused (a batch skips it with a warning and passes it on).

**Choosing the parameters.** `channels` lists the channel names to extract, one
trace item each; `channel` is the single-name form. In the dialog each channel
is a tile, and every checked tile is plotted and extracted. In a batch, take the
names from the Metadata panel (under `aux`) and write them exactly. With neither
given (no tile checked), the first auxiliary channel is extracted.

**What you get, and how to read it.** One child per channel, named
`<input>_<channel>`. Its axis carries the channel's own start, step and unit, or
its recorded timestamps when it has them. The note gives the recorded quantity
and its unit. A requested name the item does not have, or a channel with no
data, is skipped while the others are still extracted. The skip is reported
only by a line on the console, not in the dialog or the batch, so check that the
number of children matches the number of names. When nothing can be extracted the
operation refuses.

## Batch parameters

```json
{ "channel": "AnI1Cal" }
```

Defaults to the first auxiliary channel on the item.

<!-- examples:begin ShowAux -->
## Worked examples on the template data kit: ShowAux

No worked example on the kit yet.

<!-- examples:end ShowAux -->










<!-- parameters:begin ShowAux -->
## Parameter reference: ShowAux 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | string | none |  | Single channel (back-compat). Default: first available. |
| `channels` | array of string | none |  | Auxiliary channel names to extract (one trace item each). |
<!-- parameters:end ShowAux -->

<!-- speed:begin ShowAux -->
## Speed and threads

**Runs on one core** — the auxiliary channel is copied out. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end ShowAux -->

## Design & implementation

*(v1.0.0 — first manual pass; the op predates it)*

- Data types: any kind — **ND**, **SPC** or **point table** — that carries
  Femtonics aux metadata (no photon or point loader reads it; an item made from
  a Femtonics one inherits it); the output is a 1-D ND trace.
- The aux-channel physical-units and equidistant-X handling is in the MESC
  import pass; this op consumes the typed records rather than re-parsing.

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

Kind-independent: the auxiliary traces live in the item's METADATA
(datainfo.aux_channels), so ShowAux works identically whatever the
pixel data kind — including SPC and scatter items that inherited aux
channels. Each extracted channel becomes a standalone 1-D trace
item (uniform x_start/x_step or explicit timestamps both supported).

**Batch:** `{"channels":["AnI1Cal","Stim1"]}` — one child per name.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
