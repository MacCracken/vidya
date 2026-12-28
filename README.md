# Vidya

> **विद्या** (Sanskrit: knowledge, learning) — Programming reference library and queryable corpus

Vidya is a curated, tested, multi-language programming reference for the AGNOS ecosystem. Every concept includes best practices, gotchas, performance discoveries, and reference implementations — all verified by CI.

## Two Layers

1. **Content** (`content/`) — Source files per topic. No compilation needed. Read directly, train AI on it, or browse as documentation.

2. **Cyrius CLI** (`src/main.cyr`) — Compiled to `build/vidya` (current size in [`docs/development/state.md`](docs/development/state.md)). Queryable interface for the corpus: `list`, `search`, `info`, `compare`, `code`, `gaps`, `stats`, `languages`, `validate`, `serve`. (Migrated from a Rust crate at v2.0.)

## Features

- **Best Practices** — The right way to do things, with explanations of *why*
- **Gotchas** — Common mistakes with bad/good examples. What NOT to do and what to do instead
- **Performance Notes** — Optimization discoveries with evidence (benchmarks, complexity analysis)
- **Multi-Language** — Same concept implemented in up to 12 languages: Rust, Python, C, Go, TypeScript, Shell, Zig, x86_64 Assembly, AArch64 Assembly, OpenQASM, Cyrius, and Blood (new; 24 topics so far)
- **Tested** — Every code example compiles and runs. CI validates all implementations via `scripts/validate-content.sh`
- **Queryable** — CLI commands for search, cross-language compare, gap analysis; HTTP service via `vidya serve` for programmatic consumers (agnoshi, hoosh)

## Quick Start

Build the CLI:

```bash
cyrius lib sync                        # vendor the pinned stdlib into lib/
cyrius deps                            # resolve the [deps.*] git deps
cyrius build src/main.cyr build/vidya
```

Use it:

```bash
build/vidya stats                                 # 14 groups, 80 topics, 904 examples, 12 langs
build/vidya list                                  # every topic, by group
build/vidya list languages                        # one group's topics
build/vidya search "quantum"                      # text search across the corpus
build/vidya info quantum/fundamentals             # full record: practices, gotchas, perf notes
build/vidya code quantum/fundamentals rust        # ANSI-colored source via vyakarana
build/vidya compare fundamentals/strings rust python  # side-by-side cross-language view
build/vidya gaps                                  # coverage gaps (Blood: 56 topics to go)
build/vidya serve 8080                            # HTTP: GET /groups, /info/{group}/{topic}, ...
```

## Content Topics

80 topics in 13 groups, with 904 examples: all 80 in 11 languages, and 24 of them in Blood as well (`fundamentals`, `languages` and `systems/syscalls_and_abi`). A topic lives at `content/<group>/<topic>/`, and its id is that path (`fundamentals/strings`, `compilers/lexing_and_parsing`). The groups: `fundamentals`, `languages`, `compilers`, `systems`, `networking`, `data`, `distributed`, `build`, `audio`, `ai`, `graphics`, `games`, `quantum`, plus `cyrius`, which holds the Cyrius language reference and field notes. Run `vidya list` for the index, and see [`docs/development/content-grouping.md`](docs/development/content-grouping.md) for the layout. Planned work lives in [`docs/development/roadmap.md`](docs/development/roadmap.md).

## Languages

| Language | Extension | Notes |
|----------|-----------|-------|
| Cyrius | `.cyr` | **Primary**. Vidya itself is written in Cyrius; the corpus is the live reference for Cyrius/AGNOS patterns. |
| Rust | `.rs` | Edition 2024, latest stable toolchain. |
| Python | `.py` | Python 3.15, stdlib only. |
| C | `.c` | C23 with `_GNU_SOURCE` (GCC 16). |
| Go | `.go` | Go 1.27. |
| TypeScript | `.ts` | TypeScript 7, type-checked with `tsc --strict`, run on Node 26 via `tsx`. |
| Shell | `.sh` | Bash 5.3 with `set -euo pipefail`. |
| Zig | `.zig` | Zig 0.17. |
| x86_64 ASM | `.s` | Intel syntax, Linux syscalls. |
| AArch64 ASM | `.s` | ARM64, Linux syscalls via `svc`. |
| OpenQASM | `.qasm` | OpenQASM 3.1, simulated against its `@expect` lines. |
| Blood | `.blood` | [Blood](https://github.com/anomalyco/blood) 0.0.25, pinned: it is pre-alpha. |

## Validation

```bash
# The gate: validate all content examples across every installed toolchain
./scripts/validate-content.sh

# The quick diagnostic: same commands, from the CLI, filterable by topic or group
./build/vidya validate
./build/vidya validate data/compression
./build/vidya validate audio

# Run the Cyrius test suite for the CLI itself
cyrius test

# Run the fuzz harnesses (requests, searches, TOML)
cyrius fuzz

# Run benchmarks
cyrius bench
```

`scripts/validate-content.sh` is the **authoritative gate** — it is what CI runs and what a release blocks on. Per-language commands and the diagnostic contract are documented in the script header.

`vidya validate` is a **diagnostic surface** over the same commands: it reuses the loaded registry, so it can be filtered to one topic and needs no shell loop. Both skip languages whose toolchain isn't installed (counted separately, and named in the CLI's output); CI installs the full set. If the two ever disagree, the script wins and the CLI has a bug — that has happened, see the `validate` entry in [CHANGELOG.md](CHANGELOG.md).

## Consumers

- **agnoshi** — shell uses vidya for programming help responses
- **hoosh** — LLM uses vidya corpus for grounded programming advice
- **Cyrius** — vidya documents compiler patterns being implemented in real-time
- **sandhi** — vidya's HTTP service runs on sandhi (cyrius stdlib)
- **sakshi** — vidya uses sakshi for structured tracing

## License

GPL-3.0-only
