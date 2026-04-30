# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository state

This is a handoff bundle, not yet a working repo. The actual project ships as `acutronic_5axis_handoff.tar.gz`; extract with `tar -xzf acutronic_5axis_handoff.tar.gz` to get `acutronic_5axis_handoff/` containing the CAD source, render scripts, generated STLs, and design docs. There is no git history, package manifest, or test suite yet — work starts from the extracted contents.

Authoritative context lives in two markdown files; read them before making changes:
- `acutronic_5axis_handoff/HANDOFF.md` — project goal, locked decisions, BOM, scaled dimensions, color palette, open questions, and the "next steps" roadmap (CAD v2, print-ready 3MF, viz web app, control script, assembly guide).
- `acutronic_5axis_handoff/DRIVE_SYSTEM.md` — end-to-end signal path (laptop → U2D2 → 5 Dynamixel XL330 servos), the three demo modes (idle / engagement / interactive), and the planned `control/` and `viz/` module skeletons for the next phase.

## What this project is

A 1:18 scale 3D-printed desktop model of the **Acutronic S-595R-5E** 5-axis Flight Motion Simulator, intended for a conference booth. Five physical axes (TMS azimuth + elevation, FMS pitch + yaw + roll) are each driven by a Dynamixel XL330 servo on a TTL daisy-chain through one U2D2 USB-C bridge; an on-screen visualization mirrors live encoder positions, and attendees can twist a physical axis to drive the virtual one (or vice versa).

## CAD: OpenSCAD with MODE-switched single source

`acutronic_5axis.scad` is a single parametric file that generates every part. Selection happens via the top-level `MODE` variable (e.g. `"base"`, `"tms_arch"`, `"fms_pedestal"`, `"fms_pitch_yoke"`, `"fms_yaw_frame"`, `"fms_roll_table"`, `"missile"`, `"all"`, `"exploded"`).

Batch-export all 8 STLs:
```bash
for part in base tms_turntable tms_arch fms_pedestal fms_pitch_yoke \
            fms_yaw_frame fms_roll_table missile; do
    openscad -o "stl/${part}.stl" -D "MODE=\"${part}\"" acutronic_5axis.scad
done
```
Render a single part interactively: `openscad acutronic_5axis.scad` and edit `MODE` at the top.

**Critical tunables at top of the .scad file** (do not change casually — downstream renderers and the BOM assume them):
- `SCALE_DENOM = 18` — scale ratio. Changing this rescales the whole model.
- `SERVO_W/L/H/HORN_D/SHAFT_D` — sized for Dynamixel XL330-M288. Change only if swapping servo family (e.g. SCS0009, STS3032).
- `BRG_OD/ID/T` — sized for MR105ZZ (5×10×4 mm). Change if swapping bearings.
- `BASE_H = 40` — bedplate cabinet height. Tall enough for the ribbed box-girder silhouette in the reference video.
- `AXIS_INTERSECT_Z = 130` — height of the common 5-axis intersection point. Slightly tall vs strict 1:18 scaling for visual proportion. Many other dimensions (`PED_H` via `PED_NECK_H`) are derived from this; treat it as load-bearing.

## Renderers (Python, matplotlib + trimesh)

`render_assembly.py` produces the assembled preview; `render_parts.py` produces the parts grid and exploded view. Both load from `STL_DIR` and write to `OUT_DIR`.

Both scripts now resolve `STL_DIR` and `OUT_DIR` relative to the script file (`HERE = Path(__file__).resolve().parent`), so they run cleanly from any CWD as long as `stl/` and `renders/` sit alongside them.

**Constants are duplicated between the .scad source and the Python renderers** (`BASE_H`, `PED_SEPARATION`, `AXIS_INTERSECT_Z`, `FMS_YAW_T`, `FMS_ROLL_T`). When changing any of these in `acutronic_5axis.scad`, update the matching values in `render_assembly.py` and `render_parts.py` or the rendered preview will desync from the actual STLs.

The right pedestal is produced by mirroring the left pedestal STL on X (`np.diag([-1, 1, 1, 1])`) — there is only one `fms_pedestal.stl` in the export set.

## Drive system architecture (for future control + viz code)

When implementing the planned `control/` (Python, Dynamixel SDK) or `viz/` (Three.js + WebSerial) modules per `DRIVE_SYSTEM.md`:

- Servo IDs are assigned 1–5 in this fixed order: TMS_AZ=1, TMS_EL=2, FMS_PITCH=3, FMS_YAW=4, FMS_ROLL=5. Treat this as canonical across both the Python control loop and the JS visualization kinematics.
- XL330 uses 4096 ticks per revolution, 2048 = center; addresses `ADDR_GOAL_POSITION = 116` and `ADDR_PRESENT_POSITION = 132` (Protocol 2.0, 1 Mbaud).
- The control loop runs at ~100 Hz on the laptop: bulk-write goals → bulk-read positions → update viz with **measured** angles (not commanded). The closed-loop "measured-angle mirror" *is* the HWIL demo — preserve it through any refactor.
- "Interactive mode" relies on putting the affected servo into current-control with zero current (or position-with-compliance) so an attendee can hand-rotate it while it still reports position. Don't replace this with stiff position-hold.

## Color palette (Carco/Acutronic heritage — locked)

Both renderers and the .scad use this palette; if you add new geometry, match it.
- TMS arch + missile: `#C72E22` (Carco red)
- FMS pedestals + pitch yoke: `#6890B3` (FMS blue)
- FMS yaw frame: `#85A5C8` (lighter blue)
- FMS roll table: `#F2C71A` (yellow)
- Base: `#B8B8B8` (industrial grey)
