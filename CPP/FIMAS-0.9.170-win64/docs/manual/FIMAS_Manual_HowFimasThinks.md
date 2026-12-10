# How FIMAS thinks

A short account of the ideas the program is built on. None of it is needed to
press a button; all of it explains why the buttons behave as they do, and what
to expect when something is refused.

## Three kinds of data

Everything in the tree is an **item**, and an item holds one of three kinds of
data (a trial set, below, holds references to items instead). They exist because microscopes produce three different things, and
turning one into another always loses something.

| kind | what it is | where it comes from | what it keeps |
| --- | --- | --- | --- |
| **Image data** (dense) | a number for every position on a grid of axes | cameras and scanning microscopes, TIFF stacks, most result maps | every pixel, whether or not anything was detected there |
| **Photon data** (events) | a list of detected photons, each with its pixel, line, frame, channel, arrival time within the laser period and time since the start | time-correlated single-photon counting (B&H `.spc`; a PicoQuant `.ptu` of several frames only with `ptu_as_spc` in an ImportItems step's or a `fimas run` macro's `import_options` (the import dialog does not offer it), else it comes in, like a B&H `.sdt`, as decays binned per pixel (a T2 point file: one decay): image data) | every photon and both of its clocks — nothing is binned until you ask |
| **Point data** (a table) | a list of things with coordinates and properties, one row each | localisation microscopy, and every analyser that finds things (events, peaks, bursts, fitted sources) | each row's own values, at their own precision — not rounded to a grid |

An operation that can work on the data as it is, does: a photon list is cropped
by dropping photons, not by building an image first; a table is flipped by
mirroring a coordinate column. Where the kinds meet there is an explicit step,
and its name says what is lost:

- **Intensity** — photons (or a decay stack) to an image of counts: the arrival
  times within the laser period are summed away.
- **Bin** — fewer, larger bins along any axis; an image stays an image and
  photons stay photons (a point table is binned to an image, as by Points → Grid).
- **Photons → Points** (`SpcToScatter`) — each photon becomes a row; nothing is lost.
- **Points → Grid** (`BinToGrid`) — a table to an image: positions are rounded
  to the bins you choose.
- **Scan Reconstruct** — samples along a scan path (a spiral, a line) to an image.

When an analyser needs an image and is given a table, it bins the table itself
and says in the result which grid it used. It does not do so silently.

### The same data, the same answer

A photon list and the image it would make are the same data, so an operation
that takes both gives the same answer on both: flip, shift, crop, bin, split or
rotate the photons and make the image afterwards, or make the image first — the
result is the same image, element for element. The same holds for the
operations that read the decay (Intensity, the gated intensity, phasors, the
lifetime fit). This is checked on every build, on photon data with frames,
with several detector channels and with the planes of a Z stack.

Where the two kinds are deliberately treated differently, the result says so:

- Photon data carries its own noise — the counts are Poisson — so dF/F0 and
  image entropy use that exact reference; an image has to estimate its noise.
- A line or radial profile of photons is the number of photons in each bin;
  of an image, the mean value.
- AdaptiveBin grows one box per pixel for a whole photon item; per frame and
  channel for an image.
- A fit along x, y or z of a photon movie sums the frames first.
- RICS takes its pixel and line times from the photons' own clock.

### The traces beside the picture

The two trace panels plot **the signal the picture shows**: along the trace's
axis, the data inside the window of every slider — summed, as the picture sums
it — and inside the source's part of the picture: the pixel under the cursor
(or its bin, *Cursor bin ±px*), the region, or the whole image, averaged over
those pixels. A trace along one of the picture's own axes is a line profile:
the picture's values along that axis, averaged over the other one. This is the
same for an image and for photon data, whichever two axes make the picture,
and is checked on every build against the data itself *(0.2.155)*.

Before 0.2.155 it did not hold in these cases, and curves or numbers read off
the trace panels in them were not of the data shown:

- **Photon Z stack**: both traces summed every plane, whatever plane the Z
  slider and the picture were on.
- **Image mean, image items**: with any slider on more than one slice (a slab
  of frames, a gate, a decay axis the picture sums) the trace was of the centre
  slice only; and a line profile under *Image mean* was too small by its own
  length.
- **Photon data, a picture other than x–y**: a slab on an x or y slider was
  averaged instead of summed, and the cursor bin was not applied along a
  picture axis through t or T.

The picture itself, the cursor and region traces of image items, and the
results of operations were not involved.

**A value that is not a number is "nothing here"** *(0.2.163)*. The picture has
always pooled that way — a slab sums the slices that hold a number — and the
traces now do: a sample of a trace is the mean over the pixels of the source
that *have* a value there (the sum of the finite slices of their slab), and is
a gap in the curve only where none has. Until 0.2.162 the traces summed
plainly, so one NaN pixel in the image, in the region or in the cursor's bin
made the trace NaN at every sample that pixel is NaN at: *Image mean* of a
dF/F movie masked outside the cell, or of a movie with one frame an alignment
could not place, was an empty plot. A sample that stands alone between two
gaps is now drawn as a dot (a line of no length drew nothing). Data with no
NaN in it gives the same traces as before, to the bit.

### A missing sample in every reduction *(0.9.57)*

A sample that holds no number (NaN) is **missing**: nothing was measured there —
the band an alignment's shift uncovers, a frame Align or Detrend wrote missing,
a cell a scan never visited. Every place FIMAS reduces data leaves it out, as
MATLAB's `nansum`, `nanmean`, `nanmin`, `nanmax` and `nanmedian` do (Kai's
ruling of 2026-11-02): Bin's every mode, the picture's projection (Sum, Mean,
Max), the traces, the decay under the cursor and in a region, ROI Extract and
the ROI Manager's mean, dF_R's neighbourhoods and region traces, Arithmetic's
baseline, AdaptiveBin, a line profile's taps, Align's detection images. Two
rules follow:

- **A reduction over nothing measured is missing (NaN), never 0.** MATLAB's
  `sum(x,'omitnan')` of nothing is 0; in FIMAS a 0 there would read as a dip (on
  MUnit_1, a block of the uncovered band read as 0 is 8 standard deviations
  low).
- **A sum over a partly missing set is the sum of what was measured** — the
  faithful count, MATLAB's `nansum`. Where the missing part moves (an edge band
  that follows the alignment frame by frame), that sum steps with its coverage;
  Bin's and ROI Extract's `partial: scaled`, and the picture's *Sum\**
  projection, read the measured mean × the full count instead, which keeps the
  level (and is noisier where few samples were measured). dF_R's windows read
  scaled by default (ΔF/F₀ is a ratio to the window's own baseline), its
  `partial: measured` the option. A mean is not affected.

Data with no missing sample give the same results as before, to the bit.

**The analysers** follow the same rule *(0.9.58)*. A pool of photons for a fit
— the FLIM fitters' and GatedInt's `bin_radius`, a summed frame, plane or
channel axis, LinFit's, GaussFit's and YTfit's binned samples — holds the
**measured** photons, as at the image's edge, and is missing only where the
window measured nothing. The whole-image decays that set a peak, a FIR's
alignment, a gate or a global lifetime (NTC, ExpFit, Phasor, RT) leave a
missing pixel out: until 0.9.58 one missing pixel moved every pixel's result.
**A fit on a missing sample fails** (the fit's residuals cannot leave a bin
out): the result is missing there, where until 0.9.58 the fit reported its
*starting value* as the answer — a lifetime, a rate or a half-time nobody
fitted. RadialProf keeps a pixel missing in one frame of a summed axis; the
tubeness of SpineBouton and Reconstruct reads a missing neighbour as the
image's edge; the volume view draws a missing voxel empty. The fits over a whole
movie or curve *(0.9.59)* — FRAP's movie and curve fits and its map, PSLocalisation's
interval fits, PSDiffusion's joint fit — fit the samples that were measured and
leave the rest out of their residuals; the trace searches (PSDiffusion's onset,
baseline window and auto end) step over a frame that measured nothing; a baseline
or a pre-bleach level with nothing measured is missing, not 0. The filters of
DiffusionMap and FluxMap and the FFT of RICS *(0.9.60)* no longer read a missing
sample as 0: the derivative kernels are the least-squares estimators of a local
quadratic, so for the filters a missing sample is replaced by that quadratic fitted
to the measured samples around it (within about 0.85 σ of one; farther into a gap it
stays missing, and an output whose window reaches it is that quadratic fitted over
the taps it measured — one-sided, so noisier); a pixel missing in a frame is no
sample of that frame's windows and has no map value there; FluxMap's front mode bridges a
pixel's missing frames as the detectors do; RICS correlates each frame's measured
pixels with their own pair count per lag. A width read from a spot whose tail lies on
missing pixels — or past the field's edge — is cut, and no rule mends that: PSDiffusion2D
*(0.9.61)* measures how much of each frame's spot its fit saw (`support_seen`), flags the
frames under `support_min` and reports its lines without them beside the headline, which
keeps every frame. And the source itself writes missing *(0.9.62)*: a cell of a
reconstructed scan that no sample of the frame reached — the corners outside a spiral,
the cells it misses frame by frame — is NaN, where until then it read 0 and every
consumer took the 0 for a dark measurement.

**How a missing sample is drawn** — display only, the data keep the NaN — is
*Settings ▸ Display ▸ Missing samples*: grey checks no colour map has, a
trace's gap bridged by a thin dashed line (the default); the nearest measured
pixel's value, the trace bridged; or holes as before 0.9.57 (the colour map's
low end, a broken trace). The cursor readout always shows the NaN.

### Which version made a result

Every operation carries its own version number (in its manual page's
*Parameter reference* heading, and in *Help* for the operation), and every
result records, with the step that made it, **the operation's version and the
FIMAS version** *(0.2.163)*. The Output panel shows it for the item panel A
shows (the Output panel describes panel A's item; panel B is for visual
comparison only, 0.9.120) —
`Made by  PSDiffusion 2.2.3 (FIMAS 0.2.163)` — and the graph shows it in a
step's tooltip. It is saved in the session and in a `.fimas` file with the
step (`op_version`, `app_version` beside `op_type` and `params_json`), and a
result that is derived again — *Refresh*, an update from its dialog — carries
the versions that derived it. A result from a file written before 0.2.163 says
*version not recorded*: nothing is guessed. A batch (the command line too)
records it the same way.

## Axes have roles

An axis is not just a length; it has a **role**, and the role is how every
operation finds it:

| token | role | typical |
| --- | --- | --- |
| `x`, `y`, `z` | space | µm |
| `T` | time between frames (a movie, a time series) | ms, s |
| `C` (or `ch`) | channel | detector, colour |
| `t` | time within the laser period (the decay) | ns |
| `p` | a set of named results (the planes of a fit: `tau_ns`, `chi2`, …) | per plane |

The tokens are case-sensitive: `T` is frames, `t` is the decay. An item has at
most one of the innermost axes `t` / `p`. Each axis carries its own
**calibration** — the step and the unit — and operations move it with the data:
crop an image and the origin of what is left is still where it was on the
sample. An axis with no calibration is counted in pixels, bins or ticks, and a
result computed from it says so (for example "the clock: unknown: the axes are
in ticks") rather than inventing a unit. The pixel size is the exception: an
image whose file gives none is read at 1 µm per pixel, and the item, its
dialogs and every result that reports a length say so ("⚠ no pixel scale in
the file: 1 µm per pixel assumed …").

An image need not have every axis, and need not be a picture: a time trace is
an image with the one axis `T`, a decay curve one with the one axis `t` (a
column of numbers read from a text file comes in as one). An axis an item does
not have counts as an axis of one element, so an operation that takes a trace
gives on it what it gives on a movie of a single pixel (those that need a
picture refuse one and say what they need, and a batch passes it on unchanged:
Align, the rotations, LineProfile, RadialProf, AdaptiveBin, the morphology
analysers, DiffusionMap, PSDiffusion, PSDiffusion 2-D, RICS, FluxMap, the 2-D
event finder and PSLocalisation among them; FRAP takes a trace, in its curve
mode). What an image always has is **at least one element**: an operation that
takes every axis away - a ROI reduced
over a plain picture, the Intensity of a lone decay curve - gives **one
value**, shown as *Value* in the Output panel when panel A shows it, and said in
the log (`Value (<name>): <v>`) whenever it is activated, in whichever panel
*(0.9.121)*; nothing can make an image
with nothing in it. The kit's `d04_no_picture_axes.fimas` holds six such items
to try things on: a decay curve, a time trace, a decay per frame, channel
traces, a z profile and a y line.

## Operators change data; analysers measure it

**Operators** (the *Operator* menu) rearrange or combine: crop, flip, rotate,
shift, bin, split, append, arithmetic, alignment. Four of them — Flip, Rotate
90°, Shift and Permute — are **edits**: applied to an item in place they can be
undone step by step, or they can make a new item beside the original.

**Analysers** (the *Analyser* menu) measure: lifetimes, phasors, anisotropy,
events, diffusion, correlation, colour. An analyser never changes its input; it
adds a **result** under it in the tree.

A result carries three things besides its data:

- a **note** — one or two sentences on what was actually done: the windows
  resolved, anything substituted, anything that makes the numbers unsafe to
  quote (a `⚠` or a `WARNING:` in the note is the operation telling you so);
- **headline numbers** — the few values you would copy into a notebook, stored
  with the item (in its metadata under `root|result|<Operation>|…`), where the
  metadata search, a batch and an export can find them;
- its **recipe** — the operation and the exact parameters that made it.

## The recipe, and what follows from it

Because every result remembers its recipe:

- **Re-opening** a result (Alt + double-click) brings back the dialog as it was
  set, so a parameter can be changed and the analysis run again.
- When an item is edited, everything derived from it is marked **out of date**.
  **Refresh** runs the recipes again, in order, and the results keep their
  place, their names and their regions.
- The **Pipeline** view draws the recipes as a graph, and the chain that made a
  result can be saved as a **macro** (only the steps after its last
  multi-input step, such as Append; the Append itself is left out) and run on
  other data — in the batch processor or
  from the command line (see `FIMAS_Manual_BatchProcessor.md`).
- A session can be saved **lean**: results stored as recipes, recomputed when
  the session is opened.

A recipe is `(operation, parameters)` and nothing else. The dialog, the batch
processor and the command line all run that same pair, which is why a macro
copied from a dialog gives the same item as the dialog did.

## Regions belong to the item

A region of interest is drawn on an item and stored with it. It follows the
item through the edits (flip the image and its regions flip too). Operations
use regions in one of two ways: they **restrict** themselves to the region —
the result has the shape of the input, and reads "no value" outside — or they
**extract** it, giving a smaller item or a trace. A rectangle's bounds are
inclusive: `[2, 5]` is four pixels.

## Sets of trials

Repeats of one experiment can be grouped as a **trial set**: an item that holds
references to its trials, not a copy of them. An operation applied to the set
is applied to each trial with shared parameters; a trial can be left out
without being deleted; and statistics across the trials are one more analyser.

## When an operation says no

An operation that cannot give a meaningful result refuses, and says why — in
the dialog, in the batch log, on the command line. "Why" is specific: which
axis is missing, which parameter selects nothing, what the data would have to
be. An operation that would change nothing (a shift of zero, a bin by 1, a crop
that already covers the item) also refuses, and makes no copy: a step that
silently does nothing looks exactly like a step that worked.

The two kinds of "no" are told apart. In a dialog, *nothing to do* is a box
titled **Nothing to do** with the reason; *cannot* is **Apply failed**
*(0.2.155; both used to say "Apply failed")*. In a batch, *nothing to do* —
this file is already as the step asks — passes the file on to the next step
with a warning in the log, so one recipe runs over files of different shapes;
*cannot* — a parameter that names nothing, a range that would leave nothing, an
input the operation refuses — stops that file's lane with the reason.

If something goes wrong inside the viewer itself — not an operation refusing,
but an internal error in a display or a dialog — a box says what it was, and
FIMAS stays open with your session in it *(0.2.154; before, the window simply
closed)*. Save the session, close and reopen FIMAS, and send the text of the box
with the newest file of the log folder it names.

Two things FIMAS will not do: use a calibration it was not given without
saying so (the 1 µm per pixel of an image whose file gives no pixel size is
marked at import, in the item's Metadata, in its dialogs and in every result
that reports a length), and report a number without saying how it was
obtained.

## Files

- **`.fimas`** — one or more items with their calibration, regions and notes.
- **`.fimas_session`** — the whole tree, with the recipes that link it.
- **Import**: Becker & Hickl, PicoQuant, Leica, Olympus, Bio-Rad, Femtonics and
  Bruker files, TIFF (the usual export of the rest) and ordinary images, video,
  Axon recordings, Excel and delimited text, and the MATLAB FIMAS exports
  (`fimas list-loaders` prints the list with the extensions, all but B&H `.spc`).
- **Export**: `.fimas`, TIFF, ASCII, CSV.
- A file no importer claims is tried as a table of numbers in text. A **JSON
  document is not** *(0.2.155)*: a macro or a manifest lying in a data folder is
  refused by name instead of being read as a column of the numbers in it.

## When the data is large

How much memory each kind takes, which operations are the slow ones, how their
time grows with the size of the item, and what FIMAS says when there is not
enough memory: `FIMAS_Manual_LargeData.md`. The same table for your own machine
comes from `fimas_scale`.

## Trying things on known data

`fimas_kit --out DIR` writes the **template data kit**: small files of every
kind and shape, each with a written ground truth, and a macro for every worked
example in the operation manuals. An analysis that returns the kit's numbers on
the kit's files is doing what its manual says.
