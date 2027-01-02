---
name: Vidya Documentation Health
description: Living state of doc currency in the vidya repo — fresh / stale / dated-artifact / open-question, refreshed as docs are touched
type: state
---

# Documentation Health — vidya

> **Last refresh**: 2026-12-28 (v3.0.3, and v3.0.2 the same day). Before that, 2026-12-25 (v3.0.1), and 2026-10-28 (the v3.0.0 reorganization, then the v2.9.6, v2.9.5, v2.9.4, v2.9.3 and v2.9.2 ships; the 2026-10-27 roadmap cleanup and v2.9.1 ship below them). Before that, 2026-10-23 (v2.9.0, plus the 2.8.7 and 2.8.6 blocks from the same day). 2.8.5 shipped without a sweep, so its state was back-filled in the 2.8.6 block.
>
> **Previous refresh**: 2026-05-16 (v2.7.1 ship — first scaffold + first sweep + standards-conformance pass). **Sweep fixes**: `BENCHMARKS.md` (v2.1.0 / 35 topics → v2.7.1 / 74 topics), `docs/usage.md` (added `code` + `serve`, 36 → 74 topics), `docs/sources.md` (Cyrius row added), `docs/development/learning-paths.md` (5 → 12 paths, 65 verified topic IDs). **Standards-conformance additions**: `CODE_OF_CONDUCT.md` (required), `docs/adr/` tier (template + README + 2 ADRs covering Rust→Cyrius port and vyakarana streaming migration — the latter retires `content-expansion-2026-04-08.md` into ADR 0001), `docs/architecture/README.md` (index), `docs/guides/getting-started.md` (zero-to-CLI), `docs/examples/README.md` (placeholder for consumer-integration examples), `docs/development/state.md` (volatile-state ledger — cyrius pin moved out of CLAUDE.md per first-party-documentation §"CLAUDE.md"). | **Refresh cadence**: when docs are touched, update the affected row.
>
> **Scope**: This repo only (`vidya`) — root-level files (README, BENCHMARKS, CHANGELOG, CLAUDE.md, CONTRIBUTING, SECURITY, VERSION) plus `docs/`. Cross-repo state (cyrius pin, sakshi/vyakarana versions, zugot recipe) is tracked in [`development/roadmap.md`](development/roadmap.md) and the relevant section of [`CHANGELOG.md`](../CHANGELOG.md), not here.
>
> **Convention adopted from cyrius/agnosticos** (2026-05-16): pattern from `cyrius/docs/doc-health.md` (which adopted it from `agnosticos/docs/doc-health.md`). Vidya's doc tree is ~14 markdown files (vs cyrius's ~81 and agnosticos's ~265) so the tier structure here is leaner — no ADRs, audits, FFI, issues/proposals subdirs at this scale.

This is a **ledger**, not a one-time audit. Rewrite-in-place as docs change.

---

## 2027-01-02 (v3.0.6) — cyrius 6.8.9

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 3.0.6 entry. |
| `BENCHMARKS.md` | 3.0.5 against 3.0.6. The comparison with other languages is still that of cyrius 6.8.7. |
| `content/cyrius/` | The reference at cyrius 6.8.9 (18 files). |
| `docs/sources.md`, `docs/architecture/overview.md`, `docs/development/state.md`, `docs/development/roadmap.md` | Pin, sizes, folds. |

## 2027-01-01 (v3.0.5) — cyrius 6.8.8

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 3.0.5 entry. |
| `BENCHMARKS.md` | 3.0.4 against 3.0.5, plain and optimized. The comparison with other languages is still that of cyrius 6.8.7. |
| `content/cyrius/` | The reference at cyrius 6.8.8 (22 files). |
| `docs/sources.md`, `docs/architecture/overview.md`, `docs/development/state.md`, `docs/development/roadmap.md` | Pin, sizes, folds. |

## 2026-12-30 (v3.0.4) — cyrius 6.8.7, and Cyrius beside five languages

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 3.0.4 entry. |
| `BENCHMARKS.md` | 3.0.3 against 3.0.4; the comparison with other languages measured again, with Zig and Go. |
| `content/cyrius/language/comparisons.cyml`, `language_comparison.html` | The same figures, for the website. |
| `docs/sources.md`, `docs/architecture/overview.md`, `docs/development/state.md`, `docs/development/roadmap.md` | Pin, sizes, folds. |

## 2026-12-28 (v3.0.3) — the Cyrius examples, cyrius 6.8.5

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 3.0.3 entry. |
| `BENCHMARKS.md` | 3.0.2 against 3.0.3, and why loading looks slower. |
| `docs/development/content-format.md` | How to write and check a Cyrius example quickly. |
| `docs/sources.md` | Versions; the Cyrius guide's address (it moved to `docs/guides/`). |
| `docs/architecture/overview.md`, `docs/development/state.md`, `docs/development/roadmap.md` | Pin, sizes, folds, module count. |

## 2026-12-28 (v3.0.2) — Blood

| Doc | Change |
|---|---|
| `docs/adr/0004-blood-as-a-pinned-twelfth-language.md` | New, and in the ADR index. |
| `docs/development/blood-authoring/` | New: the attempt log for Blood 0.0.25 and its README. |
| `CHANGELOG.md` | 3.0.2 entry. |
| `BENCHMARKS.md` | 3.0.1 against 3.0.2. |
| `CLAUDE.md`, `README.md`, `CONTRIBUTING.md`, `docs/usage.md`, `docs/guides/getting-started.md`, `docs/architecture/overview.md`, `docs/development/content-grouping.md` | 11 → 12 languages, 880 → 920 examples, and which topics have Blood. |
| `docs/development/content-format.md` | The Blood row, comment marker and authoring notes. |
| `docs/sources.md` | The Blood row. |
| `docs/development/roadmap.md` | The per-language CI row shipped; Blood's other 40 topics, the version-move trigger, the vyakarana grammar. |
| `docs/development/state.md` | Version, corpus, gates, sizes, the 3.0.2 line, the zugot row. |

## 2026-12-25 (v3.0.1) — the lost group, flat memory, cyrius 6.7.24

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 3.0.1 entry. |
| `docs/architecture/overview.md` | The reload's memory (two arenas), "Known limits" (nothing accumulates after warm-up; the server listens on every interface, takes any method, and waits 30 s for a silent client), the re-watch after a failed reload, `fuzz/`, test and `lib/` counts. The "last updated" line said v2.3.5. |
| `docs/usage.md` | Two `vidya code` examples used 2.x ids; the stats block lacked `Groups`; `serve 0` does not log its port, as the page said; what `serve` does with other methods and with malformed requests; the fuzz harnesses. |
| `SECURITY.md` | `vidya serve`, its `INADDR_ANY` and that it takes any method, which the file did not name; the 3.x line. |
| `docs/development/roadmap.md` | Three trigger rows shipped (leak-free reload, `/code`, sandhi's escaper); the Zig pin row removed, since CI has taken Arch's `zig` from 2.9.4 on; the other rows re-checked at cyrius 6.7.24, Zig 0.17.1 and qiskit-qasm3-import 0.6.0. |
| `docs/development/state.md` | Version, pins, sizes, gates, `lib/` count, the 3.0.1 posture line, the zugot row. |
| `docs/development/ecosystem-action-pins.md` | Status re-checked: sit and hoosh are the two left. |
| `BENCHMARKS.md` | 3.0.0 against 3.0.1. |
| `README.md`, `CONTRIBUTING.md`, `CLAUDE.md`, `docs/sources.md` | `cyrius fuzz`, the pinned corpus counts, the toolchain version. |

## 2026-10-28 (v3.0.0) — the content reorganization

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 3.0.0 entry: Breaking, Migration (all 80 ids), Added, Changed, Fixed, Performance (interleaved A/B). |
| `docs/adr/0003-grouped-content-path-ids.md` | New: groups, the path as the id, the clean break, and the alternatives (flat ids, symlinks, nesting). Indexed in `docs/adr/README.md`. |
| `docs/development/content-grouping.md` | Rewritten as the 3.0.0 spec: rules, the 14 groups (generated from the tree), adding a topic or group, the 2.x → 3.0.0 renames. The field-notes subfolder pattern kept. |
| `docs/development/content-format.md` | Directory structure, `group.toml`, `id` = path, the `topic` field removed, `related_topics` as full ids. |
| `docs/usage.md` | Topic ids, `list [group]`, `validate <group>`, the route table (adds `/groups`, `/list?group=`, `/compare`, `/languages`, which it lacked). |
| `docs/guides/getting-started.md` | Full ids in the examples; the stats block; CI described as the Arch container it has been since 2.9.4. |
| `docs/development/learning-paths.md` | Every id full and realigned; the two capstone links to `content/cyrius/` fixed (one named a `kernel/` directory that does not exist). |
| `docs/architecture/overview.md`, `README.md`, `CONTRIBUTING.md`, `CLAUDE.md`, `docs/examples/README.md` | The grouped layout, path ids, the new routes. |
| `docs/development/roadmap.md` | The 3.0.0 plan removed (shipped); "Next" holds the renderer surface and P6, named as `cyrius/<topic>`; trigger rows' paths. |
| `docs/development/state.md` | Version → 3.0.0, the 3.0.0 posture line, corpus (14 groups), gates (182 tests), binary size. |

## 2026-10-28 (v2.9.6) — P5 and the empty explanations

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 2.9.6 entry: the three P5 topics, the empty-explanation fix (loader and 64 headers), the new test, the build_systems comment. |
| `README.md`, `docs/usage.md`, `docs/guides/getting-started.md`, `docs/examples/README.md`, `docs/architecture/overview.md`, `docs/development/content-format.md` | Topic and example counts → 80 / 880. `usage.md` and `getting-started.md` still showed a 74-topic `stats` block from 2.7.1. |
| `docs/development/content-format.md` | "Explanation Extraction": line comments only, the marker per language, the first blank line ends the header, what yields an empty explanation, and the new tests. |
| `docs/development/learning-paths.md` | Every topic on a path (80 of 80): Language Fundamentals, Functional Programming & Type Theory and Build & Release added; `page_management` and `concurrent_file_access` placed in Database Internals. The stale "67 of 77" warning removed. |
| `docs/sources.md` | A Functional Programming & Type Theory section: Okasaki, Bagwell, Rust RFC 3407, the OCaml 5 effects paper and manual, Nielsen & Chuang on deferred measurement, King. |
| `docs/development/roadmap.md` | P5 removed (landed); the 3.0.0 grouping count → 44 ungrouped; trigger rows for Zig tail calls in the gate and OpenQASM `const`. |
| `docs/development/state.md` | Version → 2.9.6, the 2.9.6 posture line, corpus, gates (163 tests, 880/880), binary size; the gate-blind-spots line no longer says no OpenQASM circuit is simulated. |

## 2026-10-28 (v2.9.5) — the review's follow-ups

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 2.9.5 entry: the Cyrius array conversion and its canary verification, the three sourced OpenQASM claims, the Python literal-assert rewrite. |
| `docs/development/content-format.md` | New per-example rule: every check must be able to fail when the code it demonstrates is wrong. |
| `docs/development/roadmap.md` | The "Follow-ups from the 2.9.4 review" section removed (all three done); P5 is next. |
| `docs/development/state.md` | Version → 2.9.5, the 2.9.5 posture line, "Next". |

## 2026-10-28 (v2.9.4) — content review and language versions

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 2.9.4 entry: the language-version table, the OpenQASM 3.1 port and its equivalence proof, `qasm_check.py` and `@expect`, Python 3.15, the Arch CI container, and the review (1,134 findings by language and by kind). |
| `CLAUDE.md` | Tree comment → OpenQASM 3.1; Python row (`VIDYA_PYTHON`, 3.15); OpenQASM row (`qasm_check.py`, qasm3 + aer); the blind-spots line (circuits are now simulated against `@expect`). |
| `README.md` | Language table: Rust, Python 3.15, C (GCC 16), Go 1.27, TypeScript 7, Bash 5.3, OpenQASM 3.1. |
| `docs/sources.md` | Version column for Rust, Python, Go, Shell, Zig and OpenQASM (3.1 spec link); `stdgates.inc` replaces the bundled `qelib1.inc`. |
| `docs/development/content-format.md` | `qelib1.inc` removed from the tree; the toolchain table; the OpenQASM authoring notes rewritten for 3.1 (no `cu`, reserved names, undefined initial state, importer limits, `@expect`). |
| `docs/development/roadmap.md` | The content review replaced by its three follow-ups; a trigger row for OpenQASM `for` loops. |
| `docs/development/state.md` | Version → 2.9.4, binary size, the 2.9.4 posture line; the gates line (Arch CI, Python 3.15, OpenQASM 3.1); "Next". |

## 2026-10-28 (v2.9.3) — `serve` longevity

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 2.9.3 entry: the RSS table, the loader's sized reads (and the slower first cut), the request arena, sandhi's allocator-ignoring escaper, what is not fixed, the clock recalibration, the A/B table. |
| `docs/architecture/overview.md` | The route contract says responses allocate through `rq_alloc()`; the "Bump allocator never frees" known limit is now "What still accumulates" (reload ~9.4 MB, `/code` 29–119 KB); serve figures re-measured at 2.9.3. |
| `docs/development/roadmap.md` | `serve` longevity removed; three trigger rows added (leak-free reload on bayan, `/code` on vyakarana, back to sandhi's escaper); the loader-buffer row removed (fixed). |
| `docs/development/state.md` | Version → 2.9.3, binary size (2,945,504 B), source line counts, gate count (158), the 2.9.3 posture line; "Next" no longer lists `serve` longevity. |

## 2026-10-28 (v2.9.2) — hygiene patch

| Doc | Change |
|---|---|
| `CHANGELOG.md` | 2.9.2 entry: the field note, the index stamp and counts, the re-measured serve figures, the renderer comments. |
| `docs/architecture/overview.md` | Four figures that were taken at 60 topics, re-measured at 77 from vidya's own log lines: `load_all`, per-endpoint request latency, reload, full rescan. |
| `docs/development/roadmap.md` | The four hygiene items removed; the 3.0.0 path item names the outputs that carry a path (`/code`, `/compare`, CLI `info` / `compare`). |
| `docs/development/state.md` | Version → 2.9.2, the 2.9.2 posture line, zugot staleness (eleven releases), the field-notes-stamp loose end removed. |

## 2026-10-27 — roadmap cleanup (post-2.9.1)

| Doc | Change |
|---|---|
| `docs/development/roadmap.md` | Rewritten as future work only, 315 → 186 lines. Removed: the release-history table (CHANGELOG), current state and stats (state.md), P4, the done dep-track rows (hashmap DCE noise gone, OpenQASM grammar shipped, aarch64 cross-build fixed, bench-history audit), the per-feed-drain item (no example exceeds 21 KB), the pin-maintenance cadence and the AGNOS relationship list (CLAUDE.md and overview.md), the renderer integration status and its answered questions, and a footer stamped 2.8.2. Added items that had no roadmap entry: `serve` memory (overview.md's known limit), the stale renderer comments, the stale content-grouping spec, the loader's silent 64 KB truncation, and the field-notes verification stamp. |
| `CLAUDE.md` | The roadmap is described as future-only, and work loop step 10 removes shipped items. Two facts moved here from the roadmap: the field-notes verification stamp on a pin bump, and "not `cyrius update`" (marked not re-checked at 6.7.18). |
| `docs/development/state.md` | Three links to removed roadmap sections repointed; the "Next" line (it said 2.8.x) now gives the 2.9.x → 3.0.0 sequence. |
| `docs/architecture/overview.md` | Consumer list gains vyakarana; the serve-memory limit says "planned" instead of "no roadmap entry yet". |
| `README.md`, `docs/development/content-format.md`, `docs/adr/README.md`, ADR 0002 | Roadmap references updated. ADR 0002 gets a dated note that its drain follow-up was dropped; its decision text is unchanged. |

## 2026-10-27 (v2.9.1) — cyrius 6.7.18, vyakarana 2.10.0

| Doc | Updated for 2.9.1 |
|---|---|
| `CHANGELOG.md` | 2.9.1 entry: the two-binary output comparison (`code` colour only, 78 of 847, each change traced to vyakarana 2.9.7 or 2.9.3), the TOML lookup rename, the size split (compiler 0 / stdlib +101,216 / vyakarana +73,720), the in-place lock note, and the benchmark table with `toml_sections` isolated to bayan's code. |
| `cyrius.cyml` | `[deps]` comment gains a 6.7.18 block (folds, size split, the rename, the include-list note); the vyakarana block covers 2.9.1 → 2.10.0; the "never two cyrius commands" note re-checked at 6.7.18. |
| `CLAUDE.md` | Aggregate-scripts row: the re-resolve note re-checked at 6.7.18. |
| `docs/development/state.md` | Version, pin (the wrapper now equals the pin), binary size, `vidya_core.cyr` line count (1,573 → 1,584, stale since 2.9.0), bench note (`toml_sections`), dep rows, `lib/` count, the build-notes paragraph, 2.9.1 posture, zugot staleness (ten releases), the unbumped field-notes verification header. |
| `docs/development/roadmap.md` | Header → 2.9.1 / 6.7.18, tests 139 → 140 (stale since 2.9.0), 2.9.x row extended, "Current pin" → 6.7.18. |
| `docs/sources.md` | Cyrius pin row → 6.7.18. |
| `docs/architecture/overview.md` | Design point 5: the typed lookup names. |
| `content/cyrius/field_notes/language/stdlib_format.cyml` | `stdlib_str_to_cstr_key_migration`: the 6.7.17+ shape and 6.7.18's compile-time warning for a `Str` passed to a `cstring` key (verified with a probe: warning, and still 0 at runtime). |

**Left as written**: `content/cyrius/field_notes/index.cyml` still reads
"Verified on Cyrius 2.2 → 6.6.19". The roadmap cadence says to bump it, but
only one entry was re-verified at 6.7.18, so the range would overclaim.

## 2026-10-23 (v2.9.0) — cyrius 6.7.15

| Doc | Updated for 2.9.0 |
|---|---|
| `CHANGELOG.md` | 2.9.0 entry: the three-build output-equivalence table, the size split (compiler / stdlib / vyakarana), the `gcd` shadow, four Fixed items (the missing-`id` segfault, the 8× top-level arrays, the em dash, the log byte), and the benchmark table with its harness-free follow-up. |
| `cyrius.cyml` | `[deps]` comment gains a 6.7.15 block (folds, `math` / `unicode/`, the `gcd` shadow, the `hashmap_fast` footprint note, never two cyrius commands at once); the vyakarana block covers 2.4.3 → 2.9.1. |
| `CLAUDE.md` | Aggregate-scripts table: run nothing else cyrius in the tree while `validate-content.sh` runs. |
| `docs/development/state.md` | Version, pin, binary size, bench-baseline note (now covers hits too), the warnings paragraph, dep rows, stdlib count (75), 2.9.0 posture. |
| `docs/development/roadmap.md` | Header → 2.9.0 / 6.7.15; 2.8.x row closed, 2.9.x row opened; P5's target moved 2.8.x → 2.9.x in its three mentions; "Current pin" → 6.7.15. |
| `docs/sources.md` | Cyrius pin row → 6.7.15. |

**Correction carried**: 2.8.6 said a `reg_get_hit` "holds at ~85–87 ns … as
expected for a hit on the first probe". 2.9.0's harness-free runs show hits
reaching 130–394 ns on some seeds at both pins. The 2.8.6 entry stays as
written, as history, and the 2.9.0 entry records the correction.

## 2026-10-23 (v2.8.7) — Zig 0.17 stamps

| Doc | Updated for 2.8.7 |
|---|---|
| `CHANGELOG.md` | 2.8.7 entry: the `**` → `@splat` and reflection ports, the `@hasDecl` semantic fix, the deprecated-API moves, the 221-name deprecation scan, and CI's sha256 check. |
| `README.md`, `docs/sources.md`, `docs/development/content-format.md`, `docs/guides/getting-started.md` | Zig 0.16 → 0.17. |
| `docs/development/roadmap.md` | Header Zig pin → 0.17.0, and the "Zig pin maintenance" row records the forced 0.16 → 0.17 bump. |
| `docs/development/state.md` | Version → 2.8.7, gate line (the host/CI Zig gap closed), 2.8.7 posture entry, and the "Next" line no longer lists the port. |
| `.github/workflows/ci.yml` | `ZIG_VER` 0.17.0 plus `sha256sum -c` against ziglang.org's published checksum, and the step comment lists 0.17's changes. |

Left as written: `docs/development/ecosystem-action-pins.md` says "CI installs
`0.16.0`; latest release is `0.16.0`". That is a dated record of the 2.8.4
sweep and was true then, so it is not a current-state claim.

## 2026-10-23 sweep (v2.8.6)

Release-cut refresh for a dependency-only cut (cyrius 6.6.2 → 6.6.20,
vyakarana 2.4.0 → 2.4.3). **2.8.5 changed only `VERSION`, `cyrius.cyml` and
`CHANGELOG.md`**, so `state.md`, `roadmap.md` and `sources.md` still described
2.8.4 / 6.5.35 going into this sweep. The two releases are refreshed together.

| Doc | Updated for 2.8.6 |
|---|---|
| `CHANGELOG.md` | 2.8.6 entry: the binary attribution (compiler −8,200 B, snapshot +233,744 B), the 65 → 73 `lib/` transitives, the clean-rehydrate requirement, a refuted-benchmark section, and the host Zig 0.17.0 note. |
| `cyrius.cyml` | `[deps]` comment gains a 6.6.20 block, and the vyakarana block covers 2.4.1–2.4.3 (sidecar narrowed to 4 leaves). |
| `CLAUDE.md` | Toolchain table: the `lib sync` overwrite note re-verified at 6.6.20, and a pin bump now **requires** `rm -rf lib cyrius.lock` (it was "belt-and-braces"). |
| `docs/development/state.md` | Version, pin (with a note that the 6.7.17 wrapper dispatches on the manifest pin), binary size, gate line (host Zig 0.17), the bench-baseline reset, dep-pin rows, stdlib file count (73), the five-warnings paragraph retired, 2.8.6 and back-filled 2.8.5 posture entries, and zugot staleness (seven releases). `src/vidya_core.cyr` line count corrected, 1,537 → 1,573. |
| `docs/development/roadmap.md` | Header stamp → 2.8.6 / 6.6.20, 2.8.x row extended through 2.8.6, "Current pin" paragraph → 6.6.20 with the clean-rehydrate rule. |
| `docs/sources.md` | Cyrius pin row 6.5.35 → 6.6.20 (it had missed 2.8.5 as well). |

**Process note**: two benchmark rows moved in the same direction in three of
three interleaved rounds and were *still* not real. One is a per-process
hash-seed lottery, and the other comes from a measuring harness that changed
between pins. "Consistent across rounds" rules out noise *within* a binary,
but not a change in the instrument itself, or randomness drawn once per
process. A harness-free loop across several processes is what separated them.

## 2026-08-22 sweep (v2.8.4)

Release-cut refresh alongside `docs/development/state.md`. A dependency-only
cut, so most docs needed a pin stamp rather than a rewrite — but two carried
numbers that were **wrong**, which is the part worth recording.

| Doc | Updated for 2.8.4 |
|---|---|
| `CHANGELOG.md` | 2.8.4 entry cut: cyrius 6.5.31 → 6.5.35, vyakarana 2.3.2 → 2.4.0, the +208,096 B binary growth attributed to `bayan`, and the interleaved-A/B benchmark finding. |
| `cyrius.cyml` | `[deps]` comment gained a 6.5.35 block (bayan's PDF subsystem, the DCE-off-by-default consequence, and the new `assert.cyr` transitive) and the vyakarana block explains why a boundary-changing minor is inert for a single-feed consumer. |
| `CLAUDE.md` | Toolchain table's `lib sync` overwrite note re-stamped 6.5.31 → 6.5.35 (behaviour re-confirmed, not assumed). |
| `docs/development/state.md` | Version, cyrius pin, dep-pin table, stdlib-module count (62 → 63 files), and a 2.8.4 cycle-posture entry. **Also corrected: the recorded 2.8.3 binary size was wrong by 168 B** (2,564,304 recorded vs 2,564,472 actual, verified against the committed `build/vidya`). |
| `docs/development/roadmap.md` | Header stamp → 2.8.4 / 6.5.35; 2.8.x row extended; "Current pin" line → 6.5.35. |
| `docs/sources.md` | Cyrius pin row → 6.5.35. |
| `.github/workflows/{ci,release}.yml` | Action majors bumped (checkout v4 → v7, upload-artifact v4 → v7, download-artifact v4 → v8, gh-release v2 → v3), with an inline block recording *why each is safe* rather than just that it was bumped. |
| `docs/development/ecosystem-action-pins.md` | **New.** Cross-repo record of the ecosystem-wide action staleness, the per-repo migration table, and the evidence the two advertised breaking changes do not apply. vidya migrated; the other five are written up, not touched. |
| `content/cyrius/field_notes/index.cyml` | **Re-derived, not re-stamped.** The `compiler/` block claimed 46 entries with `gotchas.cyml` at 12; actual counts are 180 and 123, and six retro files were absent from the listing. Fixed, with the `grep -c` derivation command recorded inline so the next reader regenerates it. Verification range 6.4.10 → 6.5.35. |

**Process note worth keeping**: both errors this sweep were *restated* numbers
that had drifted from their derivable source — the same failure mode cyrius's
own v6.5.35 notes call out ("a number you did not just derive is stale").
Prefer recording the command over recording the count.

## 2026-08-20 sweep (v2.8.3)

Release-cut refresh alongside `docs/development/state.md`, as the process fix
asks.

| Doc | Updated for 2.8.3 |
|---|---|
| `CHANGELOG.md` | 2.8.3 entry cut, covering the 6.5.31 bump, C23, the Tier 1–4 example review and the four new gate checks. |
| `CLAUDE.md` | Surface-2 validator table rewritten — it described a gate that only compiles and runs, which is no longer what the gate does. Now records the `--test` / `gofmt`+`vet` / `tsc` / encoding / `duplicate fn` checks, the ⚠ that every one must be mirrored in `src/vidya_core.cyr`, and an explicit statement of **what the gate still cannot see**. |
| `docs/development/state.md` | Version, binary size, and a new "Gate depth" entry. |
| `docs/development/roadmap.md` | Header stamp → 2.8.3 / 6.5.31; validator line notes the new checks; the `bench-history.sh` audit item closed (it drove two A/B cycles this series); the "Current pin" line was still 6.5.29. |
| `docs/sources.md` | Already corrected earlier this cycle: C → C23, TypeScript → TS 7.0.2 / ES2025 (from `tsc`'s own `TS6046`, not release notes), Cyrius pin → 6.5.31. |

**Still outstanding**, carried forward and not silently closed:
- `docs/sources.md` cites none of the 16 RFCs the corpus references by number, nor Raft/Paxos, nor DEFLATE/LZ77/Huffman.
- `docs/development/content-format.md` files description / best practices / gotchas / performance notes under **"Optional Fields"**, contradicting CLAUDE.md's "Content Standards", which makes all four mandatory. This blocks any content backfill and should be resolved first.
- `content/performance/concept.toml:58` still carries the "~50 element" slice/map threshold, which measured ≈14 on a miss and ≈37 on a hit. It is phrased for Rust, so the Go measurement does not settle it — needs a Rust measurement or removal.
- `content/maze_generation/concept.toml` is a stub (0 best practices / 0 gotchas / 0 performance notes) that still counts toward "Complete: 77", and `content/compression/concept.toml` has no performance notes.

---

## 2026-08-20 sweep (v2.8.2)

Release-cut refresh, done in the same step as `docs/development/state.md` —
the process fix the v2.8.1 block asked for, now actually exercised.

| Doc | Updated for 2.8.2 |
|---|---|
| `CHANGELOG.md` | 2.8.2 entry cut from `[Unreleased]`. Three merges had each appended their own section, leaving duplicate `### Changed` / `### Added` blocks and three Fixed items filed under the wrong headings — reorganized into one Fixed / Changed / Added set. Added a lead paragraph with the *verified* totals (139 tests, 12 benchmarks), because each entry quotes a per-change delta from the shared baseline of 41 and those do not sum. |
| `BENCHMARKS.md` | Re-run at 2.8.2, 3 reps on an idle box; table grew 7 → 12 rows with the new `json_*` / `field_*` benchmarks, plus a section naming the escaping cost (+2.9 µs per field). |
| `docs/development/state.md` | Version, binary size (2,563,160 B), sakshi 2.4.11, the new `src/` split, and a Gates line (139 / 12 / 847). |
| `docs/development/roadmap.md` | Header + footer stamps, 2.8.x release-history row. |
| `.gitignore` | `.claude/` ignored, matching sit / sandhi / hoosh / sakshi. A `git add -A` from the repo root had committed a live agent worktree as a 160000 gitlink pointing at a branch that was deleted with its session. |

**Still outstanding**, carried from the v2.8.1 block and not silently closed:
`docs/sources.md` cites none of the 16 RFCs the corpus references by number,
nor Raft/Paxos, nor DEFLATE/LZ77/Huffman. And
`docs/development/content-format.md` still files description / best practices /
gotchas / performance notes under **"Optional Fields"**, contradicting
CLAUDE.md's "Content Standards", which makes all four mandatory — that needs
resolving before any content backfill.

---

## 2026-08-20 sweep (v2.8.1)

⚠ **This ledger had itself gone stale, which is the failure mode it exists to
prevent.** It last swept 2026-05-16, recorded `VERSION 2.7.1`, and marked
`README.md`, `BENCHMARKS.md` and `docs/usage.md` **✅ Fresh** while all three
were wrong about topic count, example count, binary size, and the rehydration
command. Three releases (2.7.2, 2.7.3, 2.8.0) shipped without touching it.

Fixed in this sweep:

| Doc | What was wrong | Now |
|---|---|---|
| `README.md` | 74 topics / 814 examples; `~1.1 MB` binary; `cyrius update` rehydration | 77 / 847; size points at `state.md`; `cyrius lib sync` + `cyrius deps` |
| `BENCHMARKS.md` | stamped v2.7.1 / cyrius 5.11.55; **numbers derived from the empty-input benchmark harness** | regenerated at 6.5.29 with the harness fixed, plus a ⚠ non-comparability banner and a 6.4.2→6.5.29 delta table |
| `docs/usage.md` | 74/814; `~1.1 MB`; `cyrius update`; "81 modules"; sakshi listed as a git dep | 77/847; size pointer; `lib sync`+`deps`; 62 modules; sakshi corrected to a stdlib leaf |
| `docs/guides/getting-started.md` | 814 examples; 74 topics; `~1.1 MB`; `cyrius update` | swept |
| `docs/examples/README.md` | 814 implementations (×2) | 847 |
| `docs/architecture/overview.md` | **two generations behind** — 60 topics, `~600KB`, sakshi as git dep, `json`/`toml` modules that 6.1.x folded into `bayan` | swept; latency figures re-labelled as 60-topic measurements rather than current |
| `docs/development/roadmap.md` | self-contradicting: pin 6.4.2 in the header vs **5.11.55** at :158; 77 topics at :6 vs 74 at :117; release history stopped at 2.6.x | swept; 2.7.x + 2.8.x rows added |
| `docs/development/content-format.md` | 74× topic directories | 77× |
| `docs/development/learning-paths.md` | claimed "covers all 74 topics" — actually 67 of 77, and the claim was already false when written | claim corrected, gap recorded |
| `CLAUDE.md` | "currently 60" topics; `~600KB` binary; `sakshi 2.0.0`; "path required in 6.4.x" | swept; volatile figures now point at `state.md` |

**Still outstanding** (deferred to the queued content review, not silently closed):
`docs/sources.md` cites none of the 16 RFCs the corpus references by number,
nor Raft/Paxos, nor DEFLATE/LZ77/Huffman — everything P1–P4 added is uncited,
while this ledger's Tier-2 row marks the file "Fresh".
`docs/development/content-format.md` files description / best practices /
gotchas / performance notes under **"Optional Fields"**, directly contradicting
CLAUDE.md's "Content Standards", which makes all four mandatory. That
contradiction needs resolving before any content backfill.

**Process fix**: the release hook that touches `docs/development/state.md`
should touch this file in the same step. A ledger that is only updated when
someone remembers is the ledger that marked three wrong docs fresh.

---

## At a glance — 2026-05-16 inventory (superseded by the sweep above)

**~20 markdown files** across the repo (+6 since first scaffold: 4 ADR tier files + state.md + 3 standards-conformance scaffolds, minus 1 retired narrative). Bucket counts:

| Bucket | Count | What it means |
|---|---|---|
| ✅ **Fresh / touched in current cycle** | 18 | All root files + this ledger + every `docs/` entry. Includes the 4 sweep refreshes, 1 README rewrite, and the standards-conformance batch (adr tier, architecture index, guides, examples, state.md). |
| 🟡 **Stale — refresh in place** | 0 | First sweep cleared all four flagged docs. |
| 🟠 **Read-through outstanding** | 2 | `CONTRIBUTING.md` (2026-04-09 — Cyrius-aware shape, looked correct on inspection but pre-P0C/P1/P2/P3 surface; verify the topic-addition recipe against the 74-topic reality). `SECURITY.md` (2026-04-09 — minimal, references `rust-old/` archive which is still accurate context). |
| 🔵 **Dated artifact — frozen by design** | 0 | `docs/content-expansion-2026-04-08.md` was retired into [`adr/0001-port-from-rust-to-cyrius.md`](adr/0001-port-from-rust-to-cyrius.md) at the 2026-05-16 sweep — the narrative is preserved as the ADR's "Retired narrative" appendix. No standalone dated artifacts remain. |
| ❓ **Open strategic question** | 0 | All previously-flagged standards-conformance items (Commitments §5–7) were adopted during the 2026-05-16 pass. |

Numbers approximate; rolls up from the per-tier tables below.

**Why now**: doc-health convention seen in `cyrius/docs/doc-health.md`. Vidya's doc tree has been **partially maintained** (CHANGELOG / CLAUDE.md / roadmap rotate every release) but the user-facing docs (README, BENCHMARKS, usage) drifted three minors during the v2.6.x → v2.7.x content + infra surge. This file is the surface.

**2026-05-16 scaffold notes**: ledger created alongside the 2.7.1 ship. The 2.7.1 sweep already caught the README's Rust-crate Quick Start (rewritten). Remaining drift surface area: 4 stale docs flagged above. No untracked docs found.

---

## Tier 1 — Structural docs (root + `docs/` root)

| File | Last touched | Status | Action |
|---|---|---|---|
| `README.md` | 2026-05-16 | ✅ Fresh | Rewritten at v2.7.1 — Rust-crate Quick Start replaced with Cyrius CLI invocations; topic count refreshed 33 → 74; languages table moved Cyrius to row 1 marked Primary. |
| `BENCHMARKS.md` | 2026-05-16 | ✅ Fresh | **Refreshed during 2026-05-16 sweep.** Fresh numbers from `cyrius bench tests/vidya.bcyr` at v2.7.1 / 5.11.55. v2.0 → Rust v1.5.0 comparison preserved as historical frozen table. |
| `CHANGELOG.md` | 2026-05-16 | ✅ Fresh | **Source of truth.** v2.7.1 entry covers cyrius 5.11.55 / sakshi 2.2.4 / vyakarana 2.2.1 streaming migration / CI refresh. Refreshed every release. |
| `CLAUDE.md` | 2026-05-16 | ✅ Fresh | **Volatile-state split done 2026-05-16** — cyrius pin and binary size moved out to `docs/development/state.md`; CLAUDE.md now points to it. Identity / process / standards remain inline (durable). |
| `CODE_OF_CONDUCT.md` | 2026-05-16 | ✅ Fresh | **Added during 2026-05-16 sweep.** Required per first-party-documentation standards; vidya was missing it. Contributor Covenant v2.1 stub matching cyrius/mabda/vani. |
| `CONTRIBUTING.md` | 2026-04-09 | 🟠 Read-through | Cyrius-aware shape on inspection. Verify the "Adding a Topic" recipe against the 74-topic reality (does it still match content-format.md? Does it mention `cyrius.cyr` requirement? — yes). Spot-check at next minor closeout. |
| `SECURITY.md` | 2026-04-09 | 🟠 Read-through | Minimal. References `rust-old/` archive (still accurate). Verify the `validate` command security note still matches `scripts/validate-content.sh` shape. |
| `VERSION` | 2026-05-16 | ✅ Fresh | `2.7.1`. Bumped via `scripts/version-bump.sh` (cleaned up at v2.7.1 — pre-2.0 cargo references removed). `cyrius.cyml` reads from this via `${file:VERSION}`. |
| `docs/usage.md` | 2026-05-16 | ✅ Fresh | **Refreshed during 2026-05-16 sweep.** 36 → 74 topics, 85 KB → 1.1 MB binary, 29 → 81 lib modules; added `vidya code <topic> <lang>` (CLI) and `vidya serve <port>` (HTTP) sections, full HTTP route table. |
| `docs/sources.md` | 2026-05-16 | ✅ Fresh | **Refreshed during 2026-05-16 sweep.** Added Cyrius row to language specs (pinned 5.11.55); Zig 0.15 entry annotated with the 0.15.2 CI pin. Algorithm / standards / compiler reference tables unchanged. |
| `docs/doc-health.md` | 2026-05-16 | ✅ Fresh | **This file** — first scaffold 2026-05-16 alongside the sweep. Pattern from `cyrius/docs/doc-health.md`. |
| ~~`docs/content-expansion-2026-04-08.md`~~ | retired 2026-05-16 | — | **Retired** — converted into [`adr/0001-port-from-rust-to-cyrius.md`](adr/0001-port-from-rust-to-cyrius.md) "Retired narrative" appendix. The decision rationale now lives in proper ADR form; the execution narrative is preserved verbatim. |

---

## Tier 2 — Architecture (`docs/architecture/`)

| File | Last touched | Status | Action |
|---|---|---|---|
| `README.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — tier index. Currently lists `overview.md` as the only entry; numbered architecture notes (`NNN-*.md`) added as invariants surface. |
| `overview.md` | 2026-10-28 | ✅ Fresh | Module map, data flow, consumer list. 2.9.1: design point 5 names the typed TOML lookups; the consumer list gains vyakarana (its corpus snapshot is path-dependent); the serve-memory known limit points at the roadmap. 2.9.2: the serve figures re-measured at 77 topics (load ~19 ms, reload 22–27 ms, per-endpoint request medians). 2.9.3: the request arena in the route contract, the known limit narrowed to what still accumulates, figures re-measured. |

---

## Tier 3 — ADRs (`docs/adr/`)

| File | Last touched | Status | Action |
|---|---|---|---|
| `README.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — tier index + conventions. Two ADRs cataloged. |
| `template.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — standard ADR template (cloned from cyrius). |
| `0001-port-from-rust-to-cyrius.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — retires `docs/content-expansion-2026-04-08.md`. Documents the v2.0 decision + the content-surge narrative as an appendix. |
| `0002-vyakarana-2x-streaming-api.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — documents the v2.7.1 vyakarana 1.x → 2.x migration (only scheduled break in vyakarana's roadmap; rewrites the two `cmd_code` / `/code/...` call sites). |

---

## Tier 4 — Guides (`docs/guides/`)

| File | Last touched | Status | Action |
|---|---|---|---|
| `getting-started.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — zero-to-CLI in five minutes; cross-references `docs/usage.md` for the full command surface. |

---

## Tier 5 — Examples (`docs/examples/`)

| File | Last touched | Status | Action |
|---|---|---|---|
| `README.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — placeholder pointing at `content/` for the largest example collection in the project. Consumer-integration examples (agnoshi / hoosh / curl recipes for `vidya serve`) land here as they emerge. |

---

## Tier 6 — Operational / Development (`docs/development/`)

| File | Last touched | Status | Action |
|---|---|---|---|
| `roadmap.md` | 2026-10-27 | ✅ Fresh | **Future work only** since 2026-10-27. Shipped work, current state and process were removed (CHANGELOG, state.md and CLAUDE.md hold them). Now: release sequence 2.9.x → 3.0.0 → after, triggers, cross-repo asks. Remove items as they ship. |
| `state.md` | 2026-05-16 | ✅ Fresh | **New 2026-05-16** — volatile-state ledger split out of CLAUDE.md per first-party-documentation standards. Refreshed every release. |
| `content-format.md` | 2026-05-08 | ✅ Fresh | Content directory specification. Touched at v2.7.0 (extended to document the two non-topic entries — `cyrius/` language reference + `qelib1.inc`). Stable; verify per minor closeout. |
| `content-grouping.md` | 2026-05-01 | ⚠ Stale | Written at 36 topics: the proposed tree places only those 36 of today's 77, and its "Current Topic Count: 36" footer is wrong. Rewriting it is the first 3.0.0 step (roadmap). |
| `learning-paths.md` | 2026-05-16 | ✅ Fresh | **Refreshed during 2026-05-16 sweep.** 5 original paths preserved + 7 new paths added (Networked Service / Database Internals / Distributed Systems / Audio / AI-ML / Graphics / Game Systems / Observability). 65 unique topic IDs verified against `content/` — zero broken references. |

---

## Refresh procedure

When docs are touched:

1. Find the affected row in the relevant tier table.
2. Update **Last touched** to the new date.
3. Update **Status** if the bucket changed.
4. Update **Action** if the next step changed.
5. If a doc moved or was archived, update its row.
6. Re-anchor "Last refresh" date in the header.

When the bucket counts at the top drift by more than ~2 in any cell, refresh the at-a-glance table.

This file's refresh cadence is **opportunistic** (touched when other docs are touched), not periodic.

---

## What this file is NOT

- Not a CHANGELOG (which records what shipped, not what's stale).
- Not a TODO list (open work for the project lives in [`development/roadmap.md`](development/roadmap.md)).
- Not a per-doc review log (this is the ledger of where each doc stands, not the per-doc reasoning).

---

## Forward doc-policy commitments

Items that are *scheduled* doc decisions, not stale state. Surfaced here so they aren't forgotten when the trigger date arrives.

| # | Commitment | Trigger | Source | Notes |
|---|---|---|---|---|
| 1 | **Roadmap + CHANGELOG sync at every minor closeout** — release narrative lands in CHANGELOG, slot disposition + dep-track follow-ups in roadmap. | Every minor closeout | [`CLAUDE.md`](../CLAUDE.md) "Work Loop" §10 | Already automated via process; included for visibility. |
| 2 | **Zugot recipe sync after every vidya release** — `zugot/marketplace/vidya.cyml` version + sha256 backfilled once the release tarball ships. | After release artifact builds | [`CLAUDE.md`](../CLAUDE.md) "Work Loop" §11 | Cross-repo; not gated by vidya CI. Loose end called out in `roadmap.md` 2.7.x dep-track table. |
| 3 | **Content subdir reorg** — when topic count crosses ~50, reorganize `content/` into category subdirs per [`content-grouping.md`](development/content-grouping.md). | Topic count > ~50 | [`docs/development/content-grouping.md`](development/content-grouping.md) | **Overdue** at 74. Roadmap pins this as a 3.0.0 candidate (single atomic move; one minor of symlink compat). |
| 4 | **Benchmark refresh per minor** — `cyrius bench tests/vidya.bcyr` + bench-history snapshot per release. | Every minor closeout | [`CLAUDE.md`](../CLAUDE.md) "Work Loop" §4 | Refreshed in the 2026-05-16 sweep. Watch BENCHMARKS.md header date drift > 1 minor. |
| 5 | ~~CLAUDE.md volatile-state split~~ | — | — | **Adopted 2026-05-16.** Cyrius pin + binary size moved to `docs/development/state.md`; CLAUDE.md identity block now points there. |
| 6 | ~~`docs/adr/` directory~~ | — | — | **Adopted 2026-05-16.** Template + README + 2 ADRs scaffolded (0001 retires content-expansion narrative; 0002 documents vyakarana migration). |
| 7 | ~~`docs/architecture/README.md` + `docs/guides/` + `docs/examples/`~~ | — | — | **Adopted 2026-05-16.** All three scaffolded — architecture index, getting-started guide, examples placeholder pointing at `content/`. |

---

*Initial scaffold: 2026-05-16 (v2.7.1). Refresh in place when docs are touched.*
