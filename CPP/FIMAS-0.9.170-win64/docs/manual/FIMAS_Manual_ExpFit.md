# Exponential fit (ExpFit)

*FIR, here and in the program, is the **finite instrument response**: the instrument's own response to the
excitation pulse — the IRF of other programs. The parameter names keep `irf`.*

**What it does.** Fits each pixel's decay to one or two exponentials and reports
the lifetime(s) `tau` (in ns), the amplitude(s) `A`, and a goodness-of-fit
`chi2`. This is the direct way to get numeric lifetimes, complementing Phasor's
fit-free view.

**When to use it.** When you need explicit lifetime values — e.g. mapping a
single lifetime across an image (1-exp), or separating two species with a
two-component fit (2-exp). For instruments with a broad response, use
reconvolution (below) for accurate short lifetimes.

## At a glance

**What it is for.** ExpFit fits each pixel's decay to one, two or three
exponentials, or to one stretched exponential, and writes one map per fitted
parameter. It works on dense images and on photon (SPC) data that have a TCSPC
(decay) axis.

**When to use it — and when not.** Use it when explicit lifetimes in ns are
needed: one lifetime mapped across an image, or two species separated by a
two-component fit. For a fit-free view of the same decays use `Phasor`. The
operation refuses an item with no TCSPC dimension. `fit_method:
reconvolution` given without an `irf` reconvolves with a synthetic response — a
Gaussian (or Lorentzian, `irf_shape`) of `irf_fwhm_ps` (170 ps) — and the note
says so *(2.2.0; a tail fit until then)*. An `irf` given while `fit_method` is
`tail_fit` (the default) is not used, and the note says that too.

**Choosing the parameters.** `n_exp`: start at 1 and go to 2 only when the
residual shows structure that one exponential cannot follow; `chi2` always
improves with more components, so it cannot justify one. `fit_t0_ns` and
`fit_t1_ns`: for a tail fit start at or after the prompt peak — left out, a
tail fit starts at the peak of the whole item's summed decay *(2.2.0; 0.6 ns
until then, in the rise of a typical decay)* — for reconvolution start before
it (left out: 0.6 ns, or where a response on the data's grid — unaligned, or
the synthetic one — begins, when that is earlier); end where the decay reaches the background. Judge both on the live
preview. `tau_init_ns`: for two components give well separated guesses
(for example 0.5 and 3). `bg_threshold`: raise it until the background stops
producing speckle in the map. `bin_radius`: raise it only until a noisy map is
legible. When the lifetime approaches the instrument width, set `fit_method` to
`reconvolution` and give the measured `irf` — or, with none measured, let it
build a synthetic one and set `irf_fwhm_ps` to the instrument's width. The rest
are in the *Parameter reference* below.

**What you get, and how to read it.** One new item whose decay axis is replaced
by parameter planes: `A`, `tau_ns`, `chi2` for one exponential; `A1`,
`tau1_ns`, `A2`, `tau2_ns`, `tau_mean_ns`, `chi2` for two (components sorted
short to long). Lifetimes are in ns and `chi2` is the reduced χ². The note gives
the median of each lifetime plane and of `chi2` over the pixels that have a
value. The metadata holds the median of every plane under
`root|result|ExpFit|<plane>_median` (for example `tau_ns_median`) and the
number of such pixels in `pixels`. Pixels below `bg_threshold` are NaN, not
zero. So is a pixel whose lifetime ran to a bound of the fit (a hundredth of a
bin, a hundred times the window, or `tau_min_ns` / `tau_max_ns`): the bound is
not a measurement *(2.2.0)*; the note counts them. A lifetime **far beyond the
fit window** that is not on a bound is kept — a free lifetime is free; bound it
with `tau_max_ns` when it should not be — and the note counts the pixels whose
lifetime is above three windows *(2.3.0)*: such a decay hardly falls inside
the window, so read the number as a stretched or incomplete fit, not as a
lifetime (too few counts, a background the model has no `offset` for, a decay
longer than the window). On TTT01 they are 196 of 199 340 fitted pixels, up to
855 ns from an 8.6 ns window. A flat background that is
not fitted (`offset`) lengthens the lifetime.
Lifetimes are slightly longer than in versions before 2.0.0; the warning below
explains why. *Tips* and *Live preview* below cover judging a fit.

**The fitted curve, saved with the result** *(0.2.181, increment 94; Kai: "the fitting analysers need to produce the fitted curve").* The dialog's **Save fit curve** box (in the button row; on by default, and the setting is kept for the session) saves the curve the readout shows as a second item beside the result, named after it with `_fit` added (`<name>_1exp_fit`, or `<name>_2exp_fit` for two or three exponentials): the region's decay (`data`), the fitted `model` and the `residual` over the fit window (NaN outside it), as named columns against t (ns, or bins when the axis is not calibrated). In the viewer it is a curve item — one trace per column, the `model` column drawn over the data — and in the metadata `root|result|ExpFit|fit_curve` = 1 marks it; it is the fit of the **region** the readout fitted (the pixels the dialog pooled), not a per-pixel fit, and a batch run, which has no dialog, gives the maps only. A result kept from a **Calculate** (Calculate, then Apply) saves its curve as a direct Apply does since 0.9.67 — until then that path saved none, whatever the box said. Untick the box for a run whose curve you do not need.

## In detail

**Output.** A new data item with the fitted parameters as selectable channels:
`A`, `tau_ns`, `chi2` for one exponential; `A1, tau1_ns, A2, tau2_ns,
tau_mean_ns, chi2` for two. For a two-component fit, `tau_mean_ns` is the
amplitude-weighted mean lifetime — usually the most useful single number to map,
since it summarises both components in one image. Map `tau_ns`/`tau_mean_ns` (or
an individual `tau1_ns`/`tau2_ns`) to the screen for a lifetime image. The item
takes its input's name plus `_1exp` when `n_exp` is 1 (a stretched fit
included) and `_2exp` otherwise — a three-exponential result is also named
`_2exp`.

**Dialog parameters.**

- **Model** — 1, 2 or 3 exponentials for a discrete mixture (3-exp is harder to
  constrain — give good initial guesses and plenty of photons), or **Stretched-exp**
  `A·exp(−(t/τ)^β)`, which captures a continuous spread of lifetimes with one extra
  shape parameter β (0<β≤1; β=1 is a plain single exponential). Stretched is often
  a steadier fit than an unstable 2-exp for heterogeneous environments.
- **offset** (Options row) — adds a constant baseline term for dark counts,
  scatter, or an incomplete-decay background; reports it as an extra `offset`.
- **incomplete** (Options row) — for high pulse repetition rates where the
  decay hasn't returned to zero before the next pulse; with a FIR the
  reconvolution then wraps periodically so the carried-over tail is modelled.
- **Model in a bin** (Options row, `bin_model`, *2.7.0*) — what the
  reconvolution model takes a time bin to hold. *Sampled at the bin's start
  (as it was)* is the model FIMAS has always had and the default: a stored
  step keeps its numbers. *Counted over the bin* sums each decay over its
  bin, as a recording counts photons. The difference is at the short end: a
  component a few bins long has its amplitude under-read by the sampled
  model, which also wants the response half a bin late — the FIR shift fit
  (on by default here) takes that half bin back. On a twin with 0.60 / 0.40
  at 0.200 / 2.500 ns: sampled with the shift fitted reads the short
  amplitude 0.582 at 0.190 ns; counted over the bin, with no shift fit, 0.604
  at 0.196 ns. The result's note says which model ran. A reconvolution fit
  only.
- **Fit window (start / end)** — the time range fitted. For a plain tail fit,
  start at or just after the peak; for reconvolution you can start from zero.
  The dialog opens on the operation's own default *(2.2.0)*: a tail fit from
  the peak of the whole item's summed decay to 10 ns (with no time step, to the
  axis end); loading or making a FIR moves a slab still at that default to
  the reconvolution default (0.6–10 ns), and clearing it moves it back — a slab
  you set stays.
  The standard range row over the TCSPC bins (0.2.174; a slider until then):
  `[start] – [end] [P] = width`, each box a bin's time on the decay plot, the
  width the bins it takes × dt. Type a time (it goes to the nearest bin), or
  press **P** and drag across the decay or its residual.
- **tau init** (and **tau2 init**, **tau3 init**) — starting points for the optimiser; good
  guesses help it converge.
- **BG threshold** — pixels with too few photons (total counts in the window)
  are left blank (NaN).
- **Neighbourhood bin** — optionally sum each pixel's decay over a square neighbourhood
  before fitting (like the cursor's bin), boosting photons per fit without a
  separate Bin step; the output keeps full resolution. Works on image data and
  single-frame photon (SPC) data.
- **τ SE** — also output a standard-error map for each fitted lifetime
  (`tau_se_ns`, or `tau1_se_ns`… for multi-component fits), estimating the
  per-pixel lifetime uncertainty from the fit's parameter covariance. Use it to
  judge how trustworthy a lifetime map is pixel-by-pixel (dim pixels → large
  SE). The SE is 0 where the lifetime was held fixed by global analysis, and
  the maps appear just before `chi2`. Costs one extra solve per pixel.
- **Weights** (beside *Max iterations*; `weighting`, 2.4.0) — what each
  decay's fit weighs its bins by. *Auto* is the fit each model has always had;
  *Poisson likelihood* is the one for weak pixels; *Unit* for data that are not
  counts. See *Weighting* below.

**Photon (SPC) data.** Lifetime fitting runs directly on the photon stream — each
pixel's decay is gathered on demand — so SPC items are fit without first
expanding them to a full image, keeping memory low on large FLIM acquisitions.
Every detector channel is fitted on its own decay, as on an image.

**Photon data with several channels, before 2.0.2.** The photons of all
channels were pooled into one decay, the fit was written to channel 0, and the
other channels were never written: they read `A = tau_ns = chi2 = 0`. A
two-detector photon item (parallel and perpendicular, two colours) fitted
before 2.0.2 should be fitted again: its channel 0 is the fit of the SUM of the
detectors, and its other channels are not results. (Found by the cross-kind
law of the beta-readiness sweep: the same photons as an image gave a fit per
channel.)

**Reconvolution (instrument response).** A tail fit assumes the decay starts
instantly, which biases short lifetimes on instruments with a broad response.
Reconvolution instead fits `response ⊛ decay`, correcting for that. Pick the
measured instrument response in the list on the **FIR:** row *(0.9.76; a load button for a text column until
then)*: a **decay item of the data tree** (a foil recording imported beside the data — its items lead the list),
**from a file…** (read through the loaders; an item or a file is put on the data's time axis by time with the
counts kept — a 4 096-bin foil on 256-bin data is 16 bins summed to one) or **from a text column…** (a 1- or
2-column ASCII trace, last column = value, on the same time grid as the data); **none** is the tail fit, and the
**decay** box chooses the decay when the source holds several. **The pick is kept with the data item** — the
dialog comes up with it the next time, as a reconvolution, and so do RT's dialogs; the step names the source
(`irf_source`). While a synthetic FIR is chosen the list is greyed and the measured one waits. The fit then
recovers the true lifetime even through the rising edge, and the live preview
shows the reconvolved model over your decay. Use **peak-align FIR to data** when
the FIR was recorded with an arbitrary time offset; leave it off when the FIR is
already on the data's own time grid — its bin b is then the data's bin b, so a
window from bin 12 takes the FIR from its bin 12 *(2.2.0; until then from its
bin 0, the window's start early, which the shift fit had to absorb)*. Clear the
FIR to return to a tail fit. In a batch or pipeline an `irf` alone does not
select reconvolution: set `fit_method` to `reconvolution` as well.

**Apply keeps the response on an item that keeps none** *(0.9.77, increment 154f; Kai: "we often deal with the
data from the same set and they are likely to use the same fir")*: show the next item with the dialog open — the
row stays — and Apply writes the response on it. Not after a synthetic FIR or a tail fit (the fit did not run on
the row's response), and never over a response the item already keeps. A foil file whose name says *para* or
*perp* (a single-detector day's) comes up on its brightest decay in the **decay** box.

**A response once set is the default** *(0.9.78, increment 154g; Kai: "once the FIR file or dataitem has been
selected and set in the dialogue, assume it to be default and pass it onto subsequent analysis unless the end user
changes it")*: a **new** dialog on an item that keeps no response comes up with the response last set in the
session — the last pick in this dialog, RT's or RT_phasor's, or the response the last Apply ran on — **as a
reconvolution**; of a pair set in RT it shows the first channel's, and Apply keeps the pair on the item (the two
detectors' responses, not the one for both). Nothing is written on the item until you pick or Apply. An item that
keeps its own shows its own. **none** clears the default: since a tail fit here is the row at *none*, choosing a
tail fit clears it for the dialogs that follow, until a response is picked again or an Apply runs on one. An
**open** dialog keeps its row onto the next item — a response goes on (a text column only onto the same decay
axis), and a row at *none* stays *none*: a dialog in use as a tail fit stays one (the RT manual, *A response once
set is the default*).

**The tail, and the binning it asks for** *(0.9.79; the counts since 0.9.76, the Poisson line since 0.9.77 — Kai:
"I would click on the dimmest area of interest and see how much binning I need so that pixels in that area can be
fitted reasonably"; "the main photon criterion is the tail end; the total isn't as useful")*. The **Fitted
parameters** line ends with the decay's **tail** — the mean count per bin over the last tenth of the fit window,
with a word by his rule of thumb: **5 and more *good*, 2–5 *just about*, under 2 *low*** — then the tail against
the **minimum** (2 a bin, or the *Tail minimum* box's value): *met*, or what the pixel has and the binning that
brings it there, *Bin k × k first, or bin radius R*; then the counts in the fit window. A second entry gives what
those photons allow: **τ at best ± x %**, the Poisson limit of one exponential (σ_τ/τ = F(T/τ)/√N; *good* to 2 %,
*just about* to 3 %), and the binning that reaches ±2 %. All of it is of **one fitted pixel**: the cursor's decay
is the fit's own, its bin radius included; a region's or the whole image's sum is brought to its mean pixel,
pooled over the bin radius (the strip gives both). On one block of `cell1_-075um.sdt` unbinned a mean pixel reads
1.9 a bin (low) and a dim one 0.89: both ask for *Bin 2 × 2 first, or bin radius 1*.

**The Tail minimum box** (under *BG threshold*; the operation's `tail_threshold`) makes the tail a gate. It comes
up at **off** — no gate, no `tail_threshold` in the step, the map every earlier version gave. With a value, a
pixel whose tail holds fewer counts a bin is **not fitted**: NaN in the map, counted in the result's note; the
preview of such a pixel says *tail under the minimum (… counts a bin, tail_threshold): not fitted*, and the strip
names `tail_threshold`. With 2 on the block above 155 770 of 262 144 pixels are left out — unbinned, most of that
image is under Kai's rule; with the bin radius the line asks for, the dim pixel is fitted.

On TTT01 the whole image reads a fitted pixel of 47 counts, ±18 %, *Bin 10 × 10 first, or
bin radius 5*; with bin radius 2 the centre pixel reads 4 537 counts, 4.6 a bin (just about), ±2.1 % (just
about). Where the fit gives no lifetime to go by (a pixel under the threshold; fewer than a hundred photons in
the window; a lifetime beyond three windows) the limit is worked at the lifetime of the counts' mean arrival
time, and says so. It is a floor, not a forecast — a background, a second component or a fit on its bound cost
more (the RT manual's design section, "The counts per fitted curve"; measured there: ExpFit's map of a simulated
one-exponential image scatters at about 1.0 × the limit).

**A synthetic response, when none was measured** *(2.2.0, increment 153b — Kai:
"when no fir provided ... an simulated fir using some form of gaussian or lorentz
function around the peak with certain width ... set the default width to 170ps
or so").* The **synthetic FIR** row under the FIR row picks a Gaussian or a
Lorentzian and its FWHM (170 ps by default). The response is laid on the data's
time grid, centred where the whole item's summed decay is half way up its rise
(for a response narrow beside the lifetime that is the response's centre; the
peak lies about two standard deviations later), then placed by the shift fit
like a measured one; the align box does not apply to it. In a step it is
`fit_method: reconvolution` with no `irf`, and `irf_shape` / `irf_fwhm_ps`.
Measured: on the kit's mono scene (2.0 ns, a 235 ps Gaussian response) with
`offset` the default 170 ps gives 1.957 ns where the scene's own response gives
1.964 (both read 2 % short there because the scene wraps round its period —
`incomplete` makes them 2.025 and 2.007); on TTT01 (SPC-150, 512 × 512) 2.386
against the tail fit's 2.428. A width far from the instrument's moves the
lifetime — the Lorentzian at 170 ps reads TTT01 at 2.237 — so measure the FIR
where the lifetime approaches the instrument width. A decay axis with no time
step has nothing to lay a width in ps on: the fit is a tail fit there, and the
note says so.

**Live preview.** The dialog stays open and shows the fit as you work. Pick a
**region** — the cursor pixel (with the neighbourhood bin), an enclosed ROI, or
the whole image — and the panel plots that region's decay with the **fitted
model** drawn over it and the fit window shaded; a strip beneath shows the
**raw residual** (data − model). Move the cursor or drag the ROI and it
refits live, so you can judge the window and initial guesses before applying.
After you Apply, a **histogram** beside the plot shows the distribution of a
chosen fitted parameter (lifetime, amplitude, χ²…) across the same region —
handy for reading off the spread of lifetimes in a cell or an ROI. A flat,
structureless residual and a tight histogram mean a good fit.

**The preview is Apply's own fit** *(0.9.70, increment 153d).* The readout fits
the region's decay with the routine Apply runs, on the parameters Apply sends:
the same window, starting lifetimes, weights and bounds, and the response as
Apply aligns and shifts it (on the summed decay of Apply's scope — the whole
image, or the selected source ROI). The **cursor pixel's** decay is gathered as
Apply gathers it — that pixel at the plane, frame and channel the viewer shows,
with the neighbourhood bin where Apply applies it (a missing sample left out;
photon data of several frames unbinned) — so what the readout says of it is
what the map holds there: the same lifetime to the last digit; "ran to its
bound — not a measurement (NaN in the map)" where the map has NaN, with the
curve the fit found; "region below BG threshold" where the pixel is not fitted;
and a warning where the lifetime is above three windows. A ROI's or the whole
image's decay is the sum of the shown plane (a preview: the map holds no such
cell). On a **result you opened**, the stored fit and any refit of a pixel the
map holds nothing whole for are drawn with the result's own step, until you
touch a control. With global analysis
(the lifetimes locked) the preview solves the amplitudes as Apply does; **Quick
fit** always fits the lifetimes. (Until 0.9.70 the dialog fitted with a routine
of its own, weighted from the data where the operation weights from the model:
on weak decays the two disagreed by 10 % and more, and on the TTT01 pixels the
map held as NaN the readout showed an ordinary lifetime, 1.4 ns at the median.)

**Weighting** *(2.4.0, increment 153e; Kai: "make it a parameter").* A fit
weighs each bin of the decay by how well that bin is known, and there is more
than one way to say how well. `weighting` chooses:

| `weighting` | Dialog | What it is | Use it |
| --- | --- | --- | --- |
| `auto` | Auto | `poisson_model` for 1–3 exponentials, `unit` for the stretched model — the fit each has had in every version | the default: a step with no `weighting` gives the map it always gave |
| `poisson_model` | Pearson (model) | each bin's variance is the fitted model's value there (one re-weighted pass) | photon counts, from about a hundred counts in the window |
| `poisson_mle` | Poisson likelihood | the Poisson likelihood itself, started from the Pearson fit | weak decays — single dim pixels with no `bin_radius`; about 1.8 × the time (2.5 × for the stretched model) |
| `unit` | Unit (not counts) | every bin weighs the same | data that are not counts: a mean (ROI Extract on *Mean*), a ratio, a normalised or background-subtracted decay |
| `poisson_data` | Neyman (data) | each bin's variance is the count it recorded | only to reproduce a map made before 2.0.0 |

What they do to a lifetime, on Poisson draws of a 2.4 ns decay in a window of
177 bins (4 000 draws a row; the median, and the scatter of one decay as a
percentage of the lifetime):

| counts in the window | Pearson | likelihood | unit | Neyman |
| --- | --- | --- | --- | --- |
| 15 | 2.50 (40 %) | 2.37 (35 %) | 2.41 (48 %) | 2.53 (48 %) |
| 30 | 2.47 (25 %) | 2.39 (23 %) | 2.42 (33 %) | 2.64 (33 %) |
| 100 | 2.40 (13 %) | 2.38 (12 %) | 2.41 (18 %) | 2.75 (19 %) |
| 1 000 | 2.40 (3.9 %) | 2.40 (3.9 %) | 2.40 (5.4 %) | 2.10 (4.0 %) |
| 10 000 | 2.40 (1.2 %) | 2.40 (1.2 %) | 2.40 (1.8 %) | 2.33 (1.4 %) |

So from a hundred counts Pearson and the likelihood agree; below it the
likelihood is the tightest and nearer than Pearson (it reads 1 % short where
Pearson reads 3–4 % long); unit is as near on a clean decay but a third
noisier; Neyman is off by up to 15 % either way (and by more for the stretched
model: 40 % short at a few hundred counts). On a real file the
differences are larger than on clean draws, because a real decay is not one
clean exponential — TTT01 (512 × 512, most pixels under a hundred counts), the
bare step with each weighting:

| `weighting` | median lifetime | pixels on a bound (NaN) | above 3 windows | time |
| --- | --- | --- | --- | --- |
| `auto` = `poisson_model` | 2.428 ns | 476 | 196 | 1 |
| `poisson_mle` | 2.353 ns | 22 | 21 | 1.8 × |
| `unit` | 1.943 ns | 20 | 18 | 0.5 × |
| `poisson_data` | 2.335 ns | 22 | 22 | 0.5 × |

(`unit` weighs the peak most, so on a real decay it reads what the first bins
hold.) The **stretched model** takes any of the four when one is named; its
`auto` is `unit` — the weights it has in fact always had. On Poisson draws of a
stretched decay (2.0 ns, β 0.7) unit is the least biased at a hundred counts
(2.06 against 2.18 Pearson, 2.11 likelihood), and from three hundred all agree
with Pearson and the likelihood about 10 % tighter; on TTT01 the stretched
map's median lifetime is 1.370 ns with `auto`, 1.532 with `poisson_model`,
1.500 with `poisson_mle`, and 971, 510 and 337 pixels run to a bound. Under
`unit` — so in a stretched map made with `auto` — `chi2` is the mean squared
residual in the data's own units, not a reduced chi-square; under `poisson_mle`
it is the deviance per degree of freedom, and the dialog's readout names which
of the three it shows. A weighting that is not the model's own is named in the
result's note; the step's summary shows any that is named (`w=poisson_mle`).
With global analysis (the lifetimes locked) on image data, `auto`,
`poisson_model` and `unit` solve every pixel on one shared design; `poisson_mle`
and `poisson_data` fit each pixel's amplitudes with its own weights, which is
slower, and the note says so. The dialog's readout follows the box: it is the
fit Apply runs. **Global analysis holds the lifetimes you give** — *phasor
seed* does not apply to it *(0.9.71; until then, where each decay is fitted on
its own — photon data, a per-pixel shift — the seed replaced the held
lifetimes)*, and the note says so.

**Two pictures, two sets of regions, one cursor** *(0.9.69, increment 153c).*
Beside the decay, top right, is the **source's intensity** as the fit reads it
(every pixel's decay summed, for the frame and channel the decay is read at; on
photon data the photons on the decay axis, as the decay counts them — *0.9.128:
the picture counted photons past the axis too*);
bottom right is the **parameter map** — the result you opened, or the last
Calculate. Each picture has its own draw tools and its own region list:

- a region drawn on the intensity picture is a ROI **of the source** and joins
  the *Region (source)* list (Cursor pixel / Whole image / the source's ROIs) —
  it is on the main viewer and in the ROI Manager too;
- a region drawn on the map is a ROI **of the map** and joins the *Region (map)*
  list. It stays with the map: on a Calculate preview it is kept when Apply keeps
  the result, and carried to the next Calculate's map until then.

The region **picked last, in either list**, is the one the decay and the
histogram are of: the decay is the summed decay of its pixels and the histogram
the map's values inside it. The *source* list always keeps its selection — it
is **Apply's scope** (Whole image, or inside the selected source ROI) and what
the preview goes back to; a pick in the map list only takes over the *preview*,
and a click in the source list (on the row already selected, too) takes it back.
A ROI's fit is a **preview** — Apply's map is always fitted per pixel (with the
neighbourhood bin when set); a map ROI never restricts Apply, and never widens
it either: a result fitted inside a source ROI stays so while a map region is
looked at. To **fit a
ROI's own decay as a result**, extract it (ROI Manager ▸ *Extract*, reduction
**sum** — the Manager's and the operation's default since 0.9.70; the fit's
Poisson weights and χ² need counts, and a mean is not
counts: on TTT01 a 3 111-pixel ROI reads 2.29 ns extracted as a sum and 2.35 as
a mean, with a χ² of 0.003) and run Exp Fit on the extracted item (one decay:
one lifetime — the number the dialog's preview of that ROI shows).

Right-click a list (or, with it focused, Ctrl+C / Ctrl+V / Delete) to **copy,
paste or delete** a region. The clipboard is the application's ROI clipboard —
the ROI Manager's — so a region of the map pastes onto the source and the other
way round, or onto any other item from the Manager.

Both pictures show the **main viewer's cursor**, and a click or a drag on
either moves it: the decay (with *Cursor pixel* picked), the scatter's cursor
dot and the main viewer's own traces follow the one pixel.

**Tips.** If a 2-exp fit looks unstable, widen the separation of the initial
guesses or bin the data for more photons. Watch `chi2` and the residual strip:
large values or residuals with structure (not flat noise) flag a poor fit
(wrong model, too few photons, or a window that clips the decay).

**⚠ Lifetimes from this version differ from earlier ones, and the new numbers
are the right ones.** The fit is Poisson-weighted, and the weights used to be
taken from each bin's *observed* count. That biases the lifetime low: a bin that
happened to fluctuate down gets a smaller denominator and therefore more weight,
so the fit is pulled toward the downward noise and reads the decay as faster
than it is. The weights now come from the fitted model instead, which cannot
chase an individual bin's noise. Measured against a known lifetime:

| counts per bin | old (weights from the data) | now (weights from the model) |
|---:|---:|---:|
| 3 | −12.5% | −0.9% |
| 30 | −4.1% | +0.4% |
| 300 | −0.5% | −0.1% |
| 3000 | −0.02% | +0.02% |

Three counts per bin is not an edge case — it is ordinary per-pixel FLIM, and
the reason you fit per pixel at all. If you are comparing against an analysis
run before this version, expect the lifetimes to come out slightly **longer**,
by more the dimmer the pixel. The cost is roughly twice the compute per pixel.

**Photon (SPC) data with a Z axis is also fixed.** A photon carries one frame
counter holding both the frame and the Z plane, and the fit was reading it as a
bare frame — so every result went to the first plane and the rest of the volume
was left reading exactly zero, while the plane that did get written was a blend
of two. Anything fitted from a Z-stack of photon data before this version should
be recomputed. (No loader currently builds photon data with a Z axis, so this is
unlikely to have affected real work — but a zero lifetime is not obviously
wrong, which is why it is called out here.)

**A measured response from an item or a file** *(2.5.0, 0.9.75)*. With `fit_method:
reconvolution`, `irf_source` names the response by where it is — the **uuid** of an item of the
session, an item's **name**, or a **file's path** (read through the loaders when the step runs: a
foil `.sdt`), tried in that order. The source's decay, summed over its pixels, is put on the
data's time axis **by time with the counts kept** (4 096 bins of 3.05 ps onto 256 of 48.8 ps: 16
summed to one; a ratio that is not whole is shared by overlap), and the note says what was taken.
`irf_decay` chooses the decay when the source holds several (a two-detector foil file); the note
says when it held more than one. The result's stored step holds the array that ran (`irf`,
`irf_dt_ns`), so it re-runs when the source is gone; an `irf` array given with an `irf_dt_ns`
that is not the data's bin is put on the data's axis by time. With neither `irf` nor
`irf_source`, **the response the item keeps** is used (picked once in a fitting dialog, saved with
the item, inherited by items made from it — see the RT manual); with none of the three, the
synthetic response, as before (`irf_source: "none"` leaves the kept one out). ExpFit uses one
response for every channel it fits. A tail fit reads no response and is not changed by any of
this.

**The quick phasor (the *Phasor…* button in the Options row; 0.9.92).** A window beside the
dialog that shows where the lifetimes lie before anything is fitted: every pixel of the plane
shown as a point on the phasor plot, against the arc that single exponentials follow (the dashed
arc is the one a decay sampled in bins follows; the landmarks are on it). It has no response
choice of its own — it reads the decay the way the fit as it stands would:

- **A reconvolution fit** (a FIR picked in *Response*, or the synthetic one): the fit's FIR —
  placed and shifted as the fit has it — is divided out, and the sum runs over the whole period
  (the recorded repetition rate, else the span of the decay axis). Change the FIR, its width or
  its shift and the cloud moves with it: a cloud that sits on the arc for one lifetime, or on a
  straight line between two points of it, says the FIR suits the data.
- **A tail fit** (no FIR): the decay is read over the **fit window**, time zero at its start;
  the window is the period. That is the stretch the tail fit reads, so moving the fit window
  moves the cloud. A tail after a broad response reads longer than the lifetime, in the phasor as
  in the tail fit (on the dual-detector recording of 2025-12-15: 4.8 ns by the phase from the
  peak, 3.2 ns with the measured foil divided out; the reconvolution fit gives 3.3 ns).

What it reads off the cloud:

- **The centre**, by its phase and by its modulation. The two agree for one lifetime; the
  modulation's is the longer when there is more than one.
- **The line.** When the cloud is at least twice as long as it is wide, the line through it is
  drawn to where it meets the arc, and the two lifetimes there are given: a mixture of two
  lifetimes lies on the straight line between their two points, so these two **bound the
  lifetimes present** — the starts and the limits to give a two-exponential fit. A round cloud
  (one lifetime, or the same mixture in every pixel) has no line.
- **The region picked** in the dialog (the cursor pixel, a ROI, the whole image), as a ring,
  with its own two lifetimes.
- The diamonds are the form's lifetime starts.

**Use as lifetime starts** writes the line's two lifetimes (the longer as τ1), or for a
one-exponential fit the centre's phase lifetime, into the form's start boxes — as if typed, so
the preview refits. That is the only thing the window changes; the operation does not read it,
and a step, a recipe or a macro is the same with it open or shut. *Least photons in a point*
leaves the dim pixels out of the cloud (the fit's own *Bin* is applied first, as in the fit); it
is a setting of the window, not of the step.

With a FIR the sum is over the whole period, so a recording whose ends are not a decay (a TAC
window shorter than the period) misreads the lifetime — long with the pulse early on the axis,
short with it late. The window says so when it is the case; the fit itself leaves those bins
out, so read the phasor's lifetimes as starts, not as results. For a phasor to keep, with its
own options and maps, use the Phasor analyser.

<!-- examples:begin ExpFit -->
## Worked examples on the template data kit: ExpFit

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f01_flim_biexp.fimas`, item `flim_biexp_nd`** (a bi-exponential FLIM image, the same photons as a dense U16 histogram and as an event table; the tau1 share falls left to right)

```json
{"n_exp":2,"fit_t0_ns":1.3,"fit_t1_ns":12.0,"tau_init_ns":[0.5,3.0],"bin_radius":2}
```

a two-exponential tail fit on 5 x 5 binned decays finds both lifetimes. It returns: the median of the plane `tau1_ns` = 0.6 (within 0.08); the median of the plane `tau2_ns` = 2.8 (within 0.12).

**`f01_flim_biexp.fimas`, item `flim_biexp_spc`** (a bi-exponential FLIM image, the same photons as a dense U16 histogram and as an event table; the tau1 share falls left to right)

```json
{"n_exp":2,"fit_t0_ns":1.3,"fit_t1_ns":12.0,"tau_init_ns":[0.5,3.0],"bin_radius":2}
```

and the same from the event table. It returns: the median of the plane `tau1_ns` = 0.6 (within 0.08); the median of the plane `tau2_ns` = 2.8 (within 0.12).

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{"fit_t0_ns":1.5,"fit_t1_ns":11.5,"offset":true}
```

a tail fit with an offset returns the lifetime; the result carries the map's median as a headline number. It returns: the median of the plane `tau_ns` = 2 (within 0.05); the result's `tau_ns_median` = 2 (within 0.05); the result's `pixels` = 384.

**`f02_flim_mono.fimas`, item `flim_mono_spc`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{"fit_t0_ns":1.5,"fit_t1_ns":11.5,"offset":true}
```

the same photons as an event table give the same fit. It returns: the median of the plane `tau_ns` = 2 (within 0.05).

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{"offset":true}
```

with no fit_t0_ns a tail fit starts at the summed decay's peak (bin 12, 1.17 ns) - not at 0.6 ns, in the rise. It returns: the median of the plane `tau_ns` = 2 (within 0.05).

**`f02_flim_mono.fimas`, item `flim_mono_nd`** (a mono-exponential FLIM image (2.0 ns) with a uniform background, dense and as events)

```json
{"fit_method":"reconvolution","offset":true,"incomplete":true}
```

reconvolution with no irf: a synthetic Gaussian response of 170 ps, centred on the rise and placed by the shift fit (the scene's is 235 ps; incomplete, since the scene's decay wraps round its 12.5 ns period). It returns: the median of the plane `tau_ns` = 2 (within 0.05).

<!-- examples:end ExpFit -->










<!-- parameters:begin ExpFit -->
## Parameter reference: ExpFit 2.7.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `beta_init` | number | `0.8` |  | Initial stretch exponent beta (stretched model; 0<beta<=1) |
| `bg_threshold` | integer | `10` |  | Minimum total counts in the fit window for a pixel to be fitted at all. Below it the pixel gets NaN rather than a fit of noise. |
| `bin_model` | string | `"sampled"` | `sampled`, `integrated` | What the reconvolution model takes a time bin to hold (2.7.0): sampled - the decay's value at the start of each bin, the model until 0.9.94 and the default; integrated - the decay counted over each bin, as a recording counts photons. Moves a short component's amplitude and lifetime (twin 0.60 / 0.40 at 0.2 / 2.5 ns: sampled with the shift fitted reads the short amplitude 0.582 at 0.190 ns, integrated with no shift fit 0.604 at 0.196 ns). A reconvolution fit only; the note says which ran |
| `bin_radius` | integer | `0` |  | Neighbourhood bin radius in pixels: each pixel's decay is summed over the centred (2r+1)x(2r+1) window before fitting (like cursor bin) - no separate Bin step. Output keeps full resolution. ND data, and single-frame SPC (the SPC photon-domain gather spans all frames, so it is skipped for multi-frame SPC). |
| `fit_method` | string | `"tail_fit"` | `tail_fit`, `reconvolution` | tail_fit: fit the decay after the peak, from fit_t0_ns or, left out, from the summed decay's peak (no instrument response needed; a lifetime under about three FIR widths is biased). reconvolution: fit the model convolved with the instrument response - the measured one in irf, or with none given a synthetic one (irf_shape, irf_fwhm_ps) - over the whole window |
| `fit_t0_ns` | number | `null` |  | Fit window start in ns (a bin index on a decay axis with no time step). Absent / null = a tail fit starts at the summed decay's peak, a reconvolution at 0.6 ns (or where a response on the data's grid begins, when earlier) |
| `fit_t1_ns` | number | `10.0` |  | Fit window end in ns (a bin index on a decay axis with no time step) |
| `fix_tau` | boolean | `false` |  | Global analysis (multiexp): hold the lifetimes fixed at tau_init_ns and fit ONLY the per-pixel amplitudes (+ optional offset/FIR shift). No per-pixel optimisation over tau, so the fit is far faster and the amplitude maps are clean. Set tau_init_ns to the shared lifetimes (e.g. from a fit of the bright summed decay). |
| `incomplete` | boolean | `false` |  | Incomplete/periodic decay (high rep-rate): the reconvolution uses circular (periodic) convolution so the wrapped-around tail is modelled |
| `irf` | array of number | none |  | Measured instrument response on the data's time grid (reconvolution only). Left out, reconvolution uses a synthetic response (irf_shape, irf_fwhm_ps) |
| `irf_align` | boolean | `true` |  | Peak-align FIR to data (false = FIR already on the data's time grid: its bin b is the data's bin b) |
| `irf_decay` | integer | `0` |  | Which decay of the source is the response when it holds several (counted from 0, in block / channel order) |
| `irf_dt_ns` | number | `0` |  | The bin width the irf array is on, when it is not the data's: it is then put on the data's time axis by time. 0 = on the data's bins. Written by the operation when it took the response from a source |
| `irf_from` | string | `""` |  | Written by the operation, not read as a setting: where the response that ran came from. A stored step whose irf_from begins 'kept with the item' follows its item's kept response when it is run again |
| `irf_fwhm_ps` | number | `170` |  | The synthetic response's full width at half maximum in ps (reconvolution with no measured irf) |
| `irf_shape` | string | `"gaussian"` | `gaussian`, `lorentzian` | The synthetic response's shape, when reconvolution has no measured irf: laid on the data's grid where the summed decay's rise is half way to its peak, then shifted as a measured one (irf_shift_mode) |
| `irf_shift` | number | `0.0` |  | FIR time shift in ns (compensates for day-to-day FIR timing drift). In off mode applied as given; in global/per_pixel mode the fit start guess. |
| `irf_shift_mode` | string | `"global"` | `off`, `global`, `per_pixel` | FIR time-shift: off = use irf_shift as given; global = fit ONE shift on the bright summed decay (shared by all pixels); per_pixel = fit a shift per pixel (multi-exp + FIR only), adding an 'irf_shift_ns' output map |
| `irf_source` | string | `""` |  | A measured response by its SOURCE (reconvolution only): the uuid of an item of the session, an item's name, or a file's path (read through the loaders), tried in that order; put on the data's time axis by time, counts kept. With neither irf nor irf_source, the response the item keeps (set in the dialog) is used, else the synthetic one |
| `max_iter` | integer | `500` |  | Max optimizer iterations |
| `model` | string | `"multiexp"` | `multiexp`, `stretched` | Decay model: discrete sum of exponentials, or a single stretched (Kohlrausch) exponential A*exp(-(t/tau)^beta) |
| `n_exp` | integer | `1` | `1`, `2`, `3` | Number of exponential components (multiexp model) |
| `offset` | boolean | `false` |  | Fit a constant baseline Z (dark counts / scatter / incomplete-decay background); adds an 'offset' output |
| `phasor_seed` | boolean | `false` |  | Seed each pixel's LM initial lifetimes from its own phasor (phase) lifetime instead of the fixed tau_init_ns — a model-free per-pixel start that speeds convergence and avoids the tau->0 trap. Multiexp only; not with fix_tau. |
| `shift_range_ns` | number | `0.0` |  | FIR time-shift fit half-width in ns (bounds the fitted shift to init +/- this, global and per-pixel modes). 0 = default search range. |
| `tail_threshold` | number | `0` |  | Minimum mean counts per bin in the TAIL of the decay - the last tenth of the fit window - for a pixel to be fitted (the decay as fitted: with bin_radius, the neighbourhood's). 0 (default) = no gate. 2 is the least that fits reasonably, 5 and more is good. Below it the pixel gets NaN and the note counts it. |
| `tau_init_ns` | array of number | none |  | Initial lifetime guesses in ns (padded to n_exp with a decreasing spread) |
| `tau_max_ns` | array of number | none |  | Per-component upper bound on the fitted lifetime in ns (padded to n_exp; 0 = wide default). A lifetime that ends on the bound is NaN, not the bound |
| `tau_min_ns` | array of number | none |  | Per-component lower bound on the fitted lifetime in ns (padded to n_exp; 0 = wide default). Keeps a component off tau->0 (which reconvolved with the FIR just reproduces the FIR/prompt peak). A lifetime that ends on the bound is NaN, not the bound |
| `want_se` | boolean | `false` |  | Output per-lifetime standard-error maps (tau_se_ns / tau1_se_ns..., inserted before chi2) from the fit's parameter covariance — sqrt(diag((JtWJ)^-1)*chi2_red) at the solution. Multiexp only; one extra Jacobian solve per pixel; 0 where the lifetime was held fixed (fix_tau), NaN where not estimable. |
| `weighting` | string | `"auto"` | `auto`, `poisson_model`, `poisson_mle`, `unit`, `poisson_data` | What each decay's fit weighs its bins by. auto (default): poisson_model for the multi-exponential model, unit for the stretched one - the fit each has had in every version. The three poisson options take the data as photon counts. poisson_model: Pearson - the variance from the fitted model, one re-weighted pass. poisson_mle: the Poisson likelihood, started from the Pearson fit - the tightest on a weak decay (tens of counts), less biased there than the other Poisson weightings, and far fewer lifetimes run to a bound; about 1.8 x the time (2.5 x for the stretched model). unit: equal weights, for data that are not counts (a mean, a ratio, a normalised or background-subtracted decay). poisson_data: Neyman - the variance from each bin's own count; biased by up to 15 % for the exponential models (long at tens of counts, short at hundreds to thousands) and more for the stretched one, and there to reproduce a map made before ExpFit 2.0.0 |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end ExpFit -->

<!-- speed:begin ExpFit -->
## Speed and threads

**Uses every compute thread** — every pixel's fit is its own, and the pixels are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: one exponential + offset on a 128 × 128 FLIM image of 256 bins: 1.13 s on one thread, 0.25 s on 14 (4.6×); two exponentials, bin radius 2: 1.10 s, 0.22 s (5.1×). On a workstation with 16 cores (32 hardware threads): 1.05 s on one thread, 0.090 s on 32 (11.6×); two exponentials 1.06 s, 0.091 s (11.6×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end ExpFit -->

**A missing sample** is left out of the summed decay that aligns the response, fits its shift and weights the global fit *(2.0.4)*, and of `bin_radius`'s pool. A pixel whose decay holds a missing bin is not fitted — its parameters are missing (until 2.0.4 the fit wrote its starting lifetime there).

## Design & implementation

### The integrated kernel at any lifetime; the quick phasor under *Counted* (2.7.1, 0.9.96, increment 155h)

From the independent review of 155g and 155e (2026-11-17).

The integrated kernel (`Reconvolver`, shared with RT) lost its digits when a
lifetime went far under a bin — 2·10⁻⁷ of the peak at dt/τ 24, 9 % at 38, a
column of zeros at 49, NaN where e^(−dt/τ) underflows — and a free
two-exponential fit of a decay with scatter went there (τ₁ 0.00136 ns,
dt/τ 36; a lifetime held at 0.001 ns gave A₁ 0 and χ² 13.4). The column is
now formed without the cancellation (RT's manual, 155h, has the form): exact
to 10⁻¹⁶ of the peak from dt/τ 10⁻⁴ to 488, finite beyond. A fit whose
lifetimes stay above a twentieth of a bin repeats to the last printed digit.

The note's "the FIR shift is not fitted … a measured FIR that sits off the
data's clock stays where it was given" was said of a synthetic response too,
which is centred on the data; it is said of a measured one only.

**The quick phasor** inverts the sampled model (`expfit_phasor.h`,
`sampled_tau`), as RT's closed form does. It was handed the fit's shift as
it is; under *Counted over the bin* that shift is where a counted recording
has the response, half a bin early for a sampled inversion — a phase lifetime
of 3.389 ns for 3.3 on a counted twin at shift 0, 3.295 at half a bin. The
dialog hands the window `fit::closed_form_shift_bins(shift, model)`: the
fit's shift under *Sampled*, half a bin more under *Counted*. Under *Sampled*
with the shift fitted nothing changes (the sampled scan's shift already
carries the half bin); with the shift off under *Sampled* the window reads as
the fit does, half a bin long — fit the shift.

Not done — phase B rows from the review of 155e: no caution when the decay
axis is shorter than the period (205 of 256 bins: 3.61 by phase, 2.72 by
modulation for 3.3); a single lifetime of 1 ns or less is never given the
"one lifetime" verdict (photon noise alone gives 2.3–6.9 : 1); the summary
says "bin-integrated" for a tail fit, where the choice reaches nothing.

Tests: `test_fit_reconv` `BinModel.TheIntegratedKernelHoldsAtAnyLifetime`;
the version pin.

*(2.7.1, 0.9.96 (increment 155h, 2026-11-17): the integrated kernel without its cancellation; a note said of a measured FIR only; the quick phasor takes the FIR half a bin later under *Counted over the bin*.)*

### The model in a bin: sampled or counted (2.7.0, 0.9.95, increment 155g)

Kai, 2026-11-16, shown the measurements of the bin-integrating model: *"could
we have the option of both A and B to let the user chose?"* — and then: the
name and words are fine; with the integrated model and a measured FIR the
shift fit is *offered, off by default* (which touches RT's box; Exp Fit's
`irf_shift_mode` keeps its own default, `global`).

`bin_model`: `"sampled"` (the default — no stored step, recipe or macro
moves) or `"integrated"`. It is implemented once, in
`fimas::fit::Reconvolver` (`BinModel`, a constructor argument): for one
exponential, x = dt/τ, r = e^(−x), a recording's kernel is w(0) = (x − 1 +
e^(−x))/x² in the response's own bin and c·r^m after it, c = 2(cosh x − 1)/x²,
so `integrated = c · sampled + (w(0) − c) · response`, one pass after the
existing recurrence, with its τ-derivative by the product rule (checked
against finite differences). `FitConfig::bin_model` carries it to every
reconvolver the engine builds and to the global shift scan; the dialog's live
fit takes it the same way.

Measured before it was staged (Kai's rule). **The twin** — amplitudes 0.60 /
0.40 a pulse at 0.200 / 2.500 ns, a 170 ps Gaussian response counted into the
bins, 12.5 ns period, 256 bins, 2 × 10⁵ counts a pixel, the whole axis
fitted, `incomplete`; noise-free | Poisson:

| model | FIR shift | short amplitude (fraction) | τ₁ ns | τ₂ ns | χ² |
|---|---|---|---|---|---|
| sampled | not fitted | 0.499 \| 0.499 | 0.283 \| 0.283 | 2.518 \| 2.518 | 1.39 \| 2.37 |
| sampled | fitted (the default) | 0.582 \| 0.582 | 0.190 \| 0.191 | 2.497 \| 2.498 | 0.024 \| 0.98 |
| integrated | not fitted | 0.604 \| 0.605 | 0.196 \| 0.196 | 2.499 \| 2.499 | 0.031 \| 0.99 |
| integrated | fitted | 0.609 \| 0.609 | 0.192 \| 0.193 | 2.497 \| 2.498 | 0.029 \| 0.99 |

With a shorter or a weaker short component the shift and the short lifetime
trade under the integrated model too (0.1 ns: 0.602 at 0.095 with no shift
fit, 0.663 at 0.076 with it; an amplitude of 0.20: 0.200 at 0.165 against
0.297 at 0.111): on a response that is on the data's clock the integrated
model is right *without* the shift fit. **Kai's file** (`cell1_-075um.sdt`,
the parallel block, 8 × 8, the foil's first decay, `incomplete`, 0.7–10.5 ns,
two exponentials, the shift fitted; medians): sampled — A₁ 409.7 (0.340) at
0.165 ns, A₂ 796.7 at 3.145 ns, χ² 2.210; integrated — A₁ 507.0 (0.387) at
0.156 ns, A₂ 802.6 at 3.145 ns, χ² 2.204. Only the short component moves.

The note of a reconvolution fit says which model ran ("… samples each decay
at the start of a bin (bin_model sampled)" / "… counts each decay over its bin
(bin_model integrated)") and, with the integrated one and `irf_shift_mode:
off`, that the shift is not fitted. That sentence is new in every
reconvolution result's note; no plane of a stored step moves. A tail fit has
no response to spread: the parameter moves nothing there and its note says
nothing of it.

Tests: `test_fit_reconv` `BinModel.*` (the default bit for bit; the
integrated kernel against a fine-grid binned truth, amplitude 1 and a misfit
under 2 % of the peak where the sampled one's is over 8 %; the derivative;
`apply` on a sampled column), `test_expfit`
`ExpFit155g.TheIntegratedModelReadsAShortComponentAndTheDefaultIsAsItWas`.

Not done: Exp Fit's periodic model wraps over the fit window's length, not
the period (a twin of 1.0 / 2.5 ns fitted over 0.5–12.0 ns of 12.5 reads
0.877 / 2.313) — found while the twin was made, a phase B row; the stretched
model takes the same `Reconvolver` through `apply` and was not measured.

*(2.7.0, 0.9.95 (increment 155g, 2026-11-16): `bin_model` — sampled (default) or integrated, in `Reconvolver`; the dialog's "Model in a bin" box; the note says which ran.)*

*(2.6.0, 0.9.79 (increment 154h, 2026-11-12; Kai's rulings on 154f and the two asked before building): `tail_threshold` — the tail minimum as a parameter beside `bg_threshold`, a gate only when set (0, the default, moves no map); the strip leads with the tail and the binning its minimum asks for. 0.9.78 (increment 154g, 2026-11-12; the dialog — ExpFit stays 2.5.0; Kai's ruling on 154f): a response once set is the session's default — the dialog on an item that keeps none comes up as a reconvolution with the last pick or the response the last Apply ran on; the row goes on to the next item whatever it holds; *none* (a tail fit) clears it. 0.9.77 (increment 154f, 2026-11-12; the dialog — ExpFit stays 2.5.0; Kai's rulings on 154e): the Fitted parameters line's tail count carries the word of Kai's rule, and a Poisson entry gives the lifetime "at best" and the binning that reaches ±2 %, both for one fitted pixel (`math/fit/poisson_limit.h`, `test_poisson_limit`); Apply writes the row's response on an item that keeps none; a foil file named para / perp comes up on its brightest decay. 0.9.76 (increment 154e, 2026-11-11; the dialog — ExpFit stays 2.5.0): the response picked by its source in the FIR row's list (a decay item of the tree, a file, a text column) and written on the data item; the preview's step resolves the response as the operation does; the Fitted parameters line names its statistic by the weighting and gives the counts in the fit window and its last tenth — the design is in the RT manual, "The dialogs' response rows". Earlier: rough-built 2026-06-05; tau_mean 2026-06-08; backend migration + fine pass — v1.3.0 2026-06-17; want_se lifetime SEs — v1.13.0 2026-08-22; v2.0.4 (149b2): a missing sample left out of the summed decay and bin_radius's pool; a decay with a missing bin not fitted (the seed was written); v2.1.0 (153, the A.2 pass): the window in bins on an axis with no step, the console-only messages in the note, the output's calibration synced; the dialog base saves the curve on Calculate then Apply; v2.2.0 (153b, Kai's ruling): a tail fit with no start from the summed decay's peak, a synthetic response for reconvolution with no irf, a lifetime on its bound NaN, irf_align off on the data's grid; 0.9.69 (153c, the dialog only): the source's intensity picture, the map's own regions, one cursor; v2.3.0 (153d, Kai's rulings of 2026-11-10): the fit of one decay is `ops/expfit_engine.h`, run by the dialog's preview on the parameters Apply sends (the map's values unchanged); the pixels with a lifetime above 3 × the fit window counted in the note; the dialog's minimum height follows the screen (1 339 px → what the room leaves, 950 at the floors), the lifetime rows not in use hidden whole; v2.4.0 (153e, Kai's rulings of 2026-11-10: "make it a parameter", "keep stretched maps"): `weighting` — `auto` (the default: Pearson for the exponential models, unit for the stretched one, as every version), `poisson_model`, `poisson_mle`, `unit`, `poisson_data`; the stretched fit, which told only Neyman from the rest, takes each of them; no map of a step without `weighting` moves — but one: global analysis no longer takes a phasor seed for the lifetimes it holds; v2.5.0 (154d): `irf_source` — the response by its source (an item of the tree by uuid or name, or a file) on the data's time axis, counts kept; `irf_decay`, `irf_dt_ns`; the response kept with the item; the stored step holds the array that ran (the helper is `ops/irf_source.h`: the RT manual's design section); v2.6.1 — FIR (finite instrument response) for IRF in every word a user reads, the parameter names unchanged, no number moves (increment 155d5, 0.9.91, 2026-11-16); 0.9.92 (increment 155e, 2026-11-16; Kai, 2026-11-14: "a quick phasor subtool in expfit so that the end user can have a sense of the lifetime boundary and estimate for fitting"): the dialog's quick phasor - a display tool, the operation and its version unchanged; 0.9.99 (increment 157, 2026-11-17; the dialog only): the two pictures' code is the dialog base's (`op_dialog_pictures.cpp`), for every analyser dialog to take — NTC's first; the ROI Manager's selection as it is when the dialog opens is not followed, the first one made after is; a draw tool put down no longer picks a ROI pasted later; 0.9.107 (160c, the review of 160b; the operation unchanged): after *Apply — new* on a re-opened result the dialog is on the new result (`inspect_new_result` → `set_target`), so *Apply — update tree* re-tunes that one and makes no further item — until then the dialog was left on neither result, the button read "Apply — update tree" and made another new item, and in 0.9.106 the Neighbourhood bin box stopped following the viewer's cursor bin; it stays on the inspected result when the run does not start, is cancelled or fails; 0.9.108 (160d, the review of 160c; the operation unchanged): after *Apply — new* the form is known to be the new result's settings, so *Apply — update tree* no longer asks "Overwrite a stored result?" about a result the form made a moment before (it did whenever the dialog had been opened on a result whose settings could not be restored - one made by a bare step in a batch, say - and Enter then made a further item each time); a run in flight lands where it was started - another result of this operation activated in the viewer meanwhile is no longer replaced by the run's maps, and a Calculate's preview of an item the dialog has left is dropped; 0.9.109 (160e, the review of 160d; the operation unchanged): re-opened on a result, another FLIM item clicked in the tree takes the dialog to that item in compute mode - the result is left as it is and Apply makes a new fit for the new item. Until then the dialog stayed on the first result with the new item as its source, and *Apply — update tree* wrote the new item's fit into the first result, with no question - the form held the first result's restored settings, so nothing asked; every version to 0.9.108); 0.9.110 (160f, the review of 160e; the operation unchanged): another Exp Fit result clicked in the tree or picked in the Data list is restored from its own step with the form filled from the bare step first - a setting the step leaves out (an `offset`) is the operation's default; until then it kept the previous result's, and *Apply — update tree* wrote it into this result with no question, and on a result of `{}` the fit window was [0, 0] - and a result of `{}` re-opens restored; the header, the banner and the restored flag follow what the dialog is pointed at (when it left a result they kept naming it)*

**The quick phasor (0.9.92, increment 155e).** Kai's rule for a phasor that is a subtool of another analyser
(2026-11-14): it has no response choice of its own; the FIR selected for the fit is the one used. So the window is
fed from the dialog's `PreviewStep` — the step Apply would run, prepared once per parameter set (153d) — and reads:

- with a response: the step's raw response (`FitConfig::irf`) whole, placed where the fit places it
  (`fit_response_first_bin`: the fit's own copy is cut to its window and, peak-aligned, turned round inside it, so a
  window started at the decay's peak carries the response's rise at its end — the phasor needs it in one piece) and
  moved by the step's shift (`Shared::irf_shift`); the decay summed over the whole period (`phasor_window`: the
  repetition rate, else the axis) and divided by the response's own phasor;
- with none (a tail fit): the fit window `[t0_bin, t0_bin + n_fit)` as the stretch AND the period, time zero at its
  start. A truncated exponential summed over a window that is the period lands exactly on the sampled arc, wherever
  the window starts. (First built from the summed decay's peak to its end, the Phasor analyser's Peak; the fit's own
  window is what "as the fit reads it" means, and it lets the user leave out an end that is not a decay.)

The arithmetic is core's, headless and tested (`core/include/fimas/ops/expfit_phasor.h`; `ExpFitQuickPhasor.*` in
`test_expfit`): `quick_phasor_frame` (how a decay is read), `quick_phasor_sums` (each pixel's sums at the plane,
frame and channel shown — an image through its decay spans, a photon table photon by photon, never a decay cube),
`quick_phasor_cloud` (the fit's neighbourhood bin as running box sums of the sums; the least count),
`phasor_line` (the count-weighted centre and principal axis, closed form; "directed" when the spread along is more
than twice the spread across), `locus_crossings` (where the line meets `sampled_locus`: a sign change on a
logarithmic sweep of the lifetime, then bisection; at most two, the arc being convex), `phasor_point_lifetimes` (the
sampled inversions). Plain sums over the bins, so a sampled exponential is on the arc exactly: on a noise-free
mixture of 0.6 and 3.2 ns the line returns both to 1e-6, with a response and without; with 2 000 photons a pixel
within 10 % and 5 %.

The window (`expfit_phasor_tool.h/.cpp`) recomputes the sums only when the item's array, the plane or the way a
decay is read changes; a bin or least-count tick reuses them. It follows every preview pass of the dialog and is
hidden with it. `PhasorView` gained the line and the ring (`set_mix_line`, `set_picked_point`), drawn over the cloud.

Measured in the dialog cell (`d155e`, offscreen, 32 checks): the twin (0.6 and 3.2 ns, 5 000 photons a pixel,
170 ps response) — tail fit 0.601 / 3.19 ns, the synthetic FIR 0.599 / 3.20 ns, a measured FIR recorded 40 bins off
and peak-aligned by the fit 0.602 / 3.20 ns; Kai's `cell1_-075um` (Bin 8 × 8, channel 0) — tail fit 4.83 ns by the
phase and 4.32 by the modulation, the synthetic 170 ps FIR 3.84 / 4.16, the measured foil 3.22 / 3.27 (RT's fit with
the two foils: 3.31): the foil's response has a slow tail (46 % of it lies more than 12 bins after its peak), which a
Gaussian does not have.

Not built: bounds from the cloud written into the form (the two lifetimes are shown; only the starts are handed
over); a cloud over a ROI only; harmonics above the first.

**The tail minimum (2.6.0, increment 154h).** Kai, 2026-11-12: *"the main photon criterion is the tail end; the
total isn't as useful. The tail end should average a minimum of 2-5 photons per t-bin; make this a parameter
alongside the existing photon count criteria"* — and, asked before building, that it **gates only when set**.
`tail_threshold` (number, default 0) is `FitConfig::tail_threshold`; `fit_decay` reads the mean count per bin over
the last tenth of the window it is about to fit (`math/fit/poisson_limit.h`, `tail_mean_per_bin` — the bins
`window_counts` calls the tail) right after the photon threshold, and a decay under the minimum is
`Verdict::BelowTail`: NaN, counted (`PinCount::tail`), the note *"N pixels not fitted: the tail of the decay (the
last tenth of the fit window, K bins) held under … counts a bin on average (tail_threshold)"*. It is the decay as
fitted — `bin_radius` pools it first — on n-D and photon data alike, under every model and in global analysis
(one routine: the dialog's preview runs it, so a cursor pixel under the minimum reads *not fitted* where the map
has NaN). 0, absent or not a number is no gate. Measured (`h/c154h/door.cpp`, `cell1_-075um.sdt`, both blocks
appended, Bin 8 × 8 and 4 × 4): a tail fit's and a reconvolution's maps are 2.5.0's byte for byte, and
`tail_threshold: 0` is the step without it to the bit; on one unbinned block with 2, 155 770 of 262 144 pixels
are left out — the harness's own count of the tails — and 106 374 fitted. The strip
(`fit_counts_readout.cpp`) leads with the tail and gives the binning the minimum asks for by `binning_for_tail`
(no slack: a gate forgives nothing); the Poisson entry is second. Test:
`ExpFit154h.TheTailMinimumGatesOnlyWhenSetAndTheNoteCountsThePixelsLeftOut` (no value and 0: the bare map to the
bit; a value: exactly the pixels whose tail is under it, every other cell untouched, the engine's verdict, the
note's count, fewer with a bin radius, a minimum nothing reaches).

**The window's start, the synthetic response and the bounds (2.2.0, increment
153b).** The 153 viewer cell found the default window biased on real data:
TTT01's summed decay is zero to bin 13, rises over bins 24–28 and peaks at bin
28 (1.368 ns), so the default 0.6 ns (bin 12) put the rise in a tail fit and
the per-pixel median read 3.705 ns (2.428 from the peak), and 79 of 203 090
pixels ran to 943.016 ns — a hundred times the window, the fit's upper bound. Kai ruled the peak as the start and a synthetic response for
reconvolution. *The window* is one function, `expfit_window`
(`math/fit/fit_window.h`), for the operation and the dialog: a start not given
is the summed decay's peak in a tail fit — the whole item, not the ROI, summed
per detector channel (`channel_summed_decays`) and the LATEST channel's peak
taken (`decay_start_peak`), so that no channel is fitted from its rise (the
review: a channel 0.5 ns late read 3.8 ns for 2.5 from the pooled peak; the note
lists the channels' peaks when they differ, and says that a reconvolution's
response is shared by the channels) — else 0.6 ns; an end not given is 10 ns,
or the axis end when that is not past a start from the peak; a given start
before the peak is kept and warned in the note. A reconvolution's start not
given is 0.6 ns, or the first bin of a response on the data's grid (unaligned or
synthetic: its first bin at 5 % of its peak, `response_start_bin`) when that is
earlier — found acting on the review: a decay peaking at 0 ns had none of its
synthetic response in the default window. A Gaussian of 170 ps reaches 5 % about
0.18 ns before its centre, a Lorentzian of 170 ps 0.37 ns, so on TTT01 and the
kit's scene the default stays 0.6 ns (at 1 % the Lorentzian's window began 0.85
ns early and TTT01 read 2.04 ns, χ² 1.78, against 2.237, 1.49). `decay_peak_bin` takes the
maximum of the decay smoothed over 3 bins, then the highest raw bin within one
of it: the peak of a 2.5 ns decay in 50 ps bins is flat beside the noise of a
sparse item (measured over 300 seeds: off by 2.9 bins on average at 20 counts
in the peak, 1.6 at 100, 0.8 at 1000 — raw, 3.6, 1.9, 0.8); a start a few bins
past the peak costs a tail fit photons, not accuracy, and the rise's half
crossing that centres the synthetic response is off by 1.8 bins at 20 counts and
0.3 at 100. *The synthetic
response* is `synthetic_irf` (`math/fit/irf_model.h`: `gaussian_irf` at σ =
FWHM/2.3548, or `lorentzian_irf` at γ = FWHM/2, sampled at the bins' lower
edges, unit sum) on the whole axis, centred at `decay_rise_half_bin` — the
fractional bin where the rise crosses half way from its floor to the peak. It
is not peak-aligned (that would seat it on the peak, ~2σ late: centred at the
peak with the shift fit off, the kit's mono scene read 1.26 ns; at the rise's
half maximum, 2.04). *A lifetime on a bound*: `fit_exp_into` marks a lifetime
within 1 % of an edge of its box (`exp_tau_box`, `on_bound` — RT's kPinTol
rule) in `ExpFitResult::pinned`; the dominant component (most photons) on
a bound voids the pixel, a minor one its own amplitude, lifetime and SE and the
mean lifetime; the stretched model's τ is checked the same way (β = 1 is the
plain exponential, an answer). *The unaligned FIR*: `align_irf` with
`irf_align` false took `irf[i]` for window bin i — the FIR's bin 0 at the
window's first bin — while the dialog drew it on the data's grid; it takes
`irf[t0_bin + i]` now, and the dialog's preview the same. A response read on
the data's grid (unaligned, or the synthetic one) with nothing in the window is
refused with the reason — every pixel came back NaN with an empty note — and
one with less than half of itself in the window is warned (a synthetic
Lorentzian from 2.0 ns on a decay whose response is at 1.0 ns read 0.112 ns).
*Bounds:* the 1 % is of the edge, or of the box's width when narrower (a box of
2.48–2.52 had no interior, and every pixel was NaN); the dominant component is
the one with the most photons, A × τ (by amplitude, a floor component soaking
up scatter in the peak bin voided pixels whose lifetime was right).

**Many threads (0.9.6, increment 107b).** A pixel's fit asked the program's
memory manager for working space 393 times (one exponential; 295 with two and a
bin radius), and every thread asks the same manager — on Windows one lock for
the whole program — so on the 16-core workstation the fit on 16 threads burnt
2.3 times the CPU it needed. The fit now keeps its working space per thread
from one pixel to the next and asks for none; the values are the same to the
last digit. Measured in the sandbox, two threads sharing one heap (as on
Windows): 4.23 → 0.69 s for a 128 × 128 image (the old code was slower on two
threads than on one); on one thread 1.2–1.4 times faster.

**Purpose.** Per-pixel exponential lifetime fitting of TCSPC decays — the
explicit-lifetime counterpart to Phasor. 1-, 2- or 3-exponential models or one
stretched exponential, tail fit or FIR reconvolution.

**Inputs / outputs.** Input: any TCSPC item (ND or SPC). Output: `RESULT_ND`,
TCSPC axis replaced by a PARAMETER axis — 1-exp `["A","tau_ns","chi2"]`, n-exp
(2 or 3) `["A1","tau1_ns",…,"An","taun_ns","tau_mean_ns","chi2"]` (components
sorted short→long; `tau_mean` = amplitude-weighted). An `"offset"` slot is
inserted before `chi2` when the offset term is fitted. **`want_se` (v1.13.0,
opt-in)** inserts per-lifetime standard-error slots (`tau_se_ns` for 1-exp,
`tau1_se_ns`…`taun_se_ns` for n-exp) just before `chi2` —
√(diag((JᵀWJ)⁻¹)·χ²_red) from the VARPRO nonlinear-parameter covariance at the
solution (`LMOptions.want_se` → `FitStatus.se` → `ExpFitResult.tau_se`); 0 where
the lifetime was held (`fix_tau` / global analysis), NaN where not estimable.
Multiexp only (a stretched β/τ SE is a future backend item); costs one extra
Jacobian + solve per pixel, so it is off by default. Below-threshold pixels
(total counts in the fit window `< bg_threshold`; with `tail_threshold` set, a tail under it) are all-NaN. `chi2` is the
**reduced** χ² (per degree of freedom). The names come from a single
`expfit_param_names(model, n_exp, with_offset, per_pixel_shift, want_se)` helper
that `fit_pixel`'s packing (`pack_multiexp`) mirrors.

**Algorithm (shared `core/math/fit` backend).** Both component counts and both
fit methods run through one engine — `fit_exp()` on `ExpModel` (a `VarproModel`):
- *VARPRO:* for any trial lifetime set `(τ_j)` the amplitudes `A_j` are the
  closed-form **non-negative** weighted least-squares solution, so the optimiser
  only searches the nonlinear `(τ_j)`. **Poisson weighting from the model**
  (2.0.0): a first pass weighted `w_i = 1/√max(1,y_i)` only to get a model, then
  one refit weighted `w_i = 1/√max(0.01,μ_i)` from that model (`PoissonModel`).
- *Nonlinear search:* bounded **Levenberg-Marquardt** (`core/math/fit/lm`),
  replacing the old 1-exp log-linear / 2-exp Nelder-Mead code with one method
  for `n_exp ∈ {1,2,3}`. Components are returned **sorted ascending by lifetime**.
- *Reconvolution:* model `FIR ⊛ Σ A_j e^{−t/τ_j}` via the `Reconvolver`
  (`core/math/fit/reconvolution`: the FIR spectrum precomputed once with FFTW
  r2c/c2r, optional sub-bin phase shift; each exponential column is then
  reconvolved by an O(n) recurrence, `apply_exp`, with no FFT per pixel; the
  stretched model's column by one FFT `apply()`). The FIR is optionally peak-aligned to the
  summed-decay peak in the window (`irf_align`, mirrors MATLAB
  `circshift(FIR, maxdata−maxFIR)`).

**Data paths.** *ND:* per-pixel decay read via `inner_at`; optional
`bin_radius` neighbourhood summing via the streaming `RowBoxBinner` (one row
of window-summed decays per worker). *SPC
(event-native):* each pixel's decay is gathered straight from the CSR pixel
index (`decay_at_pixel` / `decay_in_neighbourhood`) right before its fit, so peak
memory is **one O(n_t) histogram** — never the dense `x·y·t·frame` grid (the
non-densification rule). A lazy `TransformedEventTable` (post reversible SPC
edit) is materialised once via `assign_columns` + `build_pixel_index`.

**MATLAB delta (`op_ExpFit.m` + `chi2expfunc.m`).** Tail fit and reconvolution
both matched; MATLAB's FFT convolution (`ifft(fft_FIR.*fft(X))`) is now matched
in kind by the FFT `Reconvolver`. We report **reduced χ²** rather than MATLAB's
raw SSE, and **do not** carry MATLAB's per-pixel warm-start (`parameter =
estimates`) — it biases and defeats parallel batch fitting; per-pixel
phasor seeding (`phasor_seed`, opt-in) is the replacement. `n_exp` is capped at
1–3 (MATLAB's `tau_vec` allowed arbitrary `n`).

**Fine pass (v1.3.0, 2026-06-17).** Backend already migrated (VARPRO+LM+FFT);
this pass hardened it:
1. ***`max_iter` was read but ignored*** — the optimiser silently used the
   `LMOptions` default (200). Now threaded through `fit_exp(…, LMOptions)` into
   LM. (`fit_exp` gained a trailing defaulted `LMOptions`, non-breaking for RT /
   GaussFit / tests.)
2. ***SPC path de-densified*** — previously allocated one dense
   `nf·ny·nx·n_t` float grid (the exact explosion the event-data rule forbids;
   OOM on real FLIM). Rewritten event-native via the pixel-index samplers; adds
   **SPC `bin_radius`** (single-frame only — the photon neighbourhood gather
   spans frames, so multi-frame binning is skipped with a warning).
3. Batch contract: `describe_params` now surfaces `bin±r`, non-default `it=N`,
   and `+FIR(no-align)`; `bin_radius` schema note covers the SPC case.

**Earlier fine pass (2026-06-08).** Added the **amplitude-weighted mean
lifetime** `tau_mean_ns = (A1·τ1 + A2·τ2)/(A1+A2)` to the 2-exp output (the
single most-reported FLIM number), written by a shared `pack_2exp()` helper so
the tail and reconvolution paths never drift. Fixed alongside the migration: an
ND fit-window offset bug (`fit_t0` ignored on ND data) and `tau_init_ns` integer
truncation (now `param_double_array`).

**Parameters.** `n_exp` (1/2/3), `fit_t0_ns`, `fit_t1_ns`, `tau_init_ns` (array),
`bg_threshold` (total counts in window), `max_iter` (now honoured),
`fit_method` (`tail_fit`|`reconvolution`), `irf` (array on the dt grid;
reconvolution only), `irf_shape` / `irf_fwhm_ps` (the synthetic response when
reconvolution has no `irf`; 2.2.0), `irf_align` (default true = MATLAB-style peak alignment for
FIRs recorded with arbitrary offset; set false when the FIR is on the data's own
time grid — the convolved data peaks *after* the FIR, so peak alignment then
seats the kernel late and biases τ low), `bin_radius` (per-pixel neighbourhood
sum; ND + single-frame SPC).

**Edge cases.** A decay axis with no time step → one bin is the time unit (every lifetime in bins); a given `fit_t0_ns` / `fit_t1_ns` is read as a bin — the dialog records its slab that way, so its step is the bare step there —, a start not given is the summed decay's peak in a tail fit (2.2.0; bin 0 before) and an end not given the axis end (the defaults 0.6–10 would name bins 0–10); the note says which, and warns when the window is a few bins — a step written in ns for a calibrated item (the examples above) replayed on an uncalibrated one fits bins 1–12 (2.1.0; until then the window was always the whole axis there, a given one silently ignored, and the warning a console line). The operation and the dialog read the step from the same place: the decay axis's descriptor, then `datainfo`.
`reconvolution` with no/empty `irf` → the synthetic response (2.2.0; a tail fit
until then), and on an axis with no time step, or a decay with no counts, a tail
fit — the note says which; an unknown `irf_shape` or an `irf_fwhm_ps` not above 0
gives no result and says why; an `irf` given with `fit_method: tail_fit` is not
used, and the note says that too (the method is taken from `fit_method`, never
from the presence of an `irf`). A window from the peak that leaves too few bins
to fit is said in the note. A response on the data's grid (`irf_align` off, or
the synthetic one) with nothing in the window gives no result and says why; one
mostly before the window is warned. Channels whose decays peak apart are listed
in the note.
Amplitudes clamped ≥ 0 (VARPRO non-negative active set). ROI restriction skips
the (expensive) fit outside the mask. Single pixel / single frame and all-zero
decays handled (the latter fall below threshold → NaN).

> **Algorithm roadmap.** Of the `core/math/fit` items once listed here (tracked
> in `docs/FIMAS_Fitting_Design.md`), lifetime **standard errors** (`want_se`),
> a **fitted FIR time shift** (`irf_shift_mode`), **global analysis**
> (`fix_tau`), **stretched-exp / 3-exp** models and per-pixel **phasor seeding**
> (`phasor_seed`) are in. Still open for ExpFit: a selectable **Poisson-MLE
> deviance** objective (the backend has `Weight::PoissonMLE`; ExpFit's per-pixel
> fit uses model-derived Poisson weights, and `fix_tau` the summed decay's), **AIC/BIC** model selection, and
> first-moment seeding.

**Performance.** Reconvolution is no longer direct `O(n²)`: the FIR spectrum is
precomputed once (FFT), each exponential column is reconvolved by an `O(n)`
recurrence, and each worker thread reuses its own `Reconvolver` across its pixels.
SPC memory is bounded to one decay at a time.

*Basis hot path (2026-06-23).* The LM makes ~100–300 basis rebuilds per pixel
(forward-diff Jacobian + damping retries), and each rebuild dominated the cost.
Two fixes in `ExpModel`/`StretchedExpModel`, both behaviour-identical (RT also
benefits — it shares `ExpModel`): (1) the exponential basis is built by the
recurrence `exp(−(i·dt)/τ) = (exp(−dt/τ))^i` — **one** `exp()` per component
instead of `n_fit` (~256); (2) the `col`/`out` scratch is allocated once per model
(~once per pixel) and reused across all basis() calls, not re-allocated each call.

*Intra-op parallelism (2026-06-23).* The per-pixel loop in `expfit_nd`/
`expfit_spc` now runs across the global `ThreadPool` (std::thread, **not** OpenMP)
— for any interactive Apply, *including a plain 512×512 XY plane* (the row count
is `nf·nc·nz·ny`, so XY is just `ny` rows), not only the big stacks. Rows are
handed out in small **dynamic batches** from a shared atomic counter (work-
stealing), NOT fixed contiguous chunks — so a spatially clustered sample (signal
in one image region) balances across all workers instead of stalling the few
chunks that hold it. Each row writes disjoint output cells, and `src.inner_at` /
`decay_at_pixel` are concurrent-read safe (thread-local scratch / fresh
allocation). Three correctness points: (a) the `Reconvolver`s are **pre-built
one-per-worker on the calling thread** (FFTW plan create/destroy is not
thread-safe; `apply()` afterwards is per-instance and lock-free); (b) progress +
cancel are polled **only on the calling thread** (`ops::parallel_rows`, `pixel_parallel.h`), since the
GUI reporter pumps the event loop and must stay on the GUI thread; (c) it
**self-parallelises only when a reporter is present** — i.e. an interactive
foreground Apply on the GUI thread. The batch layer (`operation_graph`) runs
`execute()` with no reporter on a pool worker and already parallelises across
items, so it takes the serial path → no nested-pool deadlock. Expect ~0.7–0.9×
core-count, stacking with the basis-hot-path win above. *Still on the table:*
a closed-form `n_linear==1` VARPRO solve (the per-pixel allocation reuse listed
with it came in 0.9.6, increment 107b: see *Many threads* above).

**GUI (live dialog, 2026-06-17).** `ExpFitDialog` is now a live inspector
(GatedInt/RadialProf pattern, `keep_open_after_apply`). A region selector —
**Cursor pixel** (± neighbourhood bin), **selected ROI**, or **Whole image** —
drives, live as the cursor or ROI moves: (1) a decay preview showing the
region's summed decay with the model **re-fitted from the current params**
overlaid and the fit window shaded; (2) a **raw residual** (data−model) strip
below it; and (3) a **histogram** of a chosen fitted parameter over the region,
read from the last Apply result map (`ParamHistView`). The re-fit calls the
headless `fit_exp` directly (tail fit; FIR/reconvolution preview is the next GUI
step). Cursor-following uses a new `OpDialogLiveBus::cursor_moved` signal + an
`OpDialogBase::cursor_provider_` (MainWindow stores the last cursor pixel and
pokes on move) so only cursor-aware dialogs recompute — ROI/whole-image dialogs
are undisturbed. A selected ROI also restricts Apply; Cursor/Whole are
preview-only (Apply fits the full map so the histogram has data).

**One fit routine: `ops/expfit_engine.h` (2.3.0, increment 153d; Kai,
2026-11-10: "same fit routine. The parameter set for preview should apply to
operation fit too").** 153b's viewer cell found the dialog and the operation
apart: of the TTT01 pixels the map held as NaN with 30 counts or more, the
dialog's refit read an ordinary lifetime on every one looked at. The dialog
had its own copy of the fit — `fit_exp` with `Weight::Poisson` (Neyman, from
the data) where the operation uses `PoissonModel` (Pearson, from the model),
its own seed (the spin boxes at full precision; the step records two decimals),
its own response alignment (on the region's decay, not the scope's sum) and
shift (the box's value, not the operation's global fit). Measured on those 80
pixels (window counts 30 to 62): the operation's fit on the bound on all 80 —
by selection; the dialog's old Neyman fit 1.36 ns at the median; the Poisson
likelihood 2.87 ns. Neither was right: Neyman reads weak decays short where
most bins are empty (its `max(1, y)` floor makes the weights flat), and the
one-pass Pearson refit, weighted from that too-fast first model, gives a late
photon a hundred times a bin's weight and runs flat. On Poisson draws of a
2.4 ns decay in this window (4 000 a row, `weak.cpp`): at 30 counts the median
reads 2.64 (Neyman), 2.47 (Pearson), 2.39 (likelihood), on the bound 0 / 0.05 /
0 %; with 5 background counts 3.11 / 3.05 / 2.95, on the bound 0 / 0.25 / 0 %;
from 300 counts the three agree to 0.3 % but Neyman, which is 12 % off at
1 000 counts and still 3 % off at 10 000. So the dialog's routine was the wrong one to keep, and the
operation's is kept as it was (a move to the likelihood is a question for Kai:
it would change every weak pixel's lifetime by a few per cent).
The plugin's per-decay code moved, unchanged, into `ops/expfit_engine.h` /
`core/src/ops/expfit_engine.cpp`: `config_from_params` (everything `execute`
decided before the first pixel: the window, the peak, the synthetic response,
the bounds, the notes and the refusals), `summed_window` (the scope's decay
over the window, n-D and photon data), `prepare` (`Shared`: the aligned
response, the global shift, the per-pixel shift's start, the global-analysis
design) and `fit_decay` (was `fit_pixel`), which now also reports a `DecayInfo`
— the `Verdict` (fitted, below the threshold, not converged, on a bound, a
minor component on a bound), whether a published lifetime lies beyond
`kBeyondWindow` (3) windows, and the vector as fitted before a bound voided it.
The plugin keeps the two pixel loops. The dialog's `fit_and_model` is
`preview_step()` — `build_params()` parsed by `config_from_params`, `prepare`d
once per parameter set and input (the summed decay is one pass over the item,
read only for a response or global analysis, not per cursor move) — then
`fit_decay` on the region's decay; the readout's words are the verdict's. The
stored-fit display and the component curves take the same step's window and
response; `preview_aligned_irf` / `make_preview_reconvolver`, the dialog's
copies of `align_irf`, are gone. *Lifetimes beyond the window* (Kai: "if it is
much greater than the window, we should give a result message to suggest
stretched or incomplete fitting, but still publish the data"): `fit_decay`
counts a decay with a fitted, unpinned lifetime of a component that carries
photons above 3 windows (`PinCount::beyond`); the note names the count and the
window. *The decay* (the review of 153d, High): the routine was shared but the
cursor pixel's decay was still the dialog's shared region gather, which pools
the z planes and the photon channels the operation fits apart, bins photon data
of several frames and adds a missing sample the pixel loop leaves out —
`pixel_decay` (n-D: the pixel or its neighbourhood's measured samples summed,
`RowBoxBinner`'s sums; photon data: the frame's, plane's and channel's photons,
the neighbourhood only for one raw frame) is now what the photon loop calls and
what the dialog's cursor region fits (`cursor_decay`). *The inspected result*
(the review, Medium): in analysis mode the preview step is the result's own
recorded step (`step_params`), not the boxes — which mirror the pixel under the
cursor — so a pixel with a voided minor component is refitted from the step's
starts and says so (it was refitted from the previous pixel's values, with no
warning, on 8 of 22), a stored fit made inside a ROI is drawn with that scope's
response, and the step is no longer prepared again at every cursor move
(170–260 ms each on TTT01); only a stored curve is mirrored into the boxes. The
scope's summed decay is kept over the whole axis per (input, scope) and the
window sliced from it, so a parameter tick does not read the item again; the
FIR overlay is the step's own response at the step's shift (it was aligned on
the shown decay: up to 11 bins away). Not changed: `fit_dialog_irf_shift`,
which writes the dialog's own whole-image shift fit into the shift box as the
step's start (154 looks at the shift fit's start dependence).
Tests: `test_expfit` `ExpFit153d.*` — the three engine calls on ten
steps (tail, two exponentials, stretched, offset + SE, global analysis, the
synthetic responses, a measured response per pixel and unaligned, a ROI) give
the map's vector at every pixel to the bit on a weak Poisson image;
`pixel_decay` fitted with the step's state is the map's cell on an image of 2
frames × 2 channels × 2 planes (with the bin, at the edge, beside a missing
pixel) and on photon data of 2 channels and of 2 frames; the verdicts; the
beyond-window count and its note.

**The weighting is a parameter (2.4.0, increment 153e; Kai, 2026-11-10: "make it
a parameter").** 153d left the question: the operation's Pearson weights read
TTT01 3 % longer than the Poisson likelihood and void 476 pixels where the
likelihood voids 22. `FitConfig::weight` now carries the step's `weighting` to
the two fits `fit_decay` makes — `fit_exp_into` (which already knew the four)
and `fit_stretched`. **Found on the way:** `fit_stretched` told `Weight::Poisson`
(Neyman) from everything else, so the `PoissonModel` ExpFit passed it was equal
weights — the stretched model has been unit-weighted in every version, and its
`chi2` a mean squared residual. It now has the Pearson pass and the likelihood
refinement of `fit_exp` (the same floor on the modelled variance, the same
caps). Kai's second ruling (2026-11-10, on the measured choice — the manual's
*Weighting* numbers): **"keep stretched maps"** — so the default is `auto`,
`auto_weight(model)`: Pearson for the exponential models, unit for the
stretched one, and no map of a step without `weighting` moves (TTT01 and
`cell1_c17.spc`, both models, and the reviewer's 49 steps of 153d: identical to
2.3.0 to the bit). A name that is none of the five is refused with the reason.
Global analysis on dense data (`GlobalAmpFitter`, one factorisation for every
pixel) has one weight profile, so `shared_global_design` keeps it for
`poisson_model` (the scope's summed decay) and `unit` (an empty profile: every
weight 1) and sends `poisson_mle` and `poisson_data` to the per-decay fit with
the lifetimes held, as photon data always went. The global shift of the
response is fitted on the summed decay with `fit_irf_shift_bins`' own weights
(Neyman), whatever the step's weighting — it is the step's shift of every
version; with a response that is not the data's the weightings would place it
bins apart (the review: TTT01 with the synthetic response, +0.6 to −7 bins), so
making it follow the weighting is its own question. **The review** (no High, 2 Medium, 9 Low):
global analysis with `phasor_seed` held the pixel's
phasor lifetime instead of `tau_init_ns` wherever each decay is fitted on its
own (photon data and a per-pixel shift before 2.4.0; image data under the two
per-decay weightings with it) — `phasor_seed` no longer applies under
`fix_tau`, and the note says so; a `weighting` that is not a string is refused
(it read as `auto`); the likelihood's residual in `fit_stretched` reads its
state through one pointer, as `fit_exp`'s; the help text is two literals (it
had grown to 13.8 kB against MSVC's 16 kB for one); the readout names what
`chi2` is under the step's weighting. The dialog: a *Weights* box on the *Max iterations* row (no
new row — 153d's height stands), written by `build_params` only when it is not
*Auto*, restored from a result and from a parameter set (a set without the key
puts the box back on *Auto*); the preview is the engine on `build_params`, so
the readout follows by construction — checked with the offscreen cell on every
value. Tests: `ExpFit153e.*` (5). Phase B: the Pearson pass and the deviance
residual now stand in `exp_model.h` and in `stretched_model.h` — one helper.

**GUI — the height follows the screen (0.9.70, increment 153d; Kai: "lower it to
fit the screen height").** The dialog's minimum height was 1 339 px (the
parameter column and the trace buttons over a 460 px square scatter with its
density strip); on a screen with less room the frame put the whole dialog in a
scroll area and the two pictures were not seen together. Three changes. The
lifetime rows not in use are hidden whole (`QFormLayout::setRowVisible` — a
hidden field under a shown label kept the label's line): 1 297 px with one
exponential. `fit_minimums_to_screen()` runs before the frame's first fit, when
the window changes screen and when the number of exponentials changes: the
scatter's square and the parameter histogram start from their floors (160 and
48 px — the dialog is then 950 px) and take back what the screen's room leaves,
the histogram first (to 110 px), then the scatter (to 460). The room is the
screen's available height less the frame's 48 px: with 1 032 px of it the whole
dialog shows with a 180 px scatter, with 1 019 px a 167 px one, and from 950 px
on the floors; each further lifetime row (two or three exponentials) asks 56 px
more. A 1 067 px screen (2560 × 1600 at 150 %) with a 48 px taskbar has 971 px
of room: the one-exponential dialog is whole, with two or three exponentials —
and on any screen where the floors do not fit, 1536 × 864 among them — the
frame's scroll area takes over, now also when the rows are added after the
dialog is up (the frame wrapped only at the first show). The parameter column,
the trace buttons (440 px) and the scatter's density strip do not shrink — a
smaller screen needs another layout (phase B). And `hold_param_minimum()`
(135's rule for the finders): at its minimum height the frame gave the
parameter area 7 px less than it needs and the lifetime row's second line was
drawn under the next row; the lifetime rows' containers are held at their two
lines' height for the same reason. Offscreen on 2560 × 1600, 1920 × 1080,
1707 × 1067 and 1536 × 864 screens (`d153d … height`).

**GUI — two pictures, two region sets, one cursor (0.9.69, increment 153c; Kai,
2026-11-10).** Found on the 0.9.67 viewer: "the bottom right preview image cursor
isn't synced to the main image … the ROI created also doesn't get displayed in its
ROI list to the right" — the map pane's draw tools made ROIs of whatever item the
ROI Manager was on (`roi_sink_` ignored the host it was given), its list was never
filled, and a click on it moved nothing. Kai's ruling: an intensity picture of the
source top right, which the map mirrors in cursor; each picture's tools and list
work on its own item; copy and paste go across by the shared clipboard; a ROI's
decay and histogram are a preview, the map stays per pixel. Built as:
`src_pane_` (an `AnalyserPane` showing `region_intensity_shared` — the picture of
what `region_decay_shared` reads, one pass, image and photon data alike, through
the new `AnalyserPane::show_image`) whose list is the dialog's region list;
`pane_`'s own list filled from the **map host** (`map_host()`: the inspected
result, else the Calculate preview), `RoiListSpec::host` naming an item other than
the input; `on_region_picked` — the selection picked last is the preview region, the source
list keeping its selection (Apply's scope) and the map list losing its own when
the source is picked; `Region::MapRoi` rasterised on the grid the
map shares with its source; a discarded preview's regions carried to the next
map of the same source and grid, with the pick (`apply_map_carry`: the next
Calculate's preview, and the result of an Apply that recomputed because a
parameter had moved). Apply's scope is the source list's row whatever the preview
region is (`selected_roi_index`), so the step does not change with a map pick. The shared pieces are the dialog base's and `RoiPanel`'s, for
Phasor (155) to take the same shape: `wire_shared_cursor` + `cursor_setter_`
(MainWindow: the panel showing the item as x against y gets `sync_cursor` and its
own click bookkeeping — one cursor, no second one in the dialog),
`wire_region_clipboard` + `roi_copier_ / roi_paster_ / roi_deleter_`
(`RoiPanel::copy_rois_of / paste_rois_to / delete_rois_of`: the Manager's
clipboard, by item), `RoiPanel::add_roi_to` (a region drawn on a dialog's x-y
picture goes to the item the dialog names, stamped x-y with that item's
calibration), and `on_base_result_adopting / adopted` (the map pane shows the
inspected result's array by raw pointer: it lets go before *Apply — update tree*
swaps it, and shows the new one after — the direct Apply reached no hook before).
The Manager's selection is followed only when it changes, per item (until now
every scene change put the Manager's ROI back over a row picked in the dialog).
A click with neither picture's item on a panel as x against y is not a cursor;
Delete in a list asks, as the Manager's does; the tree's Delete pokes the live
bus, so a dialog lets go of a deleted item's picture and outlines; the decay
plot's model curve is floored at half the smallest count shown (a reconvolved
model is ~1e-12 before the rise and stretched the log axis twelve decades).
Checked offscreen on the viewer's own objects with the real `MainWindow` (a
sandbox harness, not in the repository: 59 checks on TTT01 and on the photon
stream `cell1_c17.spc`), after one independent review (2 High — the map pick
that widened Apply, the map's regions lost when Apply recomputed —, 5 Medium, 6
Low).

*0.9.99 (increment 157):* this code is `OpDialogBase`'s
(`op_dialog_pictures.cpp`, `enable_two_pictures`); Exp Fit keeps what is its
own through `pictures_result`, `refresh_source_roi_list`,
`pictures_region_is_roi`, `pictures_region_changed` and
`pictures_result_applied`. The cell above is unchanged by the move (59 of 59
before and after). Two changes: the selection the Manager **already has** when
the dialog opens or changes target is noted and not followed — the selection
first seen used to be taken at the first scene change after the dialog opened,
whatever caused it — while the first ROI selected in the Manager after that is;
and a draw tool armed and put down again no longer makes a ROI that turns up
later (pasted in the Manager) the dialog's region. The design write-up for the
base, and the review of the move, are in the NTC manual, "0.9.99 — the dialog
on the two pictures".

**GUI round 2 — parameter-correlation scatter (2026-06-18, borrowing the Phasor
fine pass).** Added a `CorrelationScatterView` (a `PlotView2D` with user-chosen
axes) to the dialog: two combos pick which fitted parameters map to H and V, and
every pixel's pair is splatted into the density cloud so clustering (e.g. tau1 vs
tau2, A vs tau) is visible. It reuses Phasor's full ROI-brushing machinery —
draw ROIs in parameter space (icon shape/action toolbar + ROI-manager list), and
they cross-link **both ways**: a parameter ROI tints the matching pixels on the
source image *and* the result map (`pixel_highlight_setter`, both share x,y);
image ROIs paint their pixels' parameter points back onto the cloud
(`update_reverse_highlight`, one coloured group + a mean-parameter marker per
ROI); the live cursor (+ bin) shows a cyan point; "Make ROI" commits the
selection as a persistent image mask (`roi_mask_creator`). Inputs were compacted
(`FieldsStayAtSizeHint`) and the plot controls iconised (shared `fimas_ui`
glyphs).

**GUI round 2b — layout + cursor-bin link (2026-06-18, Kai's screenshot feedback).**
Reorganised: parameter histogram moved under the inputs on the LEFT; the decay
trace + residual moved to the top-right with the region selector to its right; the
correlation scatter enlarged + squared (460² min) with its density LUT directly
beneath it; region draw buttons iconised (`make_roi_icon`). The dialog's
Neighbourhood-bin spin is now **two-way linked** to the viewer's binned cursor: a
new `OpDialogBase::cursor_bin_setter_` (MainWindow sets the active columns' cursor
bin + re-pokes) pushes spin→viewer, and `CursorPos::bin` mirrors viewer→spin on
cursor moves (guarded against the echo); the spin starts matched to the viewer's
current bin.

**GUI round 3 — Calculate/Apply workflow + progress (2026-06-18).** Mirrored
PhasorDialog's result-inspector workflow: a data-item dropdown + `set_target`
detects an ExpFit result (analysis mode: display it, recompute SOURCE = its
parent) vs a raw FLIM item (compute mode). The base Apply/Cancel are hidden and
replaced by **Calculate** (runs the hidden base Apply as a transient
`transient_preview`, so it keeps `on_apply`'s progress dialog) + **Apply** (commit:
compute → reveal the preview as a tree item; analysis → update the existing result
in place) + Cancel; `discard_preview` drops uncommitted previews (close / switch /
re-Calculate). `fill_params_from_used` restores a result's params on open. To make
**Calculate show real progress**, the ExpFit *op* now overrides the progress-aware
`execute(…, ProgressReporter*)` (+ a 4-arg forwarder) and reports per-row
`set_progress` + polls `is_cancelled()` in `expfit_nd`/`expfit_spc` (returns
nullptr on cancel) — v1.4.0. The viewer's `GuiProgressReporter` pumps the event
loop on each `set_progress`, so the dialog animates and Cancel works.

**GUI round 4 — FIR reconvolution exposed (2026-06-18).** The op always supported
`fit_method=reconvolution`; the dialog now exposes it. A **Load FIR…** / Clear pair
(1- or 2-column ASCII, last column = value) loads the instrument response into the
dialog, with a "peak-align FIR to data" checkbox. A loaded FIR makes `build_params`
emit `fit_method=reconvolution` + `irf` + `irf_align`, and the **live decay preview
reconvolves too** (`make_preview_reconvolver` mirrors the op's `align_irf` +
`Reconvolver`, so the overlaid model and residual match what Apply will produce).
`fill_params_from_used` restores the FIR + alignment when opening on a
reconvolution result.

**Model menu (v1.5.0, 2026-06-23).** Extended beyond 1/2-exp — the VARPRO backend
already supported all of this, the op just capped + hard-coded the packing:
- **3-exponential** — `n_exp` now 1–3 (clamped), `tau_init` padded to `n_exp` with
  a decreasing geometric spread; output packing + names fully generalised.
- **Offset (`offset`)** — fits a constant baseline Z (dark counts / scatter /
  incomplete-decay background) via `ExpModel`'s linear offset column; adds an
  `offset` output.
- **Incomplete / periodic decay (`incomplete`)** — high rep-rate: the
  reconvolution uses the `Reconvolver`'s **circular** (periodic) mode so the
  wrapped-around tail is modelled instead of assumed zero. (For a pure tail fit
  the periodic correction is absorbed into the amplitude — use `offset` there.)
- **Stretched (Kohlrausch) exponential (`model="stretched"`, v1.6.0)** —
  `A·exp(−(t/τ)^β)`, a continuous lifetime distribution captured by one shape
  parameter β (0<β≤1; β=1 = single exp). A new `StretchedExpModel`
  (`core/math/fit/stretched_model.h`) keeps A (+offset) linear and searches
  **{τ, β}** nonlinearly — same varpro_fit + LM + Reconvolver engine, just a
  2-vector of nonlinear params. Output `["A","tau_ns","beta",(offset?)"chi2"]`.
  `fit_pixel` branches on `cfg.model`.
The dialog exposes all of it (Model combo: 1/2/3-exp + "Stretched-exp" with a β
row; "offset" and "incomplete" checkboxes), the live preview honours
them (offset added to the model, circular reconvolver when incomplete, the
stretched curve when chosen), and the histogram/scatter param combos pick up the
new output names automatically.
**Future models (still a separate piece):** Laguerre / model-free deconvolution —
a different basis (not a closed-form `m(t;θ)`), so a new model type; tracked in
`FIMAS_Fitting_Design.md §6`.

**Tests.** `tests/core/test_expfit.cpp`: canApply; output shape (1-exp 3 params,
2-exp 6 with `tau_mean_ns` between `τ1` and `τ2`); 1-exp recovers a clean
mono-exp lifetime (≈exact); 2-exp recovers two separated lifetimes;
**reconvolution** recovers the true lifetime from FIR-broadened data and beats
the (rise-biased) tail fit; below-threshold → NaN; **SPC event-native** recovers
a known lifetime (single-pixel edge) and **agrees with the ND path** on
identical decays; **`max_iter` honoured** (one iteration leaves τ2 further from
truth than the converged fit). Backend-level: `test_fit_core`, `test_fit_reconv`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
