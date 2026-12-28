# Vidya — Claude Code Instructions

## Project Identity

**Vidya** (Sanskrit: विद्या — knowledge, learning) — Programming reference library and queryable corpus

- **Type**: Cyrius CLI binary + content directory (no longer a Rust crate; migrated at v2.0 — see [ADR 0001](docs/adr/0001-port-from-rust-to-cyrius.md))
- **License**: GPL-3.0-only
- **Version**: SemVer; canonical source is `VERSION` (read by `cyrius.cyml` via `${file:VERSION}`)
- **Current state** (cyrius pin, binary size, in-flight slot, consumer pins): see [`docs/development/state.md`](docs/development/state.md) — refreshed every release. **Do not inline volatile state here.**
- **Genesis repo**: [agnosticos](https://github.com/MacCracken/agnosticos)
- **Philosophy**: [AGNOS Philosophy & Intention](https://github.com/MacCracken/agnosticos/blob/main/docs/philosophy.md)
- **Standards**: [First-Party Standards](https://github.com/MacCracken/agnosticos/blob/main/docs/development/applications/first-party-standards.md)
- **Recipes**: [zugot](https://github.com/MacCracken/zugot) — takumi build recipes

## Consumers

- **agnoshi** — shell uses vidya for programming help responses
- **hoosh** — LLM uses vidya corpus for grounded programming advice
- **Cyrius** — vidya documents compiler patterns being implemented in real-time
- **sandhi** — vidya's HTTP service runs on sandhi (cyrius stdlib)
- **sakshi** — vidya uses sakshi for structured tracing
- All AGNOS developers — vidya is the programming reference for the ecosystem

## What This Is

Vidya is both a curated programming reference and the Cyrius CLI that serves it:

1. **Content directory** (`content/`) — TOML-per-topic metadata + source files in 12 languages. Humans read it, AI trains on it.
2. **Cyrius CLI** (`src/main.cyr`) — Queryable interface (`list`, `search`, `info`, `compare`, `code`, `gaps`, `stats`, `languages`, `validate`, `serve`). Built with the cyrius toolchain into `build/vidya` (size in `docs/development/state.md`).

Every code example in `content/` is a test. CI compiles/runs every implementation in every language.

## Content Structure

Since 3.0.0 every topic sits in a group: `content/<group>/<topic>/`, and the topic's id is that path (`fundamentals/strings`). A group is a directory holding a `group.toml` (`id`, `title`, `description`); a topic is a directory inside a group holding a `concept.toml` whose `id` is its path. The loader reads nothing else, so `content/cyrius/` keeps its `language/` and `field_notes/` reference subtrees at the group's root, and Cyrius concept topics (P6) are `cyrius/<topic>/`. Layout and the group list: [`docs/development/content-grouping.md`](docs/development/content-grouping.md).

```
content/{group}/{topic}/
├── concept.toml       # Structured metadata (parsed by loader)
├── rust.rs            # Tested Rust implementation
├── python.py          # Tested Python implementation
├── c.c                # Tested C implementation
├── go.go              # Tested Go implementation
├── typescript.ts      # Tested TypeScript implementation
├── shell.sh           # Tested Shell implementation
├── zig.zig            # Tested Zig implementation
├── asm_x86_64.s       # Tested x86_64 Assembly implementation
├── asm_aarch64.s      # Tested AArch64 Assembly implementation
├── openqasm.qasm      # Tested OpenQASM 3.1 quantum circuit
├── cyrius.cyr         # Tested Cyrius implementation
└── blood.blood        # Tested Blood implementation (not in every topic yet: `vidya gaps`)
```

**Cyrius is the primary content language** — vidya itself is written in Cyrius, and the corpus is the live reference for Cyrius/AGNOS patterns. Design the cyrius reference first when adding a new topic, then port to the others.

## Toolchains — which tool for which surface

Vidya has two distinct surfaces, each with its own toolchain. Do not cross the streams.

**Surface 1 — the vidya project itself.** Cyrius source under `src/`, `lib/`, `tests/`. Build/test/lint with the cyrius toolchain only.

**Surface 2 — the content corpus.** 12 languages under `content/`. Each example is validated with that language's native toolchain by `scripts/validate-content.sh`.

### Surface 1: vidya project (Cyrius)

| Action | Command | Notes |
|---|---|---|
| Sync stdlib | `cyrius lib sync` | Vendors the `[deps] stdlib` subset from the pinned snapshot into `lib/`. As of 6.5.29 (still true at 6.6.20) this **does** overwrite a stale `lib/<mod>.cyr` (verified 2.8.1 by staging a 6.4.2 `fmt.cyr` into a 6.5.29 tree — both `lib sync` and `deps` restored it). The older "treats an existing file as satisfied and never refreshes" behavior — which vyakarana's 2.3.0 entry documented at 6.5.4 — no longer applies. ⚠ **But a pin bump needs a clean rehydrate again as of 6.6.20**: `rm -rf lib cyrius.lock && cyrius lib sync && cyrius deps`. In place, `lib sync` refreshes only the declared subset and re-locks at the new pin, then `cyrius deps` refuses every transitive leaf still holding the old pin's content ("cyrius.lock and the pinned stdlib snapshot DISAGREE" — 15 leaves at 6.6.2 → 6.6.20). `cyrius deps --relock` gets past it but leaves an orphaned old-pin module (`assert.cyr`) vendored and locked. Rehydrate with those commands, not `cyrius update`: it ignored the manifest pin under wrapper drift when last checked, and has not been re-checked at 6.7.24 |
| Resolve deps | `cyrius deps` | Reads `cyrius.cyml`, resolves the `[deps.<name>]` git deps (vyakarana) alongside the synced stdlib |
| Verify lock | `cyrius deps --verify` | Checks `cyrius.lock` SHAs. ⚠ **Cannot catch a shadowed stdlib module** — the lock is written *from disk*, so a git dep overlaying a folded module records the overlay's hash and reports clean (this is how sakshi sat downgraded through 2.8.0) |
| Build binary | `cyrius build src/main.cyr build/vidya` | Output: static ELF — current size in [`docs/development/state.md`](docs/development/state.md) |
| Run program | `cyrius run <file.cyr>` | Compile + run in one step (also used by content validator for `cyrius.cyr` examples) |
| Run tests | `cyrius test` | Runs `tests/vidya.tcyr`. It pins the number of groups, topics and examples: update the three counts with the corpus |
| Run fuzz harnesses | `cyrius fuzz` | Runs `fuzz/*.fcyr` against `src/vidya_core.cyr` (requests, searches) and bayan's TOML parser, a fixed seed each |
| Run benchmarks | `cyrius bench tests/vidya.bcyr` | No-arg discovery of `tests/*.bcyr` broke in 6.4.x and was **fixed in 6.5.x**. Keep passing the explicit path — unambiguous, and works either side of the fix |
| Format | `cyrius fmt <file>` | **Per-file in 5.7+** (no recursive sweep flag) |
| Lint | `cyrius lint <file>` | **Per-file in 5.7+** |

**Never run `cargo`, `clippy`, `rustc`, `cargo-audit`, or `cargo-deny` against the project.** Those are stale references from the pre-2.0 Rust era. (Rust still appears as a *content* language — see Surface 2.)

### Surface 2: content corpus (per-language validators)

`scripts/validate-content.sh` is the gate. It detects available toolchains and skips missing ones. `--lang <name>` runs one language, and CI runs one job per language that way, each with only its own tools. A new language needs an entry in the script's `ALL_LANGS` and its packages in `ci.yml`; without the packages its job fails and says so. **Set `VIDYA_STRICT=1` (CI does) to make any skip a failure** — a skip means a probe broke, not that work was optional.

⚠ **Whatever you change here, change in `validate_command` in `src/vidya_core.cyr` too.** The two must stay byte-equivalent; both times they drifted, the shipped `vidya validate` CLI silently skipped work the shell gate ran.

| Language | File ext | Validation command |
|---|---|---|
| Rust | `.rs` | `rustc --edition 2024 <file> -o X && X`, **plus an additive `--test` pass** when the file matches `#[test]` / `#[cfg(test)]` — otherwise everything behind `cfg(test)` is never compiled |
| Python | `.py` | `$VIDYA_PYTHON -X warn_default_encoding -W error::EncodingWarning <file>`. The corpus targets **3.15**; `VIDYA_PYTHON` picks the interpreter (default `python3`), and `VIDYA_STRICT=1` refuses an older one. On this host: `VIDYA_PYTHON=python3.15` (uv-managed, `~/.local/bin`) |
| C | `.c` | `gcc -std=c23 -Wall -Werror <file> -lm -lpthread -o X && X` |
| Go | `.go` | `gofmt -l` (must be empty) → `go vet` → `go run` |
| TypeScript | `.ts` | `tsc --noEmit --strict …` **then** `npx tsx <file>` — tsx strips types and never checks them, so the run alone proves nothing about the types |
| Shell | `.sh` | `bash <file>` |
| Zig | `.zig` | `zig build-exe <file> -femit-bin=X && X` |
| x86_64 ASM | `.s` | `as --64 <file> -o X.o && ld X.o -o X && X` |
| AArch64 ASM | `.s` | `aarch64-linux-gnu-as` + `aarch64-linux-gnu-ld` + `qemu-aarch64` (or `qemu-aarch64-static`) |
| OpenQASM | `.qasm` | `.venv/bin/python3 scripts/qasm_check.py <file>`: loads with qiskit's OpenQASM 3 importer (the corpus is **3.1**), then runs every `// @expect` line in a seeded qiskit-aer simulation. Needs `qiskit`, `qiskit-qasm3-import`, `qiskit-aer` in `.venv` |
| Cyrius | `.cyr` | `cyrius run <file>`, **failing on any `duplicate fn`** — a shadow of a stdlib name is a latent crash, not a warning |
| Blood | `.blood` | `bash scripts/blood_check.sh <file>`: `blood check`, `lint` (errors and warnings fail, advice prints), `test` when the file has test blocks, then `run`. A file that calls C lists the symbols on a `// @ffi` line. ⚠ `blood run` alone exits 0 on a file whose unreached code does not type-check. Pre-alpha, so pinned to **one exact version**, `BLOOD_TARGET` in that script (CI reads it there, and `VIDYA_STRICT=1` refuses any other). Needs `clang`. While writing an example, compile it with `python3 scripts/blood_attempt.py <group>/<topic>`, which also logs the attempt ([why](docs/development/blood-authoring/README.md)) |

**What the gate still cannot see**: comment-level falsehoods, semantics it never executes (an OpenQASM circuit is simulated only against its `@expect` lines), and anything a language's own tooling does not flag. `847/847 green` is a real guarantee but a narrower one than it looks — the 2.8.2/2.8.3 example review found 80 verified defects behind a green gate.

### Aggregate scripts

| Script | What it does |
|---|---|
| `scripts/validate-content.sh` | Runs every example in every language; prints `X/Y green` summary; non-zero exit on any failure. ⚠ **Run nothing else cyrius in the same tree while it runs.** Every `cyrius run` / `build` (6.7.15, re-checked at 6.7.18) re-resolves `[deps.vyakarana]` and briefly moves `lib/vyakarana.cyr` aside, so a concurrent build fails with "cannot hash lib/vyakarana.cyr". Use a scratch copy for parallel work. |
| `scripts/bench-history.sh` | Snapshots `cyrius bench` output to `target/bench-history/<ts>-<sha>.txt` for diff. |
| `scripts/version-bump.sh` | Bumps `VERSION` — single source of truth; `cyrius.cyml` reads `${file:VERSION}`. |

## Key Types

- `Concept` — A programming topic with examples, best practices, gotchas, performance notes
- `Topic` — Programming topic IDs, `<group>/<topic>` (count in [`docs/development/state.md`](docs/development/state.md); planned topics in `docs/development/roadmap.md`)
- `Group` — A directory of topics with a `group.toml`; replaces 2.x's per-topic `topic` category
- `Gotcha` — Common mistake with bad/good example (teaches what NOT to do)
- `PerformanceNote` — Optimization insight with evidence (benchmark numbers)
- `BestPractice` — The right way, with explanation of why
- `Registry` — In-memory concept store with lookup/search
- `Comparison` — Side-by-side cross-language view
- `Language` — Supported language enum (12: Rust, Python, C, Go, TypeScript, Shell, Zig, x86_64 ASM, AArch64 ASM, OpenQASM, Cyrius, Blood)

## Content Standards

- Every concept MUST have: description, at least one best practice, at least one gotcha, at least one performance note
- Every code example MUST compile/run successfully (`scripts/validate-content.sh` is the gate)
- Gotchas MUST include both bad and good examples
- Performance notes SHOULD include evidence (benchmark numbers or complexity)
- Best practices explain WHY, not just WHAT
- Content is instructional — write for someone learning, not someone who already knows

## Development Process

### P(-1): Scaffold Hardening (before any new features)

0. Read roadmap, CHANGELOG, and open issues — know what was intended before auditing what was built
1. `cyrius test` + `cyrius fuzz` + `cyrius bench` sweep of existing tests/benchmarks
2. Cleanliness check: `cyrius lint src/main.cyr`, `cyrius fmt src/main.cyr` (per-file as needed), `scripts/validate-content.sh` (content)
3. Get baseline benchmarks (`./scripts/bench-history.sh`)
4. Internal deep review — gaps, correctness, documentation quality
5. External research — better examples, newer best practices, more complete gotchas?
6. Cleanliness check — must be clean after review
7. Additional tests/benchmarks from findings
8. Post-review benchmarks — prove the wins
9. Documentation audit — ADRs, source citations, guides, examples
10. Repeat if heavy

### Work Loop (continuous)

1. Work phase — new concepts, new languages, improvements
2. Cleanliness check: `cyrius lint src/main.cyr` (if Cyrius source touched), `scripts/validate-content.sh` (if content touched)
3. Test additions for new content; bench additions for code paths
4. Run benchmarks (`./scripts/bench-history.sh`)
5. Internal review — correctness, completeness, instructional quality
6. Cleanliness check — must be clean after review
7. Deeper tests from review
8. Run benchmarks again — prove the wins
9. If review heavy → return to step 5
10. Documentation — update CHANGELOG, roadmap (remove what shipped; it holds future work only), ADRs for design decisions, source citations for algorithms/references, update `docs/sources.md`, verify recipe version in zugot. On a cyrius pin bump, also the verification stamp in `content/cyrius/field_notes/index.cyml`, moved only as far as was actually re-verified
11. Version check — `VERSION`, `cyrius.cyml` (via `${file:VERSION}`), zugot recipe all in sync
12. Return to step 1

### Task Sizing

- **Low/Medium effort**: Batch freely — multiple topics per work loop cycle
- **Large effort**: Small bites only — one topic at a time, verify each before moving to the next
- **If unsure**: Treat it as large

### Refactoring

- Refactor when the code tells you to — duplication, unclear boundaries, performance bottlenecks
- Never refactor speculatively. Wait for the third instance before extracting an abstraction
- Every refactor must pass the same cleanliness + benchmark gates as new code

### Key Principles

- Never skip benchmarks
- Zero unwrap/panic in library code (Cyrius equivalent: check sentinel returns from every fallible stdlib call)
- **Every code example must compile and run** — content is tested, not decorative
- **Cite sources** — algorithm references, language spec versions, textbook citations in `docs/sources.md`
- **Memory-resident corpus** — `cmd_serve` loads concepts once at startup; never re-parse per request
- **Field-note recurring pain** — when the same gotcha bites in 3+ ports, promote it to `content/cyrius/field_notes/` (split pattern established at v2.3.1)

## DO NOT

- **Do not commit or push** — the user handles all git operations
- **NEVER use `gh` CLI** — use `curl` to GitHub API only
- **Never run `cargo` / `clippy` / `rustc` (project) / `cargo-audit` / `cargo-deny` against the project** — vidya migrated off Rust at v2.0. Rust survives only as a content language, validated via `rustc` *per-file* in `scripts/validate-content.sh`.
- Do not add unnecessary dependencies
- Do not break backward compatibility without a major version bump
- Do not skip benchmarks before claiming performance improvements
- Do not write examples that don't compile/run
- Do not write gotchas without both bad and good examples
- Do not claim performance improvements without evidence

## Documentation Structure

```
Root files (required):
  README.md, CHANGELOG.md, CLAUDE.md, CONTRIBUTING.md, SECURITY.md, CODE_OF_CONDUCT.md, LICENSE

docs/ (required):
  architecture/overview.md — module map, data flow, consumers
  development/roadmap.md — future work only: release sequence, triggers, cross-repo asks
  development/content-format.md — content directory specification

docs/ (when earned):
  adr/ — architectural decision records
  guides/ — usage guides, integration patterns
  examples/ — worked examples
  standards/ — external spec conformance
  compliance/ — regulatory, audit, security compliance
  sources.md — source citations for algorithms, language specs, textbook references
```

## CHANGELOG Format

Follow [Keep a Changelog](https://keepachangelog.com/). Performance claims MUST include benchmark numbers. Breaking changes get a **Breaking** section with migration guide.
