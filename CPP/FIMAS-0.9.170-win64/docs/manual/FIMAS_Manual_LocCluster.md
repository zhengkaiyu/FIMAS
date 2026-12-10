# Cluster Localisations (LocCluster)

**A placeholder (0.1.0) for the LOCSUPRES work.** LocCluster groups the rows of
a localisation table — single-molecule positions from a super-resolution
acquisition, held as a point table — into clusters, and describes each cluster.
It runs and is tested, but it is the first borrow of the MATLAB localisation
tools ([LocSupRes](https://github.com/zhengkaiyu/LocSupRes)), not the finished
analysis: that work — possibly several analysers — is still to be done against
the MATLAB original (Kai, 2026-10-14: "a original place holder for LOCSUPRES …
designed for scatter table data. This require substantial work"). It is in the
menu at the lowest version number, by the rule for operations built for a
future implementation.

## At a glance

**What it is for.** Finding the clusters in a cloud of localisations (DBSCAN,
or the MATLAB tool's median-linkage clustering for validation), merging the
repeated appearances of one blinking molecule first if asked, and giving one
row per cluster: where it is, how many localisations and molecules it holds,
how large it is, when it was seen, and which cluster of another channel is
nearest.

**When to use it — and when not.** On a point table with x and y columns (a
Bruker / Vutara particle export, or any localisation table brought in as
points). Not on an image or a photon list: an image has no localisations (find
point sources with [PSLocalisation](FIMAS_Manual_PSLocalisation.md)), and a
photon list becomes points with [Photons → Points](FIMAS_Manual_SpcToScatter.md)
— whose rows are photons, not molecules. Because the operation is unfinished,
check a result against the MATLAB tool before relying on it.

**Choosing the parameters.** `eps` is the one that matters: the neighbourhood
radius in the table's coordinate unit (the MATLAB `localdist` / 2) — about the
size of the structures you expect, never below the localisation precision.
`min_pts` (DBSCAN's core-point count) and `min_cluster_size` (a cluster is kept
when it has MORE localisations than this) decide what is noise. `blink_dist`
(0 = off) and `blink_gap` merge one molecule's repeated appearances before
clustering. `per_channel` clusters each channel on its own. `mode: matlab` is
for checking against the original on small tables only (it refuses above
`matlab_max_points`).

**What you get, and how to read it.** Two items on one node:
`<item>_clustered` — the table with a `cluster` column (−1: noise, or in a
cluster too small to keep) — and `<item>_clusters`, one row per cluster: its
precision-weighted centroid, the number of localisations and of molecules, the
radius of gyration, the convex-hull area, the first and last time (in frames
when the table has a `frame` column), the mean precision and the nearest-neighbour-cluster link. Lengths are in the table's
coordinate unit; the note says so when the pixel scale was assumed.

## In detail

**DBSCAN** (`mode: dbscan`, the default) is grid-accelerated, so it scales to
large tables: a point with at least `min_pts` molecules within `eps` is a core
point, clusters are the connected core points and their neighbours, everything
else is noise.

**Median linkage** (`mode: matlab`) reproduces the agglomerative clustering of
the MATLAB tool, for validation. It is O(N²) in memory by nature and refuses when
the molecules clustered together (each channel's, with `per_channel`) number
more than `matlab_max_points`, instead of running out of memory.

**Multi-blink merge.** With `blink_dist` > 0, appearances within that distance
that chain in time — each within `blink_gap` of the one before — are merged
into one molecule before clustering, so a molecule seen in five frames counts
once. The time is the column named `frame` when the table has one (so
`blink_gap` is in frames for a Bruker table), else `T`; with neither, the merge
is skipped and the note says so.

**Precision weighting.** With `use_precision` and `UncertaintyOf-x` / `-y`
columns in the table, centroids and merges weight each localisation by
1 / precision²: a badly localised member barely moves its cluster.

**Channels.** With `per_channel`, spatially overlapping clusters of different
channels stay separate, and the nearest-neighbour-cluster link prefers a
cluster of another channel — a first colocalisation measure.

## The three data kinds

- **Scatter**: the input kind — a point table with x and y columns (z, a time
  column, a channel column and the precision columns used when present).
- **ND**: not accepted (an image has no localisations).
- **SPC**: not accepted (convert to points first; the rows are then photons).

**Batch:** `{"eps": 0.1, "min_pts": 3, "min_cluster_size": 10}` — every
parameter has a default.

<!-- parameters:begin LocCluster -->
## Parameter reference: LocCluster 0.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `blink_dist` | number | `0.0` |  | Multi-blink merge radius (0 = off): appearances within this distance chaining in time merge into one molecule first |
| `blink_gap` | number | `1.0` |  | Maximum dark time between chained appearances (time-column units) |
| `eps` | number | `0.1` |  | Neighbourhood radius / hierarchical cutoff, coordinate units (MATLAB localdist/2) |
| `matlab_max_points` | integer | `4000` |  | Refusal cap for mode=matlab (O(N^2) memory by nature) |
| `min_cluster_size` | integer | `10` |  | Keep clusters with MORE than this many localisations (MATLAB semantics) |
| `min_pts` | integer | `3` |  | DBSCAN core-point threshold (molecules within eps) |
| `mode` | string | `"dbscan"` | `dbscan`, `matlab` | dbscan = grid DBSCAN (scales); matlab = faithful median-linkage agglomerative (validation; capped) |
| `per_channel` | boolean | `true` |  | Cluster each channel independently; the nnc link then prefers a different channel (colocalisation) |
| `use_precision` | boolean | `true` |  | Weight centroids/merges by 1/precision^2 when UncertaintyOf-x/y columns exist |
<!-- parameters:end LocCluster -->

<!-- examples:begin LocCluster -->
## Worked examples on the template data kit: LocCluster

No worked example on the kit yet.

<!-- examples:end LocCluster -->

<!-- speed:begin LocCluster -->
## Speed and threads

**Uses the threads for part of its work** — DBSCAN's neighbour searches are shared among the threads; the merge and the summary run on one core.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: DBSCAN of a million localisations: 1.76 s on one thread, 0.79 s on 14 (2.2×). On a workstation with 16 cores (32 hardware threads): 1.52 s on one thread, 0.58 s on 32 (2.6×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end LocCluster -->

## Design & implementation

*(§3.9 increment 5, the LOCSUPRES borrow; v0.1.0 — a placeholder by ruling in
increment 93; this page in 103, the beta's documentation)*

- The engine is `scatter/loc_cluster.h` (`LocClusterParams`, DBSCAN on a grid,
  the median-linkage mode, the blink merge, the per-cluster summary); the
  operation wraps it for a point table and gives the two children on one node
  with the run note on both.
- Tests: `test_loc_cluster` — DBSCAN separates two blobs and flags sparse
  points as noise, centroids on the blob centres; precision weighting; one
  blinking molecule merged to one; median linkage groups the same blobs and
  refuses above its cap; per-channel clusters and the cross-channel link; the
  hull area of a unit square; the operation's two children and its note (and,
  since 100, the note of an assumed pixel scale).
- What is left (the LOCSUPRES work): go through the MATLAB tools on GitHub,
  decide the analysers they become, and redo this one against them.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
