# FIMAS Operations — User Manual

User-facing reference for the analysis and processing operators in the FIMAS
viewer. This main manual covers the **shared framework** — how operators are
applied, the three kinds of data they work on, provenance and undo — and
**indexes the per-operator manuals**. Each operator and analyser has its own
manual under [`docs/manual/`](manual/), because each is complex enough in design
and usage to warrant its own page; its parameters are in that page's *Parameter
reference*, its algorithm and version history in its *Design & implementation*
section.
`docs/FIMAS_Operations_Design.md` keeps the shared framework: the survey and the
ranked worklist, the analyser-dialog standard, and the transform, undo and
stale-refresh layers. The ideas behind all of it are in
[How FIMAS thinks](manual/FIMAS_Manual_HowFimasThinks.md); the chapters that
belong to no single operation are listed at the end ([Other chapters](#other-chapters)).

---

## Data types

FIMAS stores every data item as one of three kinds: nD-data, SPC-data and point
data. An operator declares which it accepts; most work on more than one, and —
importantly — photon data is kept in its compact form wherever possible rather
than being expanded.

**nD-data — a dense n-dimensional matrix** (integer or float). This is the
familiar form: a single image, a Z-stack, a time-lapse, a multi-channel movie, a
FLIM decay cube. Axes carry **roles** rather than fixed positions, so the same
machinery handles any layout:

- **X** (fast scan), **Y** (slow scan, or the trial index when trials are
  stacked, as an Axon recording's sweeps), **Z** (depth) — the spatial axes;
- **frame / T** — time;
- **channel (C)** — detector / colour;
- **decay / TCSPC (t)** — the per-pixel photon-arrival histogram (FLIM);
- **parameter (p)** — the *output* axis an analyser writes into (e.g. Phasor →
  `g, s`; ExpFit → `A, tau_ns, chi2`). Pick the parameter from the display controls to
  map it to the screen.

**SPC-data — a single-photon-counting event list.** Each detected photon carries
its **micro-time** (TCSPC arrival within the laser period), **macro-time**, and
**position reference** (pixel, line, frame, channel). This is the native form for
photon-counting acquisitions and is **sparse** — far smaller than the equivalent
dense cube for low count rates. FIMAS never expands it to nD-data unless it has
to: simple geometry (flip, shift, rotate, crop) is applied directly to the
position references, and many analysers read the photon stream **event-natively**.
SPC-data is converted to an nD image only for display, or when an operator
genuinely needs the dense form. Where an analyser has an event-native path, its
per-operator manual says so.

**Point data — a table, one row per thing.** Each row is a localisation, a photon,
an event, a peak or a fitted source, with its coordinates and properties in
columns at their own precision (`ScatterTable`). It comes from localisation
microscopy and from every analyser that finds things. Point data stays point
data: binning it to an image is an explicit step ([Bin to grid](manual/FIMAS_Manual_BinToGrid.md)),
and an analyser that needs an image bins the table itself and says which grid it
used. See [the point-data operators](#point-data-scatter-operators) and
[How FIMAS thinks](manual/FIMAS_Manual_HowFimasThinks.md#three-kinds-of-data).

**Derived items and the data tree.** An analysis operator produces a *new* data
item — usually with a **parameter** inner axis — recorded in the data tree with
full provenance: the parameters used are stored with the result, so it is
reproducible and its ancestry is visible. ROIs can be stored with an item and
carried into downstream operations.

**The Output panel describes the item panel A shows**, every row of it; panel B
is for visual comparison only and leaves the Output panel on A's item
*(0.9.120; Kai, 2026-11-26)*. With a trial set shown in A, its *Active item* row
names the set and the trial A shows, and a single value is said in the log on
every activation, in either panel *(0.9.121)*.

**Modified.** An item's *Modified* time (the Output panel, the Info table) is
FIMAS's own last-edit stamp: the file's date when the item was imported, then
the time it was made by an operation, re-derived, or edited in place — a
reversible operation, its Undo, a parameter set in the Metadata or by SetParams,
an analyser's *Apply — update tree* (0.2.189; Kai, 2026-10-17: "data modified
time isn't updated when the operator and analyser update the data" — a result
used to carry its source file's date). A lean session's items, rebuilt from
their recipes as the session opens, keep the times they were saved with. The
time is the computer's local time, as a file's date now is too (it was UTC).
The data tree's *Time* sort and Append's *Sort by measurement time* go by when
the data was measured — the acquisition date, else the file's own time — not
by this stamp.

**The pixel scale — every image has one.** The lengths an operation reports
(µm, µm², µm³, µm²/s, positions in µm) are in the item's pixel scale: the steps
of its X, Y and Z axes, `dX_um` / `dY_um` / `dZ_um` in the item's **Metadata**,
each axis on its own. Microscope formats carry them. A file that does not — a
PNG / JPEG / BMP, a video, a TIFF with no physical resolution unit, a B&H
`.spc` (whose scan size is the import option's, 0.1 µm), an ASCII image
without axes — is read at **1 µm per pixel, assumed** (the `.spc` at the
option's value; a stack's Z too, when the file gave it no step), and FIMAS
says so wherever you meet the item (Kai, 2026-10-16: "all images should have
pixel scales. the user should know that"):

- **at import**: a line in the Output log — *⚠ no pixel scale in the file:
  1 µm per pixel assumed — set dX_um / dY_um in the item's Metadata or with
  SetParams* (an import of many files counts them in its closing line); in a
  batch, the same line as a warning on the lane;
- **in the header of every operation dialog** opened on the item, or on
  anything derived from it (a binned copy says its own scale: 2 µm per pixel
  assumed);
- **in the item's Metadata**: the `pixel_scale` row, in amber, beside
  `dX_um` / `dY_um` / `dZ_um` ("known" once every axis is);
- **in the result note of every operation that reports a length** — Segment,
  Reconstruct, SpineBouton, RadialProf, LineProfile, RICS, DiffusionMap,
  FluxMap, FRAP, PSDiffusion and PSDiffusion2D (in physical units, and
  PSDiffusion2D's event mode), PSLocalisation, EventItems, EventStats,
  EventExtract, EventReview,
  Eventfinder, Eventfinder2D, PeakDetect, GaussFit and LinFit along x, y or z,
  LocCluster — so a batch's results carry it with them.

**Making it known.** The scales of the axes are set individually (Kai,
2026-10-17: "No assumption that they have to be identical"): setting `dX_um`
— in the Metadata, with *Batch edit parameters* (*Pixel size X*), or with a
SetParams step (whose key is `dx_um`: a `dX_um` there sets nothing) —
makes X's scale known, and the line then names the axes still assumed
(*⚠ no pixel scale in the file: y 1 µm assumed — set dY_um …*); `dY_um` and
`dZ_um` the same. Once neither X nor Y is assumed the item is marked
calibrated. What was made from the item takes the scale where it keeps the
axis, and otherwise goes out of date (⚠) — refreshed, it is in the scale you
set (*A calibration passes down*, below; until 0.9.131 everything went out of
date). Setting the same 1 µm counts: a scale you state is
yours — FIMAS takes it at its word ("the programme assumes that the end user
knows the real scale and inputted it that way"), so 1 µm per pixel set by
hand, or written in a file, is a scale and not "none".

**Line scans.** FIMAS cannot tell from a file with no scale whether it is an
image or a line scan: it comes in as an X–Y image, and you make it a line
scan with **Permute** (Y to T). The marks belong to the axes: a Permute or a
quarter turn moves them with the axes it moves, so the line scan's X is still
named assumed, and a time axis never is.

**Saved and exported.** A session keeps the marks; one saved before 0.2.187 is
judged on opening (an axis not calibrated, at 1 µm per pixel, is marked). A
TIFF export writes the item's scale whatever it is — known, set by you, or
assumed — so ImageJ reads it too, and FIMAS's own TIFF brings the marks back
(an assumed scale comes back assumed).

**Lengths in the dialogs: µm or px.** Every length an operation dialog takes —
a radius, a width, a σ, a window, a box, a distance, a position, an area —
reads in µm, in the item's pixel scale (1 µm per pixel included), and the
**µm | px** switch on the right of the dialog's header shows the same lengths
in pixels (Kai, 2026-10-17: "They should read the um scale, the pixel scale is
there to help assist user. Because sometimes it is more useful to use pixel
numbers than actual scales for these operations. so the two options should
exist for setting parameters in pixel or scale. for 1um/pixel, it simply means
the two options both uses 1"). The dialog opens in µm; the switch is there
while the item has a pixel axis. The parameters are the operation's own: a
length the operation takes in pixels is held in pixels and shown in µm — 0.6 µm
typed at 0.2 µm per pixel is 3 px — so the switch changes what the fields show
and take, not what Apply runs. Where the operation takes the unit as a
parameter, the switch sets it and converts the value: LineProfile's `units`
(the half-width), Segment's `size_unit` (the size gates in µm² / µm³ or px /
voxels), ImEntropy's radius (`radius_um` or `window`), Eventfinder2D's
`sigma_unit` (the scales), and GaussFit's and LinFit's `x_source` along x, y
or z (the axis coordinate or the index); a recorded step that names pixels
opens with the switch at px. A length along Z in px is in slices; an area
reads µm² or px², a volume µm³ or voxels. The batch builder and the DAG editor
show each parameter in its own unit. Not converted: Bin's factors (ratios),
ScanReconstruct's output grid (µm, for a scan that has no pixels yet), a plane
picked (an index), PeakDetect's extents (voxels — pixels × frames in xyt),
SpineBouton's spine voxels, PSLocalisation's event bin choices (box sizes).

---

## How operators work

Operators are applied to the selected data item from the **Operator** /
**Analyser** menus. Two kinds:

- **Reversible** (*Flip*, *Shift*, *Rotate 90°*, *Permute*) — re-describe the data
  (a mirror, a shift, a turn, a new order of axes); can be undone with no loss. Applied from a dialog or as a batch
  step, each makes a **new item** named with its tag (`<name>_flip`, `_shift`,
  `_rot90`, `_permute`; a second step adds its own), a child of the item it was
  applied to, which stays as it was (0.9.117; until then the dialog changed the
  item in place and a batch made an untagged child). The new item holds **no
  copy of the data** — it is a view of its parent's through the step, made at
  once, and a session saves it as its recipe (0.9.122; Kai, 2026-11-25: "We
  don't have to copy the actual data"); a step along the decay axis is still
  copied (a point table is a view too since 0.9.125). It starts with none of its
  parent's regions (each item keeps its own; copy and paste one across in the ROI
  panel). A crop of the image axes is a view in the same way. A step that undoes
  the one before it (a flip on a flip, a turn right then left) reads the data as
  it was, and the new item's note says *No change from the data of '<name>'*;
  what was made from it still goes out of date when anything above it changes
  (0.9.125; Kai, 2026-11-25). Showing such an item makes a copy for the display
  only, freed when nothing shows it. **Re-opening** the new item and pressing
  Apply changes its own step — no second item; what was made from it goes out of
  date (0.9.125; see *Re-opening an operation from its result*).
- **Irreversible** (most analysis ops) — compute a new derived data item,
  recorded in the data tree with full provenance (the parameters used are kept,
  so the result is reproducible and the ancestry is visible).

**The dialog's buttons.** The row reads *Calculate · Apply · Cancel · Close*.
*Calculate* (the analysers) computes the result and shows it in the dialog
without saving it; *Apply* puts it in the tree. *Cancel* stops a calculation
that is running — greyed while nothing runs — and leaves the dialog open with
the parameters as they were, so they can be changed and the step run again:
**nothing of a stopped run is put in the tree**, even when the operation ran to
its end before it saw the stop, and the log says so ("`<Op>` was stopped before
it finished: nothing was kept", or "… it ran to its end all the same, and what
it made was not kept"). *Close* (or **Esc**) closes the dialog, throwing away a
*Calculate* result that *Apply* did not keep; *Close* pressed while a calculation
runs stops it first. **Esc** while a run's progress box shows stops the run and
keeps the dialog, as *Cancel* does. The **Return** key commits the value being typed in a field and
presses no button: no button is the dialog's default. A focused push button is
pressed by Return, as by **Space**; a check box, a radio button and a small tool
button take Space only. An *Apply* through a trial set, and Align's
*Auto-align*, show a progress box of their own while they run: its own *Cancel*
stops them (the dialog's is not live then). *(0.9.118 and 0.9.119; Kai,
2026-11-25. Until 0.9.118 Return pressed Apply from any field — in the
162c–162e viewer cell a Return that committed a Z plane in Phasor's slab saved
two results — and the closing button read Cancel. In 0.9.118 a stopped run of an
operation that never asks whether it was stopped — at least 18 of them:
Intensity, MCS, FCS, PSLocalisation and 13 others that run headless, and
Arithmetic in its dialog — was kept, a dialog drew its first button as the
default, and Return ticked a focused check box. Until 0.9.120 a Close or Esc
during a run left a dialog's live preview item behind — Filter's, Shading's.)*

Output of an analysis op is a new data item whose inner axis usually becomes a
**parameter** axis (e.g. Phasor → `g, s`; ExpFit → `A, tau_ns, chi2`). Select the
parameter from the display controls to map it to screen.

**Re-opening an analysis (re-edit).** Open an analyser on one of its own
results — **Alt**+double-click the result in the data tree (a plain
double-click only displays it), or select it and choose the analyser from the
menu, or click it in the tree while that analyser's dialog is already open —
and the dialog enters *analysis mode*: it previews the result's parent, its
readout reads the stored result, and the form is filled with **the exact
settings that produced it**, with a green line under the header saying so.
**Apply — update tree** then recomputes the result in place from the form (the
log says "`<Op>`: updated `<item>` in place" — 0.9.118, and since 0.9.119 also
when Apply keeps a current *Calculate* result; the Output panel's rows follow) —
so every difference from the stored run is one you typed — and **Apply —
new** saves a fresh copy beside it instead. Pointing the dialog at another
item — clicking a *raw* item in the tree, or picking one in the dialog's own
*Data item* list — takes it back to compute mode for that item and leaves the
form as you had it: the result it was on is left as it is, and Apply makes a
new result for the item now in the dialog. *(Since 0.9.109 on every route.
Until then Exp Fit, when another FLIM item was clicked, and Line Profile's
*Data item* row stayed on the first result with the new item as input, and
*Apply — update tree* wrote the new item's result into it.)* A result made by
the bare step `{}` (a batch, a pipeline) is restored by a form that sets
nothing but the defaults *(0.9.109; until then such a result always asked
before an update)*. A
fitting analyser's saved fit curve follows its result: the update refreshes
it, or adds it when the result had none — one saved from a *Calculate* has
none (0.2.189: such a result, or *Calculate* then *Apply* on one with a curve,
used to get a new result beside it instead of the update).

Every operator and analyser dialog restores (since v0.2.89 — the last twelve,
dF/R, ImEntropy, LineProfile, MapFunc, NCPCA, NTC, the event analysers,
PSDiffusion 2-D, PSLocalisation, RadialProf, ScanReconstruct and ShowAux, came
in that round). A **region** recorded with the analysis is found among the
item's ROIs by its shape — renaming an ROI does not lose it — and selected
again. Three things are restored as the *values* the analysis ran with rather
than the control that produced them, because only the values are recorded:
RadialProf's centre comes back as a *Custom* centre at the recorded pixel
(not "intensity max"); NCPCA's fixed basis as the loadings item whose rows
are the recorded numbers; MapFunc's equation as a *Custom equation* holding
the substituted expression (the gallery template and its parameter table are
not in the recording). RadialProf's 3-D Z extent and centre Z follow the
viewer's current Z slab, as always, not the recording.

⚠ When a dialog cannot restore all of what was recorded — most often a
region that has since been deleted, or a fixed basis whose loadings item is
gone — it says so in an amber line: *"Not fully restored: the recorded
region is not on this item …"*, naming the item and quoting the recorded
text. Its form then holds what it could take, not the settings that made
the result, and **Apply — update tree asks first** — *Apply — new item* /
*Overwrite* / *Cancel* — because overwriting a stored analysis with settings
it never had is not something to do silently. A *Paste* that cannot be taken
whole says *"Pasted, but not all of it: …"* instead — nothing was opened and,
in compute mode, there is nothing to overwrite. (Until v0.2.88 it did exactly that, on
every dialog, on every route but Alt+double-click: measured on an RT result,
one click turned two lifetimes and two FIRs into one lifetime and none. And
until v0.2.89 a re-opened region-restricted analysis — GatedInt on one ROI,
say — came back restored in every control *but the region*, under the green
line: the refresh that follows a re-open reset the region list to "Whole
image". Same-item refreshes now keep the region, and the axis and basis
choices, that a restore or the user just set.)

**Carrying a set-up to another item: Copy / Paste parameters.** Every
operator and analyser dialog has **Copy parameters** and **Paste parameters**
in its action row. Copy puts the operation and its current parameters on the
system clipboard as plain JSON; Paste fills the dialog from it. Paste is
enabled only while the clipboard holds a parameter set **for that
operation** — RT's parameters cannot land in Bin — and says so in the green
line when it has filled the form. The same clipboard text is what the Batch
Process dialog's *Paste step* reads and the Pipeline node editor's *Copy
parameters* writes, so a set-up that worked on one item moves to another
dialog or a batch step by Copy / Paste, and a node's set-up to either (a node
takes no paste). Set an analysis up once by hand, copy it,
paste it onto the next item.

**Your own parameter sets: Sets.** Beside Paste parameters, every operator
and analyser dialog has **Sets** (increment 144): *Save these parameters
as…* keeps the dialog's parameters under a name you give, the saved sets of
that operation are listed below it (each with its one-line summary as the
tooltip) and a click loads one into the dialog — through the same restore as
Paste, so the green line says *Parameter set "…" loaded* (or the amber one
what could not be restored on this item) — and *Delete a set* removes one.
They are your sets, not defaults: FIMAS ships none (Kai's ruling of
2026-10-25 on event detection — the parameters express any shape; the user
saves his own). They are kept in one readable file, `fimas_param_sets.json`
in FIMAS's app data folder (the tooltip names it), which can be copied to
another machine. A set is the analysis, not this session's items: the
parameters that name a region (`rois`, a `…_roi`) or an item (`guide_item`, a
`…_item`, `item_ids`) are left out when it is saved (the green line says
which; a NAME, such as Align's reference item's, is kept — it is how a batch
names an item), what the dialog left at its default is saved with its value
(the region read as pixels, every channel), and a set loaded is laid over the
dialog's own parameters, so the region and the guide you chose there stay —
with the guide's own settings (its offset, window, channel: a set saved
without a guide does not reset them) and the way the region is read (a set
saved over the whole image does not turn a region read as ONE trace into
pixels; one saved with a region restores how that region was read). Saving
under a name already used asks first.

**Help, in the dialog.** Every operator and analyser dialog has a **?**
button (or press **F1**) first in its action row: the operation's full help —
what it does, every parameter, and the measurements behind each default —
opens in a small window of its own beside the dialog (a callout: it stays
while you work, moves and resizes as any window, and closes with its ×, Esc,
or the ? again), headed with the operation's **name and version** — each
operator and analyser carries its own, and the dialog's title bar shows it too
(*… · v2.1.0*). **Copy** on the callout puts the name, the version, the
application's version and the whole help on the clipboard as text, ready to
paste into a report. It is the same text the batch processor and the pipeline
editor show for a step, so nothing is documented in only one place. Once
open, the next dialog opens with it too until you close it. Dialogs with a
picture of their own (the event finders draw the template bank and the
scale-space they will sweep, and the selected event's trace) put a note on
how to read it in front.

**Undoing in-place edits.** Right-click the item → **Undo last edit** to
revert its most recent in-place change, or open **Undo more…** to step
further back. Edits form a chain — each is applied on top of the one before —
so undoing an earlier edit also undoes everything done after it; each menu
entry says how many edits that is (e.g. "Undo last 2 edits (back through
Flip)"). You cannot undo a middle edit while keeping a later one. Edits that
discard data (a non-wrapping shift) cannot be undone; a multi-step undo stops
there and tells you. Undoing marks anything derived from the item stale —
refresh those as above. The step that made an item — a reversible step's new
item (`<name>_flip`, `_shift`, `_rot90`, `_permute`) — is its making, not an
edit of it, so Undo does not offer it: to take that step back, delete the new
item; the item it was made from is unchanged *(0.9.123; Kai, 2026-11-27:
"Undo stops at its step" — until 0.9.122 Undo turned the new item back into
its parent's data under the new name)*. The edit record lives with the session
in memory; it is not saved to disk, but a session remembers that an item was
edited in place, so saving it again (lean or not) keeps its data.

**Out-of-date (stale) items.** Editing an item in place (e.g. flipping it)
marks everything derived from it with **⚠ stale** at the front of its name in
the data tree. Right-click the stale item → **Refresh (re-run from parent)**
to re-derive it in place: the item keeps its name, ROIs and position in the
tree, and any stale items below it are refreshed too. Items produced by a
multi-output operation (e.g. Split) are refreshed together: the operation
re-runs and replaces each of its outputs in place, as long as it still gives as
many outputs (otherwise the refresh says why and changes nothing). A session
keeps the mark: a stale item is saved with its data, lean save or not, and
opens stale, so what was out of date when you saved still says so *(0.9.123;
Kai, 2026-11-27 — until 0.9.122 it opened unmarked, and a lean save
recalculated it as the session opened)*. A new item made from an out-of-date
item is out of date too, whichever operation made it *(0.9.124; Kai,
2026-11-27 — an analyser's result of one used to start current)*.

**A calibration passes down** *(0.9.132; Kai, 2026-11-30: "if dx, dy changes in the parent image, the
gated image should change accordingly. This doesn't apply operation and analysis that transforms such as phasor")*.
Change an item's pixel size, frame time or decay bin width — in the Metadata, with *Edit parameters*, or by Undo of
such an edit — and what was made from it is treated by what it is:

- its **view items** (a Flip, Shift, Rotate90 or Permute of it, and of those) are made again at once and have the new
  axes;
- an item an operation made that **keeps the axis and holds no number that used its step** — its values and its
  parameters are pixels, frames or bins — takes the new step on that axis, nothing recomputed, and stays up to date:
  Crop, Bin, Split, Colour composite, Colour space and Mapping function on every axis; Gated intensity, Intensity and
  Adaptive bin on x, y, z and frames; Filter on an axis whose width is in pixels, frames or bins; Shading on x, y, z
  with its scale in pixels; Detrend on x, y, z. What was made from such an item is treated the same way in turn, at
  any depth: a crop of a crop sits where the same two crops put it on the edited item, and Undo returns it exactly
  *(0.9.134 — in 0.9.132 and 0.9.133 an item two or more steps below, under a crop or a split, took a wrong origin)*
  — but for the last digits below a Split along the edited axis, and of a decay bin width, which is edited in ps.
  The regions drawn on these items, and on the edited item itself, stay on their pixels *(0.9.134)*, and so do the
  regions **recorded in a step** made from them — the regions an Extract, an event step or a restricted analysis
  was run with. An **event step** (Event Extract, the event review and search) places a recorded region on the item
  it reads by the region's anchor, so its next run reads the pixels it was made with *(0.9.139; until then, on other
  pixels after a pixel-size edit and a Refresh)*; the other steps read a recorded region's pixels as they were
  recorded and never depended on this *(the review of 162he-e, M-2: 0.9.139 said they did)*. A recorded region
  **names the item it lies on** — its anchor belongs to that item's axes and follows that item alone *(0.9.141;
  Kai, 2026-12-05. In 0.9.139 and 0.9.140 it was found again each time by its numbers, and below an item that had
  gone out of date, with a Bin under it and an edit of the pixel size by the Bin's own factor, it was taken for the
  Bin's and re-stamped twice: Event Extract then read other pixels, and Undo did not return them. A session saved by
  those two versions after such an edit and Refresh keeps the wrong anchor: run the step again from its dialog)*.
  A step recorded before 0.9.141 has its regions named at the first edit or Refresh that reaches it, before anything
  below the edited item moves *(0.9.142: 0.9.141 named it in the middle of the edit, and with a view below a Bin
  could name the Bin)*; a region whose item cannot be told - drawn on another grid, or with no anchor - is left as it
  is and follows nothing;
- **everything else goes out of date (⚠)**, as all of it did until 0.9.131, and is re-derived when you refresh it:
  Phasor and the fit maps (Exp Fit, RT, NC-PCA), every analysis that reports a length, a rate or a time, Arithmetic,
  anything made from two items or from a trial set, an item edited in place since its step, a Filter or Shading whose
  width is in µm, and — because their note states the value — a gated image when the decay bin width changes (its
  note gives each gate's window in ns) and a Detrend when the frame time changes (its note gives the time scale in
  seconds) *(0.9.134; Kai, 2026-12-01 — in 0.9.132 a gated image with both gates in bins, and a Detrend with no length
  in seconds, were kept and went on stating the old ns / s)*. An Intensity image is as it was. When such an item
  is refreshed it has the new axes, and the regions drawn on it keep their pixels *(0.9.139; until then they kept
  the old axes and were read by position — a rectangle at x 1–3 on 0–2, a mask not at all)*.

The Output panel says how many items took the calibration and how many went out of date. A change of the repetition
rate, a step set from or to zero, the pixel size of a localisation table *(0.9.134: its edit used to leave everything
below up to date)* and a SetParams step in a batch put everything below out of date, as before.

**Records repaired when a session opens** *(0.9.137; Kai, 2026-12-01)*. The pixel sizes, frame time and decay bin
width in an item's Metadata rows are a copy of its axes' steps. Until 0.9.136 an image binned along its decay or
along frames kept the unbinned bin width or frame time in that copy (its axes, pictures and traces were right), and
some analysers read the copy. When you open a session or the autosave is restored, FIMAS sets every copy that is
not its axis' step to it — a pixel size too, whatever left it there — and tells you: one line per item in the
Output log, with both values, and a message box that lists them; **each such item's note keeps the line**
*(0.9.140)*, so a saved session says what was set and from what. A result made from such an item by an analyser
that read the copy, in a version that still did, was computed on the old value: it is marked out of date (⚠) with
everything made from it — Refresh makes it again. The analysers, and the version of each that reads the axis: for
the decay bin width Phasor 1.12.3, NTC 2.2.1, NC-PCA 3.2.1, **RT 3.26.0, RT_phasor 1.7.0, ExpFit 2.1.0**
*(these three named since 0.9.140; 0.9.137 left their earlier results shown as up to date)*; for the frame time
PSDiffusion 2.5.4 and PSDiffusion2D 4.12.1. Results made since are left as they are. The box counts the results
computed on the old value and, apart, the items it marked. The repair is in memory: save the session to keep it,
or the box comes again. In a **lean** session a derived item is a recipe until it is made again, as the session
finishes loading: its record is judged then, and the box comes then *(0.9.140; until then such an item's results
were never marked)*. A frame time of 0 ("not known") beside a frame axis, a frame time recorded on a single image,
and a localisation table's pixel size are not touched. An item imported from a `.fimas` file is not repaired at
import; the analysers read its axis all the same.

**What the calibration rows show, and what an edit of them does** *(0.9.140)*. The Metadata panel's `dX_um`,
`dY_um`, `dZ_um`, `dt_ps` and `dT_ms` and the Edit-parameters dialog show the **axis'** step where the item has the
axis — what an edit sets — not the recorded copy *(they showed the copy: 97.66 ps on an image binned by an earlier
version whose axis has 390.6)*. Undo returns the value the axis had *(it returned the copy, and so wrote a stale one
onto the axis)*. An edit that sets a value the axis already has, on an item whose copy was **stale** - off the axis
by more than a millionth, as the opening repair judges it - is taken: the copy comes to the axis and everything made
from the item goes out of date, since nothing can tell which result was computed on the copy. A copy off by less (a
FIMAS TIFF read back by 0.9.140 recorded its pixel 4e-8 off the axis) only catches up: nothing goes out of date
*(0.9.142; 0.9.140 put everything below out of date)*. **`dZ_um` is 1 for data with no z axis** *(Kai, 2026-12-03)*:
an image or photon item with no z shows 1, not editable, and an operation that drops z records 1 whatever its
input's z step was. An item made by an earlier version that still holds its input's z step comes to 1 at its first
edit of any value *(0.9.142; until then only at an edit of a pixel size, a frame time or a decay width)* - nothing
made from it goes out of date for that. A localisation table's `dZ_um` is its calibration and is edited as before.

**The repair of a record, in a lean session** *(0.9.142)*. A result held as a recipe is made again by the operation
as it is now: when the item above it is made again and its saved record is repaired, the box no longer names that
result as computed on the old value. The line the repair writes in an item's note names the item, and is written
once. An item made again after you edited something above it (a frame time set while it was still a recipe) takes
its axes' values and says nothing: the change was your edit's, not a stale record's.

---

## Exporting: which file reloads exactly, and which is a picture

A `.tif` written by FIMAS can be either a **figure** or **data**, and they are
not interchangeable. The panel's export button and `File ▸ Export As` say which
is which; this section says what you get.

| Export | What it holds | Reloads into FIMAS? |
|---|---|---|
| **PNG / TIFF figure** | The panel as rendered — colormap and display range baked in, 8-bit RGB | No. Pixel values are **colours**, not measurements |
| **TIFF data** | The array at its own bit depth, unscaled; photon data as an image of its photons (channels summed) | Yes, exactly (photon data: as that image) |
| **ASCII / CSV data** | The array as text, plus a geometry header; photon data as one intensity image (frames, decay bins and channels summed); point data as its rows, at 9 significant digits | Yes, exactly (photon data: as that image; point data: a 64-bit time column comes back rounded to 9 digits) |
| **`.fimas`** | The items, with their metadata, notes and ROIs (photons and points as they are) | Yes, the values exactly (an integral F32 result reloads as U16/U32: see the caveat below) — but not their ancestry: a session (`.fimas_session`) or a subtree (*Export As ▸ FIMAS Subtree*, `.fimas_subtree`) keeps the operation graph |

**Copy to the clipboard instead** (0.2.189; Kai, 2026-10-17: "export to
clipboard for traces and 2D images. this is useful for quick copy/paste to
external programmes without having to go through the tedious steps of file
export and delete them afterwards"). Beside the export button of the image
column and of every trace panel is a **copy** button: *Copy values* puts the
numbers on the clipboard as tab-separated text — for the image, the plane shown
at full precision, one line per image row from the top (Excel, Origin or MATLAB
paste it as a matrix); for a trace, the curves shown as columns, x first, under
a header row of their names (x by the plot's axis label) — and *Copy picture*
the panel as displayed, colormap and display range baked in (a slide, a
document). No file is written.

**A data TIFF often looks black in a plain viewer, and the file is fine.**
Windows Photos and most simple viewers assume a 16-bit image fills 0–65535.
Microscopy counts rarely do: a stack whose brightest pixel is 29 is drawn as a
black rectangle by that assumption. The export writes ImageJ's own `min=` /
`max=` keys so ImageJ opens it showing the data, but a viewer that ignores them
will still draw it dark. If you want a file that looks right anywhere, export
the **figure**; if you want the numbers, export the **data**. FIMAS does not
offer a rescaled data TIFF — a linear stretch to fill the range would make the
file open nicely at the cost of the values no longer being counts, and both the
scale factor and the clipped tails are unrecoverable.

**What a data TIFF carries.** A real ImageJ hyperstack: XYCZT page order, an
`ImageJ=` description with channels / slices / frames / unit / spacing /
finterval, and the item's **native** bit depth — a U16 stack stays U16, opens
anywhere, and is half the size of a float copy. FIMAS's own geometry rides along
as `fimas_*` keys in the same description, which ImageJ ignores, so the file is
both a valid hyperstack and an exact FIMAS round trip. Pixel size is written as
`RESOLUTIONUNIT=NONE` with `unit=micron`, which is ImageJ's convention.

**What an ASCII/CSV export carries.** One 2-D block per outer slice, rows = Y,
columns = X, blocks separated by a blank line. The `#` header carries the item
name, the `nx=…nc=` shape, the calibration, and a `fimas_axes:` line giving
role, size, origin, step and unit per axis at 17 significant digits — enough to
rebuild the geometry exactly rather than approximately.

**Saving, exporting and the autosave (0.2.116).** The session autosaves in the
background every few minutes. A save, open, export or import of an HDF5 file
(`.fimas_session`, `.fimas`, `.fimas_subtree`, a `.mes` / `.mesc` load) now
waits for a running autosave to stop and keeps the next one from starting
until it is done — taken *after* the file dialog, not before it. Before this,
a Save dialog left open across an autosave tick let the two run at once, and
HDF5, which is not thread-safe, brought the viewer down with the session file
half-written (measured: 2026-09-23, an hour's walk-through lost).

⚠ **Round-trip caveat: F32 → U16/U32 narrowing on write** (`.fimas`, sessions).
An F32 *result* whose values happen to be integral and not negative reloads as
U16 (U32 above 65 535); a TIFF or text export keeps F32. This is deliberate — it halves the
file (35.7 MB vs 71.3 MB on a real `.mesc` item) — but it means the dtype you
get back is not always the dtype you exported. Values are unchanged.

---

## Operator manuals

Each operator has its own manual in [`docs/manual/`](manual/). **Every
registered operator now has one** — the pages below are grouped by what you
reach for them to do.

### Analysers

| Operator | What it does |
| --- | --- |
| [Phasor](manual/FIMAS_Manual_Phasor.md) | Model-free FLIM lifetime via the phasor transform, with bidirectional image ↔ phasor ROI linking. |
| [Exponential fit (ExpFit)](manual/FIMAS_Manual_ExpFit.md) | Multi-exponential lifetime fit of FLIM decays (tail / reconvolution). |
| [Gated intensity (GatedInt)](manual/FIMAS_Manual_GatedInt.md) | Ratio of two TCSPC gates — a fast lifetime-contrast proxy. |
| [ΔF/F₀, ΔG/R and ΔR/R₀ (dF_R)](manual/FIMAS_Manual_dF_R.md) | Functional imaging: the change from the resting level per pixel (a movie) and per region (traces) — ΔF/F₀, ΔG/R over a reference dye, ΔR/R₀ of a channel ratio; a robust F₀, backgrounds, and a z of the peak calibrated for the movie's length. |
| [Stimulus-locked activity map (PixelStimLogic)](manual/FIMAS_Manual_PixelStimLogic.md) | Per-pixel response to each epoch of a known stimulus protocol against the pixel's own baseline and noise; the response flags, their bit code and a logic expression as masks. |
| [Normalised Total Count (NTC)](manual/FIMAS_Manual_NTC.md) | Normalised photon-count metric for FLIM. |
| [Linear fit (LinFit)](manual/FIMAS_Manual_LinFit.md) | Per-pixel straight-line fit (slope / intercept) over a chosen axis. |
| [Mapping function (MapFunc)](manual/FIMAS_Manual_MapFunc.md) | Apply a calibration / arithmetic function to produce a mapped image. |
| [Image entropy (ImEntropy)](manual/FIMAS_Manual_ImEntropy.md) | Shannon entropy within the frame (a texture / heterogeneity map, or one value per region) and across time (each pixel over the frames), in units of the noise: its excess over a uniform region of the same brightness, 0 for pure noise at any count level. |
| [Colour space (ColourSpace)](manual/FIMAS_Manual_ColourSpace.md) | Where the pixels of a colour (RGB) image sit in the CIE colour space: per-pixel chromaticity (x, y), luminance, u′v′, hue and distance from white, with the summary of the pixels used. The reading side of Colour Composite — for a composite made in the `cie` space a pixel's chromaticity is its mixture of the channels' colours. Its dialog shows the cloud on the chromaticity diagram and links it to the image both ways: an image ROI is marked on the diagram, a region drawn on the diagram tints its pixels and becomes an ROI. |
| [Reconstruction of a tubular structure (Reconstruct)](manual/FIMAS_Manual_Reconstruct.md) | A vessel network or a cell's processes, in an image or a z stack, into its centreline tree with the radius along every branch — a mask, the marching front from a root (the centre runs fastest, Frangi's tubeness helping), the minimal paths back into a tree, spurs pruned; the branch every voxel belongs to (with the branches as polyline ROIs), the centreline points, and one row per branch (length, chord, tortuosity, radii, volume, surface, order, parent; loops as touching pairs). |
| [Segmentation into objects (Segment)](manual/FIMAS_Manual_Segment.md) | An image into labelled objects, each measured — a mask (smoothed, thresholded by Otsu / a level / the noise floor), tidied (holes, an opening, size gates), touching objects parted by the watershed of the distance transform; per frame, per plane or the stack as one volume; the labels image and one row per object (centroid, area or volume, perimeter or surface, intensity, bounding box, principal axes): area, volume, cell count — the morphology family's foundation. |
| [Spines and boutons along a neurite (SpineBouton)](manual/FIMAS_Manual_SpineBouton.md) | A dendrite or axon traced as Reconstruct traces it, and along the tree the spines — connected pieces of the mask beyond the shaft, each with its length, head and neck radius, volume and where it hangs — and the boutons — swellings, peaks of the radius profile along a branch, each with its radius, the shaft's, the spacing; the counts and densities per µm of shaft; one row per spine, one per bouton, the spines on the labels, a circle at each. |
| [Peak detection (PeakDetect)](manual/FIMAS_Manual_PeakDetect.md) | Peaks by prominence against a robust noise estimate — along time per element (electrophysiology and ΔF/F traces, movies pixel by pixel) or as features in space (spots in an image, blobs in a volume, events in an XYT movie, each with a sub-pixel centre and a size) — as the event table (the one every detector writes); the maps through BinToGrid. |
| [Peak fit (GaussFit)](manual/FIMAS_Manual_GaussFit.md) | 1-D peak fit along an axis: Gaussian, or a bead / shell / slab sized through the PSF (diameter), or K peaks for spectra and histograms. |
| [Radial profile (RadialProf)](manual/FIMAS_Manual_RadialProf.md) | Azimuthally-averaged radial (or 3-D spherical) intensity profile. |
| [Line profile (LineProfile)](manual/FIMAS_Manual_LineProfile.md) | Intensity profile along a drawn line, live. |
| [Event finder (Eventfinder)](manual/FIMAS_Manual_Eventfinder.md) | Detect transient events in a trace, a line scan or per pixel: a scaled-template sweep with a moving baseline, a t-statistic criterion and a null control (p_false), or the 1.1.0 threshold detector — both writing the one event table (onset, peak, amplitude, F0, height, area, duration, interval, …); the maps through BinToGrid. Overlapping events (a train's pulses, a close pair) fitted as a sum (on by default), a weak train's sub-threshold pulses kept in the fit (`overlap_keep`); a region to search in; a stimulus guide (an electrophysiology / trigger trace or an event table) labelling each row with its stimulus and latency, counting the stimuli with and without a response, proposing each stimulus to the fit as an onset (on by default), and — as an option, off by default — a lower criterion at a stimulus; each row records the bar it reached. The dialog draws the template bank live, each found event's trace, and the whole recording at its pixel with every detection shaded. |
| [2-D event finder (Eventfinder2D)](manual/FIMAS_Manual_Eventfinder2D.md) | Detect release events in a movie: the same template sweep over a Gaussian scale-space, or the 1.1.0 XYT neighbourhood-coherence detector — both writing the one event table, one row per event with its position, width, peak time and interval per site. A stimulated train's pulses and a spontaneous close pair are separate rows (`overlapping`, on by default), a weak train its pulses rather than one long event (`overlap_keep`); a region keeps the noisy background out; a stimulus guide (an electrophysiology / trigger trace or an event table, per trial) labels each row with its stimulus and latency, counts the stimuli with and without a response, and can propose the stimuli to the fit or lower the criterion at a stimulus (options, off by default); each row records the bar it reached. The dialog draws the bank and the scale-space live, and the whole recording at the selected event's pixel with every detection shaded. |
| [Event review (EventReview)](manual/FIMAS_Manual_EventReview.md) | The review of an event table by hand: accept or reject rows, move an onset or an end, redraw a footprint, merge rows into one event, split one, add an event drawn with a time window — the edits are the step's parameters (recorded, replayable in a batch), the result a new table with a `review` column; a rejected row stays, flagged, and the readers of event tables skip it; a row touched is measured again on the data as Extract Events reads it. |
| [Event extraction (EventExtract)](manual/FIMAS_Manual_EventExtract.md) | Every event of any event table (Eventfinder, Eventfinder2D, PeakDetect; a movie, a line scan or a single trace), or of every trial of a set of them, read on its data: the mean over its footprint (its own, a disc or your regions) minus an optional background, in the window [onset − pre, peak + post] in ms, F0 the pre window, dF and dF/F0, dG/R with a reference channel, the measured kinetics and the rise–decay fit, the localisation as columns (never a filter). One table of the events' properties and one of their traces in long format, for a CSV each. |
| [Point-source localisation (PSLocalisation)](manual/FIMAS_Manual_PSLocalisation.md) | Sub-pixel localisation of point sources (Gaussian fit): on an event table, every event in its own window with its time course, checked one by one in 2-D, 1-D and against the whole recording, the review's ticks written into the table (`confirmed`, what PSDiffusion2D fits), the confirmed ones saved as items or exported to CSV; on a movie, stimulus-locked intervals. |
| [Cluster localisations (LocCluster)](manual/FIMAS_Manual_LocCluster.md) | *A placeholder (0.1.0) for the LOCSUPRES work.* Clusters in a localisation table (DBSCAN, or the MATLAB tool's median linkage for validation), one molecule's blinks merged first if asked; the table with a `cluster` column and one row per cluster — centroid, counts, size, times, the nearest cluster of another channel. |
| [Event items (EventItems)](manual/FIMAS_Manual_EventItems.md) | Save each confirmed event of an event table as its own item under that table: its time course and fit, every property in its metadata. |
| [Event statistics (EventStats)](manual/FIMAS_Manual_EventItems.md#eventstats) | On a set of event items (any grouping, any trials): a table of their properties and the onset-aligned average. |
| [Point-source diffusion (PSDiffusion)](manual/FIMAS_Manual_PSDiffusion.md) | Diffusion coefficient from a spreading point-source line scan; multi-trial pooling. |
| [Point-source diffusion 2-D (PS Diffusion 2-D)](manual/FIMAS_Manual_PSDiffusion2D.md) | In-plane diffusion **tensor** from a frame scan of a point source; on an event table, the transmitter's D from every confirmed release (spiral or raster; each trial on its own), with each event's own amount checked and the flagged ones named, and each pixel's baseline read from its quiet frames (a bleach followed; the window widened for dense trains) and fitted with the rest; a `quality` column (bits, with the numbers behind them, the fit's χ² read against the χ² a perfect model gives on the data) to select results by afterwards — nothing stops or is dropped; stimulated trains (to 150 Hz) fitted as one, with one Q per pulse, and a kymograph per event. |
| [Diffusion map (DiffusionMap)](manual/FIMAS_Manual_DiffusionMap.md) | The local diffusion **tensor** and diffusive **flux** of a movie as a map over (X, Y, T) for the vector-field display — where the medium is directional and where the population is going; scale-space derivatives and a noise-corrected regression of the diffusion equation; the region-pooled tensor per frame; the arrows are drawn by the [vector-field layer](manual/FIMAS_Manual_VectorLayer.md) in the dialog and the main viewer. |
| [Flux / flow map (FluxMap)](manual/FIMAS_Manual_FluxMap.md) | The velocity of a **moving pattern** (advection): **front** — a wave's arrival map (Ca²⁺ waves, spreading depolarisation), onsets grouped into waves, v = ∇T/\|∇T\|² from a local plane, the source and collisions flagged, one row per wave; **flow** — per-frame optical flow for moving structures (normal flow, warping, a gradient-SNR mask). Arrows by the [vector-field layer](manual/FIMAS_Manual_VectorLayer.md). Not diffusion (DiffusionMap). |
| [FRAP (FRAP)](manual/FIMAS_Manual_FRAP.md) | Fluorescence recovery after photobleaching on the model library: the spatiotemporal fit of a spot / disk / strip / rect bleach propagated by diffusion (isotropic or the tensor) with the immobile fraction, the fade and binding kon*/koff — D ± SE, τ_D, t½, the model and residual movies, the recovery curve; or the classic recovery-curve equations (Axelrod, Soumpasis, the strip, Sprague); the covered bleach interval, a pre item, ROI roles (bleach / background / reference), the regime in words. |
| [Indicator transients at known AP times (YTfit)](manual/FIMAS_Manual_YTfit.md) | Per element and per AP the peak and baseline windows, the concentration at the peak from the indicator equation (Frest measured; X0 a scalar or a FLIM map; Kd or koff/kon; Hill n), the rise / decay kinetics where determined, z and SEs; a summary over the train and a per-AP item. Any single-wavelength sensor, any structure. |
| [Time-resolved anisotropy (RT, RT_phasor)](manual/FIMAS_Manual_RT.md) | Time-resolved fluorescence anisotropy: RT fits r(t); RT_phasor is the closed-form phasor solve, with no optimiser. |
| [Noise-corrected PCA (NCPCA)](manual/FIMAS_Manual_NCPCA.md) | Noise-corrected principal-component analysis of FLIM decays. |

### Geometric operators

These rearrange pixels without computing anything new. Most are instant
("lazy") — no data is copied until you export or run an analysis — and work on
both nD and SPC data (SPC is never expanded).

| Operator | What it does |
| --- | --- |
| [Flip](manual/FIMAS_Manual_Flip.md) | Mirror along any combination of axes. |
| [Shift](manual/FIMAS_Manual_Shift.md) | Translate along axes (wrapping or discarding). |
| [Permute (rearrange dimensions)](manual/FIMAS_Manual_Permute.md) | Reorder / swap axes. |
| [Rotate 90°](manual/FIMAS_Manual_Rotate90.md) | Rotate the image in 90° steps. |
| [Crop](manual/FIMAS_Manual_Crop.md) | Cut to a sub-region / sub-range. |

### Point-data (scatter) operators

Point data — localisations, phasor and parameter clouds — stays point data;
binning to an image is always an explicit step, never something an import or a
processing step does behind your back.

| Operator | What it does |
| --- | --- |
| [Photons → Points (SpcToScatter)](manual/FIMAS_Manual_SpcToScatter.md) | Convert a photon list into a point table, losslessly; optionally with true measured galvo positions from a recorded ScanMap. |
| [Bin to grid (BinToGrid)](manual/FIMAS_Manual_BinToGrid.md) | Histogram a scatter table into an image: count, weight-sum, mean / min / max of a column, per-axis grid control, the source's grid size for sparse tables (nearest pixel on it). |
| [Coordinate System (CoordConvert)](manual/FIMAS_Manual_CoordConvert.md) | Rewrite a cloud's spatial columns polar ↔ cartesian about a chosen pole, carrying every other column through. |

### Files and items — batch steps

No menu entry: interactively these are the import dialog, the tree's rename and
delete, and File ▸ Export As. In a **pipeline** they are ordinary steps — the
ones a batch usually starts and ends with. All six are kind-independent and
share one selector (regex / indices / index_range / invert).

| Step | What it does |
| --- | --- |
| [Import Items](manual/FIMAS_Manual_ItemSteps.md#import-items) | Load files or a filtered folder into the lane; a batch never prompts, so loader choices are set in `import_options`. |
| [Select Items](manual/FIMAS_Manual_ItemSteps.md#select-items--delete-items) | Keep only the matching items (with their descendants dropped). |
| [Delete Items](manual/FIMAS_Manual_ItemSteps.md#select-items--delete-items) | Drop the matching items — the complement of Select. |
| [Make Trial Set · Edit Trial Set · Trial Stats](manual/FIMAS_Manual_TrialSets.md) | Group repeated trials — kept as separate items — into a trial set with persistent trial numbers; exclude / include / remove trials — by number or by a rule on their results (e.g. PSDiffusion2D's quality) — renumber; apply any operation through the set; mean / SEM / SD / median / n across trials. |
| [Rename Items](manual/FIMAS_Manual_ItemSteps.md#rename-items) | Template (`{name}` `{i}` `{i0}` `{pos}`) or regex find/replace. |
| [Set Parameters](manual/FIMAS_Manual_ItemSteps.md#set-parameters) | Write dX/dY/dZ/dt/dT, rep rate, note and value labels; calibration edits mark derived items stale (in the viewer a calibration passes down first, 0.9.132). |
| [Export Items](manual/FIMAS_Manual_ItemSteps.md#export-items) | Write the lane as fimas / tiff / ascii / csv; point data exports as a table, and TIFF states why it cannot. |

### Event analysers (photon streams)

These read the photon **event list** directly — one pass over the arrival
times, never a densified grid. SPC data only; run **Intensity** or **Bin** first
if you need an image. Every time axis is on the file's own macro clock when it
records one (else acquisition time / the photons' span, else ticks); every
result says what it did in its note and carries its numbers in its metadata
under `root|result|<operator>|…`; each has a Help page (the pane's ?, or F1 in its dialog). Every one takes a
**stretch of the recording** (`time_range_s` / `time_range_ticks`, counted from
the first photon) and, on a scanned image, a **region** (*Restrict to selected
ROI* in the dialog: the photons recorded inside it) — the result is exactly
the one those photons alone give. An analyser that gives no result says why,
in the dialog.

To look at several of them at once on the same photons — the stream's
intensity trace with a gate under it, a region, six panes — use the **Event
Analyser workspace** (*Analyser → Event Analyser (photon stream)…*); each
analyser's own dialog has the same gate, Calculate and Apply. Both are
described in [the Event Analyser workspace and dialog](manual/FIMAS_Manual_EventAnalyser.md).

| Operator | What it does |
| --- | --- |
| [MCS](manual/FIMAS_Manual_MCS.md) | The trace of counts per bin I(t) — stability, bleaching, blinking; where to read off the time range for the other event analysers. The note says what fraction of a bin the last one covers. |
| [MCS-TA](manual/FIMAS_Manual_MCS_TA.md) | Trigger-accumulated scaler: counts vs time since each sweep start, summed over sweeps. Live monitor pane. |
| [FCS](manual/FIMAS_Manual_FCS.md) | Autocorrelation g(τ) — diffusion time, molecule number, triplet and blinking; with `fit_model` the diffusion fit too (N, τ_D, D from the beam waist), the model drawn over the curve. Measured on simulated diffusion: N and τ_D within a few % of the truth. |
| [FCCS](manual/FIMAS_Manual_FCCS.md) | Cross-correlation between two detectors — co-diffusion / binding; or one signal on two detectors without their afterpulsing. |
| [G2Corr](manual/FIMAS_Manual_G2Corr.md) | Photon antibunching on pulsed TCSPC data: the coincidence histogram of two detectors and g2(0) with its counting error — below 0.5, a single emitter. Refuses a file whose macro time does not count laser pulses. |
| [FLCS](manual/FIMAS_Manual_FLCS.md) | Lifetime-filtered FCS: the correlation without the flat background (afterpulsing), or one curve per species from their decay patterns, with each species' share of the photons. |
| [PCH](manual/FIMAS_Manual_PCH.md) | Photon counting histogram P(k) over complete windows + the cumulants' apparent brightness and number (blank when there is no excess over Poisson). |
| [FIDA](manual/FIMAS_Manual_FIDA.md) | Fits P(k) with one species in a box focus: the apparent number and brightness with their standard errors; says when the fit did not converge or does not determine them. |
| [FLID](manual/FIMAS_Manual_FLID.md) | 2-D map of windows by photon count and mean arrival time — resolves photophysical states without a model. |
| [CountStats](manual/FIMAS_Manual_CountStats.md) | Mean, variance, Mandel Q and Fano of the counts per window over a sweep of bin times (complete windows only, with their number) — model-free photon statistics: Q = 0 for a steady stream. |
| [EventInterval](manual/FIMAS_Manual_EventInterval.md) | The histogram of the gaps between photons (whole-tick bins) with the mean interval, rate and CV — an exponential and CV 1 for a steady stream. |
| [DecayStats](manual/FIMAS_Manual_DecayStats.md) | The stream's decay histogram with its peak, mean arrival time (from the peak: about the lifetime) and SD. |
| [BurstSearch](manual/FIMAS_Manual_BurstSearch.md) | Single-molecule burst detection → a table of per-burst observables. The automatic threshold is what a steady stream of the same rate would not give (no false bursts on one). |
| [RICS](manual/FIMAS_Manual_RICS.md) | D and the number of **mobile** molecules at steady state from the raster scan's spatial correlations (the pixel and line clocks turn one frame into µs–ms lags); each channel and Z plane, a region, a moving-average detrend, the G∞ offset in the fit, the timing from the photons or the metainfo (an estimate flagged). Not for transients or a non-fluorescent diffusant (PSDiffusion2D). Unlike the rest of this table it takes images and point tables as well as photon data, and it is in *Analyser ▸ Diffusion / transport*, not the workspace. |

### Processing operators

Detrend is in *Analyser ▸ Functional: calcium, stimulus, events* and
BarycentricMap in *Analyser ▸ FLIM / TCSPC: lifetime, decay*; the rest of this
table is in the Operator menu.

| Operator | What it does |
| --- | --- |
| [Bin](manual/FIMAS_Manual_Bin.md) | Fixed-factor downsampling on any combination of axes; SPC binned event-natively. |
| [AdaptiveBin](manual/FIMAS_Manual_AdaptiveBin.md) | Data-driven binning — each element grows its own box until it has enough signal. |
| [Intensity](manual/FIMAS_Manual_Intensity.md) | FLIM → intensity image: the decay axis summed away, an image item with no decay axis (not Bin over t, which leaves a one-bin decay axis). Operator ▸ *Resample / combine*. |
| [Filter](manual/FIMAS_Manual_Filter.md) | The common filters, per axis: a Gaussian, a mean, an unsharp mask or a difference of Gaussians along any of x, y, z, T and the decay, a median or a top-hat (the background out) over their box — square or a disc — an FFT low-pass / high-pass / band-pass / notch, or the FFT over x–y with regions of the spectrum kept or taken out — widths in px / µm, frames / seconds. Operator ▸ *Filtering / illumination*. |
| [Shading](manual/FIMAS_Manual_Shading.md) | Evens the illumination: the field over x–y (a polynomial surface under the cells, or the block medians of the time mean interpolated) and along z (a plane profile, the brightest plane kept) divided out above the black level, or subtracted; photons thinned. Operator ▸ *Filtering / illumination*. |
| [Detrend](manual/FIMAS_Manual_Detrend.md) | Takes the known artefacts out of a movie: glitches (flagged by default), bleach / drift, heartbeat / breathing rhythms (analysed by default, removed when asked); per pixel, neighbourhood, region or plane. |
| [Arithmetic](manual/FIMAS_Manual_Arithmetic.md) | Per-voxel expressions — channel ratios, RGB→grey, baseline subtraction. |
| [Colour Composite (ColourComposite)](manual/FIMAS_Manual_ColourComposite.md) | Collapse one dimension's planes into a colour image. Each channel is a point in the CIE chromaticity diagram and a pixel is the weighted centroid — barycentric, and draggable in the operator's own dialog. RGB / HSV / Lab also available, each drawing its own domain. For an ordered axis (z, T, t) a colour SCALE strings the planes along a line, polyline, polygon, curve or freehand stroke drawn on the diagram, at even u′v′ spacing, with a colour bar beside the preview. |
| [Align](manual/FIMAS_Manual_Align.md) | Drift correction, auto (five detectors) or from a manual warp table — and, 2.0.0, registration beyond drift: a rotation / scale / affine refined by ECC, another item as the reference, landmark pairs, a Z stack plane by plane, whole volumes in x, y and z. |
| [RotateArbitrary](manual/FIMAS_Manual_RotateArbitrary.md) | Any-angle 3-D rotation (resamples — prefer Rotate90 where it fits). |
| [ScanReconstruct](manual/FIMAS_Manual_ScanReconstruct.md) | Scanner positions → image (mirror channels or scan pattern; cartesian or polar). |
| [BarycentricMap](manual/FIMAS_Manual_BarycentricMap.md) | Graphical unmixing against endmember vertices — fractions per pixel. |

### Data organisation

| Operator | What it does |
| --- | --- |
| [Split](manual/FIMAS_Manual_Split.md) | Partition one item into several along one or more dimensions. |
| [Append](manual/FIMAS_Manual_Append.md) | Stack several items into one along a chosen dimension. |
| [ROI Extract](manual/FIMAS_Manual_ROIExtract.md) | Reduce over an ROI — an ROI becomes a trace or a number. |
| [ROI Restrict](manual/FIMAS_Manual_ROIRestrict.md) | Mask to an ROI while keeping the item's shape, for mask-then-analyse. |
| [ShowAux](manual/FIMAS_Manual_ShowAux.md) | Turn a Femtonics auxiliary channel into a plottable trace item. |

## Other chapters

Pages that belong to no single operation.

| Chapter | What it covers |
| --- | --- |
| [How FIMAS thinks](manual/FIMAS_Manual_HowFimasThinks.md) | The ideas the program is built on: three kinds of data and the same answer on each, axes with roles, operators and analysers, the recipe behind every item, regions, sets of trials, refusals, files, large data, and the template kit to try things on. |
| [The batch processor](manual/FIMAS_Manual_BatchProcessor.md) | Pipelines, macros and the command line: one pipeline over many inputs. |
| [Large data](manual/FIMAS_Manual_LargeData.md) | What each kind of data takes in memory, how time and memory grow with each operation, and what happens at the limit. |
| [The Event Analyser workspace and dialog](manual/FIMAS_Manual_EventAnalyser.md) | Several event analysers at once on the same photons, with the stream's trace, a gate and a region. |
| [MCS-TA](manual/FIMAS_Manual_MCS_TA.md) | The trigger-accumulated scaler: a live monitor pane, not an operation. |
| [Re-opening an operation from its result](manual/FIMAS_Manual_ReopenFromResult.md) | Alt+double-click a result (or right-click ▸ *Re-open the operation that made this*) and the operation that made it opens again with its parameters; how you can tell whether they were all restored. |
| [The vector-field layer](manual/FIMAS_Manual_VectorLayer.md) | Arrows over an image: the display layer DiffusionMap and FluxMap draw into. |
