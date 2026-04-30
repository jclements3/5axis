# Acutronic S-595R-5E Desktop Model — Session Handoff

This document captures every decision and deliverable from the planning session
so you can resume on desktop Claude (or any other tool) without losing context.

---

## Project goal

Build a working 3D-printed desktop model of an Acutronic 5-axis Flight Motion
Simulator (FMS) + Target Motion Simulator (TMS) for a conference booth. The
model must:

1. Look like a real Acutronic/Carco 5-axis HWIL system at first glance
2. Have all 5 axes physically driven by motors
3. Be controlled via a USB-C cable from a laptop
4. Have an on-screen visualization app that mirrors the physical motion
5. Allow attendees to interact with it (turn an axis by hand → screen mirrors)

---

## Decisions locked in this session

| Question | Answer |
|---|---|
| Primary goal | All-of-the-above: eye-catching, technically accurate, interactive |
| Size | Medium (~25–30 cm desk centerpiece) |
| Builder skill | Comfortable with 3D printing + Arduino/microcontrollers |
| Reliability tier | Conference-ready ($450–565 BOM, US stock, name-brand) |
| Reference machine | **Acutronic S-595R-5E** (modern hit-to-kill 5-axis system) |
| Scale | **1:18** — true-to-footprint, faithful to real proportions |
| Enclosure | **None** — raw mechanical look |
| Color palette | Carco/Acutronic heritage: red arch, blue FMS, yellow table |
| CAD format | OpenSCAD parametric (with STL exports) |
| Print strategy | Modular per-axis (8 individual STLs) |

---

## Reference machine: Acutronic S-595R-5E

Identified from the user-supplied installation photo. Confirmed by
[Acutronic newsletter Oct 2009](https://docplayer.net/11349054-Issue-16_-october-2009-acutronic-is-pleased-to-announce-the-delivery-of-our-newest-flight-motion-system-the-s-595r-5e.html)
as their largest all-electric 5-axis system, designed for hit-to-kill
ballistic missile interceptor testing.

**Datasheet PDF:**
https://assets.ctfassets.net/4yshkjk9i7lb/6wI701uhHTGVxWGxQtrnAp/9056d91b139e0c8f63920df6e48a4169/Datasheet-5-Axis-Flight-Motion-Simulator-S-595-5E.pdf

**Real-machine dimensions** (from datasheet):

- Overall envelope (L × W × H): 5842 × 2438 × 4623 mm
- Operating space with TMS swept: 5842 × 5283 × 4623 mm
- Floor to axis intersection: 1981 mm
- FMS UUT envelope: Ø533 × 635 mm; max 250 lb
- TMS payload envelope: 965 × 762 × 457 mm; max 500 lb

**Architecture (5 axes, all intersect at one point):**

1. TMS azimuth — continuous rotation, rotates entire red arch around vertical
2. TMS elevation — ±90°, the red arch tilts the FMS
3. FMS pitch — continuous, outer blue yoke
4. FMS yaw — continuous, middle blue octagonal frame
5. FMS roll — continuous (with slip ring), inner yellow table holds missile UUT

**Source video reference** (Acutronic HD55H, similar architecture):
https://www.youtube.com/watch?v=4BLgViuspyA

**Other related Acutronic 5-axis product pages:**

- HD55H-T35.50: https://www.acutronic.com/simulation-test/3-and-5-axis-motion-simulators/swiss-5-axis-flight-motion-simulator-hd55h-t35-50/
- AC55H-S20.40: https://www.acutronic.com/simulation-test/3-and-5-axis-motion-simulators/swiss-5-axis-flight-motion-simulator-ac55h-s2040/
- S-450R-5 (Carco): https://www.acutronic.com/simulation-test/3-and-5-axis-motion-simulators/5-axis-flight-motion-simulator-s-450r-5/
- S-595R-5E: https://www.acutronic.com/simulation-test/3-and-5-axis-motion-simulators/5-axis-flight-motion-simulator-s-595r-5e/

---

## Scaled model dimensions (1:18)

| Element | Real | Model |
|---|---|---|
| Overall L × W × H | 5842 × 2438 × 4623 mm | **325 × 135 × ~210 mm** |
| Operating space depth | 5283 mm | 294 mm |
| Floor to axes | 1981 mm | 110 mm |
| FMS missile (UUT) | Ø533 × 635 mm | Ø14 × 35 mm |

---

## Color palette (Carco/Acutronic heritage, locked from user photos)

| Element | Hex | Description |
|---|---|---|
| TMS outer arch | #C72E22 | Carco red (signature element) |
| FMS pedestals + outer pitch yoke | #6890B3 | FMS blue, slate-leaning |
| FMS middle yaw frame | #85A5C8 | Slightly lighter blue |
| FMS inner roll table | #F2C71A | Saturated cadmium yellow |
| Missile UUT | #C72E22 | Same as arch |
| Base / cabinet | #B8B8B8 | Industrial light grey (~RAL 7035) |

**Bambu Lab filament mapping (closest matches):**

- Carco Red → PLA Matte "Scarlet Red" or paint with Tamiya TS-rattlecan
- FMS Blue → PLA Matte "Ice Blue" (slightly cooler than ideal — paint for exact match)
- Yaw lighter blue → PLA Basic "Blue Grey"
- Yellow → PLA Basic "Yellow" or Matte "Desert Tan"-mix
- Grey base → PLA Matte "Ash Grey"
- Silver hardware accents → PLA Silk Silver

---

## Bill of Materials — Conference-ready ($565 with spare)

### Motion (5 axes)

| Item | Qty | Unit | Subtotal | Source |
|---|---|---|---|---|
| Dynamixel XL330-M288-T (serial bus servo, 0.26 N·m, position feedback, continuous-rotation capable) | 5 | $49.90 | $249.50 | Robotis US |
| XL330 frame set FR12-S101K | 5 | $4.50 | $22.50 | Robotis US |
| 3-pin JST cables, 120 mm | 6 | $1.50 | $9.00 | Robotis US |
| Spare XL330 (conference insurance) | 1 | $49.90 | $49.90 | Robotis US |

### Controller & interface

| Item | Qty | Unit | Subtotal | Source |
|---|---|---|---|---|
| U2D2 (Dynamixel USB-C-to-TTL bridge) | 1 | $49.90 | $49.90 | Robotis US |
| U2D2 Power Hub Board | 1 | $19.90 | $19.90 | Robotis US |
| 12V 5A power supply, locking barrel | 1 | $18.00 | $18.00 | Adafruit |
| USB-C cable, 2 m, certified | 1 | $12.00 | $12.00 | Anker |

**Architecture note:** With U2D2, the laptop sees one USB-C device that
controls all 5 servos. No microcontroller firmware is needed for v1; Python or
JS on the laptop talks to U2D2 directly.

### Mechanical

| Item | Qty | Unit | Subtotal | Source |
|---|---|---|---|---|
| MR105ZZ bearings 5×10×4 mm | 10 | $0.80 | $8.00 | McMaster-Carr |
| 6 mm OD slip ring, 6-wire (FMS roll axis continuous-rotation realism) | 1 | $24.00 | $24.00 | Adafruit #1196 |
| M2 socket cap screws assortment (4–16 mm) | 1 set | $14.00 | $14.00 | McMaster-Carr |
| M2 brass heat-set inserts (100 pc) | 1 | $11.00 | $11.00 | McMaster-Carr |

### Finishing

| Item | Qty | Unit | Subtotal | Source |
|---|---|---|---|---|
| Bambu PLA Matte "Charcoal" or "Ash Grey" (base) | 1 kg | $24.99 | $24.99 | Bambu Lab US |
| Bambu PLA Matte "Scarlet Red" (arch + missile) | 1 kg | $24.99 | $24.99 | Bambu Lab US |
| Bambu PLA Matte "Ice Blue" (FMS structure) | 1 kg | $24.99 | $24.99 | Bambu Lab US |
| Bambu PLA Basic "Yellow" (roll table, sample) | 250 g | $9.99 | $9.99 | Bambu Lab US |
| Bambu PLA Silk Silver (hardware accents, sample) | 250 g | $9.99 | $9.99 | Bambu Lab US |
| Vinyl decal sheet (Acutronic logo, axis labels) | 1 | $8.00 | $8.00 | Cricut/Amazon |

### Estimated total

**$565 with spare servo + branded decals**
Floor: $470 by skipping spare ($–50), filament samples ($–20), slip ring ($–24)

---

## Files in this handoff

```
acutronic_5axis_handoff/
├── HANDOFF.md                      ← this file (project overview, BOM, decisions)
├── DRIVE_SYSTEM.md                 ← how the model is controlled end-to-end
├── acutronic_5axis.scad            ← parametric OpenSCAD source (single file)
├── render_assembly.py              ← Python script: full assembled preview
├── render_parts.py                 ← Python script: parts grid + exploded view
├── stl/
│   ├── base.stl                    ← 325 × 135 × 16 mm, ~2.5 hr print
│   ├── tms_turntable.stl           ← 104 × 95 × 10 mm, ~1.5 hr
│   ├── tms_arch.stl                ← 186 × 31 × 179 mm, ~5 hr (split into 3)
│   ├── fms_pedestal.stl            ← 46 × 60 × 106 mm, ~2 hr (print twice; one mirrored)
│   ├── fms_pitch_yoke.stl          ← 100 × 86 × 64 mm, ~1.5 hr
│   ├── fms_yaw_frame.stl           ← 56 × 14 × 64 mm, ~1 hr
│   ├── fms_roll_table.stl          ← 30 × 30 × 15 mm, ~0.5 hr
│   └── missile.stl                 ← 22 × 22 × 39 mm, ~0.5 hr
└── renders/
    ├── parts_grid.png              ← all 8 parts at a glance, with print times
    ├── exploded.png                ← stack-up showing assembly order
    └── assembly.png                ← assembled preview (lossy 3D render)
```

---

## How to use the OpenSCAD file

```bash
# Render and open one part interactively:
openscad acutronic_5axis.scad      # then change MODE at top of file

# Or batch-export all 8 STLs from the command line:
for part in base tms_turntable tms_arch fms_pedestal fms_pitch_yoke \
            fms_yaw_frame fms_roll_table missile; do
    openscad -o "stl/${part}.stl" -D "MODE=\"${part}\"" acutronic_5axis.scad
done
```

**Key tunables at top of file:**

- `SCALE_DENOM` — change from 18 to 12 or 24 for different size
- `SERVO_W/L/H` — change if not using XL330 (e.g. for SCS0009 or STS3032)
- `BRG_OD/ID/T` — change bearing size
- All major dimensions are named constants — easy to tweak

---

## Honest assessment of v1 CAD

**What's correct:**
- Architecture matches S-595R-5E datasheet
- Servo pockets + bearing pockets sized for Dynamixel XL330 + MR105ZZ
- All STLs are manifold-clean (validated)
- Heritage colors applied per part
- All 5 axes have proper drive interfaces (servo on one side, bearing on other)
- Total print time ~16 hr — feasible weekend job on a Bambu

**What's stylized vs. the real machine:**
- Pedestals are simple tapered hulls, not proper ribbed cast forms
- Arch is square-section, not the gently tapered/filleted real-machine profile
- No cable wraps or slip-ring detail
- Yaw-frame yoke arms are simple cubes inside the pitch ring (functional but ugly close-up)
- No Acutronic nameplate (a recess for one is in the base)

**Known issues for v2:**
- Refine pedestal ribbing for cast-iron look
- Arch should have rounded corners and tapered cross-section
- Missile mounting interface is friction-fit; should be bayonet or screw thread
- No clearance check between TMS arch sweep and FMS pitch range — needs
  manual review during assembly

---

## Next steps (in order of dependency)

When you resume on desktop Claude, attach this entire handoff folder and pick
one of:

### 1. CAD v2 refinement (1–2 hr work)
Refine pedestal ribbing, arch fillets, yoke arms; add nameplate; verify all
clearances when axes sweep through full range.

### 2. Print-ready Bambu Studio project (~30 min work)
Split TMS arch into 3 sub-prints, configure tree supports for the pedestals,
generate 3MF with AMS color assignments, validate slice.

### 3. Visualization web app (2–3 hr work)
Three.js scene with the same heritage colors, ESP32/U2D2 connection via
WebSerial, live engagement playback, manual axis sliders, attendee interaction
mode (twist physical → screen mirrors).

### 4. Control script / firmware (1–2 hr work)
Python script using Dynamixel SDK to drive all 5 axes through scripted
engagement profiles. Position read-back streams encoder values to whatever
visualization is connected.

### 5. Assembly guide PDF (1 hr work)
Step-by-step exploded-view-driven assembly instructions with screw torque,
heat-set insert locations, bearing press-in, servo wiring sequence.

---

## Decision points still open

- Final filament colors (Bambu stock vs. paint for exact RAL match)
- Whether the missile UUT should have a small IR-emitter LED to make the
  optical-test story concrete (~$2 extra, single resistor)
- Whether the visualization app runs in browser (Three.js + WebSerial) or as
  a native desktop app (Unity/Godot for slicker visuals)
- Engagement profile content: real declassified missile flight profiles, or
  generic sinusoidal motion that just looks impressive

---

## Reference: Acutronic / Carco lineage (from acutronic.com)

Founded 1973. Family-owned. Heritage stretches back through:
- Fecker Systems (1920)
- The Goerz Optical Company (1905)
- Contraves Goerz Corporation (1967)
- Benton (1975)
- CARCO Electronics (1961)

Almost 100% of HWIL motion simulators delivered worldwide in the last 50
years come from Acutronic + Carco — this is the conference talking point
that motivated building this booth model in the first place.

---

*Generated end of planning session. Continue from here.*
