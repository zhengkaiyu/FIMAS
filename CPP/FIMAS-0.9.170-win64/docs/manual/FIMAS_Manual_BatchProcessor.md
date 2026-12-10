# The batch processor — pipelines, macros and the command line

One pipeline, many inputs. A **pipeline** is an ordered list of steps; a step is
an operation and its parameters — exactly what an operator or analyser dialog
would have run. The batch processor runs the pipeline over every input you give
it, in the viewer (*Pipeline ▸ Batch Process…*) or with no window at all
(`fimas run`). A pipeline saved to a file is a **macro**
(`*.fimas_macro.json`); the dialog and the command line read the same file.

Use it when the same processing has to be applied to more than one item or
file, when a result has to be reproducible by someone else, or when a run is
too long to sit in front of.

## Building a pipeline

**Add step…** lists every operation: the item steps (below) first, then the
Operator and Analyser menus' groups, then, under *Event-domain / other*, the
photon-stream analysers and the steps the Operator and Analyser menus do not
list (ROI Extract and ROI Restrict, which the ROI Manager runs; MakeTrialSet and
EditTrialSet). Selecting a
step shows its parameters as a form built from the operation's own parameter
list — the same names, defaults and descriptions as the *Parameter reference*
table in that operation's manual. **Up / Down / Remove** reorder; untick a step
to skip it without removing it.

A step does not have to be typed in. **Copy step / Paste step** move a step by
the clipboard, and three other places put one there: an operator or analyser
dialog (its **Copy parameters** button — the parameters as you have just set them,
tested on the data in front of you), a node of the Pipeline DAG view, and
another pipeline. The usual way to build a pipeline is to do the work once by
hand on one item, then copy each dialog's parameters in.

### What a step acts on

Each input runs in its own **lane**. A lane starts with the input's items — one
item for a loaded item, every item of the file for a file — and each step acts
on what the step before it left:

- an ordinary operation runs on **each** item of the lane, and its outputs
  replace that item (an operation with several outputs, such as Split, puts all
  of them in the lane);
- an item the operation does not apply to — an analyser for photon data meeting
  an image — **passes through unchanged**, with a warning in the log;
- an operation that **combines** items (Append) takes all the lane's items at
  once and leaves one;
- the **item steps** act on the lane as a list:

| step | what it does |
| --- | --- |
| `ImportItems` | bring files (a list, or a scanned folder) into the lane — as the first step of a run with no input it is the pipeline's own input; otherwise it adds reference data to every lane (with `mode: replace` it replaces the lane's items) |
| `SelectItems` / `DeleteItems` | keep / drop items by position or by a pattern on the name |
| `RenameItems` | name the items from a template |
| `SetParams` | write calibration or a note into the items (pixel size, time step, …) |
| `ExportItems` | write the lane's items to disk here, and carry on |

Their parameters are in `FIMAS_Manual_ItemSteps.md`.

The inputs are never changed. A reversible step (Flip, Shift, Rotate 90°,
Permute) makes a new item, a child of the item it ran on, named with its tag
(`<name>_flip`, `_shift`, `_rot90`, `_permute`) — the item its dialog makes, its
step recorded so it can be refreshed; the item it ran on stays as it was, an
earlier step's result too *(0.9.117; before, the step changed the lane's copy,
which arrived as an untagged child with no step)*.

## Inputs

| choice | lanes |
| --- | --- |
| **Loaded items** | one per selected item of the session |
| **Files on disk** | one per file; the file is imported with the **Import options** of the window (0.9.28; blank = each loader's defaults) |
| **Folder** | the files of a folder, filtered by extension (blank = all), optionally with sub-folders. *Process each file separately* on: one lane per file. Off: the whole folder is imported into **one** lane — for steps that work across files, such as Append |

With no input selected and `ImportItems` as the first step, the pipeline
imports for itself into a single lane.

**Import options** (Files on disk and Folder) are what the import dialog would
have asked for — which units of a `.mesc`, how an ASCII table is laid out, a
`.spc`'s scan geometry — as one JSON object applied to every file lane; a batch
never asks. The keys are the `ImportItems` step's `import_options` (select an
`ImportItems` step: the Help panel lists them), and an import's node in the
Pipeline DAG shows the options a dialog import actually used (*Copy
parameters* there). Blank means each loader's defaults. The field is red, with
the reason in its tooltip, while it is not what a loader reads — not a JSON
object, a value of the wrong type (`"nx": "256"`), a layout name no loader
knows, or a key none reads — and *Run* and *Save Macro…* refuse it then, so a
typo never quietly becomes the default. (`fimas validate` and `fimas run`
check the same: a wrong type or an unknown name stops the run before any
file; a key no loader reads is a warning, as an unknown step parameter is.)
They are saved in the macro and read back by *Load Macro…* and by `fimas run`
*(0.9.28 — before it the window dropped a macro's `import_options` and
imported with the defaults)*.

## Running, and what you are told

**Run** starts every lane. Several lanes run side by side, one thread each, as
many at once as *Settings ▸ Performance ▸ Files at once in a batch* allows
(Auto: one per compute thread; each file running holds its data in memory); a
single lane, or Files at once 1, runs on its own and the operation inside it
uses every thread. The log gives one line per lane:

```
ok   cell03.sdt → 2 item(s)
FAIL cell04.sdt: step 1 (Crop) failed on item 'cell04': Crop: The x range [400, 500] lies outside this item's x axis (0..255): nothing would be left.
Not done (1 of 8):
  cell04.sdt: step 1 (Crop) failed on item 'cell04': Crop: The x range [400, 500] lies outside this item's x axis (0..255): nothing would be left.
Done: 7/8 input(s) succeeded.
```

- **A lane that fails does not stop the others.** Its line names the step, the
  item and the reason the operation itself gave *(0.2.151 — before, the line
  said only that the step had failed)*.
- **Within a lane a failure is all-or-nothing.** If an operation refuses one
  item of a multi-item file, nothing of that file's lane arrives. Put a
  `SelectItems` step first to keep the items the pipeline is meant for.
- **A step with nothing to do on a file passes the file on, with a warning**
  *(0.2.153)*. "Nothing to do" means the item is already as the step asks: a
  Crop whose ranges already cover it (keep frames 0–99 of a 60-frame movie), a
  range, shift, flip or bin factor on an axis the file does not have, a Bin
  with every factor 1, a Shift of zero, a rotation of 0°, a Permute to the
  arrangement it already has. The next step gets the item as it was, and the
  log carries the warning, under the lane's name, with the operation's reason:
  `step 1 (Crop): nothing to do on item 'cell04', passed on as it is — This item
  has no T axis to crop …`. So one recipe runs over files of different sizes
  and shapes. *(In 0.2.151 and 0.2.152 such a step stopped the file's lane.)*
- **A step that cannot do what it is asked stops the file's lane**, with its
  reason: a parameter that names nothing (an unknown axis, a Crop with no range
  at all — which is what a mistyped key looks like), a range that would leave
  nothing, an input the operation refuses, a computation that fails.
- **A step filled in here is the step written by hand** *(0.2.155)*. The
  parameter form shows, for each parameter, the step's own value, else the
  default the operation declares, else **not set** — an empty box (the grey
  text says *not set*, `[ ]` or `{ }`), a switch in its middle state. What is
  not set is not sent: the operation does what it does when the parameter is
  left out, exactly as in a macro written by hand or for `fimas run` that does
  not name it. A list of choices always shows one, and sends it. So a step added
  and left alone is the step with no parameters, for every operation — this is
  checked on every build — with two stated exceptions: **YTfit** (a step with
  none of its 2.0.0 parameters is read as a recording of version 1.1.0, so a
  hand-written YTfit step must name at least one) and **CoordConvert** (its
  target has to be named; the form's list names one).

  Until 0.2.155 the form gave every parameter a value and sent them all — `[]`
  for an empty list, `0` for a number nobody typed, an unticked box — and nine
  operations read those as values, so the same recipe did different things from
  this window and from the command line: an untouched **Flip** step failed every
  file ("no axis was given"); **Align** applied an empty table of shifts instead
  of measuring them; **RadialProf** excluded every value above 0 (a profile of
  NaN); **Detrend**, **ImEntropy**, **ScanReconstruct** (galvo scans), **Crop**
  and **Permute** each gave another result or another refusal than with no
  parameters. **A macro saved from this window by 0.2.154 or earlier carries
  those values**: open it here and save it again, or delete from it the
  parameters you did not mean (`"axes": []`, `"shifts": []`, `"warps": []`,
  `"val_lb": 0`, `"val_ub": 0`, `"spike_win_seconds": 0`, `"spc_native": false`,
  `"tcspc": ""`). Flip, Align, Crop and ScanReconstruct now read the old spelling
  as "not given" by themselves; the numbers and the switch cannot be told from
  ones you meant.
- **A number chosen from a list is sent as a number** *(0.9.114)*: until then the
  form sent it as its text (Exp Fit's `n_exp` `"2"`), which the operation does not
  read, and an untouched list sent its FIRST option, not its default (FRAP's
  `n_exp` `"1"` against 2, PS Diffusion 2-D's `dim` `"2"` against 3) — the step ran
  at the default while it said otherwise. A key of no declared type (`z`, `frame`,
  `channel`, Phasor's `harmonics`, Radial Profile's `baseline`) now holds what a
  step gives it — a number, a list, a switch or a word — and a number typed there
  is sent as one (`2` is the index 2, and so is `2.0` *(0.9.115)*; `0:3` and `keep`
  stay words); a box left as it came sends the step's own value, an empty one
  nothing. **A step stored with a number as text runs as it ran** — at the default,
  as before — and the result's note and the lane's warning say which key and how
  to write it (Kai's ruling of 2026-11-22); selected in this window such a list
  shows what runs (the default). *(0.9.115)* Where the operation reads the number
  from text itself — Shading's and Filter's numbers (not Filter's widths), LinFit's
  and GaussFit's `channel` — the step ran with it and nothing is said; FRAP's frame
  counts say the other's value. A reversible step (Flip, Shift, Rotate90, Permute)
  says it in the lane's warning and on the new item's note *(0.9.117: it makes a
  new item with a node)*. Where no node is made the lane's warning says it alone:
  a step that had nothing to do (Shift `{"shift_x":"3"}` — "nothing to do" and,
  since 0.9.118, that `shift_x` is the text "3"), and a trial set's run, said once
  for the set as well as on each trial's result *(0.9.118)*.
- **A selection that leaves the lane empty says so** *(0.9.118)*: "step 2
  (SelectItems): select /^scene_nd$/ left none of the lane's 1 item(s) - the steps
  after it have nothing to work on". A macro saved before 0.9.117 that picks an
  item by its name after a reversible step meets this: the step's item is now
  named with its tag (`scene_nd_flip`), so write the selection for the new name.
  As the lane's last step a selection says "- the lane gives nothing"; a deletion
  as the last step did what it was asked and says nothing *(0.9.119)*.
- **A trial set a file holds keeps its own trials** *(0.9.118)*: an import adds the
  file's items and points the set at the file's trials — by the id and uuid the
  file gave each — in a lane that already holds an item (ImportItems), in a file
  lane, and so from the command line. Until then the set named whatever the lane
  held under the exporting session's ids, and the merge wrote those items into it.
  An item merged back into the session that the session already holds (a file run
  in a lane while it is open in the viewer) is a copy, and takes a uuid of its own
  *(0.9.119)*.
- **A trial set whose trials are not in the lane says so** *(0.9.119)*: a lane
  holds its file or its item, never the session (the command line has none), so a
  set exported without its trials finds none of them in a file lane — "trial set
  'trials': 3 of its 3 trials are not in this lane (not in the file) - it goes on
  with none" — and the run carries on. In the viewer the same file finds the
  trials the session holds. The note in brackets says where the trials were
  looked for: "(not in the file)" in a file lane, "(not in the session)" for a
  set of the session missing one of its own (said at the lane's start, whatever
  the steps), "(not in the file it came from)" after an ImportItems step
  *(0.9.120)*.
- **A directive that takes a set's trials out of the lane says so** *(0.9.120)*:
  "step 1 (SelectItems): trial set 'trials' lost 3 of its 3 trials from the lane -
  it goes on with none" — a selection that keeps the set and not its trials, or a
  deletion of some of them. A trial is lost when its **item** leaves the lane:
  EditTrialSet's `remove` makes the set smaller on purpose, with the item still in
  the lane, and says nothing; and the trials it goes on with are the set's members
  whose items are in the lane, so a trial that was never in the file is not among
  them *(0.9.121; until then a trim said it in every lane, and the count took in
  a trial missing from the file)*.
- **A merged copy's mirrored ROIs follow the merged result** *(0.9.120)*: a ROI an
  event analyser mirrored onto its source names the result (`group_ref`); when the
  merge gives a copy of a session item a uuid of its own, the copy's ROIs name the
  merged result, not the session's original.
- **A step's own value of a kind the list's schema also takes is kept**
  *(0.9.115)*: RT's `global_theta` `true` — the back-compatible spelling of `fix`,
  a switch where the options are words — shows as one more choice, *"(as the step
  holds it)"*, and an untouched step sends it unchanged, so the step runs here as
  its file does (`true` came back `"off"` and ran so). A word the list does not
  offer, a number outside a list of numbers and a number written as text show the
  default, as before.
- **The inputs that were not done are listed again where the log ends**
  *(0.2.155)*, each with its reason, above the closing `Done: n/m input(s)
  succeeded.` — their `FAIL` lines are among the other inputs' warnings further
  up. The log keeps 20 000 lines (it kept 500, so a long run lost its start).
- **A folder with no extension filter takes every file in it.** A file that is
  not data fails its own lane and does not stop the others (with *Process each
  file separately* off, the one lane's import skips it, with no line in the log);
  a JSON document (a
  macro, a manifest) is refused by name *(0.2.155 — it used to be read as a
  table of the numbers in it, and its "result" exported with the real ones)*.
  Name the extensions when the folder holds anything but the data.
- **Cancel** stops the run inside the step it is in — the operations check as
  they go — and nothing of a cancelled lane arrives in the session.
- Results arrive in the session as children of their inputs, with the same
  provenance a dialog would have recorded; with an **Export** folder set they are
  also written there (`fimas`, `tiff`, `ascii` or `csv`). Leave the folder blank
  to load into the session only.

## The macro file

```json
{
  "fimas_macro": 1,
  "name": "lifetime map, 2 x 2 binned",
  "import_options": { },
  "steps": [
    { "op": "Bin",    "params": { "bin_x": 2, "bin_y": 2 } },
    { "op": "ExpFit", "params": { "fit_t0_ns": 1.5, "fit_t1_ns": 11.5, "offset": true }, "enabled": true }
  ],
  "export": { "format": "fimas", "options": { } }
}
```

`steps` is the pipeline; `params` need hold only what differs from the
operation's defaults (the *Parameter reference* table of its manual lists every
name; a macro saved from the window carries every default as well).
`import_options` are the options of the import dialog, for file inputs: the
window's *Import options* field, read by *Run* and `fimas run` alike (0.9.28).
`name` is the window's *Macro* field (blank saves `batch`).
`export` is what *Run* writes when an output folder is given. **Save Macro… /
Load Macro…** write and read this file; it is plain text and can be edited by
hand — a parameter name the operation does not know is reported as a warning
when the macro is validated or run (`fimas validate`, `fimas run`, *Run*).

Every worked example in the operation manuals exists as a macro: `fimas_kit
--out DIR` writes the template data files and, beside them, `macros/` with one
macro per example.

## The command line

```
fimas run --macro m.fimas_macro.json --in FILE|FOLDER [...] --out DIR
          [--ext .sdt,.tif] [--params override.json] [--export fimas|tiff|ascii|csv]
          [--files-at-once N]
fimas validate --macro m.fimas_macro.json
fimas list-ops
fimas list-loaders
fimas describe <Operation>
fimas help
```

`fimas run` is the *Run* button without the window: each file given to `--in`
(each file of a folder) is a lane, the
results are written to `--out`, and the same `ok` / `FAIL` lines are printed
(with each file's path as given, and no *Not done* list).

- `--in` takes files **and folders** *(0.2.151)*. A folder stands for the files
  directly in it, in name order; `--ext` keeps only the listed extensions. A
  macro whose first step is `ImportItems` may be run with no `--in`.
- `--params` patches parameters without editing the macro: a JSON object whose
  keys are step numbers (`"2"`, counting from 1) or operation names (`"Bin"`),
  each value merged over that step's parameters; an `"import_options"` key
  replaces the macro's.
- `--export` overrides the macro's export format; with neither, results are
  written as `.fimas`.
- `--files-at-once N` runs at most N files side by side, each on one thread
  (N = 1: one file at a time on every thread; never more than the compute
  threads) (the window's *Files at once in a batch*); left out, one per compute thread. Each
  file running holds its data in memory: with large files, the number of cores
  or fewer.
- The exit code is 0 only when every input succeeded and every result was
  written — a script can test it.
- `fimas validate` checks a macro against the operations of this build without
  running it; `fimas describe Bin` prints an operation's parameters.

```
fimas run --macro macros\f02_flim_mono__02_ExpFit.fimas_macro.json --in f02_flim_mono.fimas --out results
fimas run --macro lifetime.fimas_macro.json --in D:\2026-10-06 --ext .sdt --out D:\2026-10-06\fits
```

## Two items into one: arithmetic between items

`Arithmetic` takes one item. *(raw − offset) × gain* between **two** items is
written as two steps: `Append` with `role: CHANNEL`, which makes the items
channels 0 and 1 of one item, then `Arithmetic` with an expression over `d(0)`
and `d(1)`. In a batch the second item — a dark frame, a reference — is brought
into each lane by `ImportItems`:

```json
"steps": [
  { "op": "ImportItems", "params": { "paths": ["D:/calib/dark.fimas"], "mode": "append" } },
  { "op": "Append",      "params": { "role": "CHANNEL" } },
  { "op": "Arithmetic",  "params": { "expr": "(d(0)-d(1))*1.8" } }
]
```

The result has the shape of one input: the channel axis is used up by the
expression. The two items must be the same size (or set Append's `mismatch` to
`pad` or `crop`) and must not already have a channel axis.

## What re-runs, and what does not

A result remembers the operation and the parameters that made it. When its
input changes — an edit in place, a calibration that matters to the
calculation — the result is marked **out of date** in the tree, and **Refresh**
re-derives it in place: the item keeps its name, its ROIs, its children and its
position, and gets the data, the note and the headline numbers of a fresh run.

| | |
| --- | --- |
| a chain of results | refreshing one re-derives its out-of-date ancestors first, then its descendants |
| an operation with several outputs (Split, RICS, FRAP …) | re-runs as a whole; every output is replaced |
| an in-place edit made as a new item (Flip → new item) | re-applies the same edit to the changed parent |
| a result whose operation now **refuses** | stays out of date, and the message is the operation's reason *(0.2.151)* |
| an in-place edit that no longer does anything (the parent lost that axis) | stays out of date — it is not silently replaced by a copy of the parent *(0.2.151)* |
| an imported item | has no recipe: it cannot be re-derived, only re-imported |
| a result one of whose inputs was deleted | cannot be re-derived |

A **lean session** (*Settings ▸ Saving ▸ Lean save — store derived items as recipes*) stores results
as their recipes and re-derives them in the background when the session is
opened; the title bar says so until it has finished, and a Refresh is refused
until then *(0.9.147)*, as are a change to a step re-opened in its dialog, a
trial set's re-making, an edit in the Metadata panel but a rename, *Edit parameters* and Undo *(0.9.151)*. Every kind of result is re-derived this way, tables
included *(0.2.151 — tables used to stay empty)*.

The **Pipeline DAG** view shows the same recipes as a graph. Selecting a node
shows its parameters; *Apply with new parameters* re-runs the operation with
edited parameters as a **new** result, and says why if it gives nothing
*(0.2.151)*. *Export as macro…* saves the chain that produced the selected
result as a macro (only the steps after its last multi-input step, such as
Append, which is left out; the box says when it was cut).

## Limits

- A run-time refusal inside a multi-item file fails the whole file's lane (see
  *Running*). An item the operation does not apply to, or has nothing to do on,
  is passed through with a warning.
- A pipeline is a straight list: no branches, no loops. Two branches from one
  input are two pipelines.
- The batch has no ROI editor: an operation that needs a region takes it from
  its parameters (copy them from a dialog in which the region was drawn).
