# Vidya Benchmarks

> **Last run**: 2027-01-02 | **Version**: 3.0.6 | **Platform**: x86_64 Linux | **Cyrius**: 6.8.9
>
> Vidya binary: 343,920 B static ELF (80 topics, 920 examples in the corpus)

## 3.0.5 against 3.0.6

3.0.5 at cyrius 6.8.8 and 3.0.6 at 6.8.9, over the same content. vidya's own source is the same, and with the library of
6.8.8 the new compiler writes the same file, byte for byte: what differs is the library. Loading the corpus
(`vidya stats`) takes 81.5 million instructions in both, and 43.1 in both as optimized builds.

Each figure is the median of the per-run averages of the runs of `tests/vidya.bcyr`; the three binaries took turns on one
core. The last columns are 3.0.6 built with `cyrius build --release`. `reg_get_miss` and `reg_get_hit` are not stable.

| Benchmark | 3.0.5 | 3.0.6 | Change | optimized | Change |
|---|---|---|---|---|---|
| `load_concept` | 16.5 μs | 16.4 μs | −0.1 % | 14.1 μs | −14.0 % |
| `load_all` | 2.23 ms | 2.23 ms | −0.4 % | 1.93 ms | −13.8 % |
| `reg_get_hit` | 28 ns | 28 ns | +0.0 % | 18 ns | −35.7 % |
| `reg_get_miss` | 21 ns | 25 ns | +19.0 % | 14 ns | −33.3 % |
| `search_text` | 3.11 μs | 3.10 μs | −0.4 % | 2.71 μs | −12.7 % |
| `search_text_exact` | 4.79 μs | 4.80 μs | +0.2 % | 3.11 μs | −35.0 % |
| `toml_sections` | 385 ns | 386 ns | +0.3 % | 325 ns | −15.6 % |
| `json_info_response` | 1.55 μs | 1.55 μs | +0.2 % | 1.19 μs | −23.2 % |
| `json_search_response` | 101.7 μs | 101.4 μs | −0.2 % | 91.4 μs | −10.1 % |
| `json_list_response` | 23.1 μs | 23.1 μs | +0.3 % | 17.8 μs | −22.9 % |
| `field_escaped` | 484 ns | 483 ns | −0.2 % | 388 ns | −19.8 % |
| `field_raw_splice` | 103 ns | 103 ns | +0.0 % | 78 ns | −24.3 % |

## 3.0.4 against 3.0.5

3.0.4 at cyrius 6.8.7 and 3.0.5 at 6.8.8, over the content of each; the last columns are
3.0.5 built with `cyrius build --release`. vidya's own source is the same. Each figure is
the median of the per-run averages of 41 runs of `tests/vidya.bcyr`; the three binaries
took turns on one core, and a second run gave the same changes within 2 points, but for
the two registry rows.

| Benchmark | 3.0.4 | 3.0.5 | Change | optimized | Change |
|---|---|---|---|---|---|
| `reg_get_miss` | 22 ns | 25 ns | not stable: 17 to 39 ns between runs | 14 ns | −36 % |
| `reg_get_hit` | 29 ns | 28 ns | −3.4 % | 18 ns | −37.9 % |
| `field_raw_splice` | 102 ns | 103 ns | +1.0 % | 78 ns | −23.5 % |
| `field_escaped` | 476 ns | 485 ns | +1.9 % | 389 ns | −18.3 % |
| `toml_sections` | 396 ns | 386 ns | −2.5 % | 321 ns | −18.9 % |
| `search_text` | 2.88 μs | 3.11 μs | +8.2 % | 2.72 μs | −5.5 % |
| `search_text_exact` | 4.86 μs | 4.79 μs | −1.3 % | 3.12 μs | **−35.8 %** |
| `json_info_response` | 1.56 μs | 1.55 μs | −0.2 % | 1.19 μs | −23.4 % |
| `load_concept` | 16.8 μs | 16.4 μs | −2.3 % | 14.1 μs | −16.2 % |
| `json_list_response` | 23.0 μs | 23.1 μs | +0.4 % | 17.7 μs | −23.0 % |
| `json_search_response` | 98.3 μs | 102 μs | +3.6 % | 91.5 μs | −6.9 % |
| `load_all` | 2.27 ms | 2.23 ms | −1.8 % | 1.93 ms | **−14.9 %** |

**The two slower search rows are where the code lies, not work.** The whole run takes 2 %
fewer instructions than 3.0.4's. With the code moved to 16 places in turn, the median of
`search_text` is 3.02 μs for 3.0.4 and 3.00 for 3.0.5, and that of `json_search_response`
103 and 100.

## 3.0.3 against 3.0.4

3.0.3 at cyrius 6.8.5 and 3.0.4 at 6.8.7, over 3.0.4's content. vidya's own source is
the same in both, so this is the compiler and its library. Each figure is the median of
the per-run averages of 11 runs of `tests/vidya.bcyr`; the two binaries took turns on one
core of a quiet machine.

| Benchmark | 3.0.3 | 3.0.4 | Change |
|---|---|---|---|
| `reg_get_miss` | 40 ns | 19 ns | not stable: 19 to 130 ns between runs |
| `reg_get_hit` | 41 ns | 30 ns | −26.8 % |
| `field_raw_splice` | 141 ns | 102 ns | −27.7 % |
| `field_escaped` | 666 ns | 478 ns | −28.2 % |
| `toml_sections` | 646 ns | 394 ns | **−39.0 %** |
| `search_text` | 2.98 μs | 2.90 μs | −2.7 % |
| `search_text_exact` | 6.21 μs | 4.80 μs | −22.7 % |
| `json_info_response` | 2.25 μs | 1.57 μs | −30.4 % |
| `load_concept` | 21.6 μs | 16.8 μs | −22.1 % |
| `json_list_response` | 30.6 μs | 23.0 μs | −24.9 % |
| `json_search_response` | 103 μs | 98.3 μs | −4.8 % |
| `load_all` | 3.02 ms | 2.26 ms | **−25.2 %** |

3.0.3's column is faster here than in the table below, on the same machine. Read the
change, not the absolute numbers.

## 3.0.2 against 3.0.3

3.0.2 at cyrius 6.7.24 and 3.0.3 at 6.8.5, over the same content.
Each figure is the median of the per-run averages of 11 runs of
`tests/vidya.bcyr`; the two binaries took turns on one core.

| Benchmark | 3.0.2 | 3.0.3 | Change |
|---|---|---|---|
| `reg_get_miss` | 51 ns | 63 ns | not stable: 39 to 104 ns between runs |
| `reg_get_hit` | 58 ns | 57 ns | −1.7 % |
| `field_raw_splice` | 209 ns | 211 ns | +1.0 % |
| `field_escaped` | 1.03 μs | 1.03 μs | +0.2 % |
| `toml_sections` | 1.00 μs | 1.02 μs | +1.8 % |
| `search_text` | 4.94 μs | 4.71 μs | −4.7 % |
| `search_text_exact` | 9.51 μs | 9.72 μs | +2.3 % |
| `json_info_response` | 3.63 μs | 3.64 μs | +0.4 % |
| `load_concept` | 27.9 μs | 33.3 μs | **+19.2 %** |
| `json_list_response` | 46.4 μs | 46.7 μs | +0.6 % |
| `json_search_response` | 168 μs | 163 μs | −2.7 % |
| `load_all` | 3.75 ms | 4.78 ms | **+27.3 %** |

**The two loading rows are code layout, not work.** 3.0.2's own source built with
6.8.5 shows them too, so vidya's edits are not the cause. A loop of 60 loads runs
7,595 M instructions against 7,584 M, in 1,715 M cycles against 1,479 M, with the
extra cycles in the front end and in `_toml_str_end` and `_toml_parse_str_a`, whose
machine code is the same in both. Shifting the code, the heap or the globals by a few
bytes changes nothing, but a program that includes the same modules in another order
takes 1,488 M cycles with 6.8.5's compiler and library, and 1,505 M with 6.7.24's.
The order of the modules is the manifest's, so a later pin may well move it back.

## Cyrius beside other languages

Measured 2026-12-30 on an otherwise idle Ryzen AI 9 HX PRO 370, each program on one fast
core. GCC 16.2 `-O2`, rustc 1.100 `opt-level=3`, Zig 0.17.1 `-OReleaseFast -mcpu=baseline`,
Go 1.27.5, Blood 0.0.25, Cyrius 6.8.7, which leaves dead code out by itself. "Before" is
Cyrius 6.8.5 with `CYRIUS_DCE=1`, timed in the same rounds: the same four programs in the
first table, 3.0.3's examples in the second. The chart of these figures is kept with the
Cyrius reference: [`language_comparison.html`](content/cyrius/language/language_comparison.html).

**The same program in each language**, median of 11 alternating rounds
(`tests/languages/`; a second run gave each figure again within 3 %):

| Program | C | Rust | Zig | Go | Blood | Cyrius | Before |
|---|--:|--:|--:|--:|--:|--:|--:|
| Prime sieve to 20 million | 31.1 ms | 32.1 ms | 31.2 ms | 36.9 ms | 29.0 ms | 44.3 ms | 81.5 ms |
| Collatz below 1 million | 72.0 ms | 82.3 ms | 81.9 ms | 137.1 ms | 131.8 ms | 157.7 ms | 463.4 ms |
| Recursive Fibonacci of 38 | 28.5 ms | 64.1 ms | 65.9 ms | 115.0 ms | 111.6 ms | 113.5 ms | 120.7 ms |
| 400 × 400 `f64` matrix product | 9.3 ms | 8.9 ms | 14.1 ms | 15.6 ms | 6.0 ms | 38.1 ms | 90.2 ms |

**The 40 topics that have a Blood example**, median per program:

| | C | Rust | Zig | Go | Blood | Cyrius | Before |
|---|--:|--:|--:|--:|--:|--:|--:|
| Program size, stripped | 14.2 KB | 341.3 KB | 485.3 KB | 1,508.0 KB | 246.3 KB | 29.0 KB | 37.1 KB |
| Build time | 0.05 s | 0.11 s | 6.79 s | 0.10 s | 0.74 s | 0.36 s | 0.44 s |
| Peak memory | 2.1 MB | 2.0 MB | ≤ 0.6 MB | 5.6 MB | 1.9 MB | ≤ 0.6 MB | ≤ 0.6 MB |
| Start to finish | 0.16 ms | 0.22 ms | ≤ 0.1 ms | 0.29 ms | 0.20 ms | ≤ 0.1 ms | ≤ 0.1 ms |

- **Cyrius takes 1.4 to 4.1 times as long as C in these loops.** With 6.8.5 it was 2.6 to 10
  times. Collatz is 2.9 times as fast as it was (`x / 2` and `x % 2` are shifts by
  themselves now), the matrix product 2.4, the sieve 1.8 and Fibonacci 1.06 times. No
  switch and no change to a program: values stay in registers, where they went over the stack.
- **Rust, Zig and Blood share one optimizer, LLVM's.** Go has a compiler of its own, as Cyrius
  has. Those two are level on Fibonacci; Cyrius takes 15 % longer on Collatz, 20 % on the
  sieve, and 2.4 times as long on the matrix product.
- **C's lead on the matrix product is partly vector code,** which Cyrius does not write for a
  loop by itself: without it (`-fno-tree-vectorize`) GCC's program takes 1.7 times as long.
  The rest is work that a loop repeats and need not:
  cyrius's `2026-12-28-ir3-is-correct-but-leaves-the-hot-loops-as-they-are.md`.
- **Blood compiles for CPUs with AVX2 unless told otherwise,** the others here for any
  x86-64. Zig would compile for the machine it runs on; `-mcpu=baseline` stops that.
- **Blood checks arithmetic for overflow in optimized builds,** which costs it time on
  Collatz. Rust, Go and Blood check array bounds here; C, Zig's fast build and Cyrius, on
  plain pointers, do not.
- Zig's build time is that of an optimized build on one core; a debug build takes about 0.7 s.
- C's program size does not include its libc. Zig, Go and Cyrius carry all that they need.
- Memory and start-up of the smallest programs are at the limit of what the launcher can
  see. Zig, Go and Blood start their builds with only their standard library cached.
- Compare columns, not dates: an earlier card, made at 3.0.2 and never recorded here, had
  every language 1.4 to 1.7 times slower, for the machine was.

Repeat it on a quiet machine with `blood`, `zig` and `go` on `PATH`:

```bash
scripts/compare_languages.py speed     # the first table
scripts/compare_languages.py topics    # the second
```

`--before <another checkout of vidya>` adds the last column.

## 3.0.1 against 3.0.2

Both at cyrius 6.7.24. Each figure is the median of the per-run averages of 7
runs of `tests/vidya.bcyr`; the two binaries took turns on one core of a quiet
machine. 3.0.2 has 40 more examples to load.

| Benchmark | 3.0.1 | 3.0.2 | Change |
|---|---|---|---|
| `reg_get_miss` | 39 ns | 47 ns | not stable: 39 to 161 ns between runs |
| `reg_get_hit` | 58 ns | 58 ns | 0 % |
| `field_raw_splice` | 211 ns | 211 ns | 0 % |
| `field_escaped` | 1.04 μs | 1.02 μs | −1.7 % |
| `toml_sections` | 1.00 μs | 1.02 μs | +2.1 % |
| `search_text` | 4.66 μs | 4.66 μs | 0 % |
| `search_text_exact` | 9.57 μs | 9.78 μs | +2.2 % |
| `json_info_response` | 3.56 μs | 3.60 μs | +1.2 % |
| `load_concept` | 28.3 μs | 27.7 μs | −1.9 % |
| `json_list_response` | 45.0 μs | 46.7 μs | +3.7 % |
| `json_search_response` | 160 μs | 162 μs | +1.5 % |
| `load_all` | 3.73 ms | 3.75 ms | +0.5 % |

## 3.0.0 against 3.0.1

3.0.0 at cyrius 6.7.18 and 3.0.1 at 6.7.24, over the same 80 topics. Each
figure is the lowest per-run average of 12 runs of `tests/vidya.bcyr`; the two
binaries took turns, on one core of a machine that was busy with other work.
Read the change, not the absolute numbers: they do not compare with the 2.8.2
table below, which came from an idle machine.

| Benchmark | 3.0.0 | 3.0.1 | Change |
|---|---|---|---|
| `reg_get_miss` | 140 ns | 86 ns | −39 % |
| `reg_get_hit` | 313 ns | 127 ns | −59 % |
| `field_raw_splice` | 1.31 μs | 0.39 μs | −70 % |
| `field_escaped` | 6.74 μs | 2.53 μs | −62 % |
| `toml_sections` | 4.44 μs | 2.18 μs | −51 % |
| `search_text` | 23.5 μs | 12.2 μs | −48 % |
| `search_text_exact` | 37.2 μs | 23.2 μs | −38 % |
| `json_info_response` | 18.2 μs | 7.9 μs | −56 % |
| `load_concept` | 140.6 μs | 81.8 μs | −42 % |
| `json_list_response` | 245 μs | 107 μs | −56 % |
| `json_search_response` | 646 μs | 387 μs | −40 % |
| `load_all` | 23.5 ms | 12.4 ms | −47 % |

Nearly all of it is the toolchain: 3.0.0's source with only the cyrius pin and
vyakarana moved is within 4 % of the 3.0.1 column. The exceptions are
`json_info_response` (3.0.1's own changes take 15 % off) and the two `field_*`
rows (12 %).

> ⚠ **These numbers are not comparable to anything this file published before 2.8.1.**
> Four of the six benchmarks — `reg_get_hit`, `reg_get_miss`, `search_text`,
> `toml_sections` — had been measuring an **empty** registry since 2026-04-08.
> `tests/vidya.bcyr` passed `str_from("id")` where `toml_get` requires a **cstr**
> key; that returns 0 silently, so the bench registry was never populated. The
> tell was in the published table and went unread for four months: `reg_get_hit`
> (390 ns) benchmarked *slower* than it should relative to `reg_get_miss`
> (401 ns) — for a populated open-addressed map a hit must be substantially
> cheaper than a miss, and today it is (136 ns vs 398 ns). Fixed in 2.8.1;
> `load_concept` and `load_all` were always measuring real input.

## Results at 2.8.2 (2026-08-20)

`cyrius bench tests/vidya.bcyr`, 3 runs at cyrius 6.5.29 against the 77-topic
corpus, on an otherwise-idle box. **Mean** is the median of the 3 per-run
averages; Min/Max are the extremes across all 3 runs. The harness subtracts a
measured timer floor (~1.2 µs per clock read) from every sample.

**12 benchmarks** as of 2.8.2 — the five `json_*` / `field_*` rows are new,
added with the `src/vidya_core.cyr` extraction that first made the HTTP
builders reachable from a `.bcyr`.

| Benchmark | Mean | Min | Max | Iters | Tier |
|-----------|------|-----|-----|-------|------|
| **reg_get_hit** | 134 ns | 128 ns | 221 ns | 10,000 | Micro |
| **reg_get_miss** | 400 ns | 376 ns | 1.14 μs | 10,000 | Micro |
| **field_raw_splice** | 605 ns | 549 ns | 1.22 μs | 10,000 | Micro |
| **toml_sections** | 1.89 μs | 1.80 μs | 2.64 μs | 1,000 | Meso |
| **field_escaped** | 3.52 μs | 3.28 μs | 7.58 μs | 10,000 | Meso |
| **search_text** | 6.54 μs | 6.15 μs | 7.78 μs | 1,000 | Meso |
| **json_info_response** | 9.84 μs | 9.01 μs | 21.4 μs | 1,000 | Meso |
| **search_text_exact** | 12.00 μs | 11.22 μs | 25.7 μs | 1,000 | Meso |
| **load_concept** | 44.2 μs | 24.0 μs | 113 μs | 100 | Meso |
| **json_list_response** | 117 μs | 109 μs | 248 μs | 100 | Meso |
| **json_search_response** | 280 μs | 269 μs | 714 μs | 200 | Meso |
| **load_all** (77 topics) | 5.794 ms | 5.783 ms | 5.813 ms | 10 | Macro |

`search_text` scans every id/title/description in the corpus, so it moved from
the Micro tier to Meso once it had a corpus to scan. `toml_sections` likewise.

### What the JSON escaping fix costs

Closing the `/search?q=` injection hole meant routing every user- and
content-derived string through `sandhi_json_escape` instead of splicing it
raw. The paired micro-benchmarks isolate that on one real 130-byte corpus
description:

| Path | Mean |
|---|---|
| `field_raw_splice` — unescaped splice (former behavior, the vulnerability) | 605 ns |
| `field_escaped` — through `sandhi_json_escape` (current) | **3.52 μs** |
| Delta | **+2.9 μs per escaped field** |

In context that is cheap: a whole `/info` body is 9.84 μs, and
`json_search_response` at 280 μs is dominated by the 77-concept scan, not by
escaping. The cost is real and worth naming, but it buys a response that
cannot be forged.

### Case-insensitive search: the folding change is a net win

Search was byte-exact and skipped tags. Making it ASCII-case-insensitive and
restoring the tag branch was expected to cost time — folding is per-byte work
the old `memeq` scan never did. It got **faster** instead, because the fold
replaced a bigger cost than it added.

The old path (`str_has`) copied each field into a fresh null-terminated buffer
via `to_cstr` and then ran `memeq`. The new path (`str_has_ci`) folds the query
once per search and scans `str_data`/`str_len` in place — no copy at all. One
allocation removed per field beats one fold added per byte:

| Path | Mean | Min | Max |
|---|---|---|---|
| `search_text_exact` — copy + byte-exact scan (former behavior) | 12.04 μs | 11.14 μs | 25.74 μs |
| `search_text` — folded in-place scan (current) | **6.49 μs** | 6.15 μs | 7.95 μs |
| Delta | **−46.1%** | — | — |

Real, not noise: the distributions do not overlap (fastest old sample 11.14 μs,
slowest new sample 7.95 μs, across 4 runs of 1,000 iterations each).

The saving compounds on the HTTP surface. `serve` answered every `/search?q=`
request with up to four `to_cstr` allocations per concept — ~308 across the
77-topic corpus — from a bump allocator that never frees, so search memory grew
with request count. That allocation is now gone entirely.

> ⚠ **`search_text` is not comparable to the 9.52 μs published for 2.8.1.**
> That figure probed the registry's already-null-terminated hashmap keys, so it
> never paid the `to_cstr` copy `search()` made for every field — it timed a
> shape production did not have. `search_text_exact` was added to restore that
> copy, and is the honest before-number. The other five benchmarks touch no code
> that changed here and land flat against 2.8.1 (within noise), which is what
> makes the two search rows comparable on the same box.

### Movement across the 6.4.2 → 6.5.29 bump

Same box, same day, 4 runs at each pin, **with the harness fix applied at both**
— so this is the first pin-to-pin comparison in vidya's history that measures
real work. Only two rows clear the noise floor:

| Benchmark | 6.4.2 | 6.5.29 | Delta | Verdict |
|---|---|---|---|---|
| `reg_get_miss` | 504 ns | 398 ns | **−21.0%** | real — distributions do not overlap |
| `load_all` | 5.933 ms | 5.633 ms | −5.1% | modest |
| `load_concept` | 44.44 μs | 42.39 μs | −4.6% | modest |
| `reg_get_hit` | 138.5 ns | 136.5 ns | −1.4% | noise |
| `search_text` | 9.650 μs | 9.520 μs | −1.3% | noise |
| `toml_sections` | 1.834 μs | **1.927 μs** | **+5.1%** | real regression — distributions do not overlap |

## Benchmark tiers

Following the AGNOS benchmark classification:

- **Micro** (<1 μs): data structure operations — registry lookup, TOML section scan, search
- **Meso** (1 μs–1 ms): algorithmic operations — single-concept TOML parse
- **Macro** (>1 ms): full system operations — load every concept in `content/`

## Cyrius vs Rust (frozen v2.0 port comparison)

The original Rust crate (v1.5.0, 2,396 lines, ~800 KB release binary) was ported to Cyrius at v2.0. Numbers below are the v2.0 cut comparison — frozen for historical reference; the current corpus is ~2× the size, so absolute numbers above don't compare directly.

This table **predates** the empty-input harness bug described at the top, and its Cyrius column is consistent with real (populated) measurement — `reg_get_hit` 493 ns on a 35-topic corpus sits on the same curve as today's 136 ns, not on the empty-map curve's 33 ns. It has not, however, been re-verified since; treat it as indicative history rather than a live baseline.

| Benchmark | Cyrius v2.0 (ns) | Rust v1.5.0 (ns) | Ratio |
|-----------|------------------|------------------|-------|
| reg_get_hit | 493 | 17 | 29x slower |
| reg_get_miss | 523 | 16 | 33x slower |
| search_text | 4,000 | 30,496 | **7.6× faster** |
| load_concept | 28,000 | 123,324 | **4.4× faster** |
| load_all (35 topics) | 2,353,000 | 3,830,121 | **1.6× faster** |

**Key takeaways from the port**:

- **Registry lookup**: Rust's `HashMap` with SipHash beats Cyrius's FNV-1a + open addressing by ~30×. World-class stdlib hashmap, expected.
- **Search**: Cyrius's simple `cstr_contains` scan beats Rust's case-insensitive multi-token scoring with allocation — simpler algorithm wins on small corpora. (Note the v2.0 Cyrius column is *case-sensitive* search; the Rust column it beats was case-insensitive. Cyrius search is case-insensitive again as of the unreleased fix above, and at 6.49 μs on a 2× larger corpus it stays ahead — but this row compares unlike behavior and was never re-run.)
- **Load concept**: Cyrius's ~250-line hand-written TOML parser beats Rust's full `toml` crate + serde by ~4×.
- **Load all**: Cyrius's bump allocator + smaller parser wins at scale by ~1.6×.

## Notes

- Cyrius benchmarks use `lib/bench.cyr` (nanosecond precision via `clock_gettime(CLOCK_MONOTONIC_RAW)`).
- Rust v1.5.0 numbers were collected with criterion (statistical, N=100+ iterations with warmup).
- Cyrius source: `src/main.cyr` (CLI plumbing, routes, `main()`) + `src/vidya_core.cyr` (domain + JSON layer), split at v2.8.2 so the suite and the benchmarks run the same code the binary serves.
- Binary size (85 KB at v2.0 → ~1.1 MB at v2.7.1 → 14.66 MB at v2.8.0 → 2.56 MB at v2.8.1 → **2,563,160 B at v2.8.2**) is driven by content parsing, the bundled vyakarana tokenizer, and the sandhi HTTP stdlib. The v2.8.0 spike was ~13 MB of sigil parallel-crypto static data linked through sandhi's TLS transitive; cyrius 6.5.x no longer places it that way. Current size is tracked in [`docs/development/state.md`](docs/development/state.md).
- Raw history in `target/bench-history/` (per-snapshot via `scripts/bench-history.sh`). Rust baseline frozen in `bench-history-rust.csv`.

## Running benchmarks

```bash
cyrius bench tests/vidya.bcyr             # auto-build + run (explicit path:
                                          # no-arg discovery broke in 6.4.x,
                                          # fixed in 6.5.x — the path works
                                          # on both sides)
./scripts/bench-history.sh                # snapshot to target/bench-history/<ts>-<sha>.txt
```
