# Mobo Base Plate Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Parametric OpenSCAD model of the NAS case mobo base plate, split into two printable pieces (left: 195×195mm, right: 46.5×195mm) that join with M3 screws and alignment dowels.

**Architecture:** Single `.scad` file with parameters at top, module definitions in the middle, and render calls at the bottom. All dimensions are variables — nothing hardcoded. Plate lies in XY plane, extruded in Z (6mm thick). Countersinks from the top face (Z=6). The file renders both halves separated for STL export.

**Tech Stack:** OpenSCAD only, no external libraries.

---

### Task 1: Create `nas-case/base-plate.scad` — parameters and constants

**Files:**
- Create: `nas-case/base-plate.scad`

- [ ] **Step 1: Write the file with all parameters**

```openscad
// base-plate.scad — Parametric mobo base plate for 2-layer NAS case
// Full assembly: 241.5mm (W) × 195mm (D) × 6mm (H)
// Renders two pieces: left (195×195) and right (46.5×195)

// --- External constraints ---
bed_max = 210;

// --- Plate dimensions ---
plate_thickness = 6;
total_width = 241.5;
total_depth = 195;

// --- Wall thicknesses ---
left_wall = 6;
right_wall = 6;

// --- Internal zones (top-down, left-to-right) ---
pcie_gap = 19;
mobo_size = 170;
psu_width = 40.5;

// --- Zone X-offsets (cumulative from left edge) ---
x_zone0 = 0;                                      // left edge
x_zone1 = left_wall;                               // PCIe gap start
x_zone2 = x_zone1 + pcie_gap;                     // mobo start
x_zone3 = x_zone2 + mobo_size;                    // PSU start   (= 195)
x_zone4 = x_zone3 + psu_width;                    // right wall start (= 235.5)
assert(x_zone4 + right_wall == total_width);

// --- Print split: left piece (195×195), right piece (46.5×195) ---
split_x = x_zone3;                                // splits at mobo/PSU boundary
left_piece_w = split_x;                           // 195
right_piece_w = total_width - split_x;            // 46.5
assert(left_piece_w <= bed_max);
assert(right_piece_w <= bed_max);

// --- PSU pocket ---
psu_depth = 150;                                  // PSU length (front-to-back)
psu_pocket_depth = 5;                             // recess into 6mm plate, leaves 1mm floor
psu_pocket_y = total_depth - psu_depth;           // pocket starts this far from front

// --- Motherboard ---
mobo_standoff_h = 6.5;                            // standard Mini ITX standoff height
mobo_standoff_d = 6;                              // boss diameter for M3 insert
mobo_mount_inset = 6.35;                          // distance from mobo edge to mount hole center (Mini ITX spec)
mobo_x = x_zone2;                                 // 25 (mobo left edge X)
mobo_front_y = total_depth - mobo_size;           // 25 (mobo front edge Y)

// --- Fan cutout ---
fan_size = 120;
fan_offset_from_front = 25;
fan_hole_spacing = 105;                           // standard 120mm fan corner spacing
fan_cutout_x = (total_width - fan_size) / 2;
fan_cutout_y = fan_offset_from_front;

// --- Fasteners ---
m3_shaft_d = 3.2;                                 // clearance hole for M3
m3_head_d = 5.5;                                  // flathead countersink head diameter
m3_cs_depth = 2.5;                                // countersink depth
dowel_d = 3;                                      // alignment pin diameter
dowel_h = 8;                                      // alignment pin length (4mm into each piece)

// --- Render quality ---
$fn = 40;
_eps = 0.1;
```

- [ ] **Step 2: Verify syntax in OpenSCAD**

Run: `openscad nas-case/base-plate.scad --info 2>&1`
Expected: No syntax errors. The file should parse successfully (no geometry yet, so nothing visible).

---

### Task 2: Implement the solid plate module and piece separation

**Files:**
- Modify: `nas-case/base-plate.scad` (append)

- [ ] **Step 1: Add plate geometry modules**

```openscad
module full_plate() {
    cube([total_width, total_depth, plate_thickness]);
}

module left_piece() {
    intersection() {
        full_plate();
        translate([0, 0, -_eps])
            cube([left_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
    }
}

module right_piece() {
    intersection() {
        full_plate();
        translate([split_x - _eps, 0, -_eps])
            cube([right_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
    }
}
```

- [ ] **Step 2: Add render calls for visual check**

```openscad
// Render left piece (comment out to render right)
// left_piece();

// Render right piece (comment out to render left)
right_piece();
```

- [ ] **Step 3: Render and check dimensions**

Run: `openscad nas-case/base-plate.scad -o /tmp/plate-test.stl 2>&1`
Expected: No errors. Open STL and verify plate dimensions (right piece: 46.5×195×6mm). Swap comments to check left piece (195×195×6mm).

---

### Task 3: Implement PSU recess pocket

**Files:**
- Modify: `nas-case/base-plate.scad` (modify `right_piece` module)

- [ ] **Step 1: Add PSU pocket module and apply to right piece**

```openscad
module psu_pocket() {
    // 5mm deep recess in the 6mm plate for PSU to sink into
    // Pocket is against the right wall, centered front-to-back for the PSU body
    translate([split_x + _eps, psu_pocket_y, plate_thickness - psu_pocket_depth])
        cube([psu_width - _eps, psu_depth, psu_pocket_depth + _eps]);
}
```

- [ ] **Step 2: Update right_piece to include pocket**

Replace the `right_piece()` module:
```openscad
module right_piece() {
    difference() {
        intersection() {
            full_plate();
            translate([split_x - _eps, 0, -_eps])
                cube([right_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
        }
        psu_pocket();
    }
}
```

- [ ] **Step 3: Render and verify**

Run: `openscad nas-case/base-plate.scad -o /tmp/plate-psu.stl 2>&1`
Expected: Right piece renders with a 40.5×150mm rectangle pocket, 5mm deep, positioned at x=split_x against the right side, at y=total_depth-psu_depth (rear). Verify in OpenSCAD preview mode.

---

### Task 4: Implement Mini ITX standoffs

**Files:**
- Modify: `nas-case/base-plate.scad` (append new module, update `left_piece`)

- [ ] **Step 1: Add standoff module**

```openscad
module mobo_standoffs() {
    // Mini ITX: 4 holes at corners of 170×170mm square
    // Standoffs are cylinders printed integrally on top of the plate
    for (dx = [mobo_mount_inset, mobo_size - mobo_mount_inset]) {
        for (dy = [mobo_mount_inset, mobo_size - mobo_mount_inset]) {
            translate([mobo_x + dx, mobo_front_y + dy, plate_thickness])
                cylinder(h = mobo_standoff_h, d = mobo_standoff_d);
        }
    }
}
```

- [ ] **Step 2: Update left_piece to include standoffs**

```openscad
module left_piece() {
    difference() {
        union() {
            intersection() {
                full_plate();
                translate([0, 0, -_eps])
                    cube([left_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
            }
            // Standoffs only belong to left piece (they sit on the mobo tray)
            intersection() {
                mobo_standoffs();
                translate([0, 0, -_eps])
                    cube([left_piece_w + _eps, total_depth + _eps, plate_thickness + mobo_standoff_h + _eps]);
            }
        }
    }
}
```

Wait — standoffs don't conflict with the `difference()`. They should be added, not subtracted. Since the left_piece uses `difference()` only for the intersections with the full plate, standoffs need to be unioned. Let's restructure:

```openscad
module left_piece() {
    union() {
        intersection() {
            full_plate();
            translate([0, 0, -_eps])
                cube([left_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
        }
        // Standoffs only on the left piece (mobo tray)
        mobo_standoffs();
    }
}
```

- [ ] **Step 3: Render and verify standoff positions**

Run: `openscad nas-case/base-plate.scad -o /tmp/plate-standoffs.stl 2>&1`
Expected: Left piece shows 4 cylindrical bosses (6.5mm tall, 6mm diameter) at the Mini ITX corner positions. Verify in preview that they're on the mobo area (x=25 to x=195, y=25 to y=195).

---

### Task 5: Implement 120mm fan cutout

**Files:**
- Modify: `nas-case/base-plate.scad` (append module, update `left_piece` to subtract it)

- [ ] **Step 1: Add fan cutout module**

```openscad
module fan_cutout() {
    // 120×120mm square through-hole for 120mm fan airflow
    translate([fan_cutout_x, fan_cutout_y, -_eps])
        cube([fan_size, fan_size, plate_thickness + 2 * _eps]);
}
```

- [ ] **Step 2: Add M3 fan mounting holes**

```openscad
module fan_mounting_holes() {
    // 4x M3 clearance holes at standard 105mm spacing
    hole_x = fan_cutout_x + (fan_size - fan_hole_spacing) / 2;
    hole_y = fan_cutout_y + (fan_size - fan_hole_spacing) / 2;
    for (dx = [0, fan_hole_spacing]) {
        for (dy = [0, fan_hole_spacing]) {
            translate([hole_x + dx, hole_y + dy, -_eps])
                cylinder(h = plate_thickness + 2 * _eps, d = m3_shaft_d);
        }
    }
}
```

- [ ] **Step 3: Update left_piece to subtract fan cutout and mounting holes**

```openscad
module left_piece() {
    difference() {
        union() {
            intersection() {
                full_plate();
                translate([0, 0, -_eps])
                    cube([left_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
            }
            mobo_standoffs();
        }
        fan_cutout();
        fan_mounting_holes();
    }
}
```

- [ ] **Step 4: Render and verify fan cutout**

Run: `openscad nas-case/base-plate.scad -o /tmp/plate-fan.stl 2>&1`
Expected: Left piece renders with a circular fan opening at the front, 4 M3 mounting holes around it. The fan cutout should be entirely within the left piece (fan starts at x=(241.5-120)/2=60.75, ends at 180.75 — within left piece 0..195).

---

### Task 6: Implement M3 countersunk holes for wall mounting and bottom section

**Files:**
- Modify: `nas-case/base-plate.scad` (append modules, update both pieces)

- [ ] **Step 1: Add countersunk hole module**

```openscad
module countersunk_hole() {
    // M3 countersunk through-hole: shaft clearance + conical countersink from top face
    union() {
        cylinder(h = plate_thickness + 2 * _eps, d = m3_shaft_d, center = true);
        translate([0, 0, plate_thickness / 2 - m3_cs_depth])
            cylinder(h = m3_cs_depth + _eps, d1 = m3_shaft_d, d2 = m3_head_d);
    }
}
```

- [ ] **Step 2: Add edge mounting hole modules**

```openscad
module left_edge_holes() {
    // Holes along the left wall area for attaching left side wall
    // Spaced every 40mm along depth, inset 3mm from left edge
    for (y = [10:40:total_depth - 10]) {
        translate([left_wall / 2, y, 0])
            countersunk_hole();
    }
}

module right_edge_holes() {
    // Holes along the right wall area for attaching right side wall
    // Right wall is on the right piece, offset by split_x
    for (y = [10:40:total_depth - 10]) {
        translate([split_x + right_wall / 2, y, 0])
            countersunk_hole();
    }
}
```

- [ ] **Step 3: Add bottom section anchor holes and front/rear panel holes**

```openscad
module bottom_anchor_holes() {
    // Holes for attaching HDD cage / lower side walls from below
    // Distributed across the plate body
    for (x = [20:50:total_width - 20]) {
        for (y = [fan_cutout_y + fan_size + 10:50:total_depth - 15]) {
            translate([x, y, 0])
                countersunk_hole();
        }
    }
}

module front_edge_holes() {
    for (x = [10:40:total_width - 10]) {
        translate([x, 5, 0])
            countersunk_hole();
    }
}

module rear_edge_holes() {
    for (x = [10:40:total_width - 10]) {
        translate([x, total_depth - 5, 0])
            countersunk_hole();
    }
}
```

- [ ] **Step 4: Update left_piece to subtract its holes**

```openscad
module left_piece() {
    difference() {
        union() {
            intersection() {
                full_plate();
                translate([0, 0, -_eps])
                    cube([left_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
            }
            mobo_standoffs();
        }
        fan_cutout();
        fan_mounting_holes();
        left_edge_holes();
        front_edge_holes();
        rear_edge_holes();
        bottom_anchor_holes();
    }
}
```

- [ ] **Step 5: Update right_piece to subtract its holes**

```openscad
module right_piece() {
    difference() {
        intersection() {
            full_plate();
            translate([split_x - _eps, 0, -_eps])
                cube([right_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
        }
        psu_pocket();
        right_edge_holes();
        front_edge_holes();
        rear_edge_holes();
        bottom_anchor_holes();
    }
}
```

- [ ] **Step 6: Render and verify holes**

Run: `openscad nas-case/base-plate.scad -o /tmp/plate-holes.stl 2>&1`
Expected: Both pieces render with countersunk holes visible on the top face. Left piece: fan cutout + standoffs + holes. Right piece: PSU pocket + holes. Check both in preview.

---

### Task 7: Implement seam join (alignment dowels and M3 screws)

**Files:**
- Modify: `nas-case/base-plate.scad` (append modules, update both pieces)

- [ ] **Step 1: Add dowel pin and seam screw modules**

```openscad
module seam_dowel_holes() {
    // Dowel pin holes along the split line (x = split_x)
    // Blind holes on each piece: 4mm deep
    // 3 dowels spaced along the depth
    dowel_y_positions = [total_depth * 0.2, total_depth * 0.5, total_depth * 0.8];
    for (y = dowel_y_positions) {
        translate([split_x, y, plate_thickness / 2])
            rotate([0, 90, 0])
                cylinder(h = dowel_h / 2 + _eps, d = dowel_d, center = true);
    }
}

module seam_screw_holes() {
    // M3 screws bolting the two halves together along the split
    // Screw heads on the bottom face, so countersink from BOTTOM
    screw_y_positions = [total_depth * 0.1, total_depth * 0.4, total_depth * 0.6, total_depth * 0.9];
    for (y = screw_y_positions) {
        translate([split_x, y, 0])
            countersunk_hole();
    }
}
```

- [ ] **Step 2: Update left_piece to also render its half of the dowel holes**

Add `seam_dowel_holes()` and `seam_screw_holes()` to the `difference()` block of `left_piece`:

```openscad
module left_piece() {
    difference() {
        union() {
            intersection() {
                full_plate();
                translate([0, 0, -_eps])
                    cube([left_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
            }
            mobo_standoffs();
        }
        fan_cutout();
        fan_mounting_holes();
        left_edge_holes();
        front_edge_holes();
        rear_edge_holes();
        bottom_anchor_holes();
        seam_dowel_holes();
        seam_screw_holes();
    }
}
```

- [ ] **Step 3: Update right_piece similarly**

```openscad
module right_piece() {
    difference() {
        intersection() {
            full_plate();
            translate([split_x - _eps, 0, -_eps])
                cube([right_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
        }
        psu_pocket();
        right_edge_holes();
        front_edge_holes();
        rear_edge_holes();
        bottom_anchor_holes();
        seam_dowel_holes();
        seam_screw_holes();
    }
}
```

- [ ] **Step 4: Render and verify seam**

Run: `openscad nas-case/base-plate.scad -o /tmp/plate-seam.stl 2>&1`
Expected: Each piece shows half-depth dowel holes and screw holes along the split line at x=195. The left piece should show holes on its right face, right piece on its left face.

---

### Task 8: Add PSU ventilation slots, final render setup, and export

**Files:**
- Modify: `nas-case/base-plate.scad` (append module, add final render module)

- [ ] **Step 1: Add PSU ventilation slots in pocket floor**

```openscad
module psu_vent_slots() {
    // Ventilation slots in the 1mm floor of the PSU pocket
    // Parallel slots running front-to-back
    slot_w = 3;
    slot_gap = 5;
    slot_length = psu_depth - 10;
    slot_x_start = split_x + 4;
    for (i = [0:floor((psu_width - 8) / slot_gap)]) {
        slot_x = slot_x_start + i * slot_gap;
        if (slot_x + slot_w < split_x + psu_width - 2) {
            translate([slot_x, psu_pocket_y + 5, plate_thickness - psu_pocket_depth - _eps])
                cube([slot_w, slot_length, psu_pocket_depth - (plate_thickness - psu_pocket_depth) + _eps]);
        }
    }
}
```

Wait, ventilation slots need careful thinking. The PSU pocket is 5mm deep into 6mm plate. The floor is 1mm thick. Vent slots go through the remaining 1mm floor. So they extend from Z = plate_thickness - psu_pocket_depth (bottom of 1mm floor) to Z = plate_thickness (top of plate). The slots cut through both the plate body and are within the PSU pocket area.

Actually simpler: the slots are through-holes (all the way through the plate) positioned within the PSU pocket floor area. Since the pocket already removed 5mm of material in that area leaving 1mm, the slots just extend 1mm through that floor:

```openscad
module psu_vent_slots() {
    slot_w = 3;
    slot_gap = 6;
    slot_length = psu_depth - 10;
    slot_x_start = split_x + 4;
    for (i = [0:floor((psu_width - 8) / slot_gap)]) {
        slot_x = slot_x_start + i * slot_gap;
        if (slot_x + slot_w < split_x + psu_width - 2) {
            translate([slot_x, psu_pocket_y + 5, plate_thickness - psu_pocket_depth - _eps])
                cube([slot_w, slot_length, psu_pocket_depth + _eps]);
        }
    }
}
```

Add to `right_piece` difference: `psu_vent_slots();`

- [ ] **Step 2: Add wire routing slot in PCIe gap**

```openscad
module cable_pass_through() {
    // Slot in the PCIe gap for SATA/front-I/O cables between layers
    slot_w = 8;
    slot_l = 60;
    translate([x_zone1 + (pcie_gap - slot_w) / 2, total_depth * 0.3, -_eps])
        cube([slot_w, slot_l, plate_thickness + 2 * _eps]);
}
```

Add to `left_piece` difference: `cable_pass_through();`

- [ ] **Step 3: Add final render module and export**

Replace the render calls at the bottom of the file:

```openscad
// Separated pieces for STL export
// Left piece positioned at origin for printing
module render_left() {
    left_piece();
}

// Right piece positioned at origin for printing
module render_right() {
    translate([-split_x, 0, 0])
        right_piece();
}

// Export both pieces in a single render for verification
// Comment out to export individual pieces
module render_both() {
    left_piece();
    translate([total_width + 10, 0, 0])
        right_piece();
}

// Change which module to render:
render_both();
// render_left();
// render_right();
```

- [ ] **Step 4: Final render and export**

Run:
```bash
# Export left piece
openscad nas-case/base-plate.scad -D 'render=left' -o nas-case/base-plate-left.stl 2>&1
# Export right piece
openscad nas-case/base-plate.scad -D 'render=right' -o nas-case/base-plate-right.stl 2>&1
```

Wait — OpenSCAD doesn't support `-D` for choosing modules like that. Instead, edit the file to render one at a time. Let's use a different approach: render both pieces exported separately.

Actually, the simplest approach: render both pieces in one STL (uncomment `render_both()`), then the user can use `render_left()` and `render_right()` for individual exports.

- [ ] **Step 5: Verify all features render cleanly**

Run: `openscad nas-case/base-plate.scad -o nas-case/base-plate.stl 2>&1`
Expected: No errors. Preview shows both halves side by side with all features: PSU pocket with vents, mobo standoffs, fan cutout, all countersunk holes, seam join features, cable pass-through.
