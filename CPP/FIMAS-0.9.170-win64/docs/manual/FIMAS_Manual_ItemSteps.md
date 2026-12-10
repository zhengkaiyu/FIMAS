# Files and items — the batch steps

Six steps that manage **which items a batch is working on** and move them
between FIMAS and disk. They have no entry in the Operator or Analyser menus
because interactively you do these things directly — the import dialog, the
tree's rename and delete, File ▸ Export As — but inside a pipeline they are
ordinary steps, and they are the ones a batch usually starts and ends with.

They are documented together because they share one idea: each acts on the
**lane** — the set of items flowing through the pipeline at that point — rather
than on one item's pixels. All six are kind-independent: an image, a photon
list and a point table are selected, renamed and re-parameterised the same way.

The full parameter reference for each lives in the batch processor's **Help
panel** (under the parameters of the selected step), which shows the step's own
help text (the form above it is built from the step's schema). This page is the overview and the decisions behind them.

---

## The selector — shared by five of the six

`SelectItems`, `DeleteItems`, `RenameItems`, `SetParams` and `ExportItems` all
choose which items they act on the same way:

| Key | Meaning |
| --- | --- |
| `regex` | ECMAScript regex **searched** in the item name (not anchored — pin it with `^ $`). With no selector at all, every item — except Delete Items, which then deletes nothing. |
| `indices` | 0-based **positions in the lane**, not item IDs. |
| `index_range` | Inclusive `[[lo, hi], …]` position ranges. |
| `invert` | Act on everything that does NOT match. |

Positions are counted **after the previous step ran**, so a step that adds or
drops items shifts them — regex is the more robust choice in a pipeline that
imports a variable number of files.

A regex that does not compile is caught when the pipeline is validated, before
any lane runs, and the offending field is marked — a typo can never silently
widen the selection to "everything" (§3.11).

---

## Import Items

Load files into the lane. Use it as the **first** step to run a pipeline over a
folder of raw files, or as a **middle** step to pull reference data in beside
what is already flowing (`mode: "append"`).

Files come from explicit `paths`, or from a `folder` scan filtered by
`extensions`, a filename `pattern` and `recursive`. A scan that cannot do what
was asked — a folder that is not a directory, a pattern that does not compile,
a filter that matches nothing — **says so**; it used to return silently and the
run was reported as succeeded with nothing imported.

**A batch never prompts.** Anything the interactive importer would ask about —
which measurement units to take from a `.mes`, how to read an ASCII table,
whether a `.ptu` becomes photons or an image — is set once in
`import_options`, and anything left out uses the loader's default.

**A damaged file is not salvaged unasked.** `{"salvage": true}` in
`import_options` reads what is left of a file whose writing never finished — a
Femtonics `.mesc` for now (0.9.148): the units no link reaches any more, every
frame whose data survives, a lost frame as NaN. Without it the step loads what
the file's own structure still reaches, and the log says the file looks damaged
and how to salvage it. The salvaged units' paths (`salvaged/unit_0x…`) can go in
`femtonics_selected`. Frames placed by the surviving leaves of a lost chunk index
come as `salvaged/frames_0x…` (frame numbers exact, unit and channel unknown);
frames nothing places are `salvaged/fragments`, which loads only when
`femtonics_selected` names it.

## Select Items · Delete Items

Complements: Select names what **stays**, Delete names what **goes**. Both drop
the descendants of the items they remove, so nothing orphaned survives into the
merge.

The usual pattern is a folder import followed by a Select that narrows to the
channel or acquisitions the pipeline is about; Delete is for discarding
intermediates a pipeline made for one step, so the output holds only results.

## Rename Items

Either build a new name from a **template** — `{name}`, `{i}`, `{i0}`
(`{i}` − 1, not padded), `{pos}`, with `%s` accepted for `{name}` — or **find and
replace** inside the existing name with a regex (captures come back as `$1`,
not `\1`).

Renaming changes nothing but the name; it does affect later `regex` selections
in the same pipeline, which is often the point.

## Set Parameters

Write calibration and bookkeeping onto the matching items — the batch form of
editing the Metadata panel. Keys you omit are left alone.

Reach for it when the format did not carry the numbers (many ASCII and TIFF
exports) or a whole folder needs the same correction.

★ **Changing a calibration value marks derived items stale.** `dx_um`, `dy_um`,
`dz_um`, `dt_ps`, `dT_ms` and `rep_mhz` feed analysis, so anything computed
from the item is flagged for recomputation; `tacq_s`, `calibrated`, the note
and the value labels are bookkeeping and do not. Every edit is recorded and
undoable — on all three data kinds (`test_35_itemops`). The same edit made in
the viewer — the Metadata, *Edit parameters*, Undo — **passes down** first
*(0.9.132)*: views take the new axes, the items of operations that keep the
axis take the new step, and only the rest is flagged (the main manual, *A
calibration passes down*). A SetParams step in a batch flags everything, as
before: a lane's item rarely has anything below it.

## Export Items

Write the lane to disk — usually the last step, though the lane flows on
unchanged, so an intermediate stage can be exported and processing continue.

**Which format takes which kind** *(as built, §3.5 pass 2026-08-29)*:

| Format | Image (ND) | Photons (SPC) | Points (scatter) |
| --- | --- | --- | --- |
| `fimas` | ✔ full round trip | ✔ photons kept | ✔ rows kept |
| `tiff` | ✔ one directory per plane | ✔ via `spc_stack` | ✖ **stated refusal** |
| `ascii` / `csv` | ✔ matrix / slice blocks | ✔ via `spc_stack` | ✔ **as a point table** |

- **Point data to text is a table**, which is what it already is: one row per
  point, one column per column, a comment banner carrying the item name, row
  and column counts and the coordinate system, and a `# units:` line. Re-import
  brings it back as point data, spatial scale intact — the spatial columns keep
  their unit in the header (`x [µm]`) precisely so the reader does not fall
  back to nanometres and return a table a thousand times wrong.
- **Point data to TIFF is refused with a reason**: an image format has no way
  to hold points, and binning is never silent in FIMAS — run
  [Points → Grid](FIMAS_Manual_BinToGrid.md) first, choosing the resolution
  yourself, or export as `fimas`/`ascii`/`csv`, which keep the rows.
- `spc_stack` decides how a photon list is flattened for the image and text
  formats: `integrated` (one 2-D image), `frames` (per-frame stack, decay
  collapsed) or `decay` (per-TCSPC-bin stack, frames collapsed). `fimas`
  ignores it — it exports the photons themselves.
- `manifest` writes `export_manifest.csv` mapping item name → file, which is
  worth having whenever `template` or `overwrite` makes the mapping
  non-obvious.

---

## Paths, and the parameter loss they used to cause

Type a path however you like: `C:\data\out`, `C:/data/out` and
`\\server\share\data` all work. Backslashes are taken literally even where
JSON itself would read them as escape characters — `\temp` (tab), `\fimas`
(form feed), `\new` (newline), `\backup` (backspace), `\raw` (return) and
`\Users` are all safe.

Two residues, both with an easy answer:

- A path **ending** in a backslash (`C:\data\`) is ambiguous — the trailing
  pair reads as an escaped quote. Drop the separator.
- A **relative** path whose backslash comes before a letter JSON reads as an
  escape (`data\raw`, `out\new`: b, f, n, r, t, u) cannot be told apart
  from deliberate text such as a note, so JSON's reading of it stands (`\r` becomes
  a return). Use an absolute path (recommended anyway in a saved pipeline) or
  forward slashes.

⚠ **This was a real defect until v0.2.37**, found when the §3.5 test suite ran
on Windows for the first time — and it had two distinct halves:

1. **The text does not parse.** `C:\Users\...` is not valid JSON, and the
   parser answered the failure with an **empty object**, which every operation
   reads as "all parameters at their defaults". The step then ran and reported
   success: an export went to the working directory instead of the folder asked
   for, an import with a `folder` found nothing, and saving such a step into a
   macro wrote `{}` permanently. (Fixed in 0.2.35.)
2. **The text parses, and means something else.** `C:\temp` *is* valid JSON —
   `\t` is a tab — so it silently became `C:` + TAB + `emp`, with no error to
   notice. The first fix did not catch this, and 0.2.36 still mangled any path
   whose next character was one of `b f n r t u`. (Fixed in 0.2.37: a
   path-shaped value that comes out carrying a control character is re-read
   with its backslashes literal.)

Now: parameter text that genuinely cannot be parsed is reported, and
`validate_pipeline` rejects the run **before any lane executes** rather than
letting it proceed on defaults.

---

<!-- examples:begin SelectItems -->
## Worked examples on the template data kit: SelectItems

No worked example on the kit yet.

<!-- examples:end SelectItems -->










<!-- parameters:begin SelectItems -->
## Parameter reference: SelectItems 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `index_range` | array of array | none |  | Inclusive 0-based [lo,hi] position ranges |
| `indices` | array of integer | none |  | 0-based positions in the lane to keep |
| `invert` | boolean | `false` |  | Keep the NON-matching items instead |
| `regex` | string | none |  | ECMAScript regex, searched anywhere in the item name |
<!-- parameters:end SelectItems -->

<!-- examples:begin DeleteItems -->
## Worked examples on the template data kit: DeleteItems

No worked example on the kit yet.

<!-- examples:end DeleteItems -->










<!-- parameters:begin DeleteItems -->
## Parameter reference: DeleteItems 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `index_range` | array of array | none |  | Inclusive 0-based [lo,hi] position ranges |
| `indices` | array of integer | none |  | 0-based positions in the lane to delete |
| `invert` | boolean | `false` |  | Delete the NON-matching items instead |
| `regex` | string | none |  | ECMAScript regex, searched anywhere in the item name |
<!-- parameters:end DeleteItems -->

<!-- examples:begin RenameItems -->
## Worked examples on the template data kit: RenameItems

No worked example on the kit yet.

<!-- examples:end RenameItems -->










<!-- parameters:begin RenameItems -->
## Parameter reference: RenameItems 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `find` | string | none |  | ECMAScript regex to find in the name (use with replace; captures come back as $1, NOT \1) |
| `index_range` | array of array | none |  | Inclusive 0-based [lo,hi] position ranges |
| `indices` | array of integer | none |  | 0-based positions to rename |
| `invert` | boolean | `false` |  | Rename the NON-matching items instead |
| `regex` | string | none |  | Select items whose name matches this ECMAScript regex (searched, not anchored; omit = all) |
| `replace` | string | none |  | Replacement for find ($1 capture refs) |
| `start` | integer | `1` |  | First value of {i} |
| `template` | string | none |  | New name; tokens {name} {i} {i0} {pos}; %s = {name}. e.g. trial_{i}_Ch1 |
<!-- parameters:end RenameItems -->

<!-- examples:begin SetParams -->
## Worked examples on the template data kit: SetParams

No worked example on the kit yet.

<!-- examples:end SetParams -->










<!-- parameters:begin SetParams -->
## Parameter reference: SetParams 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `calibrated` | boolean | none |  | Mark physical units valid / invalid |
| `dT_ms` | number | none |  | Frame / temporal step (ms) |
| `dt_ps` | number | none |  | TCSPC bin width (ps) |
| `dx_um` | number | none |  | Pixel size X (um). Omit to leave unchanged. |
| `dy_um` | number | none |  | Pixel size Y (um) |
| `dz_um` | number | none |  | Pixel size Z (um) |
| `index_range` | array of array | none |  | Inclusive 0-based [lo,hi] position ranges |
| `indices` | array of integer | none |  | 0-based positions in the lane to edit |
| `invert` | boolean | `false` |  | Edit the NON-matching items instead |
| `note` | string | none |  | Note text |
| `note_append` | boolean | `false` |  | Append note to the existing note instead of replacing it |
| `regex` | string | none |  | Apply only to items whose name matches (searched; omit = all items) |
| `rep_mhz` | number | none |  | Laser repetition rate (MHz) |
| `tacq_s` | number | none |  | Acquisition time (s) |
| `value_label` | string | none |  | Value label (what the numbers mean) |
| `value_unit` | string | none |  | Value unit |
<!-- parameters:end SetParams -->

<!-- examples:begin ImportItems -->
## Worked examples on the template data kit: ImportItems

No worked example on the kit yet.

<!-- examples:end ImportItems -->










<!-- parameters:begin ImportItems -->
## Parameter reference: ImportItems 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `extensions` | array of string | none |  | Only import these extensions, e.g. [".sdt",".tif"] (case-insensitive; leading dot optional) |
| `folder` | string | none |  | Folder to scan for files to import |
| `import_options` | object | none |  | io::ImportOptions JSON passed to every loader. Keys: spc{nx,ny,n_frames,n_t,dx_um,dy_um,bin_width_ps,keep_as_table}, ptu_as_spc, srf{x_res,y_res,z_res,scaled,coord_unit,join_frameinfo,split_cycles,keep_invalid}, ascii_image{n_t,n_x,n_y,n_z,n_T}, ascii_trace{n_t,n_T}, ascii_layout{orientation,axis_mode}, femtonics_selected[unit paths], edf_selected[item indices], salvage (read what is left of a damaged file: .mesc). Omitted keys keep loader defaults; a batch never prompts, so anything not set here uses the default. |
| `mode` | string | `"append"` | `append`, `replace` | append: add to the lane; replace: drop the current lane items first |
| `paths` | array of string | none |  | Explicit file paths to import |
| `pattern` | string | none |  | Only import files whose NAME matches this ECMAScript regex (searched, not anchored: use ^ $ to pin it) |
| `recursive` | boolean | `false` |  | Scan sub-folders too |
| `sort` | string | `"name"` | `name`, `none` | Order in which files are imported |
<!-- parameters:end ImportItems -->

<!-- examples:begin ExportItems -->
## Worked examples on the template data kit: ExportItems

No worked example on the kit yet.

<!-- examples:end ExportItems -->










<!-- parameters:begin ExportItems -->
## Parameter reference: ExportItems 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `bundle` | boolean | `false` |  | fimas only: write all selected items to one bundle file |
| `directory` | string | `"."` |  | Output folder (created if absent) |
| `embed_provenance` | boolean | `true` |  | Embed name/dims/provenance metadata in the file |
| `format` | string | `"fimas"` | `fimas`, `tiff`, `ascii`, `csv` | Output file format |
| `include_axes` | boolean | `true` |  | ascii/csv: write calibrated axis values |
| `index_range` | array of array | none |  | Inclusive 0-based [lo,hi] position ranges |
| `indices` | array of integer | none |  | 0-based positions in the lane to export |
| `invert` | boolean | `false` |  | Export the NON-matching items instead |
| `manifest` | boolean | `false` |  | Also write export_manifest.csv (item name → path) |
| `overwrite` | string | `"suffix"` | `suffix`, `overwrite`, `skip` | On filename collision |
| `regex` | string | none |  | Only export items whose name matches this ECMAScript regex (searched, not anchored; omit = all) |
| `spc_stack` | string | `"integrated"` | `integrated`, `frames`, `decay` | SPC items: integrated 2D image, per-frame stack (decay collapsed), or per-TCSPC-bin stack (frames collapsed) |
| `start` | integer | `1` |  | First value of {i} |
| `template` | string | none |  | Filename stem; tokens {name} {i} {i0} {pos}; %s = {name}. Default = item name |
<!-- parameters:end ExportItems -->

<!-- speed:begin SelectItems -->
## Speed and threads — SelectItems

**Manages the items of a batch lane** — it keeps the matching items; nothing is computed, so Settings ▸ Performance ▸ Threads does not change it.
<!-- speed:end SelectItems -->

<!-- speed:begin DeleteItems -->
## Speed and threads — DeleteItems

**Manages the items of a batch lane** — it removes the matching items; nothing is computed, so Settings ▸ Performance ▸ Threads does not change it.
<!-- speed:end DeleteItems -->

<!-- speed:begin RenameItems -->
## Speed and threads — RenameItems

**Manages the items of a batch lane** — it renames the matching items; nothing is computed, so Settings ▸ Performance ▸ Threads does not change it.
<!-- speed:end RenameItems -->

<!-- speed:begin SetParams -->
## Speed and threads — SetParams

**Manages the items of a batch lane** — it sets calibration and metadata fields; nothing is computed, so Settings ▸ Performance ▸ Threads does not change it.
<!-- speed:end SetParams -->

<!-- speed:begin ImportItems -->
## Speed and threads — ImportItems

**Reads and writes files** — a TIFF stack and a BH `.spc` photon stream are decoded on several threads when Settings ▸ Performance ▸ Parallel file loading is on (the default since 0.9.7), and a `.fimas` file's compressed chunks are read on every thread; inside a batch of several files each file decodes on one thread (the files load side by side).

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 512 × 512 × 400 TIFF stack: 0.16 s with the parallel decode off, 0.10 s on (1.6×); 40 million `.spc` photons: 0.44 s either way (the decode splits only past 16 million records; 160 million photons and more were 15–36 % faster on both benchmark machines); a 200 MB `.fimas` file: 0.76 s on one thread, 0.20 s on 14 (3.8×). On a workstation with 16 cores (32 hardware threads): the TIFF stack 0.18 s with the parallel decode off, 0.12 s on at 8 threads (1.5×; 0.16 s at 16 and 0.19 s at 32: more threads than the decode can use gain nothing); the photons 0.47 s off, 0.44 s on; the `.fimas` file 0.80 s on one thread, 0.24 s on 16 (3.3×; 0.27 s on 32).

Settings ▸ Performance ▸ Threads sets how many threads the compression and the decoding use.
<!-- speed:end ImportItems -->

<!-- speed:begin ExportItems -->
## Speed and threads — ExportItems

**Reads and writes files** — a `.fimas` file is compressed on every thread; TIFF, ASCII and CSV are written on one.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 512 × 512 × 400 movie to `.fimas`: 2.09 s on one thread, 0.44 s on 14 (4.7×); to TIFF: 1.0 s on any number of threads. On a workstation with 16 cores (32 hardware threads): 2.22 s on one thread, 0.37 s on 32 (5.9×); to TIFF 1.4 s on any number of threads.

Settings ▸ Performance ▸ Threads sets how many threads the compression and the decoding use.
<!-- speed:end ExportItems -->

## Design & implementation

*(§3.3 built the set-directive family; §3.11 hardened the failure paths; the
§3.5 pass added the batch help, the point-table text export and this page;
SV1 (0.9.148) the `salvage` import option; SV1b the carved frames)*

- Arity `Set`: the executor calls `apply_to_set()` with the lane's current
  items and takes the returned set as the new lane — no per-item map, no graph
  node.
- All five selector-taking steps share `selected_positions()` in
  `data_set_ops_common.h`, so "which items" means exactly the same thing in
  every one of them.
- `SetParams` goes through the shared `paramedit::apply()` path — the same one
  the Metadata panel and the batch-edit dialog use — which is what makes the
  edit recorded, undoable and staleness-aware wherever it comes from. A
  calibration it sets reaches the item's own axes on a reversible step's new
  item too (a view; 0.9.124 — it reached the datainfo only), and in an item
  lane the session's item keeps its own: the lane's copy shares the data, so it
  copies it first (0.9.124 — the session's item took the lane's step).
  `ViewChildren.AnItemLanesCalibrationLeavesTheSessionsItemAsItWas`.
- `paramedit::apply(store, id, fields, graph, passed)` (0.9.132, 162he): with
  the operation graph a calibration change goes through
  `OperationGraph::pass_calibration_down` instead of
  `mark_descendants_stale` — the viewer's editors and
  `undo_last_edit(store, id, graph)` pass it; `SetParams::apply_to_set` has
  no graph and keeps the old rule. `test_calibration_down`. 0.9.134
  (162he-b): the edited item's own regions keep their pixels through a
  calibration edit and its Undo, with or without a graph
  (`OperationGraph::restamp_roi_anchors` - a region's anchor is the axes it
  was drawn on, and it used to keep the old ones); a point table's pixel size,
  which lands in its datainfo alone, puts everything below out of date
  through the viewer's editors too (0.9.132 marked nothing).
- **§3.5 findings, fixed here:** a point table could not be exported to
  `ascii`/`csv` at all (the writers only knew grids), and the TIFF refusal had
  no reason attached; the shared column-name folding dropped the micro sign, so
  a `x [µm]` header failed to classify and a localisation table re-imported as
  a plain numeric block; and the localisation CSV reader took the first line as
  the header even when it was a comment, so a commented table (including our
  own export) read as one column.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
