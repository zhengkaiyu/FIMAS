# FIMAS ROI Subsystem — As-Built Manual & Design Summary

**Scope.** This document is the reference for the ROI/mask subsystem as it
stands after the 2026-06 ROI work and the changes since. It captures (a) the
design principles, (b) a user manual, and (c) the developer interface for
extending it. It is a
section-level summary; at project end all section docs are joined and taken
through a final optimisation + unified user/design documentation pass.

**Authority.** Ground truth is the code in `core/`, `display/`, `tools/`. Design
intent: `FIMAS_ROI_Design.md` (the staged plan) and this manual (as-built).
Future n-D extension: `FIMAS_nD_ROI_Design.md`. (The two design documents and
the code are in the source repository, not in the release ZIP.)

---

## Part A — Design principles

1. **A ROI is a *selector*, not a result shape.** It selects in space; the
   non-spatial axes (TCSPC, T, channel) are never selected by the ROI — an
   *operation* decides whether to reduce over or preserve them. So a ROI
   result's dimensionality is a property of the operation, not the ROI.

2. **A ROI/mask is an *index set*.** The canonical evaluated form is the set of
   selected pixels. Geometric shapes rasterise into it; computed masks
   (threshold, future segmentation) populate it directly. **Nothing materialises
   data until an explicit Extract.** Traces, analysis, and restriction all pass
   the ROI's *indices* to the parent data and read on demand.

3. **Two tiers / lifecycle.**
   - *Inspection ROI* (default): lightweight geometry stored **on the host item**
     (`FIMSDataItem::rois`), not a tree/DAG node. Drives live readout. Zero copy.
   - *Materialised extract* (explicit): becomes a child `FIMSDataItem` with
     `parent_ids` + provenance — a real `OperationGraph` node, re-runnable and
     dirty-propagating.

4. **Coordinates: display-plane indices + physical anchor.** Geometry is stored
   in pixel indices of the plane it was drawn on, *plus* a per-axis physical
   anchor (origin/step) so it can be re-rasterised onto another resolution of the
   same structure (e.g. a binned copy). Within an item, interaction stays index
   based (no drag jitter); only *cross-item* transfer maps through physical
   coordinates. When an item's calibration is edited - or reaches it from the
   item it was made from, or is undone - the regions drawn on it keep their
   pixels: their anchor becomes the item's axes as they are now *(0.9.134;
   `OperationGraph::restamp_roi_anchors` - until then they kept the old axes,
   and EventExtract, EventReview and the event search read them on other
   pixels)*. The same holds when an item that went out of date at such an
   edit is refreshed, and for the regions recorded in the steps made from
   these items *(0.9.139)* - each of which names the item it lies on, where
   that can be told, and follows that item alone *(0.9.141: by its numbers
   alone a recorded region could be taken for another item's, see the
   Operations Manual; a region of another grid, or with no anchor, names
   none and follows nothing - 0.9.142)*. A region pasted from an item of another grid is
   remapped onto the item it is pasted on - by position - and anchored
   there, so it is that item's own from then on. Onto a grid of another
   step - an image's region onto its binned copy, or back - a rectangle, a
   square and a mask are carried as the PIXELS they cover *(0.9.140; Kai,
   2026-12-03: "roi carries forward with bin")*: pixels 4..7 of an image are
   pixels 2..3 of its copy binned by 2, and 2..3 there are 4..7 on the
   image; a mask's pixel is in when any pixel under it is. A square stays a
   square of whole pixels where the two sides cover as many; on a grid
   binned differently along x and y it becomes the rectangle of the pixels
   it covers *(0.9.142)*. *(Until then a rectangle covered one binned pixel
   too many on each far side - 9 for 4 - came back one pixel short, a
   square thinner than a binned pixel took 2 per side, and a mask was not
   carried at all.)* **A mask of another size is carried by the ROI
   Manager's Paste only** *(Kai, 2026-12-05)*: an analyser dialog's paste
   leaves it out, and EventExtract refuses a mask footprint drawn on an
   image of another size or pixel size - draw it on the image the step
   reads, or Paste it there in the ROI Manager first. A circle,
   an ellipse and a polygon are shapes on the picture and are carried as
   such; a region that reaches an
   operation from a macro with another grid's anchor keeps it and is read by
   position *(the sentence here said a pasted region keeps its own anchor,
   which is not what Paste does: the review of 162he-b, L-7)*.

5. **A ROI is an N-D selector constrained on the drawn plane, free elsewhere.**
   It carries the two display-axis **roles** it was drawn on (`h_role`,`v_role`),
   not hard-coded X/Y — so a ROI drawn on a Z×T image reduces over Z and T. Seen
   on another plane it projects (cross-section / band / note).

6. **Per-operator ROI contract.** Each operation declares a small `RoiContract`
   (input / reduction / output / geometry / heavy) so the DAG and GUI act
   generically — show "restrict to ROI" only when supported, auto-follow geometry
   on reversible transforms, enforce the branch prompt on lineage edits.

7. **Masks are first-class — input *and* output.** A mask restricts ops (input)
   and is produced by ops (threshold; a selection on a phasor, parameter or
   colour plot via **Make image ROI**; segmentation later), landing as a ROI on
   the host.

---

## Part B — User manual

### Drawing & modes
- The ROI Manager's left column holds a **Create** (`+`) button at the top, then
  the shape tools: Rect, Square, Circle, Ellipse, Polygon, Freehand (closed —
  press, draw, lift to close), Polyline, Line. The action row begins with the
  mode toggles **View** (four-way arrow), **Cursor** (crosshair) and **Select**.
- **Four modes: View / Cursor / Select / Create — explicit and persistent.**
  Exactly one mode toggle is lit (View, Cursor and Select sit at the head of the
  action row; the shape tools are the Create modes). View only pans (drag) and
  zooms (pinch): a click neither moves the data cursor nor draws. A mode **stays
  active until you pick another** (picking a ROI in the list picks Select) —
  clicking empty space in Select reads the data cursor without changing mode.
  Esc (or un-toggling the active tool) returns to Cursor mode.
  The `+` button re-enters Create with the last-used shape (after View has been
  picked it currently re-enters View). Each panel (A/B)
  remembers its own mode across focus switches.
- **Square** is a true 1:1 constrained ROI (resize keeps it square about its
  centre). Circle/Ellipse resize about a fixed centre; Rect edges move
  independently.

### Selecting & editing
- In **Select** mode, click a ROI in the **plot** to select it (the list row
  highlights too); **Ctrl+click** in the plot to multi-select. Selecting in the list highlights
  the shape in the plot. Selected ROIs draw white.
- Drag a selected ROI's body to move; drag a handle to resize. A multi-selection
  body-drag moves the whole group. Arrow keys nudge 1 px.
- Selection is **remembered per item** (by stable ROI id): switch items/panels
  and back and the same ROIs are reselected — robust against deletions.

### Traces & analysis (no data is copied)
- Set a trace's source to **ROI Mean** to plot the mean decay/series over the
  union of selected ROIs; it updates live during drag.
- **Extract** (button or right-click): materialise the ROI(s) as a new child
  data item. The **Mean / Sum** combo chooses the reduction; it comes up on
  **Sum** since 0.9.70 (raw totals — photon counts stay counts, which a fit of
  the extract needs; Mean = per pixel, the region's level whatever its size) and
  on Mean for a fitted parameter map, until you pick one yourself. "Extract each" makes one item per ROI;
  "Extract combined" reduces the union into one.
- **Threshold (Thr)**: turn the displayed intensity into a MASK ROI (enter
  lower/upper bounds). The mask behaves like any other ROI.
- **Restrict item to ROI** (right-click): make a masked copy of the item (NaN
  outside; photons and points outside are dropped) — a visualisation/
  materialisation action.
- **Analysis ops** (Phasor, Colour Space, Event Finder, 2D Event Finder, Pixel
  Stim Logic, Calcium Fit and the event analysers): when you have ROIs selected,
  the op dialog shows **"Restrict to selected ROI"**. Ticked, the op computes
  *only* inside the ROI (NaN outside; an event analyser uses only the photons
  inside) — faster, no intermediate item. The analysers with a region list of
  their own (ExpFit, Gated Intensity, NTC, dF/F0 or dF/R, …) take the region
  from that list instead.

### The picture an ROI is drawn on
- A panel can show an item as **x against y** or as another picture of it — x
  against T (a strip of the frames), x against z. An ROI remembers the picture it
  was drawn on, and only one drawn on **x against y** is a region of the image:
  on x against T its height is a stretch of frames, not of rows.
- So the analysers take their regions from x-y ROIs only (0.2.172). A region list
  shows the others as one greyed row ("1 ROI drawn on x against T or z — not a
  region of the image"); **Restrict to selected ROI** counts only the x-y ones,
  and with none it is off and says why; the operations themselves leave such an
  ROI out and say so in the result's note (and as a batch warning).
- The same holds for what is **clicked**: the cursor-following previews (ExpFit,
  Gated Intensity, NTC, Phasor, RT, RT phasor, NC-PCA, Barycentric map, Colour
  space, Peak detect, Linear Fit, Gaussian Fit) follow a pixel clicked on x
  against y; a click on another picture shows no pixel (ExpFit, Gated Intensity,
  NTC, RT, RT phasor, Linear Fit and Gaussian Fit say why; Peak detect shows the
  whole picture's mean trace instead). Line Profile and Radial Profile
  work on the x-y picture only, and a centre (Radial Profile) or a seed (PS
  Localisation) picked on another picture is not taken.
- Before 0.2.172 these were read as x-y: a ticked Restrict computed the whole image
  without saying so, a preview showed the rows with the frames' numbers, Line
  Profile profiled the image at the strip's numbers. Draw the ROI, the line or the
  point with the panel's axes on x and y.

### ROIs a detection made — groups (141)
- The event finders (Eventfinder, Eventfinder2D, PeakDetect) write every event's
  **footprint** as an ROI with their table (Kai, 2026-10-25: ROIs from the detected
  events; ROIs carry forward only when they belong to a detection's result): a disc at
  a release, the pixel of a per-pixel event — on a line scan the x interval its event
  covers — or the region a region traced as one was. The table's `roi` column names
  each row's footprint. See each finder's manual.
- After Apply the viewer shows them on the item the detection ran on as **one group
  named after the table**. The ROI Manager's **Show** list (above the ROIs, shown while
  the item holds a group) chooses every ROI, the ones **drawn by hand**, or one group;
  the image shows what the list shows. Right-click a footprint: *Show only the group …*,
  *Delete the group …*. A group's ROIs say their group in the tooltip instead of a
  pixel count (counting rasterises each one).
- They are ROIs like any other: extract them, restrict to them, copy them to another
  item (a paste keeps the group's name — a group of its own there, which no refresh or
  re-tune of that item touches, unless the item is itself an event table: its refresh or
  re-tune replaces every grouped ROI it holds with its own footprints — and no longer
  follows the result), pick one as a finder's region (listed with its group's name; *all regions*
  means the ones drawn). Re-tuning the result replaces its group (none when the re-run
  found nothing); deleting the result takes its group with it; a stale refresh re-makes
  it, unless the group was deleted. Two results of one name are two groups (`#1`, `#2`).
  Unselected footprints are drawn without labels.
- The table itself carries the footprints (its own ROIs), so they are saved, exported
  and carried through the batch with it, and shown on the table's own event map.

### Lasso & keyboard
- **Lasso select** (Select mode): **Ctrl+drag** over empty space draws a freehand
  boundary; on release every on-plane ROI whose centre is inside is added to the
  selection. Combine with Ctrl+click to fine-tune.
- **Keyboard** (over the image): **Esc** cancels an in-progress draw, else clears
  the selection and returns to **Cursor mode**; **Delete**/**Backspace** removes
  the selected ROI(s). Window shortcuts: **Ctrl+Shift+S** Select mode,
  **Ctrl+Shift+N** create a new ROI (the last shape), **Ctrl+Shift+C/V**
  copy/paste, **Ctrl+Shift+E** extract each, **F2** rename. (Shift combos avoid
  clashing with text fields; the View menu's panel keys — Ctrl+Shift+D for the
  Display Controls, Ctrl+Shift+A for Live & Acquisition — are not reused here:
  a key bound twice fires neither. Create was Ctrl+Shift+D before 0.9.28.)
- The ROI panel is scrollable — the dock can be made smaller than the tool column
  and scrolls.

### Dual-panel, cursor & transforms
- ROI editing, plotting and display controls follow the **focused** panel
  (A or B, shown by the header chip). Activating a tree item shows it in the
  focused panel. **ROIs stay visible on both panels** — each panel shows its own
  item's ROIs; the unfocused panel is read-only (no selection highlight) and
  interacting with it focuses it first.
- A **linked cursor** maps between panels through physical coordinates, so it
  lands on the same structure even at different resolutions (e.g. original vs
  binned).
- Reversible transforms (Flip, Rotate 90°, Shift, Permute) carry the host's x-y
  ROIs along on an image and on photon data (a photon Shift's x and y since
  0.9.127); a point table's ROIs are not moved. Every kind lands on the same
  data: a rectangle, a square, a line and a mask are pixel numbers, a circle
  and an ellipse are drawn from pixel edges, and each is mirrored and turned
  its own way (0.9.131 - until then a circle, an ellipse and a polygon landed
  one pixel off after a flip). A Permute of x or y with another axis (the
  decay axis, frames) leaves an x-y ROI as it was drawn: it is then **off the
  item's x-y plane** - noted on the image, grey with 0 pixels in the ROI
  Manager (which will not copy it: 0.9.135), left out of the dialogs' region
  lists (PSLocalisation shows its row and does not let it be chosen; 0.9.138),
  and handed to no operation: Apply or Calculate with such a region in
  the parameters stops and names it (0.9.135 - at 0.9.133 the dialogs that
  keep a list of their own still offered it, and the operation read its
  pixels on other data) - and the Permute back returns it
  (0.9.133; at 0.9.131 it was renamed a ROI of *t against y*). The ROI records
  which axis of the item each of its sides lies on now, and the reason shown
  says it (*its sides lie on t and y*; 0.9.138 - until then it was judged by
  the size of the plane it was drawn on, so two exchanged axes of the same
  length, 256 pixels and 256 decay bins, left it shown and read as if on the
  plane). While it is off the plane it follows a flip or a shift of the axis
  its side lies on - its data moved so - and not one of x or y (0.9.138), and
  no operation reads it by any door: a batch lane, a Refresh and the command
  line refuse it with the same reason as a dialog (0.9.138) - where the region
  in the step's parameters carries the record that it is off. A result's step
  holds the region as it was when the step was made: a Refresh after a
  Permute of the step's input reads it as it was then, on the data now at
  those pixels *(older; the review of 162hd-f, L-8)*. The review place's
  footprints, EventExtract's footprints and the previews of the RT phasor's point
  highlight and ExpFit's scatter groups leave such a region out too *(0.9.143)*.
  A region of a session of 0.9.133 - 0.9.137, off its plane by its size,
  takes its record at the first step made on its item - its side lies on the
  one other axis of its length - and then follows every step as any region
  does, and comes back with the exchange back *(0.9.144; 0.9.143 took it at
  the exchange back alone, so a mirror of that axis before it brought the
  region back on other data)*; where no axis or several have its length, or
  the two axes exchanged had one length, nothing can tell - such a region
  shows on the plane, and after the exchange back off it: draw it again. What
  is looked at is a region read from a file that recorded nothing about its
  sides - every file before 0.9.145, which a session cannot tell apart; a
  session of 0.9.145 records it for every region. A region drawn, pasted or
  kept by position since is never taken for one *(0.9.145; 0.9.144 took any
  region whose frame was another size than its picture - one kept by position
  on an item made again at another size - and put it on an axis of that length
  at the next step: refused, "x or y was exchanged". Every region read from a
  file before 0.9.145 is not known until its first step tells; one whose frame
  is another size than its picture - kept by position before the save, or after
  the opening and before that step - can still be taken for one there, when its
  length is exactly one other axis's)*. A step that moves where a region's
  sides lie records them, and a session writes that record *(0.9.146; 0.9.145
  saved such a region from an older file without it, and read it back on its
  plane)*. A ROI drawn on another picture
  does not follow a flip or a shift of its axes. Crop and Bin
  make a new item, which has no ROIs. A reversible transform also makes a new
  item (`<name>_flip` …, 0.9.117), which starts with no ROIs - each item keeps
  its own (0.9.122; copy them in the ROI Manager and paste them onto the new
  item) - and whose own ROIs then move with it when its step is changed; the
  original and everything derived from it stay as they were (the old prompt
  *create a new item* / *edit in place* is gone).
- ROIs **persist** with their host item in session/subtree files.

---

## Part C — Developer interface

### Core data model
- **`core/include/fimas/items/roi_data.h` — `RoiData`**: `type`, `vertices`
  (or `mask_bits` for MASK), `image_nx/ny`, `h_role`/`v_role` (drawn plane),
  physical anchor (`has_anchor`,`anchor_origin/step_{h,v}`), session `uid`
  (transient). Key methods: `pixels()` / `raster()` (cached index set),
  `bounding_box()`, `remap_to(tgt_nx,ny, origin/step h,v)` (cross-resolution
  re-expression: a RECT, SQUARE and MASK as the target pixels their own fall on, 0.9.140 / 0.9.142; the
  same grid and size returns the region unchanged - the same to a billionth of
  a step since 0.9.144: a grid an edit and its Undo leave a last bit off made a
  square a rectangle).
  141: `group` (the set an operation made it in — a detection's footprints carry
  their table's name; empty = drawn by hand) and `group_ref` (the uuid of the result
  whose ROIs these are mirrored copies of; empty otherwise), both persisted as
  additive HDF5 attributes; `roi_json` carries `group`, never `group_ref`.
- **`core/include/fimas/ops/event_footprints.h`** (141): `event_footprints(rows,
  dims, spec)` gives each event row its footprint (`FootprintKind` Disk / Pixel /
  Region / None; a line scan's runs along x) and builds the set;
  `attach_event_footprints` puts it on the table; `mirror_event_rois` /
  `drop_event_rois` / `remirror_event_rois` copy it onto the source as a group
  (viewer thread only — an operation never writes into its input), replace it, drop
  it. `OperationGraph::refresh_item` adopts a re-derived table's footprints;
  `OpDialogBase::adopt_into_base` a re-tuned one's.
- **`FIMSDataItem`**: `std::vector<std::shared_ptr<RoiData>> rois` (inspection
  ROIs on the host); durable `uuid`. Samplers such as `INDimArray::decay_in_roi`
  take an arbitrary pixel set. SPC photon-domain queries: `SPCEventTable::project_1d_roi`
  (single-pass ROI trace), `decay_at_roi_by_frame` (frame-resolved extract).

### Ops, contracts, params
- **`ops/roi_contract.h` — `RoiContract`**: declare per op via
  `OperationPlugin::roi_contract()`. Fields: `input`
  (None/OptionalRestrict/Required), `reduction` (Reduce/Mask/Both),
  `output` (None/Mask/Points), `geometry` (None/Map/InvalidateRanges),
  `materialise_heavy`.
- **`items/roi_json.h`**: `roi_to_json` / `roi_from_json` /
  `make_roi_extract_params(rois, reduction)` — ROI geometry travels in
  `params_json` so ROI-consuming ops are self-contained / re-runnable.
- **`ops/roi_restrict_params.h`**: `roi_restrict_mask(params, nx, ny)` builds an
  inside-mask from the optional `"rois"` array (empty ⇒ no restriction);
  `roi_excluded(mask,nx,x,y)`. **Pattern to add OptionalRestrict to a per-pixel
  op:** include the header, build `rmask` in `execute()`, `if (roi_excluded(...))
  { write NaN; continue; }` in the pixel loop, and declare the contract.
- **`items/roi_geometry.h`**: forward coordinate maps so ROIs follow reversible
  transforms (each region kind by the reading its rasteriser gives a vertex;
  `roi_on_plane(roi, nx, ny)`: whether an x/y region's two sides lie on x and y and its frame is the plane's - a PERMUTE of x or y with another axis leaves the region as drawn and moves its side (`RoiData::lies_h()` / `lies_v()`), off the plane; `apply_transform` moves a region along the side that lies on the axis named; 0.9.133, the sides 0.9.138); **`items/roi_json.h`**: `roi_for_operation(json)` - a region as an operation reads it, refusing one that is off its item's plane (0.9.138); **`ops/mask_gen.h`**: `threshold_mask(...)` (mask generators).

### Plugins (registered in `plugins/builtin_plugins.cpp`)
- **`ROI Extract`** (`roi_extract_operation_plugin.cpp`): reduce over the ROI's
  h/v roles, preserve other dims; mean/sum; ND + SPC (frame-resolved); a point
  table gives the region's rows as a new point table; records a DAG node.
- **`ROI Restrict`** (`roi_restrict_operation_plugin.cpp`): masked copy
  (NaN outside), dims preserved; ND, SPC (photons outside dropped; XY, XT or YT
  plane) and point tables (rows outside dropped).
- OptionalRestrict is declared by 33 operations: `ColourSpace`, `dF_R`,
  `Eventfinder`, `Eventfinder2D`, `ExpFit`, `GatedInt`, `GaussFit`, `ImEntropy`,
  `LinFit`, `NCPCA`, `NTC`, `Phasor`, `PixelStimLogic`, `PSDiffusion`,
  `PSDiffusion2D`, `RadialProf`, `Reconstruct`, `RICS`, `Segment`,
  `SpineBouton`, `YTfit`, and the 12 photon-stream analysers through
  `event_roi_contract()` (`plugins/event_op_common.h`).

### Viewer wiring (`tools/fimas_viewer/`)
- **`roi_panel.{h,cpp}`** — ROI list/tools; `set_operation_graph()`,
  `set_display_roles()/set_display_calibration()` (stamped at draw),
  `selected_union_pixels()`, `selected_rois_for(id)` (feeds OptionalRestrict),
  `add_mask_roi()`, uid-keyed selection memory, Mean/Sum combo. **Mode model:**
  tool buttons in a NON-exclusive group with `tool_toggled()` enforcing
  exactly-one-lit (View `view_btn_` / Cursor `cursor_btn_` / Select / a Create shape; modes are
  persistent); `enter_cursor_mode()`, `sync_tool_buttons(mode)` (reflects the
  focused panel's remembered mode), `select_in_list()/select_rows()` (plot click
  / lasso → list selection), `rearm_after_draw()` (continuous create). Content
  lives in a `QScrollArea` so the dock can shrink. 141: the group filter
  (`group_combo_`, `group_filter_`: every ROI / drawn by hand / one group, a group keyed by
  the result it mirrors — `group_key`) — the list and `overlays()` hold only what it
  passes; `rebuild_list()` after a set of ROIs was replaced; `delete_group()`; a paste
  clears `group_ref`; a group's rasters are released after a pixel count or union.
  **`roi_uid.h`** — the one source of ROI uids (`next_roi_uid`, `stamp_roi_uids`): the
  ROI Manager, a session's open, a mirror and the finders' region lists give one to an
  ROI that has none (0 is a region list's "whole image").
- **`image_panel.{h,cpp}`** — per-panel `roi_mode_` (the mode memory) +
  draw/modify/drag signals (`roi_*_drawn`, `roi_square_drawn`, `roi_modified`,
  `roi_picked`, `roi_lasso_picked` (Ctrl+drag lasso), `roi_drag_preview`,
  `roi_delete_requested`, `roi_escaped`); overlays + cross-plane projection +
  selection highlight from `sel_group_`; `image_values()` for threshold;
  `clamp_pan()`/`viewport_image_rect()` (linked-panel consistency).
- **`main_window.cpp`** — `connect_roi_signals(col)` wires both columns;
  `rebind_roi_to_active()` follows panel focus and restores the panel's mode
  (via `sync_tool_buttons`) + selection highlight; `refresh_roi_overlays()`
  keeps ROIs visible on BOTH panels (each shows its own item's — the ROI Manager's
  host shows the Manager's own list, its sort and group filter, so overlay indices
  are the list's rows; 141); `mirror_footprints()` after an operation's or a batch's
  new items, `rois_replaced()`, the drop on a delete, `remirror_event_rois` after a
  refresh;
  `roi_display_plane()` stamps roles+calibration; `map_cursor()` physical
  cursor sync; installs the op-dialog ROI provider.
- **`op_dialog_base.h`, `op_dialogs_base.cpp`** — `OpDialogBase::set_roi_provider()` + the
  "Restrict to selected ROI" checkbox + branch/mutate prompt on reversible edits;
  141: `adopt_into_base` replaces a re-tuned detection's footprints and mirrors them,
  `set_rois_replaced_sink()`.

### Conventions when extending
- New ROI-consuming op: declare a `RoiContract`, read `"rois"` from params via
  `roi_restrict_params.h` (restrict) or `roi_json.h` (reduce), keep the
  index-set contract — **do not materialise masked data** for analysis.
- New mask generator: compute an index set, call `RoiPanel::add_mask_roi` (or
  produce a MASK `RoiData`); follow the threshold pattern (`MainWindow`'s **Thr**
  handler), or from a dialog call the hook set by
  `OpDialogBase::set_roi_mask_creator` (as **Make image ROI** does).
- Persisting new `RoiData` fields: add to `write_rois`/`read_rois` in
  `core/src/io/fimas_io.cpp` (attribute per field, backward-compatible).
- **Never hand-forward-declare `nlohmann::json`** — include
  `<nlohmann/json_fwd.hpp>` (a stray `namespace nlohmann { class json; }`
  collides with the ABI inline namespace and breaks every JSON use in the TU).

---

## Part D — Known limitations / backlog (low priority)

- MASK-type ROIs don't remap across resolutions (regenerate per resolution).
- A detection's footprints are discs, pixels, x intervals or the run's regions (141):
  an irregular footprint (a wave, a dendrite) needs a mask or polygon of its own, which
  comes with the event plan's space-time objects (E2). The dialogs' region lists show
  every ROI of the item, a group's too.
- Segmentation (Segment) does not yet produce a mask ROI on the host; threshold,
  **Make image ROI** (phasor, parameter and colour plots) and Pixel Stim Logic's
  **Mask ROI onto the source** do.
- **n-D ROIs** (3-D volumes, cell reconstruction) — see `FIMAS_nD_ROI_Design.md`.
- Lazy masked *view* (display a masked array without copying) parked: needs
  `DimView` to accept `INDimArray` with an `at()`-based fallback; low value given
  the index-set model.
