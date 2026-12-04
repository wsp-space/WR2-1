"""Set Drill/Place file origin and grid origin to the centre of the
Edge.Cuts circle of a single-board .kicad_pcb (used before STEP export).
Usage: python set_origin.py board.kicad_pcb"""
import re, sys

path = sys.argv[1]
raw = open(path, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in raw else "\n"
s = raw.replace("\r\n", "\n")

m = re.search(r'\(gr_circle\s*\(center ([-\d.]+) ([-\d.]+)\)(?:(?!\(gr_circle).)*?\(layer "Edge\.Cuts"\)', s, re.S)
if not m:
    sys.exit(f"[set_origin] Edge.Cuts circle not found: {path}")
cx, cy = m.group(1), m.group(2)

s = re.sub(r'\n\t\t\((?:aux_axis_origin|grid_origin) [-\d.]+ [-\d.]+\)', "", s)
s = s.replace("\n\t(setup", f"\n\t(setup\n\t\t(aux_axis_origin {cx} {cy})\n\t\t(grid_origin {cx} {cy})", 1)

open(path, "w", encoding="utf-8", newline="").write(s.replace("\n", nl))
print(f"[set_origin] {path}: origin -> ({cx}, {cy})")
