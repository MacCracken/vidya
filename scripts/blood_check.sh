#!/usr/bin/env bash
# Validate one Blood example: type-check, lint, test and run it.
# Usage: scripts/blood_check.sh <file.blood>
#
# Used by scripts/validate-content.sh and by `vidya validate`
# (validate_command in src/vidya_core.cyr), so the two cannot drift.
#
# `blood run FILE` is not a gate on its own. It compiles only what main()
# reaches: at 0.0.25 a file with a type error in an unreached function, and
# one whose `test` block was ill-typed, both printed "All … examples passed."
# and exited 0. So each file is copied into a throwaway package, where
#   blood check   types and ownership of every definition, tests included
#   blood lint    no errors or warnings (the role gofmt and vet play for Go)
#   blood test    runs the `test` blocks, when the file has any
#   blood run     runs the main() of the file's first namespace
#
# Calling C takes permission in the package's manifest. An example asks for it
# with the symbols it uses, on a line of its own:
#   // @ffi getpid syscall
# Without that line the package gets none, and a C call does not compile.
#
# Blood is pre-alpha and promises no compatibility before 1.0, so the corpus
# targets one exact release. This line is the only place that names it: the
# gate and .github/workflows/ci.yml read it from here.
BLOOD_TARGET="0.0.25"

set -euo pipefail

if [[ $# -ne 1 || ! -f "$1" ]]; then
    echo "usage: scripts/blood_check.sh <file.blood>" >&2
    exit 2
fi

work="$(mktemp -d "${TMPDIR:-/tmp}/vidya_blood.XXXXXX")"
trap 'rm -rf "$work"' EXIT

name="$(basename "$1")"
cp "$1" "$work/$name"
cd "$work"

# These words go into the manifest, so the whole line must be C identifiers.
symbols="$(sed -nE 's|^// @ffi(( [A-Za-z0-9_]+)+)$|\1|p' "$name")"
ffi=""
if [[ -n "$symbols" ]]; then
    # shellcheck disable=SC2086  # split into words on purpose
    ffi=", ffi: Ffi { symbols: [$(printf '"%s", ' $symbols)] }"
fi
printf 'Package { name: "vidya_example"%s }\n' "$ffi" > package.blood
# The first namespace, by sed alone. Piped into `head -1`, sed can still be
# writing when head exits, and under pipefail that kills the script (exit 141).
# It did in CI, on the one example that has several namespaces.
entry="$(sed -n '/^namespace /{s/^namespace \([A-Za-z0-9_.]*\).*/\1/p;q}' "$name")"
if [[ -z "$entry" ]]; then
    echo "$name has no namespace line"
    exit 1
fi

# --frozen: no network, no version download. --db: the package's store lives
# and dies with $work instead of piling up in the user's cache, one per run.
blood_q() {
    local out rc=0
    out="$(blood --frozen --db "$work/.store" "$@" 2>&1)" || rc=$?
    if [[ $rc -ne 0 ]]; then
        printf 'blood %s failed (exit=%d)\n%s\n' "$1" "$rc" "$out"
        exit "$rc"
    fi
    last_out="$out"
}

blood_q check
# lint exits 0 whatever it finds, so its output is what is tested: anything
# but advice fails. Advice is only printed, because some of it is a judgment
# call: unmarked_copy asks for @derive(Copy) on a stateful iterator, whose
# copies would then advance separately.
blood_q lint
if [[ "$last_out" != *"ok: 0 lint findings"* ]]; then
    printf 'blood lint has findings\n%s\n' "$last_out"
    not_advice="$(printf '%s\n' "$last_out" | grep -v ': advice lint\[' || true)"
    if [[ "$not_advice" == *[![:space:]]* ]]; then
        exit 1
    fi
fi
# `blood test` exits 2 when nothing matches, so ask only when there are tests.
if grep -qE '^test[[:space:]]*"' "$name"; then
    blood_q test
fi
# By name, not by file: `blood run FILE` ignores package.blood and its ffi.
blood --frozen --db "$work/.store" run "$entry.main"
