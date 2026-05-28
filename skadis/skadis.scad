// skadis.scad — Parametric IKEA Skadis-style pegboard

width = 200;
height = 200;
thickness = 5;
corner_r = 9;

slot_w = 5;
slot_h = 15;

col_spacing = 40;
row_spacing = 20;
margin = 20;

mount_offset = 14;
mount_d = 5;
countersink_depth = 2;
countersink_angle = 90;

_eps = 0.1;
$fn = 20;

module slot_profile() {
    hull() {
        circle(d = slot_w);
        translate([0, slot_h - slot_w])
            circle(d = slot_w);
    }
}

module slot_grid_3d() {
    y_start = -height / 2 + margin;
    num_rows = floor((height - 2 * margin) / row_spacing) + 1;
    for (row = [0:num_rows - 1]) {
        y = y_start + row * row_spacing;
        x_offset = (row % 2 == 0) ? col_spacing / 2 : 0;
        x_start = -width / 2 + margin + x_offset;
        num_cols = floor((width - 2 * margin - x_offset) / col_spacing) + 1;
        for (col = [0:num_cols - 1]) {
            x = x_start + col * col_spacing;
            translate([x, y - slot_h / 2 + slot_w / 2, 0])
                linear_extrude(thickness + _eps, center = true, convexity = 4)
                    slot_profile();
        }
    }
}

module countersunk_hole() {
    cs_d = mount_d + 2 * countersink_depth * tan(countersink_angle / 2);
    union() {
        cylinder(h = thickness + _eps, d = mount_d, center = true);
        translate([0, 0, thickness / 2 - countersink_depth])
            cylinder(h = countersink_depth + _eps, d1 = mount_d, d2 = cs_d);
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

module skadis_pegboard() {
    assert(slot_w < slot_h, "slot_w must be less than slot_h");
    assert(corner_r <= min(width, height) / 2, "corner_r too large for board size");

    difference() {
        linear_extrude(thickness, center = true, convexity = 4)
            offset(r = corner_r)
                square([width - 2 * corner_r, height - 2 * corner_r], center = true);
        slot_grid_3d();
        mounting_holes();
    }
}

skadis_pegboard();
