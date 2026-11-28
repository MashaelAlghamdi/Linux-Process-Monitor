#!/usr/bin/env python3
"""Draws docs/results/refresh_time.csv as a line graph (Task 1).
Usage: python3 scripts/plot_refresh_time.py
Needs matplotlib (sudo apt install python3-matplotlib)."""
import csv
import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
src = os.path.join(root, "docs", "results", "refresh_time.csv")
dst = os.path.join(root, "docs", "results", "refresh_time.png")

with open(src) as f:
    rows = list(csv.DictReader(f))
x = [int(r["extra_processes"]) for r in rows]
y = [float(r["avg_ms"]) for r in rows]
total = [int(r["total_processes"]) for r in rows]

fig, ax = plt.subplots(figsize=(6.4, 4))
ax.plot(x, y, marker="o", color="#2a6fdb", linewidth=2)
for xi, yi, ti in zip(x, y, total):
    ax.annotate(f"{yi:.1f} ms\n({ti} total)", (xi, yi), textcoords="offset points",
                xytext=(0, 8), ha="center", fontsize=8)
ax.set_xlabel("Extra processes started (sleep 300)")
ax.set_ylabel("Time for one refresh (ms)")
ax.set_title("procmon refresh time vs number of processes")
ax.set_xticks(x)
ax.set_ylim(0, max(y) * 1.3)
ax.grid(True, alpha=0.3)
fig.tight_layout()
fig.savefig(dst, dpi=150)
print("saved", dst)
