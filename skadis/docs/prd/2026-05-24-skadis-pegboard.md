# Skadis Pegboard — OpenSCAD Design

## Purpose

Parametric OpenSCAD model of an IKEA Skadis-style pegboard, exportable at any width and height.

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `width` | 560 | Board width (mm) |
| `height` | 560 | Board height (mm) |
| `thickness` | 5 | Board thickness (mm) |
| `corner_r` | 9 | Corner fillet radius (mm) |
| `slot_w` | 5 | Peg slot width (mm) |
| `slot_h` | 15 | Peg slot height (mm) |
| `slot_r` | 2.5 | Peg slot end radius (mm) |
| `grid_spacing` | 40 | Grid pitch (mm) |
| `edge_margin` | 20 | Inset from board edge to first hole row (mm) |
| `mount_offset` | 15 | Mounting hole inset from edges (mm) |
| `mount_d` | 5 | Mounting through-hole diameter (mm) |
| `cs_height` | 2 | Countersink depth (mm) |
| `cs_angle` | 90 | Countersink angle (degrees) |

## Geometry

- **Board**: Linear-extruded flat panel at `thickness`, with `corner_r` fillets at all 4 corners.
- **Peg slots**: Rounded rectangles (5×15mm, 2.5mm end radius) arranged in a staggered grid:
  - Columns every `grid_spacing` = 40mm
  - Rows every `grid_spacing` = 40mm, alternating columns shifted by 20mm
  - The grid starts `edge_margin` from the board edges
  - Only slots fully inside the board (after corner fillet) are generated; partial slots at edges are omitted
- **Mounting holes**: 4 countersunk holes at each corner, inset `mount_offset` from edges

## Approach

Single OpenSCAD file (`skadis.scad`) with a module `skadis_pegboard()`. Uses `hull()` and `offset()` for oval slots, `cylinder()` with countersink parameters for mounting holes. `$fn` set for smooth curves without being too heavy.

## Constraints

- All dimensions in mm
- Slot grid must remain within the board's interior
- Countersink should not exceed `thickness` — validation in code
