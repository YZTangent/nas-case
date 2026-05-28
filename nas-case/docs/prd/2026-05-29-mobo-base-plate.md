# Mobo base plate — OpenSCAD design

## Purpose

Parametric OpenSCAD model of the middle base plate for a 2-layer NAS case. This is the structural mid-plane that separates the mobo/PSU section (above) from the HDD section (below). The case is designed for infinite vertical stackability and future adaptability to a 10" rack (max 280mm × 200mm). Printed on an FDM printer with 210×210×210mm bed, split into 2 pieces.

## Overall dimensions

- **Full assembly:** 241.5mm (W) × 195mm (D) × 6mm (H)
- **Split into 2 printable pieces** at the mobo/PSU boundary (x=195mm from left edge)
- Left piece: 195mm × 195mm (left wall + 19mm PCIe gap + mobo)
- Right piece: 46.5mm × 195mm (PSU + right wall)
- Joined with M3 countersunk screws + alignment dowels along the vertical split seam

## Layout (top-down view, front at bottom, rear at top)

```
         Rear (PSU intake + IO shield)
┌─────────────────────────────────────────────┐
│ 6mm│19mm│    Mobo area     │ PSU  │ 6mm │
│wall│gap │    170×170mm     │40.5mm│wall │
│    │PCIe│                   │      │     │
├────┴─────┴───────────────────┴──────┴─────┤
│              120mm fan cutout             │ ← front (25mm from edge)
└───────────────────────────────────────────┘
```

## Features

### Mounting holes (all M3 countersunk, 5.5mm head dia.)

- **Side wall anchors:** M3 holes along left and right edges of both pieces, countersunk from the top face, for attaching 6mm side walls from below
- **Bottom section anchors:** M3 holes in the body of both pieces, countersunk from the top face, for attaching HDD cage/side walls from below
- **Seam join:** M3 holes + alignment dowel pins (⌀3mm) along the split line between left and right pieces

### PSU recess

- Cutout pocket in the right piece, ~5mm deep into the 6mm thickness
- Pocket footprint: 40.5mm × 150mm, positioned against the right wall
- PSU intake port faces rear (same direction as IO shield)
- Remaining ~1mm floor in the pocket supports the PSU weight
- Ventilation slots or mesh in the pocket floor for PSU airflow

### Motherboard standoffs

- Standard Mini ITX mounting pattern (4 holes at 170×170mm corners)
- M3 threaded insert bosses, 6.5mm tall (standard standoff height), printed integrally
- Exact positions per Mini ITX specification

### PCIe clearance gap

- 19mm × 170mm area on the left side of the mobo tray (between left wall and mobo)
- Provides clearance for the PCIe x16 slot (on the right edge of the mobo from rear view → left side of mobo in top-down view)
- Also serves as cable routing channel

### 120mm fan cutout

- Centered side-to-side at the front ~25mm from the front edge
- 120mm × 120mm opening with M3 mounting holes at standard fan corner spacing (105mm)
- Countersunk from top face

### Front I/O and misc cutouts

- Front panel I/O and SATA cable pass-through cutouts as needed

## Print parameters

| Parameter | Value | Notes |
|-----------|-------|-------|
| Layer height | 0.2mm | Standard FDM |
| Perimeters | 3-4 | For structural strength around screw holes |
| Infill | 25-30% gyroid | Good strength-to-weight |
| Material | PETG or ABS | PLA not recommended — HDD and PSU heat may cause softening |
| Print orientation | Flat on bed | Largest face down; countersinks accessible |

## Constraints

- All dimensions in mm
- Left piece must fit within 210×210mm bed → 195×195mm (OK)
- Right piece must fit → 46.5×195mm (OK)
- M3 screw heads need minimum 2mm wall material around countersink
- PSU pocket floor must not be thinner than 0.8mm (1mm target)
- No supports required — all geometry printable face-down
