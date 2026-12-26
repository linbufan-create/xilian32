#!/usr/bin/env python3
"""Reduce raw UART TX pin transitions to clock widths and bounded phase claims."""
from pathlib import Path
from collections import defaultdict
import json
import sys

HERE = Path(__file__).resolve().parent
BUILD = HERE / "build"
# 0x55 LSB-first on the wire, start=0, stop=1. Each boundary is observable.
WIRE_LEVELS = [0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1]
NS_PER_CLOCK = 10


def parse_raw(path):
    edges = defaultdict(list)
    ends = {}
    bad = []
    for line in path.read_text(errors="replace").splitlines():
        p = line.strip().split(",")
        if p[0] == "EDGE":
            trial, d, ph = map(int, p[1:4])
            ns, tick, val = map(int, p[4:7])
            edges[trial].append((ns, tick, val, d, ph))
        elif p[0] == "TRIAL_END":
            trial, d, ph = map(int, p[1:4])
            ends[trial] = (d, ph)
        elif p[0] in ("TIMEOUT", "EDGE_COUNT_BAD"):
            bad.append(line.strip())
    return edges, ends, bad


def widths_cycles(e):
    return [(b[0] - a[0]) // NS_PER_CLOCK for a, b in zip(e, e[1:])]


def sample_margins(e, d):
    """Ideal 16x receiver model: resync on each start fall, sample nominal centers."""
    period = 16 * (65536 if d == 0 else d)
    expected_bits = WIRE_LEVELS[:10]
    margins = []
    for frame, first_edge in enumerate((0, 10)):
        t0 = e[first_edge][0]
        frame_margins = []
        for k, expected in enumerate(expected_bits):
            t = t0 + (16 * k + 8) * (65536 if d == 0 else d) * NS_PER_CLOCK
            level = None
            for ns, _tick, val, _d, _ph in e:
                if ns <= t:
                    level = val
            if level != expected:
                raise AssertionError("ideal receiver sample mismatch d=%d frame=%d bit=%d" % (d, frame, k))
            margin_ns = min(abs(t - edge[0]) for edge in e)
            frame_margins.append(margin_ns // NS_PER_CLOCK)
        assert all(x > 0 for x in frame_margins), frame_margins
        margins.append(min(frame_margins))
    return margins


def summarize(path):
    edges, ends, bad = parse_raw(path)
    assert not bad, bad[:4]
    assert set(edges) == set(ends), (len(edges), len(ends))
    rows = []
    anomalies = []
    for trial in sorted(ends):
        d, ph = ends[trial]
        e = sorted(edges[trial])
        if len(e) != 20:
            anomalies.append([trial, d, ph, "edge_count", len(e)])
            continue
        vals = [x[2] for x in e]
        if vals != WIRE_LEVELS:
            anomalies.append([trial, d, ph, "levels", vals])
        w = widths_cycles(e)
        Deff = 65536 if d == 0 else d
        target = 16 * Deff
        margins = sample_margins(e, d)
        # widths: [start, D0..D7, stop-to-next-start, start2, D0..D7]
        rows.append(dict(trial=trial, d=d, phase=ph, widths=w,
                         start1=w[0], data1=w[1:9], stopgap=w[9],
                         start2=w[10], data2=w[11:19],
                         ideal_rx_margin1=margins[0], ideal_rx_margin2=margins[1],
                         first_fall_ns=e[0][0], last_rise_ns=e[-1][0],
                         launch_tick=e[0][1]))
        if any(x != target for x in w[1:9] + w[11:19]):
            anomalies.append([trial, d, ph, "data_width", w[1:9], w[11:19]])
        if not ((d == 1 and w[0] == 16) or (d != 1 and target - (Deff - 1) <= w[0] <= target)):
            anomalies.append([trial, d, ph, "start1_outside_range", w[0]])
        if w[9] != target + 1:
            anomalies.append([trial, d, ph, "stopgap_not_16D_plus_1", w[9]])
        expected_start2 = target if d == 1 else target - 1
        if w[10] != expected_start2:
            anomalies.append([trial, d, ph, "start2_outside_expected", w[10]])
        deficit = target - w[0]
        if margins[0] != 8 * Deff - deficit:
            anomalies.append([trial, d, ph, "ideal_rx_margin1", margins[0]])
        expected_margin2 = 8 if d == 1 else 8 * Deff - 1
        if margins[1] != expected_margin2:
            anomalies.append([trial, d, ph, "ideal_rx_margin2", margins[1]])
    return rows, anomalies


def report(path, label):
    rows, anomalies = summarize(path)
    by_d = defaultdict(list)
    for r in rows:
        by_d[r["d"]].append(r)
    print("INPUT %s rows=%d divisors=%d anomalies=%d" % (label, len(rows), len(by_d), len(anomalies)))
    if anomalies:
        print("ANOMALIES", anomalies[:8])
    out = {"label": label, "trials": len(rows), "anomalies": anomalies, "divisors": {}}
    for d in sorted(by_d):
        rr = by_d[d]
        D = 65536 if d == 0 else d
        nominal = 16 * D
        s1 = [r["start1"] for r in rr]
        s2 = [r["start2"] for r in rr]
        gaps = [r["stopgap"] for r in rr]
        row = dict(n=len(rr), D_eff=D, nominal16D=nominal,
                   start1_min=min(s1), start1_max=max(s1),
                   deficits=sorted(set(nominal - x for x in s1)),
                   worst_ideal_rx_margin1=min(r["ideal_rx_margin1"] for r in rr),
                   worst_ideal_rx_margin2=min(r["ideal_rx_margin2"] for r in rr),
                   stopgap_min=min(gaps), stopgap_max=max(gaps),
                   start2_min=min(s2), start2_max=max(s2),
                   gap_minus_nominal=sorted(set(x - nominal for x in gaps)),
                   start2_minus_nominal=sorted(set(x - nominal for x in s2)))
        out["divisors"][d] = row
        if len(rr) <= 20 or d in (0, 12, 65, 96, 127, 128, 255, 256, 1000, 4095, 4096, 65535):
            print("D=%-5d n=%-3d start1=[%d,%d] deficit=%s gap-nominal=%s start2-nominal=%s ideal-rx-margin=[%d,%d] clocks"
                  % (d, len(rr), min(s1), max(s1), row["deficits"],
                     row["gap_minus_nominal"], row["start2_minus_nominal"],
                     row["worst_ideal_rx_margin1"], row["worst_ideal_rx_margin2"]))
    return out


if __name__ == "__main__":
    reports = []
    for arg in sys.argv[1:]:
        p = BUILD / ("raw_%s.log" % arg)
        reports.append(report(p, arg))
    (BUILD / "analysis.json").write_text(json.dumps(reports, indent=1), encoding="utf-8")
    if any(r["anomalies"] for r in reports):
        print("ANALYSIS_RESULT FAIL")
        sys.exit(1)
    print("ANALYSIS_RESULT PASS rows=%d" % sum(r["trials"] for r in reports))
