#!/usr/bin/env python3
"""Build/run the verifier-only UART tick-phase sweep. Does not modify RTL."""
from pathlib import Path
import hashlib
import os
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent
RTL = HERE.parent / "isolated" / "rtl" / "xianli32_uart16550.sv"
TB = HERE / "uart_timing_sweep_tb.sv"
BUILD = HERE / "build"
OBJ = BUILD / "obj_uart_timing_audit"
EXE = OBJ / "Vuart_timing_sweep_tb.exe"
VERILATOR = r"C:\msys64\ucrt64\bin\verilator_bin.exe"


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def env():
    e = os.environ.copy()
    e["VERILATOR_ROOT"] = r"C:\msys64\ucrt64\share\verilator"
    e["CXX"] = r"C:\Strawberry\c\bin\g++.exe"
    e["PYTHON3"] = sys.executable
    # Verilator's include-combining helper invokes python3 through PATH.
    # Prefer the installed interpreter directory over the Windows Store alias.
    e["PATH"] = r"C:\Strawberry\c\bin;C:\msys64\ucrt64\bin;C:\Python315;" + e.get("PATH", "")
    return e


def build():
    BUILD.mkdir(exist_ok=True)
    cmd = [VERILATOR, "--binary", "--timing", "-Wno-fatal", "-Wno-DECLFILENAME",
           "-Wno-UNUSED", "--top-module", "uart_timing_sweep_tb", "--Mdir", str(OBJ),
           "--build-jobs", "2", str(RTL), str(TB)]
    t0 = time.time()
    with open(BUILD / "compile.log", "wb") as f:
        rc = subprocess.run(cmd, env=env(), stdout=f, stderr=subprocess.STDOUT).returncode
    print("BUILD rc=%d seconds=%.2f exe=%s tb_sha=%s rtl_sha=%s" %
          (rc, time.time() - t0, EXE.exists(), sha(TB), sha(RTL)))
    if rc or not EXE.exists():
        print((BUILD / "compile.log").read_text(errors="replace")[-6000:])
        raise SystemExit(rc or 2)


def run(mode, extra=None, label=None):
    out = BUILD / ("raw_%s.log" % (label or mode))
    cmd = [str(EXE), "+MODE=" + mode] + (extra or [])
    t0 = time.time()
    with open(out, "wb") as f:
        rc = subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT).returncode
    print("RUN mode=%s label=%s rc=%d seconds=%.2f bytes=%d log=%s" %
          (mode, label or mode, rc, time.time() - t0, out.stat().st_size, out.name))
    tail = out.read_text(errors="replace").splitlines()[-8:]
    print("\n".join(tail))
    if rc:
        raise SystemExit(rc)


if __name__ == "__main__":
    action = sys.argv[1]
    if action == "build":
        build()
    elif action == "small":
        run("small", ["+MAXD=64"])
    elif action == "large":
        run("large")
    elif action == "dense96":
        run("small", ["+MAXD=96"], label="dense96")
    else:
        raise SystemExit("usage: build|small|large")
