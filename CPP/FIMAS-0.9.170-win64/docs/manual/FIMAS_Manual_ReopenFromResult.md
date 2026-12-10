# Re-opening an operation from its result

Alt+double-click a result in the data tree (or right-click it ▸ *Re-open the
operation that made this*) and the operation that produced it opens again,
**set up as it was**. A plain double-click only activates the item. This page is the design and the current
coverage; the behaviour is the same everywhere it works.

---

## What double-click does

| | |
| --- | --- |
| Double-click, any item | activates it — plots it and shows its metadata |
| Alt+double-click, or right-click ▸ *Re-open the operation that made this*, on a result | re-opens the operation that made it (the menu entry is there only for an item an operation produced) |
| Alt+double-click on an imported item | activates it, as a double-click does: an import has no producing operation |

## Two kinds of dialog, and they want opposite things

This is the one decision worth understanding, because it looks like a
special case and is not:

- **Analysers** — Phasor, ExpFit, Barycentric, GatedInt, LineProfile,
  ImEntropy, MapFunc, dF/R, NCPCA, PSDiffusion, PSDiffusion2D, ColourSpace
  (`kAnalysers` in `MainWindow::on_item_reanalyse`) — display a result *and* can
  recompute it. They are handed the **result** item and find their own way
  back to its parent. Handing them the input instead would throw away the
  result they exist to show.
- **Operators** — Bin, Crop, Flip, Rotate, Shift, Colour Composite and the
  rest — have no such notion. Re-opening one means "set this operation up
  again, the way it was", so the dialog is pointed at the item the operation
  **consumed**, not the one it produced.

★ Without that split, double-clicking a binned image would open Bin on the
*binned* image, and Apply would bin it a second time. Crop is worse: the
recorded ranges are indices into the original, so on a cropped result they
would clamp to nonsense.

If the input item has since been deleted, the operation cannot be set up
again — FIMAS says so rather than quietly re-running on the result, which
would be a different operation.

## Parameters, and how you know whether you got them

Every re-open carries the parameters the producing node recorded, and the
dialog tells you what happened to them:

- **Green banner** — "Parameters restored from the item you double-clicked."
  The controls hold the settings that made this item.
- **Amber banner** — "**Not fully restored:** *why*. So the form may NOT hold
  the settings that produced *the item*, and Apply — update tree will ask
  before overwriting it", followed by the recorded JSON (up to 600
  characters), selectable so you can read or copy it. *Why* is the dialog's
  own reason when it gave one (a region that is gone, a channel the item
  lacks), else "this dialog could not take the recorded parameters". Until
  every dialog restored (increment 33) it read "Opened with defaults. This
  dialog does not restore saved parameters yet".

★ **The amber banner is the point.** A dialog that opens with defaults while
you believe it opened with the saved settings is worse than one that opens
blank: you press Apply and get a different result with nothing to tell you
something was lost. So a dialog that cannot restore says so, per dialog, on
screen — and the banner doubles as the to-do list.

**A recording sets every parameter** (0.9.110). What a step leaves out — a
batch step, a hand-written one, an older build's — ran at the operation's
default, so the form is filled from the bare step `{}` first and the step on
top of it; a setting the step leaves out is then the default, not whatever the
form held a moment before (Exp Fit re-opened on one result and pointed at
another carried the first one's `offset` into the second's update with no
question). Fourteen dialogs fill so: Adaptive Bin, Detrend, dF_R, Exp Fit,
Filter, FluxMap, ImEntropy, Line Profile, NTC, PeakDetect, Phasor, PS
Localisation, Radial Profile and RT (Line Profile and Radial Profile since
0.9.111), and every dialog's keep / sum / pick axis rows read an axis a step
leaves out as the operation's "keep" (0.9.111); the others keep, for a key a
step leaves out, what the form held. A result of the bare step itself re-opens
restored where the filled form builds it — an automatic value shown as it
resolves on the item (NTC's peak search, Phasor's time zero, the lengths
PeakDetect reads in samples) — or where the form sets nothing but the
operation's defaults; otherwise the amber banner says so.

**A setting the form cannot take is not restored** (0.9.111). A step that
sets something the dialog has no field for — Phasor's `tau_model`,
`integrate` or `output`; PS Localisation's `plane`, `channel`, `fix_centre`,
`noise_floor`, `noise_k` or `skip_k`; Radial Profile's `val_lb` / `val_ub`;
Line Profile's end points with no polyline — at anything but its default
re-opens "Not fully restored", naming it, and *Apply — update tree* asks
(until 0.9.111 it said "restored" and the update ran it at the default).
0.9.114 adds RT's AB-plot (`ref_g`, `ref_s`, `ref_tau_ns`, `rotor_select`,
`global_beta`, `beta1_manual`, `beta2_manual`, and `n_theta`, which the AB-plot
form does not write), dF_R (`bin_x`, `bin_y` — not when they are equal, the form's
one radius, 0.9.115) and NTC (`bin_x`, `bin_y`), YTfit (`bin_x`, `bin_y`,
`bin_z`, `column`, `rest_range`), Detrend (`bleach_iter`, `bleach_lambda` — under
`arpls` / `asls` only, the bleaches that read them, 0.9.115 — `max_rhythms`,
`spc_native`, `column`), PS Diffusion (`roi_x0` … `roi_y1`),
Align (`bad_frames`, `max_shift_z`, `pad`), FRAP (`column`), ScanReconstruct
(`cluster_eps`, `cluster_min_density`, `frames`, `grid_max`, `recon_type`,
`region_mode`) and PS Diffusion 2-D's event-fit keys; a value at its default is
taken whatever its JSON type (`2`, `2.0`, `"2"`), and an empty list where the
schema has no default is no value. Radial Profile also says when the form
cannot hold the ring width (`dr` outside its range on the item) or a 3-D
centre's Z (the form's Z is the main viewer's Z slab centre). The class is
**not closed**: a dialog not named here may still drop such a key — measured
on every dialog in 0.9.114 by setting each key away from its default, the
remaining cases that change a result are Line Profile's `hw` rounded to the
box's 0.1 and RT phasor's `n_immersion` held at its box's limit.
A step that holds a number as text (an older Batch window's) and is "Not fully
restored" gives the stored-text line as its reason — which key, what ran, how to
write it — when the dialog names none of its own (0.9.115; it gave only the
generic reason).

**The restore is the result's** (0.9.111). Moving the open dialog from one
result onto another — by the viewer, the tree or its Data item row — restores
the second result's step, even when it is the same text as the first's (a
batch's bare steps): until 0.9.111 the dialog took the same text for the same
form and kept whatever had been edited on the first result, under the green
banner.

**A paste** sets what the clipboard names. What the rest of the form holds is
the dialog's: most keep it; NTC, Gated Intensity, NC-PCA and PS Localisation
read every key as a recording and reset what the paste leaves out to the
operation's defaults. A pasted bare step `{}` names every parameter at its
default: the dialogs that fill from it set the form so (0.9.111), and the
others say "Not pasted" where their form does not already build it (until
0.9.111 the banner said the rest "follows the clipboard", and nothing did). RT
keeps the form's method for a paste that names none (0.9.111; it switched to a
fit).

## Coverage *(v0.2.41)*

| Restores | |
| --- | --- |
| **Every op with no dedicated dialog** | free — the schema-driven dialog builds its form from the op's own `paramSchema()`, and `SchemaForm` already pre-fills from a params string. SpcToScatter, BinToGrid, LocCluster, CoordConvert and everything registered after them. |
| Bin / AdaptiveBin | factors per axis, mode, sliding, and the adaptive/fixed choice |
| Crop | every axis range |
| Flip | exactly the axes it flipped |
| Shift | every offset **and the zeros** — see below |
| Rotate 90 | the number of quarter turns (the plane comes from the display) |
| Colour Composite | axis, space, every vertex, gain, range, enable, white balance, gamut, output space, and the preset names |
| ExpFit / Phasor / PSDiffusion | via their own re-target path, which already did this |
| Arithmetic *(0.2.151)* | the expression, or the baseline preset with its axis and window |
| Append *(0.2.151)* | the items it joined, in their order, the axis and the size rule — **when every one of them is still in the session**. If one has been deleted the others are listed, and the banner stays up: a half-restored join must not look whole |

| Did not restore at v0.2.41 — showed the amber banner |
| --- |
| Barycentric, GatedInt, LineProfile, ImEntropy, MapFunc, dF/R, NCPCA, Split, Permute, and the event analysers |

**Since then (checked at 0.9.15, 2026-10-21):** every dialog the launcher opens (`op_dialog_launcher.cpp`) implements
`load_params` — the ten above included, and every analyser added since. The amber banner now appears only when a
dialog's `load_params` refuses the recorded parameters (for example, Append when one of the items it joined is no
longer in the session).

⚠ **An absent key does not mean "leave it alone".** Several dialogs omit a
parameter at its default — Shift writes no `shift_x` when the shift is zero,
and no `wrap` when wrapping is on. Restoring only the keys that are present
would leave whatever the dialog happened to open with on every other axis,
which is a silently wrong restore rather than a missing one. Those dialogs
set the absent values explicitly.

## Apply — update, or Apply — new

Re-opening a result is only half of it: the other half is being able to
change a parameter and have the item you were looking at **change**, rather
than gaining a sibling beside it.

A dialog opened on **its own result** switches to *analysis mode*: it points
itself at the result's parent, previews from there, and its Apply button
becomes **Apply — update tree**, with **Apply — new** beside it for when you
do want a second version. Opened on anything else it stays in *compute
mode* — one button, **Apply — save to tree**, as before.

| Offer update/new | |
| --- | --- |
| **Every operator with no dedicated dialog** | free — one `retarget()` in the schema-driven dialog covers SpcToScatter, BinToGrid, CoordConvert and everything registered after them |
| Bin, AdaptiveBin, Crop, Rotate (arbitrary), Split, Show Aux | |
| **Colour Composite** | re-tune a figure in place, which is what re-tuning a figure means |
| Scan Reconstruct, and the analysers | already had it |

⚠ **Flip, Rotate 90°, Shift and Permute deliberately do NOT.** They are
*Reversible* operations: they push a transform onto the item rather than
producing a result, and their Apply takes a different path that returns
before the in-place merge. Arming "Apply — update tree" on them would put a
label on a button that does something else. Since 0.9.117 they make a new
item every time (`<name>_flip` …).

**Re-opening the new item of one of them** (0.9.125; Kai, 2026-11-25, L3)
changes that item's own step: the dialog opens on its parent with the step's
parameters, its banner says *Apply changes the step of `<name>_flip` — no new
item*, and Apply re-makes that item through the new step, in place. It keeps
its id, name, children and place in the tree; its regions follow the new
geometry (back through the old step, on through the new). The **view items
made from it follow** too — the items a Flip, Shift, Rotate90 or Permute made
from it, and from those: each is made again through its own step at once, and
its regions move with its data, so they cover what they covered *(0.9.129;
Kai, 2026-11-30: "for roi and some properties change in the ancester data, it
should transmit down to some of the child data" — until 0.9.128 they went out
of date, and once re-derived their regions sat over other pixels)*. They
follow a **calibration edit** of the item the same way — its pixel size,
frame time or decay bin width set in the Metadata or with *Edit parameters*:
each view is made again at once and has the new axes, its regions where they
were (a calibration moves no pixel) *(0.9.132; until 0.9.131 they went out of
date; the main manual, "A calibration passes down")*. What else
was made from it — an analysis, a binned image, a view item edited in place
since its step, an item a step along the decay axis made, which is a copy of
its data rather than a view *(0.9.130: it would be copied again during the
Apply — seconds on a large stack; it is made again when it is refreshed)* —
goes out of date, **its regions and those of the items below it moved at the
change** — drawn where its data will be once it is refreshed, under the
out-of-date mark *(0.9.133; at 0.9.130–0.9.132 they stayed, and after the
Refresh sat on other data)*; the Output panel says *Changed the step of …*, how many view
items followed and how many items went out of date, counting what was made
from a trial set they are in *(0.9.130)*. A view item that cannot be made
again through its step on the new geometry stays out of date, its regions
where they were, and the Output panel names it with the reason (*'<name>' did
not follow: …*; 0.9.130); when it can follow a later change, its regions come
along through the change it missed too *(0.9.130; until 0.9.129 they moved by
the later change alone, onto other pixels)* — behind a Shift that wraps as
well, which is Shift's default *(0.9.133; at 0.9.131 and 0.9.132 an
out-of-date view behind a wrapping Shift was moved by the later change alone
again)*. A wrapping shift's move is known only round the axis — two wrapped
shifts are one view of their sum folded round it — and the data itself went
round the edge, so such a shift moves a region as it moved the data: a mask's
pixels go round the edge with it, none lost; any other region is moved whole
and, when that takes its middle off the plane, brought back by one image
width or height — the copy of it that lies on the plane *(0.9.135; at 0.9.133
the move was taken as the shortest, run by run and without regard to where
the region was: a wrapping Shift changed from 5 to 8 on 12 pixels behind a
change the view had missed put a rectangle a whole image width off its data,
and one changed from 1 to 10 did the same to a region at the low edge)*. A
shift that does not wrap is known exactly and is never taken round *(0.9.135)*.
The same holds for a view that was up to date, for a wrapping Shift made on an
item in place and for its Undo *(0.9.138; until then only an out-of-date
view's regions went round: a wrapping Shift changed from 5 to 8 on 12 pixels
put an up-to-date view's rectangle at x 12–13, off the image, with its data at
0–1, and a mask lost the pixels that passed the edge)*.
A view item that was up to date
has its regions moved by the steps themselves — the old step taken back, the
new one made, as seen through the steps between — whatever those steps are
*(0.9.131; at 0.9.130 every view's regions were moved by the views its data
is read through, and two wrapped shifts, which are one view of their sum
folded round the axis, put a region a whole image width off its data when the
sum passed the edge: shifts of 5 and 5 on 12 pixels, the first changed to 8,
sent a rectangle at x 4–5 to −5–−4 and emptied a mask)*; the shifts of one
change are summed before a region moves, so a mask near an edge keeps its
pixels *(0.9.131; 0.9.133: axis by axis, so a Shift of x and y changed along
x alone moves a mask along x alone)*. The banner says *the view items
made from it follow, what else was made from it goes out of date*. A region follows on photon data as on an
image, a Shift's included *(0.9.127; until 0.9.126 the regions of a photon
Shift stayed where they were and covered other photons)* — and a Shift that
does not wrap too: its regions are taken back by the negated shift, as its
geometry is, though its data (filled with zeros, or photons dropped) cannot be
*(0.9.128; until 0.9.127 the old shift was never taken back when it did not
wrap, so a region at x 4–7 re-stepped from 2 to 3 landed at 7–10 instead of
5–8)*. A **Permute that exchanges x or y with another axis** (x with the decay
axis `t`, x with frames `T`) leaves the regions drawn on x and y as they were
drawn — their size and a mask's pixels untouched — so they are **off the
item's x–y plane**, whose size is another now: the image notes each one (*ROI
… (off this plane)*) and draws none, the ROI Manager lists it grey with 0
pixels, a dialog's region list counts it in a grey row or leaves it out, and
it is handed to no operation: a dialog's Apply or Calculate with such a region
among its parameters — whichever list it was chosen from — stops and says
which region and why *(0.9.135; at 0.9.133 only the shared region list and the
ROI Manager left it out, and nine dialogs that keep a list of their own — dF/R,
FRAP, Detrend, DiffusionMap, the three finders, ImEntropy, FluxMap — still
offered it, the operation reading its pixels on other data without a word)*;
the ROI Manager's Copy refuses it too *(0.9.135: pasted, it took the plane's
size and sat on other data)*. The same holds for a region whose item was made
again with another plane — by Refresh after a turn or a Permute above it — and
the reason given states the two plane sizes *(0.9.135; the ROI Manager's rows
are made again after a Refresh)*. The step changed back, or Undo, brings every region back as it was
*(0.9.133, the form Kai chose 2026-12-01. At 0.9.131–0.9.132 such a region was
renamed a region of t against y, and then followed no flip or shift of the
axis it kept; at 0.9.130 it was given the new image's size, which the next
flip or turn read, and a mask kept pixels of the old size: a Permute changed
x↔y, x↔t, x↔y lost 7 of 15 regions; until 0.9.129 it stayed an x–y region
read on an image whose x was another axis)*. A region records which axis of
the item each of its sides lies on, so it is off the plane whatever the axes'
lengths, and the reason given says where its sides lie *(0.9.138; until
0.9.137 it was judged by the size of the plane it was drawn on, and when the
two exchanged axes had the same length — 256 pixels and 256 decay bins — it
was shown, counted, extracted and copied as if on the plane, on other data)*.
While it is off the plane it follows a flip or a shift of the axis its side
lies on, and not one of x or y, which hold other data *(0.9.138; until then
the other way round: after the Permute back the region was on the plane and
off its data)*. And no operation reads it, from a batch, a Refresh or the
command line as from a dialog: the operation itself refuses with the reason
*(0.9.138; until then the dialog's Apply was the only door)* - where the
region in the step's parameters carries that record. A result's step holds the
region as it was when the step was made, so a Refresh after a Permute of the
step's input reads it as it was then *(older; the review of 162hd-f, L-8)*. A flip, a quarter turn or a transpose moves a **circle, an ellipse and
a polygon** onto the same data as it does a rectangle and a mask *(0.9.131;
until 0.9.130 they landed one pixel off — they are drawn from pixel edges, a
rectangle from pixel numbers, and all were mirrored as pixel numbers; a
polygon whose corners are whole numbers can still differ after a quarter turn
in the pixels its edges pass through)*. The same step again on an item that is up to date changes nothing: a
box says *No change: '<name>' already has this step.* and the dialog stays
open *(0.9.127, Kai 2026-11-28; until 0.9.126 the Output panel said the step
had changed)* — and the same step is the same whichever way it is written
(`{"axis":"x"}` or `{"axes":["x"]}`, a default spelled out): two steps are
the same when their parameters are equal or they give the same transforms on
the parent, field by field. Two steps that make the same data with other
transforms (Rotate90 three turns one way against one turn the other) are
judged different, and the item is re-derived — the same data again. On an
item that is **out of date**, its own step again re-derives it through that
step (the Output panel says *Re-derived … through its own step*) *(0.9.128;
until 0.9.127 it said "No change" and the item stayed out of date)*.

When the **parent is out of date**, the banner says so. Apply first tries the
step without re-deriving the parent, so that the item's own step again on an
up-to-date item says *No change* without a question; when the step is refused
for the parent, Apply asks *(0.9.127, Kai 2026-11-28: "a bit like apply to
refresh or apply to new")*: **Re-derive and change the step** makes the
parent again from what it is made from, then changes the step — or, with the
item's own step, re-derives the item through it — and the Output panel says
it re-derived the parent first; **Make a new item** applies the step to the
parent as it is — the new item is out of date too, marked ⚠ stale in the
tree, and the item re-opened stays as it was; *Cancel* changes nothing. With
the item's own step the first button reads **Re-derive both** and the box says
the item *is made again through its own step* *(0.9.129; until 0.9.128 it read
"Re-derive and change the step" though the step stays)*. When the parent's own
parent is out of date too, the box names every item that is made again, the
top first, the button reads **Re-derive them all**, and the Output panel says
*re-derived the out-of-date items above it first, …* *(0.9.130; until 0.9.129
the box said "both" and the log named the parent alone, with three made
again)*. When the step is then refused, the items re-derived for it stay
re-derived: the tree shows them fresh, and the Output panel and the box name
them all, the top first — *Re-derived <grandparent>, <parent>; the step of
'<name>' was not changed: …* *(0.9.129; until 0.9.128 the tree went on showing
them out of date and nothing said they were made again)*. While another
operation is computing, Apply is refused (*Another operation is still
computing*), as every other change to the data is *(0.9.130; until 0.9.129 a
re-step went ahead and freed the data that operation was reading)* — and
stays refused whatever else is done meanwhile: closing another dialog (the one
just refused, say) no longer lifts it, Calculate is refused before it drops
its earlier preview, and so are the DAG viewer's *Apply new parameters*, the
ROI panel's *Extract* and *Restrict*, and the tree's *Edit parameters*
*(0.9.131; at 0.9.130 any dialog that closed cleared the mark that an
operation was running, and the next Refresh or re-step ran under it)*; a
Batch window that was already open when the operation started refuses its
*Run* too, with the line in its log *(0.9.133; the menu already refused to
open one)*.
(Until 0.9.126 the parent was re-derived without a word; until 0.9.127 the
question came first, and *Re-derive* with the same step then said *No change*
and left both out of date.) A parent that is still a lean session's
placeholder has no data to make a new item of yet: *Make a new item* says so
(*'<name>' has no data yet*) *(0.9.128; until 0.9.127 it said "nothing to do
with these parameters")*; an item that holds no image, photons or point table
at all says that *(0.9.129)*.

The item's **Metadata** records the step that made it — `root|edit|from_uuid`
(its parent), `root|edit|op`, `root|edit|params` — its own step only; a
re-opened step rewrites it *(0.9.129; until 0.9.128 a new item also copied its
source's record, so an item two steps down named its grandparent's step
first, and a re-step wrote its parameters over every copy)*. A session saved
before 0.9.129 opens as it was saved; an item of it gets its own record only
when its own step is changed (Kai, 2026-11-30: "if something is saved, why
should it change?"). An operation's new item made from it — an analysis, a
binned or cropped image — copies the rest of its metadata but not that record:
it was not made by that step *(0.9.130; until 0.9.129 it said it had been made
by the view's step, from the view's parent)*; a result saved with such a copy
keeps it.
A step that cannot be made says *The step of '<name>' was not changed:* and
the operation's reason. An item edited in place since its step (a
calibration set by hand, a further step on it) would lose that edit, so the
banner says so and Apply makes a new item, as before. Until 0.9.124 Apply
made a second item of the same name.

⚠ **Append, Arithmetic and Align do NOT either.** Append and Align take more
than one input, and analysis mode walks back to `parent_ids.front()` — one
operand; re-tuning would silently recompute against a half-restored set.
Since 0.2.151 Append and Arithmetic **restore their parameters** (Append its
operands too), so the form shows what made the result and *Apply — save to
tree* makes a second version beside it; replacing the result in place is still
not offered for them.

### ★ Two things that had to be got right

**`retarget()` runs FIRST, before a single widget is built.** It decides
which item the dialog is pointed at, and every row, range and axis count in
a dialog is sized from that item. Opting in at the *end* of the constructor
— the way the analysers do it, because they rebuild afterwards — would
build the whole dialog against the result and then swap the input
underneath it.

**A virtual the base calls during construction cannot assume the subclass
has finished building.** `retarget()` asks `op_name()` "is this item my own
result?", and `BinDialog::op_name()` returns "Bin" or "AdaptiveBin"
depending on a radio button — which does not exist that early. It crashed
on opening Bin. `op_name()` is now null-safe and answers "Bin" before its
widgets exist, which is the right default anyway.

Neither would have shown up in the test suite. Both came from a harness that
actually constructs the dialogs.

## Design & implementation

*(v0.2.41; FIMAS 0.9.125 (162h): re-opening a reversible step's new item changes its own step — `offer_restep`, `OperationGraph::restep_view_child`; FIMAS 0.9.127 (162hb): the same step is judged by what it does to the parent, and the dialog stays open with a note; an out-of-date parent is re-derived only when the user says so, or the step makes a new item, out of date; a photon Shift's regions follow — `out_of_date_parent`, `ViewChildren.TheSameStepWrittenAnotherWayChangesNothing`, `ReopeningAViewChildOfAnOutOfDateParentAsksFirst`, `APhotonShiftMovesItsRegionsWithThePhotons`, `AFailedRestepSaysTheStepWasNotChanged`; FIMAS 0.9.128 (162hc): a Shift that did not wrap takes its regions back by the change too; the same step on an out-of-date item re-derives it; the step is tried before the parent question; a new item from a lean placeholder says it has no data yet — `roi_inverse_of`, `BatchResult::parent_out_of_date`, `same_step_rederived`; FIMAS 0.9.129 (162hd): the view items below a re-step follow, their regions moved by the change seen through the steps between; one `root|edit|` triple an item; the box words a same step "Re-derive both"; a step refused after a re-derive says what was re-derived — `set_edit_entries`, `append_roi_steps`, `BatchResult::same_step`, `op_rederived`, `ViewChildren.TheViewItemsBelowARestepFollowWithTheirRegions`, `EachItemRecordsOnlyItsOwnStepInItsMetadata`, `ARefusalSaysWhetherTheStepWasTheItemsOwnAndWhatIsMissing`; FIMAS 0.9.130 (162hd-b): Apply refused while an operation computes; only views follow; regions move with the data's chain of views, a missed change included; the reason a view did not follow is said; the box and the log name every item re-derived above; a view keeps its step's note; an operation's new item has no `root|edit|` record of its input's; the out-of-date count passes through trial sets; regions on the plane after a Permute with the decay axis — `refuse_while_op_in_flight`, `move_rois_with_data`, `fit_xy_rois_to_plane`, `BatchResult::not_followed`, `DataStore::descendants_of`, `FileMetaInfo::erase_under`, `ViewChildren.ACopyBelowARestepGoesOutOfDateInsteadOfBeingCopiedAgain`, `AViewThatCouldNotFollowIsNamedAndItsRegionsCatchUpLater`, `AFollowedOrResteppedViewKeepsItsStepsNote`, `AnAnalysisOfAViewHasNoRecordOfTheViewsStep`, `WhatLiesBelowAnItemIsFoundThroughTrialSetsToo`, `RegionsAreOnThePlaneOfAnItemWhoseXIsExchangedWithTheDecayAxis`; FIMAS 0.9.131 (162hd-c, the review of 162hd-b): the chains of views move the regions only of an item that was out of date, never across a wrapped shift, the records otherwise, the shifts of a change summed; a Permute with another axis renames the regions' axis and the plane fit is gone (`fit_xy_rois_to_plane` removed; `RegionsAreOnThePlaneOfAnItemWhoseXIsExchangedWithTheDecayAxis` replaced); each region kind mirrored and turned by its rasteriser's reading; the operation-running mark belongs to the dialog whose worker runs, Calculate and the other writers of the store refused — `wrapped_shift`, `held_view`, `move_xy_rois`, `roi_geom_detail::x_is_edges` / `y_is_edges`, `OpDialogBase::claim_in_flight` / `release_in_flight`, `ViewChildren.TwoWrappedShiftsFoldedIntoOneKeepTheirRegionsOnTheirData`, `AnOutOfDateViewWithTheSameStepsKeepsItsRegionsAsTheyAre`, `APermuteWithAnotherAxisTakesTheRegionsWithTheirAxisAndBack`, `AnItemChangedInPlaceAndAnImportedItemKeepTheirOwnRecord`, `RoiGeometry.EveryRegionKindCoversTheSameDataAfterAMirrorOrATurn`, `APolygonOnThePixelGridIsExactUnderFlips`, `APermuteWithAnotherAxisRenamesTheRegionsAxis`; FIMAS 0.9.132 (162he): a calibration edit of an item re-derives its view items at once — `OperationGraph::pass_calibration_down`, `CalibrationDown.APixelSizePassesToTheItemsThatKeepTheAxis`; FIMAS 0.9.133 (162hd-d, the answer to the review of 162hd-c): an out-of-date view behind a wrapping Shift catches up by its chains again (a run of shifts with a folded one taken modulo the axis); the moves of a change made short before they are applied (shifts summed axis by axis, a mirror made twice dropped); a copy below a re-step has its regions moved at the change (Kai: LB, option (a)); a Permute of x or y with another axis leaves the x–y regions as drawn, off the plane, read and drawn so (Kai: the literal form — the rename of 0.9.131 is out); a Batch window opened before an operation started refuses to run under it; FIMAS 0.9.135 (162hd-e, the review of 162hd-d and the viewer cell of 162hd-d): a wrapping shift moves a region as it moved the data, never by a reduced amount (`move_xy_rois`, `shifted_round`), a plain shift beside it exact; a copy from a session has its step's geometry read from its node (`step_geometry`); no own region off the plane leaves a dialog for an operation (`params_hold_roi_off_plane`, `OpDialogBase::on_apply`), the own lists leave it out, Copy refuses it, the ROI Manager's rows are made again after a Refresh, the reason states the two plane sizes; FIMAS 0.9.138 (162hd-f, the answer to the review of 162hd-e): a region records which axis of its item each of its sides lies on (`RoiData::sides_moved`, `lies_h` / `lies_v`), so two exchanged axes of equal length put it off the plane too, and it follows a flip or shift of the axis its side lies on (`apply_transform`); the operation's own reading refuses a region off its item's plane (`roi_for_operation`), a Refresh says an operation's refusal instead of passing its throw on; every list of moves takes a wrapping shift round, an up-to-date view's and an in-place step's too)*

- `OpDialogBase::apply_preset_params()` stores the recorded JSON, calls the
  virtual `load_params()`, and adds whichever banner the answer earns. The
  launcher calls it **after** construction, so a dialog's own setup cannot
  overwrite what was restored.
- `load_params()` returns `false` by default. That default is deliberate:
  a new dialog is honestly reported as not-yet-restoring instead of
  silently pretending.
- A small helper kit — `preset_num`, `preset_int`, `preset_bool`,
  `preset_combo`, `preset_text` — blocks signals for you, because restoring
  values fires every live-preview slot as the widgets fill. Each returns
  whether the key was present *and* usable, so a dialog can answer honestly.
- `preset_combo` matches a string against each item's userData first (the
  canonical token an op stores) and then its visible text, and accepts a
  number as an index, because ops differ in which they record.
- `OpDialogLauncher::launch_with(op, input_id, params, result_id)` carries the
  override for one launch and restores the previous active item afterwards.
- `OpDialogBase::offer_result_update(result_id)` is how the result reaches a
  dialog. ★ The launcher always CONSTRUCTS on the input, because that is safe
  for every dialog — one that has not opted in would otherwise operate on the
  result (Bin the binned image). The result is then offered separately, and
  only a dialog that called `retarget()` in its constructor takes it up.
- A reversible step's new item is taken up first, by `offer_restep()`: when
  the result's node is reversible, of this operation, and its one input is the
  dialog's input, Apply calls `OperationGraph::restep_view_child()` (core,
  headless) instead of `apply_branched()`, and the dialog emits
  `op_restepped(id, rederived, same_step)` instead of `op_applied` (0.9.125;
  `ViewChildren.ReopeningAViewChildChangesItsOwnStep`). The dialog calls
  `restep_view_child(…, rederive_parent = false)` first; when it refuses for
  the parent alone (`BatchResult::parent_out_of_date`, set beside the error),
  a box offers *Re-derive and change the step* (`restep_view_child(…,
  rederive_parent = true)`; `rederived` names the out-of-date items above,
  the top first, for the log — all of them since 0.9.130) or
  *Make a new item* (`apply_branched` on the parent, which copies its out-of-date
  mark; it refuses a lean placeholder, `lean_pending` or no payload, with
  *'<name>' has no data yet*) (0.9.127; the order 0.9.128). The same step:
  equal parameters, or the same transforms on the parent field by field
  (`same_step`); on an up-to-date item `nothing_to_do`, and the dialog shows
  *No change* and stays open (0.9.127); on an out-of-date item the item is
  re-derived through its stored step (`same_step_rederived`; its parameters'
  text, its regions and its name stay; 0.9.128). The regions ride the
  geometry: `roi_inverse_of` takes a SHIFT back by the negated shift whether
  it wrapped or not (`inverse_of` gives none for a zero-fill shift — its data
  cannot be had back), every other type as `inverse_of` (CROP / BIN: none)
  (0.9.128; `ViewChildren.ARestepOfAShiftThatDidNotWrapMovesItsRegionsByTheChange`,
  `TheSameStepOnAnOutOfDateViewChildRederivesIt`,
  `ANewItemFromALeanPlaceholderSaysItHasNoDataYet`).
- The view items below (0.9.129): before the re-derivation, `restep_view_child`
  collects them breadth first — items whose node is reversible and a view
  (`node.view`; a copy is left out since 0.9.130) with the item above as its one
  input, not `edited_since_step()`, not `lean_pending` — with their making
  records' transforms and their data as it is (`held_view`, a view only).
  After the item's own re-derivation and region move it marks everything below
  out of date (`mark_descendants_stale`) and re-derives the collected items
  top-down (`refresh_item`, no recursion). Each one re-derived moves its x/y
  regions with its data (0.9.130, `move_rois_with_data`): back down its old
  chain of views to the data the old and the new chain still share, then up
  the new one — right however it came to read other data, a change it missed
  included; where the chains cannot say (a copy in between made again, a step
  with no inverse for regions) by the records: its old chain undone
  (`append_roi_steps(…, undo)`), the item's change, then its new chain. The
  item itself moves the same way. Since 0.9.131 only an item that was **out of
  date before the re-step** is moved by its chains (`held_view` holds no other;
  it may have missed a change); an item that was up to date is moved by the
  records, which are exact for it. A chain with a shift that wraps is moved by
  the chains too (0.9.133; 0.9.131 gave it up to the records, which do not
  hold a change the item missed): `chain_simplify` folds two wrapped shifts
  into one modulo the axis, so `chain_moves` marks the moves of a wrapping
  step and `move_xy_rois(item, moves, modular)` takes a run of shifts that
  holds one modulo the axis length — the shortest move. A list of moves is
  made short before it is applied (`move_xy_rois(item, moves)`): the shifts of
  a run summed axis by axis (a mask taken back past the plane's edge would
  lose pixels before the new shift returned them), a mirror or an exchange
  made twice running dropped (a re-step seen through Flip views remapped every
  mask up to twice as often as 0.9.130). A copy below (`Below::later`) and
  the reversible items under it are not re-derived but their regions are
  moved, by the records. The plane fit of 0.9.130 (`fit_xy_rois_to_plane`) is
  gone, and so is 0.9.131's rename of a region's axis: a PERMUTE of x or y
  with another axis leaves an x/y region as it was drawn, and
  `fimas::roi_on_plane(roi, nx, ny)` (`roi_geometry.h`) says whether its frame
  is a plane's — asked by the viewer (`roi_off_item_plane`,
  `ImagePanel::roi_off_shown_plane`), not by `roi_restrict_mask`, whose
  regions a macro may carry to a file of another size (photon steps through
  `roi_xforms_for_event`, as at 0.9.130).
  A permute of x with y is the transpose it always was. `roi_geometry.h` maps each region kind
  by the reading its rasteriser gives a vertex (indices: n−1−x; edges: n−x;
  a polygon indices along x, edges along y). One that cannot be re-derived
  stays out of date, its regions untouched, its reason in
  `BatchResult::not_followed` (*'<name>' did not follow: …*, logged by
  MainWindow), and what hangs below it is skipped. `refresh_one` sets the
  re-derived item's `node.view` as `keep_as_view` finds it (a re-step can make a
  copy of a view, or a view of a copy) and appends its step's stored-text
  lines to its note, which the parent's datainfo it copies does not carry
  (0.9.130). O(items below × depth). `BatchResult::same_step` says whether the step asked
  for is the item's own (with `nothing_to_do`, with `parent_out_of_date`, and on
  success); the dialog words its box by it. A step refused after *Re-derive*
  emits `op_rederived(line)` (the launcher relays it; MainWindow refreshes the
  tree and logs the line) for the out-of-date items above that are fresh now.
  `set_edit_entries` replaces an item's `root|edit|` entries with its own
  triple: `apply_branched` calls it on the copy (which used to keep its
  source's), a re-step that changes the step calls it (which used to rewrite
  every `params` entry). `OperationGraph::stamp_outputs`, which every runner of
  an irreversible operation calls on its node's outputs, drops the section
  (`FileMetaInfo::erase_under(FileMetaInfo::kEditRecord)`) from each new item
  made from an input — not from an output that is one of its inputs (a step on
  an item in place), not from an import's (no input), and never on load
  (0.9.130). Apply checks `refuse_while_op_in_flight()` at its top: the
  reversible branch (a re-step re-derives the views below), a trial set's map,
  the three-way Apply and a kept Calculate result write the store too, while a
  worker holds raw pointers into it (0.9.130; until then only the irreversible
  branch checked).

### Verified, not asserted

The ColourComposite round trip is checked end to end in the sandbox: build
parameters from the dialog, run the operator, feed the node's recorded
parameters into a **fresh** dialog, and rebuild. The two images agree to
**0/255**. That is the property the feature promises — the dialog you get
back makes the item you double-clicked — and it is measured rather than
hoped for.

That check also caught a defect nothing else would have: after a restore the
separation readout still showed `closest 0.328`, the *default* triangle's
value, under a completely different set of vertices. A number on screen that
belongs to different data is worse than no number. The readout now lives in
the one function every path goes through.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
