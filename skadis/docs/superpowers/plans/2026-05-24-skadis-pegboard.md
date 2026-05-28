# Skadis Pegboard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Single OpenSCAD file producing a parametric Skadis-style pegboard at any size.

**Architecture:** One flat board with staggered oval slots and 4 countersunk corner mounting holes. Slots are cut in 2D then extruded; mounting holes are subtracted in 3D for the countersink profile.

**Tech Stack:** OpenSCAD only, no external libraries.

---

### Task 1: Create `skadis.scad`

**Files:**
- Create: `skadis.scad`

- [ ] **Step 1: Write full module with all parameters and geometry**

```openscad
// skadis.scad — Parametric IKEA Skadis-style pegboard

width = 560;
height = 560;
thickness = 5;
corner_r = 9;

slot_w = 5;
slot_h = 15;
slot_r = 2.5;

grid = 40;
margin = 20;

mount_offset = 15;
mount_d = 5;
cs_height = 2;
cs_angle = 90;

fn = 20;

module skadis_pegboard() {
    difference() {
        linear_extrude(thickness, center = true)
            difference() {
                offset(r = corner_r)
                    square([width - 2 * corner_r, height - 2 * corner_r], center = true);
                slot_grid();
            }
        mounting_holes();
    }
}

module slot_profile() {
    hull() {
        circle(r = slot_r, $fn = fn);
        translate([0, slot_h - 2 * slot_r])
            circle(r = slot_r, $fn = fn);
    }
}

module slot_grid() {
    for (row = [0:ceil(height / grid)]) {
        y = -height / 2 + margin + row * grid;
        if (y + slot_h / 2 < height / 2 - margin && y - slot_h / 2 > -height / 2 + margin) {
            x_offset = (row % 2 == 0) ? 0 : grid / 2;
            for (col = [0:ceil(width / grid)]) {
                x = -width / 2 + margin + x_offset + col * grid;
                if (x + slot_w / 2 < width / 2 - margin && x - slot_w / 2 > -width / 2 + margin) {
                    translate([x, y - slot_h / 2 + slot_r])
                        slot_profile();
                }
            }
        }
    }
}

module countersunk_hole() {
    cs_d = mount_d + 2 * cs_height * tan(cs_angle / 2);
    union() {
        cylinder(h = thickness + 0.1, d = mount_d, center = true, $fn = fn);
        translate([0, 0, thickness / 2 - cs_height])
            cylinder(h = cs_height + 0.1, d1 = mount_d, d2 = cs_d, $fn = fn);
    }
}

module mounting_holes() {
    for (x = [-width / 2 + mount_offset, width / 2 - mount_offset]) {
        for (y = [-height / 2 + mount_offset, height / 2 - mount_offset]) {
            translate([x, y, 0])
                countersunk_hole();
        }
    }
}

skadis_pegboard();
```

- [ ] **Step 2: Verify rendering in OpenSCAD**

Run: `openscad skadis.scad -o skadis.stl 2>&1`
Expected: No errors, STL file generated. Open visually to confirm slots, mounting holes, and rounded corners appear correct.
