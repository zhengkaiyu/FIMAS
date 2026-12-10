# FIMAS — known issues and limits

What is known not to work, not to be finished, or not to have been checked, written down so
that it is read rather than discovered. This file ships in the package (`docs\` in the ZIP).
It describes **0.9.25** (the beta was 0.9.0); the list is re-checked against the tree before
every build that leaves the project (`docs/FIMAS_Beta_Checklist.md` §6).

---

## Reporting a problem

1. The version: *Help ▸ About FIMAS*.
2. The log folder: **`%AppData%\FIMAS Viewer\logs`** (paste that into the Explorer address
   bar). Every run writes `fimas_<date>_<time>.log`; a crash adds
   `fimas_crash_<date>_<time>.dmp` beside it. Since 0.9.12 the log's last lines say what
   FIMAS was doing (the import, session, operation or batch, with its file or parameters),
   the memory in use, and where the crash happened. Send the folder, or the files of the run in
   question — the dump is read with the `fimas_viewer.pdb` kept with that package (beside its
   zip since 0.9.168, not in it), so say which package it was.
3. What was done, in order, and on what kind of data (the file itself if it can be shared).
   For an operation: the parameters — every dialog has *Copy parameters* — and the
   operation's own version: the **?** in its dialog opens its help headed with the version,
   and *Copy* there puts the name, the version and the help on the clipboard.

After a crash, or any exit that did not save, the next start offers the autosaved session (any
autosave up to seven days old is offered, after a clean exit too).

---

## Acquisition

- **The standard package has the simulated source only.** Becker & Hickl hardware needs the
  rig build (`package.bat rig`, with the SPCM SDK present).
- **Not yet verified on hardware:** the DCC bit mask, `SP_LDIV` / `SP_SYN_FQ` and the B&H
  marker checks. There is no PicoQuant acquisition source (`.ptu` files are imported). The
  run handling itself (start, stop, a run that ends by its collect time, repeated cycles,
  streaming to disk, autosave during a run, the MCS-TA pane) is verified against the
  simulated source.
- **Since 0.9.11 FIMAS runs with a UTF-8 code page on Windows** (so files in folders with
  accented or Chinese names open), and the Becker & Hickl DLLs run in the same process. They
  have not yet been run that way on the rig: connect, initialise, load an `.ini` and a `.set`,
  and start the DCC once before relying on a 0.9.11 rig build.
- **Closing the viewer during a run** stops the run; photons that were not streamed to disk
  are dropped without a question.
- **An operation run on the live item while its run is going** reads an array that is being
  refilled. Use *Live ▸ Freeze → item* and analyse the frozen item.
- **MCS-TA is a live monitor only.** There is no offline operation on a stored photon list.
- The FIDA pane of a whole image at a high count rate shows one bar at its top bin with the
  default interval; shorten the interval.

## File formats

- **Files whose path is not plain ASCII** (an accent or Chinese in the file's name or in a
  folder's, a user folder such as `C:\Users\` followed by an accented name): until 0.9.11
  every importer said "File not found" for them on Windows. FIMAS now reads file names as UTF-8 on Windows 10 (version
  1903 or later) and Windows 11. On an older Windows the problem remains: move the file to a
  folder with a plain name.

- **Femtonics composite scans** are split by `ScanReconstruct` into one item per pattern
  (`split_roi`, on by default); the split has not been checked on labelled real data.
- **Femtonics `.mesc`:** a measurement unit is read whole, a frame at a time into the item.
  One larger than the per-item size limit (*File ▸ Settings*) is refused with the sizes; one
  larger than the free memory is warned of first (*Load anyway* / *Cancel*) and refused only
  when the memory cannot be had. There is no partial read of one unit. These files are compressed
  about 4×: the unit list shows each unit's size in memory (0.9.12).
- **A damaged Femtonics `.mesc`** (the machine crashed while MESc wrote it) can be salvaged
  (0.9.148): *File ▸ Import Data with Salvage…*, or *Salvage* when FIMAS says the file looks
  damaged; in a batch the import option `{"salvage": true}`. Units no link reaches any more are
  found by scanning the file; a lost frame is NaN, so a unit with one is stored as float; a
  channel whose unit is lost comes in alone, raw and uncalibrated. Frames whose chunk index is
  lost come in at the frame numbers its surviving leaves give (SV1b; unit and channel
  unknown); frames nothing places are the `salvaged/fragments` item, loaded only when selected.
  Not read: files with version-1 object headers. The other formats have no salvage yet.
- **B&H DPC-230 and SPC-6x0** photon files are decoded, and have never been compared with
  the vendor's software on a real file.
- **`.fda`** is not read (the message says what to export instead). A **version 5 `.fim`**
  (the MATLAB object format) is read when FIMAS finds its data items in it; one that
  yields nothing gets a message that says to open it in MATLAB FIMAS and export it as
  EDF, which opens here.
- **Bruker / Vutara:** `clusters.csv` (cluster ids) is not joined to the localisation table.
- Files dropped on the window are imported as *File ▸ Import Data…* imports them (0.9.28); a
  dropped folder is skipped with a message — a folder is a batch (*Pipeline ▸ Batch
  Process…*). A dropped session file is refused like any other import of one: open it with
  *File ▸ Open Session…*.
- **A file with no pixel size** (PNG, JPEG, BMP, a video, a TIFF with no physical unit, a
  B&H `.spc`) is read at 1 µm per pixel (the `.spc` at its import option's 0.1 µm), assumed:
  every image has a pixel scale, and FIMAS says when it is assumed — in the Output log at
  import, in every operation dialog's header, in the Metadata (`pixel_scale`) and in the
  result note of each operation that reports a length. Set `dX_um` / `dY_um` (and `dZ_um`)
  in the Metadata (or a SetParams step) before measuring — each axis on its own: the line
  names the axes still assumed. Such a file always comes in as an X–Y image; a line scan is
  made with Permute (Y to T), and X keeps its mark. A scale you state — 1 µm per pixel
  included — is taken as yours.

## Operations and analysers

- **Cluster Localisations (LocCluster)** is a placeholder (0.1.0) for the
  LOCSUPRES work; its help and its manual page say so. Check a result against
  the MATLAB tool before relying on it.
- **RICS** and **G2Corr** are at 0.1.0: unfinished by ruling (0.2.180), to
  be returned to; they run as before and their help's first line says so.
- **The analyser dialogs' two pictures** (the source's intensity with the
  source's regions, the map with its own, one cursor — Exp Fit since 0.9.69,
  NTC since 0.9.99, Barycentric Mapping since 0.9.102, NC-PCA since 0.9.104,
  Gated Intensity since 0.9.105)
  are not yet in **Phasor and RT / RT phasor**: there a
  region drawn on the map pane is a region of the *source*, the map
  has no regions of its own, and the viewer's cursor is not drawn on the map.
  They follow, one dialog an increment.
- **Gated Intensity, Neighbourhood bin and the viewer's cursor bin** are one
  value since 0.9.105, on image and on photon data (as in Exp Fit and
  Phasor): a step made from the dialog holds `bin_radius` = the cursor bin as
  it stood, so look at the row before Apply when the viewer's cursor is
  binned. On a Z stack of an image the decay shown sums the planes (of a
  photon stack it is one plane's), and on photon data of several detector
  channels it sums the channels, where the map has a value for each — the
  line under the decay says so.
- **Gated Intensity's cursor readout on an image with missing samples, or
  of non-integer values, with a bin** said "this pixel's value on the map"
  over a number that was not the map's cell in 0.9.105 (a missing sample in
  the window dropped the whole bin from the gate; non-integer sums differed
  in the last bits). 0.9.106: the window is pooled by the operation's own
  sum. The maps were never affected.
- **A result made with `bin_radius`** says so in its note from 0.9.106
  (GatedInt 1.6.1): "bin_radius=N (each pixel gathered over the (2N+1) x
  (2N+1) window …)". Values are unchanged; a note compared against an older
  one differs there.
- **Photon data, `normalise: total` in Gated Intensity**: a photon whose
  micro time lies beyond the decay axis is counted in the pixel's total; the
  image of the same photons does not hold it. Older than 160; not changed.
- **A photon step of Gated Intensity that holds `bin_radius`** gives another
  map from 0.9.105 (GatedInt 1.6.0): the photons of each pixel's window are
  counted, where until then the parameter was ignored on photon data and the
  result's note said so. A macro saved with such a step replays to the binned
  map. Image data, and every step without `bin_radius`, are as they were.
- **A photon step of Phasor that holds `bin_radius`** gives another map from
  0.9.112 (Phasor 1.12.0): each pixel takes the photons of its window, the
  same map as the image of those photons, where until then the parameter was
  ignored on photon data with "bin the item first" in the note. A macro saved
  with such a step replays to the binned map — and so does such a result
  re-derived (a stale refresh, a lean session re-opened). Re-opened in the
  Phasor dialog, a photon result made before 0.9.112 (Phasor before 1.12.0)
  whose step holds `bin_radius` says "Not fully restored" from 0.9.114, so
  *Apply — update tree* asks (it rewrote it to the binned map with no
  question). Image data, and every step without `bin_radius`, give the same
  map; the note of an empty photon map now also suggests raising `bin_radius`,
  and from 0.9.114 the note names `bin_radius` as Gated Intensity's does.
  Gated Intensity's 0.9.105 change is the same for its re-derived results.
- **Phasor on a photon Z stack took no `z`** (sum, an index, a range): every
  plane was kept, where the image of the same photons gives the plane(s) asked
  for — the dialog sends `z` from its slab, so a Z plane picked on photons was
  not what was computed. Every version to 0.9.113. Fixed in 0.9.114 (Phasor
  1.12.1): a step with `z` other than `keep` on a photon item with more than one
  Z plane gives another map (the plane(s) asked for).
- **The neighbourhood bin on photon data is not yet applied by NTC** (it
  says so in its result's note and advises Bin first); Exp Fit applies it on
  one raw frame only. Gated Intensity (0.9.105), Phasor (0.9.112), RT / RT
  phasor, NC-PCA, dF_R, GaussFit, LinFit and YTfit apply it (measured by the
  reviews of 160 and 160b, and for Phasor in 161).
- **Exp Fit and Phasor after *Apply — new* on a re-opened result** were left
  on neither result until 0.9.107: the button read "Apply — update tree" and
  made another new item, and in 0.9.106 alone the Neighbourhood bin box then
  stopped following the viewer's cursor bin until the Data list was put on
  the raw item. 0.9.107: the dialog is on the new result, as the other
  analysers' are. 0.9.108: and *Apply — update tree* there no longer asks
  "Overwrite a stored result?" about the item the form has just made (it
  did when the dialog had been opened on a result whose settings could not
  be restored, and Enter made a further item each time).
- **Barycentric Mapping, 0.9.107 only: *Apply — update tree* after an
  *Apply — new* replaced the OLD map** — the one *Apply — new* had been
  pressed to keep. The dialog went back to the map it had been opened on
  (0.9.107's change to where an *Apply — new* ends was measured in three
  other dialogs). 0.9.108: the dialog re-edits the new map. A map made in
  0.9.107 this way holds the later settings; its step in the Pipeline says
  which.
- **A run still computing while another result of the same operation was
  activated in the viewer** (every analyser dialog that follows the active
  item; every version up to 0.9.107): when the run ended its maps were
  written into that OTHER result — another item's, of another size — with
  no message; an *Apply — new* made no item; a *Calculate*'s preview of the
  item the dialog had left was shown as the new target's and *Apply* then
  wrote it there (Segment kept a FINISHED Calculate's preview across the
  move as well). 0.9.108: a run lands
  where it was started — the result that was being updated, or a new item —
  and a preview of an item the dialog has left is dropped, in flight or
  finished. A result
  suspected of it: its size is not its parent's, or its step's parameters
  are another item's; re-run it.
- **A dialog re-opened on a result and pointed at another item kept
  updating the first result** — Exp Fit when another FLIM item was clicked
  in the tree, Line Profile when another item was picked in its Data item
  row: the dialog stayed on A's result with B as its input, and *Apply —
  update tree* wrote B's fit or profile into A's result, with no question:
  the form had been restored from A's result (every version to 0.9.108).
  0.9.109: the dialog leaves the result and computes for the item it is
  pointed at. A result suspected of
  it: its size or its values are another item's, though its parent is not;
  re-run it.
- **Reconstruct and Spines & boutons crashed the viewer** after *Calculate*
  then *Apply — update tree*, or a second *Calculate* (the pane kept the
  preview's regions after the preview was freed). Every version to 0.9.108
  — whose notes said this crash was gone; one route into it was. Fixed in
  0.9.109, which then drew none of the input's regions on the pane (nor could
  one be picked there; the region chosen in the list still reached the
  operation), and a region deleted while the dialog was open stayed in the
  pane as a freed pointer (every version to 0.9.109). 0.9.110: the input's
  regions are drawn, and follow a region drawn, moved or deleted.
- **"Overwrite a stored result?" at every *Apply — update tree* of a result
  made by the bare step `{}`** — a batch step, and every result of a dialog
  whose default form records `{}` (Shading, Intensity): the base never
  counted `{}` as restored. Every version to 0.9.108 (0.9.108's note put the
  cause in Shading's dialog: wrongly). 0.9.109: a form that sets nothing but
  the defaults restores `{}`. 0.9.110: also the twelve dialogs whose form
  shows an automatic value resolved (Adaptive Bin, Detrend, Exp Fit, Filter,
  FluxMap, ImEntropy, NTC, PS Localisation, PeakDetect, Phasor, dF_R): they
  fill the form from `{}` as the operation reads it; and RT, whose stored step
  of a bare run names no `method` (the dialog refused it). "Overwrite" always did what the button says.
- **Exp Fit re-opened on one result and pointed at another of its results
  carried the first one's settings** (the tree, its Data list): a setting the
  second result's step leaves out - an `offset` - kept the first result's
  value, the restored flag stayed, and *Apply — update tree* rewrote the
  second result with it, with no question; on a result of the bare step `{}`
  the form's fit window was [0, 0]. Phasor's own Data list the same for a
  setting its step leaves out (by reading). Every version to 0.9.109. Fixed in
  0.9.110 (the form is filled from the bare step before a recording is taken).
  A result suspected of it: its step names a setting its first run did not
  (the Pipeline view); re-run it.
- **The header and the green banner of a result the dialog had left** (Exp
  Fit, Phasor): pointed at another item, the dialog computed for it, but the
  header still named the result and "Parameters restored…" stayed up - text
  only (0.9.109's Exp Fit viewer route; both dialogs' own Data list in every
  version). Fixed in 0.9.110.
- **A dialog re-opened on one result, its form edited, then pointed at
  another result whose stored step had the same text** (the viewer, the tree
  or its Data item row; every result of the bare step `{}` in a batch has the
  same text) kept the edited form under "Parameters restored…", and *Apply —
  update tree* rewrote the second result with the edits, with no question:
  the base took the recording's text for the form's. 0.9.110 for NTC,
  ImEntropy, dF_R, Detrend, PS Localisation and PeakDetect (and RT's banner),
  the dialogs it taught to restore `{}`; every version to 0.9.110 for two
  results whose explicit steps were the same (Gated Intensity). Fixed in
  0.9.111: a restore is the result's it was made for, and a move onto another
  result restores that one. A result suspected of it: its values are not its
  stored step's (re-run the step from the Pipeline view on its input).
- **A setting a step leaves out kept the form's value, under "restored"**:
  Radial Profile's ring width (`dr`), Line Profile's half-width and units
  (`hw`, `units`), and the keep / sum / pick axis rows of Radial Profile and
  Line Profile; on the launcher's fresh re-open of a batch result too
  (the dialog's own 0.1 µm against the operation's 1 µm, its 0.5 µm against 1
  pixel), and *Apply — update tree* rewrote the result with them, with no
  question. Every version to 0.9.110. Fixed in 0.9.111 (a key a recording
  leaves out is the operation's default there; Radial Profile and Line Profile
  fill from the bare step). Radial Profile's region centre: a step with a
  region and no origin ran at the image's centre, the form at the region's;
  fixed in 0.9.111 in 2-D (in 3-D the centre and `origin_z` follow the
  viewer's slab, as before). Other dialogs keep a key a step leaves out as
  their form holds it — measured on the launcher's re-open and on the
  dialogs that follow the viewer (see the 160g record); a dialog outside both
  is reached by a fresh re-open, whose form is its own defaults.
- **The Batch window wrote a number chosen from a list as its text** — Exp
  Fit's and FRAP's `n_exp`, PS Diffusion 2-D's `dim`, Rotate90's `turns` (`"2"`
  for 2) — and an untouched one as the list's FIRST option, not its default
  (FRAP `n_exp` `"1"` against 2, PS Diffusion 2-D `dim` `"2"` against 3); a key
  of no declared type (the axis keys `z` / `frame` / `channel`, Phasor's
  `harmonics`, Radial Profile's `baseline`) kept only text,
  so a typed index `2` was the word "2", and a step's own `{"z":2}` came back
  `"keep"` when the step was selected. The operation reads only a number, so the
  step ran at the default while the stored step said otherwise. Every version to
  0.9.113. Fixed in 0.9.114: the form sends the option itself (a number), an
  untouched list sends its default, and a free key sends the JSON typed (or the
  step's own value when left as it came). **A step stored with such text runs as
  it ran** (Kai's ruling of 2026-11-22): the text is still not read, and the
  result's note — and a batch lane's warning — says which key ran at its default
  and how to write it.
  **The note was not true everywhere in 0.9.114** (the review of 162b, M3, M4):
  Shading and Filter read most of their numbers from text, and LinFit and
  GaussFit their `channel` (`"0"` is channel 0), so those steps ran WITH the
  number while the note said the default; FRAP's `pre_frames` / `bleach_frame`
  not read take the other's value, not the schema's 5; a reversible step
  (Rotate90's `turns` `"2"`, Shift) made no note and no warning. Fixed in
  0.9.115: no line where the operation reads the text, FRAP's line names the
  other frame count, and a reversible step says it in the lane's warning (0.9.117:
  and on its new item's note). Since 0.9.118 a step that had nothing to do and a
  trial set's run say it in the lane's warning too. A whole number typed with a point in a key of no type
  (`2.0` for `z`) ran as "keep" — from 0.9.115 it is the whole number.
- **RT's `global_theta` `true`** — the back-compatible spelling of `fix` — came
  back `"off"` when the step was selected in the Batch window, and ran so: the
  key has a list of options, and a value that is none of them was replaced by the
  default. Every version to 0.9.114. Fixed in 0.9.115: a step's value of a type
  the schema takes beside its options' (a switch where the options are words) is
  kept, shown as one more choice "(as the step holds it)", and sent unchanged.
- **The Operator and Analyser menus refused every operation on a trial set**
  (0.9.114 only; the review of 162b, H1): the check added in 0.9.114 asked the
  operation of the set itself, which holds no data, where the dialog and the
  batch lane ask it of the set's first trial in play (and the event dialogs take a
  set of event tables by their own test). 52 routes that made results in 0.9.113
  showed "Cannot apply" — Flip, Bin, dF_R, Detrend, Radial Profile, PS
  Localisation and PS Diffusion 2-D on a set among them. Fixed in 0.9.115. LinFit
  on a point table and Line Profile / Adaptive Bin on a one-dimensional line,
  which the operation's own test refuses and the batch lane skips, are refused at
  the menu as in 0.9.114 (0.9.113's dialog ran them).
- **What an operation says did not reach the trials' results through a set**: an
  operation applied through a trial set (from its dialog or a batch lane) left
  the lines it says in a result's note — the left-out regions, the stored-text
  line, Phasor's fallbacks — off every trial's result. Every version to 0.9.114.
  Fixed in 0.9.115.
- **Phasor on photons with a `z`, `frame` or `channel` past the item's axis**
  (`z` 1 on a single plane, `channel` 2 on two, a range past the end) took no
  photon: the map was all NaN and the warning blamed `bg_threshold`. The image of
  the same photons takes the last slice. Every version to 0.9.114 (1.12.1 for
  `z`). Fixed in 0.9.115 (Phasor 1.12.2).
- **An analyser opened with rows crushed or a note cut short** — Phasor's period
  note was cut at the 866 px a laptop or 1080p screen gave it in every version,
  and in 0.9.114 its period and calibration rows were pressed below their height
  (the opening size read a word-wrapped note at its narrowest). Fixed in 0.9.115:
  the opening height is measured at the opening width — every label whole and no
  row below its height, or the dialog scrolls. In 0.9.114 a plain form of
  parameters (TrialStats, LocCluster) also opened at 80 % of the screen; from
  0.9.115 it keeps its own size.
- **Re-opened, dF_R with `bin_x` = `bin_y`** (the form's one radius) and
  **Detrend with `bleach_iter` / `bleach_lambda` under a bleach that does not read
  them** (exp, mean, off) said "Not fully restored" with nothing lost (0.9.114).
  Fixed in 0.9.115. A step whose number is stored as text re-opened with only the
  generic reason; it now gives the stored-text line.
- **Align refused photon data with a Z axis** — a photon Z stack over time
  (photon data made from XYTt into XYZt and appended in T) had no 3-D
  alignment and no 2-D one either: the message said to split it along z and
  align each plane, which corrects each plane's x-y drift alone and never a z
  shift. Every version to 0.9.115 (increment 67 on). From 0.9.116 (Align 2.2.0)
  photon data with planes is aligned along time, along z and as whole volumes,
  each photon moved by whole voxels, the decay untouched. Its dialog's shift plot
  drew dx and dy only; from 0.9.117 it draws dz too with *3-D* on.
- **A reversible operator by hand and in a batch gave different items** — Flip,
  Shift, Rotate 90° and Permute changed the item in place from their dialogs (a
  prompt offered a new `<name>_edit` when the item had derived items), and made a
  new child with the input's name unchanged in a batch; no door tagged the name.
  Every version to 0.9.116. From 0.9.117 every door makes a new item named with
  the step's tag (`<name>_flip`, `_shift`, `_rot90`, `_permute`), the original
  untouched, its step recorded (a batch's child had none, and a reversible step
  after another step changed that step's result in the lane). Through a trial
  set Rotate 90°'s tag was `_rotate90`; it is `_rot90`. A batch over files with
  a reversible step now leaves the imported item beside the new one, as an
  irreversible step does.
- **The A/B link did not carry z between a photon item and an image**, and their
  labels disagreed (`Z` beside `z`): photon data fell back to capitals and the
  link matched a dimension by its label's text. Every version to 0.9.116. From
  0.9.117 both kinds name an unlabelled axis `x y z T t ch` and the link matches
  a dimension by its axis. A link turned on in 0.9.116 or older on a labelled
  axis (`T (ms)`, `z (µm)`, a photon item's `Z`, `channel`) came back off in
  0.9.117 (the review of 162c–162e, L1: 0 of 13); from 0.9.118 it is carried over
  to its axis when the viewer starts, and a parameter or generic axis is keyed
  `~` and its label, so a parameter axis labelled `t` or `z` is not that role's.
- **A trial set imported into a session that already held items named the
  session's items**: the set carries the exporting session's ids, and every import
  route — the File ▸ Import and drag-and-drop imports, the ImportItems step, a
  batch file lane and the command line — added the items without pointing the set
  at them. The kit's `trials` came into Kai's session as three of his own items
  (the 162c–162e viewer cell), and Flip on it opened on one of them; a batch's
  merge then wrote those items' uuids into the set, so a saved session kept them.
  Every version since trial sets (0.2.101). Fixed in 0.9.118: an import points the
  set at its own file's items (`io::add_imported_items`), at every route.
- **A file imported twice: both sets came to name one mix of the two copies**
  after the session was saved and reopened, after an Import Subtree beside them,
  or when the store was exported and imported again (the review of 162f, M1): the
  second copy kept the first's uuids, and every store-wide resolve picked one item
  per uuid. 0.9.118 and older. Fixed in 0.9.119 (Kai: "new id"): a copy gets a
  uuid of its own, an import re-points by the id and uuid its file gave each item,
  and a session that already holds two copies keeps each set's own.
- **Fixed in 0.9.119, from the review of 162f**: a stopped *Apply* of an operation
  that never asks whether it was stopped (at least 18: Intensity, MCS, FCS,
  PSLocalisation and 13 others that run headless, and Arithmetic in its dialog)
  was kept in the tree; now nothing of a stopped run is
  kept, and the log says it was stopped. Also: a dialog drew a button as its
  default (36 of 57); Return ticked a focused check box; *Apply — update tree*
  after a *Calculate* said nothing in the log, and the Output panel kept the first
  Apply's rows; a batch lane's set whose trials were not in its file went on
  without a word; a deletion as the lane's last step was warned of; a trial set
  with nothing to do did not say a number was held as text; an A/B link saved on
  an axis label no role is read from (FluxMap's `wave`) was lost; PSDiffusion
  2-D opened on a 1-D result whose parameters held the word `point_source_2d`.
- **Fixed in 0.9.120, from the review of 162f-b**: a batch lane's merge gave its
  copies uuids of their own but left a copied source's ROI mirrored from a copied
  result naming the session's original (so deleting the merged result kept it,
  and deleting the original dropped it); deleting items was about twice as slow
  in a store of thousands (the look for a second holder of a uuid ran on every
  delete; now only in a session saved before 0.9.119 that holds one); a
  double-click on a 1-D PSDiffusion result whose parameters held the word
  `point_source_2d` opened the 2-D analyser; a Close or Esc during a run left a
  dialog's live preview item behind (Filter, Shading; older); the lane warning
  said "(not in the file)" where there was no file, and a lane of a session set
  missing a trial said nothing to a mapped step; a selection that kept a set and
  not its trials emptied it without a word (older); the Output panel could
  describe two items at once (older) — it now describes panel A's item.
- **Fixed in 0.9.121, from the review of 162f-c**: EditTrialSet's `remove` was
  warned of as a set that "lost" a trial from the lane, in every lane, though the
  item stays (a trial is now lost only when its item leaves the lane), and the
  "goes on with the N left" count took in a trial that was never in the file; an
  edit in the metadata panel wrote that item's Dimensions and Note into the Output
  panel under panel A's name; a single value activated with panel B focused was
  shown nowhere (the log now always has it); with a trial set shown in A the
  *Active item* row named the trial, not the set an operation opened would run on;
  after *New Session* an item with the old one's id had its value go unsaid; and,
  older, the *Projection* row kept "XY" after a 1-D curve, the Output panel kept
  describing panel A's item after it was deleted, a dialog stopped and closed in
  the middle of a run was rejected twice, and GaussFit's and LinFit's close skipped
  the dialogs' common teardown.
- **Smaller ones fixed in 0.9.115**: Phasor's map list was empty after a direct
  *Apply* (no *Calculate* before it); an empty text the step gives for a key with
  no default (ImEntropy's `y`) was sent.
- **Not closed** — *Barycentric Mapping*'s plot widths follow the window's
  history: at the same 2 035 × 1 253 the (g, s) plot is 1 280, 1 207, 1 071 or
  1 256 px wide by the way the window got there (its height depends on the caps
  through the layout, so there is more than one settled state). The shapes stay
  within the rule; only the width differs.
- **Radial Profile re-opened on a Batch-window step** read the step's `origin_x` /
  `origin_y` −1 ("use `origin`") as a custom centre clamped to (0, 0), said
  "restored", and *Apply — update tree* rewrote the profile round the image's
  corner with no question; a ring width outside the dialog's range (on a small
  image, the operation's default 1 µm) was clamped under "restored"; an explicit
  origin lost to `origin: max` / `centroid`; one explicit coordinate with the
  other −1 was taken as a centre; in 3-D a centre whose Z is not the viewer's Z
  slab centre was "restored". Every version to 0.9.113 (the "Fixed in 0.9.111"
  below covers a key the step leaves out, not these). Fixed in 0.9.114.
- **RT re-opened on a Batch-window step** read `fit_t0_ns` / `fit_t1_ns` −1
  ("automatic") as a window from 0 to 0; *Apply — update tree* failed "the fit
  window ends before it starts". Fixed in 0.9.114.
- **A recorded setting the form cannot take was "restored"**: Phasor's
  `tau_model`, `integrate` and `output`; PS Localisation's `plane`, `channel`,
  `fix_centre`, `noise_floor`, `noise_k` and `skip_k`; Radial Profile's
  `val_lb` / `val_ub`; Line Profile's end points `x0`, `y0`, `x1`, `y1` with no
  polyline. *Apply — update tree* recomputed them at the operation's defaults,
  with no question (Phasor through the launcher in every version; through its
  own Data list in 0.9.110). Fixed in 0.9.111 for those dialogs: such a
  recording is "Not fully restored" and the banner names the setting; the
  update asks. The class was open in other dialogs: RT's AB-plot (its reference
  point, rotor choice and β), dF_R / NTC / YTfit (`bin_x`, `bin_y`), Detrend (its
  bleach keys), PS Diffusion (`roi_*`), Align, FRAP, ScanReconstruct and PS
  Diffusion 2-D — fixed in 0.9.114 (the ReopenFromResult chapter lists the keys).
  **Not closed**: Line Profile rounds `hw` to its box (1.75 → 1.8) and RT phasor
  holds `n_immersion` at its box's limit, under "restored"; a dialog not checked
  may drop a key too.
- **An unparseable recording** (a hand-edited step that is not JSON) re-opens
  with no banner, and in the twelve dialogs that fill from the bare step the
  form is reset to it first; on a move between results the previous result's
  banner can stay up. Seen by reading the code (the review of 160f, L4); not
  changed.
- **A moved update does not keep the response it ran on** (RT, RT phasor,
  Exp Fit, NC-PCA): a dialog pointed at another item while its *Apply —
  update tree* computed updates the result it was started on (0.9.108) but
  skips keeping the response on that result's item (0.9.107 kept it on the
  NEW item, which was wrong). Seen by reading the code (the review of
  160d); apply again from the result to keep it. Not changed.
- **A Cancel that reaches an operation too late** (the operation finished,
  or does not look at the cancel while it runs — PS Localisation and Review
  Events on a small item): the dialog treats the run as cancelled, and the
  result it made stays in the session without being shown until the tree is
  next refreshed. Seen by 160d's sweep; older; not changed. (A close asked
  during such a run closes the dialog when the run ends since 0.9.109; it
  stayed open.)
- **`bin_radius` beyond 2 147 483 647, or given as a string or a boolean**, is
  read by the shared `param_int` without a word: 4 294 967 297 runs radius 1,
  `"3"` and `true` run unbinned. Every operation; the note and the dialog say
  what ran. Not changed.
- **Phasor's Neighbourhood bin box does not take the viewer's cursor bin when
  the dialog opens** — it does at the first click on a pixel (a change of
  the viewer's bin alone does not reach it); Exp Fit's is the same while no
  pixel has been clicked. Gated Intensity's does since 0.9.106. With
  Phasor's dialog on the design.
- **Bin on photon data whose photons carry a routing channel the item has no
  axis for** keeps channel 0 alone. Seen on `cell1_c17.spc` imported with no
  `.set` (geometry estimated, no channel axis): 37 005 photons on channel 0
  and 126 933 on channel 1; Gated Intensity counts both in the one plane, Bin 3 × 3 returns 37 002 photons. Found by 160's
  measurements; not changed there. Until it is, look at the photon count in
  Bin's result on such a file.
- **NTC, `peak_mode` `per_pixel` with `peak_smooth`: an image and the same
  photons differ in pixels whose peak is at an edge of the peak search** — the
  photons are smoothed over the search's own bins, an image over the whole
  axis. Set the search clear of the pulse on both sides.
- **NTC, `peak_mode` `per_pixel` with no end given for the peak search, on a
  decay axis of more than about 512 bins**: the search covers 256 bins (the
  photon path keeps a search histogram for every pixel), so a pulse later
  than that is missed and the peaks found are not the pulse's. The result's
  note and the batch lane say so when the summed decay's largest bin lies
  beyond the search. Set the search's end (`peak_search_t1_ns`, the dialog's
  *Peak search interval*).
- **NTC's `pre_rise` background is a rule for one pulse on a flat floor**: a
  rise that takes most of the bins before the peak, or an earlier pulse,
  gives bins that are not the floor. They are in the result's note and drawn
  on the dialog's decay (*bg*); give the floor as a `value` there.
- **Exp Fit's and NTC's dialogs on a laptop screen**: the content is taller
  than the screen (NTC's about 1 420 px), so the dialog scrolls and the
  source's picture and the map are not seen whole together. On a movie the
  map pane's frame picker is its own and starts at the first frame, while the
  source's picture and the decay follow the main viewer's. (The pane's Channel
  selector follows the decay's channel since 0.9.102.)
- **Barycentric Mapping on a multi-channel image, the direct form** (the
  channels as the components; no endmember spectra added): the map is the
  operation's unmix against unit endmembers at `sum_weight` 1, and on raw
  counts that is not each channel's share of the pixel's sum: the Σ = 1 row
  takes the same amount off every channel and clips the smallest. How far
  depends on the data — on three or four windows of an SPC-830 image's decay a
  third of the values are 0 or 1; on two detectors' counts every pixel is 0 or
  1 on one file (`cell1-para_045.sdt`) and the shares stretched (0.42 – 0.55
  for 0.46 – 0.53) on another (`cell1_-075um.sdt`). Since 0.9.101
  the dialog's preview is that map (Kai, 2026-11-17: "preview follow the
  map"; until then it showed the shares). The result's note and the batch
  lane say that the pixels lie outside the endmembers. Adding `"sum_weight": 0`
  to the step (a macro, the Batch window; the form has no box for it) gives
  the shares. Kai ruled on 2026-11-18, on 158b's measurements (the map is
  twice the share less a half for two channels, twice the share less a third
  for three, clipped at 0 and 1): **left as it is** — `sum_weight` stays 1 for
  every form, and `"sum_weight": 0` in a macro or the Batch window gives the
  shares.
- **NC-PCA and the FIR** (0.9.103, NCPCA 3.1.0). With no FIR given or kept
  the step reads its components with a Gaussian fitted to the summed decay
  (Kai's ruling C3). Where the instrument's response has a tail the lifetimes
  so read are too long: 4.8 ns for the 3.1 ns the foil gives on
  `cell1_-075um.sdt`, and 1.5 / 3.2 for 1.0 / 3.3 ns on the twin behind the
  foil's shape. The note gives the reduced χ² of the fit that placed the
  response and says "that fit is poor" at 50 or more — but on that file the
  foil's own placing fit is as poor (249 against the Gaussian's 252), so the
  number does not tell which response is right: where the instrument's
  response is not known to be Gaussian, give the measured FIR. The scores, the
  loadings and the scree do not depend on the FIR. Under a fixed `basis` only
  the mean is read (the components are not the item's). Also: since 0.9.104 (NCPCA 3.2.0) an item of more than
  one channel is read channel by channel, each with its own FIR, and its note
  says a component may be the difference between the channels; a channel's
  components are the ONE analysis's as that channel's decays follow them, not
  the components the channel would have alone. Since 0.9.104 a component is
  read (its two ends, its line, its points) only where the variance of its
  scores - in a channel, that channel's - is at least `min_over_noise` times
  (1.5 by default; 0 = every component) what the
  Poisson noise of the photon counts gives a component that is only noise:
  the note gives the number for each, and a result made before 0.9.104 shows
  the ends of every component, noise or not. The estimate takes the values to
  be photon counts; data that were scaled or averaged are not, and there
  `noise_type` variance holds the scores against the components that are only
  noise instead. How much is read depends on the binning (on
  `cell1_-075um.sdt` block 0, PC1: 0.96 times unbinned, 1.18 binned 8 x 8,
  1.83 at 16 x 16) - but the shift
  GIVEN (`irf_shift_mode` off) is one value for every channel, and the dialog
  has two FIR rows for an item of two channels only (on more, one row: the
  item's kept responses still serve each channel, a pick is one FIR for all);
  a perpendicular
  detector's block has a rising term and its fitted shift is not reliable
  (+0.68 bin where the pair's is −0.11: `irf_shift_mode` off, or the shift
  given); the decay axis is taken as the laser period (no `t_rep_ns`); the
  unrecorded ends of the axis count as zeros, in the phasor points (a few per
  cent on the long lifetime, as RT phasor's) and in the deconvolution (the
  curves are off near the ends of the recorded stretch; bins that are not a
  decay hold no value). The readings are an item since 0.9.104
  (`phasor_points`), and the dialog has the FIR's rows, the phasor plot of the
  points and the deconvolved curves. **The NC-PCA dialog** (0.9.104): Region
  (source) takes one ROI (a re-opened step holding several runs with them as
  recorded until a row is picked; several regions can no longer be marked at
  once in the scatter, and Unmix is seeded from the staged components only);
  "Apply - update tree" updates the inspected result only when the new run
  gives the same set of items (a component more or fewer, the deconvolved or
  the points item coming or going: a new result beside the old); moving the
  Data item box while a Calculate runs leaves that run's preview in the dialog
  (every analyser dialog's; Calculate again); a pick in a FIR row is written on the data
  item, as in RT and Exp Fit; the content is about 1 320 x 1 300 px and scrolls
  on a laptop screen; in the phasor plot the labels of points that lie close
  overlap.
- **Barycentric Mapping's dialog** (0.9.102): the source's picture needs the
  image the coordinates were made from in the session, on the map's grid — a
  phasor map loaded without it has no picture (regions can still be drawn on
  the main viewer). Region (source) takes one ROI (a step holding several
  keeps them, named under the components table). The live map's regions are
  copied to the result an Apply makes; drawn after that Apply they stay with
  the live map until the next one. On a laptop screen the dialog scrolls.
  While the dialog is open its live map is an item of the session (hidden
  from the tree, never saved): opening the dialog marks the session changed
  (the Quit reminder, the next autosave), and the item — named after the
  component shown, "C1 fraction" — is listed where such items are not
  filtered (the Metadata panel's selector, the Batch window's item list,
  other dialogs' *Data item* boxes). The same holds for every analyser's
  Calculate preview and for Filter's and Shading's live plane. With four
  endmembers or more on a large image the preview takes every n-th pixel:
  the picture, a region's edge on it and the cursor's reading are right to
  that spacing; the map Apply makes is per pixel.
- **Item-to-item arithmetic** is done in two steps: *Append* the two items with
  `role: CHANNEL`, then *Arithmetic* with `d(0)`, `d(1)`. A worked macro is in
  `manual/FIMAS_Manual_BatchProcessor.md`. The Arithmetic dialog has no two-item form.
- **Gauss Fit / Linear Fit along x, y or z on a photon movie** sum the frames first; an image
  of the same data is fitted frame by frame.
- **The event finders' footprints** (0.9.45: every event written as an ROI with its table) are
  discs, pixels, x intervals or the run's regions: a wave's or a dendrite's shape is a disc of
  its half-maximum area until the event plan's space-time objects. On a movie the per-pixel
  finders (Eventfinder, PeakDetect element by element) give each pixel its own footprint by
  default — a release over several pixels is several footprints (Eventfinder2D gives one per
  release); since 0.9.49 `footprint: covered` joins the adjacent pixels whose events overlap in
  time into one event and outlines them as one polygon (a hole inside it counted in — the
  outline is the boundary, not the pixels' mask). A run with more footprints than
  `max_event_rois` writes none; each footprint costs a session about 6 KB and 0.4 ms of every
  save, twice (the table and the item it is shown on). Its default is auto (0.9.49: one per
  pixel of the field, at most 20 000; it was 2 000 — a table made before 0.9.49 and re-derived
  without the key runs at auto, so a run that wrote none under 2 000 may write footprints now,
  and 20 000 of them cost a session about 230 MB and 16 s of every save). The viewer copies the
  footprints onto the searched item after Apply (through a trial set: onto each trial), a
  re-tune, a re-applied node or a batch merged into the session, and a refresh re-makes a group
  that is still there (a group the user deleted stays deleted); a batch over files carries them on
  its tables only. The dialogs' region lists show a table's footprints as one entry (0.9.49), the
  footprints themselves only while they are 20 or fewer.
- **Eventfinder2D's matched method** (0.9.50, `method: matched`) is a linear filter, and it reads what
  a linear filter reads. A slow transient inside its baseline window — a recording settling over its
  first half second, a stimulus artefact — is an object to it, with `duration` at the bank's slowest
  decay (the longest kernel integrates the most): on Kai's DF0163 reconstruction it reports 8–26 objects
  in the first 0.55 s that the template method, whose fit has a local baseline, does not — judge them in
  the viewer, shorten `baseline_window_ms` or `max_decay_ms` to lose them. Its null is the sign-flipped
  data (noise alone is symmetric; a dip is a null object), so a strong negative structure raises the
  threshold for everything up to the null's top objects — above them the null's fitted tail (on at least 10
  objects since 0.9.64) sets the bar, so a lone dip does not; the note's "the null's strongest object" says what
  was there. `polarity: both`
  runs each polarity on its own null and merges. A train faster than the bank's decays comes out pulse by
  pulse while each pulse stands above the one before's decline (the kit's 20 Hz train does); a weaker
  pulse riding on a stronger one's tail, within the bank's slowest decay, is merged into it at stage 2
  and resolved by the kinetics (0.9.51, `kinetics`, on by default: the template fit on the object's
  footprint trace; a pulse the fit cannot separate either — within the kernel's half-width of the
  stronger — stays one row). With the kinetics every `amplitude` is the fit's on the footprint's MEAN
  trace, lower than the strongest pixel's by the footprint's shape (a Gaussian spot's half-maximum region
  averages about 0.7 of its peak); with `kinetics: false` the raw excess at the strongest pixel over the
  kernel's span (in a train, the train's). An object whose footprint trace fits nothing at a t of 3 keeps
  the kernel's shape (`fit_t` blank) — on a hard recording many rows may (DF0163's reconstruction: 6 of its
  15 first-half-second objects fit at a t of 3 — they are not the bank's transients). A merged pulse earns its
  row at `fit_criterion` (6): on a slow bank the fit as a sum still offers a secondary template near a strong
  transient at t 7–10 (MUnit_2's boutons) — the review place is where to judge them. A propagating object's
  `T` stays its earliest onset (the onset map's zero); the fit's onset on its mean trace is later by the
  front's crossing. The kinetics cost one template sweep per object over its window: a slow bank (decays of
  seconds) on a 16 ms movie is about a second per object. The onset map (`onset_map`) writes one plane per object (at most 1 000; the note says when it
  stopped): on a movie of a thousand spots that is a thousand planes of the field — turn it on for waves.
  `footprints_first` (sites first) runs the template detector over the WHOLE recording per site: a few
  sites are seconds, hundreds are minutes; its rows' `criterion` / `threshold` / `p_false` are that
  detector's t, bar and reversed null, not the objects' z (the note says so). `output: map` is refused
  (the maps are *Bin to grid* on the table, or `onset_map`). A movie shorter than every kernel of the bank is refused ("every template
  is longer than the recording"). The run holds about 14 bytes per voxel (22 with `polarity: both`) beyond
  the input: a 512² × 5 000-frame movie needs 18–29 GB — bin or crop first (a failure to allocate is a
  failed run with no better word). The suppression of one event seen again scans objects within the longest
  kernel's length of each other; the 4.7 s measured is 128² × 1000 frames on two cores.
- **The event finders' minimum half-width** (Eventfinder, Eventfinder2D; default 5 ms) applies only at 3
  frames or more: on frames slower than 1.67 ms (Kai's 2 ms line scans, a 16 ms resonant movie) the default is
  ignored, and the dialog says so beside the box, in amber (0.9.48). The default is kept rather than moved to 3
  frames, which on 2 ms frames would refuse fast iGluSnFR events (a 1 ms rise and 5 ms decay has a half-width of
  about 3.5 ms) — set it yourself where a longer bound is right. **A rise range** (`max_rise_ms`, 0.9.48) adds a
  sweep per rise and decay: the time grows with the number of templates the run's note counts (a ladder
  is at most 64 rungs, spread over the bounds; a rise that samples as the one before it is swept once), and the
  dialog's live trace waits for Calculate once samples × templates pass about 160 000. **With a rise range the
  null control reads high on real events**: it runs the same bank on the data reversed in time, where the
  slow-rise templates match real events played backwards (a decay reads as a slow rise) — on pure noise the
  range adds almost nothing, on event-rich data `p_false` and the note's share "explainable by noise" rise
  (the review's synthetic movie of real events only: ~52 % → ~76 %; Kai's DF0163 reconstruction after Detrend,
  Eventfinder2D, rises 1 → 1–16 ms: the control's count 5 → 11, `p_false` p50 0.27 → 0.60). The run's note says
  so; read the criterion too. A null that real one-sided events do not feed (the sign flipped) is the two-stage
  detection's (E2).
- **A template's onset with a rise under a frame**: the template rises from 0 at its first sample, so a rise
  under a frame is a step one sample late, and a rise of 0 a step at once — the same event matched by the two
  reports onsets a frame apart. Pre-144, now visible in a rise range that starts at 0.
- **A value label carried to derived results**: an operation's result keeps its input's value label and unit
  unless the operation names its own, so since 0.9.48 (dF_R names its result ΔF/F0) e.g. ImEntropy of a dF_R
  result says "ΔF/F0 (ratio)". The labels of the event finders' tables are their columns' units (right).
- **Extract Events (EventExtract, 0.9.46; 1.1.0 in 0.9.47; 1.4.0 in 0.9.63)** reads each event on the item its table was found on
  (or `source_up` steps above it): a batch lane over an event table alone has no movie to read and
  is refused — put the step after the finder in the same pipeline. Its dialog is the operation's
  parameter form: the windows default to 10 frames before the onset and three times each row's decay
  after its peak (at least 10 frames) until you set them (the boxes show "auto", the note says AUTO);
  weak events are left out unless `keep_weak` is ticked (the note counts them) — a result made before
  0.9.47 kept them, and re-running its step leaves them out and renumbers `id` unless you tick it; weak is
  decided on the window's noise against the bar `weak_sd` (0.9.63; 5 noise SDs of the 3-sample average by
  default, 0 = no event is weak), so longer windows leave out more of a hard recording's events (DF0163's
  reconstruction at 50 / 100 ms: 14 of 15 matched objects, 13 of 15 with the automatic windows), and on an
  iGlu spiral reconstruction most of the finder's rows at the events Kai marked by eye read 2–4 SDs (the bar of 5
  kept 1 of 12 template rows, 3 kept 7, four at his marks) — lower the bar or tick
  `keep_weak` there; a weak event left out is not fitted or localised (0.9.63: nothing read it, so a run
  over a table of mostly weak rows is faster, not different); the regions for `footprint: rois` and
  `background: roi` are ticked from the movie's ROIs (the batch window takes them as ROI JSON). A
  per-pixel event's footprint on a movie is its pixel (see above): read a disc (`footprint: disc`)
  to read a release over its neighbourhood. dF/F0 needs a positive F0 above its noise: on an
  electrophysiology trace, and where the background is as bright as the footprint, read `dF`. The
  missing-sample rule keeps a reconstructed scan's baseline flat where a cell drops in and out, but
  during an event such a cell's share still moves the mean a little (each pixel is referred to its
  own baseline additively). The kinetics are rules on samples, with noise margins: the peak is the
  largest sample of the event's first excursion (on noisy data above the true peak, so the
  half-width reads short — `fit_peak` and the fit's rise and decay are not biased by it; a weak
  event's (`weak` 1, with `keep_weak`), its excursion not clear of the noise, is the largest sample near the finder's
  peak: where among those samples is the noise's choice); the rules count samples and noise SDs of
  white noise — on a filtered trace their margins are smaller than they say; an event
  ends at the next event of its table inside its footprint, or where the trace rises again above
  half its peak by three noise SDs (another event the table does not have) — a second event weaker
  than that, or one starting before the first has fallen below half (`peak_cut`), is read with it;
  an event's F0 is the frames before its own onset, so an event on another's tail reads a raised
  F0 (`neighbours`) — on a train closer than the pre window, the previous pulse's peak (set
  `pre_ms` shorter than the gaps). With the auto window on a slow indicator most events are
  `peak_cut` (3 × the finder's template decay says nothing of a GCaMP decay): set `post_ms`. Rows of a line scan's footprint are one event when one starts before another
  has peaked, each pixel once: a weak edge row whose finder wrote a late peak can join the next
  event at a pixel the first did not have, and a pixel's re-trigger within one event is read as an
  event of its own (rare: DF0163's line, 893 rows, 892 events). An event table with no item it was made from in the
  session (an imported table, a hand-made one without a parent) has nothing to be read on. The region pickers
  list the movie's ROIs and every footprint of its event tables (thousands on a busy movie).
- **Detrend's whole-frame rule on a fast rhythm** (2.3.0): a rhythm of a few frames on every pixel can pass the rule
  at its extremes — about one frame in 4 000 on a 5 % ripple of 7.3 frames, none on white noise — and since 2.3.0
  a flagged whole frame is written missing by default (the detectors bridge it). `frame_action: flag` keeps it.
- **Align's jump repair and bad frames** (2.1.0): a run of wrong slices is mended in full up to about 12 slices
  (13–14 in part; longer not — the shift track is the median of the ±15 slices around, so a longer run is the
  track). Only detection against a fixed reference is repaired — not `reference: previous` (a wrong pair there is a
  step in every later frame), `volume`, a table you give or landmarks: a wrong entry of a given table is named
  (`frames_off_table`), not mended. The bad-frame rule runs along time on 8 frames or more, not on a Z stack's planes.
  Photon data cannot hold a missing frame: a bad frame's photons are dropped, and a reader of counts sees an empty
  frame (0) — `bad_frames: keep` on photon data if that matters.
- **Eventfinder2D's matched method on an event-rich movie: the bar rests on the null's top objects, which are the
  events' own other sides.** The sign-flip null holds the events' negative sides (a wave's return to baseline is a
  rise to it): on an in-vivo movie (Kai's MUnit_1, aligned, detrended, binned 4 × 4) 39 of the 94 null objects lay
  inside a stronger forward object's footprint and time (151, measured), the tail fitted on them read a wide spread
  (e-folding every 78–82 z) and the bar came to 454 for 4 objects where the null without them gives 180–210 for 8–9;
  the rows went 10 / 0 / 12 between three versions of Align that placed a few frames 2 px apart, and the same movie
  through the current Align (its jump repair) has a 15-object null and a bar of 124 for 4 (286 for 2 until 0.9.64,
  when the tail stood on one object — since 0.9.64 on at least 10, at most half the null). The detector cannot tell
  an event's flip from noise without the events, so the bar there is the events' as much as the noise's. Read
  `p_false` and the note's tail line (it says how many objects the tail stands on and warns under 20); `fdr: 0` (a
  fixed z, `criterion`) holds still between recordings. **Stage 2 is a function of the data alone since 0.9.65** (152):
  the join's unions are tried strongest link first and the suppression's "shares a pixel" reads the stronger object's
  own pixels, so the same movie mirrored in x or y gives the mirrored objects (to the z volume's float noise: stage 1's
  sums run the other way, and two near-equal links can swap — on the slow bank a wave's interior, a centroid's third
  decimal). Until 0.9.64 both followed the pixel
  order — the join's refusals (a pixel firing twice is two events) and the suppression's chain (a merge extended the
  pixels a later candidate could share) — so a table depended on the build's sort (0.9.63: the dialog on Windows and
  the bare step in the Linux sandbox differed by one object of 15 on DF0163's reconstruction) and then on the field's
  orientation (0.9.64: MUnit_1's 4 objects became 0 or 3 mirrored; the reconstruction kept 15 with one exchanged). The
  rows a wave movie gives at 0.9.65 differ from 0.9.64's (the "before 0.9.65" row below): on MUnit_1 (Kai's item) 4
  objects / 8 rows → 3 / 7, the 721-z wave of 20.03 s read on 120 px for 1 673 (the strongest-first unions hand a
  wave's pixels to the component its strongest link joins); on DF0163's reconstruction 15 → 15 with 12 in common.
  **Since 0.9.66** (152b) "shares a pixel" means one of the stronger object's own pixels or a 4-neighbour of one (the
  set fixed before any merge, so still no chain): a weaker object whose pixels abut the stronger one's without overlap,
  within the time gates, is the stronger one's — the one- or two-pixel fragment the join refused beside an event's edge
  above all, which at 0.9.65 stood as a row (two of the reconstruction's fifteen: 13 rows at the same bar now; on a
  seeded scene of 300 transients the rows matching no event 62 of 320 → 35 of 292). The null's objects merge the same
  way, so every matched table's null count and `p_false` move (MUnit_1's rows and bars stand: 7 at 487, 5 at 139; its
  nulls 24 → 18 and 46 → 30, one resolved pulse's `criterion` 78 → 56).
- **The detectors' bridge over a missing sample** (Eventfinder 2.13.0, Eventfinder2D 2.17.0's template method,
  PeakDetect 2.5.0): a missing sample is bridged between its neighbours with the trace's own noise (a deterministic
  draw), and no row is placed on a bridged sample. PeakDetect still finds a few per cent more noise peaks around
  missing frames than the same frames re-drawn would give (the kit's event movie with two missing frames: 1 231 rows
  against 1 170–1 183) — a peak beside a bridged sample is kept. A trace with no finite sample is left as it is.
- **Missing samples in the reductions** (0.9.57, 149b): Bin, the picture's projections and traces, the decay
  samplers, ROI Extract and the ROI Manager, dF_R's windows and region traces, Arithmetic's baseline, AdaptiveBin,
  LineProfile and Align's detection images leave a missing sample (NaN) out; a sum over a partly missing set is the
  measured samples' sum by default, so a window on a moving edge band steps with its coverage — Bin's and ROI
  Extract's `partial: scaled` (and the picture's *Sum\** projection) keep the level; dF_R reads its windows scaled by
  default (Kai, 2026-11-02: ΔF/F₀ is a ratio to the window's own baseline), `partial: measured` the option. Since
  0.9.58 (149b2) the analysers' pools and decays too: the FLIM fitters' and GatedInt's `bin_radius` (RowBoxBinner),
  the `NeighbourhoodView` pools (LinFit, GaussFit, YTfit, the fitters' z / frame bins), NTC's, ExpFit's and RT's
  whole-image decays, Phasor's summed axes, RT's pools, gate map and background, GatedInt's summed gate,
  RadialProf's summed axes, the tubeness of SpineBouton and Reconstruct, Barycentric's dialog and the volume view
  (a missing voxel drawn empty); and **a fit fed a missing sample fails** (NaN) instead of reporting its starting
  value as the fit. A decay with a missing bin is not fitted (ExpFit, RT): the fit cannot leave a bin out. SpineBouton's
  and Reconstruct's mask still count a missing pixel as background, so a gap across a neurite splits it. Since
  0.9.59 (149b3) PSLocalisation's interval mode, FRAP (its background, region curve, noise, bleach guess, fits and
  map) and PSDiffusion (1-D / 2-D: the trace searches, baseline and source profiles, the trial average, the joint
  fit) too; FRAP's map writes NaN, not its seed, where a pixel's fit fails. Since 0.9.60 (149b4) DiffusionMap,
  FluxMap and RICS too — each read a missing sample as 0 before its filters / FFT (a hole of 0 bent every derivative
  within 3.5 σ of it, a band's end was an upstroke in FluxMap's front mode, a dark hole sat in every RICS
  correlation): for the derivative filters a missing sample is replaced by the local quadratic fit of the measured
  samples around it (the kernels' own model), RICS correlates each frame's measured pixels with their own pair
  counts. Every analyser now leaves a missing sample out. **Left:** beside a gap DiffusionMap's and the flow's
  derivatives are one-sided and 4–7 × noisier (in sd) than the errors-in-variables correction assumes, so D reads
  low within 3.5 σ_s of a band (measured on white noise; the DiffusionMap manual has the numbers) — a per-pixel
  noise gain would mend it; and beside a missing frame the noise variance's two-point difference carries the
  signal's drift, so the correction can switch off there (quality 0 in those two frames). PS Diffusion 2-D's
  per-frame widths read a spot whose tail lies on missing pixels, or past the field's edge, as cut — since 0.9.61
  (149b5) a frame whose fit saw less than `support_min` (0.9) of the spot is flagged (`support_seen` per bin, `n_cut`)
  and the lines without the flagged frames reported beside the headline (`D_iso_uncut`), the headline unchanged. On a
  small field the cloud fills (DF0086's 20 × 22 spiral) every frame is flagged, rightly: read `D_glob`. Since 0.9.62
  (149c) *Scan Reconstruct* writes a cell no sample reached as missing at the source (it read 0; the row below).
- **Detrend on an analog detector's channel** (a PMT line or movie): arPLS sits under the
  photon pulses, so about 3 % of a 35 % bleach of the signal stays; the running mean
  (`bleach: mean`) removes it all. The black level is estimated only where the noise law's
  zero can be trusted — not with a background of pixels at the offset itself, a law read over
  a narrow range, or a reconstruction's empty cells: there it is 0 and the note says why; set
  `black_level: value`. A movie aligned with zero-padding (Align before 2.1.0, or `pad: zero`) is NaN where
  its zero frames make the baseline undefined (0.7 % on an in-vivo movie); Align 2.1.0's default writes the band a
  shift uncovers missing (NaN), and repairs the false peaks that put whole frames there. Beyond the band, on
  MUnit_1 aligned at frame 0 with a 60-s bleach scale, 0.37 % of the samples come out missing "where the correction
  was undefined": whole bright pixels whose values swing between the black level and ~1 000 from frame to frame (the
  detector's photon pulses) — their baseline under its floor in every frame, or for the first 67 (measured in 149b;
  not changed yet). A binned movie reads such a block partly since 0.9.57, and steps where the pixel comes back. The note's warning that a baseline follows slow changes is a warning: the
  scale (`bleach_scale`, 112 frames by default) stays yours. On a bright pulse channel
  (several photon pulses a sample, an in-vivo PMT movie) the glitches flagged are mostly the
  pulses' own tail (58 122 on one channel; flagged only, the data left alone by default); so are
  they in a field of one intensity whose pulses are near the electronic noise, very dim or about
  one a sample and more (up to 0.8 % of the samples). A
  `value` black level is every channel's: a channel whose data sit below it is said in the
  note — correct channels of different offsets one at a time, or estimate.
- **Event Finder, one long trace:** the time has a term in the square of the number of events
  (about half a minute at 40 000 events). A movie is not affected.
- **Event Finder / 2D Event Finder, `p_false` on event-dense recordings:** the null control is
  the same data reversed in time, and a real event reversed can still pass a template where
  events are dense (an e-phys recording of many minis, pCLAMP's MINIS01: 687 rows against 452
  in the control — 638 before 0.9.42).
  There `p_false` overstates the noise; read the criterion with it. A null for one-sided events
  that real events do not feed is part of the planned two-stage detection.
- **PSDiffusion's σ² model (spreading) reads low with its window left automatic** — the
  default model before 0.9.155 (PSDiffusion 2.6.0); a σ² step still does.
  It then fits σ²(t) over the whole recording — the frames before the release and the late
  frames in which the spot is wider than the line. On the kit's point source (D = 40 µm²/s),
  on a line through the source: 19 when faint, 27 when bright, where *Point-source C(r,t)*
  reads 39.6–39.9 and PS Diffusion 2-D on the frames 40–43. The result warns when σ²(t) is
  not a rising line, and (0.2.163) when its window starts before the release it can find;
  a window that only runs too late is not warned about. For a point release choose
  *Point-source C(r,t)*, or set the fit window (a rectangle on the kymograph). The table is
  in `manual/FIMAS_Manual_PSDiffusion.md`.
- **PSDiffusion, a line that misses the source:** the amplitude-tied point-source model reads
  low by 1–3 % at a quarter of a micron from a source of σ₀ 0.5 µm, 5–8 % at half a micron,
  10–20 % at one. *Amplitude tie* off does not depend on where the line is (and is noisier).
- **PS Diffusion 2-D has two models, and from 0.2.165 the default is the point-source model
  C(r, t)** (the end user's ruling). The covariance (σ²) model — a free Gaussian per frame, D
  the slope of the widths, the only model until 0.2.164 — has no width to measure on a faint
  movie, a long one, or a frame not much larger than the spot: a 26 × 27 px frame over 200
  frames reads 15 ± 8 for a true 40 with everything on automatic, and over 1450 frames its
  tensor has a negative principal value (it says so), where the point-source model reads
  39.5 ± 2.3 from its D·t line and 39.8 ± 0.7 from the whole window. **A number that moves:** a
  macro or pipeline step that names no `mode` was the σ² model and is the point-source model
  now — add `"mode":"spread"` to keep it. A *result* made before re-opens on the σ² model that
  made it, and the dialog names the model in every step it writes from here on.
- **PS Diffusion 2-D, the point-source model in a volume or a flat membrane reads a dimmer spot
  as a wider one.** Anything else that dims the spot is read as diffusion. *The wrong
  Geometry:* a widefield frame's or a membrane's data read as a thin section (the default)
  gives 22 for 40; a thin section's read as widefield, 67–100. *A loss of dye* (bleaching,
  uptake) of 15 /s that the model is not told of gives 53–136; with *Fit loss k′* ticked,
  40.6–42.1. The σ² model sees neither. The readout gives the σ² model on the same frames
  beside the point-source numbers, the exponent the peaks themselves fall with where the free
  fits can show it, and warns when the two point-source estimates disagree — read it.
- **PS Diffusion 2-D, of the point-source model's two estimates** the note and the readout lead
  with the whole window's (`D_glob`) from 0.9.157, the D·t line beside it as the check; the
  table's `D_iso`, `D_max`, `D_min` are still the D·t line's. The whole-window fit is the
  steadier where the window holds nothing but free spreading, and the first to go wrong when the window holds the release itself (a puff of 8
  frames with the window opened inside it: 36 from the line, 9 from the whole window, warned).
  With the end of the window typed past the frames that still give D·t one at a time the line
  reads low (24 for 40) and the readout says from which bin; leave *End* on automatic.
- **PS Diffusion (1-D), the point-source model: the geometry is the experiment's, and must be
  said** (0.2.167). A step that names none reads a release in 3-D through a thin section, as
  every step before 0.2.167 did; a release in a plane (a membrane, a slit) read so comes out at
  two thirds of D and less, one in a channel at a quarter. A two-photon section read as thin
  costs a tenth (*section σz*); a line beside the release, not said (*line offset*), reads low —
  a quarter for the whole window at 1 µm. *Amplitude tie* unticked (the free Gaussian) assumes no
  law and reads the line right in all of these, noisier. A release on a sphere seen along a line
  is not modelled (PS Diffusion 2-D has the sphere).
- **PS Diffusion (1-D): a line beside the release, the windows left automatic** (0.2.167). The
  automatic start is taken after the line's trace peaks, and beside the release that peak is the
  dye reaching the line, not the end of the puff: with the offset said, a plane 1 µm off read
  32–52 for 40 (the whole window 34–48) where a start given just after the release read 40–41.
  Give the start (*t start*, or a rectangle on the kymograph) for a line beside the release. The
  offset can be found as well (*fit* beside *line offset*, `fit_offset`, 0.2.168); through a thin
  section a release above or below the focal plane is the same factor, so the offset found is
  then the release's depth. (A
  channel's release is found from the line's brightest stretch, since 0.2.167; a volume's and a
  plane's through the release, as before.)
- **PS Diffusion 2-D, a volume: a release off the focal plane, not said, reads low** (0.2.168).
  A pipette's tip above or below the imaged plane: the peak rises as the dye reaches the plane,
  and read in the plane the spot is too dim for its width — 1 µm off a two-photon section read
  31 / 30 for 40, 2 µm 19 / 12, 3 µm nothing. Give *Release depth* or tick *fit* beside it
  (`release_depth`, `fit_depth`): found, 1–4 µm off read 40–41 (the end user's DF0080: 256 / 330
  in the plane, 340 / 335 with the release found 4.6 µm off; the σ² model 378, the expected
  ≈ 405). The readout warns from about 1 µm off: the free fits' peaks fall slower than a
  release in the plane allows. Under half the section's σ the depth is hard to tell from the
  plane (0.5 µm off a two-photon section: found 0.43–0.48, D 40.1 / 39.9).
- **PS Diffusion, 1-D: a line offset fitted on a heavily clipped peak** (0.2.169). Most of what
  0.2.168 said here was a fault, mended in 0.2.169: clipped samples were marked after the
  baseline was taken off, and those it took below the level were fitted as they stood (a line
  through the release, clipped: the offset 3.8 µm and D 7 % high; in 2-D a release 1 µm off,
  heavily clipped, 1.37 µm). Marked on the raw value, and censored (`clipped`, the default) or
  left out, those read right. What is left: a line through the release clipped in 34 000 –
  54 000 samples of its window finds its offset 1.1 – 1.5 µm off it (D right); the note warns
  when the offset is fitted with clipped samples in the window. In 2-D the depth is found
  within a tenth of a micron of the truth however clipped (the note warns only when they are
  left out). The end user's DF0056 and DF0032 lines, re-read, still come out short of the
  ≈ 405 µm²/s expected (DF0056 the whole window 320–360 with the offset found 7.8–8 µm off;
  DF0032 343–351, 1–2.2 µm off).
- **PS Diffusion, 1-D and 2-D: through a sensor, only the whole-window fit reads the
  concentration** (0.2.169). *Sensor response τ* (`sensor_tau`, `fit_tau`) puts a first-order
  sensor, dF/dt = (C − F)/τ, into the whole-window fit; the D·t line and the frames' or lines'
  own fits read the response as it is — through a response of 10 frames a volume's line read
  14 for 40 and a membrane's 19 (the whole window with τ 40 and 40). The sensor is linear: one
  that saturates (a Kd near the concentrations reached) or whose resting fluorescence is not
  taken off by the baseline is not modelled. The response starts the frame before the rise's
  first; a release late in that frame starts it up to a frame early. Through a sensor the
  whole-window fit costs more: seconds on a volume or a membrane, up to 40 s on a sphere.
- **PS Diffusion 2-D, the sphere: the radius is measured by hand** (0.2.169, the end user's
  choice). The half width of a cytosolic fill's radial profile and half the edge-to-edge
  distance of a lipophilic dye's ring read a small sphere small (through a two-photon PSF a
  spine of 0.625 µm reads 0.82 R and 0.69 R): the manual (*The sphere's radius, measured by
  hand*) gives the factor to divide by.
- **PS Diffusion 2-D, the sphere: D is only as good as the radius you type, and the PSF σ.**
  The radius is not fitted: on a sphere five times the PSF's σ across, typed a fifth off it
  costs 5–25 %. **On a sphere no larger than the PSF the PSF σ must be right to a few per
  cent** — typed a tenth too large D reads 0.38 of the truth, a tenth too small 1.6 times it —
  so there tick *fit* beside *PSF σ* (`fit_psf`, 0.2.166): from a start 30 % off either way it
  came back within half a per cent on a bright movie and 1.5–5 % on a faint one, and D with it
  (measured on molecules walked on spheres of 0.25–2.5 µm; the tables are in
  `manual/FIMAS_Manual_PSDiffusion2D.md`). The model's PSF is a Gaussian, lateral σ and axial
  σ; a two-photon or a confocal beam (a cone) read through the Gaussian of the same widths
  costs up to a tenth (the whole-window fit on a sphere of 2.5 µm 0.46 for 0.5; 0.48 with the
  PSF σ fitted). The readout warns when the PSF σ is left at none.
- **PS Diffusion 2-D, the sphere: the section and the focal plane must be said** (0.2.166).
  A sphere larger than the section is seen only where the section cuts it: *Optical section*
  left at *whole sphere* on a sphere of 2.5–25 µm reads 0.4–0.9 of D (0.19–0.44 for 0.5). The focal
  plane is taken through the sphere's centre unless *focus* (`focus_z`) says how far above
  (or below) it is: a section 1 µm above the centre of a sphere of 1.5 µm, not said, read 1.2
  for 20. Nothing in the readout tells that the focus was wrong — the two estimates agree.
- **PS Diffusion 2-D, the small sphere, a release at its pole** (the point facing the
  objective, or the one opposite): the spot does not move, only its width tells, and on a
  sphere no larger than the PSF the D·t line reads 0.8–0.9 of D; the whole-window fit reads
  0.97–0.98. Read the whole-window fit (`D_glob`) on a small sphere.
- **PS Diffusion 2-D, the small sphere, a window typed past where the dye has gone round**
  (D·t / R² over 1.5): the picture no longer changes and the frames' line reads low (0.5–0.7 of
  D on a recording five times longer) with small error bars; the readout says so. Leave *End*
  on automatic — the window then ends there by itself — or read the whole-window fit, which
  holds (0.99–1.00). The radius must be 0.5 px or more.
- **PS Diffusion 2-D assumes square pixels** in both models (the fit is made in pixels and
  scaled by the X pixel). From 0.2.165 the note warns when the two pixel sizes differ by more
  than 1 %; resample first.
- **PS Diffusion 2-D beside a pipette that brightens with the release:** either mask the
  pipette or give the centre, hold it and tick *Robust fit* (0.2.164; from 0.9.157 the dialog
  ticks *Robust fit* itself when a centre is put on hold): one of the two alone
  reads 54 or 740 for a true 40 with the σ² model, both together 39.6 (and 40.0 with the
  point-source model). Beside a faint sphere (6000 molecules) *Robust fit* takes out a
  pipette of 600 counts (the line 14.8–16.9 → 18.9–20.3 for 20), not one of 1200 (7–10):
  mask it.
- **PS Diffusion 2-D on a reconstruction that sums the samples of a cell** (Scan Reconstruct's
  default `opmode`): before 0.9.157 the default *Saturation* of 65535 left out every cell whose
  sum was above it, saturated or not. Since 0.9.157 the default is *auto* — a float
  reconstruction has no level, an 8-bit or 16-bit item its type's ceiling — so this is past
  for a step that names no level; a level typed (or the 65535 every earlier dialog and Batch
  step recorded) still does it. The readout warns when the data goes past 1.5 × the level
  (0.2.164); set *Saturation* to auto or higher, or reconstruct with `opmode: mean`.
- **PS Diffusion 2-D, cells a sparse scan missed:** read as no sample from 0.2.164 on, when
  the pixel is otherwise more than 5 noise SDs above 0. Photon counts keep their zeros, and
  on such a movie with gaps *Robust fit* reads lower than the plain fit (36 against 38 for
  40). With a temporal bin above one frame a bin is a gap only when every frame of it was.
- **PS Diffusion 2-D's group average (`group_average`)** (0.9.164). The average is pixel by
  pixel on the trials' one grid — a release site that
  moves between trials blurs it (a site ±2 px between trials: D_glob +7 %); the alignment
  is in time only, by whole frames, found on each trial's first plane. A cell the scan missed
  in one trial is the mean of the trials that measured it there — exact when the trials are
  alike, a little off where they differ in strength (an element clipped in any trial, by
  contrast, is left out: there the difference is the largest). Only the frames every trial
  covers hold the average.
- **Scan Reconstruct at the automatic pixel (`dx`, `dy` = 0) with the mirror positions** takes
  about 1024 pixels across the scanned field whatever its size, and every stored sweep is a
  frame: 5000 sweeps of a 4 µm spiral are 21 GB at the automatic pixel and 6 MB at the
  spiral's own pitch of 0.25 µm. Give `dx` and `dy`. After *Refresh preview* the dialog says
  how large the result would be, in orange when the item size limit would refuse it.
- **Scan Reconstruct, `scatter` and `output: event`** take time in proportion to the photons
  they make (`i_scaling` × the intensity above `bglev`, per sample): at the counts of a PMT
  channel an `i_scaling` of 1 is thousands of photons a sample, and a 3 M-sample recording
  is ten seconds to two minutes a core (0.2.163: a third of what it was a photon, and from a
  dialog on every core). `i_scaling` 0.05–0.1 is still a hundred photons a sample.
- **Phasor without a measured response or a reference** takes the decay's peak as time
  zero and sums from there. A single lifetime behind a narrow response comes back as it
  is; the response still present in the first bins shows as the response gets wider
  against the lifetime — 2.03 ns for 2.0 behind a 0.7 ns response, 0.55 for 0.5 behind
  the same, a few per cent long on a mixture with a fast component (`tau_m` is the
  steadier of the two). Its (g, s) is at the window's own frequency, not the laser's. Give
  the response (`irf`) or a reference where that matters.
- **Phasor's assumed response is a choice, and needs the whole period on the axis**
  (`phase_ref: "assumed"`; the dialog's *Time zero / FIR: Auto FIR*, *Time reference: Assumed response* in 0.9.86). A Gaussian of
  `irf_fwhm_ps` (170) laid where the summed decay is half way up its rise, divided out
  over the whole period. With the whole period recorded it reads a mixture +0.5 to +1.7 %
  in `tau_phi` and exact in `tau_m` wherever the pulse sits on the axis (the peak: 4 % short
  to 3 % long), and a single lifetime long by about 15 ps (+0.4 % at 4 ns, +1.3 % at 1 ns;
  the peak is the nearer there). Channels that are kept share one response. Where the
  ends of the decay axis hold nothing (a TAC range shorter than the laser's period) it
  misreads `tau_phi` — with the pulse early on the axis (2.05 ns of 12.5) long: 4 ns +5 % with 3 % of the period
  unrecorded, +13 % with 10 %; 2 ns +1 % and +1.5 %; with the pulse at 4.0 ns +1 %, at 5.0 ns −10 % (4 ns, 10 %
  unrecorded). The result's note names the empty bins. That is why a bare step is still
  the peak. The table is in the Phasor manual.
- **A measured response (`irf`) over a recording that does not cover the period** has the
  same dependence — it is the sum over the whole period that needs the whole period: with the pulse 2.05 ns into
  the axis a 4.0 ns decay reads 4.14 / 3.91 ns (`tau_phi / tau_m`) with 3 % unrecorded and 4.46 /
  3.75 with 10 % (`cell1-para_045` block 1 records bins 1–248 of 256, TTT01 bins 13–243). Its note
  says so since 0.9.87 (Phasor 1.11.1), as the dialog's line under *Time zero / FIR* does; a reference point there is
  exact at the reference's own lifetime only (a 2.5 ns reference, 10 % unrecorded: 4.0 ns reads 4.33 / 3.80, 1.0 ns
  0.97 / 1.06), and its note says that. A `tau_phi` above `tau_m`
  in every pixel is the sign of it. RT's and RT_phasor's phasors, which sum over the whole axis too, do not say it yet.
- **Phasor does not take a response from the data tree** (`irf_source`, the kept response),
  as RT, RT_phasor and Exp Fit do: a measured trace as numbers or a text column, a
  reference dye, the assumed Gaussian, or the peak.
- **RT, RT_phasor, ExpFit — a measured response from the data tree or a file:** the operations take it
  (`irf_source`: an item's uuid or name, or a file's path; 0.9.75) and a data item can keep its response; the
  dialogs pick it from a list — the tree's decay items, a file, a text column — and write the pick on the item
  (0.9.76). A file named as a source is read whole each time the step runs: name the foil
  file, not an image. **ExpFit's dialog on an item that keeps a response comes up as a reconvolution** with it;
  the bare step is a tail fit and reads no response. A dialog that follows the tree onto an item that keeps no
  response leaves its rows as they are; the response is written on that item at Apply (0.9.77; until then only a
  pick wrote it). **A response once set is the default** (0.9.78): a new dialog on an item that keeps none comes up
  with the last pick, or the response the last Apply ran on, and the rows go with an open dialog onto the next item
  whatever they hold — a kept response whose item is not in the session by its file again, else as its counts
  (the step is then sent arrays, not a source); a text column or a stored step's arrays with no grid only onto an
  item with the same decay axis (else the rows go to *none*). A response that goes on by its file is read from the
  file at each new dialog and each item followed (a decay made from a large image file: seconds). *none* clears the default; **in ExpFit a tail fit is the row at
  *none*, so choosing a tail fit there clears it** for the dialogs that follow. The default is the session's: not
  saved, gone when a session is opened. Where
  the rows read *kept with the item* (the response's own item is not in the session) the step names nothing: copied
  into a batch over other files it carries no response — name the foil file there. On an item of three channels and
  more, a change of the channel boxes other than exchanging the two leaves the rows and the kept response as they
  were: pick again. A response picked from a file is read about four times at the pick (phase B: one cache for the rows and the operation). **The RT dialog is large**: its
  least size is 1 836 × 1 025 px on the Linux test machine's fonts, where it comes up in a scroll area. On Kai's
  laptop it is 2 109 × 1 288 device pixels and fits the screen whole (the viewer cell on 0.9.78: it comes up whole, and whole again after Calculate made it taller — the screen is 2 880 × 1 800 by the dialog's own placement there; earlier notes said 2 560 × 1 600) — the "2 099 × 1 266"
  of 0.9.76 was device pixels read against a room in logical ones — but until 0.9.78 it came up with its right and
  lower edges past the screen (placed before its panes had their size) and had to be dragged to the corner; a
  dialog the layout made larger is now brought back onto the screen. Two rows of the Instrument group became one
  at 0.9.76. Picking
  one decay of a foil file pairs it with the file's other decay — not within a file whose name says *para* or
  *perp* (0.9.77: one detector's file, the second row stays *same as the first*); a single-detector day's foil
  file with neither word standing on its own in its name (two decays, the second the detector in use) is set by
  hand (*same as the first*). The **decay** box is the two rows' own: a one-detector file picked for the second
  row beside a two-detector file in the first takes the box as it stands — set it, or import the file and pick
  its decay item. **The readouts' "at best ± x %" is a floor** (0.9.77): the Poisson limit of one exponential with no
  background, the photons taken as even over the neighbourhood — a second lifetime, a background, a fit on its
  bound and the dim edge of a cell are all worse than it says; RT's I_tot is given in the photons it is worth. **The tail minimum** (0.9.79; `tail_threshold` in RT, RT_phasor and ExpFit, the *Tail minimum* box): the box comes up at
  *off* and off gates nothing — the dialog is the bare step, and no map of an earlier build moves; the readout's
  tail line is worked at 2 a bin until the box is set. Set, a pixel under it is NaN (RT: on the weaker of I∥ and
  I⊥) and the note counts them. The tail is the last tenth of the fit window: on a window given by hand
  (`fit_t1_ns` past the end of the detector window) it is read where the bounds say. The box holds two decimals up to 100 000:
  a pasted step with 0.004 reads *off*, 0.125 reads 0.13. A **parameter set saved before 0.9.79** holds no
  `tail_threshold` and leaves the box as it stands (as it does the bin radius): set the box to off before Apply.
  The AB-plot and RT_phasor read the tail over the live part of the window, not a fit window (they have none). On
  RT's routes with **no response** (the `ratio` and `combine` estimators) the lifetime's tail fit runs to the end
  of the axis whatever `fit_t1_ns` or the live window say, so the tail the minimum reads ends before that fit
  does; with a response the two are one window. ExpFit's note counts a pixel once per channel it fits, and its
  advice to raise `bin_radius` does not hold on photon data of several frames (the radius is not used there).
  **RT's dialog on a cursor pixel** now shows and counts the operation's fit window (the whole image's; until 0.9.78
  the pixel's own), but with *G source: gate* its G is still that pixel's own gate, not the whole image's that the
  operation applies (a dim pixel: G 0.40 against 0.881): the preview's r(t) there is not the map's — and the
  **RT phasor dialog's** phasor column gates the shown region's own decay in the same way; the whole-image
  sums it reads are of the frame shown and count a missing sample as it stands (the operation's are of its own frame and leave it out).
  **In the dialogs of Eventfinder and Eventfinder2D the picture's cursor, the trace and the table's selection are
  one place beside Calculate's table** (0.9.81): a row picked moves the cursor and the trace to the event's own
  x, y; a click on the picture traces that pixel and lists and selects the table's rows whose footprint covers it
  (the list holds those rows alone while *only the events here* is ticked, as it is when the dialog comes up: at a
  pixel no event covers the list is empty and says so — untick it for the whole table).
  (0.9.80 traced the pixel the row was detected at, up to seven pixels from the cursor; 0.9.79 put the cursor
  there too.) On the trace of a weak event's centre pixel the pixel's own sweep often has no candidate at the
  row's time: the band is the table's row and no template is drawn over it. An event elsewhere is a strip at
  the trace's foot and is picked from the list (or as a band, with *Shade: every event*). On a stack the trace is
  one plane's while the picture shows them all until a row sets its plane. A photon item has no picture in these
  dialogs (no cursor to see or click; the trace and the list agree). The main viewer's cursor is not moved. **PeakDetect's dialog** holds the same rule since 0.9.82 (peaks along time; in features mode a
  click selects the feature marked there and the list stays whole), and **Event Review's**: a click on its picture
  selects the listed event whose footprint holds the pixel, a row puts the cursor on the event's pixel (a drag across
  the picture picks as it goes, each pick moving the frame to its event's peak). In a finder's dialog on a single
  trace a band clicked beside Calculate's table does not select its row in the list (as before). The
  event dialogs of PS Localisation and PS Diffusion 2D are driven by their list (they have no free cursor).
  The event finders' dialogs came up at their layout's minimum on a 2 880 × 1 800 screen at 100 % (the result
  table about a row high); since 0.9.81 they come up with room for the trace and the table where the screen has it. ExpFit uses one response for every channel it fits (a kept pair: the first channel's).
  A kept pair is by channel index: an item with other channels (a channel split or cropped out, items
  appended along the channel) is not given its parent's and is given its response again, and after an
  in-place exchange of an item's channels (Flip or Permute on the channel axis) the response is picked again.
- **RT, RT_phasor — r₀ and θ with two measured responses hang on the timing between the two channels' responses:**
  ten picoseconds, a fifth of a time bin, is 0.05 to 0.07 in r₀ and 13 to 22 % in θ on a 0.15 ns rotor (the
  dual-detector file of 2025-12-15), in the fit and in the closed form alike. Since 0.9.83 the delay of the
  perpendicular response against the parallel one can be set by hand (*⊥ response delay*, `irf_perp_delay_ns`; 0
  by default, and then no number moves). This version does not fit it: it has to come from a measurement of the
  two paths. A scan by hand is a pointer only — on that file the fit's χ² has a shallow minimum near −25 ps (r₀
  0.53, θ 0.10 ns there), but the model does not fit the file (χ² 1.30), which can pull such a minimum. On that
  file the closed form reads r₀ 0.30 where the fit reads 0.36 at zero delay, and no one delay brings the two
  together (0.09 apart at −20 ps, 0.035 at +20 ps): the difference is not a delay alone, and is not explained yet.
  The RT dialog restored an AB-plot step's IRF shift only for a fit until 0.9.83: an AB-plot step reopened there
  came up with the shift at 0, and Apply then ran without it.
- **RT (time-resolved anisotropy):** no standard error per component, no restart on a
  degenerate fit; it warns on each degenerate case it recognises.
- **Adaptive Bin and Line Profile** run from their dialogs on an item without a picture (a
  trace, a line, a line scan); a batch skips such an item.
- **Map Function's dialog** shows two of the operation's five modes (expression,
  polynomial). A step recorded in another mode runs in a batch and from the graph; its
  dialog opens with "Not fully restored".
- **Exp Fit** on a decay axis that carries no time step reads a given `fit_t0_ns` / `fit_t1_ns`
  as a bin (the dialog's slab is recorded in bins there), a start not given as the summed
  decay's peak (a tail fit) and an end not given as the axis end; every lifetime is in bins, and
  the note says so — and warns when the window is a few bins, which is what a step written in ns
  for a calibrated item comes to when it is replayed on an uncalibrated one (the manual's
  examples, 1.3–12 ns, are bins 1–12 there). A synthetic IRF needs the step (its width is in
  ps): reconvolution with no `irf` is a tail fit there, and the note says so. (Every loader sets
  the step; an item built by hand may not have one.) Before 0.9.67 the whole decay was fitted
  whatever the window showed.
- **Exp Fit's stretched model weighs every bin the same** unless a `weighting` is named (0.9.71:
  `auto` is `unit` for it — the fit it has had in every version, kept by ruling; the exponential
  models' `auto` is Pearson). So a stretched map's `chi2` is the mean squared residual in the
  data's units, not a reduced chi-square, and is not to be compared with an exponential map's.
  `weighting: poisson_model` or `poisson_mle` gives the stretched fit Poisson weights (about
  10 % tighter from a few hundred counts; the lifetime reads longer below that). Before 0.9.71
  the stretched fit could not be weighted at all.
- **Point tables:** *Shift*, *Crop* and *Split* keep each point's coordinates, so the binned
  view of the result is not the image operation applied to the binned view. A table rotated
  by an angle that is not a multiple of 90° keeps its columns' grid steps.
- **Scatter View** cannot colour points by a property or draw a width per point.
- In a **trial set**, trials on which a step has nothing to do are left out of the derived
  set, with a warning each.
- **A batch step with no parameters is not always the dialog as it comes up** (*PSDiffusion*
  left this list at 0.9.155: its bare step is the dialog's — point-source, 1 frame, the
  source found, the saturation level of the item's storage type). For most
  operations the two are the same step. Where the dialog chooses for the item in front of
  it, they are not: *RT_phasor* (background threshold 1
  in the dialog, 10 in a bare step — it matters on photon data; its θ band, harmonic count
  and *Incomplete decay* are the bare step's since 0.9.80), *Adaptive Bin* (the
  dialog's growth caps follow the image's size), *Peak Detect* on a still image (the dialog opens in
  features mode, the only one that runs there; a bare step is trace mode and refuses it — give it
  `"mode": "features"`), *Line Profile* (half-width 0.5, physical units), *Radial Profile* (the dialog's ring
  width follows the pixel size; a bare step uses 1), *Map Function* (the dialog's
  default mode is `expression`, the operation's `inverse_logistic`), *YTfit* (a bare step
  is the 1.1.0 analysis). For a batch that must match what a dialog made, use the dialog's
  *Copy parameters*.
- **Radial Profile:** the dialog finds "intensity max" / "centroid" on the plane it shows and
  records that position; a batch step with `origin: "max"` looks over the whole item.

## Large data

Measured on a small machine (2 threads); the laws hold, the numbers scale with the machine.

- **Photon data:** 23 bytes a photon as opened, 30 once it has been displayed and analysed
  (the pixel and frame indices; 41 when the photons are not in time order, 49 before 0.9.11).
- **A point table of 100 million rows** is 2.3 GB before any analysis.
- **More data than free memory:** Windows moves data to the page file and FIMAS (and every
  other program) becomes very slow. Since 0.9.12 FIMAS says so before an import or a session
  open (*Load anyway* / *Cancel*). Until 0.9.12, opening a `.mesc` (or v7.3 `.mes`) file's unit
  list while an autosave was being written read the file unguarded, the likely cause of a
  crash seen loading a second large file.
- **Working memory, as a multiple of the movie:** PSDiffusion 9 ×, PSDiffusion2D 8 ×, FRAP
  5.6 ×, Detrend 4.3 ×. Crop to what the analysis uses first. Running out of memory is
  reported as such, with that advice.
- **DiffusionMap's map** is 19 planes per pixel per analysed frame (19 times a 32-bit
  movie). Since 0.9.13 (DiffusionMap 3.1.0) *Output* keeps fewer (`outputs`; the arrows and
  their mask need four), the dialog gives the map's size against the free memory, and a map
  over the per-item limit, or one the memory refuses, fails before the analysis, saying so.
  One larger than the free memory that the system can still take is made, and pages.
- **Scrubbing a large photon item** (Kai's test on a 1.07 GB `.spc`, about 270 million
  photons): stepping T through x–y frames kept up; stepping y through an x–T view was "a bit
  laggy, but acceptable" in 0.9.12. Each y step rebuilt the picture from every photon on one
  core and counted the frames from every photon about five times. Since 0.9.13 the frame
  count is kept, and a step reads only that line's photons through the pixel index (the viewer
  builds it when it shows the item). Measured on 60 million photons: about 0.7 s a step
  before, about 1 ms now (an x–y frame step's time).
- **RT** is slow by nature (a multi-parameter fit per pixel: a few hundred pixels a second):
  bin first.
- **A reversible step's new item copied the whole item** (Flip, Shift, Rotate 90°,
  Permute from a dialog or a batch; 0.9.117 to 0.9.121): a batch of four 64 MB movies
  through three reversible steps held 769 MB more and took 3.5 s on the sandbox
  (eight steps: 2 GB, 8.6 s). From 0.9.122 the new item is a view of its parent's
  data (Kai, 2026-11-25: "We don't have to copy the actual data"): 1 MB and about
  1 ms, three steps or eight. A session saves it as its recipe: a test session of the
  kit's scenes with 30 reversible steps' items and crops saved in 2.0 MB, against 6.4 MB. Still copied: a step along the decay axis
  (its readers need the data itself). From 0.9.125 (162h) a point table is a view
  too (it was a copy); the copy the viewer makes of a view to show it is the
  viewer's, shared by both panels and the dialogs that show it and freed when
  nothing shows it (until 0.9.124 it went into the item and stayed); a photon view
  keeps only the columns its step changed once read (a flip of x its pixel column,
  4 of the 23 bytes a photon; it kept all six); and a step that undoes the one
  before it (a flip on a flip) holds and copies nothing: the data is read as it was.
- **Re-opening a reversible step's new item and pressing Apply made a second item**
  of the same name beside it (0.9.117 to 0.9.124). From 0.9.125 it changes that
  item's own step, in place (Kai, 2026-11-25, L3): its regions follow, and what was
  made from it goes out of date. An item edited in place since its step still gets
  a new item, since changing the step would lose the edit.
- **A reversible step's new item took copies of its parent's regions** (moved with
  the pixels on images), and carried its parent's edit history (a view crop too, so
  Undo on it undid its parent's edit through the crop). 0.9.117 to 0.9.121. From
  0.9.122 it starts with none (Kai, 2026-11-25: "child item only keeps its own roi"):
  copy and paste one across in the ROI panel; its history starts at its own step.
- **A lean session save lost an edit made in place on a derived item** (until 0.9.122):
  an item edited since the step that made it (a calibration set by hand, a flip applied to
  a result, in 0.9.122 a new item's Undo of its own step) was saved as its recipe, and
  opening the session made it again from the recipe, without the edit. An out-of-date
  item was recalculated as the session opened, and after any save it opened unmarked.
  From 0.9.123 such an item keeps its data in every save, lean or not, and the session
  keeps its out-of-date mark (Kai, 2026-11-27); the step that made a reversible step's
  new item is not offered for Undo (delete the new item instead).
- **A lean session's background loading — what is still open** (0.9.149 – 0.9.153; Kai, 2026-12-08: the line of
  work is closed, and only a wrong result or lost data reopens it):
  - *Several placeholders.* A region recorded on a step behind more than one placeholder can be named for the wrong
    picture when the loading ends: the naming at the end goes by the numbers, not the frame (3 of 25 regions in the
    review's scene b, on every version since 0.9.141); several placeholders of different grids at the start of a
    walk are not settled either. Refresh the item the region was drawn on, or draw it again.
  - *A re-made finder table's footprints are not copied again onto the item it searched.* A Refresh in the viewer
    does that; the background loading does not. Where the re-made table found other events, the searched item's
    footprint group shows the old ones until the table is refreshed or run again.
  - *A take-back that fails part way* (an out-of-memory error, say): the loading still ends, but the items already
    taken back are marked up to date with the background copy's region decisions, so the status line's "Refresh
    what is out of date" does not reach them. Refresh those items too.
- **A calibration set by hand on a reversible step's new item did not reach its axes**
  (0.9.122 to 0.9.123): SetParams, *Batch edit parameters* or the Metadata panel changed
  the item's datainfo only, and every analyser read the old step — a Flip, then `dt_ps`
  set to the true bin, then Exp Fit gave a lifetime about 4 times too long, without a
  word. From 0.9.124 it reaches the new item's own axes, and the item stays a view.
- **A batch item lane's SetParams changed the session item's own step** (until 0.9.123):
  the lane's copy of an item already in the session shares its data, and the calibration
  lives in it, so the session's item took the lane's step while its datainfo kept the old
  one. File lanes were not affected. From 0.9.124 the lane's item copies its data first.
- **A Flip, Shift, Rotate 90°, Permute or Crop of the live acquisition item** (0.9.122 to
  0.9.123) was a view of the buffer the run refills, so its values changed with every
  frame; and (older) it took the live item's role, so it was never autosaved. From 0.9.124
  it is a copy of that moment, saved like any item (Kai, 2026-11-27).
- **ROI Extract and ROI Restrict on a reversible step's new item** (0.9.122 to 0.9.123)
  copied the whole item to read a region of it: a 5 × 5 region of a 64 MB image took
  0.3 s and 64 MB more. From 0.9.124 an image is read where it is (photons still through
  one copy).
- **A macro made from a reversible step's new item held each of its steps twice**
  (*Export pipeline*, the DAG view's macro; 0.9.117 to 0.9.122): the step was read both
  from the item's source node and from its edit history, so a macro from `img_flip_shift`
  was Flip, Flip, Shift, Shift and replayed to other data. From 0.9.123 each step comes
  once (`PipelineLineage.AViewChildsStepsComeOnceAndReplayToItsData`), and the DAG view no
  longer draws that step a second time as an edit in place.

## The viewer

- **The Scan Reconstruct dialog "going behind" the main window:** its preview used to be
  made by the window itself, which then did not answer; a window that does not answer is
  one Windows replaces with a ghost, and that is the presumed cause. The preview is now made
  beside the window (0.2.163). This could not be reproduced off Windows: if the dialog
  still goes behind, say what was being done when it did.
- **Traces:** a value that is not a number counts as no value; so does ±infinity.

- **Radial Profile and Line Profile need the panel on the x–y picture** and say so: with the
  panel on x against T or x against z their Apply makes nothing until the axes are x and y
  again. (Every other dialog was run with the panel on those pictures and builds the same
  step whichever is shown.)
- **What is drawn or clicked on another picture is not a place on the image** (0.2.172): an
  ROI drawn with the panel on x against T or z is shown greyed in the analysers' region
  lists and is not used by *Restrict to selected ROI*; a cursor click there shows no pixel in
  the cursor-following previews; a centre (Radial Profile) or a seed (PS Localisation)
  picked there is not taken. Each says why. Draw and click with the panel on x and y.
- **Hover tips** (0.2.172): a tip longer than a line is shown as a block about 72 characters
  wide (it was one line across the dialog, over what it was about); *View ▸ Show Tooltips*
  turns them all off, and is remembered. The range the display range bar shows while it
  is dragged (Display Controls) is not a hover tip and stays.
- **Regions under the reversible steps — what is still open** (the end of increment 162, 0.9.153):
  - A polygon with whole-number corners can change its pixels under a transpose (Permute x↔y) or a quarter turn
    (Rotate 90): pixels whose centre lies on one of its edges are counted by the rasteriser's rule for edges, which
    is not symmetric (a box polygon in 159 of 427 steps of the review's law). Masks and rectangles are exact.
  - After a plain (zero-filling) Shift made in place, *Undo* is refused, which also blocks the Undo of a wrapping
    Shift made before it.
  - Pasting a region between related items (a parent and the new items of its reversible steps): whether a paste
    should follow the steps that lie between the two items is not yet decided.
- No dialog remembers its size or position.
- **A dialog near the screen's height** (Eventfinder on a line scan, Detrend: 812–815 of an 820 px room on a
  1389 × 868 screen) fits after a paste or a set (0.9.48: the banner sits beside the item's information), but a
  re-open that could not be restored shows the reason and what was recorded in a row of its own, and that can take
  the window 20–70 px past the screen; drag it up or maximise it. A dialog is never put into a scroll area once it
  is open.
- The operation graph view zooms by wheel but not by pinch; three previews zoom about their
  centre, not the cursor.
- Touch-screen gestures have not been checked.
- Trial sets made from the tree are not recorded as steps in the operation graph.

## Documentation

- `FIMAS_Manual.pdf` (*Help ▸ Manual*, F1) is the short preliminary manual of August 2026;
  the full manual replaces it in a later documentation update, after the round of testing on
  real data that follows this release (Kai, 2026-10-18: "wait for the end to update manual
  pdf"). The reference for an operation is its page in
  `docs\manual\` (every operation has one), and the *Help* button of its dialog, which
  shows the same parameter text.
- The manuals' worked examples use the command line (`fimas`) and the template data kit
  (`fimas_kit`). Neither is in this package.

---

## Results made by earlier builds

Worth re-making if they matter:

| made with | what | why |
| --- | --- | --- |
| before 0.9.159 | a *PS Diffusion 2-D* event-mode result on a table whose rows lie at more than one bouton | every row went into one fit, one shared cloud for all — and where two boutons released at the same time, each one's cloud was read as the other's fast spreading (2 µm apart: 11 855 for 300 µm²/s, marked determined). Since 0.9.163 the dialog fits site by site (`site_radius_um`, 1 µm): the pool in `_psdiff2d`, a row per site in `_sites`, a site that takes in another's release flagged (quality bit 32) and left out of the pool. A step that names no radius is still the one fit |
| 0.9.159–0.9.162 | a *PS Diffusion 2-D* event-mode step that names no `site_radius_um` (recorded before 0.9.159, or bare) run on a multi-bouton table | it was read as 1 µm: the table split into sites and the step gave `_sites` alone where it had given seven items — a re-derive failed ("re-run produced 1 output(s) where the recipe recorded 7"), a trial-set map dropped the trials whose boutons differed, a step reading `_psdiff2d` found nothing; and a site that took in another site's release at the same time was pooled unflagged (the review of 169, H1 / H2). Since 0.9.163 an absent radius is the one fit and a radius gives the same eight outputs; re-run |
| 0.9.165–0.9.168 | a *PS Diffusion 2-D* step with `group_average` or `pool_trials` run in a batch on a file that holds a trial set and its trials (`fimas run` on a session file) | the step ran once on the set and then again on each trial, each on its own clock — N+1 results for a set of N, the trials' own runs reading a baseline past the shared frames (the review of 175, M1). Since 0.9.169 once, on the set; keep the set's result |
| 0.9.160–0.9.166 | a *PS Diffusion 2-D* group average (`group_average`) at `Tbin` > 1, or one whose trial was out of date | the last bin the trials share was part-filled and read the transient early (D_glob −1.4 % at Tbin 4, unsaid); with windows left to the detector and fewer than three shared bins before the release the detector found nothing and the fit read its defaults (D_glob −92 %); a trial out of date was averaged and a refresh made the result current over it (the review of 174, M1–M3). Since 0.9.167 whole bins, a refusal with the count, a refusal until the trial is refreshed; re-run |
| 0.9.163–0.9.166 | a *PS Diffusion 2-D* event-mode result with `site_radius_um` | `_events`' `trial` column was renumbered where a site was missing from a trial of a pooled set (a site in trials 1 and 3: its trial-1 rows read 2, so two rows read (2, 0)), and a site that could not be fitted wrote 0 for the table's trial — a flag carried down to PSLocalisation or the dialog's list landed on another trial's row; the pool's "without the flagged events" (`D_iso_unflagged`, its SE, `D_shift_flagged`) was the mean of the refitted sites alone (281 for 293 with one of two sites refitted; its SE empty with one), and `quality` bits 2 and 4 were any site's, not the pool's (a tight pool marked 4 for one wide single-row site — a trial set's `exclude_where` dropped or kept trials on that); at a raster frame (25 ms) another site's release 60–125 ms off was in a site's cells and not flagged (the review of 173, H1 / H2 / M1 / M4). Since 0.9.167 the trial is the table's, the pool's numbers and bits are its own and the window the frames the cells take; re-run |
| before 0.9.170 | a *FRAP* result on an item whose pixel size is on one axis only, or whose pixels are not square, or (its `_recovery`) on an item with no frame time | y without a step: fitted in px but the note said um^2/s; x without a step: y read in µm; non-square pixels: y read at x's size, so D and the sizes were off by the aspect along y. `_recovery`'s T axis said 1000 ms a frame where the item had no frame time. Since 0.9.170 (2.0.4) px on both axes where either has no step, and the note says so; non-square pixels are refused with the reason (resample first); re-run |
| before 0.9.168 | a *PS Localisation* event-mode result on a table with events released at the same time near each other (within a window: 3 of their widths) | each event was fitted alone, and a neighbour released with it pulled its centre and widened it — two sites 0.7 µm apart came back between them (0.33–0.37 µm off, σ 0.29 for 0.18), and their pixel and shape traces read each other's light. Since 0.9.168 (2.6.0) `event_joint` (on) fits them together; re-run (or set `event_joint` false for the old numbers) |
| before 0.9.165 | a *PS Diffusion 2-D* batch run with `pool_trials` (or, from 0.9.160, `group_average`) on a lane that holds the trial set | the step ran once per trial, each the same pooled result, in a derived set — and TrialStats on it pooled one fit as many times (its SEM 0). Since 0.9.165 the step runs once, on the set; re-run |
| 0.9.160–0.9.163 | a *PS Diffusion 2-D* group-average result (`group_average`, `<set>_avg_*`) | the average was made of each trial's stored values: where one trial was at its saturation level and the others not, the element was the others' mean, biased low (D_glob −3 % with 16-bit trials at their ceiling, −13 to −22 % with a level typed); a cell a scan missed went in as 0 (D_glob −2.5 %, θ +2°); a typed level was tested on each channel, not the sum; a set of lazy views (a Flip or Shift through the set) never finished; the clock was the earliest trial's, so a window picked in the dialog on another trial was read in the wrong bins. Since 0.9.164 the average is made of the frames the fit reads, an element clipped in any trial is left out, and the clock is the trial it is run on; re-run |
| before 0.9.162 | a *DiffusionMap* or *FluxMap* result on an item whose pixel size is on one axis only (a step of 0 on the other) | x without a step and y with one: one computation mixed px and µm — D, the angle, the speed and the front's direction are wrong (a 30° front read 49°; a (50, 12.5) px² tensor at 30° read (39.5, 0.62) at 4°) and the wave list's `y0_um` / `area_um2` mix units; x with a step and y without: the numbers right, but since 0.9.158 the arrows and ellipses drawn askew (16° for 30°). Since 0.9.162 a pixel size needs both axes: such an item reads px on both and the note says so (the review of 168, M2 / M3). Also: with no frame time and a time origin other than 0, `t_s` and the wave times were the origin (s) plus the frame — now frames from the item's first — and DiffusionMap's note gave `loss` in 1/s where it was per frame |
| before 0.9.162 | a *TrialStats* result over items with no frame time (DiffusionMap / FluxMap outputs since 0.9.158, or any), of different lengths | lined up by "value" on an axis whose every value was its origin: one frame came out (the review of 168, M1; the review of 172, L5: any such items since TrialStats 1.0.0). Since 0.9.162 an axis with no step is lined up by index; re-run |
| 0.9.162–0.9.165 | a *TrialStats* result over items with no frame time with `t_extent: shortest` or `align: axis`; or over a set mixing trials with and without a frame time | the mean's frame axis said 1 ms a frame (an analyser run on it read D 1000 × too high); a mixed set was averaged on a union of milliseconds and frame numbers (a trial's frame k against another at "k ms"). Since 0.9.166 such trials are lined up frame by frame with no frame time, and a mixed set is refused unless `align` is `index`; re-run |
| 0.9.162–0.9.165 | a *DiffusionMap* or *FluxMap* result with `time_scale` on an item whose frame axis has a non-zero origin | with no frame time the origin was read as a time (500 ms with `time_scale` 50: `t_s` 0.8 for frame 6, not 0.3); with one, the origin stayed on the axis' own clock. Since 0.9.166 the origin is a time only where the axis has a step, and on the `time_scale`'s clock; re-run |
| before 0.9.158 | a *DiffusionMap* or *FluxMap* result on an item with no frame time or no pixel size | the output's axes claimed 1000 ms a frame and a 1 µm pixel, FluxMap's note gave its wave times in "s", and the `_s` / `_um` columns (`t_s`, `t_first_s`, `x0_um`, `area_um2`) and `_front`'s `T_s` plane hold frames and px there — the labels are wrong, the numbers right where both axes or neither have a pixel size (the review of 166, M1; one axis only: the row above). Since 0.9.158 the axes keep the item's own steps (none) and the note says frames / px |
| before 0.9.156 | a *DiffusionMap* or *FluxMap* result on an item with a pixel size and no frame time | its note said px²/frame (px/frame) where D (v) was in µm²/frame (µm/frame) — rescaling by dx² was dx² off (findings F§1 #7) |
| before 0.9.156 | any *DiffusionMap* result | a tensor solved uncorrected where the noise correction failed was marked quality 2 — at the population's edge, noise-dominated, often with negative diffusivities (since 0.9.156 the isotropic fit, quality 0) |
| 0.9.155–0.9.156 | a *PS Diffusion* (1-D) result with the saturation level *auto* (the default) on an 8-bit or 16-bit item of more than one channel, or with a decay axis | the line is the sum of the channels (and of the decay), and auto clipped that sum at one channel's ceiling: an 8-bit colour or two-channel item whose sum passed 255 lost its bright centre though no channel was near it (the review of 165, M-1). Since 0.9.157 auto is no level there; re-run such steps |
| before 0.9.157 | a *PS Diffusion 2-D* step that names no `saturation` (a bare step `{}`, a recipe, a hand-written macro or `--params`) — not one the dialog or the Batch window made, which name the level | the level was 65535 for every item; since 0.9.157 it is *auto*: 255 on an 8-bit stack (whose clipped samples are now left out and the note counts them), none on a float item (a summed reconstruction keeps its bright centre). Name `"saturation":65535` for the old reading |
| before 0.9.155 | a *PS Diffusion* step that names no model and none of `width_method`, `subtract_background`, `snr_weight` (a bare step `{}`, a recipe, a hand-written macro or `--params`) — not one the dialog or the Batch window made, which name their values | it ran the σ² model with 3 frames a time point, a 10 px source and the level 65535; since 0.9.155 it is the dialog as it comes up — the point-source model, 1 frame, the source found, the level of the item's storage type — and reads differently (the kit's line scan of a point release, D 40: the old bare step read 13.2, R² −0.11; the new one 38.3, R² 0.98 — the review of 165). Name `"mode":"spread"` (and the old values) for the old reading. A σ² step the dialog recorded runs as itself: it names the width estimator, which only the σ² model reads — through the Batch window and the DAG viewer too from 0.9.157 (before, they showed it as a point-source step and ran it so, unannounced: the review of 165, H-1) |
| before 0.9.114 | a step made in the Batch window that picked a number from a list (Exp Fit / FRAP `n_exp`, PS Diffusion 2-D `dim`, Rotate90 `turns`), or left one untouched where its first option is not its default (FRAP, PS Diffusion 2-D), or typed a number in a key of no type (`z`, `frame`, `channel`, Phasor's `harmonics`, Radial Profile's `baseline`) | the step holds the number as text, which the operation does not read: it ran at the default (FRAP 2-exponential, PS Diffusion 2-D in 3-D, `z` kept, one harmonic, no baseline). Such a step keeps running so, and its note says it from 0.9.114. Re-make the step in the Batch window for what was meant |
| before 0.9.114 | a *Phasor* of a photon Z stack with `z` sum, an index or a range | every Z plane was kept. Run again for the plane(s) asked for |
| before 0.9.115 | a *Phasor* of photons whose `z`, `frame` or `channel` names a slice the item does not have | an all-NaN map. Run again: the last slice is taken, as on the image |
| before 0.9.115 | an *RT* step with `global_theta` `true`, selected in the Batch window and run or saved | it ran `"off"`. Re-make the step with `fix` |
| before 0.9.115 | a result made through a trial set | its note lacks what the operation said (the left-out regions, fallbacks). Run again for the note; the numbers are the same |
| before 0.9.114 | a result rewritten by *Apply — update tree* after a re-open of a Batch-window step of *Radial Profile* (the centre went to (0, 0)), or of a step setting a key the dialog has no field for (RT's AB-plot reference point, rotor or β; dF_R / NTC / YTfit `bin_x`, `bin_y`; Detrend's bleach keys; PS Diffusion `roi_*`; and the other keys the ReopenFromResult chapter lists) | the update ran the form's settings. Re-run the original step on the input |
| before 0.9.112 | *Phasor*'s dialog: a region drawn on the **map** pane | it was made a region of the *source*; since 0.9.112 the map has its own regions (*Region (map)*), and a region drawn on an unapplied Calculate goes with the preview |
| before 0.9.111 | a result rewritten by *Apply — update tree* in a dialog that had been re-opened on another result of the same step text and edited, or re-opened on a result of a partial step (Radial Profile, Line Profile, an axis row), or of a step naming a setting the form has no field for (Phasor, PS Localisation) | the update ran the form's settings and stored them as the result's step: the step shown is what made the values, but not what the result was first made with. Re-run the original step on the input |
| before 0.9.84 | a *Gated Intensity* map made by a step replayed (a batch, a macro, *Paste parameters*, a refresh) on an item whose decay axis is SHORTER than the one the step was recorded on, when a recorded gate lay wholly beyond the new axis's end | the gate ran on the axis's last bin: the map is that one bin's counts (gate 2), or a ratio over that one bin (gate 1), and the note gives the bins as `[N-1, N-1]`. Such a step is now refused for gate 2, with the gate and the axis named, and gives the single-gate value for gate 1 with the note saying so |
| before 0.9.84 | a *Gated Intensity* step with no gate 2 (a bare batch step) | it was refused; it now runs the operation's own gate (nothing made before is affected) |
| with 0.9.84 | a *Gated Intensity* map made by a step with no gate 2, or from the dialog with gate 2 as it came up | gate 2 was bins 35 % to 85 % of the decay axis; since 0.9.85 it is the time window from the summed decay's peak, peak + 3 ns to peak + 9 ns (TTT01: bins 89 to 217 then, 89 to 211 now; `cell1-para_045.sdt` block 1: 89 to 217 then, 108 to 230 now). A map made from the 0.9.84 dialog names its bins and replays as it was |
| before 0.9.86 | a *Phasor* calibrated by a **reference point** (`calibrate` with `cal_g_meas`, `cal_s_meas`) whose point was read as the dialog and the manual said — "run Phasor uncalibrated" | an uncalibrated run takes the peak as time zero, and the calibrated run works over the whole axis with no shift: the point was in another frame, and the lifetimes are wrong by the angle of the peak's delay (a 2.0 ns decay calibrated with its own such point read 5.8 ns in `tau_phi`, 1.8 in `tau_m`). Read the point with *Time reference: IRF / reference* and nothing loaded (`{"phase_ref":"irf"}`) and calibrate again. The operation is unchanged; the instruction was wrong |
| with 0.9.88 | an *RT* or *RT_phasor* **step that holds no response and no `irf_model`** (a bare step, a recipe, a hand-written macro) | in 0.9.88 alone it used a Gaussian of 170 ps (`irf_fwhm_ps`) with its centre fitted; before it and from 0.9.89 it fits the Gaussian's centre AND width to the whole image's decay (Kai, 2026-11-15), and reads differently (the dual-detector file of 2025-12-15, binned 8: τ 2.3–3.3 %, θ 2.6–8.5 %, r₀ 0.4–6.6 % a pixel; a response of 250 ps read as 170: a 1.5 ns rotor +11 %). `"irf_model":"assumed"` asks for the 170 ps one; a step that gives `irf_fwhm_ps` and no model runs the fitted Gaussian and says in its note that the width was not used. A stored **result** does not move, and its stored step holds the response that ran: replayed as a macro, or re-run from the dialogs (which show a 0.9.88 result as *Auto FIR*), it runs as itself |
| before 0.9.88 | an *RT_phasor* step (or *RT* with `method: abplot`) with no response on a recording whose window has blank ends | its Gaussian was fitted to the whole axis, the blank ends included (1.78 ns wide on the dual-detector file, 0.29 on RT's fit path); it is fitted within the live window now, and the map moves |
| before 0.9.88 | the *RT* and *RT_phasor* dialogs with no response in the rows | the response, the phasor check plot and the θ band were empty before Calculate and showed the LAST run's fitted Gaussian after NA, G, the gate, the lifetime count, *Incomplete decay* or the window had moved; they show the operation's own response at once now. The tick box *Fit a Gaussian IRF when none is loaded* is the row **With no FIR** (*Auto FIR* / *Fitted Gaussian* / *None*) with **Auto FIR width** |
| before 0.9.88 | an *RT_phasor* result, or an *RT* result's `phasor_theta_ns`, on a recording that does not cover the decay axis | the closed form sums over the whole axis and misreads the lifetime there (long with the pulse early on the axis, short with it late: +5 % at 2.15 ns and −27 % at 8.0 ns on a twin of the dual-detector window) and the rotational time by a few per cent; nothing said so. The note and the dialogs say it since 0.9.88; the numbers are unchanged |
| before 0.9.87 | a *Phasor* result made with a measured response (`irf`) or a reference point on a recording that does not cover the laser's period | `tau_phi` is misread there (see *A measured response over a recording that does not cover the period*) and the note did not say so; it does now. No number moved |
| before 0.9.87 | a *Phasor* result with `phase_ref: "assumed"` on a short-lifetime item with no background (the whole period recorded) | its note could say "the recording does not cover the decay axis" of a decay that had only run out of photons (up to half of such items in a simulation); the test is stricter now. No number moved |
| before 0.9.87 | the *Phasor* dialog moved onto a result, or a step pasted into it, while a FIR was loaded in the form | the loaded FIR stayed in the form and went into the next Calculate, which was then not the step shown. The step's own FIR and reference point come back with it now, or are cleared when it has none |
| before 0.9.87 | the *Phasor* dialog's **Time reference** box (*Auto (use reference)* / *Peak align* / *IRF / reference* / *Assumed response*) | it is **Time zero / FIR** with *Peak* / *Auto FIR (Gaussian, width)* / *Loaded FIR / reference*. The operation's `phase_ref` values are unchanged and a stored step runs as it did; the dialog now writes the explicit value where it wrote `auto` (the same result) |
| before 0.9.86 | a *Phasor* step whose `phase_ref` was none of `auto`, `peak`, `irf` (a misspelling) | it ran as `auto` without a word; it is refused now |
| before 0.9.80 | an *RT_phasor* step, or an *RT* AB-plot (`method: abplot`), with a response (loaded, or the Gaussian RT fits when none is) and no `theta_min_ns` | the closed form's automatic floor was the response's full width at half maximum; it is a quarter of it now, the fit's rule. A rotational time between the two has a value where it was NaN (`cell1_-075um.sdt`, 8 × 8, the foil's two responses: θ on 3 670 pixels of 4 096 instead of 562, their median 0.157 ns instead of 0.389 — the fit reads 0.146). `theta_min_ns` at the response's width (0.293 ns there: the bins above half maximum, times the bin) with `n_harmonics: 2` gives the old map back to six digits. A result of 0.9.79's *RT phasor* dialog holds `n_harmonics: 2` and no floor: run again it has a θ on 1 968 pixels where it had 562 (median 0.21 ns for 0.39), and reopened it shows the new rules in its boxes (*automatic*, *auto: ¼ IRF*) beside the old map |
| before 0.9.80 | an *RT_phasor* or *RT* step with a response and no `n_harmonics` | the closed form used 2 harmonics; the count is automatic now — the harmonics the response passes, up to 8 (the result's note says how many ran) — for the AB-plot's map, RT_phasor's and the `phasor_theta_ns` plane beside a fit (the fit itself is unmoved). `n_harmonics: 2` gives the old count. A result of such a step reopens in the dialogs with *automatic* in the harmonics box. A step's `n_harmonics: 0` runs as one harmonic (the dialogs show 1) |
| before 0.9.80 | an *RT_phasor* or *RT* step that names `n_harmonics: -1` | automatic chose each pixel's count from that pixel's own two-harmonic θ, which read fast rotors high at ordinary counts (0.32 ns for 0.146 at 6 700 counts a pixel and channel); it is one count for the run now, read off the response |
| before 0.9.80 | an *RT* fit with a response | its `phasor_theta_ns` / `phasor_theta_se` planes held the fit's phasor seed, which read the band's edge where the closed form sat on it (4 096 "values" of 0.289 ns on the file above); they are the closed form's value now, as RT_phasor gives it (0.160 ns on 3 722 pixels), NaN on an edge. Every other plane of every fit is the same to the bit: the seed keeps the band and the count it had |
| before 0.9.80 | the note of an *RT*, *RT_phasor*, *Exp Fit* or *Phasor* result | "median over N pixel(s) with a value" gave the first plane's count for every plane; a plane with a value on fewer pixels than the first now says its own — "theta_ns 0.1601 (on 3722)" — and `<plane>_pixels` is beside `<plane>_median` in the result's facts (RT_phasor's lines in practice; a plane fuller than the first is not marked) |
| before 0.9.73 | a two-detector *RT* fit (`irf_par` + `irf_perp`) whose two responses had different areas — two foil decays as they are recorded | the ratio of the areas acted as a G nobody set (1.139 on the 790 nm foil file of 2025-12-15: a `G_factor` of 0.885 fitted as 1.008). RT 3.24.0 scales `irf_perp` to `irf_par`'s area; responses of one area are fitted as before |
| before 0.9.73 | an *RT* fit with a response (loaded, or the Gaussian RT fits when none is) and no `theta_min_ns` | the automatic floor was the response's full width at half maximum; it is half of it now. A rotational time between the two has a value where it was NaN; and because the fit's starts span the band every such map moves in its last digits (≤ 1e-4), two rotors (`n_theta: 2`) by up to 6 %. The AB-plot, RT_phasor and the `phasor_theta_ns` plane keep the full width and do not move |
| before 0.9.73 | the `chi2` plane of an *RT* fit with one IRF and a fit window, and of a fit with no response at all (`irf_model: none`, or the Gaussian not taken) | it was divided by every bin, not those that weighed: low by the fraction of the window left out (0.22 for 1 with 62 of 256 bins; 11 % on a tail fit from the peak). The other planes are as before |
| before 0.9.73 | an *RT* fit with no IRF loaded (the Gaussian response RT fits) of a file whose window has blank ends, or with `fit_t0_ns` / `fit_t1_ns` | the Gaussian was fitted to every bin and the fit started at bin 0; both keep to the fit window now |
| before 0.9.73 | an *RT* or *RT_phasor* step with `g_mode: gate` or `gate_map`, an automatic gate and `incomplete` on | G was read in the post-peak window of smallest I∥ / I⊥; it is read in the baseline before the rise now (0.919 → 0.881 on `cell1_-075um.sdt`). A gate given by hand is as before |
| before 0.9.74 | an *RT* fit with a response (loaded, or the Gaussian RT fits when none is) and no `theta_min_ns` | the automatic floor was half the response's width at half maximum (0.9.73; the whole width before); it is a quarter now. A rotational time between the two has a value where it was NaN (`cell1_-075um.sdt`, 8 × 8: 3 982 pixels of 4 096 instead of 1 912, their median 0.146 ns instead of 0.177), and because the fit's starts span the band every such map moves in its last digits. `theta_min_ns` gives the old floor back. The AB-plot and RT_phasor are as before |
| before 0.9.74 | the `durbin_watson` plane of a two-detector *RT* fit (`irf_par` + `irf_perp`) | it was NaN on every pixel; it is the statistic of the two channels' residuals now, each channel its own run |
| before 0.9.75 | an *RT* or *RT_phasor* map of an item binned along t (*Bin* with `bin_t`) | RT read the time step from the item's file facts, which *Bin* leaves at the file's step, not from the decay axis: the fit ran at the old step and every time came out smaller by the bin factor (a lifetime of 2.44 ns read 1.28 ns at `bin_t` 2). It reads the axis first now, as ExpFit does |
| before 0.9.72 | an *RT* fit (not the AB-plot) of a file whose TCSPC window has blank or rolled-off ends, a rise at its end, or a tail that steps up (most B&H TAC windows: `TTT01.sdt` bins 0–14 and 242–255) | every bin was fitted. RT 3.23.0 fits the live window (the note says which bins); `fit_t0_ns` / `fit_t1_ns` at the window's two ends give the old fit |
| before 0.9.72 | an *RT* step that gave `fit_t0_ns` together with an IRF, or `fit_t1_ns` with one IRF | `fit_t0_ns` was ignored when an IRF was given, and `fit_t1_ns` did not reach the one-IRF lifetime fit; both are the window now |
| before 0.9.93 | an *RT* step with `method: abplot` and `irf_shift_auto` (or an *RT_phasor* step written by hand with it — its dialog had no box), a measured response, on a recording whose TCSPC window has blank ends, unless `incomplete` was on with `g_mode: gate` / `gate_map` | the shift scan weighed every bin of the axis; it weighs the fit's window now, as the fit's own scan has since 0.9.72 (`cell1_-075um.sdt`, 8 × 8, G by hand: −9.51 bins and a lifetime of 6.25 ns → −0.11 bins and 3.33 ns). ⚠ With `incomplete` off on a decay that is incomplete the scan is wrong by either rule; by the new one it can take the map with it (−23 bins on that file), as the fit's does |
| before 0.9.93 | an *RT_phasor* result made with `irf_shift_auto` | its step did not hold the fitted shift (`irf_shift_fit`, `irf_shift_ns`) and its note did not say it; the map itself was calibrated with it. Run the step again to have the record |
| before 0.9.96 | an *RT* step with `method: abplot`, or an *RT_phasor* step, with `bin_model: integrated` (0.9.95 only) | the closed form inverts the sampled model and was handed the response where the integrated model places it: the lifetime read half a bin of phase long — 3.412 ns for 3.326 on a dual-detector file with the shift fitted, 3.402 for 3.300 on a twin. From 0.9.96 the closed form takes the response half a bin later under `integrated` (3.318 and 3.308). r₀ and θ do not move. Run it again. |
| before 0.9.96 | an *RT* or *Exp Fit* fit with `bin_model: integrated` in which a lifetime went far under a bin (dt/τ above about 20: a scatter-like component, a lifetime held near zero) | the integrated kernel lost its digits there (2·10⁻⁷ of the peak at dt/τ 24, 9 % at 38, a column of zeros at 49, NaN where e^(−dt/τ) underflows) — amplitudes of such a component were wrong or NaN. Fits whose lifetimes stay above a twentieth of a bin are unchanged to the last digits printed. |
| before 0.9.97 | *NTC*'s dialog with **Cursor pixel** (or a region) chosen and Peak mode at *Auto (global)* | the number under the decay was not the map's: the dialog marked the shown decay's own peak, where the map uses the one peak of the whole item. On an SPC-830 image binned 8 × 8 it differed from the map's cell at 40 of 49 cursor pixels, by up to 15 %. The maps themselves were right |
| before 0.9.97 | an *NTC* step with a manual peak given as `peak_bin` (what the dialog records on an item with no time step), run from the **Batch** window | the parameter table sent `peak_ns: 0` beside it and the peak ran at bin 0. Run the step again |
| before 0.9.97 | an *NTC* map of an image with few counts a pixel (a peak value near `bg_threshold`), or of photon data under the default threshold | nothing said that `ntc` reads low there (one unbinned SPC-830 block: 0.366 for 0.448), or why a photon item's map was empty. The numbers are unchanged; the result's note and the batch lane now say it. Bin first, or use `mean_arrival` |
| before 0.9.98 | the *Barycentric Mapping* dialog's preview with two or three endmembers, on any pixel outside their simplex (with two endmembers: every pixel off their line) | the preview was a closed form of its own (the nearest point of the segment, the clamped triangle), not the operation's solve: on an SPC-830 image binned 8 × 8 it differed from the map then written at 7 934 of 8 192 values, by a mean of 0.06 and up to 0.32. The maps themselves are unchanged; the preview now shows them |
| before 0.9.98 | a *BarycentricMap* step on a multi-channel image, run from the **Batch** window | the parameter table sent `coord_source: parameter` (the schema's declared default) and the step was refused; the bare step ran. The default is `auto` now |
| before 0.9.98 | a *BarycentricMap* result re-opened and applied again | a step with `sum_weight` or `normalise: false` lost them; endmembers with more than six decimals were rounded to six; on a multi-channel image a step of endmember spectra came up as the direct form (the channels as components), "restored"; a step on more than two coordinates (two harmonics) came up as a step on g and s. Apply would have written each over the result. They are kept (the line under the components table names what the form has no box for), and a step the form cannot show is not opened as one it is not |
| before 0.9.98 | a *BarycentricMap* map whose endmembers the data lies beyond | every pixel was given an end of the simplex (a map of 1.000) and nothing said so. The numbers are unchanged; the note counts the pixels outside the simplex (with two endmembers: beyond an end of their segment) and the batch lane warns at half or more |
| before 0.9.98 | *Phasor*'s **Barycentric unmix →** pressed with nothing calculated | it opened the Barycentric analyser on the FLIM item, where it cannot run, and wrote the components onto that item (`barycentric_vertices`). It says to Calculate first |
| before 0.9.99 | *NTC*'s dialog: a region drawn on the **map** pane | it was made a region of the *source* and, picked, became what Apply computed over; the map had no regions of its own, the dialog had no picture of the source, and the viewer's cursor was not drawn on the map nor moved by a click on it. Now as in Exp Fit: the source's picture with *Region (source)*, the map with *Region (map)*, one cursor. No number moves |
| before 0.9.99 | *NTC*'s dialog with **Whole image** picked, while the ROI Manager has a ROI selected | any change to the item's regions (a region drawn, pasted or deleted) moved the dialog's region onto the Manager's ROI, and Apply then computed inside it. The Manager's selection is taken when the dialog opens on an item and when you select a ROI there |
| before 0.9.99 | *Exp Fit*'s dialog, opened while the ROI Manager has a ROI selected | the first change in the scene after it opened (an item removed from the tree, a region drawn elsewhere) moved the dialog's region from the row picked onto the Manager's ROI |
| before 0.9.99 | *Exp Fit*'s dialog (and NTC's): a draw tool pressed and then *Select* again, nothing drawn | the next ROI to appear on the item — one pasted in the ROI Manager — became the dialog's region, and Apply's scope |
| before 0.9.99 | an *NTC* result with the peak / normalisation map, re-opened | the dialog's map pane was empty until Calculate; now it shows the result at once, the peak map in its selector |
| before 0.9.100 | an *NTC* step with the global peak and no end given for the peak search, on a decay axis of more than about 512 bins (a FIR recorded at 4 096 bins) | the search stopped 256 bins after its start, and a peak later than that was not found: the largest bin inside the search was taken (the foil's decays: `ntc` 19.2 and 9.09 for 0.034 and 0.029). It covers half the remaining decay now. Run again; on a file of up to 512 bins, and for `per_pixel`, nothing changes |
| before 0.9.100 | *NTC* with `peak_mode` `per_pixel` and `peak_smooth` above 0, on decays with missing samples (NaN bins) | a bin whose own sample is missing was given its neighbours' mean and could be taken as the peak; such pixels could come out with no value. Run again |
| before 0.9.101 | a *BarycentricMap* map whose coordinates are of the order of 10⁻³ or smaller (two or three coordinates a pixel; about 10⁻⁶ with tens of channels) | the solver's tolerances were absolute: fractions off (coordinates of 10⁻³: up to 0.004; 10⁻⁴: up to 0.93) or no value at all (10⁻⁵ and under). It works in the endmembers' own units now. Phasor coordinates, normalised spectra and raw counts are far from it: there the maps moved by a rounding (at most 6·10⁻⁸, measured on Kai's files). Run again |
| before 0.9.101 | a *BarycentricMap* step with `sum_weight` of about 0.01 or less, or endmembers nearly on a line | the solver stopped short of the optimum: three endmembers on an SPC-830 phasor map at `sum_weight` 0.01, fractions up to 5·10⁻⁴ off and the outside count 7 311 for 7 296; at 0.005 up to 2·10⁻³; endmembers 10⁻⁴ off a line, up to 1.2·10⁻². The new map is the nearer to the exact optimum in every case measured. Run again |
| before 0.9.101 | the *Barycentric Mapping* dialog on a movie or a Z stack, with the frame or Z window wider than one plane | the preview pooled the planes (intensity-weighted by default), which the map — unmixed plane by plane — never holds. The rows show one plane now |
| before 0.9.101 | the *Barycentric Mapping* dialog closed or cancelled; *Phasor*'s or *NC-PCA*'s **Barycentric unmix →** | the handles were written onto the source item (`barycentric_vertices`) on every close, and the components onto the map at once — an item changed by a look. They are written by Apply only (through a trial set, on each trial — they went onto the first only); on an image of channels not at all (the first two numbers of each spectrum were written as a (g, s), and nothing read them) |
| before 0.9.101 | the *Barycentric Mapping* dialog on an image of channels with a missing sample, endmembers found automatically | the pixel with the missing sample was picked, its NaN went into the step, and Apply failed with "need ≥ 2 vertices" while the form showed three; the preview was blank. Only pixels measured in every channel are candidates now |
| before 0.9.101 | the *Barycentric Mapping* dialog on a multi-channel image, the direct form (the channels as the components) | the preview showed each channel's share of the pixel's sum and Apply wrote the operation's unmix, which is not that (Known Issues). The preview is the map now; a missing channel is no value (it read 0) |
| before 0.9.104 | the viewer's picture and **Display panel** for an item with a second navigable axis (a two-detector item's `ch`), after the viewer had been on another item and back | the axis's row was gone from the Display panel and the picture was the SUM over that axis (the two detectors added), not the plane picked before; the map pane of an analyser dialog was then on channel 0 whatever was picked. Nothing made by an operation is affected (the picture only). The item's remembered display is applied as it was left |
| before 0.9.104 | an *NCPCA* result on an item of more than one channel (two detectors as channels) that keeps a FIR for each channel | channel 0's FIR was used for every decay, and the note read ONE phasor point and one pair of lifetimes for both detectors (on a dual-detector file 3.08 ns for the detectors' 3.06 and 3.41; the note said which FIR was used). The score maps, the loadings, the scree and the mean are unchanged. Run the step again for a reading a channel (NCPCA 3.2.0) |
| before 0.9.104 | an *NCPCA* result read with a FIR: the two ends and the line of a component whose scores are only noise | they were given like any other (on `cell1_-075um.sdt` block 0, PC1 "meets the lifetime curve at" 1.39 and 3.46 ns binned 8 × 8, 2.33 and 4.18 unbinned: the line moved with the noise). Now each component's scores are held against the Poisson noise of the photon counts, the note gives the number, and under `min_over_noise` times (1.5 by default) the component is not read; `min_over_noise` 0 reads every component, as before. The score maps, loadings, scree and mean are unchanged. Run again for the note and the points |
| before 0.9.104 | *NC-PCA*'s dialog: a region drawn on the **PC map** pane; **Restrict to selected region(s)** | the region was made a region of the *source*; the map had no regions of its own, there was no picture of the source, and the viewer's cursor was not on the map. Now as in Exp Fit, NTC and Barycentric Mapping: the source's picture with *Region (source)* - the row picked is where the analysis runs, in place of the tick box - and the PC map with *Region (map)*. No number of the operation changed |
| before 0.9.100 | *NTC* with the `pre_peak` background on a file whose first bins are blank (a TAC range's start) | not wrong, but it takes off less than the floor, or nothing: it averages from bin 0 (measured: 0.448 where the floor taken off reads 0.397). `bg_mode` `pre_rise` (the dialog's *before the rise*) takes the recorded bins before the pulse |
| before 0.9.72 | an *RT* step with `irf_shift_auto` | the shift is fitted within the fit window, from several starts, and stays 0 unless the fit gains on it; the old scan could be bins off on a window with blank ends (−9.5 bins measured). The shift that ran is in the step (`irf_shift_fit`) |
| before 0.9.72 | the `chi2` plane of a two-detector *RT* fit with a fit window | it was divided by all the bins, not those that weighed (0.79 of its value for a window of 203 of 256) |
| before 0.9.71 | an *Exp Fit* map of global analysis (`fix_tau`) with `phasor_seed` on, of photon data or with `irf_shift_mode: per_pixel` | the phasor seed replaced the lifetimes the step holds, so each pixel's lifetime was its own phasor lifetime and not `tau_init_ns` (a 2-channel photon fixture held at 1.5 ns read 0.08 ns at the median). At 0.9.71 the seed does not apply under `fix_tau`: the lifetimes are `tau_init_ns` and the note says the seed was not used. Image data without a per-pixel shift was not affected (its shared solve never read the seed). |
| before 0.9.70 | a *ROI Extract* step written by hand with no `reduction` (a step the viewer recorded names it, and is unchanged); the ROI Manager's Mean / Sum box left as it came up | the default was `mean` (0.9.70: `sum` — Kai: a sum of counts is counts — and still `mean` on an item with a parameter axis, a fitted map). An extract made for a fit of its decay is worth re-making as a sum: Exp Fit on a mean weights the bins wrongly (TTT01, a 3 111-pixel region: 2.35 ns from the mean, 2.29 from the sum, the mean's χ² 0.003). A macro that relied on the old default: add `"reduction": "mean"`. A session saved lean re-derives such a hand-written extract as a sum when refreshed |
| before 0.9.70 | the *Exp Fit* dialog's readout (the lifetime it shows for the cursor pixel, a ROI or the whole image) and a `_fit` curve saved from it | the dialog fitted the region's decay with a routine of its own — weights from the data, its own starting values and response alignment — not the operation's: on weak decays it read 10 % and more off the map (and an ordinary lifetime where the map held NaN); and the cursor pixel's decay pooled every z plane, and on photon data every detector channel, where the map is fitted per plane and channel. The maps themselves are unchanged in 0.9.70; a saved `_fit` curve of a weak region is worth re-making |
| before 0.9.69 | a ROI drawn on an analyser dialog's own preview picture while the main viewer's active panel showed another item | it was added to the active panel's item, not to the item the dialog was working on (0.9.69: the item the dialog names). In Exp Fit a region drawn on the parameter map went to the source (or the active item) and was never listed beside the map; from 0.9.69 it is the map's own. Such a ROI is now named by its shape ("Rect 3"), as the ROI Manager names its own (it was "Scan 3"). Nothing computed changes — only where such a ROI is stored and what it is called |
| before 0.9.68 | an *ExpFit* step with no `fit_t0_ns` (a bare step, a recipe or set without it — not one the dialog made, which always records its slab), with `fit_method: reconvolution` and no `irf`, with `irf_align: false`, or any ExpFit map with a lifetime at a bound | a tail fit with no start began at 0.6 ns, in the rise of a typical decay (0.9.68: at the peak — the latest detector channel's), which reads the rise as decay (TTT01, peak at 1.37 ns: median 3.705 ns; from its peak, as at 0.9.68, 2.428); reconvolution with no `irf` ran as a tail fit (the note said so) where 0.9.68 fits a synthetic Gaussian response of 170 ps (`irf_shape`, `irf_fwhm_ps`); an IRF not peak-aligned was read from its bin 0 at the window's first bin — the window's start in bins early (12 at 0.6 ns on a 48.9 ps grid), which the shift fit absorbed or did not — where 0.9.68 reads it on the data's grid (and refuses, with the reason, a response with nothing in the window, which came back all NaN); and a lifetime that ran to a bound of the fit (1/100 of a bin, 100 × the window — 943.016 ns on TTT01 — or `tau_min_ns` / `tau_max_ns`) was written as the bound, where 0.9.68 writes NaN and counts it in the note (TTT01 from its peak: 476 pixels of 199 816). Re-run such steps where the lifetime matters |
| before 0.9.67 | a fitting analyser (ExpFit, GaussFit, LinFit, RT, YTfit) with *Save fit curve* on: *Calculate*, then *Apply* | no curve item was saved beside the result (the direct Apply saved one): the path that admits a Calculate's result to the tree never attached it. Re-run with Apply, or Calculate then Apply at 0.9.67, where a curve is wanted. And an *ExpFit* step on a decay axis with no time step: the window the dialog had recorded (in bins) was ignored and the whole axis fitted — the dialog's step and the bare step differed there; at 0.9.67 a given bound is read as a bin (one not given is that end of the axis), so a step written in ns for a calibrated item fits a window of a few bins there — the note says so |
| before 0.9.66 | an *Eventfinder2D* table of the matched method (`method: matched`) | the suppression read "shares a pixel" on the stronger object's own pixels alone, so a weaker object abutting it without overlap — a one- or two-pixel fragment the join had refused one pixel off an event's edge — stood as a row of its own beside the event (DF0163's reconstruction: 2 of 15 rows, 0.74 µm / 4 ms and 0.29 µm / 16 ms from their events); at 0.9.66 the object's 4-neighbours count too and the fragment is the event's — 13 rows at the same bar, the other rows unchanged but `object` and `roi` renumbered and `interval` where the previous event at a site was a fragment. The null's objects merge the same way, so **every matched table's null count and `p_false` move** (the reconstruction's null 238 → 159; MUnit_1's 24 → 18, 46 → 30 with one resolved pulse's `criterion` 78 → 56, its rows and bars standing), and where the FDR's step falls between rows the bar can move. Re-run the matched method where `p_false` matters, and wherever a 1–2-px row sits a few ms from a large one |
| before 0.9.65 | an *Eventfinder2D* table of the matched method (`method: matched`) | stage 2 followed the pixel order (the join's refusals, the suppression's chain), so the table was one orientation's and one order's; at 0.9.65 the join's unions are tried strongest link first and a candidate shares a pixel with the stronger object's own pixels — the same movie mirrored gives the mirrored objects, and the rows move where the order decided: DF0163's reconstruction 15 → 15 with 12 in common (the bar 27.2 → 30.8, the 0.424 s object in, the 0.480 s one merged); MUnit_1 (Kai's item, the slow bank) 4 objects / 8 rows → 3 / 7 at a bar of 487, the 721-z wave of 20.03 s read on 120 px for 1 673; the kit's train 10 of 10 either way. Re-run the matched method on every movie whose table matters |
| before 0.9.64 | an *Eventfinder2D* table of the matched method (`method: matched`) | two things can move a row: the suppression met an object's candidates in the standard library's order among objects of one peak frame (a table made in the viewer on Windows could differ from the same step run headless, one object of 15 on DF0163's reconstruction) — now one fixed order (by peak frame, then pixel) on every build, which is the Linux order: **a table made on Windows is the one that moves** (Kai's DF0163 reconstruction: row 11 becomes T 0.480 s, z 61.7, 9 px for 0.424 s, 41.24, 35 px, and `p_false` on six rows and one `lifetime_ms` with it); and the null's tail was fitted on the top tenth alone, one object on a null of 10–19 (MUnit_1 through the current Align: the bar 286 for 2 objects, now 124 for 4) — now on at least 10 objects, at most half the null, none under 6, so every null of 6–99 objects fits its tail on more objects than before and `p_false` moves on every row (the rows themselves move only where the bar does). A null of 100 objects or more fits its tail on the same objects as before, and its bar moves only through the even-count median (a tail on an even number of objects reads the mean of its two middle excesses). Re-run the finder where the note's tail line names fewer than 10 objects, where `p_false` is quoted, or where a table was made on Windows |
| before 0.9.62 | a *Scan Reconstruct* image or movie (`histogram`, `splat`, `scatter`) and everything made from it — Kai's DF0163 and DF0086 reconstructions among them | a cell no sample of the frame reached read **0** — the corners outside a spiral in every frame (24 % of DF0163's samples, 36 % of DF0086's), the cells the spiral missed frame by frame — a fake measurement: dF_R's and Detrend's noise laws were anchored at I = 0, Eventfinder2D's smoothing blurred the zeros into the edge pixels (6 of DF0163's 18 template events), and PSDiffusion2D's own rule caught only the corners, so the ~48 cells a frame the spiral missed inside the cloud entered its fits as dips (DF0086: D_glob 172 with them, 154 with every unvisited cell missing). Since 0.9.62 such a cell is missing (NaN). Re-make the reconstruction and what hangs on it |
| before 0.9.60 | a *DiffusionMap*, *FluxMap* or *RICS* result of an item with missing samples (NaN: an aligned movie's uncovered band, a frame written missing, a Detrend hole) | each read a missing sample as 0 before its filters / FFT: a hole of 0 bent DiffusionMap's and the flow's derivatives within 3.5 σ of it and a missing frame gave a huge ∂ₜc; FluxMap's front mode read an upstroke at a band's end (a fake onset) and a missing frame dropped every pixel's onsets; RICS correlated a dark hole in every frame (D 4.7 for 11.8 with a band of 3 columns). Since 0.9.60 a missing sample is left out. Re-run them |
| before 0.9.57 | a *Bin*, *ROI Extract*, *dF_R* (with a neighbourhood, a frame window or region traces), *Arithmetic* `baseline`, *AdaptiveBin* or *LineProfile* result of an item with missing samples (NaN: an aligned movie's uncovered band, a frame written missing, a Detrend result where its correction was undefined); a picture projected with *Sum* or *Max* where a pixel had nothing measured | one missing sample made the whole block, region sample, window (and every later x and frame of dF_R's running sums), the whole baseline-subtracted output, or every AdaptiveBin output NaN; Bin's `max` / `min` / `median` depended on where a NaN sat; the picture drew 0 where nothing was measured. Since 0.9.57 a missing sample is left out (the measured samples' sum or mean; NaN only where nothing was measured). Re-run them |
| before 0.9.56 | an *Align* result made by detection against one reference frame (the bare step's default, frame 0) — and whatever was made from it; any *Align* result with `wrap` off; a *Detrend* result whose note names whole frames; an *Eventfinder*, *Eventfinder2D* (template method) or *PeakDetect* table of an item with missing samples (NaN: a Detrend result where its correction was undefined, an earlier *Align* result's NaN margin) | a detector's false peak was applied as a shift (an in-vivo movie against frame 0: 40 frames 11–65 px off) — 2.1.0 repairs it against the record's aligned mean; the band a shift uncovers was 0, read as a dip in every trace downstream — now missing (NaN); a whole frame Detrend flagged was left in — now missing; a missing sample near an event lost it in the template detectors and the peak search — now bridged. Re-run from the raw movie |
| before 0.9.49 | an *Eventfinder*, *Eventfinder2D* or *PeakDetect* event table made with no `max_event_rois` (every dialog run, a bare batch step) | the limit was a fixed 2 000; it is now the field's pixel count (x by y; a line scan its length), at most 20 000. A table re-derived (a stale refresh, a lean re-open) runs at the new default: a run that wrote no footprints under 2 000 (a 128² movie per pixel: "not written") writes them now, and a per-pixel run on a 16 × 17 reconstruction can no longer write more than 272. The rows are unchanged; only the ROIs and the note move. The per-pixel footprint kind (`footprint`) did not exist: a movie's footprints were pixels, as the default still gives |
| before 0.9.48 | an *Eventfinder*, *Eventfinder2D* or *PeakDetect* event table of an item that names its unit (an electrophysiology trace in pA, a *dF_R* result made from 0.9.48 on); a *dF_R* result; a *PeakDetect* result's note | the table's `amplitude`, `F0`, `height` and `area` said "counts" whatever the item's unit (the numbers are the same); a *dF_R* result named no value (a finder run on it labelled its trace "F"); *PeakDetect*'s note was appended to the note its input's result inherited. Re-run for the labels. **And the template banks of 0.9.48**: a template whose rise is more than 0.398 of its decay runs to its peak + 2.5 decays and on until the return-to-baseline guard's samples lie past that (it was cut at 3 decays from the onset, where its own tail could fail the guard), and an upper decay or rise bound within a quarter step of the rung below replaces that rung (4–36 ms at step 2: 4 8 16 36, it was 4 8 16 32 36) — an *Eventfinder* / *Eventfinder2D* run with such a bank re-made gives slightly different rows; the default bank (rise 1 ms, decays 4–48 ms) is unchanged |
| before 0.9.45 | an *Eventfinder*, *Eventfinder2D* or *PeakDetect* event table | no footprints: the events were not written as ROIs, and a per-pixel row's `roi` was 0 (a region traced as one kept its number). Re-run the finder to have them |
| before 0.9.44 | a *Detrend* of an analog detector's channel on an offset (a PMT line or movie, a Femtonics `UG` / `UR`) with no `bg_offset`, or of any line scan with the auto neighbourhood | the black level was 0, so an offset was read as signal: the auto neighbourhood took each pixel alone and the bleach of the signal stayed (a PMT line's signal bleached to 0.62 kept 0.62; now estimated per channel, 0.92); on a line the auto window held k pixels where it counted k²; and photon pulses cleared the glitch bar where the noise law came out a constant (a field of one intensity: 1 % of a flat PMT field's samples flagged, now its glitches alone) |
| before 0.9.43 | a *Detrend*, *dF_R*, *Image Entropy* (across time) or *PSDiffusion2D* event run on an analog detector's channel (a PMT line or movie, a Femtonics `UG` / `UR`) or on a spiral reconstruction; a *Scan Reconstruct* `max` / `min` image | the movie's noise was estimated with the photon pulses clipped out (a PMT channel's σ 2–10 × low: Detrend flagged the photons as glitches — 8 % of the samples on one line — and dF_R's floor and z_peak read on the electronic noise alone); and in *Detrend* and *dF_R* one noise law held for every pixel (a reconstruction's pixels spread 0–4 × around it; *Image Entropy* and *PSDiffusion2D* keep one law); a *Scan Reconstruct* `max` image read 0 in a cell whose samples were all negative, a `min` image a cell's 0 as unset |
| before 0.9.42 | an *Eventfinder* or *Eventfinder2D* event table (template method) | `p_false` read high: the null control reversed the templates, which made its tail guard a different test (131–147 % of the noise on white noise); and *Eventfinder2D*'s 1-in-4 control was multiplied by 4 after merging across neighbours, up to 4 × over where a candidate spans pixels (`p_false` 1 on every row of an in-vivo GCaMP movie). The rows are unchanged; their `p_false` and the note's control counts are what to re-make |
| before 0.9.40 | a *PeakDetect* features run (`feature_axes` xyt, or auto on a movie) whose parameters had no `min_peak_dist` (a bare batch step, a hand-written macro; the dialog always wrote it); a *PeakDetect* run with its lengths in `ms` | the features run had no separation along T — two events at one site closer than 5 frames were two rows — while the schema and the dialog said 5 frames; it is now 5. An `ms` length that is a whole number of frames to within rounding was a hair either side of it (5 frames of 0.99968 ms, 4.9984 ms, read 5.000000000000001 frames; on DF0086's own clock, 0.99967998266 ms, the dialog's 3 frames read 2.9999999999999996), so the ms step and the frames step could part at the edge of a width; it is now that number of frames, as Detrend 2.1.1 — the dialog's ms step is the bare step's frames step (PeakDetect 2.2.0). Run it again for the new rows |
| before 0.9.39 | an *Eventfinder2D* table made with `null_fraction` 0; an *Eventfinder2D* legacy map (`output: map`) with a region or a channel choice | `p_false` read 0 — "certainly real" — on every row, but no null control was run; the correlation map read 0 ("no change") outside the region, and both methods' maps 0 on a channel not searched — nothing was searched there. Since Eventfinder2D 2.9.0 all three are blank (NaN) and the note says the control was not run. Run it again for the blanks |
| before 0.9.30 | a *Detrend* with a length in seconds (`bleach_scale_seconds`, `spike_win_seconds`, `period_*_seconds`, `periods_seconds` — the dialog's step with Units = seconds; since 0.9.30 its default on a calibrated item) that is a whole number of frames | the seconds were divided by the frame time as they came (11.2 s on a 0.1 s clock was 111.99999999999999 frames, not 112): arPLS, iterating to a tolerance, could come out about 1e-5 from the frames step. Now such a length is that number of frames, the dialog records a shown length that is a whole number of frames to within its last decimal as exactly that (3.7333 s on a 1000/30 ms clock is 112 frames), and the two steps are one to the bit (Detrend 2.1.1); a length that is not a whole number of frames is unchanged |
| before 0.9.29 | a *Detrend* with no `bleach_scale` (a bare batch step; not the dialog's) | its arPLS / AsLS stiffness was λ = 1.00 × 10⁵ (a scale of 111.7 frames); the default is now the 112-frame scale, λ 1.01 × 10⁵ — the same step as the dialog's. The baseline differs in the third digit; a step that gives `bleach_lambda` is unchanged |
| before 0.9.91 | every dialog, help page, note, message and manual page that said **IRF** | it says **FIR** — the finite instrument response, the instrument's own response to the excitation pulse — throughout (Kai, 2026-11-16). The parameter names keep `irf` (`irf`, `irf_model`, `irf_source`, `irf_shift_ns`…), so steps, recipes and macros run as before; a result made before keeps the words of its own note. A step's one-line summary says `+FIR(reconv)`, `fir=gaussian` where it said `+IRF(reconv)`, `irf=gaussian`. No number moves |
| before 0.2.189 | an edit in place (Flip, Rotate, Shift, … with *Apply*) on the item shown in a column | the column re-read the item's old array, which the edit had freed: it can crash, or lose the axes and the plane shown (back to the middle plane / first frame). Fixed: the column holds the array it shows, and keeps the projection and the plane through the edit |
| before 0.2.189 | a fitting analyser (ExpFit, GaussFit, LinFit, RT, YTfit) with *Save fit curve* on: *Apply — update tree* on a result saved from a *Calculate*, or *Calculate* then *Apply* on a result with its curve | a new result was put beside the old one instead of updating it (the fit curve was counted with the outputs). Delete the extra if it is not wanted |
| before 0.2.189 | the *Modified* time of a result, or of an item edited in place, in a session saved then | it is the source file's date (a result copied its input's; an edit did not change it), in UTC. What is imported, made or edited from now on reads the computer's local time |
| before 0.2.187 | a length (µm, µm², µm²/s, a position) measured on an image whose file gave no pixel size — a PNG, a video, a TIFF with no unit, an `.spc` | the number is in an assumed scale (1 µm per pixel; 0.1 µm for an `.spc`) and its note did not say so. Reopened, such an item is marked (an axis not calibrated, at 1 µm per pixel); set `dX_um` / `dY_um` and refresh what was derived |
| before 0.2.187 | a TIFF exported from an item that was not calibrated (a generated item, one whose scale was set as a note rather than in dX / dY) | the file carries no scale for ImageJ and other readers (unit = pixel); FIMAS reads its own back at the item's steps but now marks them assumed. Export it again |
| before 0.2.151 | an Exp Fit lifetime map of **photon** data with more than one detector channel | all channels were pooled into channel 0 |
| before 0.2.151 | anything derived from photon data with a **Z** axis | planes were folded or photons lost |
| before 0.2.155 | curves read off the trace panels of a photon Z stack, or of any item in a picture other than x–y | they were not of the data shown (the picture and the operations were not affected) |
| before 0.2.155 | *Intensity* of an item with a decay axis and no x or y axis (a decay per frame, e.g. from ROI Extract) | gave zeros |
| 0.2.154 or earlier | a macro saved from the Batch window | carries values the form invented for parameters nobody set: open and save it again |
| before 0.2.158 | an Exp Fit made **from its dialog** with a fit window | about half of the window positions were fitted one decay bin earlier than drawn |
| before 0.2.158 | a Gauss Fit or Linear Fit made **from its dialog** on an item with a decay axis | fitted decay bin 0 alone instead of the summed decay |
| before 0.2.158 | a measurement that ended by its collect time while streaming to disk, followed by another run | the second run's photons went into the first run's file |
| before 0.2.163 | curves read off the trace panels (*Image mean*, *ROI mean*, a binned cursor) of an item with NaN in it | were NaN wherever one pixel of the source was; they are now the mean of the pixels that have a value (the picture and the operations were not affected) |
| before 0.2.164 | a PS Diffusion 2-D tensor of a **reconstructed sparse scan** (Scan Reconstruct with the mirror positions; cells at 0 where the scan did not go) | the zeros were fitted as measurements: 70 (38 – 120) for a true 40 with a third of the cells missed, R² 0.38. Re-made it is 39.5 (38.5 – 40.8). A movie without such zeros is unchanged |
| before 0.2.165 | a **macro or pipeline** with a PS Diffusion 2-D step that names no `mode` (a result already made is not affected) | the step was the covariance (σ²) model and runs the point-source model C(r, t) now: add `"mode":"spread"` to the step to keep what it was |
| before 0.2.169 | a PS Diffusion (1-D, point-source model) or PS Diffusion 2-D result on data with samples at or above the saturation level | clipped samples were marked after the baseline was taken off, and those it took below the level were fitted as they stood: a line through the release clipped at 60 000 read 365 for 405 from the whole window and its offset 3.8 µm off; frames clipped at 0.4 of the peak 34.5 for 40.6. Re-made: 405, 0.3 µm; 40.5. The end user's DF0056 through the release (the window to 100 ms) 26 / 30 → 168 / 158 |
| before 0.2.169 | a PS Diffusion 2-D result with the windows automatic on a movie whose release is clipped at its centre | the detector left the clipped samples out, found the release late and put it in the baseline: the kit's source on a 12-bit detector read 194 / 126 for 40; re-made 40.0 / 40.0 |
| before 0.2.163 | a Scan Reconstruct image made with `method: scatter` | re-made, it is another draw of the same photons (the same statistics, not the same pixels); a cell of more than 16.7 million photons had stopped counting |
| before 0.2.170, **Windows** | a Scan Reconstruct of a **spiral** (one frame a stored row) of more than 46 341 rows — 46 s at 1 kHz | the frame's rows were found in a 32-bit number that overflowed: every frame after 2^31 ÷ rows came out empty (a minute at 1 kHz: from 36 s on), and past 2^32 ÷ rows took other frames' rows |
| before 0.2.170, **Windows** | photons placed through a **scan map** (Scan Reconstruct, Photons → Points) when the map's samples a frame × its frames pass 2^31 — 4000 samples a frame at 1 kHz for 9 min | the map's sample count overflowed: every photon was dropped, or those after some point |
| before 0.2.170, **Windows** | an Adaptive Bin *Partition* with the *Variance* criterion along a short axis of a movie whose other axes hold 2^31 values or more | the count overflowed: every bin grew to its cap |
| before 0.2.171 | a PS Diffusion (1-D) **pool_trials** joint D (`D_joint`, `_Dpool`) whose trials × frames × pixels passed 80 000 | the joint fit was thinned along x alone: from trials × frames ≈ 20 000 a frame kept four columns (0.55 for a true 0.5), from 80 000 only the line's edge (24.6 ± 2e8). Now along time first, each frame's profile whole: 0.50. The per-trial mean and the average's fit were not affected |
| before 0.2.170 | an **Align** of an item with pixels that are no number (a dF/F or Detrend result, a region left NaN) | the frames holding one were not moved (Linux) or emptied (Windows), and the step's record of its shifts was not readable: an analysis timed by the aligned movie's samples read it as not aligned |
| before 0.2.160 | a Colour Composite made **from its dialog** of an item with more than one frame, z plane or decay bin | each plane was scaled to its first frame / plane / decay bin, not to the whole plane: later, brighter frames are clipped |
| before 0.2.160 | a Radial Profile of a **movie** made by a second Apply from the same dialog, or after the movie had been shown again in that session | after the first Apply the panel showed the movie as an x–T strip, and the dialog read its origin off that picture |
| before 0.2.160 | an "_aligned" item made by Apply on an untouched Align dialog | it is a copy of its input (the table was all zeros) |
| before 0.2.162 | a Radial Profile made while the panel showed the item as x against T or x against z | its origin was read off that picture: y = 19.5 on a movie of 12 rows (the item's note gives the origin used) |
| before 0.2.161 | a Phasor made **from its dialog** with the period as it came up (the whole decay axis) and no response or reference | the lifetimes read low by the delay of the decay's peak behind the pulse: 1.68 ns for a true 2.0 behind a 0.24 ns response, more behind a wider one |
| before 0.2.161 | a Phasor calibrated by a response trace (`irf`) with the default `tau_model` | the lifetimes are half a decay bin long: +0.10 ns at 2 ns with 0.1 ns bins, +0.01 with 12 ps bins |
| before 0.2.161 | a Phasor made **in a batch** (or from the graph) by a step that gave no `t_duration_ns` | used a period of 9 ns whatever the data; it is now the decay from its peak to its end, so (g, s) moves (a single lifetime's `tau_phi` and `tau_m` do not, on an axis longer than 9 ns from the peak) |
| before 0.2.161 | a Phasor made with neighbourhood binning (`bin_radius` above 0) | its lifetimes were the classical ones whatever `tau_model` said: 5 % short at 128 decay bins a period (g and s were right) |
| before 0.2.172 | an analysis with **Restrict to selected ROI** ticked, or a region chosen in its list, where the ROI had been drawn with the panel on **x against T or x against z** (Phasor, Gated Intensity, NTC, RICS, PixelStimLogic, YTfit, Event Finder, Event Finder 2-D; dF/R left such a region out of its traces) | the ROI was left out without a word: the whole image was computed; the previews of Gated Intensity and NTC showed the image's rows at the strip's numbers |
| before 0.2.172 | a **Line Profile** whose line was drawn with the panel on x against T | the image was profiled along a line at the same numbers (x, frame read as x, y) |
| before 0.2.172 | a **PS Localisation** with a seed clicked on x against T; a **Radial Profile** whose centre was picked on x against T before the panel went back to x and y | the click was taken as a place on the image: (x, frame) as (x, y) |
| before 0.2.172 | anything read off a cursor-following preview (Exp Fit, Gated Intensity, NTC, Phasor, RT, RT phasor, NC-PCA, Barycentric map, Colour space, Peak detect) after a click on x against T | it showed the pixel (x, frame) of the shown frame, not the pixel clicked (previews only: no result was affected) |
| before 0.2.173 | a **macro or pipeline with an AutoAlign step** | AutoAlign is retired into Align (it was the earlier whole-pixel drift correction): the step is refused, and the message says so. Replace it by Align — `{}` aligns every frame onto frame 0 as AutoAlign did; its `ref_frame` is Align's `ref_index` |
| before 0.2.173 | an **Align** with `ref_index` past the last frame | it aligned onto frame 0 without a word; it is refused now |

**Which version made a result** is recorded with it from 0.2.163 on (the operation's own
version and FIMAS's: the Output panel's *Made by*, the Metadata panel's `made_by`, the graph's
tooltips; saved with the graph, in sessions and subtrees). A result made before says *version
not recorded*. An item exported as `.fimas` carries no graph and so no version; nor do exports
to TIFF or text (ASCII, CSV).
