# Issues — Mobo Base Plate

## [OPEN] Issue 1: Mini ITX standoff positions incorrect

The 4 Mini ITX mounting holes do not have equal insets from board edges. The current implementation assumes symmetric `mobo_mount_inset = 6.35` for all 4 corners. Actual Mini ITX spec uses different x and y insets per hole — they do not form a simple rectangle with uniform margins.

**Needed:** Exact x,y coordinates for all 4 mounting holes, relative to the board origin (e.g., bottom-left corner with I/O shield at top). Source: Mini ITX specification or a verified board CAD model.

**File:** `nas-case/base-plate.scad`, `mobo_standoffs()` and `mobo_standoff_insert_holes()` modules.

---

## [FIXED] Issue 2: Standoffs missing heat-set insert holes

Added `mobo_standoff_insert_holes()` with 4mm diameter through-holes in commit `8b6f61f`. But positions depend on Issue 1 resolution.

---

## [FIXED] Issue 3: Fan cutout on wrong axis

The 120×120mm opening was implemented as a horizontal cutout through the base plate intended for fan mounting. The fan is on the front panel (vertical), not in the base plate. Renamed to `layer_pass_through()` as an airflow pass-through in commit `8b6f61f`.

---

## [FIXED] Issue 4: Fan mounting holes unnecessary

Removed `fan_mounting_holes()` entirely in commit `8b6f61f`.

---

## [FIXED] Issue 5: Too many random screw holes

Removed `front_edge_holes()`, `rear_edge_holes()`, `bottom_anchor_holes()` in commit `8b6f61f`. Only `left_edge_holes()` and `right_edge_holes()` remain (3x per side at y=30, mid, depth-30). Horizontal join holes to be added later per user instruction.
