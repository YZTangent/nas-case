# External dimensions and load-bearing structure

The nas case is designed with 2 MAIN considerations in mind:
1. infinitely stackable vertically
2. will be able to be easily modified to fit a 10" rack in the future

With the above considerations in mind, our size constraints for the mobo section of a 2-layer NAS case is maximally: external envelope is 241.5mm (W) × 195mm (D) × 88.7mm (H). Height is 2U (88.9mm) minus 0.2mm tolerance, chosen for potential future rack mounting without committing to rack rails now. Width and depth are determined by the internal layout (see ADR-0002) and constrained to be smaller than the W and D of a 10" rack (280mm by 200mm).

**Status:** accepted

## Decisions

1. **External height = 88.7mm (6mm base plate + 82.7mm internal clearance).** No top cover — in a 2U rack, the unit above acts as the cover. PSU at 81.5mm tall (on its 40.5×150mm face) clears with 1.2mm. CPU cooler limited to ≤37mm max.

2. **External width = 241.5mm, external depth = 195mm.** Depth: 170mm (mobo) + 25mm (120mm fan). Width from internal layout: 6mm wall + 19mm PCIe gap + 170mm mobo + 40.5mm PSU + 6mm wall.

3. **Base plate: 6mm thick, split in two** at the mobo/PSU boundary (x=195mm from left edge). Left piece 195×195mm (left wall + PCIe gap + mobo tray), right piece 46.5×195mm (PSU + right wall). Single piece exceeds 210mm printer bed. Joined with M3 countersunk screws (5.5mm head) and alignment dowels.

4. **Side walls: 6mm thick, load-bearing.** Separate upper and lower walls per layer — upper walls anchor to the base plate from below with M3 flathead screws. The base plate also anchors the lower HDD section below it.

5. **6mm thickness throughout:** Chosen as minimum for M3 flathead screws (5.5mm head) to have adequate wall material while keeping weight reasonable. PETG or ABS for thermal resistance (PLA softens near HDD/PSU operating temps).

## Considered options

- **Single-piece base plate:** 241.5×195mm, exceeds 210mm bed — rejected.
- **Splitting through the mobo area:** Would put a seam under the motherboard — rejected in favor of splitting at the natural PSU/mobo boundary so the mobo tray is contiguous.
- **3mm or 4mm walls:** Too thin for M3 screw heads — rejected.

## Consequences

- No top cover means upper side walls need structural bracing from front/rear panels or rack rails.
- Base plate split means two print jobs + assembly for every base plate.
- PSU sinks ~5mm into the base plate floor — the PSU's bottom face protrudes below the base plate and must not conflict with the HDD cage.
