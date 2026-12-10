# Mapping function (MapFunc)

**What it does.** Passes every value in a map through a chosen function. Its main
use is converting a FLIM/lifetime/NTC image into a physical quantity such as
calcium concentration, using a calibration curve for your dye and instrument.

**When to use it.** After computing NTC or a lifetime, to turn it into
calibrated `[Ca²⁺]` (or any other quantity) via a stored calibration; or for
simple value remapping (scaling, polynomial correction).

## At a glance

**What it is for.** MapFunc passes every value of an item through one function
y = f(x). Its main use is a calibration: a lifetime, an NTC value or a ratio
becomes a physical quantity such as a calcium concentration. It works on dense
maps and on one named column of a point table. Photon (SPC) data is not
accepted.

**When to use it — and when not.** Use it after `NTC` or a lifetime fit to
apply a calibration curve, or to rescale, log-compress or threshold a map. One
value goes in and one comes out: the function cannot see another channel,
another item, the pixel's position or time. A formula that combines channels or
items is the job of `Arithmetic`. The operation refuses an expression that does
not compile. On a point table it refuses a missing or unknown `column`, and a
column of integer indices.

**Choosing the parameters.** `mode` and its constants are the function. In the
dialog, pick a function from the gallery or type the equation. In a batch, give
`mode: expression` with `expr`, or a closed form with its own constants. The
constants must match the dye, temperature and instrument that recorded the
data. `domain_lo` and `domain_hi` are the input range the calibration is valid
on; read them against the input histogram in the preview. `domain_policy`
decides what happens outside that range: `mask` blanks the value, `clamp`
saturates it, `hold` leaves the input value. `param_name` and `param_unit`
name the result (for example `[Ca2+]` and `nM`). The rest are in the
*Parameter reference* below.

**What you get, and how to read it.** One item, `<name>_mapfunc`, of the same
shape with converted values; on a point table the chosen column is replaced
(and renamed by `param_name`). A value whose result is not finite, or that lies outside the
domain under `mask`, is NaN. The note records the formula that ran, the policy
and range, how many elements fell outside the domain and how many came out
NaN. Two things go wrong. With `domain_policy: none` (the default) the function
is evaluated everywhere, including outside the range the calibration is valid
on. In a batch, `mode` defaults to `inverse_logistic` with the stored Hill
constants (`x0`, `a1`, `a2`, `p`), so state the mode and the constants. See
*Tips* below.

## In detail

**Output.** A new map of the same shape with converted values.

**The dialog.** Pick a function from the **gallery** on the left, grouped into
families: *Basic intensity* (identity, linear, normalize, invert, gamma,
power-law, square, sqrt), *Dynamic range* (log compression, log10, exponential,
arcsinh, logit), *Sigmoid / calibration* (logistic S-curve, Boltzmann, Hill,
inverse-Hill calcium, Michaelis–Menten),
*Threshold / poly / custom* (threshold, clamp, window-level, polynomial, custom
expression), *Calibration presets* (the stored dye/instrument curves), and
*Saved equations* (the ones you've saved yourself). The right side shows the
function's **equation** (rendered beneath it; the values are put in when it
runs), an editable
**parameter table**, and a live **preview**.

- **Name + Equation** — both are editable boxes at the top. The **Equation** box
  holds the formula in `x` and parameter symbols (e.g. `A0*((x0-x)/(x-x1))^(1/p)`);
  edit it freely. Any symbol you use automatically appears in the parameter table
  below, and the formula is shown rendered (superscripts, `·`, `√`) underneath.
- **Save / Delete** — the disk and trash icons next to the Name. **Save** adds the
  current equation + its parameter values to your personal database (a JSON file
  in your app-data folder); it then appears under *Saved equations* every time you
  open the dialog. **Delete** removes the selected saved equation.
- **Calibration presets** — every dye curve is the same inverse-Hill equation
  `y = A0*((x0 - x)/(x - x1))^(1/p)` with its own stored `A0, x0, x1, p`. Pick a
  preset to load those values into the table, then **edit them** for your setup
  and **Save** the result as your own named calibration.
- **Parameter table** — one row per parameter (name, value; hover for a
  description). Edit the **Value** column; the equation, curve, and image preview
  update live. Ranges (`lo`, `hi`, etc.) default to your image's data range.
  Polynomial shows a **Degree** control and one coefficient row each; **Custom
  equation** starts the Equation box at `x`; a formula that does not compile is
  marked *(invalid)*.
- **Expression / custom** — a formula in `x`. You can use `+ - * / ^`, brackets,
  the constants `pi` and `e`, and the functions `exp, log, log10, log2, sqrt,
  sin, cos, tan, asin, acos, atan, sinh, cosh, tanh, asinh, acosh, atanh, abs,
  floor, ceil, round, sign, step` plus two-argument `min, max, pow, mod, atan2`.
  **You can paste a MATLAB calibration straight in** — a leading `@(x)` and
  MATLAB's `.^ ./ .*` are accepted.
- **Preview** — under the button row *(0.2.175, Final Pass Principles §9: the
  gallery, the equation, the parameter table and the ranges above the row, the
  views below it; the row was at the bottom of the dialog)* — a joint view: the
  **function curve** (input x → output y) in the centre, the **before image** under
  its x-axis (coloured over the input range),
  and the **after image** left of its y-axis (coloured over the output range), so
  each image's colours line up with the matching axis. Two **range rows** set
  those windows, each with a band beside it *(0.2.177: the standard range row,
  its A in place of the ↻ button)*: drag the **Input range** band (or type exact
  values) to choose the input values you care about — its **A** is the image's
  full value range; the **Output range** follows the function while its **A** is
  on (as it always did until you adjusted it). Typing a value or dragging a band
  puts that row's A off; A again re-fits. The rows have no P: the curve's axes are
  these ranges, so the band beside each row is where it is dragged. The curve
  is drawn a little wider than the chosen range and shades the selected window, and
  an **input histogram** along the bottom shows where your image's values actually
  fall on the curve. Wheel zooms, drag pans, double-click resets each image.
- **Outside input range** — choose what happens to pixels whose value lies outside
  the input range (which doubles as the calibration's valid domain): **Pass
  through** (apply the function everywhere), **Mask to NaN** (blank them — handy for
  flagging out-of-calibration pixels), **Clamp into range** (saturate at the nearest
  valid value), or **Hold input value** (leave them unchanged). The before/after
  images and curve update live as you move the range or change the policy.
- **Value name / Value unit** — what the result represents (e.g. `[Ca2+]`,
  `nM`). These label the result's value on the colorbar and in the data-info
  panel. Leave them blank to keep the result unnamed.
- **One value in, one value out.** In the equation, `x` is the pixel's value and
  *every other symbol is a parameter* (a constant from the table). MapFunc is a
  calibration: it cannot see another channel, the pixel's position or time. A
  formula that combines channels or items (a ratio, a bleach correction along
  t) is the **Arithmetic** operator's job.
- **The result note.** Every result records what ran in its data-info note —
  the formula (with parameters substituted), the domain policy and range, the
  element count, how many elements fell outside the domain and how many came
  out NaN — so a result stays legible without the dialog.

**Tips.** A calibration curve is only valid over a range of input values. Set the
**Input range** to that valid window and pick an **Outside input range** policy
(mask, clamp or hold) to decide what happens beyond it; the curve preview shows
where the function goes non-real, and the histogram shows whether your data
actually lies inside the range. Make sure calibration constants match the dye,
temperature and instrument used to record the data. For a one-off mapping, the
**Custom expression** entry is quickest — just type the formula (or paste it
from MATLAB). Setting a **Value name** makes downstream views and exports read in
the calibrated quantity rather than the input's label.

<!-- examples:begin MapFunc -->
## Worked examples on the template data kit: MapFunc

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`s01_scene_nd.fimas`, item `scene_nd`** (the position-coded scene, dense: T3 x Z4 x Y5 x X7 x C2 x t6, F32, calibrated)

```json
{"mode":"affine","a":2,"b":1}
```

a calibration y = 2x + 1. It returns: the first value = 3.

<!-- examples:end MapFunc -->










<!-- parameters:begin MapFunc -->
## Parameter reference: MapFunc 1.4.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `a` | number | `1` |  | Affine: the slope. |
| `a1` | number | `0.06294` |  | Hill: the low asymptote of the measured value (at zero concentration). |
| `a2` | number | `0.37057` |  | Hill: the high asymptote of the measured value (at saturation). |
| `b` | number | `0` |  | Affine: the offset. |
| `coefficients` | array | `[0,1]` |  | Polynomial: the coefficients, lowest order first ([c0, c1, c2, ...]). |
| `column` | string | `""` |  | Point data: NAME of the column to calibrate (required on scatter items; ignored on ND). |
| `domain_hi` | number | `0` |  | High end of the valid input domain (used when domain_policy != none; ignored if <= domain_lo). |
| `domain_lo` | number | `0` |  | Low end of the valid input domain (used when domain_policy != none). |
| `domain_policy` | string | `"none"` | `none`, `mask`, `clamp`, `hold` | How to treat inputs outside [domain_lo,domain_hi] (the valid input range): none = evaluate f everywhere (non-finite -> NaN); mask = out-of-range -> NaN; clamp = clamp the input into the range before f (saturate); hold = pass the input value through unchanged. Calibrations (e.g. inverse Hill) are only valid on a finite domain. |
| `expr` | string | `"x"` |  | Formula in x for mode=expression. Pastes a MATLAB calib_func verbatim: a leading @(x) header is stripped and .^ ./ .* are accepted. Ops + - * / ^ (^ right-assoc), funcs exp/log(=ln)/log10/log2/sqrt/sin/cos/tan/asin/acos/atan/sinh/cosh/tanh/asinh/acosh/atanh/abs/floor/ceil/round/sign/step and 2-arg min/max/pow/mod/atan2, consts pi e. e.g. 128.54*((0.063-x)/(x-0.371))^(1/1.125). |
| `mode` | string | `"inverse_logistic"` | `expression`, `affine`, `polynomial`, `inverse_logistic`, `logistic` | The function: expression (the formula in expr), affine (a*x + b), polynomial (coefficients, lowest order first), logistic (the forward Hill, (a1 + r*a2)/(1 + r) with r = (x/x0)^p) or inverse_logistic (the inverse Hill, x0*((a1 - x)/(x - a2))^(1/p): the FLIM to concentration calibration). |
| `p` | number | `1.12492` |  | Hill: the cooperativity (Hill coefficient). |
| `param_name` | string | `""` |  | Name of the output quantity (MATLAB parameter_space), e.g. [Ca2+]. Sets the result's value_label; empty leaves it unnamed. |
| `param_unit` | string | `""` |  | Unit of the output quantity, e.g. nM. Sets the result's value_unit. |
| `x0` | number | `128.54` |  | Hill (logistic, inverse_logistic): the dissociation constant, i.e. the scale of the concentration (e.g. Kd in nM). |
<!-- parameters:end MapFunc -->

<!-- speed:begin MapFunc -->
## Speed and threads

**Uses every compute thread** — the pixels are shared among the threads.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end MapFunc -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on every axis: the function is of each value alone. See *A calibration passes down* in the main manual.

## Design & implementation

*(bug-fixed 2026-06-05; fine pass — expression evaluator 2026-06-08; re-pass v1.2.0 2026-06-17 — verbatim MATLAB paste, extended funcs, value naming, GUI; v1.3.0 2026-06-21 — out-of-domain policy, batched eval, ND-only canApply, gallery + range-selector/histogram preview; FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on every axis (`test_calibration_down`))*

**Purpose.** Apply a 1-to-1 calibration function to every value of a map —
primarily to convert a FLIM/NTC/lifetime image into a physical quantity (e.g.
`[Ca²⁺]`) via a dye/instrument calibration curve, but general for any `y=f(x)`.

**Inputs / outputs.** Input: any ND map, or a point table with the column to
convert named in `column`. Output: `RESULT_ND`, same dims, values passed through
the chosen function; for a point table, a point table with that column
replaced (renamed when `param_name` is given). Photon (SPC) data is not accepted.

**Modes.**
- `expression` — evaluate a free-form `expr` formula in `x` (the MATLAB `@(x)…`
  form). The built-in evaluator supports `+ - * / ^` (`^` right-assoc; unary
  minus binds **looser** than `^`, so `-x^2 = -(x^2)`, matching MATLAB),
  parentheses, the constants `pi` and `e`, single-arg `exp/log(=ln)/log10/log2/
  sqrt/sin/cos/tan/asin/acos/atan/sinh/cosh/tanh/asinh/acosh/atanh/abs/floor/
  ceil/round/sign/step` (`step` = Heaviside), and two-arg `min/max/pow/mod/atan2`
  (`mod` is MATLAB-style, sign of the divisor). Parsed once into an AST,
  evaluated a row at a time (batched, v1.3.0 below).
- `affine` — `a·x + b`.
- `polynomial` — `Σ cₖ·xᵏ` from `coefficients`.
- `inverse_logistic` — inverse Hill `x0·((a1−x)/(x−a2))^(1/p)` (NTC/lifetime → [Ca²⁺]).
- `logistic` — forward Hill `(a1 + r·a2)/(1+r)`, `r=(x/x0)^p` ([Ca²⁺] → NTC/lifetime).

**MATLAB delta.** MATLAB stores the calibration as an anonymous-function string
(`@(x)128.54*((0.063-x)/(x-0.371))^(1/1.125)`) and ships a library of such
formulas. `mode=expression` evaluates the formula string directly, so the entire
MATLAB calibration library is usable **verbatim** — the re-pass added a
preprocessor that strips a leading `@(var)` lambda header (its variable carries
through) and accepts element-wise `.^ ./ .*` as `^ / *`, so a raw `calib_func`
pastes in with no editing. The typed Hill/affine/polynomial modes remain for
callers that prefer structured params.

**Fine pass (2026-06-08) — expression evaluator.** Added a small, safe,
dependency-free recursive-descent evaluator in the plugin (no `eval`, no external
lib). This realises the long-stated design direction: MapFunc is a **general
1-to-1 mapping tool**, so arbitrary `f(x)` is now first-class rather than a
growing set of hardcoded modes. A parse failure makes the op fail cleanly
(returns invalid, logs the bad expression). `describe_params` added. **The preset
library lives in `config/fimas_equations.json`** (format_version 1): each entry
carries the free-form `expression` (feed straight to `mode=expression`), the
equivalent typed `mode`+`params` where one exists, and `notes`. It is seeded with
general presets (identity, affine, polynomial, log/exp/sqrt, reciprocal, …) and
the full inverse-Hill **calcium-calibration library imported verbatim from
`op_MapFunc.m`** (dye/instrument/temperature curves). The GUI/caller resolves a
chosen preset to its `expression` and passes it in; the op itself stays headless
(it does not read the JSON — keeping `core` free of a config-path dependency).

**Re-pass (2026-06-17) — v1.2.0.** Four things:
1. **Verbatim MATLAB paste.** The evaluator gained a preprocessor (`@(x)` header
   strip + `.^ ./ .*` tolerance + a configurable variable name), so the dye
   library — and any user's `@(x)` formula — pastes in unedited. Fixed a latent
   precedence bug at the same time: unary minus now binds looser than `^`
   (`-x^2 = -(x^2)`), as MATLAB does.
2. **Extended evaluator.** Added `e`, `log2`, the inverse/hyperbolic trig
   functions, `floor/ceil/round/sign`, and the two-argument `min/max/pow/mod/
   atan2` (comma parsing; `mod` is MATLAB sign-of-divisor) — broad enough for
   arbitrary calibration formulas.
3. **Shared evaluator (`core/include/fimas/ops/expr_eval.h`).** The parser moved
   out of the plugin into a header-only, Qt-free `fimas::expr` utility so the
   viewer's equation editor can live-validate with the *same* code the op runs
   (DRY; second user = extract). `MapFunc` and the dialog both include it.
4. **Output quantity naming (MATLAB `parameter_space`).** New `param_name` /
   `param_unit` params set the result's `DataInfo::value_label` / `value_unit`
   (the C++ home of `parameter_space`) so a calibrated map reads as `[Ca²⁺]`
   (and unit) on the colorbar / datainfo panel, not the inherited input label.
   Set unconditionally on the output: the mapping changes the value's meaning, so
   an empty `param_name` *clears* the inherited (now-wrong) label rather than
   keeping it. `value_label`/`value_unit` are new, additive, persisted DataInfo
   fields (`.fimas` format `FIMAS_ITEM_1.2` / `SESSION_2.3` / `SUBTREE_1.1`;
   older files read them as empty). **`canApply` stays permissive** (any ND map;
   MATLAB's scalar-map-only restriction was deliberately not ported — the value
   semantics are the caller's). *(Tightened to ND-only in v1.3.0, below.)*

**Enhancement round (2026-06-21) — v1.3.0.** Five additions:
1. **Out-of-domain policy.** Calibrations are valid only on a finite input domain
   (the inverse Hill, for instance, only between its poles). New `domain_policy`:
   `none` (default — evaluate `f` everywhere, non-finite → NaN), `mask` (inputs
   outside `[domain_lo, domain_hi]` → NaN), `clamp` (clamp the input into the
   domain before `f` — saturate at the edge), `hold` (pass the input value through
   unchanged), with `domain_lo` / `domain_hi` (a `domain_hi ≤ domain_lo` disables
   it). Applied uniformly to **every** mode (expression and closed-form). In the
   dialog the **input range doubles as the valid domain**, so the policy reuses the
   range the user already framed.
2. **Batched evaluation.** The `expression` path now evaluates one image **row**
   (length `nx`) at a time through the shared evaluator's columnar
   `Expression::eval_batch` (a thin delegate to `Program::eval_batch`), reusing one
   immutable program and a per-row scratch buffer — ~1.4× the per-pixel scalar tree
   walk and allocation-free in the hot loop, which compounds across batch-processed
   files. Closed-form modes stay per-element lambdas; the domain policy is applied
   after eval, so the gather → (clamp) → eval → policy → scatter loop is shared.
3. **`canApply` tightened to ND-only.** Now `nd_interface() != nullptr &&
   !has_spc()`. A dense per-element value map is undefined for sparse SPC/TCSPC
   photon lists, and densifying to run it would break the event-native rule — so
   event data is rejected (an SPC item has no `nd_interface`, so the null check
   already excludes it; `!has_spc()` states the intent). This supersedes the
   v1.2.0 "stays permissive" note. There is no event
   path, because a value map is inherently dense. (A point-table path was added
   later, §3.9: `canApply` now also accepts an item with a point table, and the
   function is applied to the one `column` named.)
4. **Gallery additions.** Boltzmann, Michaelis–Menten and logit joined the
   *Sigmoid / calibration* and *Dynamic range* groups (sigmoid + gamma were already
   present).
5. **Preview redesign + input histogram** — see the GUI section.

**Bugs fixed (2026-06-05).** Both Hill modes were wrong:
1. **`inverse_logistic` returned NaN for every pixel.** The guard required the
   numerator *and* denominator to each be positive, but the inverse-Hill ratio
   is valid whenever the two share sign. For the standard calibration (`a1<a2`,
   ratio positive only inside `(a1,a2)`) that guard rejects all inputs — so the
   core calcium-calibration path produced an all-NaN image. Now the guard tests
   the **ratio ≥ 0** (with a denominator-zero check).
2. **`logistic` had a sign error:** `(a1 − r·a2)` should be `(a1 + r·a2)`. It is
   now the exact analytic inverse of `inverse_logistic`.

**Parameters.** `mode`, `expr` (expression mode), `x0,a1,a2,p` (Hill), `a,b`
(affine), `coefficients` (polynomial), `domain_policy` + `domain_lo` / `domain_hi`
(out-of-domain handling), `param_name` / `param_unit` (name + unit of the output
quantity → `value_label` / `value_unit`), `column` (point data: the column
converted).

**Edge cases.** Expression parse error → op returns invalid (logged). Imaginary
results (e.g. fractional power of a negative) come back NaN from `std::pow`,
matching MATLAB's "rid of imaginary". `inverse_logistic` outside the valid ratio
range → NaN; denominator ≈ 0 → NaN; non-finite results coerced to NaN. With a
`domain_policy` set, inputs outside `[domain_lo, domain_hi]` are masked / clamped /
held *before* that. `canApply` accepts ND value maps and point tables (one
named `column`) — event/SPC data is rejected.

**GUI (built 2026-06-17; expanded to a function gallery same day; preview reworked 2026-06-21).**
`MapFuncDialog` (`mapfunc_dialog.{h,cpp}`) is a user-friendly **gallery of parameterized
scientific-image mapping functions**. A left **gallery list** groups functions
into *Basic intensity*, *Dynamic range*, *Sigmoid / calibration*, *Threshold /
poly / custom*, and *Calibration presets* (the dye curves from
`config/fimas_equations.json`). Selecting one shows its **equation** (rendered;
the values are substituted when it runs), an editable **parameter table**
(`QTableWidget`: name / value, the description as a tooltip; range params default
to the image's data range; Polynomial gets a degree control + coefficient rows;
Custom starts the equation at `x`; every formula is checked live by
`fimas::expr::validate`), and **Value name / Value unit** → `param_name` /
`param_unit`. A live **preview** shows the **function curve** (`MapCurveView`,
`y=f(x)`) and **before/after images** (`MapPreviewView` — a `LutImage` whose
contrast window is driven by a simple value-range selector, *not* the full
`LutControl`; wheel-zoom + drag-pan + double-click reset). Every entry is
realised through the op's **expression** mode (or **polynomial** for the
coefficient table), substituting the table values into the function's template —
so the headless op needs no new modes. Implemented with two new header-defined
preview widgets; the evaluator gained `asinh/acosh/atanh` + `step` (Heaviside)
for the arcsinh and threshold functions. The **calibration presets** load as the
*parameterized* inverse-Hill `A0*((x0-x)/(x-x1))^(1/p)` with editable `A0,x0,x1,p`
(mapped from the file's `x0,a1,a2,p`), not a fixed string. The **name** field is
editable, and **Save / Delete** persist the current equation (template + current
parameter values) to a user **equation database** (`fimas_equations_user.json`
in `AppDataLocation`), auto-loaded into a *Saved equations* group on open. The
preview is a **joint plot** (`QGridLayout` `[after|curve] / [ · |before]` — the parameter table and the value's
name moved up beside the range rows in 0.2.175, the plot under the button row): the
curve in the centre, the **before** image under its x-axis, the **after** image
left of its y-axis. The single full `LutControl` was replaced (2026-06-21) by
**two lightweight range selectors** — each a draggable `SlabTrack` band (the same
band the LUT contrast slab uses) flanked by exact-value boxes. The **input range**
sets the before image's contrast + the curve x-axis (mapped over the image's value
range); the **output range** sets the after image's contrast + the curve y-axis
(mapped over the function's full output range, so narrowing the input visibly
shrinks the output band — the function dependence made visual). The output range
auto-tracks `f` until the user drags/types it; each row's A re-fits it (↻ buttons until 0.2.177). The curve
view **extends ~15 % past the designated window** (`MapCurveView::kViewMargin`),
shading the window so you can see where the data falls, and overlays the **input
value histogram** along the x-axis (from the before image's `lut_histogram()`).
A small **Outside-input-range** dropdown drives the op's `domain_policy` (the input
range = the valid domain); the preview re-masks live. `MapPreviewView` is a
single-image view; the dialog holds two.

**§3.6 fine pass (increment 44, 2026-09-25, MapFunc 1.4.0).** The survey
of the dialog against the op measured one disagreement and confirmed the rest:
the preview (the `Expression` in double + the dialog's own out-of-domain rule)
and the op (the batched `Expression` in float) agreed to 6e-8 under every
policy, except for an *infinite input under `hold`*: the dialog held `x` (so
the after image showed +∞ → drawn as the top of the LUT) while the op wrote
NaN. That rule now exists once — `fimas::math::DomainSpec` / `domain_input` /
`domain_output` / `map_with_policy` in `math/calibration.h` — and both the op's
scatter and ND loops and the dialog's `map_eval` call it: NaN counts as outside
the domain; `mask` and `hold` skip the evaluation (a closed-form mode never
sees the value); `clamp` evaluates at the nearer edge; `hold` returns `x` when
finite and NaN otherwise; a non-finite `y` is NaN. The offscreen harness
(gui44) drives the real dialog — Custom equation `2*x`, the input range as the
domain `[0, 2]`, a plane with NaN / +∞ / −∞ — and compares the after view's
plane with Apply's result element by element under hold, clamp and mask:
max |preview − Apply| = 0, no NaN-pattern mismatch. The closed-form modes
(`make_value_calibration`, float) were measured against the double expression
on the inverse Hill over its open domain: mean relative difference 3.5e-7,
worst 3e-3 within a float ulp of the pole — where one float ulp of the input
itself moves the output by that much; acceptable, the modes stay. The op gained
`help_text()` (one heading per parameter, an Outputs and a Batch section; the
tested contract) and the result note above; the dialog's equation box carries
the hint "x is the value; other symbols are parameters" (placeholder + tooltip).
Scope ruling (Kai): MapFunc stays the simple 1-to-1 calibration map it was made
for; multivariate functions (two channels, a coordinate) belong to Arithmetic —
`expr::Program` already compiles named variables, but the op binds only `x` and
that is deliberate.

**Tests.** `tests/core/test_mapfunc.cpp`: affine; polynomial; `inverse_logistic`
finite & correct in range (regression for the NaN bug); forward `logistic`
inverts `inverse_logistic`; out-of-range → NaN; **expression** arithmetic +
functions, **reproduces inverse_logistic** from the `@(x)` form, imaginary →
NaN, **parse error → invalid**; **verbatim `@(x)` + `.^ ./` paste**; **extended
funcs** (`log2/floor/ceil/round/sign/e/tanh`); **two-arg** `min/max/pow/mod/
atan2` (+ arity-mismatch rejected); **unary-minus precedence** (`-x^2`, `-2^2`,
right-assoc `2^3^2`, signed exponent `2^-3`); **`param_name` sets value_label**
and **empty param_name clears an inherited label**; **batched expression** matches
the scalar reference over a row of distinct values; **domain policy** mask / clamp
/ hold (and clamp wrapping the closed-form `inverse_logistic` path); **ND-only
`canApply`** (a `monostate` item is rejected). `tests/core/test_expr_eval.cpp`
adds `ExpressionBatchMatchesScalar` (the `Expression::eval_batch` delegate).
`tests/core/test_stage6.cpp` `Stage6Session.RoundTrip` also asserts
`value_label`/`value_unit` survive a session save/open.
Increment 44 adds `PolicyRuleSharedByOpAndPreview` (inputs `{−1, 0, 1, 2, 3,
+∞, −∞, NaN}` under none / mask / clamp / hold: the op's output equals
`map_with_policy` element for element, and the edges — ∞ under hold is NaN,
clamp evaluates at the edge, NaN is outside), `HelpDocumentsEveryParameter`
(the 15 headings) and `NoteRecordsTheRun` (formula, policy and range, counts,
value label and unit).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
