# Trial sets (MakeTrialSet · EditTrialSet · TrialStats)

**What they are.** Repeated trials of one experiment — the same bouton imaged
ten times, ten puffs into the same solution — are kept as **separate data
items** and grouped by a **trial set**. The set only *refers* to its trials; it
does not copy or stack them. No image dimension (X, Y, Z, T, channel, decay) is
used to hold trials.

**Why not stack them.** Trials rarely have the same number of frames; a stack
forces padding. A stack also uses up a dimension the data may need (Z for a 3-D
recording, channel for two colours). And a trial number that is a position in a
stack changes the moment a trial is dropped.

**Trial numbers never change.** Each member gets a number when it joins the set
and keeps it. Excluding a trial does not renumber the others. Removing one
leaves a gap. "Trial 7 was bad" stays true for the life of the session. Only an
explicit **renumber** compacts them — and marks everything computed from the set
out of date.

**Excluding is not deleting.** An excluded trial stays in the set with its
number; its data item is untouched. It is simply left out of anything computed
over the set. To delete data, delete the item itself — it then leaves every set
it was in and its number is retired.

**One item, several sets.** "All trials" and "good trials" can share members.
The number belongs to the set, not to the item.

**What must match.** Data kind, spatial grid (size, pixel size, origin),
channels, decay axis, the size of a parameter or generic axis, and whether there
is a time axis at all. A mismatch is refused, naming the item and the reason.

**What may differ**, because averaging resolves it rather than refusing it: how
long a trial ran, how fast it was sampled (its frame time), and the extent of a
*result* axis — one the analysis computed rather than the microscope, such as a
correlator's lag ladder, a count histogram or radial bins. Trial Stats lines
such trials up by axis value; see below.

**The register.** Every set has a register — trial number, item id, name, uuid,
enabled (yes / no / no (inherited) / missing), parameters (`set`, or
`override: key=value …` for a trial re-tuned on its own), kind, dims, source
file, acquisition time, note, and the other sets the item belongs to. In the
viewer it is a table with **Copy** and **Export CSV**; double-click a row to
show that trial in Column A. The text is built in the core
(`trial_set_register`), not the viewer; a batch run does not write it.

**Applying an operation to a set.** Any ordinary operator or analyser can be
applied *through* a set: every trial in play gets its own result item — a normal
child of that trial, exactly what you would get by running the operation on it
by hand — and those results are collected, under the same trial numbers, into a
**derived set** that hangs under the set you started from. An operation with
several outputs (a fitted map, its curves, a residual) makes one derived set per
output.

- *The same parameters for every trial.* The parameters you set are written into
  the derived set's recipe and used for every trial, including one you include
  again later. Where an operation would otherwise decide something from the data
  that must be the same across trials, it is decided **once**, on the first trial
  in play, and recorded there too — the macro clock of the photon-stream
  analysers is the case that matters (without it, MCS gave three trials three
  different bin widths and the traces could not be averaged).
- *Everything else each trial decides for itself.* An alignment reference, an
  adaptive bin map, a reconstructed output grid: each trial gets its own. So
  aligning a set steadies each trial against its own reference — it does not align
  the trials to each other. For that, append the trials into one item and align
  that.
- *Nothing is edited in place.* A flip, crop or shift applied through a set makes a
  new item per trial (today a full copy of the data). The trials themselves — which
  may also belong to other sets — never change.
- *A trial in two sets gets a result in each*, so what one set does can never
  contradict another.
- *A trial that fails is reported* and is simply absent from the derived set; the
  others are kept.
- *Excluded trials are not computed.* Include one again (or add a trial) and the
  derived set does not gain it: the core can compute only what is missing, with
  the stored recipe (`refresh_trial_map`), but no viewer action or batch step
  calls it yet. Apply the operation through the source set again instead.

**Re-tuning.** Changing the parameters of one result of a derived set is a choice
of three: **all trials** (the recipe changes, every result is re-made in place),
**this trial only** (a recorded *override* — the set is then marked *mixed
parameters*, and anything averaged from it says so), or **a new item** outside the
set. A trial cannot be re-tuned into something the other trials are unlike: an
override that would change the result's kind, spatial grid, channels or decay
axis is refused, naming what differs, and that trial is put back as it was. What
it may change is what trials are allowed to differ in anyway — how long the
result runs, how fast it is sampled, and the extent of a computed axis.

**Trial Stats — averaging across trials.** Mean, SEM, SD, median, sum and *n*
across the trials in play, element by element; one result item per statistic,
under the set. Use it on a set of results (the fitted parameters of every trial
are the same size) or on raw movies. Samples that are NaN are skipped for that
element, and *n* is per element. Each result's note lists the trials that went in,
those left out and any trial made with its own parameters. Exclude a trial
afterwards and the results are marked out of date; Refresh re-averages them.

**When the trials' axes do not line up.** Repeats rarely match exactly: one trial
ran longer, a correlator's lag ladder stopped at its own data end, a histogram
reached its own largest count, a recording was sampled at another rate. Averaging
those *by position* — first point with first point — is wrong, because point 7 of
one trial is not point 7 of another.

Trial Stats lines them up **by axis value** instead: it builds a common axis from
all the trials, interpolates each onto it, and outside a trial's own range that
trial simply does not count — so `n` falls there and tells you how many trials
reached that point. This is the same method as `average_multiple_traces.m`.

It happens by itself (`align = auto`): trials that share an axis are averaged
straight through, and trials that merely ran for different lengths at one rate
need no resampling either. `t_extent` still chooses the reach — `longest` spans
every trial, `shortest` only what they all cover — and `interp` chooses how a
trial is carried between its own samples (`linear` by default; `nearest`,
`previous` or `next` for step-like data where an in-between value never occurred).
Only one axis may differ; if two do, Trial Stats says which two rather than
guessing. Whenever it resamples, the result's note says so. **An axis with no
step** — an item with no frame time, or a DiffusionMap / FluxMap result of one —
has no values to line up by, and its samples are lined up by index (1.0.2: such
trials of different lengths averaged to a single frame) — whatever *align* and
*t_extent* say, and the mean has no frame time either (1.0.3: *shortest* or
*align: axis* wrote 1 ms a frame on it). A set that mixes trials **with** a frame
time and trials **without** one is refused, the two trials named — their frames
have no common clock — unless *align* is *index* (1.0.3: a trial's frame k was
averaged with another's interpolated at "k ms").

## In the viewer

**Making a set.** Select the trials in the data tree (Ctrl/Shift-click, the
rubber band, or the name/`#index` search box), right-click → **Make a trial set
from these N items…**. The name is suggested from what the names have in common
(`cell3_t1`, `cell3_t2`, … → `cell3_t_trials`; renamed `cell3_trials` in the
example below); the items are neither copied nor moved. If one of them does not
match the others it is refused, naming it and the reason. To add more later, select them and right-click → **Add these N items to
trial set ▸**.

**The set in the tree.** A set is its own node, not an ancestor of its trials —
so it is drawn with one **reference row** per member, under any sets derived from
it:

```
cell3_trials   [2 of 3 trials]
  cell3_trials_bin_x2   [2 of 2 trials]  ⚠ mixed parameters
    ☑ #1  cell3_t1_bin_x2  [Intensity Image]
    ☑ #3  cell3_t3_bin_x2  [Intensity Image]   ⚠ re-tuned
  ☑ #1  cell3_t1  [Intensity Image]
  ☐ #2  cell3_t2  [Intensity Image]
  ☑ #3  cell3_t3  [Intensity Image]
```

The header says how many trials are **in play**, and warns when they were not all
made the same way. A reference row is not the item: the item keeps its own node,
with its own ancestry, elsewhere in the tree. Clicking a row still shows that
trial, and double-clicking activates it, but Delete and Export are offered on the
item's own node, where you would expect them.

**The tick box is the exclusion flag** for that set. Untick to leave a trial out
of everything computed over the set; the data item is untouched and the numbers do
not move. A trial excluded in the set a derived set came from is shown greyed with
its box **disabled** — it can only be re-enabled where it was excluded.

**Right-click a reference row** for: show in Column A or B, select the item in the
tree, include/exclude this trial, remove the trial from the set (the item stays,
the number is retired), and the register.

**Right-click the set** for the register, include/exclude every trial,
**exclude trials by a rule…**, and renumber (which asks first — it is the one
thing that moves trial numbers).

**Excluding by a rule** *(§3.6 increment 59d)*. Kai (2026-09-30): "some
automation is good. the user can modify after, but saves time." On a set of
results — one value per parameter, as PSDiffusion2D's `_psdiff2d` or a fit's
parameters — **Exclude trials by a rule…** picks a parameter, a test and a
value, and previews which trials in play would go and why ("#3 — quality 8 has
bit(s) 28"). **Exclude** unticks them; each is an ordinary exclusion of this
set, so the register says `no` and you can tick any of them back. The entry is
greyed on a set whose members carry no result parameters (movies, say).

| test | excludes when |
|---|---|
| has any of the bits | the value, as a whole number, has any of these bits (a bit mask such as PSDiffusion2D's `quality`) |
| is above / is below | the value is a number over / under the threshold |
| is not a number | the value is NaN (a fit that did not determine it) |

**On the item itself.** The Metadata panel lists `member_of_…` for every set the
item belongs to, with its trial number, whether it is excluded (and whether that
came from a source set), and its parameters if it was re-tuned. Without it there
is no way to tell from an item that it is trial #7 of anything.

**Applying an operator or analyser to a set.** Select the set and open any
operator or analyser as usual. Because a set holds no data of its own, the dialog
**targets its first trial in play** — the header says which, and the picture, the
preview, Calculate and the ROI controls are all that one real trial, so you tune
on something you can see. The Apply button then reads **"Apply to all N trial(s)"**,
and pressing it runs the operation through every trial in play: one ordinary
result item per trial, plus the derived set. A progress window names each trial
and can be cancelled; trials computed before you cancel are kept. If a trial
fails, it is named and left out and the others stand. (A Calculate preview is that
one trial's result, so Apply discards it and computes them all properly.)

Showing a set shows its first trial in play, not a blank panel.

**Stepping through the trials.** With any trial of a set displayed, **Alt+←** and
**Alt+→** (also Operator ▸ Trial sets) move the panel to the previous or next
trial in play, naming it in the status bar. Excluded trials are skipped. An item
in two sets keeps walking the set you started in. Put one trial in Column A and
step Column B to compare.

**Re-tuning one trial — the three-way Apply.** Open a result that is one trial of
a derived set (double-click it, or Alt+double-click to re-open the operation that
made it), change the parameters, and Apply asks which you mean:

| Choice | What happens |
|---|---|
| **Apply to all trials** | the set's recipe changes and every trial of the set is re-made (an excluded one too); the set stays uniform |
| **This trial only** | recorded as that trial's own settings; the set is marked *mixed parameters* and anything averaged from it says so |
| **Apply — new item** | an ordinary item outside the set; the set is untouched |

If some trials already have their own settings, "all trials" asks whether to keep
them on top of the new recipe or clear them. "This trial only" is refused when the
result would stop matching the other trials (see above).

> **Status (Stage 13 S4b).** All of it is in, headless and in the viewer (except
> refreshing a derived set, above), and every registered operation has now been measured through a trial set: the
> results of a mapped operation can be averaged.
>
> One thing to know about operations that decide something *from the data* — an
> alignment reference, an adaptive bin map, a reconstructed output grid. Each
> trial is treated **individually**: `Align` through a set steadies every
> trial against its own reference, so the trials end up internally steady but not
> aligned to each other. To align the trials to one another, append them into one
> item, align that, and work from it. The macro clock of the photon-stream
> analysers (MCS, FCS, FCCS, FLCS, FLID, PCH, FIDA and the rest) is the exception
> that IS shared across the set, because otherwise each trial lands on its own
> time base and the results cannot be averaged at all.
>
> One cosmetic thing to know: re-tuning does not rename. "Apply to all trials"
> with different parameters leaves the trials and the derived set under the names
> they were given when they were made (`…_bin_x2` even if the recipe is now
> `bin_x=3`) — the same as re-tuning any other result in place. The register's
> `params` column is what tells you the truth.

## Batch parameters

```json
{ "op": "MakeTrialSet", "params": { "set_name": "bouton 3", "regex": "_trial[0-9]+$" } }
{ "op": "EditTrialSet", "params": { "set_regex": "^bouton 3$", "exclude": [3, 7] } }
{ "op": "EditTrialSet", "params": { "set_regex": "_psdiff2d", "exclude_where": [{ "param": "quality", "bits": 28 }] } }
```

**MakeTrialSet** — `set_name`; the usual lane selectors `regex`, `indices`,
`index_range`, `invert` (omit all to take every item in the lane; trial sets
already in the lane are never taken). In the lane the set then **stands for its
members**: they leave the lane (not the session) and the following steps act
through the set.

**EditTrialSet** — `set_regex` (which set(s); omit for every set in the lane);
`exclude`, `include`, `remove` take **trial numbers**, not lane positions;
`renumber` is applied last. A trial number that is not in the set, or no
matching set, fails the step — a step that silently did nothing would look like
one that worked. `exclude_where` (1.1.0, 59d) is a list of rules on the
members' results, each `{"param": name, test}` with exactly one test —
`"bits": n`, `"above": x`, `"below": x` or `"nan": true`; a trial in play
matching ANY rule is excluded (after `exclude` / `include`), and the step
prints which trials and why. A member without that parameter, or with more
than one value of it, fails the step and nothing changes.

In a set made by applying an operation through another set, a trial excluded in
the *source* set shows as `no (inherited)` and can only be included again there.

**In a pipeline.** A trial set met by an ordinary step is mapped through — **one
step, however many trials** — and the derived set(s) flow on in its place; a
reduce step (`TrialStats`) takes the set itself, and so does a step whose
parameters make it pool the set's trials (PSDiffusion2D's `group_average` or
`pool_trials`, 0.9.165): it runs once, on the set, not once per trial — and a lane that holds the set's trials
too (a file lane, as `fimas run` makes of a session file) passes them on, taken with their set (0.9.169). A trial set from the session can
be a lane input: its members travel with it and the results attach to the
original trials (no copies). A set edited by a step merges as a new set — a
pipeline never changes its inputs.

```json
{ "op": "MakeTrialSet", "params": { "set_name": "bouton 3" } }
{ "op": "Bin",          "params": { "bin_x": 2, "bin_y": 2 } }
{ "op": "TrialStats",   "params": { "stats": ["mean", "sem", "n"] } }
```

**TrialStats** — `stats` (any of `mean`, `sem`, `sd`, `median`, `sum`, `n`;
default mean, sem, n) and `t_extent` (`longest` — default — or `shortest`).
Members must be image data; bin photon / point tables first.

<!-- examples:begin MakeTrialSet -->
## Worked examples on the template data kit: MakeTrialSet

No worked example on the kit yet.

<!-- examples:end MakeTrialSet -->










<!-- parameters:begin MakeTrialSet -->
## Parameter reference: MakeTrialSet 1.0.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `index_range` | array of array | none |  | Inclusive 0-based [lo,hi] position ranges |
| `indices` | array of integer | none |  | 0-based positions in the lane to take |
| `invert` | boolean | `false` |  | Take the NON-matching items instead |
| `regex` | string | none |  | ECMAScript regex, searched anywhere in the item name; omit to take every item in the lane |
| `set_name` | string | `"trials"` |  | Name of the new trial-set item |
<!-- parameters:end MakeTrialSet -->

<!-- examples:begin EditTrialSet -->
## Worked examples on the template data kit: EditTrialSet

No worked example on the kit yet.

<!-- examples:end EditTrialSet -->










<!-- parameters:begin EditTrialSet -->
## Parameter reference: EditTrialSet 1.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `exclude` | array of integer | `[]` |  | Trial NUMBERS to exclude (the data items are untouched) |
| `exclude_where` | array of object | `[]` |  | Exclude the trials in play whose result matches ANY rule: {"param":"quality","bits":24}, {"param":"D_rel_se","above":0.25}, {"param":"chi2_red","below":0.5}, {"param":"D_iso","nan":true} (the member's PARAMETER axis, one value each). The user can include them again |
| `include` | array of integer | `[]` |  | Trial NUMBERS to include again |
| `remove` | array of integer | `[]` |  | Trial NUMBERS to drop from the set; the numbers are retired, the data items stay in the session |
| `renumber` | boolean | `false` |  | Compact the trial numbers to 1..n in list order (applied last). Everything derived from the set goes out of date |
| `set_regex` | string | none |  | Which trial set(s) in the lane, by name; omit for every trial set in the lane |
<!-- parameters:end EditTrialSet -->

<!-- examples:begin TrialStats -->
## Worked examples on the template data kit: TrialStats

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`x01_trial_set.fimas`, item `trials`** (three trials of one experiment (event movies, the third shorter) and the trial set that groups them)

```json
{}
```

the mean movie across the three trials (the third is shorter). It returns: the number of items it gives = 3 (within 3).

<!-- examples:end TrialStats -->










<!-- parameters:begin TrialStats -->
## Parameter reference: TrialStats 1.0.3

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `align` | string | `"auto"` | `auto`, `index`, `axis` | How trials are lined up. auto = by index when they share the axis, by axis VALUE when one axis differs (a longer trial, a correlator ladder that stopped early, another sampling rate). index = element k of every trial together, whatever its axis says. axis = always by value. |
| `interp` | string | `"linear"` | `linear`, `nearest`, `previous`, `next` | Value alignment: how a trial's samples are carried onto the common axis between its own two neighbours. linear as in average_multiple_traces.m; nearest/previous/next for step-like data where an in-between value never occurred. |
| `stats` | array of string | `["mean","sem","n"]` | `mean`, `sem`, `sd`, `median`, `sum`, `n` | Which statistics to compute; one result item each |
| `t_extent` | string | `"longest"` | `longest`, `shortest` | Trials of unequal extent: longest = out to the longest (the tail is averaged over fewer trials, n says how many); shortest = only what every trial covers |
<!-- parameters:end TrialStats -->

<!-- speed:begin MakeTrialSet -->
## Speed and threads — MakeTrialSet

**Manages the items of a batch lane** — it groups the matching items into a set; nothing is computed, so Settings ▸ Performance ▸ Threads does not change it.
<!-- speed:end MakeTrialSet -->

<!-- speed:begin EditTrialSet -->
## Speed and threads — EditTrialSet

**Manages the items of a batch lane** — it excludes, includes, removes or renumbers trials; nothing is computed, so Settings ▸ Performance ▸ Threads does not change it.
<!-- speed:end EditTrialSet -->

<!-- speed:begin TrialStats -->
## Speed and threads — TrialStats

**Runs on one core** — the statistics, element by element, on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end TrialStats -->

## Design & implementation

*(v1.0.0 — Stage 13 S1, 2026-09-21; TrialStats 1.0.1 — increment 74: an item that is not a trial set refused with a reason; TrialStats 1.0.2 — Stage 4 increment 172, the review of 168: an axis with no step lined up by index; TrialStats 1.0.3 — Stage 4 increment 176, the review of 172: by index whatever align and t_extent say, the mean with no frame time; a mix of trials with and without a frame time refused unless align index)*

- Payload `TrialSet` (`items/trial_set.h`): ordered `{item, uuid, trial_no,
  enabled}` + `next_trial_no` (never decreases except by renumber) + `source_set` / `recipe` for
  derived sets. Held in `FIMSDataItem::data` (variant alternative appended;
  category `GROUP`).
- **Membership is a reference, not ancestry**: no `parent_ids` / `child_ids`
  link, so a set neither blocks deleting a member nor is drawn under member #1.
  `DataStore::sets_of`, and `DataStore::remove` takes a deleted item out of its
  sets. **Staleness passes through membership**
  (`DataStore::mark_descendants_stale`): a member changed ⇒ what was computed
  from its sets is out of date; sibling trials' own results are not; a set item
  itself is never flagged.
- Every edit **replaces** the payload (copy → edit → swap): snapshot copies of
  the store (autosave) share the old one.
- On disk: one JSON string dataset `trial_set` in the item group — additive
  (`FIMAS_SESSION_2.7` / `ITEM_1.5` / `SUBTREE_1.3`). Members are keyed by
  **uuid**; `DataStore::resolve_trial_sets()` re-points them after a session or
  subtree load, and `io::add_imported_items` after an item import (and
  `import_subtree` for its own items) — among the import's own items first, by the
  id and uuid the file gave each, then the session's. A second copy of an item the
  session holds (a file imported twice) is given a uuid of its own, and its set
  names it; so each set keeps its own copy's trials through a session saved and
  reopened, an Import Subtree beside them, and the store exported and imported
  again *(0.9.119; Kai, 2026-11-25: "new id")*. A session saved by 0.9.118 or
  older with two copies keeps each set's own: a member whose recorded id still
  carries its uuid stays. Every import route takes it: File ▸ Import,
  drag-and-drop, Import Subtree, ImportItems, a batch file lane, the command line
  *(0.9.118; until then an item import kept the exporting session's ids, and the
  set named the session's items under them)*. In a batch lane, which holds its
  file and never the session, a set whose trials are not in the file says so in
  the log and goes on with those it has *(0.9.119)*. A member whose item is not present keeps its
  number and reads `missing`. A build that predates trial sets opens such a
  session with the set as an empty group item (and loses the set if it re-saves).
- The two ops are `Set`-arity directives: they record no graph node.
- **Map** (`ops/trial_map.h`, v S2): `apply_through_set` — per member an ordinary
  single-input node (irreversible: the op's own `execute`; reversible:
  `OperationGraph::apply_branched`, the dialog's "Create new item" lifted into
  core), one derived set per output (`recipe.map_id` ties the siblings,
  `output_index` says which). `OperationPlugin::resolve_shared()` /
  `shared_param_keys()` are the shared-context hooks (default: nothing shared);
  `trial_mode()` = Map | Reduce, and `trial_mode_for(op, params)` the step's own:
  Reduce where the schema's top-level `x_trial_reduce_when` names a boolean
  parameter that is on (0.9.165 — PSDiffusion2D's `group_average`, `pool_trials`);
  the lane runs such a step on the set, `apply_through_set` refuses it.
  `refresh_trial_map` computes missing trials with
  the stored recipe. `trial_override_one` stores the override as a DIFF on the
  membership (all sibling sets) and re-makes the child in place;
  `trial_reapply_all` re-makes every child in place. "In place" = the node's
  parameters are replaced and `refresh_item` absorbs the re-run — which since S2
  handles **multi-output recipes** (every output replaced positionally) and a
  **trial-set input** (ready when its members in play are).
- As built, *mixed parameters* is recorded on the membership rather than derived
  by comparing node parameters (an op may rewrite the parameters it records —
  `PSDiffusion` forwarding to `PSDiffusion2D` does — and every trial would then
  read as overridden).
- `TrialStats` streams the members into running sums (TEMPORAL is the outermost
  storage axis, so a shorter trial is a prefix); only `median` holds all trials.
- **Rules** (59d): `TrialRule` {param, test Bits / Above / Below / NaN, value}
  in `items/trial_set_ops.h`; `trial_rule_matches` (the dry run: the members in
  play matching any rule, the first matching rule as the reason — all or
  nothing when a member cannot be read), `trial_set_exclude_where` (the same,
  then one copy → edit → swap of the payload, descendants stale),
  `trial_rules_from_json` (the batch face). EditTrialSet 1.1.0 calls them for
  `exclude_where`; the viewer's `TrialRuleDialog`
  (`tools/fimas_viewer/src/trial_rule_dialog.{h,cpp}`, from the set node's
  menu) previews with the first and applies with the second.
- Tests: `tests/core/test_trial_set.cpp` (18), `tests/core/test_trial_map.cpp` (22); the
  PSDiffusion2D trials test excludes by `exclude_where` and re-pools.
