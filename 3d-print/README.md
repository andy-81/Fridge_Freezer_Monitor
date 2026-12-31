# 3D-printed enclosure and mounting

All files are in mm. Front revision 2 corrected the screen centring. Rear revision 3 is optional for boards fitted with downward pin headers. Four-magnet bracket revision 2 retains the original attachment dimensions. No need to print both rear variants.

| File | Purpose |
|---|---|
| garage-monitor-fit_test-v2.stl | Cheap alignment test panel for display and LED |
| garage-monitor-front-v2.stl | Front shell: 90 × 54 × 21 mm, display and LED mounts |
| garage-monitor-rear.stl | Flat rear for a bare C3 and directly soldered wires |
| garage-monitor-rear-header-v3.stl | Rear with 18 mm outward header pocket and OEM USB alignment |
| garage-monitor-diffuser.stl | Optional clear/translucent LED insert |
| garage-monitor-magnetic-bracket-v2.stl | Right-angle bracket, four 10 × 2 mm magnets, rubber recess |
| garage-monitor-case-v2.scad | Editable front, flat rear, fit panel and diffuser source |
| garage-monitor-case-header-v3.scad | Same front with deeper rear alternative |
| garage-monitor-magnetic-bracket-v2.scad | Parametric bracket source |

## Print

PETG recommended for durability, 0.2 mm layers. Front + flat rear: 3 walls, 15–20% infill, outside face on bed. Header rear: pocket base down, supports under projecting flange (build plate only). Bracket: 4 walls, 40% infill, print with enclosure flange on bed as exported; check shallow horizontal recesses in slicer for supports. Diffuser: translucent filament, flange down.

## Fit and assembly

- First print fit panel to check the WeAct board (estimated 72 × 30 mm, 66 × 24 hole centres) and clearances. Aperture 50.5 × 25.1 mm. Do not force fragile glass or ribbon.
- Secure display and LED with short M2.5 screws that do not contact the screen/PCB traces.
- Bare C3: secure with insulating foam tape, USB-C toward bottom. Header C3: fix PCB centre to the central saddle using 1.5 mm insulating foam tape, providing approximately 19.5 mm underneath. Verify header/connector dimensions, wire bend clearance and USB plug fit.
- Route left freezer and right fridge cables through rear-open side notches and use ties on anchors. Insulate loose solder joints and secure the buffer.
- Four rear M3 holes match both versions. Select screws that engage the printed bosses without bottoming or pressing hardware. If fitting bracket use suitable longer screws on that side.
- Bracket is reversible left/right by rotating 180 degrees in rear plane. Magnet face 34 × 54 mm, pockets 10.4 mm diameter × 1.8 mm deep at 15 × 34 mm centres. Use suitable adhesive and allow full cure. 26 × 16 × 0.8 mm grip recess accepts ~1 mm rubber including adhesive; trim to fit. Do not put thick rubber over magnets or raise them off the steel. Keep magnet faces clean and avoid scratching paint.
- Support the assembly and test for sliding, peeling and door movement with final cables and weight before leaving unattended. Add independent restraint if there is a risk of falling. Actual holding depends on magnet material, freezer steel and lever arm; four separate magnets are not necessarily equivalent to stacked pairs. Ensure deeper rear has clearance from wall and bracket. Avoid blocking ventilation.

The body is a dry-location, low-voltage enclosure, not waterproof or flame-rated. Dimensions are estimated from measured photographs; fit-test before committing.
