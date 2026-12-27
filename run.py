"""Run all tests: python run.py  (needs Python 3 and Icarus Verilog)."""
import csv, os, shutil, subprocess, sys

os.chdir(os.path.dirname(os.path.abspath(__file__)))

def tool(name):
    path = shutil.which(name)
    fallback = rf"C:\iverilog\bin\{name}.exe"
    if not path and os.path.exists(fallback):
        path = fallback
    return path or sys.exit(f"{name} not found: install Icarus Verilog")

def run(cmd):
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode:
        sys.exit(p.stdout + p.stderr)
    return p.stdout.strip()

run([tool("iverilog"), "-Wall", "-o", "sim.vvp", "rtl/controller.v", "tb/tb_controller.v"])
vvp = tool("vvp")
results = []

def test(tid, case, args, log, expected, must_have):
    out = run([vvp, "sim.vvp"] + args)
    with open(f"evidence/{log}", "w") as f:
        f.write(out + "\n")
    lines = out.splitlines()
    ok = all(m in lines for m in must_have)
    seen = "; ".join(l for l in lines if l.startswith(("SUMMARY", "REJECT", "SYN-", "TIMING_")))
    results.append([tid, case, expected, seen, "PASS" if ok else "FAIL", f"evidence/{log}"])

test("T01", "Normal input", ["+VCD"], "normal.log", "16 rows, 0 fails, 0 rejected, timing correct",
     ["SUMMARY rows=16 fails=0 rejected=0", "TIMING_SUMMARY fails=0"])
test("T02", "Missing or empty input", ["+FILE=tests/synthetic-missing.csv"], "missing.log",
     "Row rejected, not simulated", ["SUMMARY rows=0 fails=0 rejected=1"])
test("T03", "Constraint violation", ["+FILE=tests/synthetic-invalid.csv"], "invalid.log",
     "Row with value 2 rejected", ["SUMMARY rows=0 fails=0 rejected=1"])
test("T04", "Wrong expected value", ["+FILE=tests/synthetic-wrong-expected.csv"], "wrong-expected.log",
     "Testbench reports 1 mismatch", ["SUMMARY rows=1 fails=1 rejected=0"])
os.remove("sim.vvp")

with open("output/validation-results.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["test_id", "test_case", "expected", "observed", "pass_fail", "evidence"])
    w.writerows(results)
for r in results:
    print(r[0], r[4], "-", r[1])
sys.exit(any(r[4] == "FAIL" for r in results))
