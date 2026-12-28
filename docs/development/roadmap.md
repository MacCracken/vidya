# Vidya — Roadmap

> **Future work only.** Shipped work is in [CHANGELOG.md](../../CHANGELOG.md).
> The current version, pins, sizes and gate counts are in [state.md](state.md).
> Process, toolchains and gates are in [CLAUDE.md](../../CLAUDE.md).
>
> **Last updated**: 2026-12-25, for 3.0.1 (cyrius 6.7.24, vyakarana 2.10.2).

## Sequence

| Release | Theme | Consumer-visible |
|---|---|---|
| next | Renderer surface, P6 Cyrius concepts | Additive |

Toolchain patches (cyrius, vyakarana, Zig) land between these whenever
upstream moves. They follow CLAUDE.md's work loop.

- **Renderer.** It is additive (opt-in flags), and it adds the third and
  fourth tokenize call sites. Those are what justify adopting vyakarana's
  pull adapter.
- **P6.** 3.0.0 made `cyrius/` a group, so the P6 topics land in their final
  place: `cyrius/<topic>/`.

---

## Next

### Renderer surface (additive)

- [ ] **Themes.** The ANSI palette is hard-coded in `ansi_open_for_kind`
  (`src/vidya_core.cyr`). Move palettes to `content/theme/*.toml`,
  keyed by vyakarana `kind_name` (its architecture note 004). Add
  `--theme=<name>` to `code` and `theme=<name>` to `GET /code/...`.
- [ ] **Wider scope, opt-in** so existing output is unchanged:
  `info <topic> --code <lang>` renders the example inline, and
  `compare <topic> <l1> <l2>` renders both sides.
- [ ] Those add the third and fourth tokenize call sites. Use vyakarana's
  `tokenize_stream_next` pull adapter there (it shipped upstream), rather
  than a third hand-written loop. All sites share `render_tokens`' one
  stream (3.0.1), so a second render ends the first: `compare` renders one
  side after the other.
- Rule: if vyakarana mistokenizes a sample, file the bug at vyakarana. Never
  patch tokens in vidya's renderer.
- Start from vyakarana's
  [consumer integration guide](https://github.com/MacCracken/vyakarana/blob/main/docs/guides/consumer-integration.md)
  and
  [theme-palette contract](https://github.com/MacCracken/vyakarana/blob/main/docs/architecture/004-theme-palette-contract.md).

### P6 — Cyrius-specific concepts

`cyrius/basics`, `cyrius/bootstrap`, `cyrius/agents`, `cyrius/capabilities`,
`cyrius/ipc`. These are concept topics that document Cyrius patterns the way
other topics document general ones, in the `cyrius` group beside its
language reference and field notes (which are not topics). Same rules as any
topic: Cyrius reference first, then the others.

### Blood coverage

49 topics have no `blood.blood`: every group but `fundamentals`, `languages`
and `systems`. Blood has C calls, C struct layout and raw bytes
(`systems/syscalls_and_abi`). What it lacks is inline assembly, which none of
the 49 uses in C, Rust or Zig, so no group is blocked. One group at a time,
and read each finished example against its sources: a clean gate said nothing
about four mistakes in `systems`. Log each attempt with `scripts/blood_attempt.py`
([ADR 0004](../adr/0004-blood-as-a-pinned-twelfth-language.md)).

---

## Waiting on a trigger

| Item | Trigger | Action |
|---|---|---|
| Redundant stdlib declarations | cyrius makes transitive follow-through contractual | Drop `chrono`, `dynlib`, `ct`, `keccak` and `sigil` from `[deps] stdlib`. At 6.7.24 a build without the five succeeds, at the same size, but nothing promises that. The compiler hints the other way: a stdlib file that `lib/` and the lock do not cover should be declared (see `cyrius.cyml`). |
| Split the content CI job | Content Validation passes ~15 min (5.7 min on 2026-12-25) | A per-language matrix; the script's stages are independent. |
| Zig tail calls in the gate | Zig's self-hosted x86_64 backend performs `@call(.always_tail, …)` (0.17.1 still refuses: "compiler backend 'stage2_x86_64' does not support tail calls") | Drop the `zig_backend == .stage2_llvm` guard in `languages/functional_patterns/zig.zig`, so the gate runs `sumToTail` instead of skipping it on x86_64. |
| OpenQASM `const` | qiskit-qasm3-import accepts `const` declarations (0.6.0: "node of type ConstantDeclaration is not supported") | Size `languages/dependent_types/openqasm.qasm`'s registers with `const` instead of literal expressions. |
| OpenQASM `for` over registers | qiskit-qasm3-import can index a register with a loop variable, and accepts `uint` (0.6.0 does neither) | Rewrite `fundamentals/iterators/openqasm.qasm`'s unrolled map and fold as `for` loops. |
| Blood version move | A Blood release fixes or adds something the corpus needs, or CI can no longer install 0.0.25 | Change `BLOOD_TARGET` in `scripts/blood_check.sh`, follow that release's `UPGRADE.md`, fix what the gate reports, and start a new attempt log. |
| Rehydration field note | A third port hits it (vidya and sit so far) | Promote `cyrius lib sync` vs `cyrius update`, plus the clean-rehydrate requirement, to a field note. |
| Content integrity route | A consumer asks for it | Hash `content/` at startup with sigil and serve the result at `/integrity`. |

## Cross-repo (not vidya's to edit)

- **vyakarana**: a Blood grammar, registered as `blood`. At 2.10.2 there is
  none, so `vidya code` prints Blood uncoloured. A test in `tests/vidya.tcyr`
  fails when one arrives, as a reminder to update the docs.
- **zugot**: `marketplace/vidya.cyml` pins 3.0.0, whose tarball lacks the
  `build` group. It needs 3.0.1 and its sha256 (see [state.md](state.md)).
- **Sibling repos' CI action majors**: see
  [ecosystem-action-pins.md](ecosystem-action-pins.md).
