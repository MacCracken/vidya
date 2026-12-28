#!/usr/bin/env bash
# Validate all content examples compile and run correctly.
# Usage: ./scripts/validate-content.sh [--lang <name>]... [content-dir]
#        ./scripts/validate-content.sh --list
# Runs every language, or only those given with --lang (CI runs one per job).
# --list prints the names, which are the file stems: rust, asm_x86_64, ...
# Skips languages whose toolchain isn't installed (counted separately).
#
# Diagnostics contract:
#   - Every test prints `  → <Lang>` BEFORE running, so if a CI step
#     truncates we can see which language was last active.
#   - On success: `  ✓ <Lang>`.
#   - On failure: `  ✗ <Lang> (exit=N)` + the combined stdout+stderr
#     captured during the run, dumped inline. Combined capture matters:
#     a program that prints to stdout then aborts loses that stdout
#     under stderr-only capture (the bug that bit the module_systems
#     diagnosis in 2.7.1 CI).
set -euo pipefail

# Every language the gate knows. CI makes one job from each, so a language
# added here gets a job, and one without a setup in ci.yml fails there.
ALL_LANGS=(rust python c go typescript shell openqasm zig asm_x86_64 asm_aarch64 cyrius blood)

LANGS=()
CONTENT_DIR=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --list) printf '%s\n' "${ALL_LANGS[@]}"; exit 0 ;;
        --lang)
            if [[ " ${ALL_LANGS[*]} " != *" ${2:-?} "* ]]; then
                echo "unknown language: ${2:-(none)} (one of: ${ALL_LANGS[*]})" >&2
                exit 2
            fi
            LANGS+=("$2"); shift 2 ;;
        -*) echo "unknown option: $1" >&2; exit 2 ;;
        *)  CONTENT_DIR="$1"; shift ;;
    esac
done
CONTENT_DIR="${CONTENT_DIR:-content}"
ONLY=false
if [[ ${#LANGS[@]} -gt 0 ]]; then ONLY=true; else LANGS=("${ALL_LANGS[@]}"); fi

selected() { [[ " ${LANGS[*]} " == *" $1 "* ]]; }

# has_example <language> <file>: is it selected, and does this topic have it?
declare -A SEEN=()
has_example() {
    selected "$1" && [[ -f "$2" ]] || return 1
    SEEN[$1]=$(( ${SEEN[$1]:-0} + 1 ))
}

PASS=0
FAIL=0
SKIP=0
ERRORS=()

# ── Detect available toolchains ────────────────────────────────────────
has_cmd() { command -v "$1" &>/dev/null; }

HAS_ZIG=false;         has_cmd zig && HAS_ZIG=true
HAS_AARCH64_AS=false;  has_cmd aarch64-linux-gnu-as && HAS_AARCH64_AS=true
# qemu-user ships `qemu-aarch64`; qemu-user-static (what CI installs, and
# what --no-install-recommends leaves you with on noble) ships ONLY
# `qemu-aarch64-static`. Probing the unsuffixed name alone silently skipped
# all 77 AArch64 examples on every CI run — accept either, and remember which.
QEMU_AA64=""
HAS_QEMU_AA64=false
if has_cmd qemu-aarch64; then        QEMU_AA64=qemu-aarch64;        HAS_QEMU_AA64=true
elif has_cmd qemu-aarch64-static; then QEMU_AA64=qemu-aarch64-static; HAS_QEMU_AA64=true
fi
HAS_CYRIUS=false;      has_cmd cyrius && HAS_CYRIUS=true

# Python. The corpus targets 3.15 (docs/sources.md). VIDYA_PYTHON picks the
# interpreter (CI sets it to python3.15); bare `python3` is the default. A run
# on an older Python says nothing about the target, so VIDYA_STRICT fails it,
# and a plain run says which version it used.
PY_TARGET="3.15"
PY_CMD="${VIDYA_PYTHON:-python3}"
PY_VER=none
selected python && PY_VER="$($PY_CMD -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null || echo none)"
PY_OK=false
if [[ "$PY_VER" != "none" ]] && [[ "$(printf '%s\n%s\n' "$PY_TARGET" "$PY_VER" | sort -V | head -1)" == "$PY_TARGET" ]]; then
    PY_OK=true
fi

# C standard flag. The corpus targets C23 (ISO/IEC 9899:2024), but the SPELLING
# of the flag depends on the compiler: gcc >= 14 accepts `-std=c23`, while
# gcc 13 (Ubuntu 24.04's) only knows the pre-ratification `-std=c2x`. They
# select the same standard (`__STDC_VERSION__` is 202311 either way). CI has run
# Arch's current GCC since 2.9.4, but probing keeps the gate working on an
# older host. Hardcoding `c23` broke CI for eight commits while CI was on
# ubuntu-latest's gcc 13.
C_STD=c2x
if echo 'int main(void){return 0;}' | gcc -std=c23 -x c - -o /dev/null 2>/dev/null; then
    C_STD=c23
fi

# TypeScript type-checking. `tsx` STRIPS types and runs — it never type-checks,
# so without this the corpus was shipping TypeScript nobody had checked. Needs
# both tsc and @types/node; probed separately so a dev without them still gets
# a useful run (and VIDYA_STRICT catches the omission in CI).
HAS_TSC=false
TSC_TYPEROOTS=""
TSC_CMD=""
# Resolve an INSTALLED tsc once. The obvious `npx -y -p typescript@latest tsc`
# works, but it is one npx resolution per file — 77 of them, each able to touch
# the registry. Prefer a real binary; fall back to npx only if none is found.
_npm_root=""
if selected typescript; then
_npm_root="$(npm root -g 2>/dev/null || true)"
for c in "${VIDYA_TSC:-}" ./node_modules/.bin/tsc \
         "$_npm_root/typescript/bin/tsc" \
         "$HOME/.npm-global/lib/node_modules/typescript/bin/tsc"; do
    [[ -n "$c" && -f "$c" ]] && { TSC_CMD="$c"; break; }
done
[[ -z "$TSC_CMD" ]] && npx -y -p typescript@latest tsc --version >/dev/null 2>&1 \
    && TSC_CMD="npx -y -p typescript@latest tsc"
if [[ -n "$TSC_CMD" ]]; then
    # VIDYA_TSC_TYPEROOTS lets a caller point at an out-of-tree @types dir.
    for r in "${VIDYA_TSC_TYPEROOTS:-}" ./node_modules/@types \
             "$_npm_root/@types" \
             "$HOME/.npm-global/lib/node_modules/@types"; do
        [[ -n "$r" && -d "$r/node" ]] && { TSC_TYPEROOTS="$r"; break; }
    done
    [[ -n "$TSC_TYPEROOTS" ]] && HAS_TSC=true
fi
fi

# OpenQASM: qiskit only. The former `cargo run --example test_qasm` probe was
# Rust-era debt (vidya migrated off Rust at v2.0; the example survives only in
# rust-old/) AND a latent false-green: its branch printed "✓ OpenQASM (native)"
# and incremented PASS without validating anything.
#
# The corpus is OpenQASM 3.1 (since vidya 2.9.4). scripts/qasm_check.py loads
# each file with qiskit's OpenQASM 3 importer and runs its `// @expect` lines in
# a seeded qiskit-aer simulation, so it needs all three packages.
QASM_VALIDATOR=""
QASM_PYTHON="python3"
[[ -f ".venv/bin/python3" ]] && QASM_PYTHON=".venv/bin/python3"
if selected openqasm && $QASM_PYTHON -c "import qiskit, qiskit_qasm3_import, qiskit_aer" 2>/dev/null; then
    QASM_VALIDATOR="qiskit"
fi

# Blood is pre-alpha and breaks between releases, so the corpus targets one
# exact version, named in scripts/blood_check.sh. Another version says nothing
# about the target: a plain run warns, and VIDYA_STRICT refuses it.
BLOOD_TARGET="$(sed -n 's/^BLOOD_TARGET="\(.*\)"$/\1/p' scripts/blood_check.sh)"
BLOOD_VER="$(blood --version 2>/dev/null | awk 'NR == 1 { print $2 }' || true)"
HAS_BLOOD=false;       has_cmd blood && has_cmd clang && HAS_BLOOD=true

# Line-buffer wrapper: forces external commands to flush per-line so
# CI log streaming sees output before any abort/crash. Falls back to
# direct exec when stdbuf isn't available.
if has_cmd stdbuf; then
    LB() { stdbuf -oL -eL "$@"; }
else
    LB() { "$@"; }
fi

echo "=== Vidya Content Validation ==="
TOOLS=()
selected zig         && TOOLS+=("zig=$HAS_ZIG")
selected asm_aarch64 && TOOLS+=("aarch64-as=$HAS_AARCH64_AS" "qemu-aarch64=$HAS_QEMU_AA64${QEMU_AA64:+ ($QEMU_AA64)}")
selected openqasm    && TOOLS+=("qasm=${QASM_VALIDATOR:-none}")
selected cyrius      && TOOLS+=("cyrius=$HAS_CYRIUS")
selected typescript  && TOOLS+=("tsc=$HAS_TSC")
selected c           && TOOLS+=("c-std=$C_STD")
selected python      && TOOLS+=("python=$PY_VER ($PY_CMD)")
selected blood       && TOOLS+=("blood=${BLOOD_VER:-none}")
[[ "$ONLY" == "true" ]] && echo "  Only: ${LANGS[*]}"
echo "  Toolchain: ${TOOLS[*]:-(not probed)}"
[[ "${VIDYA_STRICT:-0}" == "1" ]] && echo "  VIDYA_STRICT=1 — any skipped example fails the run"
if selected python && [[ "$PY_OK" != "true" ]]; then
    echo "  ⚠ Python $PY_VER is older than the $PY_TARGET target (set VIDYA_PYTHON)"
    if [[ "${VIDYA_STRICT:-0}" == "1" ]]; then
        echo "  VIDYA_STRICT=1 — refusing to validate against the wrong Python"
        exit 1
    fi
fi
if selected blood && [[ "$HAS_BLOOD" == "true" && "$BLOOD_VER" != "$BLOOD_TARGET" ]]; then
    echo "  ⚠ Blood $BLOOD_VER is not the $BLOOD_TARGET target (scripts/blood_check.sh)"
    if [[ "${VIDYA_STRICT:-0}" == "1" ]]; then
        echo "  VIDYA_STRICT=1 — refusing to validate against the wrong Blood"
        exit 1
    fi
fi
echo ""

# run_lang <label> <topic-rel-file> <command...>
#   Streams the command's combined stdout+stderr live (so long-running
#   tests show progress) AND captures a copy via tee for the failure
#   dump. Combined capture matters: stdout-buffered programs that
#   abort lose their stdout under stderr-only capture.
run_lang() {
    local label="$1" rel="$2"; shift 2
    local logfile="/tmp/vidya_${$}_log"
    echo "  → $label"
    set +e
    LB "$@" 2>&1 | tee "$logfile"
    local rc=${PIPESTATUS[0]:-99}
    set -e
    if [[ "$rc" = "0" ]]; then
        echo "  ✓ $label"
        PASS=$((PASS + 1))
    else
        echo "  ✗ $label (exit=$rc)"
        ERRORS+=("$rel (exit=$rc)")
        FAIL=$((FAIL + 1))
        # On GitHub, also put the end of the output on the run's own page as
        # an annotation. The full log needs a sign-in; annotations do not.
        if [[ "${GITHUB_ACTIONS:-}" == "true" ]]; then
            local tail_text
            tail_text="$(tail -n 15 "$logfile" | tr -d '\r')"
            # Never empty: a crash can be silent, and GitHub shows nothing for
            # an annotation without a message.
            tail_text="${tail_text:-(no output)}"
            tail_text="${tail_text//'%'/%25}"
            echo "::error title=$rel (exit=$rc)::${tail_text//$'\n'/%0A}"
        fi
    fi
    rm -f "$logfile"
}

# Since 3.0.0 a topic is content/<group>/<topic>/, inside a group that has
# a group.toml: the same rule as the loader's scan_content. $topic is the
# topic id, "<group>/<topic>".
for topic_dir in "$CONTENT_DIR"/*/*/; do
    topic_dir=${topic_dir%/}
    [[ -f "$topic_dir/concept.toml" ]] || continue
    [[ -f "$(dirname "$topic_dir")/group.toml" ]] || continue
    topic=${topic_dir#"$CONTENT_DIR"/}

    echo "--- $topic ---"

    # Rust
    if has_example rust "$topic_dir/rust.rs"; then
        bin=/tmp/vidya_test_$$
        # Two passes. The plain build runs main(); the --test build is ADDITIVE
        # and only runs for files that actually carry test blocks. Without it,
        # everything behind #[cfg(test)] is never compiled at all: a deliberate
        # type error plus a false assertion inside `mod tests` still exits 0 and
        # prints "All testing examples passed". --test catches it as E0308.
        # It must be additive, not a replacement — --test discards main().
        run_lang "Rust" "$topic/rust.rs" bash -c "rustc --edition 2024 '$topic_dir/rust.rs' -o $bin && $bin && if grep -qE '#\[test\]|#\[cfg\(test\)\]' '$topic_dir/rust.rs'; then rustc --edition 2024 --test '$topic_dir/rust.rs' -o ${bin}_t && ${bin}_t --test-threads=1; fi"
        rm -f "$bin"
    fi

    # Python
    if has_example python "$topic_dir/python.py"; then
        # -X warn_default_encoding + EncodingWarning as an error: an open()
        # with no explicit encoding= is a portability bug the corpus's own
        # concept.toml warns about, and it is invisible to a plain run.
        run_lang "Python" "$topic/python.py" env PYTHONUNBUFFERED=1 "$PY_CMD" -X warn_default_encoding -W error::EncodingWarning "$topic_dir/python.py"
    fi

    # C
    if has_example c "$topic_dir/c.c"; then
        bin=/tmp/vidya_test_$$
        # -fno-stack-protector? No — keep -Wall -Werror semantics. Pipe through tee
        # gives us the captured output even when assert→abort drops buffered stdout.
        run_lang "C" "$topic/c.c" bash -c "gcc -std=$C_STD -Wall -Werror '$topic_dir/c.c' -o $bin -lm -lpthread && $bin"
        rm -f "$bin"
    fi

    # Go
    if has_example go "$topic_dir/go.go"; then
        # `go run` alone accepts code gofmt would reformat and that vet flags.
        # Seven files shipped a redundant-newline Println straight past the gate.
        run_lang "Go" "$topic/go.go" bash -c "gofmt -l '$topic_dir/go.go' | grep -q . && { echo 'gofmt: file is not formatted'; exit 1; }; go vet '$topic_dir/go.go' && go run '$topic_dir/go.go'"
    fi

    # TypeScript
    if has_example typescript "$topic_dir/typescript.ts"; then
        if [[ "$HAS_TSC" == "true" ]]; then
            run_lang "TypeScript" "$topic/typescript.ts" bash -c "$TSC_CMD --noEmit --strict --module nodenext --moduleResolution nodenext --target es2025 --lib es2025 --typeRoots '$TSC_TYPEROOTS' --types node --skipLibCheck '$topic_dir/typescript.ts' && npx tsx '$topic_dir/typescript.ts'"
        else
            echo "  ⊘ TypeScript (skipped — tsc or @types/node not installed)"
            SKIP=$((SKIP + 1))
        fi
    fi

    # Shell
    if has_example shell "$topic_dir/shell.sh"; then
        run_lang "Shell" "$topic/shell.sh" bash "$topic_dir/shell.sh"
    fi

    # OpenQASM
    if has_example openqasm "$topic_dir/openqasm.qasm"; then
        if [[ "$QASM_VALIDATOR" == "qiskit" ]]; then
            run_lang "OpenQASM" "$topic/openqasm.qasm" \
                $QASM_PYTHON scripts/qasm_check.py "$topic_dir/openqasm.qasm"
        else
            echo "  ⊘ OpenQASM (skipped — needs qiskit, qiskit-qasm3-import and qiskit-aer)"
            SKIP=$((SKIP + 1))
        fi
    fi

    # Zig
    if has_example zig "$topic_dir/zig.zig"; then
        if [[ "$HAS_ZIG" == "true" ]]; then
            bin=/tmp/vidya_test_$$
            run_lang "Zig" "$topic/zig.zig" bash -c "zig build-exe '$topic_dir/zig.zig' -femit-bin=$bin && $bin"
            rm -f "$bin"
        else
            echo "  ⊘ Zig (skipped — zig not installed)"
            SKIP=$((SKIP + 1))
        fi
    fi

    # x86_64 Assembly
    if has_example asm_x86_64 "$topic_dir/asm_x86_64.s"; then
        bin=/tmp/vidya_test_$$
        obj=/tmp/vidya_test_$$.o
        run_lang "x86_64 Assembly" "$topic/asm_x86_64.s" \
            bash -c "as --64 '$topic_dir/asm_x86_64.s' -o $obj && ld $obj -o $bin && $bin"
        rm -f "$bin" "$obj"
    fi

    # AArch64 Assembly
    if has_example asm_aarch64 "$topic_dir/asm_aarch64.s"; then
        if [[ "$HAS_AARCH64_AS" == "true" && "$HAS_QEMU_AA64" == "true" ]]; then
            bin=/tmp/vidya_test_$$
            obj=/tmp/vidya_test_$$.o
            run_lang "AArch64 Assembly" "$topic/asm_aarch64.s" \
                bash -c "aarch64-linux-gnu-as '$topic_dir/asm_aarch64.s' -o $obj && aarch64-linux-gnu-ld $obj -o $bin && $QEMU_AA64 $bin"
            rm -f "$bin" "$obj"
        else
            echo "  ⊘ AArch64 Assembly (skipped — cross-tools not installed)"
            SKIP=$((SKIP + 1))
        fi
    fi

    # Cyrius
    if has_example cyrius "$topic_dir/cyrius.cyr"; then
        if [[ "$HAS_CYRIUS" == "true" ]]; then
            # A `duplicate fn` shadow is not cosmetic: gpu_memory_pooling
            # shadowed the stdlib `alloc` and segfaulted as soon as any stdlib
            # allocation was added. Fail on it rather than printing it.
            run_lang "Cyrius" "$topic/cyrius.cyr" bash -c "out=\$(cyrius run '$topic_dir/cyrius.cyr' 2>&1); rc=\$?; printf '%s\\n' \"\$out\"; if [ \$rc -ne 0 ]; then exit \$rc; fi; if printf '%s' \"\$out\" | grep -q 'duplicate fn'; then echo 'FAIL: duplicate fn shadow (see warning above)'; exit 1; fi; exit 0"
        else
            echo "  ⊘ Cyrius (skipped — cyrius not installed)"
            SKIP=$((SKIP + 1))
        fi
    fi

    # Blood: check + lint + test + run, all in scripts/blood_check.sh, because
    # `blood run` alone passes a file whose unreached code does not type-check.
    if has_example blood "$topic_dir/blood.blood"; then
        if [[ "$HAS_BLOOD" == "true" ]]; then
            run_lang "Blood" "$topic/blood.blood" bash scripts/blood_check.sh "$topic_dir/blood.blood"
        else
            echo "  ⊘ Blood (skipped — needs blood and clang)"
            SKIP=$((SKIP + 1))
        fi
    fi

    echo ""
done

echo "=== Results ==="
echo "  Passed:  $PASS"
echo "  Failed:  $FAIL"
echo "  Skipped: $SKIP"

if [[ $FAIL -gt 0 ]]; then
    echo ""
    echo "Failures:"
    for err in "${ERRORS[@]}"; do
        echo "  - $err"
    done
    exit 1
fi

# Asked for by name, a language must have had something to check: no examples
# means a wrong directory, and a green run of nothing.
if [[ "$ONLY" == "true" ]]; then
    for lang in "${LANGS[@]}"; do
        if [[ -z "${SEEN[$lang]:-}" ]]; then
            echo ""
            echo "no $lang examples found in $CONTENT_DIR"
            exit 1
        fi
    done
fi

# A skip is a silently-unvalidated example. Locally that is fine (not every
# dev has zig + an aarch64 cross-toolchain + qiskit); in CI, where the full
# set IS installed, a skip means a probe broke and the gate is reporting green
# on work it never did. VIDYA_STRICT=1 turns that into a failure.
if [[ "${VIDYA_STRICT:-0}" == "1" && $SKIP -gt 0 ]]; then
    echo ""
    echo "VIDYA_STRICT=1 and $SKIP example(s) were skipped — a toolchain probe"
    echo "failed, so the gate did not validate everything it reports on."
    exit 1
fi

echo ""
echo "All available examples validated successfully."
