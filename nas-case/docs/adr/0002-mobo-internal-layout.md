# Mobo section internal layout

The Mini ITX motherboard (170×170mm) and Flex ATX PSU (40.5×81.5×150mm) are arranged side-by-side, with the PSU on its 40.5×150mm face. A 19mm gap on the left side of the mobo tray clears the PCIe x16 slot. A single 120mm fan provides front-to-back airflow.

**Status:** accepted

## Layout (top-down view, rear at top, front at bottom)

```
         Rear (PSU intake + IO shield)
┌──────────────────────────────────────────┐
│ 6mm│19mm│     Mobo area     │ PSU  │ 6mm │
│wall│gap │     170×170mm     │40.5mm│wall │
│    │PCIe│                   │      │     │
├────┴────┴───────────────────┴──────┴─────┤
│             120mm fan cutout             │ ← front (25mm from edge)
└──────────────────────────────────────────┘
```

## Decisions

1. **PSU on its 40.5×150mm face:** The 81.5mm dimension is vertical, setting internal clearance at 82.7mm. Chosen to minimize width contribution (40.5mm) at the cost of height. The alternative — PSU lying on 81.5×150mm face — would add 81.5mm to width, making the case 282.5mm wide (unprintable).

2. **PSU on the right in top-down view** (left side when viewed from rear). The PCIe x16 slot is on the right edge of the mobo in rear view, which is the left edge in top-down view. Placing the PSU on the opposite side avoids physical conflict between PSU body and PCIe slot/card.

3. **19mm PCIe clearance gap** between left wall and mobo. Provides space for the PCIe x16 slot and any low-profile card. Also serves as a cable routing channel.

4. **PSU sinks ~5mm into the base plate** for secure registration. The PSU pocket is cut 5mm deep into the 6mm base plate, leaving ~1mm floor. PSU intake faces rear, same direction as IO shield.

5. **Single 120mm front intake fan** centered at the front, 25mm from the front edge. Front-to-back airflow: upper half cools motherboard, lower half (through the base plate) cools the HDD section below. Exhaust via rear vents and PSU internal fan.

6. **Low-profile CPU cooler ≤37mm:** Fits within the 82.7mm internal clearance above the mobo tray. Noctua L9i or equivalent.

## Considered options

- **PSU on 81.5×150 face:** 282.5mm total width — rejected as unprintable.
- **PSU on the left in top-down view (right in rear view):** Would put PSU and PCIe slot on the same side — rejected due to physical interference.
- **Two 120mm fans stacked vertically:** Better cooling but would require split front panel — rejected in favor of simpler single-fan design.

## Consequences

- PSU internal fan and the 120mm case fan share exhaust duty at the rear; the rear panel needs adequate vent area.
- The 19mm PCIe gap is narrow — limits the GPU to single-slot low-profile cards only. The design does not support dual-slot or full-height PCIe cards.
- PSU sunk into base plate means airflow under the PSU is restricted — the PSU pocket floor needs ventilation slots.
