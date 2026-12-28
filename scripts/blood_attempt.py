"""blood_attempt.py <group/topic> — check one Blood example and log the attempt.

Runs scripts/blood_check.sh on content/<group>/<topic>/blood.blood and appends
one JSON line to docs/development/blood-authoring/<blood version>.jsonl: the
stage that stopped it, the exact output, and the diff since the attempt before.
Use it for every compile while an example is being written, the first included,
or the log says more than happened. The README beside the log explains it.
"""
import datetime
import difflib
import json
import os
import re
import subprocess
import sys

CODE = re.compile(r"\] (?:rejected|unsupported) (\w+)|lint\[(\w+)\]|blood trap: (\w+)")


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def main(topic):
    src = f"content/{topic}/blood.blood"
    version = subprocess.run(["blood", "--version"], capture_output=True, text=True, check=True).stdout.strip()
    log = f"docs/development/blood-authoring/{version.split()[1]}.jsonl"
    # The last attempt's source, kept only to diff against (target/ is ignored).
    last_dir = os.environ.get("ATTEMPT_PREV", "target/blood-attempts")
    os.makedirs(last_dir, exist_ok=True)
    last = os.path.join(last_dir, topic.replace("/", "--") + ".blood")

    rows = [json.loads(line) for line in read(log).splitlines()] if os.path.exists(log) else []
    attempt = 1 + sum(r["topic"] == topic for r in rows)
    p = subprocess.run(["bash", "scripts/blood_check.sh", src], capture_output=True, text=True)
    out = (p.stdout + p.stderr).strip()
    failed = re.search(r"^blood (check|lint|test) failed", out, re.M)
    stage = "pass" if p.returncode == 0 else failed.group(1) if failed else "run"

    now, change = read(src), None
    if attempt > 1 and os.path.exists(last):
        diff = difflib.unified_diff(read(last).splitlines(True), now.splitlines(True), "before", "after", n=0)
        change = "".join(diff)
    with open(last, "w", encoding="utf-8") as f:
        f.write(now)

    row = {
        "topic": topic,
        "attempt": attempt,
        "blood": version,
        "at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "lines": now.count("\n"),
        "compiled": stage != "check",
        "stopped_at": stage,
        "codes": [next(filter(None, c)) for c in CODE.findall(out)],
        "output": "" if stage == "pass" else out,
        "change_since_last_attempt": change,
    }
    with open(log, "a", encoding="utf-8") as f:
        f.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{topic} attempt {attempt}: {stage}")
    if stage != "pass":
        print(out)
    return p.returncode


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: scripts/blood_attempt.py <group/topic>")
    sys.exit(main(sys.argv[1]))
