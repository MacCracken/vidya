# 0004 — Blood as a pinned twelfth language

**Status**: Accepted
**Date**: 2026-12-28

## Context

[Blood](https://github.com/anomalyco/blood) is a general-purpose language with
compile-time ownership, no garbage collector, and services (`needs` /
`provide`) in its function signatures. Those are ideas the corpus already
teaches in `languages/ownership_and_borrowing` and `languages/effect_systems`.

It is also weeks old. Its repository dates from 2026-12-12, it was at v0.0.25
by 2026-12-27, and it promises no backward compatibility before 1.0. Four of
the five releases from 0.0.21 to 0.0.25 list breaking changes. Every other
corpus language targets its latest release and floats in CI.

An unrelated research compiler, `jkindrix/blood`, has the same name.

## Decision

Blood is the corpus's twelfth language: `blood.blood`, `Lang.BLOOD`.

- **One exact version.** `BLOOD_TARGET` in `scripts/blood_check.sh` names it.
  CI installs that release, and `VIDYA_STRICT=1` refuses any other. Moving it
  is a deliberate change, made with the fixes it needs.
- **One checker for both validators.** `scripts/blood_check.sh` runs `blood
  check`, `lint`, `test` and `run` in a throwaway package. `blood run` alone
  is not a gate: it exits 0 on a file whose unreached code does not type-check.
- **C access is asked for in the file.** Blood grants C symbols in a package
  manifest, which a lone example does not have. An example names them on a
  `// @ffi` line, the checker writes the manifest, and any other symbol is
  refused.
- **Coverage arrives by group**, `fundamentals` first. `vidya gaps` reports
  the rest.

## Consequences

- **Positive** — the corpus gains a language with typed services, linear types
  and property tests built in, and a record of how well an AI writes it
  ([the attempt log](../development/blood-authoring/README.md)).
- **Negative** — `complete` in `vidya stats` and `GET /stats` falls from 80 to
  the number of topics that have a Blood file (31 on the day of this ADR). Each version move can break
  every Blood file at once. The CI content job downloads another 140 MB, and
  installs clang, which Blood links with.
- **Neutral** — vyakarana has no Blood grammar, so `vidya code` prints Blood
  uncoloured and `/code` sends no tokens for it.

## Alternatives considered

- **Wait for 1.0.** No breakage, but no Blood content until then, and no
  record of how the language changes on the way.
- **Float on the latest release, as the others do.** Upstream releases almost
  daily, so CI would go red for reasons unrelated to any change here.
- **All 80 topics at once.** Moving to a new release would then mean fixing up
  to 80 files. One group shows what a version move costs first.
- **Leave Blood out of `complete`.** That needs a notion of optional languages
  in the API. The gap is real, and `gaps` exists to say so.
