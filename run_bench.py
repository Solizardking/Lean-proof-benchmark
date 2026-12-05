#!/usr/bin/env python3
"""Lean Proof Benchmark (for code) — runner.

For every task in tasks.json, builds the task (stub) file and the reference
solution file (when present) with the pinned Lean v4.36.0 toolchain, audits
axioms via `#print axioms`, and times each build.

PASS for a file  =  compiles with no errors AND every listed theorem's axiom
set contains no `sorryAx` and is a subset of the allowed axioms
(propext, Classical.choice, Quot.sound).

Expected baseline behaviour (harness self-validation):
  * every task stub FAILs (it contains `sorry` -> sorryAx),
  * every shipped reference solution PASSes.

Usage:  python3 run_bench.py [--only SOL-01,ETH-02]
Writes: results.json, RESULTS.md
"""
import json
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
LEAN = Path.home() / ".elan/toolchains/leanprover--lean4---v4.36.0/bin/lean"
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}

AXIOM_RE = re.compile(r"^'(?P<name>[^']+)' depends on axioms: \[(?P<axs>[^\]]*)\]", re.M)
NOAXIOM_RE = re.compile(r"^'(?P<name>[^']+)' does not depend on any axioms", re.M)


def check_file(path: Path, theorems: list[str]) -> dict:
    """Compile `path` + appended `#print axioms` lines; return verdict dict."""
    src = path.read_text()
    probe = src + "\n" + "\n".join(f"#print axioms {t}" for t in theorems) + "\n"
    with tempfile.TemporaryDirectory() as td:
        probe_path = Path(td) / path.name
        probe_path.write_text(probe)
        t0 = time.perf_counter()
        proc = subprocess.run(
            [str(LEAN), str(probe_path)],
            capture_output=True, text=True, timeout=600,
        )
        elapsed = time.perf_counter() - t0
    out = proc.stdout + proc.stderr
    has_error = proc.returncode != 0 or ": error" in out or "error:" in out
    axioms: dict[str, list[str]] = {}
    for m in AXIOM_RE.finditer(out):
        axs = [a.strip() for a in m.group("axs").split(",") if a.strip()]
        axioms[m.group("name")] = axs
    for m in NOAXIOM_RE.finditer(out):
        axioms[m.group("name")] = []
    per_theorem = {}
    passed = not has_error
    for thm in theorems:
        axs = axioms.get(thm)
        if axs is None:
            per_theorem[thm] = {"axioms": None, "pass": False, "reason": "no axiom report (compile error?)"}
            passed = False
            continue
        bad = [a for a in axs if a == "sorryAx"]
        extra = [a for a in axs if a not in ALLOWED and a != "sorryAx"]
        ok = not bad and not extra
        reason = "ok"
        if bad:
            reason = "uses sorry (sorryAx)"
        elif extra:
            reason = f"disallowed axioms: {extra}"
        per_theorem[thm] = {"axioms": axs, "pass": ok, "reason": reason}
        passed = passed and ok
    if has_error and passed:
        passed = False
    return {
        "pass": passed,
        "compile_ok": not has_error,
        "seconds": round(elapsed, 2),
        "theorems": per_theorem,
    }


def main() -> int:
    only = None
    if "--only" in sys.argv:
        only = set(sys.argv[sys.argv.index("--only") + 1].split(","))
    meta = json.loads((ROOT / "tasks.json").read_text())
    results = []
    for task in meta["tasks"]:
        if only and task["id"] not in only:
            continue
        entry = {
            "id": task["id"],
            "chain": task["chain"],
            "tier": task["tier"],
            "property_class": task["property_class"],
            "theorems": task["theorems"],
        }
        stub = check_file(ROOT / "tasks" / f"{task['id']}.lean", task["theorems"])
        entry["stub"] = stub
        sol_path = ROOT / "solutions" / f"{task['id']}.lean"
        if sol_path.exists():
            entry["solution"] = check_file(sol_path, task["theorems"])
        else:
            entry["solution"] = None
        results.append(entry)
        s = "PASS" if entry["solution"] and entry["solution"]["pass"] else ("—" if entry["solution"] is None else "FAIL")
        print(f"{entry['id']} [{entry['chain']}/{entry['tier']}] stub={'PASS' if stub['pass'] else 'FAIL'} "
              f"({stub['seconds']}s)  solution={s}"
              + (f" ({entry['solution']['seconds']}s)" if entry["solution"] else ""))

    (ROOT / "results.json").write_text(json.dumps(
        {"toolchain": meta["toolchain"], "allowed_axioms": sorted(ALLOWED), "results": results},
        indent=2) + "\n")

    # RESULTS.md
    lines = [
        "# Lean Proof Benchmark — baseline results",
        "",
        f"Toolchain: Lean {meta['toolchain']} (pinned). Allowed axioms: "
        + ", ".join(sorted(ALLOWED)) + ". A file PASSes iff it compiles clean and every "
        "theorem's axiom set is sorry-free and within the allowed set.",
        "",
        "| Task | Chain | Tier | Property class | Stub | Solution | Stub time | Sol time |",
        "|---|---|---|---|---|---|---|---|",
    ]
    for e in results:
        sol = "— (none shipped)" if e["solution"] is None else ("PASS" if e["solution"]["pass"] else "FAIL")
        lines.append(
            f"| {e['id']} | {e['chain']} | {e['tier']} | {e['property_class']} | "
            f"{'PASS' if e['stub']['pass'] else 'FAIL'} | {sol} | {e['stub']['seconds']}s | "
            f"{(str(e['solution']['seconds']) + 's') if e['solution'] else '—'} |")
    solved = [e for e in results if e["solution"] and e["solution"]["pass"]]
    lines += ["", "## Summary", ""]
    for chain in ("solana", "ethereum"):
        sub = [e for e in results if e["chain"] == chain]
        ssub = [e for e in solved if e["chain"] == chain]
        lines.append(f"- {chain}: {len(ssub)}/{len(sub)} tasks have a passing reference solution.")
    for tier in ("T1", "T2", "T3"):
        sub = [e for e in results if e["tier"] == tier]
        ssub = [e for e in solved if e["tier"] == tier]
        lines.append(f"- {tier}: {len(ssub)}/{len(sub)} solved.")
    lines.append(f"- Total: {len(solved)}/{len(results)} tasks solved by the reference solutions; "
                 f"{sum(1 for e in results if not e['stub']['pass'])}/{len(results)} stubs correctly FAIL "
                 "(sorry present), which is the harness validating itself.")
    lines += ["", "## Per-theorem axiom audit (solutions)", ""]
    for e in results:
        if not e["solution"]:
            continue
        for thm, info in e["solution"]["theorems"].items():
            axs = ", ".join(info["axioms"]) if info["axioms"] else "(none)"
            lines.append(f"- `{e['id']}.{thm}`: axioms = [{axs}] — {'PASS' if info['pass'] else 'FAIL: ' + info['reason']}")
    lines.append("")
    (ROOT / "RESULTS.md").write_text("\n".join(lines))

    ok = all((e["solution"] is None or e["solution"]["pass"]) and not e["stub"]["pass"] for e in results)
    print("\nHarness self-check:", "OK — all solutions PASS, all stubs FAIL" if ok else "MISMATCH — inspect results.json")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
