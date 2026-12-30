#!/usr/bin/env python3
"""Compare C, Rust, Zig, Go, Blood and Cyrius: the section "Cyrius beside other languages" in BENCHMARKS.md.

    scripts/compare_languages.py speed  [--rounds 11] [--core 2]   the four programs in tests/languages/
    scripts/compare_languages.py topics [--limit N]   [--core 2]   size, build, memory and start of the
                                                                   content examples that exist in Blood
    --before <another checkout of vidya>: time its Cyrius code, built with its pin, in the same rounds

Give it a quiet machine and a fast core: on a busy one the sieve took up to three times as long. It says so when other
programs are running. `blood` must be on PATH, at the version scripts/blood_check.sh names. Run no other cyrius command
in this tree meanwhile (CLAUDE.md, Aggregate scripts).
"""
import argparse, collections, glob, os, re, shutil, statistics as st, subprocess, sys, tempfile, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = {"C": "c.c", "Rust": "rust.rs", "Zig": "zig.zig", "Go": "go.go", "Blood": "blood.blood", "Cyrius": "cyrius.cyr"}
BEFORE = "Before"


ROOTS = {"Cyrius": ROOT}  # and BEFORE, with --before


def run(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, stdin=subprocess.DEVNULL, **kw)


def running():
    """Programs that want a CPU at this moment, this one included."""
    return int(re.search(r"procs_running (\d+)", open("/proc/stat", encoding="utf-8").read())[1])


def build(lang, src, exe, tmp, pin):
    """Build src into exe and return the seconds it took. Zig, Go and Blood start with only their standard library cached."""
    env, cwd, junk = dict(os.environ), ROOT, []
    if lang == "C":
        cmd = ["gcc", "-std=c23", "-O2", src, "-o", exe, "-lm", "-lpthread"]
    elif lang == "Rust":
        cmd = ["rustc", "--edition", "2024", "-C", "opt-level=3", src, "-o", exe]
    elif lang == "Zig":  # without -mcpu it compiles for this machine's CPU alone
        env["ZIG_GLOBAL_CACHE_DIR"] = env["ZIG_LOCAL_CACHE_DIR"] = f"{tmp}/zig"
        cmd = ["zig", "build-exe", src, "-OReleaseFast", "-mcpu=baseline", f"-femit-bin={exe}"]
    elif lang == "Go":
        env["GOCACHE"] = f"{tmp}/go"
        cmd = ["go", "build", "-o", exe, src]
    elif lang in ("Cyrius", BEFORE):
        env["CYRIUS_DCE"] = "1"
        cwd = ROOTS[lang]
        cmd = ["cyrius", "build", os.path.relpath(src, cwd), exe]
    else:
        box = tempfile.mkdtemp(dir=tmp)
        cwd = f"{box}/package"  # Blood refuses a cache inside the package
        os.mkdir(cwd)
        text = open(src, encoding="utf-8").read()
        ffi = re.search(r"^// @ffi((?: [A-Za-z0-9_]+)+)$", text, re.M)
        names = ", ".join(f'"{s}"' for s in ffi[1].split()) if ffi else ""
        shutil.copy(src, f"{cwd}/a.blood")
        with open(f"{cwd}/package.blood", "w", encoding="utf-8") as f:
            f.write('Package { name: "compare"' + (f", ffi: Ffi {{ symbols: [{names}] }}" if names else "") + " }\n")
        env["BLOOD_CACHE_DIR"] = f"{box}/cache"
        if os.path.isdir(f"{tmp}/std"):
            shutil.copytree(f"{tmp}/std", env["BLOOD_CACHE_DIR"], symlinks=True)
        entry = re.search(r"^namespace ([\w.]+)", text, re.M)[1]
        cmd = ["blood", "--frozen", "--db", f"{box}/db", "build", f"{entry}.main", "-o", exe]
        junk = [box]
    start = time.perf_counter()
    p = run(pin + cmd, cwd=cwd, env=env)
    took = time.perf_counter() - start
    if p.returncode or not os.path.exists(exe):
        sys.exit(f"{lang} did not build {src}:\n{p.stdout}{p.stderr}")
    if lang == "Blood" and not os.path.isdir(f"{tmp}/std"):
        shutil.copytree(f"{box}/cache", f"{tmp}/std", symlinks=True)
    for d in junk:  # about 80 MB for each program
        shutil.rmtree(d)
    return took


def launch(tmp, exe, pin):
    ms, kb, status = run(pin + [f"{tmp}/launch", exe], cwd=ROOT).stdout.split()
    if status != "0":
        sys.exit(f"{exe} failed, wait status {status}")
    return float(ms), int(kb)


def table(head, rows):
    print("| " + " | ".join(head) + " |\n|---|" + "--:|" * (len(head) - 1))
    for r in rows:
        print("| " + " | ".join(r) + " |")


def speed(langs, tmp, pin, rounds):
    names, exes = ["sieve", "collatz", "fib", "matmul"], {}
    for n in names:
        for l in langs:
            exes[n, l] = f"{tmp}/{l}_{n}"
            build(l, f"{ROOTS.get(l, ROOT)}/tests/languages/{n}/{FILES[l]}", exes[n, l], tmp, pin)
        ran = [run([exes[n, l]]) for l in langs]
        said = {(p.stdout or p.stderr).strip() for p in ran}  # Zig's print writes to stderr
        if len(said) != 1:
            sys.exit(f"{n}: the languages disagree: {said}")
    times, order = collections.defaultdict(list), list(exes)
    for r in range(rounds):  # forwards, then backwards, so that a drift hits every program alike
        for k in order if r % 2 == 0 else reversed(order):
            times[k].append(launch(tmp, exes[k], pin)[0])
    table(["Program, ms", *langs], [[n, *(f"{st.median(times[n, l]):.1f}" for l in langs)] for n in names])


def topics(langs, tmp, pin, limit):
    dirs = sorted(os.path.dirname(p) for p in glob.glob(f"{ROOT}/content/*/*/blood.blood"))[:limit]
    got = collections.defaultdict(list)
    for d in dirs:
        for l in langs:
            exe = f"{tmp}/x"
            src = f"{ROOTS.get(l, ROOT)}/{os.path.relpath(d, ROOT)}/{FILES[l]}"
            got["Build time, s", l].append(build(l, src, exe, tmp, pin))
            runs = [launch(tmp, exe, pin) for _ in range(5)]
            got["Start to finish, ms", l].append(min(r[0] for r in runs))
            got["Peak memory, MB", l].append(max(r[1] for r in runs) / 1024)
            run(["strip", "-s", "-o", f"{exe}.s", exe])  # writes nothing where there is no section table (Cyrius)
            sizes = [os.path.getsize(f) for f in (exe, f"{exe}.s") if os.path.exists(f)]
            got["Program size, KB", l].append(min(sizes) / 1024)
            for f in (exe, f"{exe}.s"):
                if os.path.exists(f):
                    os.remove(f)
    rows = ["Program size, KB", "Build time, s", "Peak memory, MB", "Start to finish, ms"]
    print(f"Medians over {len(dirs)} topics")
    table(["", *langs], [[r, *(f"{st.median(got[r, l]):.{1 if 'KB' in r or 'MB' in r else 2}f}" for l in langs)] for r in rows])


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("what", choices=["speed", "topics"])
    a.add_argument("--rounds", type=int, default=11)
    a.add_argument("--limit", type=int, default=None)
    a.add_argument("--core", default="2")
    a.add_argument("--before", default=None, help="another checkout of vidya")
    a = a.parse_args()
    if a.before:
        ROOTS[BEFORE], FILES[BEFORE] = os.path.abspath(a.before), FILES["Cyrius"]
    want = re.search(r'^BLOOD_TARGET="(.*)"$', open(f"{ROOT}/scripts/blood_check.sh", encoding="utf-8").read(), re.M)[1]
    if not shutil.which("blood") or want not in run(["blood", "--version"]).stdout:
        sys.exit(f"blood {want} is not on PATH")
    pin, before = ["taskset", "-c", a.core], running()
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["gcc", "-O2", "-static", f"{ROOT}/tests/languages/launch.c", "-o", f"{tmp}/launch"], check=True)
        for lang in ("Zig", "Go", "Blood"):  # fills the library caches
            build(lang, f"{ROOT}/tests/languages/fib/{FILES[lang]}", f"{tmp}/warm", tmp, pin)
        speed(list(FILES), tmp, pin, a.rounds) if a.what == "speed" else topics(list(FILES), tmp, pin, a.limit)
    if max(before, running()) > 2:
        print(f"\n⚠ other programs were running ({max(before, running())}): do not record these figures", file=sys.stderr)


main()
