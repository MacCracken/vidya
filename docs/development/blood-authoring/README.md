# How well an AI writes Blood: the attempt log

One JSON Lines file per Blood release, one line per compile, written while
Claude wrote the corpus's Blood examples. The finished files do not show how
they got there; this does. Results hold for the release in the file name and
no other: Blood is pre-alpha and changes from one release to the next.

`scripts/blood_attempt.py <group>/<topic>` runs the gate and appends the line.
Use it for every compile of an example, the first draft included.

## Blood 0.0.25 (2026-12-28, Claude Opus 5.6)

[`0.0.25.jsonl`](0.0.25.jsonl): 40 topics, 102 attempts.

| | `fundamentals` | `languages` | `systems` | `data` | All |
|---|---|---|---|---|---|
| Topics | 14 | 9 | 8 | 9 | 40 |
| First draft compiled (`blood check`) | 10 | 2 | 7 | 5 | 24 |
| First draft passed the whole gate | 4 | 2 | 7 | 3 | 16 |
| Attempts until every topic passed | 28 | 21 | 9 | 18 | 76 |
| Most attempts for one topic | 3 | 4 | 2 | 3 | 4 |
| Revisions after passing | 2 | 8 | 11 | 5 | 26 |

`fundamentals` uses Blood the way its manual does. `languages` asks what its
type system can and cannot express, and that is where the guesses were wrong.
In `systems`, `syscalls_and_abi` came first and alone, to try C calls, C struct
layout and raw bytes together. The other seven, drafted as one batch, all
passed at once. Two things differ from the earlier batches: 24 topics' worth of
errors were in context by then, and these seven are mostly integers, structs
and vectors, which ask little of the borrow checker. The log cannot say how
much each of the two did. `data`, with more text, trees and open files, went
back to about half.

| Topic | First draft compiled | Passed on attempt | What stopped the others |
|---|---|---|---|
| algorithms | yes | 1 | |
| concurrency | yes | 1 | |
| fixed_point_arithmetic | yes | 1 | |
| performance | yes | 1 | |
| error_handling | yes | 2 | lint advice `unmarked_copy` |
| memory_management | yes | 3 | lint `needless_clone`; a false assertion |
| security | yes | 2 | lint `conditional_assert` |
| state_machines | yes | 2 | lint `conditional_assert` |
| testing | yes | 2 | lint `conditional_assert`, twice |
| tracing | yes | 2 | a false assertion |
| strings | **no** | 2 | `type_mismatch` |
| iterators | **no** | 3 | `syntax_error`; lint advice `unmarked_copy` |
| design_patterns | **no** | 3 | `moved_read_param`; `view_escapes` |
| input_output | **no** | 3 | `unreachable_catch_arm`; `linear_not_consumed` |
| dependent_types | yes | 1 | |
| macro_systems | yes | 1 | |
| effect_systems | **no** | 2 | `syntax_error` |
| functional_patterns | **no** | 2 | `view_escapes`, `convention_mismatch` |
| ownership_and_borrowing | **no** | 2 | `dot_call` |
| type_systems | **no** | 2 | `unsupported_type` |
| pattern_matching | **no** | 3 | unsupported `ownership`, twice |
| module_systems | **no** | 4 | `unsupported_type`; `view_escapes`; no program to run |
| trait_and_typeclass_systems | **no** | 4 | `unbound_name`; `trait_call`; lint `unsafe_text_push_byte` |
| syscalls_and_abi | **no** | 2 | `extern_signature`, twice |
| allocators, boot_and_startup, filesystems, interrupt_handling, kernel_topics, process_and_scheduling, virtual_memory | yes, all seven | 1 | |
| compression | yes | 1 | |
| serialization | yes | 1 | |
| write_ahead_logging | yes | 1 | |
| btree_indexing | yes | 2 | a false assertion |
| concurrent_file_access | yes | 2 | lint `empty_catch_swallow` |
| jsonl_format | **no** | 2 | `type_mismatch` |
| page_management | **no** | 3 | `syntax_error`; `unsupported_pattern` |
| sql_parsing | **no** | 3 | `view_escapes`, twice |
| transactions_and_acid | **no** | 3 | unsupported `ownership`; lint `silent_catch` |

### What the errors were

- **Keeping what a callback or a match lends.** The most common kind, in five
  topics. The result of a stored `fn(str) -> str` counts as a borrow of its
  argument; a closure type must name in `from { .. }` what its result may
  hold; `match` lends the parts of a value and `match move` hands them over.
- **Features assumed from other languages.** There is no type alias (`type`
  always takes a rule), which stopped two topics. `try f() catch { .. }` is not
  a form, and `try f()` makes a `Result` only when `f` has one failure type.
  A `catch` arm names its error type in full.
- **Precedence.** `??` binds more loosely than `==`, so `a ?? [] == b` compares
  `[]` with `b`.
- **Types that have to be written.** A layer's `let` needs one, and `.Some(x)`
  needs the expected type to be known already.
- **Linear values and `?`.** An open file must be closed on the path that `?`
  takes too, so the close belongs in a `defer`.
- **Struct literals in a `for` header** do not parse. Bind the value first.
- **`blood run` starts the first namespace's `main`**, whatever the others hold.
- **A slice after C's `...`.** Each variadic value is one register, and a slice
  is a pointer and a length, so the two are passed separately.
- **A function that does not exist**, `std.num.to_hex`. It was the only
  invented name in 40 drafts; signatures were searched for before each batch.
- **Tests that prove nothing.** Four property tests in three files asserted
  only inside a branch that a run could skip. Lint found every one.

### Passing is not the same as being right

- **Mistakes that a clean first pass hid.** Four of the seven `systems` drafts
  that passed at once were wrong, and only reading them against their sources
  showed it. Renaming a file to its own name deleted it. The boot model refused
  a mode switch one step before the CPU would. The double-fault table lacked
  two newer exceptions. And two early returns in a `main` could have ended the
  program, successfully, with nothing checked.
  The same reading of `data` found four more. A pager cleared a page's "free"
  mark before the header moved past it, so a crash in between would have ended
  all allocation. An unknown field was reported as a wrong version. A B-tree
  accepted its own "deleted" marker as a value. And a claim about appending
  left out that it does not hold on NFS.
- **Planted bugs.** Of 158 bugs planted in finished examples, 18 got through. One
  changes nothing for any valid input. The other seventeen were gaps in the
  examples' own checks, mostly a rule tested from one side only, and are fixed.
  Nine of the 18 were in topics that had passed on their first attempt.
- **A hollow assertion.** `syscalls_and_abi` passed while comparing 0 with
  0 + 0: it read malloc's totals before anything had used malloc. Asking for a
  total above zero showed it.
- **False comments.** The gate cannot read prose. Trying 23 claims from the
  `languages` comments as small programs found three false ones: that a
  function without `needs` cannot observe anything outside, that a constant
  cannot be a pattern, and that `priv` hides a function from other namespaces
  in the same file. Two more false beliefs had surfaced as failed assertions:
  cloning a string literal does not allocate, and a derived `Show` prints
  `Level.Warn`, not `Warn`.

### What the numbers do not say

- **The language reference was in context.** Before `fundamentals`, Claude had
  read the `SKILL.md`, `language.md` and `traps.md` that ship with 0.0.25, its
  example programs, and the `concurrency`, `effects` and `testing` guides.
  Before `languages` it added the `language`, `ownership`, `packages` and
  `traps` guides. It searched `std.sig` before each batch. Forking tasks,
  layers with state, and writing a deriver were looked up in Blood's own
  source, so `macro_systems` had a working deriver to follow. Before `systems` it added
  the `ffi` and `bytes` guides. This measures
  writing Blood with its manual open, not from memory.
- **The first compiles are not in the log.** Small probe files came before
  the corpus, to learn how `blood run` behaves. The first ones were meant to
  pass, and failed with `untyped_literal` and `service_wiring`. Another probe,
  between attempts, printed the values behind the two false assertions. One more, before the
  `systems` draft, tried how a manifest admits a C call, and showed that `main`
  has to `provide` an `extern service` itself.
- **The topics are not independent.** They were drafted in batches of five,
  nine, nine, one, seven and nine, so each batch had seen the errors of the ones
  before.
- **The gate changed once.** Until attempt 2 of `iterators`, lint advice failed
  it too. The two attempts that only advice stopped carry
  `"stopped_by_advice_only": true`. Under the final rule, one more first draft
  (`error_handling`) would have passed the whole gate.
- **Some fields were corrected.** The recorder first logged `tracing` attempt 1
  as stopped at `lint` (it was `run`), and missed the code of `iterators`
  attempt 1 and `pattern_matching` attempt 1. Outputs are as printed.
- **One line was removed.** The first run of `syscalls_and_abi` stopped in the
  checker's own reading of the `@ffi` line, before Blood saw the file.
- 40 topics, one model, one run each.

## Fields

| Field | Meaning |
|---|---|
| `topic`, `attempt` | The topic's id, and its compiles counted from 1. |
| `blood` | `blood --version`, store vintage included. |
| `at`, `lines` | UTC time; length of the source. |
| `compiled` | `blood check` accepted it (types and ownership). |
| `stopped_at` | `check`, `lint`, `test`, `run`, or `pass`. |
| `codes` | Diagnostic codes in the output, lint advice included. |
| `output` | The gate's output, exactly. Empty when it passed. |
| `change_since_last_attempt` | Diff from the attempt before: the fix. |
