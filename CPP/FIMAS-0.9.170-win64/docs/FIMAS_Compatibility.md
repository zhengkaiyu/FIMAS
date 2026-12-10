# FIMAS format & session compatibility

**The promise (the beta, 0.9.0 — and every 0.2.x build before it): FIMAS reads every file it has ever written.**
A session, item export (`.fimas`) or subtree saved by any stamped FIMAS build
— the first stamp shipped 2026-06-04 — opens in the current build with values,
calibration, names, notes, ancestry (a session's or a subtree's; an item
export carries none) and (where the format carried one) the operation graph
intact. Forward compatibility is not promised: a file written by a **newer
major** format is refused with *"written by a newer FIMAS … update FIMAS to
open it"* rather than half-loaded.

This document is the compatibility statement that ships with the beta.
Verified in Stage 3 §3.12 (2026-08-28); `test_format_compat` pins it in every
test run from here on.

---

## 1. The format stamps, and what each added

Every FIMAS HDF5 file carries a `format_version` root attribute. Readers
branch on it and **never drop support for an older version** (CLAUDE.md
standing rule). Minor bumps are **additive**: readers presence-check what they
read, so an older file simply lacks the newer groups/attributes and loads
without them.

| Stamp | First written | Introduced with |
|---|---|---|
| `FIMAS_SESSION_1.0` | 2026-06-04 | graph-less session (2-arg `save_session`; still written today by that overload) |
| `FIMAS_SESSION_2.0` | 2026-06-04 | the operation graph (`op_graph` group) |
| `FIMAS_SESSION_2.1` / `ITEM_1.1` | 2026-06-10 | Femtonics typed aux/scanline/mirror metadata |
| `FIMAS_SESSION_2.2` | 2026-06-12 | session additions of that week |
| `FIMAS_SESSION_2.3` / `ITEM_1.2` / `SUBTREE_1.1` | 2026-06-22 | mid-June additions |
| `FIMAS_SESSION_2.4` | 2026-06-30 | end-June additions |
| `FIMAS_SESSION_2.5` / `ITEM_1.3` / `SUBTREE_1.2` | 2026-08-21 | the ScatterTable payload (point tables, the third data kind: a `scatter` group in the item; readers presence-check) |
| `FIMAS_SESSION_2.6` / `ITEM_1.4` | 2026-08-25 | ScatterTable constant columns / relations (additive read) |
| `FIMAS_SESSION_2.7` / `ITEM_1.5` / `SUBTREE_1.3` | 2026-09-21 | **trial sets** — one JSON string dataset `trial_set` in the item group (member uuids, persistent trial numbers, flags, recipe). A build that predates it finds no nd / spc / scatter payload and loads the item as an empty `GROUP` item; it does not fail the session (verified with the 2.6 era reader), but it drops the set if it re-saves |

Related version gates outside the HDF5 stamps:

- **Macros** (`.fimas_macro.json`): `"fimas_macro": 1` since the format
  existed; a newer number is refused with *"macro version N is newer than
  this build supports"*.
- **Legacy MATLAB FIMAS** (`.fim`): a v7.3 file is read, and so is a v5 file
  whose data items the hand parser finds (`fim_v5_loader.cpp`); a file that
  yields nothing is refused with a message that points at re-exporting via
  MATLAB (`data_export.m` → `.edf`).
- **Unstamped files**: sessions written by dev builds before 2026-06-04
  carry no `format_version` and are refused as "not a FIMAS session file".
  None are known to exist outside development machines.

## 2. How this was verified (§3.12, 2026-08-28)

**Real files.** Three real sessions from June 2026 open exactly on the
current build: `sample_data/test_mes_set.fimas_session` and
`scan_reconstruct.fimas_session` (both `SESSION_2.2`, 27 Femtonics MES items
each), and `12.06.26.test.fimas_session_KYZ.fimas_session` (`SESSION_2.2`,
**146 items + 78 operation-graph nodes** — the graph replays). The 2.8 GB
`12.06.26.test.fimas_session` (`SESSION_2.1`) is covered by the synthetic
2.1 fixture below; open it interactively before the release for a belt-and-
braces human check.

**Era-writer fixtures.** For every other stamp, the writer OF THAT ERA was
checked out from git history, built, and used to write a small fixture with
known values — real old writers, not restamped modern files:

| Era commit | Date | Wrote |
|---|---|---|
| `a6f08e3` | 2026-06-07 | SESSION_1.0 + 2.0, ITEM_1.0, SUBTREE_1.0 |
| `f961572` | 2026-06-12 | SESSION_2.1, ITEM_1.1 |
| `5e3f420` | 2026-06-22 | SESSION_2.3, ITEM_1.2, SUBTREE_1.1 |
| `ed20740` | 2026-08-21 | SESSION_2.4 |
| `3b86392` | 2026-08-22 | SESSION_2.5, ITEM_1.3, SUBTREE_1.2 |
| `c776ac7`+S0 | 2026-09-21 | SESSION_2.6, ITEM_1.4 (SUBTREE stayed 1.2) |

(`+S0`: that commit with Stage 13's first slice, S0, as `test_format_compat.cpp`
records the writer.)

Each fixture holds the same two 4×4 items with exact expected values
(`nd_a(x,y) = x + 4y`, `nd_b = 100 + x + 4y`, dX = dY = 0.7 µm, a note, and
nd_b as nd_a's child). The current reader reproduces every value, the
calibration, the note and the ancestry (of the ten session and subtree
fixtures; an item file carries none) for **all 15 fixtures**. They are
committed under `tests/data/compat/` (~285 KB) and `test_format_compat`
re-checks them on every test run — if a change ever breaks an old stamp,
ctest says so the same day.

**Exports.** TIFF / ASCII / CSV / `.fimas` round-trip values exactly — that
is §3.1's fingerprint harness (order-sensitive quantised hash), pinned by
`test_export_roundtrip`, plus the Beta Checklist's human reopen.

## 3. Standing policy (proposed — ratify at beta)

1. **Read-forever:** every stamped format version ever shipped stays
   readable. Dropping one requires a deliberate, documented decision and a
   major-version bump of the stamp — not a refactor side-effect.
   `test_format_compat` is the tripwire.
2. **Additive minors:** a minor bump may only ADD groups/attributes; readers
   presence-check. Anything that moves or reinterprets existing data is a
   MAJOR bump.
3. **Refuse newer majors loudly:** never half-load (in force since §3.11 —
   `stamp_too_new`, `session_preflight`).
4. **A new stamp lands with a fixture:** when a stamp is bumped, add that
   era's fixture to `tests/data/compat/` before the next release, so the
   read-forever promise stays executable. (The just-retired writer can
   produce it at the bump commit itself.)
