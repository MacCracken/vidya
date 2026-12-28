# How well an AI writes Blood: the attempt log

One JSON Lines file per Blood release, one line per compile, written while
Claude wrote the corpus's Blood examples. The finished files do not show how
they got there; this does. Results hold for the release in the file name and
no other: Blood is pre-alpha and changes from one release to the next.

`scripts/blood_attempt.py <group>/<topic>` runs the gate and appends the line.
Use it for every compile of an example, the first draft included.

## Blood 0.0.25 (2026-12-28, Claude Opus 5.6)

[`0.0.25.jsonl`](0.0.25.jsonl): the 14 `fundamentals` topics, 30 attempts: 28
until each topic passed, and two revisions afterwards.

| | |
|---|---|
| First draft compiled (`blood check`) | 10 of 14 |
| First draft passed the whole gate | 4 of 14 (5 under the gate's final lint rule) |
| Attempts until the gate passed | 28 for 14 topics: 4 took one, 6 took two, 4 took three |

| Topic | First draft compiled | Passed on attempt | What stopped the others |
|---|---|---|---|
| algorithms | yes | 1 | (attempt 2 is a stronger test, see below) |
| concurrency | yes | 1 | |
| fixed_point_arithmetic | yes | 1 | |
| performance | yes | 1 | |
| error_handling | yes | 2 | lint advice `unmarked_copy` |
| memory_management | yes | 3 | lint `needless_clone`; a false assertion (attempt 4 corrects a comment) |
| security | yes | 2 | lint `conditional_assert` |
| state_machines | yes | 2 | lint `conditional_assert` |
| testing | yes | 2 | lint `conditional_assert`, twice |
| tracing | yes | 2 | a false assertion |
| strings | **no** | 2 | `type_mismatch` |
| iterators | **no** | 3 | `syntax_error`; lint advice `unmarked_copy` |
| design_patterns | **no** | 3 | `moved_read_param`; `view_escapes` |
| input_output | **no** | 3 | `unreachable_catch_arm`; `linear_not_consumed` |

### What the errors were

- **Borrowing through a callback.** The result of a stored `fn(str) -> str`
  counts as a borrow of its argument, so keeping it needs `.clone()`. Two
  attempts went on this one; cloning the argument did not help.
- **Linear values and `?`.** An open file must be closed on the path that `?`
  takes too, so the close belongs in a `defer`.
- **`try` and `catch`.** `try f()` makes a `Result` only when `f` has one
  failure type, and `try f() catch { .. }` is not a form.
- **Struct literals in a `for` header** do not parse. Bind the value first.
- **Tests that prove nothing.** Four property tests in three files asserted
  only inside a branch that a run could skip. Lint found every one.
- **Two wrong beliefs about the library.** Cloning a string literal does not
  allocate, and a derived `Show` prints `Level.Warn`, not `Warn`.

Compiling is not the same as being right. Of 31 bugs planted in the finished
examples, 30 were caught. The survivor was an off-by-one in `algorithms`' own
binary search, which had passed on its first attempt with a property test that
seldom searched for a value that was there. Attempt 2 is the fix.

### What the numbers do not say

- **The language reference was in context.** Claude had read the `SKILL.md`,
  `language.md` and `traps.md` that ship with 0.0.25, its example programs, and
  the `concurrency`, `effects` and `testing` guides, and had searched
  `std.sig` for signatures before each batch. Forking tasks was looked up in
  Blood's own tests. This measures writing Blood with its manual open, not
  from memory.
- **The first compiles are not in the log.** Small probe files came before
  the corpus, to learn how `blood run` behaves. The first ones were meant to
  pass, and failed with `untyped_literal` and `service_wiring`. Another probe,
  between attempts, printed the values behind the two false assertions.
- **The topics are not independent.** They were drafted in batches of five and
  nine, so the second batch had seen the first one's errors.
- **The gate changed once.** Until attempt 2 of `iterators`, lint advice failed
  it too. The two attempts that only advice stopped carry
  `"stopped_by_advice_only": true`.
- **Two fields were corrected by hand.** The recorder first logged `tracing`
  attempt 1 as stopped at `lint` (it was `run`), and missed the `syntax_error`
  code of `iterators` attempt 1. Outputs are as printed.
- Fourteen topics, one model, one run each.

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
