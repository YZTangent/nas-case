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
x_zone3 = x_zone2 + mobo_size;                    // PSU start
x_zone4 = x_zone3 + psu_width;                    // right wall start
assert(x_zone4 + right_wall == total_width);

// --- Print split: left piece (195×195), right piece (46.5×195) ---
split_x = x_zone3;                                // splits at mobo/PSU boundary
left_piece_w = split_x;
right_piece_w = total_width - split_x;
assert(left_piece_w <= bed_max);
assert(right_piece_w <= bed_max);

// --- PSU pocket ---
psu_depth = 150;                                  // PSU length (front-to-back)
psu_pocket_depth = 5;                             // recess into plate, must leave ≥1mm floor
psu_pocket_y = total_depth - psu_depth;           // pocket starts this far from front
assert(psu_pocket_depth < plate_thickness, "PSU pocket must not pierce plate");

// --- Motherboard ---
mobo_standoff_h = 6.5;                            // standard Mini ITX standoff height
mobo_standoff_d = 6;                              // boss outer diameter
mobo_insert_d = 4;                                // heat-set insert hole diameter
mobo_x = x_zone2;                                 // mobo left edge X
mobo_front_y = total_depth - mobo_size;           // mobo front edge Y (25)

// Mini ITX mounting hole positions relative to board edges
// Front edge (non-I/O): x_inset=6.35, y_inset=5.08
// Rear edge (I/O side): x_inset=8.9, y_inset=6.35
mobo_front_x_inset = 6.35;
mobo_front_y_inset = 5.08;
mobo_rear_x_inset = 8.9;
mobo_rear_y_inset = 6.35;

// --- Layer airflow pass-through ---
pass_through_size = 120;
pass_through_y = 25;                              // distance from front edge

// --- Fasteners ---
m3_shaft_d = 3.2;                                 // clearance hole for M3
m3_head_d = 5.5;                                  // flathead countersink head diameter
m3_cs_depth = 2.5;                                // countersink depth
dowel_d = 3;                                      // alignment pin diameter
dowel_h = 8;                                      // alignment pin length (4mm into each piece)

// --- Render quality ---
$fn = 40;
_eps = 0.1;

module full_plate() {
    cube([total_width, total_depth, plate_thickness]);
}

module mobo_standoffs() {
    // Mini ITX: 4 holes at asymmetric insets per spec
    // Front row (non-I/O edge)
    translate([mobo_x + mobo_front_x_inset, mobo_front_y + mobo_front_y_inset, plate_thickness - _eps])
        cylinder(h = mobo_standoff_h, d = mobo_standoff_d);
    translate([mobo_x + mobo_size - mobo_front_x_inset, mobo_front_y + mobo_front_y_inset, plate_thickness - _eps])
        cylinder(h = mobo_standoff_h, d = mobo_standoff_d);
    // Rear row (I/O edge)
    translate([mobo_x + mobo_rear_x_inset, mobo_front_y + mobo_size - mobo_rear_y_inset, plate_thickness - _eps])
        cylinder(h = mobo_standoff_h, d = mobo_standoff_d);
    translate([mobo_x + mobo_size - mobo_rear_x_inset, mobo_front_y + mobo_size - mobo_rear_y_inset, plate_thickness - _eps])
        cylinder(h = mobo_standoff_h, d = mobo_standoff_d);
}

module mobo_standoff_insert_holes() {
    // 4mm diameter holes for M3 heat-set inserts, centered in each standoff
    // Front row
    translate([mobo_x + mobo_front_x_inset, mobo_front_y + mobo_front_y_inset, -_eps])
        cylinder(h = plate_thickness + mobo_standoff_h + 2 * _eps, d = mobo_insert_d);
    translate([mobo_x + mobo_size - mobo_front_x_inset, mobo_front_y + mobo_front_y_inset, -_eps])
        cylinder(h = plate_thickness + mobo_standoff_h + 2 * _eps, d = mobo_insert_d);
    // Rear row
    translate([mobo_x + mobo_rear_x_inset, mobo_front_y + mobo_size - mobo_rear_y_inset, -_eps])
        cylinder(h = plate_thickness + mobo_standoff_h + 2 * _eps, d = mobo_insert_d);
    translate([mobo_x + mobo_size - mobo_rear_x_inset, mobo_front_y + mobo_size - mobo_rear_y_inset, -_eps])
        cylinder(h = plate_thickness + mobo_standoff_h + 2 * _eps, d = mobo_insert_d);
}

module layer_pass_through() {
    // 120×120mm opening for airflow between layers
    pass_through_x = (total_width - pass_through_size) / 2;
    translate([pass_through_x, pass_through_y, -_eps])
        cube([pass_through_size, pass_through_size, plate_thickness + 2 * _eps]);
}

module countersunk_hole() {
    // M3 countersunk through-hole: shaft clearance + conical countersink from top face
    translate([0, 0, -_eps])
        cylinder(h = plate_thickness + 2 * _eps, d = m3_shaft_d);
    translate([0, 0, plate_thickness - m3_cs_depth])
        cylinder(h = m3_cs_depth + _eps, d1 = m3_shaft_d, d2 = m3_head_d);
}

module left_edge_holes() {
    for (y = [30, total_depth * 0.5, total_depth - 30]) {
        translate([left_wall / 2, y, 0])
            countersunk_hole();
    }
}

module right_edge_holes() {
    for (y = [30, total_depth * 0.5, total_depth - 30]) {
        translate([split_x + right_wall / 2, y, 0])
            countersunk_hole();
    }
}

module seam_dowel_holes() {
    dowel_y_positions = [total_depth * 0.2, total_depth * 0.5, total_depth * 0.8];
    for (y = dowel_y_positions) {
        translate([split_x, y, plate_thickness / 2])
            rotate([0, 90, 0])
                cylinder(h = dowel_h + _eps * 2, d = dowel_d, center = true);
    }
}

module seam_screw_holes() {
    screw_y_positions = [total_depth * 0.1, total_depth * 0.4, total_depth * 0.6, total_depth * 0.9];
    for (y = screw_y_positions) {
        translate([split_x, y, 0])
            countersunk_hole();
    }
}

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

module cable_pass_through() {
    slot_w = 8;
    slot_l = 60;
    translate([x_zone1 + (pcie_gap - slot_w) / 2, total_depth * 0.3, -_eps])
        cube([slot_w, slot_l, plate_thickness + 2 * _eps]);
}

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
        layer_pass_through();
        mobo_standoff_insert_holes();
        left_edge_holes();
        seam_dowel_holes();
        seam_screw_holes();
        cable_pass_through();
    }
}

module psu_pocket() {
    translate([split_x + _eps, psu_pocket_y, plate_thickness - psu_pocket_depth])
        cube([psu_width - _eps, psu_depth, psu_pocket_depth + _eps]);
}

module right_piece() {
    difference() {
        intersection() {
            full_plate();
            translate([split_x - _eps, 0, -_eps])
                cube([right_piece_w + _eps, total_depth + _eps, plate_thickness + 2 * _eps]);
        }
        psu_pocket();
        psu_vent_slots();
        right_edge_holes();
        seam_dowel_holes();
        seam_screw_holes();
    }
}

module render_left() {
    left_piece();
}

module render_right() {
    translate([-split_x, 0, 0])
        right_piece();
}

module render_both() {
    left_piece();
    translate([total_width + 10, 0, 0])
        right_piece();
}

render_both();
// render_left();
// render_right();
