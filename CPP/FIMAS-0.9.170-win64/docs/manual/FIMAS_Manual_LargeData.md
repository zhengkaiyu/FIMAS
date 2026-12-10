# Large data: what FIMAS needs, how long it takes, and what happens at the limit

This page is for the day a file is bigger than usual. It says how much memory
each kind of data takes, how the time and memory of each operation grow with
the size of the item, which operations are the slow ones, and what FIMAS does
when there is not enough memory. The tables here were measured with
`fimas_scale`, a tool built with FIMAS but not in its release package (`bench.bat
kit` packs it for another machine); the last section shows how to get the same
table for your own machine.

## How much memory an item takes

| kind | in memory | 1 GB of memory holds |
| --- | --- | --- |
| **Image data** | the number of elements × the bytes of its type: 1 (U8), 2 (U16), 4 (U32, F32). A result map is F32. | 256 × 256 pixels × 256 decay bins × 16 frames as F32 |
| **Photon data** | 23 bytes a photon as loaded. The first time it is displayed, or a pixel's decay is read (a per-pixel analysis), the item builds a pixel index of 7 bytes a photon; the first time it is displayed it also builds a frame index, which costs nothing when the photons are in time order (as a photon file gives them) and 11 bytes a photon otherwise. With both: **30 bytes a photon** (41 out of time order; 49 before 0.9.11). | 43 million photons as loaded, 33 million with both indices |
| **Point data** | the bytes of each column's type, a row: 4 for a coordinate or a fitted value, 8 for a time kept in full, 1 for a channel. A column that is constant takes nothing. Photons turned into points take 25 bytes (x, y and the decay time 4 each, the time 8, the channel 1, the frame 4; 29 with a Z stack). | 25 million rows of ten 4-byte columns |

**A file's size on disk is not its size in memory.** Femtonics `.mesc` files,
FIMAS sessions and item files are compressed: a 12.9 GB `.mesc` holds 46 GB
of images once loaded, and a 3.25 GB one 7.5 GB. The `.mesc` unit list shows
each unit's size in memory, and beside its *Import* button the selection's
total against the memory free.
Before an import of a `.mesc`, a BH `.spc` or a FIMAS file, a session open or
an autosave restore, FIMAS compares what the file will hold with what is free
(0.9.12; other formats give no estimate and are not checked): if it does not
fit in free memory it says so — Windows would move data to the page file and everything
would become very slow, or, past what the page file can take, FIMAS would run
out of memory — and offers *Load anyway* or *Cancel*. The Output panel logs
each import's size in memory and what is left.

The indices of photon data are built once, when first needed — opening a
session does not build them. Building takes about a tenth of a second per
million photons on one processor thread, and is shared among the threads
(0.9.3).

An operation needs room for its result as well as for the item, and some need
working memory on top: see the tables below.

## How the operations scale

Each operation was run on a template item made larger and larger (the item
joined to itself, so the content stays of the same kind) and timed at 1, 4, 16
and 64 MB of data. Three things are reported:

- **MB/s** — megabytes of input processed per second at the largest size run
  (image data counted at the bytes of its type — most kit items are F32, 4 bytes
  an element — photons at 23 bytes, points at 8 bytes a value).
  *This is the figure of the test machine (2 processor threads). The ranking
  carries to another machine; the numbers do not — yours will be several times
  higher.*
- **growth** — how the time rises with the size. *Linear* means twice the data
  takes twice the time, and the MB/s figure holds at any size. *n^1.7* means
  twice the data takes 2^1.7 = 3.2 times as long.
- **extra memory** — the most memory the operation held beyond the item
  itself, as a multiple of the item's size. An item of 500 MB under an
  operation marked 8 needs 4 GB free while it runs.

### The slow ones — under 10 MB of data a second on the test machine

| operation | measured on | MB/s | growth | extra memory, × the data |
| --- | --- | ---: | --- | ---: |
| RT (anisotropy fit) | a 2-channel decay image | 0.39 | linear | 0.2 |
| Eventfinder | ONE long trace, an event every 60 samples | 0.52 | **n^1.7** — see below | 52 |
| PSDiffusion2D | a release movie | 1.4 | n^1.2 | 8 |
| PSDiffusion | a line-scan | 1.5 | linear | 9 |
| Eventfinder2D | a movie | 2.3 | linear | 2.1 |
| GaussFit | ONE long curve | 2.8 | linear | 45 |
| FRAP | a bleach movie | 3.0 | n^1.2 | 5.6 |
| Detrend | a movie | 8.5 | linear | 4.3 |

**RT** fits a model with several free parameters to every pixel; it is slow by
nature and exactly linear: about 190 pixels a second on the test machine for
two channels of 256 bins, so a 256 × 256 image takes about six minutes on two
threads. Binning the pixels first (Bin) is the remedy when the map does not
need full resolution; the operation's own `bin_radius` pools each pixel's
neighbours for photons but still fits every pixel, so it saves no time.

**Eventfinder on one very long trace.** The overlapping fit measures events
that are close together jointly, and decides which stay by removing the weakest
and fitting again. Its time has a part that grows with the samples and a part
that grows with the **square of the number of events on the trace**: about
2.5 s for 10 000 events, 9 s for 20 000, 34 s for 40 000 on the test machine
(before 0.2.152: 20 s, 81 s and over five minutes). A movie is not affected —
each pixel's trace is its own, short, problem. If one trace holds tens of
thousands of events, Split it in time and run the pieces.

**The curve and trace operations** (GaussFit, LinFit, PeakDetect and
Eventfinder on a single 1-D item) hold 12 to 52 times the trace in working
memory. A trace is small, so this is megabytes: a million samples is 4 MB and
needs up to 200 MB. It becomes a limit only beyond about ten million samples.

**PSDiffusion, PSDiffusion2D, FRAP, Detrend** on a movie hold 4 to 9 times the
movie. A 1 GB movie needs 4 to 9 GB free. Crop the movie to the region and the
frames the analysis uses before running them.

**DiffusionMap** writes 19 planes for every pixel of every analysed frame: its
result is 19 times a 32-bit movie (38 times a 16-bit one). That is the output,
not working memory. Since 0.9.13 its dialog's *Output* keeps fewer planes
(`outputs`: the arrows and their mask need four, the arrows and the tensor view
ten) and gives the map's size at the settings, with the movie's two working
copies, against the free memory; a map over the per-item limit, or one the
memory refuses, fails before the analysis and says how large it would be.
Crop the movie too. Since 0.9.5 it is about 7 times faster (each pixel's window
is no longer summed afresh; its manual).

**Reconstruct** on a stack where the structure is a sliver of the voxels:
Otsu's threshold can split the background instead (the note says so when the
piece traced is over 40 % of the stack); use the `noise` threshold. Since 0.9.5 a
network of thousands of branches is pruned in seconds (it took minutes).

**The exponential fits** (ExpFit, RT, Detrend's `exp` / `biexp` bleach) reuse
each step's basis for its Jacobian since 0.9.5: 1.3–2 times faster, the same
values.

### In between — 10 to 100 MB a second

ExpFit on an image (10–13 MB/s, linear, almost no extra memory: a 1 GB decay
stack is under two minutes), PeakDetect on a trace (10), CurveFit (19–30;
retired in 0.2.180: the fit is in FCS / FCCS / FLCS, one curve, negligible beside the correlation),
AutoAlign (34; retired into Align in 0.2.173), FCS and FCCS on photon streams (37–65, 1.3–2.6 × memory),
ColourSpace (54), RICS (60), ColourComposite (68, 3 × memory), dF_R (69),
LinFit (80), Arithmetic (93), RadialProf (96). All linear.

### Fast — over 100 MB a second

Everything else: the operators (Flip, Shift, Rotate, Permute, Crop, Bin,
Split, MapFunc, ROI Restrict and Extract), Intensity, GatedInt and Phasor,
ExpFit on photon data (the photons are gathered per pixel, never expanded to an
image), every photon-stream analyser that counts (MCS, PCH, FIDA, CountStats,
EventInterval, BurstSearch, DecayStats, G2Corr), the point-data operations, and
saving and opening item files and sessions (150–300 MB/s to save, 600–1100 to
open). The reversible edits of an image (Flip, Shift, Rotate90, Permute, a
spatial Crop) cost nothing until the result is read.

### What uses every processor thread

**Settings ▸ Performance** (0.9.7) sets it:

- **Threads**: Auto, the default, computes on every hardware thread of the
  computer; a number computes on that many and keeps the rest free for other
  programs. It applies from the next operation, without a restart. The
  `FIMAS_THREADS` environment variable, when set, overrides it (Deployment
  Guide), and the page says so.
- **Parallel file loading**: a TIFF stack (4 planes or more) and a BH `.spc`
  photon stream (over 16 million records) are decoded on several threads —
  on by default since 0.9.7. Measured on a laptop and a 16-core workstation:
  TIFF stacks 1.1–2.3× faster, `.spc` files of 160 million photons and more
  15–36 % faster, neither ever slower, with the same memory and the same item.
  Turn one off if loading from your disk or network share is slower with it on.

Each operation's help (the **?** button) ends with **Speed and threads**, and
its manual has the same section before *Design & implementation*: whether
the thread setting changes its speed and what it gained in the benchmark. In short (0.9.6, a laptop with 14 hardware threads, against one
thread):

- **4–7× on all threads**: the analysers that compute pixel by pixel or trace
  by trace — ExpFit, RT, Detrend, dF_R, LinFit, Eventfinder2D, GatedInt — and
  Align, RotateArbitrary, saving an item file or a session.
- **2–4×**: DiffusionMap, FluxMap, Reconstruct, AdaptiveBin's pool, FCS and
  FCCS, Phasor and NTC (one pass over the data: memory-bound), Bin, LocCluster,
  reading an item file.
- **One core whatever the setting** (or nearly): the photon-stream analysers
  that count in one pass (MCS, PCH, FIDA, CountStats, EventInterval,
  BurstSearch, DecayStats, G2Corr, FLID) and FLCS, Phasor and GatedInt on
  photon data, the TIFF writer, Arithmetic, ImEntropy and NCPCA (their
  gathering and binning, or the decays' eigenvectors, are most of the time),
  Segment's labelling and measuring, PSDiffusion2D on one plane and
  PSDiffusion on one line scan, PSLocalisation, RICS, the profiles and the
  point-table conversions. Most of these take well under a second at sizes
  that fit in memory.

The results are the same on any number of threads, to the last digit. A batch
of several files runs the files side by side, one per thread, and each file's
steps on one thread — so even the one-core operations use every thread there.
FIMAS runs its threads at below-normal priority so the viewer stays responsive;
`FIMAS_POOL_PRIORITY=normal` leaves them at normal priority (an experiment for
processors with performance and efficiency cores, `bench.bat experiments`:
no difference on either benchmark machine).

## What happens at the limit

- **An image over the size limit is refused before it is allocated** (photon
  and point data are not capped), with its
  size and the limit: "data item needs 40.00 GiB, over the 32.00 GiB per-item
  limit — raise it in Settings ▸ Loading ▸ Maximum data item size". The limit
  is a setting, not a property of the machine.
- **An operation that runs out of memory fails with that reason** — "not
  enough memory for this operation on an item of this size. Close other items,
  or make the item smaller first (Crop, Bin, or Split it and run the pieces)" —
  in the dialog, in the batch log and on the command line. The item is
  untouched; in a batch the other files carry on.
- **A Femtonics `.mesc` unit is read whole,** a frame at a time straight into
  the item: loading needs the unit's own size (16-bit when its conversion
  allows, which is the usual case) and no more. Kai's in-vivo file
  (512×512×2954 × 2 channels, 3.1 GB) and a 12.9 GB file of 318 units (46 GB)
  load on a 64 GB laptop. A unit that does not fit is refused with its
  dimensions (for example "out of memory for 512×512×9000 ×2ch u16 image").
  There is no partial read of one unit.
- **Scrubbing** (stepping through a movie with the slider; Kai's tests, 0.9.12).
  The in-vivo `.mesc` movie above (512×512×2954 × 2 channels): "works fine". A
  1.07 GB `.spc` of about 270 million photons: stepping T through x–y frames
  keeps up, since a frame reads only its own photons. Stepping y through an x–T
  view was "a bit laggy, but acceptable" (0.9.12). Since 0.9.13 a step reads only
  that line's photons, through the pixel index the viewer builds when it shows
  the item (the 7 bytes a photon above), and the frame count is no longer
  recounted from every photon. On 60 million photons: about 0.7 s a step before,
  about 1 ms now, as an x–y frame step.
- **A session saved lean** (the default: Settings ▸ Saving ▸ *Lean save*)
  stores results as recipes and recomputes them on opening, in the background:
  the file is small and opening costs the analysis time again. Until it has
  finished (the title bar says *session still loading*) a Refresh is refused
  and the Output log says why (0.9.147; run beside the background work, a
  Refresh held the window about a minute with nothing said), as are a change
  to a step re-opened in its dialog, a trial set's re-making, an edit in the
  Metadata panel (every field but the name; a rename is allowed), *Edit
  parameters* and Undo (0.9.151: an edit made meanwhile was read with data
  made before it). What the background work made again on the way - an
  out-of-date picture the results are made from - is taken with them
  (0.9.151), each as a Refresh would make it: an event finder's table with the
  footprints found with it, a region drawn on the picture while the session
  loaded kept on its pixels (0.9.152; until then the table kept its old
  footprints and the region stayed on the old grid). A
  result edited in place since it
  was made (a calibration set by hand, a flip on it) or out of date keeps its
  data, as in a whole save, and opens as it was saved — out of date still
  marked (0.9.123; until 0.9.122 the lean save re-made it from its recipe and
  the edit was lost). Untick *Lean save* to save it
  whole when the analyses are the slow ones above.
- **A reversible step's new item** (Flip, Shift, Rotate90, Permute) and a crop
  of the image axes hold no copy of the data: each is a view of its parent's,
  made at once, and every session save — lean or not — stores it as its recipe;
  opening the session makes it a view again before anything else (0.9.122). One
  edited in place since its step (a calibration set by hand, a further step) or
  out of date is saved with its data, lean save or not (0.9.123). While the viewer shows such an
  item it holds one copy of it for the display, shared by both panels and the
  dialogs that show it, and frees it when nothing shows the item; the item stays
  a view (0.9.125; until 0.9.124 the copy went into the item and stayed). A
  photon view keeps only the photon columns its step changed once it has been
  read — a flip of x its pixel column, 4 of the 23 bytes a photon; the rest are
  read from its parent (0.9.125; it kept all six). A step that undoes the one
  before it (a flip on a flip) holds nothing and copies nothing: the data is
  read as it was. A batch, which shows nothing, reads
  an image view where it is (ROI Extract and ROI Restrict too, since 0.9.124);
  the copies left are those a result is made of (Filter, Shading, TrialStats'
  members, an export), and a photon view is read through one copy by ROI
  Extract and Align. A point table's view keeps its rows once read, as its copy
  did (0.9.125; it was a copy). A reversible step's item that is a copy (a step
  along the decay axis) is saved with its data, as any result (0.9.124).
- **Saving a session again** copies the data of every item that has not
  changed since the session was opened or last saved, as they are on disk:
  nothing is compressed again, so a large session saves at about the speed of
  the disk. Only changed and new items are compressed (0.9.10; photon and point
  data too, and item and subtree exports, since 0.9.11). The Output panel says
  how many items were copied and how many compressed.
- **A batch** runs one file per processor thread. Its memory is the sum of what
  the files being processed at once need; a batch of large movies through one
  of the memory-hungry operations may need fewer files at once than the machine
  has threads (Settings ▸ Performance ▸ Files at once in a batch; the page recommends the
  physical cores when memory is short).

## Measuring your own machine

```
fimas_scale --out C:\temp\scale --sizes 1,4,16,64,256 --timeout 120
```

writes `scale_report.md` (the table above, for every worked example of every
operation, with the time and the memory at each size) and `scale.jsonl` (one
line per measurement). (`bench.bat full` at the root runs the machine benchmark
and this together; the Deployment Guide.) `--only TEXT` restricts it to the operations or kit
files whose name contains TEXT. A size is not run when the growth measured so
far says it would take longer than `--timeout` seconds; the report shows the
predicted time in its place. The whole run takes about a quarter of an hour at
the sizes above without 256.
