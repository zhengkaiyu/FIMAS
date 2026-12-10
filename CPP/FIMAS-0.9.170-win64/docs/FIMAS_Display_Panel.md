# FIMAS Display Panel — Design & Usage

**Status:** implemented and in use (`tools/fimas_viewer/`). This document
describes the Display panel as built: its architecture, every control, the
performance model behind it, and how to use it. It complements
`FIMAS_Volume_Navigator_Design.md` (the navigator spec) and the
`FIMAS_Developer_Guide.md` (the code-verified reference), both in the source
repository, not in the release ZIP.

---

## 1. What the Display panel is

The Display panel is a side panel of the viewer (by default on the right,
§5.5). It is the single place the user controls **how** the active dataset is
shown — colour mapping, contrast, navigation through n-dimensional data and the vector-field arrows —
without ever changing the data itself. (The two 1-D trace plots carry their own
axis controls beside each plot, §6.)

It is driven by `FigureControlPanel` (`figure_control_panel.{h,cpp}`), which
binds to one **active column** (`ColumnWidget`, panel A or B) and forwards every
control to that column (contrast, image options, H/V boxes and vectors to its
`ImagePanel`; the cube, cursor bin and presets to the column). The panel holds
no data of its own; it is purely a view-layer controller.

This matters because of FIMAS's hard three-layer separation. Everything in the
Display panel lives in the **view layer**: it changes screen mapping (slice
index, LUT, colormap, display range, gamma, zoom, cursor) and **never** enters
the operation DAG, never materialises data, and never marks anything dirty. A
contrast or colormap change re-maps already-fetched pixels; a navigation change
re-gathers a 2-D slice but produces no new data item. Irreversible analysis
(phasor, fits, etc.) is a separate concern and does not belong here.

---

## 2. Layout at a glance

Top to bottom:

1. **Panel selector** — a **tab bar** (`Panel A` / `Panel B`) above the scroll
   area that chooses which plot panel the controls drive. The plots themselves
   stay **side-by-side** in the centre (a `QSplitter`); the tabs switch only the
   *control target*, never the plot layout.
2. **Display Presets** — a preset drop-down with apply / apply-to-both / save /
   delete buttons (§7).
3. **Contrast** — histogram, intensity window slab, min/max boxes, the **LUT**
   (colour map + log-intensity toggle), auto range + saturation, and gamma.
   Superimposed colorbar legend.
4. **Display** — the Volume Navigator (isometric cube) flanked by the V and H
   image-extent boxes (each with its axis label centred between min/max and an
   axis **link** toggle), with the **Image** column (image-option toggles,
   cursor bin + cursor link) to its right.
5. **Vectors** — the vector-field layer's controls (Arrows, Mask, J / v,
   length, cell, X / Y plane, Tensor) for an item with flux or velocity planes;
   see [the vector-field layer](manual/FIMAS_Manual_VectorLayer.md).

Linking between panels A and B is **per-aspect** (small chain-link toggles on
each linkable control) rather than one global switch — see §3.1.

Everything from section 2 down lives in one vertical scroll area, so the panel
grows downward rather than hiding controls.

---

## 3. The active column and panels A / B

The viewer has two display columns (A and B), shown side-by-side. The Panel
selector **tab bar** chooses which one the Display panel controls;
`populate_from_column()` reads the chosen column's current state into every
widget (guarded by a `populating_` flag so the sync doesn't fire the control
slots back). Clicking inside a plot also makes it the active column.

**Panel A is the working panel; panel B is for visual comparison only** (Kai,
2026-11-26). The **Output panel describes the item panel A shows** — every row:
*Active item*, *Dimensions*, *Type*, *Made by*, the calibration, *Acquired*,
*Modified*, *Value* — and it changes when panel A shows another item, whatever
showed it (a double-click, a new result, a dialog putting its input back).
Showing an item in panel B, to compare it with A's, leaves the Output panel on
A's item. When panel A's item is updated in place (*Apply — update tree*), its
rows are written again *(0.9.120; until then a show in panel A rewrote three
rows and left the others of the item last activated, so the panel could
describe two items at once)*. Since 0.9.121 *(Kai, 2026-11-26; the review of
162f-c)*:
- **A trial set shown in A** shows its first trial in play, and the *Active item*
  row names the set with that trial — `trials (trial #1: trial_1)` — while A shows
  one of the set's trials (Alt+← / Alt+→ included): the set is the item an
  operation opened now runs on, and the other rows are the trial's. When A shows
  another item, the row names that item.
- **An edit in the metadata panel** writes the Output panel's rows again only when
  the edited item is panel A's (or the set A shows a trial of); an edit of another
  item leaves them alone.
- **A single value** (an item reduced to one number) is shown as *Value* when
  panel A shows it, and the log says `Value (<name>): <v>` on every activation,
  in whichever panel — shown in B it has no picture.
- **Panel A's item deleted** empties the Output panel's rows; *New Session* and
  *Open Session* forget the item it described; the *Projection* row goes when A
  shows something with no projection (a 1-D curve).

### 3.1 Per-aspect linking

Linking A↔B is **per aspect**, via small **chain-link toggles** (the same
blue-when-active icon-toggle look as Log/ROI/etc.):

| Aspect | Toggle | When linked |
|---|---|---|
| **H** (X view range) | beside the `H` label | horizontal pan/zoom mirrored |
| **V** (Y view range) | beside the `V` label | vertical pan/zoom mirrored |
| each **slab dim** (t, T, z, …) | next to that dim's label on its SlabSlider | that dim's window mirrored (matched **by axis**: its role, whatever its label says) |
| **cursor** | in the cursor-bin area | data cursor position mirrored |

A global `LinkState` (`link_state.{h,cpp}`) holds the set of linked keys
(`"H"`, `"V"`, `"cursor"`, or a dim's key). When the active column changes a
linked aspect, `MainWindow::sync_links_from()` copies just that aspect to the
other column, guarded against the A→B→A feedback cascade; dim windows are
matched **by axis** — the key is the letter of the dim's role (`x y z T t ch`,
`link_key_for`; `~` and the label for a parameter or generic axis, 0.9.118) — so `T`↔`T` works
even when the two items have different internal dimension indices, and an
image's `z (µm)` follows a photon item's `z` (0.9.117; until then the match was
by the label's text, and a photon item's fallback labels were capitals —
`X Y Z "T (frame)" CH` — so z never followed between the two kinds). A key saved
by an older version is carried over when the viewer starts (`migrated_link_key`,
0.9.118; in 0.9.117 such links came back off). A photon
item's unlabelled axes are named as an image's: `x y z T t ch`. (This replaces the former single "Link to A"
checkbox — you can now link, say, only the T frame while X/Y stay independent.)

---

## 4. Contrast section

The Contrast section is the heart of the panel and the most-used set of
controls. It is laid out as:

```
┌─────────────────────────────────────────────────────────┐
│  ▁▂▅█▇▃▁  histogram (log count)  + colorbar               │
│  [min box] [════ intensity slab ════] [max box]           │
│  LUT [colormap ▾] [log]   [A] Sat [Min/Max ▾]  γ [─●─][1.0]│
└─────────────────────────────────────────────────────────┘
```

The **colour map** dropdown and the **Log intensity** toggle sit on the contrast
control row (they shape contrast), to the left of the Auto/Sat controls.

### 4.1 Histogram (`HistogramView`)

A read-only log-count histogram of the current frame, its x-axis spanning the
full raw data range `[data_lo, data_hi]`. The active display window is shaded
(with blue edge markers), and the area outside the window is dimmed. Min / mid /
max value ticks label the axis. **Double-clicking** the histogram resets the
contrast to auto range.

The histogram is computed once per data change (`ImagePanel::rebuild_histogram`,
256 bins) and cached, so it is essentially free to redraw while you drag the
slider.

### 4.2 Colorbar legend (superimposed)

A thin band along the bottom of the histogram shows the **full colormap ramp**
mapped across the window (window-min → window-max), including the current gamma.
It is drawn over the histogram (saving vertical space) and always shows the
whole ramp, so it never collapses to a flat colour as the window narrows.

### 4.3 Intensity window slab + min/max boxes

The horizontal **slab** (`SlabTrack`) is the primary contrast control: drag its
body to slide the window, drag an edge to set just the min or max, use the wheel
to widen/narrow, double-right-click to reset to the full data range. It maps a
fixed 0–1000 resolution across the raw data range. A live value tooltip shows
the window endpoints while dragging.

The **min** and **max** value boxes either side of the slab show the display
range and, with Auto off, accept exact numeric entry (they are greyed while Auto
is on). They are plain value boxes (no spinner buttons), matching the H/V axis
boxes.

Dragging the slab implies a **manual** range, so Auto switches off
automatically.

### 4.4 Auto range, saturation, gamma

- **Auto (`A`)** — when on, the display range tracks the data extrema each time
  the frame changes.
- **Sat** (saturation percentile) — `Min/Max`, `0.1%`, `0.5%`, `1%`, `2%`. With
  auto on, this clips the chosen fraction off each end of the histogram, so a
  handful of hot pixels can't crush the contrast. Computed from the cached
  histogram, so it is cheap.
- **γ (gamma)** — a log-spaced slider with **1.0 (linear) at the centre** (left
  deepens shadows, right lifts them: a pixel's level t is shown as t^(1/γ)),
  paired with an editable value box for exact entry. Slider and box are two-way
  synced. Range 0.2–5.0.

Gamma is applied through a precomputed 256-entry table inside
`ImagePanel::map_value`, so it is a per-pixel lookup, not a `pow`, and stays on
the cheap render path.

---

## 5. Display section

A grid arranged around the Volume Navigator cube:

```
[ V box ]  [   VOLUME NAVIGATOR (cube)   ]  [ Image column ]
           [           H box             ]
```

### 5.1 V and H image-extent boxes

The V (vertical / Y) and H (horizontal / X) value boxes show and set the visible
image region in image-pixel coordinates — i.e. the zoom/pan extent of the
displayed plane. They mirror the front-face viewport rectangle on the cube and
update live as you pan/zoom the image or drag that rectangle. The **`H` / `V`
label sits in the middle** between that axis's min and max boxes, with the axis
**link** toggle beside it (right of `H`, below `V`).

### 5.2 Volume Navigator (`VolumeNavigator` / `CubeView`)

The cube is a single spatial picture of where the displayed plane sits inside
the data volume, plus a uniform set of **slab** controls for navigating every
non-displayed dimension. See `FIMAS_Volume_Navigator_Design.md` for the full
spec. In brief:

- The **front face** shows a live thumbnail of the current image and a draggable
  / resizable **viewport rectangle** (in-plane pan & zoom). Resize from any
  edge/corner (opposite edge anchored); drag the body to pan; double-click fits.
- A **depth slab** above the cube drives the cube-depth dimension (trace-1 dim),
  mirrored as a translucent slab indicator inside the box.
- One **side-track slab** per remaining navigable dimension (e.g. T, channel).
- Every slab shares the same gestures: drag body = move window, drag edge = set
  min/max, wheel = bin, double-left = single slice, double-right = full range.

The cube re-reads the image thumbnail live, so contrast/colormap/gamma changes
repaint it via the lightweight `VolumeNavigator::refresh_image()` (a cube-only
repaint, no track rebuild).

### 5.3 Image column

To the right of the cube (the colour map and Log intensity now live on the
Contrast row, §4):

- Icon toggles — **ROI** overlay visibility, **cursor** (crosshair) visibility,
  **square pixel** (calibrated aspect ratio), **tight / fill**, **free-aspect**
  zoom, **smooth** display interpolation and **polar disk** (⊙, polar items only).
- **Cursor bin ±px** — averages a (2r+1)×(2r+1) neighbourhood around the cursor
  into the trace plots (0 = single pixel) — paired with the **cursor link**
  toggle (§3.1).

### 5.4 Input sensitivity

Wheel step size in the navigators (slab bins and cube zoom) is scaled by a
persisted setting: **Settings → Display → Navigator
sensitivity** (`FimasSettings::nav_sensitivity`, default 2.0, range 0.25–8.0),
so a fine mouse wheel can be made as responsive as needed. It is
read live, so changes take effect immediately.

### 5.5 Collapsible, movable panels

The Display panel — like the other side panels (`CollapsibleDock`) — sits in
one of the window's four side columns (by default the right inner one, with the
ROI Manager). Its title bar has a collapse toggle (`v` / `>`); drag the title
bar to move the panel to another column or position, or right-click it for
**Move to** a column and **Collapse**. Panels do not float and have no close
button; **View ▸ Display Controls** expands the panel and its column. Each panel
has a stable `objectName`, so the layout (column, order, height, collapsed)
persists across sessions.

---

## 6. Trace axis controls

The panel has no trace-axis section any more (removed 2026-08-27). Each trace
plot carries its axis controls in the icon column beside it (`TraceControls`):
log X / log Y, auto-range X / Y and box zoom, next to the curve they act on.

---

## 7. Display presets

The **Display Presets** section (at the top of the panel: a preset drop-down, then
apply, apply-to-both, save and delete buttons) saves and restores named display
states through `FimasSettings` (persisted across restarts) as a compact-JSON
blob with a `version` field (5).

A v5 preset holds panel A's state in its flat keys and, when Panel B is open,
panel B's under `panel_b`, with the window split. Each panel's state is the
column's own (`ColumnWidget::capture_display_state`): the axis roles, trace
sources and normalisation, colormap, auto-range on/off, display min/max, log
intensity, square pixel, tight/fill, free aspect, **gamma**, **saturation
percentile**, **cursor-bin radius**, ROI-overlay and cursor visibility, smooth
display, the Trace 1 / Trace 2 axis state (log X/Y, auto X/Y, manual X/Y
min/max), the navigator slab windows (matched by dimension role) and the vector
layer. Apply restores the active panel from its own block; apply-to-both
restores the split and then each panel.

Loading is backward-compatible: gamma, saturation, cursor bin and ROI visibility
are read behind a presence check, so older v1 presets (which predate them) still
load cleanly and simply leave those settings unchanged. Applying a preset also
refreshes the intensity slab, histogram, colorbar, image options, H/V boxes and
cube, and ends at a fit (presets hold no zoom or pan). Smooth display and the
vector layer are restored with the rest (0.9.28; before it they were saved but
not restored by Apply or apply-to-both — the per-item display memory always
restored them).

---

## 8. Performance model

The panel is built around one rule: **the cost of a control should match how
much it actually changes.**

`ImagePanel` splits image production into two paths:

- `rebuild_image()` — re-gathers the 2-D slice from the view
  (`DimView::get_2d_image()`). This is the expensive step (binning T/Z sums many
  frames) and runs only when the underlying data/slice changes. It also does a
  single min/max pass (feeding both the slab domain and the auto range) and
  rebuilds the cached histogram, then calls `render_image()`.
- `render_image()` — re-maps the cached float pixels to colour using the current
  colormap, range, log and gamma. No data re-gather, no scan. Pixels are written
  by scanline (`QRgb*`), not per-pixel `setPixel`.

So **LUT / contrast / gamma / colormap / saturation changes take only the cheap
remap**, and are therefore lighter than navigating or binning a dimension — as
expected. The cube preview likewise updates via a cheap `refresh_image()`
repaint rather than a full navigator rebuild.

---

## 9. Class / file map

| Concern | Class | File |
|---|---|---|
| Panel controller | `FigureControlPanel` | `figure_control_panel.{h,cpp}` |
| Image display + colour mapping | `ImagePanel` | `image_panel.{h,cpp}` |
| Histogram + colorbar legend | `HistogramView` | `histogram_view.{h,cpp}` |
| Slab control (intensity + navigator) | `SlabTrack` / `SlabSlider` | `slab_slider.{h,cpp}` |
| Volume Navigator cube | `VolumeNavigator` / `CubeView` | `volume_navigator.{h,cpp}` |
| Trace axis controls (beside each trace) | `TraceControls` | `trace_controls.{h,cpp}` |
| Trace plot | `DecayPanel` | `decay_panel.{h,cpp}` |
| Per-column state + forwarders | `ColumnWidget` | `column_widget.{h,cpp}` |
| Per-aspect A/B link state + icon | `LinkState`, `make_link_icon` | `link_state.{h,cpp}` |
| Collapsible, movable side panel | `CollapsibleDock` | `collapsible_dock.{h,cpp}` |
| Preset storage + sensitivity | `FimasSettings` | `fimas_settings.h` |
| Window layout, A/B, link sync | `MainWindow` | `main_window.{h,cpp}` |

---

## 10. Gesture reference

| Control | Gesture | Effect |
|---|---|---|
| Any slab body | drag | move window (keep width); cursor → open/closed hand |
| Any slab edge | drag | set just that end (min or max); cursor → ↔ resize |
| Any slab | wheel | widen / narrow (bin), scaled by sensitivity (§5.4) |
| Any slab | hover | cursor shows whether a drag will move (hand) or resize (↔) |
| Intensity / depth slab | double-left | single slice / centre |
| Any slab | double-right | full range |
| Histogram | double-click | reset contrast to auto |
| Cube viewport rect | drag body | pan |
| Cube viewport rect | drag edge/corner | zoom (opposite edge anchored) |
| Gamma slider | drag (centre = 1.0) | gamma; value box mirrors it |

---

## 11. Known limitations & future work

- The panel uses a single tall scroll area; per-section collapse/restore is a
  possible future refinement. (The panel itself collapses and moves — §5.5.)
- **Presets hold no zoom/pan or per-aspect link state** (they do restore the
  navigation slab windows), and neither Apply nor apply-to-both yet restores the
  smooth-display toggle or the vector layer a preset records.
- **Log + intensity slab**: the slab maps over the raw data range, while the
  display min/max are stored in log space when log intensity is on; the
  histogram window is inverted with `expm1` to plot correctly, but the slab
  position itself is a known rough edge under log mode.
