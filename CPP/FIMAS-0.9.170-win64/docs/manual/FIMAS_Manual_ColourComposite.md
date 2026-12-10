# Colour Composite

Collapse the planes of **one dimension** into a single colour image: give each
index along that dimension a colour, then mix. A four-channel spectral image, a
Z stack rendered depth-as-colour and a fit-result parameter axis are the same
operation with a different axis chosen.

The result is a **real image item** whose channel axis is size 3 and tagged
RGB — not a screenshot. Export, ROI, provenance and the other operators keep
working on it, and the display recognises the tag and shows the colours instead
of three grey planes.

## At a glance

**What it is for.** ColourComposite collapses the planes of one dimension into a single colour image: each index along that dimension is given a colour, and the planes are mixed. It works on dense images.

**When to use it — and when not.** Use it for a multi-channel overlay, a depth-coded or time-coded projection, or a fit's parameter axis shown as colour. Photon data is refused; run Intensity first. A point table is refused; bin it to a grid first with BinToGrid. To read a composite back as numbers use ColourSpace.

**Choosing the parameters.** `axis` is the dimension whose planes become colours; see *Which axis* below. `colours` says what each plane is: a dye or laser line by `preset`, or `nm`, `band` or `xy`. In the dialog, drag the handles and judge by the preview. For an ordered axis (`z`, `T`, `t`) give a `path` instead. Set `range`, the `[lo, hi]` of each plane that maps to 0–1, whenever two composites must be comparable. The rest are in *Per-plane controls* and the *Parameter reference* below.

**What you get, and how to read it.** One new item named with `_rgb`: a real image whose channel axis has three planes tagged RGB. Without `range` each plane is scaled to its own minimum and maximum, so brightness cannot be compared between images. Under `normalise: clip` (the default) a pixel that was cut off does not read back at its mixture; use `normalise: scale` for a composite that will be read.

## The colour assignment is deliberate — that is the point

The mapping carries meaning the **data does not**: which emission wavelength,
which depth, which fitted parameter. So it is a parameter of the operation,
shown in the dialog, recorded in the provenance, and reproduced exactly by a
batch replay.

Leaving `colours` out gives the default polygon (in `rgb`, `hsv` and `lab`, evenly spaced hues) — a starting point, not a
decision the operation made for you. Whatever it resolves to is **written back
into the recorded parameters**, so replaying a saved pipeline reproduces the
same figure even if the default ever changes.

Seven interchangeable ways to name a colour:

```json
{"colours": [{"preset": "GFP"},
             {"band": [610, 45]},
             {"nm": 488},
             {"xy": [0.64, 0.33]},
             {"rgb": [1, 0, 0]},
             {"hue": 120},
             {"colormap": "Parula", "position": 0.7}]}
```

- **`preset`** — a named dye or laser line. Say what the channel *is* and the
  colour follows. Lines: 355 … 660 nm. Dyes: DAPI, Hoechst, CFP, GFP, YFP,
  FITC, Fluo-4, GCaMP, Alexa 488/555/594/647, TRITC, Texas Red, mCherry, Cy5.
  Inks: Cyan/Magenta/Yellow (ink). Primaries: sRGB, P3 and Rec.2020 corners,
  White (D65).
- **`band`** — `[centre_nm, fwhm_nm]`. ★ **A band is less saturated than the
  line at its peak** and sits *inside* the horseshoe, which is what a real dye
  looks like. `{"band":[509,35]}` is GFP; `{"nm":509}` is a laser at 509 nm,
  and they are visibly different colours. This is why the dye presets are
  bands, not lines.
- **`nm`** — a single wavelength, placed on the spectral locus: `488`, `520`,
  `561`, `633` land where those lasers land. Outside 380–700 nm the value is
  held at the end of the locus.
- **`xy`** — a point in the CIE 1931 chromaticity diagram. The direct form in
  the default `cie` space, and what the dialog writes when a vertex is dragged.
- **`rgb`** — explicit, components 0–1.
- **`hue`** — degrees round the colour wheel (0 red, 120 green, 240 blue).
- **`colormap` + `position`** — the colour read off a named colormap, so a
  composite matches a colorbar already on screen. The names are the viewer's
  own: Greyscale, Hot, HSV, Parula, Jet, Bone, Green, Red, Blue, Yellow,
  Magenta, Cyan.

## The colour space: each channel is a point, each pixel a mixture

In the default space **`cie`**, a channel is not "a colour" but a **point in
the CIE 1931 chromaticity diagram**, and the plane values are the weights.

Additive light mixing is linear in CIE XYZ. So a pixel's colour lands at the
**weighted centroid** of the channel points — inside the polygon the channels
span. Three channels give a triangle, four a quadrilateral, n an n-gon, and no
case is special. This is barycentric mixing, and it is not an analogy for what
the screen does; it is what the screen does.

Two things follow, and both are the reason to prefer it:

- A pixel's colour can be **read back to a channel ratio** by eye. Halfway
  along the edge between two vertices means those two channels equal and the
  rest zero, exactly as in a ternary plot. The figure carries its own legend.
- Naming a channel by its **emission wavelength** becomes meaningful rather
  than decorative: `{"nm": 520}` puts the channel where 520 nm light actually
  sits, and the distance between two channels on the diagram is the visible
  distance between their colours.

⚠ FIMAS is not a colorimeter. This machinery chooses and mixes colours a
monitor can show. It is not radiometry, and a composite is not evidence about
the spectral content of a specimen.

### Choosing colours for many channels — the conflict, named

The two things you want from a multichannel composite genuinely fight:

| | What it gives | What it costs |
| --- | --- | --- |
| **Fidelity** | colour = what the light looks like | two dyes 15 nm apart get two nearly identical colours, and the figure is unreadable |
| **Contrast** | channels obviously distinct | the colour means nothing; this is the red/green/blue convention |

FIMAS takes the fidelity answer and **moves it only as far as it must**.
Channels are placed where their light actually sits, then any pair closer
than `separation` in CIE 1976 u′v′ — the space where a given distance is
about equally visible wherever it is — is pushed apart. **Channels already
far enough apart are not moved at all**: 488/514/561/633 come out untouched
but for rounding (under 1e-15).

★ **Only channels named by their light are moved** — a dye or line `preset`, `band`, `nm`,
and the `Spectral` polygons. A vertex you dragged or typed is a decision: it
pushes the others out of its way and stays exactly where you put it.

`separation: 0` turns it off, which is the honest setting when the figure is
*about* spectral position and two close channels **should** look close.

If the channels cannot all be that far apart — several dyes crowded into one
corner — the operation gets as close as the horseshoe allows and says by how
much it fell short.

⚠ **A related consequence, and the dialog says so.** If your channels are all
spectrally close, their colours do not surround the white point, so **no set
of gains makes "all channels bright" neutral** and white balance is
impossible. Everything then carries the tint of the wedge the channels span.
That is what spectrally close channels really look like. A neutral composite
has to cost fidelity: set `polygon` to `Even spread`, which ignores emission
and places the channels for contrast alone.

### More than sRGB

`display` picks the output space: `sRGB` (default), `Display P3`, `Adobe RGB`
or `Rec.2020`. The matrices are derived from each space's primaries and white
point rather than transcribed.

⚠ **FIMAS does not colour-manage its windows.** Pixels reach the screen
untagged and the operating system reads untagged content as sRGB, so
rendering into Display P3 and looking at it here makes the colours **wrong,
not better**. The setting is for two real things: what counts as displayable
(a Rec.2020 composite clips far less of the diagram, so `gamut` desaturates
less), and images exported into a workflow that tags and converts them.
Anything but sRGB is logged when the operation runs.

The dialog draws the selected space's triangle and, when it is not sRGB, the
sRGB triangle as well — because that is what *your screen* covers whatever
the export is set to.

### white_balance — the one place the elegant answer surprises people

With the vertices exactly as given, **all channels at full** lands on the
centroid of the polygon. Barycentrically correct; but for the sRGB triangle
that centroid is a pink-white at (0.363, 0.330), not white, and to anyone who
has used an RGB composite that looks like a bug.

`white_balance: true` (the default) applies one scalar per channel — the
smallest set for which all channels at full give exactly white. With the sRGB
primaries it reproduces the classic composite; with any polygon it makes
"everything present" read as white.

`white_balance: false` is the **analysis** setting: pure barycentric, where a
pixel's position in the polygon *is* its channel ratio, unscaled. Use it when
the point of the figure is reading composition off the colours.

If the polygon cannot contain the white point — fewer than three channels,
collinear vertices, a narrow wedge — balancing would mean subtracting light.
The operation says so in the log, mixes without it, and records
`white_balance: false` so the replay does the same thing rather than trying
again and getting a different answer.

### gamut — what happens outside what a monitor can show

Most of the diagram is outside the sRGB triangle. A mixture near the spectral
locus has no displayable colour, and the maths returns a negative component
saying so.

- **`desaturate`** (default) — add white until it is displayable. The **hue is
  exact**: the colour moves in a straight line toward the white point and only
  its purity falls. A 633 nm vertex shows as the most saturated colour of its hue the monitor has (a red with some blue: 1, 0, 0.28),
  about a third of the way to white. (`test_colour_composite` checks the
  straight line, not just the claim.)
- **`clip`** — clamp each channel. Saturation is kept, the hue shifts. This is
  what most software does silently.

Either way the vertices you chose are what gets recorded, so the figure is
reproducible and the compromise is visible rather than hidden.

## Which axis

| Token | Axis | Typical use |
| --- | --- | --- |
| `C` | channel (default) | spectral / multi-label overlay |
| `z` | depth | depth-coded Z projection |
| `p` | parameter | a fit's parameter axis as colour |
| `T` | frames | time-coded projection |
| `t` | decay | lifetime-coded composite |

Every other axis survives untouched except the channel axis: a composite over Z
on a time series keeps its frames, and the slider still scrubs them. Along `z`,
`p`, `T` or `t` only the first channel is read, and the RGB axis replaces the
channel axis, so the other channels of a multichannel item are not in the result.

## How the colours mix

- **`cie`** (default) — barycentric in the chromaticity diagram, as above.
  This is the space the presets, bands, polygons and separation all belong
  to; the other three take a colour per channel and mix it.
  With the default triangle (the sRGB primaries) and `white_balance` on, a
  three-channel composite looks like the familiar red/green/blue overlay; what
  changed is that every intermediate colour is now somewhere you can point at.
- **`rgb`** — weighted sum in sRGB, which is what ImageJ's composite does and
  what most eyes are trained on: red and green at full strength make yellow.
  Kept because that comparison matters; note it sums *display* values, so its
  mid-tones are darker than the physically-correct `cie` mix.
- **`hsv`** — each index contributes its **hue**, with the plane's intensity as
  **value**, combined by taking the brightest. The natural depth-coded
  projection: colour says *where*, brightness says *how much*.
- **`lab`** — a perceptual mix, so blending two assigned colours gives the
  colour halfway between them rather than a muddy sum. Worth it when the
  composite is read as "which component dominates here".

## Colour SCALES: an ordered axis wants a path, not a polygon *(v0.2.45)*

A polygon is the right instrument for **channels**, whose order means nothing
— GFP is not "between" DAPI and Cy5. It is the wrong instrument for `z`, `T`
or `t`, where plane 3 *does* lie between plane 2 and plane 4 and the colours
ought to say so. Its vertices are a *set*: n scattered points give a rainbow
with no direction in it, and a thirty-slice stack would mean thirty handles.

A **path** is one curve with the planes strung along it — and you **draw** it,
the way an ROI is drawn. Arm a shape from the **Scale** buttons and make the
gesture on the diagram:

| Icon | Tool | Gesture | Shape |
| --- | --- | --- | --- |
| ╱ | `Line` | drag | a straight run between two colours — the usual depth code |
| ⋀⋁ | `Polyline` | click each corner, double-click to finish | straight between the points |
| ⬠ | `Polygon` | as Polyline | closed |
| ∫ | `Curve` | click control points, double-click to finish | a smooth spline through them |
| ∿ | `Freehand` | drag | a traced stroke, simplified to a handful of points; it has no handles, so redraw it or drag it whole |

The buttons wear their **shape**, not their name: five words in a row read as
a sentence and take half the control strip, five small drawings read as a
toolbar. The name is the first line of each tooltip, because an icon nobody
recognises is a rebus. They are painted rather than shipped as resources —
four strokes each, following the palette so they work in either theme.

They sit **directly above the diagram**, the way a canvas toolbar does: they
act on that widget and nothing else, and a tool armed three rows up and then
used down here reads as two separate controls rather than one gesture.

`Esc` cancels; `Enter` also finishes a click-placed shape. The tool **disarms
itself** the moment the gesture completes, so the square control points are
immediately draggable — draw roughly, then adjust. `+` adds a control point
in the middle of the longest stretch (up to six), `−` removes the last, and
`Clear` drops the scale and goes back to one handle per plane, *keeping* the
colours it produced.

*(The first cut of this seeded a path from the current channels and asked you
to nudge control points. For a forty-slice stack that is the wrong gesture
entirely — the shape is a stroke, not an assembly.)*

**`closed`** wraps the path into a loop, which is the right choice for a
*cyclic* axis — a phase, an orientation, an angle — where the first and last
plane are neighbours rather than opposites. On a closed path the planes are
spread round the loop with no repeat, so no two share a colour.

Three things worth knowing about how it behaves:

- **Spacing is by arc length in CIE u′v′, not in x, y.** Equal steps in x,y
  are not equal steps to the eye — the green half of the diagram is hugely
  stretched — so an x,y-even spread bunches most of the planes into a handful
  of near-identical greens. u′v′ is the CIE's uniform chromaticity scale, so
  even there is even to look at. (The first implementation measured in u′v′
  but *interpolated* in x,y; the map between them is projective, which keeps
  the line straight but not the spacing along it. Measured steps came out
  0.088, 0.075, 0.065, 0.050, 0.045 where every one should have been 0.057.
  The path looked right and the planes were bunched.)
- **The spline is centripetal Catmull–Rom**, which provably cannot form a cusp
  or a self-intersecting loop. A scale that doubled back on itself would give
  two planes the same colour, which is exactly the failure a depth-coded
  figure must not have.
- **The dialog bows out a closed path drawn through collinear control points**, so a
  "loop" cannot run out along a line and straight back down it, colouring
  plane 6 the same as plane 2. If two planes still land on the same colour,
  the dialog says so rather than letting the figure go out.

Once a shape is down you can **move a control point** (grab the square) or
**move the whole scale** (grab the curve itself, or anywhere inside a closed
one — the cursor changes to say so). A whole-shape move is all-or-nothing at
the edge of the diagram: clamping each point to the locus separately would
*deform* the curve as it met the boundary, so a step that would push any
point out is refused and the shape stops with its geometry intact.

⚠ **The diagram itself does not pan.** The colour space is a fixed domain
drawn whole, so sliding it under the cursor can only ever be an accident —
and when what you meant to grab was the shape, watching the diagram slide
away instead is the worst possible answer. Wheel zoom still works, and a
double click on empty space puts the range back.

In path mode the **square** handles are the control points and the planes are
small round dots that follow, with only the two **ends** labelled, because a
scale's direction is the thing you need to read off it. A freehand stroke gets
no squares: its points are samples, not decisions, and a handle on each one
would bury the curve it traced. The Polygon menu and Separation switch off
while a path is active — a path is a placement decision, and the spread pass
must not push the planes off the curve that was drawn. The *achieved*
separation readout stays, because "your twelve slices are 0.034 apart in u′v′"
is exactly what tells you a stack has too many planes to colour-code legibly.

In a pipeline it is one object:

```json
{"axis": "z",
 "path": {"mode": "curve", "closed": false,
          "points": [[0.15, 0.06], [0.17, 0.45], [0.30, 0.60], [0.64, 0.33]]}}
```

`mode` is `line`, `polyline`, `polygon` (a closed polyline), `curve` or
`freehand` (geometrically a polyline). It overrides `polygon`, forces
`separation` to 0, applies in **every** mixing space, and covers the
**enabled** planes — for the same reason a polygon does. Reopening a composite
made this way gives back the *curve*, not just a row of points that happen to
lie on one.

## The colour bar *(v0.2.46)*

A path over an ordered axis **is** a colour bar: the planes run along one curve
in order, so the colours become a scale a reader can map back to depth (or
time, or lifetime) by eye — but only if the scale is on the figure. A composite
whose colours mean something, with no legend to say what, is a picture that has
to be explained in a caption.

So the bar sits to the right of the preview whenever the planes form a
sequence: a scale drawn along a path, or an axis with five or more planes
whatever placed them. Two or three channels do not get one — the table's
swatches are the key. It is deliberately **not** a smooth gradient: the bands
are the planes, so forty z-slices give forty bands and you can count them.
First plane at the bottom, the axis convention. A closed path is labelled
*cyclic*, because a linear bar would otherwise claim a beginning and an end
the scale does not have.

**Export scale…** writes two files: a chrome-free PNG strip (64 × 512) to place
beside the figure, and a CSV of `plane, label, x, y, R, G, B` next to it — a
scale you cannot reproduce in another tool is a picture of a scale rather than
one.

## The diagram follows the mixing space *(v0.2.45)*

`cie`, `rgb`, `hsv` and `lab` are not the same geometry, and until v0.2.45 the
diagram pretended they were: choosing anything but `cie` greyed the whole
widget out. That was wrong twice over. It showed nothing — so there was no way
to see what the space actually does, which was the question being asked of it.
And it took the **editor** away with it: in every space a channel's colour is
`xy_to_display_rgb(vertex)`, yet the Preset, `nm`, `x` and `y` columns were
hidden and the polygon, output-space and separation controls disabled, leaving
the non-CIE spaces with no way at all to set a colour.

Now the diagram shows the **domain** of whichever space is selected:

| Space | What the diagram draws |
| --- | --- |
| `cie` | the x,y chromaticity horseshoe. The polygon **is** the reachable set and the mixture is its weighted centroid. **Editable.** |
| `rgb` | the same axes, but the domain is the output space's **gamut triangle** — a weighted sum of display values can never leave it. Filled; the horseshoe stays as an outline for context. |
| `hsv` | a **hue/value disc**: angle is hue, radius is value. Saturation is always 1, so the rim is the whole domain and a channel is an *angle*. Two channels at the same angle are the same colour however far apart they sit in the CIE diagram — which the horseshoe cannot tell you and the disc says at a glance. No polygon is drawn, because in HSV a mixture is never "between" two channels: the brightest wins. |
| `lab` | the **a\*, b\* plane**. The operator averages the channels' a\* and b\* weighted by value, so — exactly as in CIE — the mixture is the weighted centroid and the polygon is the reachable chroma. Painted at the lightness each chroma is displayable at, since no single L is right (the mixture's lightness follows the total weight). |

★ **Every one of them is an editor** *(v0.2.46)*. The first cut made the three
non-CIE diagrams read-only; that was wrong, because the point is still the
thing being chosen. Each domain simply has its own inverse, and the drag sets
what that domain *controls*:

| Space | A drag sets |
| --- | --- |
| `cie`, `rgb` | the chromaticity directly — the position **is** the answer |
| `hsv` | the **hue**, from the angle. Saturation is forced to 1 and the value comes from the data, so neither is the channel's to give and the radius is ignored |
| `lab` | the **chroma** (a\*, b\*), at the lightness that chroma is displayable at — so the point lands on the colour that was under the cursor, not an invisible one |

A drag is clamped into the horseshoe, in every space, by the one
projection in `core/math/colour.h`. The channel table is live in all four as
well, so a colour can be typed as easily as dragged.

Only **white balance** is genuinely CIE-only: it solves for the weights that
put a *barycentric* mixture on the white point, and the other three spaces do
not mix barycentrically in XYZ.

⚠ A defect this uncovered: for a non-CIE space the dialog resolved its colours
with the *default* gamut mapping and sRGB primaries while the preview resolved
the same vertices with the ones actually chosen. Preview and Apply produced
different images, silently, for any non-CIE space with **Output** set to
anything but sRGB. Both now read the same controls, and `gamut` and `display`
are recorded in every space so a reopened dialog resolves the points the same
way.

## Generating versus analysing — a note for §3.6

Everything above is about **generating** a picture. The obvious next thing is
to **read** one: brush an ROI on the image and see where those pixels land in
the colour space; brush a region of the colour space and see which pixels it
selects; run the cursor over the image and watch a marker move in the diagram.
That is exactly the Phasor and Barycentric idiom, and the same
`ChromaticityView` would carry it.

**It should be a separate thing, not a mode of this dialog.** Four reasons:

1. **Different verbs.** ColourComposite *writes* an image and must end in
   Apply — a new dataitem, reproducible from a parameter JSON. An analyser
   *reads* one: it produces ROIs and numbers, can be re-run without touching
   the tree, and has no Apply at all.
2. **The diagram would mean two things at once.** Here a point is *a channel's
   assigned colour* — an input you chose. There a point is *a pixel's measured
   mixture* — an output you observed. Same axes, opposite direction of
   causation. Putting both in one window makes every handle ambiguous.
3. **Different inputs.** This dialog needs the multichannel item. The analyser
   is most useful on the **result** — and on any RGB item at all, including
   one FIMAS did not make (an imported RGB TIFF has no channel structure to
   composite, but its colours can still be interrogated).
4. **Different state.** A density cloud, ROI brushing, per-ROI statistics and
   a live cursor cross-link are none of them things that belong in a
   parameter JSON.

What they *should* share is `ChromaticityView` and `core/math/colour.h`,
exactly as PhasorView shares PlotView2D — and PlotView2D already has the ROI
brushing (`RoiTool`, `roi_union_inside`, `set_point_highlight`,
`set_cursor_highlight`) the analyser needs.

★ **The open question is a different split.** For a composite made in `cie`
space, a pixel's chromaticity *is* its barycentric position among the channel
vertices — so a chromaticity analyser and the existing **Barycentric** analyser
would be the same analyser drawn in two coordinate systems. But an arbitrary
RGB image has no simplex to be barycentric in, and the CIE view carries a
locus, a gamut and wavelength landmarks the simplex has no use for. So:
one analyser with the projection as a view setting (abstract simplex ↔ CIE
diagram), or two? The honest cut is **generate vs analyse**; whether
*barycentric vs chromaticity* is a second cut or just a toggle is worth
deciding before §3.6 starts rather than after.

Bridges worth having either way: from the analyser, "send this ROI to
ColourComposite" (the region you brushed in the colour space becomes the
composite's polygon or path); from a composite result, "analyse" opens the
colour-space analyser on it with the recorded vertices drawn as reference
points.

**As built (§3.6 increment 66, v0.2.150): [Colour Space](FIMAS_Manual_ColourSpace.md).**
A separate analyser, as argued above — `Analyser → Pixel maps / statistics →
Colour Space…` on any RGB item: the cloud on this same diagram
(`ChromaticityView` in an analysis mode where nothing is dragged and everything
is brushed), image ROI → marks on the diagram, a region drawn on the diagram →
tinted pixels and "Make image ROI", the cursor, a table of numbers per region. Opened
on a composite made in `cie` space it draws the recorded vertices as reference
marks. Two things differ from the sketch above. It **does** have Calculate /
Apply: the per-pixel maps (x, y, Y, u′, v′, hue, chroma) are a result worth
keeping, so the reading is an operation (`ColourSpace`) and the dialog is its
analyser — the brushing still needs no Apply. And the second cut was left as
two: the Barycentric analyser is unchanged (an arbitrary RGB image has no
simplex to be barycentric in). "Send this region to ColourComposite" is not
built.

★ **What reading a composite back showed (measured):** a pixel that was not
clipped reads back at its mixture to 4·10⁻⁸; a pixel cut off by
`normalise: clip` (the default) reads up to 0.07 in x, y away from it. For a
composite that is going to be *read* — ratios, regions of the diagram — use
`normalise: scale`. The analyser counts the pixels at full scale and can leave
them out.

## The dialog

Operator ▸ Pixel maths ▸ **Colour Composite…** opens the diagram itself
rather than a form.

- **The chromaticity diagram**, filled with the colours themselves, the
  spectral locus labelled with wavelengths, the dashed sRGB triangle showing
  what your monitor can actually display, and a cross at the white point.
  One handle per channel; **drag it** and the composite follows. The polygon
  between the handles is drawn because every colour the composite can produce
  lies inside it.
- **One row per plane** — enable, a colour swatch, a **Preset** menu, `nm`,
  `x`, `y`, gain and range. The preset menu is the quickest route: pick
  `GFP`, `mCherry`, `Cy5` and the channels land where those dyes emit, then
  spread only as far as legibility needs. Typing a wavelength into `nm` puts
  that channel on the locus. `Range` is `auto` (that plane's own min/max)
  until you type `lo, hi`. The minimum and maximum are taken over the whole
  plane — every frame, every z, every decay bin, since all of them are in
  the composite that is saved — and written into the parameters, so a copied
  step keeps the range. (Before increment 76 the dialog measured the plane's
  first frame / z / decay bin only: a composite of a movie made from the
  dialog was scaled to its first frame, of a FLIM image to the decay bin
  before the pulse. A composite made that way is worth making again.)
- **A Polygon menu** places every channel at once: the gamut triangles
  (`sRGB`, `Display P3`, `Adobe RGB`, `Rec.2020`), `CMY`, and the adaptive
  `Spectral`, `Spectral bands` and `Even spread`, which serve any channel
  count. Anything you then change by hand overrides it for that channel.
  ★ **A polygon colours the ENABLED channels.** A disabled plane contributes
  nothing to the mix, so it does not consume one of a three-vertex polygon's
  three colours: with one of four channels switched off, the gamut triangles
  apply to the three that remain. A disabled plane keeps whatever colour it
  had, so switching it back on does not inherit a neighbour's.
- **A Scale toolbar on the diagram** — five shape icons, a `closed` tick,
  `+` / `−` and `Clear`. Arm one and **draw**. See *Colour scales* above:
  this is the tool for `z`, `T` and `t`, where the planes have an order.
- **A colour bar** beside the preview whenever the planes form a sequence,
  with `Export scale…` to write it as a PNG strip and a CSV.
- **Separation**, with the achieved value beside it (`closest 0.140`), so you
  can see when the channels could not be spread as far as you asked. Switched
  off while a Scale is active.
- **A live preview** of the composite (the first z / frame / decay slice,
  at most 256 pixels across). It is not an approximation: it is
  computed by the same `core/math/colour.h` the headless operator uses, and
  a check in the sandbox compares it against the operator's own output pixel
  for pixel — worst difference **0/255**. What you drag is what Apply
  commits and what a batch replay reproduces.
- **Reset polygon** puts the channels back on the default polygon without
  touching gains, ranges or enables. It also clears the Preset menu and the
  `nm` cell, because after a reset those colours are no longer where that
  dye or line sits and saying otherwise would be a lie the recorded
  parameters would carry.

The controls sit **above** the diagram: they decide what the diagram and the
preview mean, and reading them afterwards is the wrong order. The table is
sized to its rows — two to four channels is the normal case — so the preview
gets the rest of the panel.

A vertex dragged outside the horseshoe is **clamped to it**: a point outside
is not a colour, only a pair of numbers, and mixing toward it would produce
something nobody asked for.

The `Copy parameters` button gives you the exact JSON for a pipeline — so
the usual route to a batch composite is to get it right here, copy, paste.

## Per-plane controls, and why they matter

Without them a bright plane swamps the rest and the composite says nothing:

- **`gain`** / **`offset`** — scale and shift each plane before mixing.
- **`range`** — the `[lo, hi]` mapped to 0–1. Set it explicitly whenever two
  composites must be **comparable**; leave it out (or pass `null` for one
  index) to use that plane's own min and max, which is convenient for looking
  but makes every image its own scale.
- **`enabled`** — drop a plane without deleting its colour, which is the fast
  way to ask "what is this channel contributing?".
- **`normalise`** — `clip` (bright overlaps saturate towards white, as in a
  real exposure) or `scale` (an image that overflows is scaled down so the brightest pixel
  just reaches 1; nothing clips, but the absolute scale then depends on the
  image's own maximum).

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- **Images (ND)** — the input kind.
- **Photon lists (SPC)** — refused. There are no plane *values* to weight until
  the photons are histogrammed: run Intensity first, then composite the
  result ([Bin](FIMAS_Manual_Bin.md) keeps photon data as photon data, so it
  does not make the image).
- **Point data (scatter)** — refused; a cloud has no planes. Bin it to a grid
  ([Points → Grid](FIMAS_Manual_BinToGrid.md)) and composite that.

## Batch

```json
{"axis": "C", "space": "cie",
 "colours": [{"preset": "DAPI"}, {"preset": "GFP"}, {"preset": "mCherry"}],
 "range": [[0, 4095], [0, 4095], [0, 4095]],
 "separation": 0.14, "display": "sRGB",
 "white_balance": true, "gamut": "desaturate", "normalise": "clip"}
```

Everything the figure depends on is in that object, so the same call in a
pipeline reproduces it exactly. The Help panel documents every key.

<!-- examples:begin ColourComposite -->
## Worked examples on the template data kit: ColourComposite

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f17_colour.fimas`, item `three_planes`** (an 8-bit RGB patch image (primaries, secondaries, white, grey; brightness falling down the rows) and three overlapping intensity planes for a composite, unclipped and driven past full scale)

```json
{"normalise":"scale"}
```

three planes to one colour image. It returns: the number of items it gives = 1.

**`f17_colour.fimas`, item `three_planes`** (an 8-bit RGB patch image (primaries, secondaries, white, grey; brightness falling down the rows) and three overlapping intensity planes for a composite, unclipped and driven past full scale)

A chain, each step on the first output of the one before:

1. `ColourComposite` `{"normalise":"scale"}`
2. `ColourSpace` `{}`

a composite read back with ColourSpace: scaled, not clipped (only the few brightest pixels sit at full scale), and the three colours together are white. It returns: the result's `clipped` = 0 (within 5); the result's `pixels` = 1973 (within 40); the result's `mean_x` = 0.3127 (within 0.004); the result's `mean_y` = 0.329 (within 0.004).

<!-- examples:end ColourComposite -->










<!-- parameters:begin ColourComposite -->
## Parameter reference: ColourComposite 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `axis` | string | `"C"` | `C`, `z`, `p`, `T`, `t` | Dimension whose planes become colours: C=channel, z=depth, p=parameter, T=frames, t=decay |
| `colours` | array of object | none |  | Per-index colour: {"preset":"GFP"} a named dye or laser line, {"band":[610,45]} an emission band (centre nm, FWHM nm), {"nm":520} a single wavelength, {"xy":[0.64,0.33]} a point in the diagram, {"rgb":[r,g,b]} 0-1, {"hue":degrees}, or {"colormap":"Parula","position":0.7}. Omit for the default polygon. |
| `display` | string | `"sRGB"` | `sRGB`, `Display P3`, `Adobe RGB`, `Rec.2020` | Output colour space. WARNING: FIMAS does not colour-manage its windows, so anything but sRGB is for export into a workflow that tags and converts - on screen it will look wrong |
| `enabled` | array of boolean | none |  | Per-index enable (default all true) |
| `gain` | array of number | none |  | Per-index multiplier applied before the mix (default 1) |
| `gamut` | string | `"desaturate"` | `desaturate`, `clip` | space=cie only: a mixture the monitor cannot show is either desaturated toward white (hue kept exactly) or clipped per channel (saturation kept, hue shifts) |
| `normalise` | string | `"clip"` | `clip`, `scale` | Over-bright handling: clip each channel at 1, or scale the whole image down so the brightest pixel just reaches 1 |
| `offset` | array of number | none |  | Per-index offset applied before the mix (default 0) |
| `path` | object | none |  | A colour SCALE along an ordered axis instead of a polygon: {"mode":"curve","closed":false,"points":[[x,y],[x,y],...]}. mode is line \| polyline \| polygon \| curve \| freehand (polygon = a closed polyline; freehand = a traced polyline); points are 2 or more control chromaticities. The enabled planes are strung along the path at equal arc length in CIE u'v', so plane order becomes colour order. Overrides `polygon`, forces `separation` to 0, and works in every space |
| `polygon` | string | none |  | space=cie only: a named vertex set for the whole composite - sRGB, Display P3, Adobe RGB, Rec.2020, CMY, Spectral, Spectral bands, Even spread. Overridden per index by any entry in `colours` |
| `range` | array | none |  | Per-index [lo,hi] display range; null or omitted = that plane's own min/max |
| `separation` | number | `0.14` |  | space=cie only: minimum distance between channel colours in CIE u'v'. Applies ONLY to channels named by their light (preset/band/nm) - a hand-placed xy is never moved. 0 = pure spectral fidelity, so two close dyes get two close colours |
| `space` | string | `"cie"` | `cie`, `rgb`, `hsv`, `lab` | How assigned colours mix: cie=barycentric in the CIE 1931 diagram (each channel a point, the pixel the weighted centroid), rgb=weighted sum (the ImageJ composite), hsv=hue per index with intensity as value (depth-coded projection), lab=perceptual mix |
| `white_balance` | boolean | `true` |  | space=cie only: scale each channel so all channels at full give white (and the sRGB primaries reproduce the plain RGB composite). Off = pure barycentric, where colour position reads directly as the channel ratio |
<!-- parameters:end ColourComposite -->

<!-- speed:begin ColourComposite -->
## Speed and threads

**Runs on one core** — mixing the colours pixel by pixel. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end ColourComposite -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on every axis: the colours are made pixel by pixel. See *A calibration passes down* in the main manual.

## Design & implementation

*(v1.0.0 — written in the §3.5 operator pass, 2026-08-29; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on every axis (`test_calibration_down`))*

- **`core/math/colour.{h,cpp}`** — sRGB transfer, sRGB↔Lab (D65), HSV, and the
  named colormap tables. The tables moved down from the viewer on their second
  consumer (the reuse rule): an operation has to resolve "Parula at 0.7"
  headlessly in a batch with no Qt, and there must be exactly one definition of
  what Parula *is*, or a composite would not match its colorbar.
- **`core/dims/rgb_axis.h`** — the ONE definition of the RGB tag, asked by both
  the producer and the display so neither can drift. The tag rides in
  `DimDescriptor::param_names` (`R`, `G`, `B`), which every axis already
  persists, so **no format stamp moved**: an item written by this version opens
  in an older build as an ordinary three-channel image — the honest
  degradation — rather than failing to load.
- **Display half**: `DimView::is_rgb()` / `get_2d_rgb()` and an `ImagePanel`
  branch that builds the pixels from the three planes and bypasses the LUT.
  The display range still applies, equally to all three channels, so the
  contrast control stays useful and the assigned hues are preserved.
  `img_cache_` keeps the **luminance**, so the cursor readout, the histogram
  and ROI statistics still see one meaningful number per pixel.
  ⚠ The two halves had to land together: without the display branch the
  operator's output renders as one grey plane and looks broken.
- **The 3D view** reads the same tag. `VolumeView::set_volume_rgb()` uploads
  the three planes as an `GL_RGB32F` 3-D texture and the fragment shader takes
  a `vec3` per sample instead of a scalar; MIP takes the **per-channel**
  maximum (the multichannel convention) and DVR takes its colour from the
  sample and its opacity from luminance. The colormap control hides itself,
  because there is nothing left for a LUT to look up.
  ⚠ **A custom LUT could not have done this.** A LUT maps *one* number to a
  colour; a composite has three per voxel. Until v0.2.38 `show_volume_view()`
  built its volume from a single channel, so a composite rendered in 3D came
  out grey no matter what colormap was chosen — the colour was spread across
  three planes it never looked at.

### The presets, bands and placement *(v0.2.40)*

- **A second table, and it checks the first.** A chromaticity alone cannot be
  integrated, so asking "what colour is a 30 nm band at 509 nm" needs the
  colour-matching functions. `V(λ)` (the photopic luminous efficiency, = ȳ)
  joins the locus table, and the other two follow exactly: x̄ = (x/y)·V,
  z̄ = ((1−x−y)/y)·V. ★ **Integrating the result over the spectrum must land
  on the equal-energy white point (⅓, ⅓)** — a property neither table
  contains alone, so a transposed digit in either moves it. Measured:
  (0.33281, 0.33277).
- **The locus interpolation is a monotone cubic, and a second standard says
  why.** Rec.2020's primaries are defined by a different document to sit
  exactly on the locus at 630, 532 and 467 nm. With straight lines between
  the 5 nm table entries, the chord passes *inside* the curve and put the
  locus 8×10⁻⁴ below Rec.2020's green — so a standard display primary
  reported as "not a realisable colour", and the drawn horseshoe cut its own
  corners. Fritsch–Carlson monotone cubic (which cannot overshoot, unlike a
  plain spline — an overshoot would make the locus non-convex and break its
  own self-check) brings all three within 5×10⁻⁴. That cross-check is worth
  far more than a landmark quoted from memory, and it is what the test now
  asserts.
- **Output spaces are derived, not transcribed.** `RgbSpace` holds primaries
  + white; the XYZ matrices come from the standard construction. For sRGB the
  derivation reproduces the published matrix to 2.3×10⁻⁴, which is the test
  that says the construction is right; every space then recovers its own
  defining chromaticities exactly.
- **Placement (`place_channels`)** relaxes in u′v′: push pairs closer than
  `separation` apart, pull each back toward its target, repeat.
  ⚠ **Two things that had to be fixed by measuring, not reasoning.** (1) A
  single loop doing both settles at an equilibrium *short* of the constraint
  — three green dyes asked for 0.14 and got 0.092 — so the pull is dropped in
  a second phase that actually meets it. (2) Relaxation can **dead-end**:
  pin one green channel, put two neighbours on top of it, and the push
  direction runs into the tip of the horseshoe at 520 nm, where the boundary
  projection puts the point straight back (0.036 against 0.14). Nothing about
  repulsion lets a point walk *around* an obstacle. So when relaxation has
  not delivered, the objective is solved directly instead: for each movable
  channel in turn, the position closest to its target that clears every
  channel already placed. Greedy and order-dependent, deterministic, and it
  cannot dead-end.

### The CIE chromaticity module *(v0.2.38)*

- `core/math/colour.h` gained `Xy` / `Xyz`, the XYZ↔linear-sRGB matrices,
  `xy_to_unit_xyz()` (the vertex form that makes mixing *exactly* barycentric
  in the weights), `mix_xyz` / `mix_xy` / `mix_display_rgb`, `gamut_map`,
  `white_balance_gains` and the spectral locus.
- **The locus is a table, not the usual analytic fit — and that was measured,
  not assumed.** The obvious shortcut is the multi-lobe Gaussian fit of the
  colour-matching functions (Wyman, Sloan & Shirley, JCGT 2013), accurate to
  about 1% *of peak*. Fine for the functions; useless for the locus, because a
  chromaticity is a *ratio* of the three and past ~645 nm all three are near
  zero, so 1%-of-peak becomes 100% relative. Built that way the red corner
  curls back on itself: the fit put 700 nm at (0.568, 0.432) instead of
  (0.7347, 0.2653), and the sRGB red primary fell **outside** the diagram.
  The tabulated 5 nm chromaticities replaced it.
- A table can be mistyped, so the test does not merely spot-check it: the true
  locus is **convex**, so every turn along it has the same sign. A wrong digit
  shows up as a cross product of order 1e-3; the table's own 4-decimal
  rounding produces 3.42e-6 at worst. The assertion (1e-5) sits between them.
### Three defects the GUI pass found *(v0.2.42, v0.2.43)*

All three were invisible to the test suite and to reading the code, and all
three were found by opening the dialog and using it.

- ⚠ **A polygon preset counted PLANES, not enabled channels.** Four channels
  with one switched off is three channels in the mix, and a three-vertex
  polygon fits — but `Display P3` and the rest refused, saying the axis had
  four planes. A disabled plane was consuming one of the polygon's colours
  while contributing nothing to the picture. Fixed in both the dialog and
  the operator, with the adaptive spreads covering the channels in use.

- ⚠ **Reset polygon reset the geometry but not the claim.** It cleared
  column 2 — which *was* the `nm` column until the Preset column was
  inserted in front of it. So the vertices went back to the default polygon
  while the Preset menu and the `nm` cell went on saying "488 nm", and the
  recorded `preset_names` went on asserting a provenance the colours no
  longer had. Exactly the class of error the named-column enum was added to
  prevent; the one call site written before the enum existed was missed.
  Every column index in the file is now named.
- ⚠ **The preview implemented one space out of four.** `rgb`, `hsv` and
  `lab` all fell into the same weighted-sum branch, so all three previewed
  IDENTICALLY while Apply produced three different images. A preview that
  agrees with the operator for one space and silently disagrees for two is
  worse than no preview. The three branches now mirror the operator's line
  for line, and the check that says so measures the pairwise difference
  between all four spaces rather than trusting the code to look right.

### The dialog *(v0.2.39)*

- `ChromaticityView : PlotView2D` — the third consumer of that base after
  `PhasorView` and `BarycentricView`, and the press-hit-drag idiom is copied
  from `BarycentricView` deliberately so the two feel identical under the
  hand. Zoom and equal aspect come from the base unchanged (its pan was
  switched off later; see *The diagram itself does not pan*).
- The filled horseshoe is a cached `QImage` rebuilt only on a size or range
  change, so dragging a handle repaints the overlay alone. Containment is a
  scanline crossing test against the locus polygon in SCREEN space — one
  colour computation per pixel inside, none outside.
- Every number comes from `core/math/colour.h`, which the headless operator
  uses too, so what is dragged and what a batch replays cannot diverge. The
  sandbox check that says so compares the dialog's preview against the
  operator's output run from the dialog's own `build_params()`: **worst
  difference 0/255**, before and after editing the wavelengths.
- **Two things the first render got wrong and the screenshot caught.** The
  wavelength ticks were an even 20 nm ladder, which piles 620/640/660/680/700
  into a few pixels at the red corner where the locus stops moving — spacing
  is now by pixels, with a label drawn only when it clears the last one. And
  a handle wears the colour it stands for, which means it sits on a
  background of nearly that colour: a red vertex on the red part of the
  diagram was invisible, so handles now carry a white ring outside the black
  one.
- Tests: `test_colour_composite` — the colour maths (Lab round trip, hue
  landmarks, colormap lookup, NaN sanitising), RGB as an exact weighted sum,
  the RGB-tagged output geometry, every per-plane control biting, HSV
  brightest-wins and Lab actually blending, the resolved assignment being
  recorded and replaying identically, the stated refusals — and for the CIE
  space: the locus table's convexity and endpoints, the primaries' defining
  chromaticities, the gamut map moving a colour along the exact line to white,
  white balance existing precisely when it can (and returning nothing when it
  cannot), the centroid property as an equation, and `{"xy":…}` / `{"nm":…}`
  round-tripping through the recorded parameters.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
