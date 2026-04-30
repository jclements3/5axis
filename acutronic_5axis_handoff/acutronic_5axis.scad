// =============================================================================
// ACUTRONIC S-595R-5E 5-AXIS FLIGHT MOTION SIMULATOR
// Desktop scale model, 1:18, parametric, designed for Dynamixel XL330 servos
// =============================================================================
//
// USAGE:
//   1. Set MODE below to render a specific part (e.g. "tms_arch")
//   2. Press F6 to render, then File > Export > STL
//   3. Or run from command line:
//        openscad -o tms_arch.stl -D 'MODE="tms_arch"' acutronic_5axis.scad
//
// Each part has tag/socket geometry sized for XL330 horns; see fasteners
// section at the bottom for screw + bearing positions.
//
// All dimensions in mm. Real machine envelope 5842 x 2438 x 4623 mm.
// At 1:18, the assembled model is 325 x 135 x 257 mm.
// =============================================================================

// -------- WHICH PART TO RENDER --------
// Options: "all", "base", "tms_arch", "tms_yoke",
//          "fms_pedestal", "fms_pitch_yoke", "fms_yaw_frame",
//          "fms_roll_table", "missile", "exploded"
MODE = "all";

// -------- GLOBAL SCALE --------
SCALE_DENOM = 18;        // 1:18 scale

// -------- SERVO: DYNAMIXEL XL330-M288 --------
// Body envelope: 20 x 34 x 26 mm (W x L x H), horn dia ~20 mm
SERVO_W       = 20.0;
SERVO_L       = 34.0;
SERVO_H       = 26.0;
SERVO_HORN_D  = 20.0;
SERVO_HORN_H  = 3.0;
SERVO_SHAFT_D = 5.0;
SERVO_SHAFT_H = 2.5;
SERVO_HOLE_D  = 2.2;     // M2 clearance
SERVO_BACK_BOSS_D = 7.0;
SERVO_FRONT_FACE_INSET = 7.0;  // horn face is offset from body centerline

// -------- BEARING (MR105ZZ for low-load gimbal pivots) --------
BRG_OD = 10.0;
BRG_ID = 5.0;
BRG_T  = 4.0;

// -------- COLORS (Carco/Acutronic heritage palette) --------
// The real S-595R-5E in the reference video has a deep saturated blue
// cabinet/bedplate, not a neutral grey. Heritage paint runs from the cabinet
// up through the FMS structure (slightly lighter for the inner yaw frame).
COLOR_RED       = [0.78, 0.18, 0.13];   // Carco arch red
COLOR_BLUE_DARK = [0.32, 0.46, 0.62];   // bedplate cabinet — deepest blue
COLOR_BLUE      = [0.40, 0.55, 0.70];   // FMS structure blue
COLOR_BLUE_LT   = [0.50, 0.65, 0.78];   // middle yaw frame
COLOR_YELLOW    = [0.95, 0.78, 0.10];   // inner roll table
COLOR_GREY      = [0.72, 0.72, 0.72];   // hardware / trunnion caps
COLOR_SILVER    = [0.85, 0.85, 0.88];   // raw machined surfaces
COLOR_BLACK     = [0.12, 0.12, 0.12];

// -------- KEY MODEL DIMENSIONS (1:18 scaled) --------
BASE_L          = 325;   // 5842 mm / 18
BASE_W          = 135;   // 2438 mm / 18
BASE_H          = 40;    // bedplate cabinet height — tall ribbed box girder
AXIS_INTERSECT_Z = 130;  // common 5-axis intersection height (slightly tall vs strict 1:18 for visual proportion)

// Bedplate cabinet detail
BASE_RIB_COUNT  = 6;     // vertical buttress ribs along front+back faces
BASE_RIB_T      = 5;     // rib thickness
BASE_RIB_PROUD  = 5;     // how far each rib stands proud of the cabinet wall
BASE_FOOT_H     = 4;     // height of the leveling-foot pads
BASE_FOOT_INSET = 14;    // foot inset from cabinet edges

// FMS pedestal block (the chunky cast-iron sides).
// Real-machine architecture: pedestals carry trunnions at their TOP, with the
// FMS gimbal cluster suspended between them at axis-intersect height. So the
// pedestals only extend up to ~75% of the intersect height; the trunnion
// centerline sits at AXIS_INTERSECT_Z and the pitch yoke hangs at that height.
PED_W = 38;
PED_D = 60;
PED_NECK_H = 18;         // distance from top of pedestal block up to trunnion centerline
PED_H = AXIS_INTERSECT_Z - BASE_H - 6 - PED_NECK_H;
PED_SEPARATION = 110;     // distance between pedestal centers (must clear pitch yoke OD)

// FMS pitch yoke (outer ring) - octagonal
FMS_PITCH_OD = 86;
FMS_PITCH_ID = 64;
FMS_PITCH_T  = 16;       // thickness in pitch axis direction

// FMS yaw frame (middle, octagonal, sits inside pitch yoke)
FMS_YAW_OD   = 56;
FMS_YAW_ID   = 38;
FMS_YAW_T    = 14;

// FMS roll table (yellow disc, holds missile)
FMS_ROLL_OD  = 30;
FMS_ROLL_T   = 10;

// Missile UUT
MISSILE_D    = 14;
MISSILE_L    = 35;
MISSILE_NOSE = 10;       // conical nose length

// TMS outer arch (red U) — must clear the pedestals (PED_SEPARATION wide)
// plus the trunnion bosses (~14mm extra each side).
// The real arch has a rounded/chamfered cross-section that swells at the
// bottom trunnions and tapers toward the top corners. We model this with a
// wider trunnion zone, a thicker base, and rounded edges throughout.
TMS_ARCH_SPAN     = 200;   // outside-to-outside width across the U
TMS_ARCH_INNER    = 170;   // clearance gap that fits over FMS pedestals + bosses
TMS_ARCH_T        = 16;    // member cross-section width (X axis at base)
TMS_ARCH_T_TOP    = 13;    // top crossbar member is slightly slimmer
TMS_ARCH_DEPTH    = 22;    // member depth (Y axis) — deeper than wide for stiffness look
TMS_ARCH_FILLET   = 4;     // corner radius on the cross-section
TMS_ARCH_TOP_Z    = AXIS_INTERSECT_Z + 65;  // top of arch above intersection
TMS_ARCH_BOT_Z    = 0;      // bottom of arch sits on turntable
TMS_TRUNNION_D    = 22;     // boss where arch pivots on base
TMS_TOP_HUB_W     = 38;     // central top hub plate (visible in video)
TMS_TOP_HUB_D     = 30;
TMS_TOP_HUB_H     = 6;

// TMS yoke (the rotating ring at top of arch, holds the FMS via elevation pivot)
// In our simplified model, FMS pedestals sit on a turntable that's part of the
// TMS azimuth axis. Elevation rotates the trunnions on the side of the arch.

$fn = 64;  // smoothness for circles

// =============================================================================
// HELPER MODULES
// =============================================================================

// Octagonal ring (extruded) — characteristic Acutronic gimbal shape
module octagon_ring(od, id, h) {
    linear_extrude(height = h, center = true) {
        difference() {
            circle(d = od, $fn = 8);
            circle(d = id, $fn = 8);
        }
    }
}

// Octagonal solid disc
module octagon_disc(od, h) {
    linear_extrude(height = h, center = true)
        circle(d = od, $fn = 8);
}

// 2D rounded rectangle (used for arch + bedplate cross-sections)
module rounded_rect_2d(w, d, r) {
    offset(r = r) offset(r = -r)
        square([w, d], center = true);
}

// Rounded-rectangle prism — chamfered/filleted cross-section bar.
// Centered on its centroid in all three axes, so rotations behave predictably.
// Spans w in X (-w/2..w/2), d in Y (-d/2..d/2), h in Z (-h/2..h/2).
module rounded_bar(w, d, h, r) {
    linear_extrude(height = h, center = true)
        rounded_rect_2d(w, d, r);
}

// Vertical buttress rib for the bedplate front/back faces.
// Sits proud of an imaginary wall along Y=0; tapers narrower at the top.
module bedplate_rib(h, t, proud, taper = 0.35) {
    // Trapezoid: full-width at bottom, narrower at top
    linear_extrude(height = t, center = true) {
        polygon(points = [
            [0, 0],
            [proud, 0],
            [proud * (1 - taper * 0.5), h * 0.55],
            [proud * (1 - taper), h],
            [0, h]
        ]);
    }
}

// Leveling foot pad — slight overlap into the cabinet to keep manifold
module foot_pad() {
    cylinder(d = 8, h = BASE_FOOT_H + 0.4);
}

// XL330 servo body (visualization only; not printed, for reference assembly)
module xl330_body() {
    color(COLOR_BLACK)
    union() {
        // Main body
        translate([0, 0, SERVO_H/2])
            cube([SERVO_W, SERVO_L, SERVO_H], center = true);
        // Front horn boss
        translate([0, SERVO_FRONT_FACE_INSET, SERVO_H/2])
            rotate([90, 0, 0])
                cylinder(d = SERVO_HORN_D, h = SERVO_HORN_H);
        // Output shaft
        translate([0, SERVO_FRONT_FACE_INSET + SERVO_HORN_H, SERVO_H/2])
            rotate([90, 0, 0])
                cylinder(d = SERVO_SHAFT_D, h = SERVO_SHAFT_H);
    }
}

// Negative cutout for servo body — call inside difference()
module xl330_cutout() {
    union() {
        // Body pocket (slightly oversized for fit)
        translate([0, 0, SERVO_H/2])
            cube([SERVO_W + 0.4, SERVO_L + 0.4, SERVO_H + 0.4], center = true);
        // Front clearance for horn
        translate([0, SERVO_FRONT_FACE_INSET, SERVO_H/2])
            rotate([90, 0, 0])
                cylinder(d = SERVO_HORN_D + 1, h = 10);
        // Cable exit slot at back
        translate([0, -SERVO_L/2 - 5, SERVO_H/2])
            cube([6, 12, 4], center = true);
    }
}

// Bearing pocket — call inside difference()
module bearing_pocket(depth = BRG_T + 0.5) {
    cylinder(d = BRG_OD + 0.2, h = depth);
}

// M2 heat-set insert hole (3.5 mm dia, 4 mm deep is standard)
module m2_insert_hole(depth = 4) {
    cylinder(d = 3.5, h = depth);
}

// =============================================================================
// PART 1: BEDPLATE CABINET (blue, ribbed box girder)
// =============================================================================
// Real machine: a heavy welded blue box girder that occupies most of the lower
// half of the silhouette, with regularly spaced vertical buttress ribs along
// its long faces and visible leveling-foot pads at the bottom corners.
module part_base() {
    // Spacing between ribs along the front+back faces. We center one rib at
    // each end and distribute the rest evenly so neither pedestal nor the
    // turntable boss collides with a rib above the centerline.
    rib_spacing = (BASE_L - 2 * 18) / (BASE_RIB_COUNT - 1);
    color(COLOR_BLUE_DARK) {
        difference() {
            union() {
                // Main cabinet box (sits on the foot pads, raised by BASE_FOOT_H)
                translate([0, 0, BASE_FOOT_H + (BASE_H - BASE_FOOT_H) / 2])
                    cube([BASE_L, BASE_W, BASE_H - BASE_FOOT_H], center = true);

                // Vertical buttress ribs along the FRONT face (+Y).
                // Translate slightly into the cabinet to avoid coincident faces.
                for (i = [0:BASE_RIB_COUNT-1]) {
                    x = -BASE_L/2 + 18 + i * rib_spacing;
                    translate([x, BASE_W/2 - 0.4, BASE_FOOT_H])
                        rotate([90, 0, 0])
                            rotate([0, 90, 0])
                                bedplate_rib(BASE_H - BASE_FOOT_H,
                                             BASE_RIB_T, BASE_RIB_PROUD);
                }
                // Vertical buttress ribs along the BACK face (-Y), mirrored
                for (i = [0:BASE_RIB_COUNT-1]) {
                    x = -BASE_L/2 + 18 + i * rib_spacing;
                    translate([x, -BASE_W/2 + 0.4, BASE_FOOT_H])
                        rotate([-90, 0, 0])
                            rotate([0, 90, 0])
                                bedplate_rib(BASE_H - BASE_FOOT_H,
                                             BASE_RIB_T, BASE_RIB_PROUD);
                }

                // Foot pads — four corners
                for (xs = [-1, 1], ys = [-1, 1])
                    translate([xs * (BASE_L/2 - BASE_FOOT_INSET),
                               ys * (BASE_W/2 - BASE_FOOT_INSET), 0])
                        foot_pad();
                // Mid-length feet on the long sides (6 feet total)
                for (ys = [-1, 1])
                    translate([0, ys * (BASE_W/2 - BASE_FOOT_INSET), 0])
                        foot_pad();

                // TMS azimuth turntable mounting boss (round, sits flush on top)
                translate([0, 0, BASE_H - 0.01])
                    cylinder(d = 100, h = 4);
            }
            // Recess for TMS azimuth servo at center, fed up from below
            translate([0, 0, BASE_H - 1])
                cylinder(d = SERVO_HORN_D + 1, h = 6);
            // Cable management slot from center to rear edge (top of cabinet)
            translate([0, -BASE_W/2 + 8, BASE_H - 1])
                cube([8, 30, 4], center = true);
            // Acutronic nameplate recess (front edge of top face)
            translate([0, BASE_W/2 - 12, BASE_H - 1])
                cube([60, 8, 1.5], center = true);
        }
    }
}

// =============================================================================
// PART 2: TMS AZIMUTH TURNTABLE (the rotating disc that carries everything)
// =============================================================================
module part_tms_turntable() {
    color(COLOR_GREY) {
        difference() {
            union() {
                cylinder(d = 95, h = 6);
                // Arch mounting pads on left/right
                for (xs = [-1, 1])
                    translate([xs * 38, 0, 0])
                        cylinder(d = TMS_TRUNNION_D + 6, h = 10);
            }
            // Center hole for servo horn
            translate([0, 0, -1])
                cylinder(d = SERVO_HORN_D + 0.3, h = 4);
            // Arch trunnion holes (for elevation servo on one side, bearing on other)
            translate([-38, 0, 5])
                rotate([0, 90, 0])
                    cylinder(d = BRG_OD + 0.2, h = 5);
            translate([38 - 5, 0, 5])
                rotate([0, 90, 0])
                    cylinder(d = BRG_OD + 0.2, h = 5);
            // M2 mounting holes for servo horn
            for (a = [0, 90, 180, 270])
                rotate([0, 0, a]) translate([7, 0, -1])
                    cylinder(d = 2.2, h = 8);
        }
    }
}

// =============================================================================
// PART 3: TMS RED ARCH (the iconic U-shaped fork)
// =============================================================================
// Members are rounded-rectangle bars that swell into a wider trunnion zone at
// the base and merge at the top corners through generous fillets, plus a
// rectangular hub plate at the centre top — matching the reference video.
module part_tms_arch() {
    H = TMS_ARCH_TOP_Z - TMS_ARCH_BOT_Z;
    base_swell_h = 28;          // height over which the upright swells at the base
    base_w_extra = 8;            // additional X width near the trunnion
    base_d_extra = 6;            // additional Y depth near the trunnion
    upright_w = TMS_ARCH_T;
    upright_d = TMS_ARCH_DEPTH;

    color(COLOR_RED) {
        difference() {
            union() {
                // ---- Two vertical uprights (rounded rectangle cross-section) ----
                for (xs = [-1, 1]) {
                    x_center = xs * (TMS_ARCH_SPAN/2 - upright_w/2);
                    upright_h = H - base_swell_h - upright_w + 0.2;
                    // Main slender upright above the swell zone
                    translate([x_center, 0, base_swell_h + upright_h/2])
                        rounded_bar(upright_w, upright_d,
                                    upright_h, TMS_ARCH_FILLET);
                    // Tapered swell at the bottom (hull from wide bottom to slim top)
                    hull() {
                        translate([x_center, 0, 0.05])
                            rounded_bar(upright_w + base_w_extra,
                                        upright_d + base_d_extra,
                                        0.1, TMS_ARCH_FILLET + 1);
                        translate([x_center, 0, base_swell_h - 0.05])
                            rounded_bar(upright_w, upright_d, 0.1,
                                        TMS_ARCH_FILLET);
                    }
                }

                // ---- Top crossbar (slightly slimmer member) ----
                // Spans between the inside faces of the two top corners.
                crossbar_len = TMS_ARCH_SPAN - upright_w * 2 + upright_w; // overlap into uprights
                translate([0, 0, H - TMS_ARCH_T_TOP/2])
                    rotate([0, 90, 0])
                        rounded_bar(TMS_ARCH_T_TOP, upright_d,
                                    crossbar_len, TMS_ARCH_FILLET);

                // ---- Top corner fillets (sphere blends between upright + crossbar) ----
                for (xs = [-1, 1])
                    translate([xs * (TMS_ARCH_SPAN/2 - upright_w/2), 0,
                               H - upright_w/2])
                        rotate([90, 0, 0])
                            cylinder(d = upright_d, h = upright_d,
                                     center = true, $fn = 32);

                // ---- Trunnion bosses (bottom outboard of each upright) ----
                // These hold the elevation pivots on the turntable.
                for (xs = [-1, 1])
                    translate([xs * (TMS_ARCH_SPAN/2 - upright_w/2),
                               0, upright_w/2 + 4])
                        rotate([0, 90, 0])
                            cylinder(d = TMS_TRUNNION_D,
                                     h = upright_w + base_w_extra + 2,
                                     center = true);

                // ---- Inner elevation hubs (carry the FMS pitch axis ends) ----
                for (xs = [-1, 1])
                    translate([xs * (TMS_ARCH_SPAN/2 - upright_w * 1.2),
                               0, H / 2])
                        rotate([0, 90, 0])
                            cylinder(d = 26, h = upright_w * 0.8,
                                     center = true);

                // ---- Top centre hub plate (visible in reference video) ----
                // Sits ON TOP of the crossbar at the very peak of the arch.
                translate([0, 0, H - 0.5])
                    rounded_bar(TMS_TOP_HUB_W, TMS_TOP_HUB_D,
                                TMS_TOP_HUB_H, 3);
            }

            // ---- Bores ----
            // Trunnion shaft holes (bottom outboard)
            for (xs = [-1, 1])
                translate([xs * (TMS_ARCH_SPAN/2), 0, upright_w/2 + 4])
                    rotate([0, 90, 0])
                        cylinder(d = SERVO_SHAFT_D + 0.3,
                                 h = upright_w * 6, center = true);
            // Inner elevation hub bearing bores
            for (xs = [-1, 1])
                translate([xs * (TMS_ARCH_SPAN/2 - upright_w * 2.5),
                           0, H / 2])
                    rotate([0, 90, 0])
                        cylinder(d = BRG_OD + 0.2,
                                 h = upright_w * 2, center = true);
        }
    }
}

// =============================================================================
// PART 4: FMS PEDESTAL (chunky cast-iron blue side support, x2)
// =============================================================================
// Real pedestals are tall stepped blocks with a vertical rib down the centre
// front face and a generous trunnion boss at the top. We model the body in
// three vertically stacked rounded blocks (wide foot → slimmer mid → cap),
// with a proud central rib and the trunnion boss at the cap.
module part_fms_pedestal(mirrored = false) {
    NECK_H    = PED_NECK_H;   // top of pedestal block to trunnion centerline
    foot_h    = PED_H * 0.32;
    mid_h     = PED_H * 0.50;
    cap_h     = PED_H - foot_h - mid_h;

    foot_w    = PED_W;
    foot_d    = PED_D;
    mid_w     = PED_W * 0.85;
    mid_d     = PED_D * 0.78;
    cap_w     = PED_W * 0.78;
    cap_d     = PED_D * 0.66;

    rib_w     = PED_W * 0.28;
    rib_proud = 3;            // how far the central rib stands out of the front face
    rib_h     = PED_H * 0.78;

    color(COLOR_BLUE) {
        difference() {
            union() {
                // Stepped block silhouette — three stacked rounded rectangles
                translate([0, 0, foot_h/2])
                    rounded_bar(foot_w, foot_d, foot_h, 3);
                translate([0, 0, foot_h + mid_h/2 - 0.01])
                    rounded_bar(mid_w, mid_d, mid_h, 3);
                translate([0, 0, foot_h + mid_h + cap_h/2 - 0.01])
                    rounded_bar(cap_w, cap_d, cap_h, 3);

                // Vertical centre rib on the FRONT face (+Y).
                // Rises from low on the foot to just below the cap.
                translate([0, foot_d/2 - 0.4, foot_h * 0.15])
                    rotate([90, 0, 0])
                        rotate([0, 0, 90])
                            linear_extrude(height = rib_proud, center = false)
                                offset(r = 1.5)
                                    offset(r = -1.5)
                                        square([rib_h, rib_w],
                                               center = false);
                // Mirror the rib on the BACK face for symmetry
                translate([0, -foot_d/2 + 0.4, foot_h * 0.15])
                    rotate([-90, 0, 0])
                        rotate([0, 0, 90])
                            linear_extrude(height = rib_proud, center = false)
                                offset(r = 1.5)
                                    offset(r = -1.5)
                                        square([rib_h, rib_w],
                                               center = false);

                // Neck rising from cap up to the trunnion centerline
                translate([0, 0, PED_H + NECK_H/2])
                    rounded_bar(cap_w, cap_d * 0.85, NECK_H, 3);

                // Trunnion boss — the chunky horizontal cylinder at the top
                // pointing inboard (positive X for left pedestal, mirrored at
                // assembly time for right pedestal).
                translate([0, 0, PED_H + NECK_H])
                    rotate([0, 90, 0])
                        cylinder(d = 30, h = PED_W * 1.0, center = true);
                // Hub face plate on the inboard side (slightly larger ring)
                translate([PED_W * 0.45, 0, PED_H + NECK_H])
                    rotate([0, 90, 0])
                        cylinder(d = 34, h = 4);
            }
            // Pitch axis bore
            translate([0, 0, PED_H + NECK_H])
                rotate([0, 90, 0])
                    cylinder(d = BRG_OD + 0.2, h = PED_W + 6, center = true);
            // Servo pocket on outer face (only one pedestal carries the servo;
            // the mirrored partner gets a bearing pocket instead)
            if (!mirrored) {
                translate([-PED_W/2 + SERVO_H/2 - 1, 0, PED_H + NECK_H])
                    rotate([0, 90, 0])
                        rotate([0, 0, 90])
                            xl330_cutout();
            } else {
                translate([-PED_W/2 + 1, 0, PED_H + NECK_H])
                    rotate([0, 90, 0])
                        bearing_pocket();
            }
            // Lightening pockets on the side faces (cast-iron core-out look)
            for (zs = [0.30, 0.65])
                translate([0, 0, PED_H * zs])
                    rotate([90, 0, 0])
                        cylinder(d = 14, h = PED_D + 6, center = true);
        }
    }
}

// =============================================================================
// PART 5: FMS PITCH YOKE (outer blue octagonal ring)
// =============================================================================
// Orientation: the ring stands vertically in the X-Z plane with its bore axis
// along +Y (facing forward toward the viewer / missile direction). Pitch axis
// is X (horizontal trunnions to the pedestals); yaw axis is Z (top + bottom
// arms inside the ring carry the yaw frame stubs).
//
// Front-face detail follows the reference video: a recessed inner bearing
// face, a raised central hub, and 8 radial spokes from the hub out to each
// octagon vertex, raised proud of both front and back faces.
module part_fms_pitch_yoke() {
    spoke_proud_h = 3.5;
    spoke_w       = 6;
    hub_id        = FMS_PITCH_ID + 6;     // recessed inner-bore visible diameter
    hub_od        = FMS_PITCH_ID + 18;    // raised central hub outer diameter

    color(COLOR_BLUE) {
        difference() {
            union() {
                // ---- Main octagonal ring body, axis along Y ----
                rotate([90, 0, 0])
                    octagon_ring(FMS_PITCH_OD, FMS_PITCH_ID, FMS_PITCH_T);

                // ---- Raised central hub on the FRONT face (+Y) ----
                translate([0, FMS_PITCH_T/2 - 0.4, 0])
                    rotate([90, 0, 0])
                        linear_extrude(height = spoke_proud_h)
                            difference() {
                                circle(d = hub_od, $fn = 64);
                                circle(d = hub_id, $fn = 64);
                            }
                // ---- Raised central hub on the BACK face (-Y) ----
                translate([0, -FMS_PITCH_T/2 + 0.4, 0])
                    rotate([-90, 0, 0])
                        linear_extrude(height = spoke_proud_h)
                            difference() {
                                circle(d = hub_od, $fn = 64);
                                circle(d = hub_id, $fn = 64);
                            }

                // ---- 8 radial spokes on each face, hub → octagon vertex ----
                for (a = [0:45:359]) {
                    // Front face spokes
                    rotate([0, a + 22.5, 0])  // rotate about Y so spokes lie in XZ
                        translate([(hub_od/2 + FMS_PITCH_OD/2)/2,
                                   FMS_PITCH_T/2 + spoke_proud_h/2 - 0.4,
                                   0])
                            cube([FMS_PITCH_OD/2 - hub_od/2 + 6,
                                  spoke_proud_h + 0.4,
                                  spoke_w], center = true);
                    // Back face spokes
                    rotate([0, a + 22.5, 0])
                        translate([(hub_od/2 + FMS_PITCH_OD/2)/2,
                                   -FMS_PITCH_T/2 - spoke_proud_h/2 + 0.4,
                                   0])
                            cube([FMS_PITCH_OD/2 - hub_od/2 + 6,
                                  spoke_proud_h + 0.4,
                                  spoke_w], center = true);
                }

                // ---- Trunnion stubs left/right (pitch axis to pedestals) ----
                for (xs = [-1, 1])
                    translate([xs * (FMS_PITCH_OD/2 - 1), 0, 0])
                        rotate([0, 90, 0])
                            cylinder(d = 18, h = 16, center = true);

                // ---- Inner-axis support arms top + bottom (carry yaw frame) ----
                for (zs = [-1, 1])
                    translate([0, 0, zs * FMS_PITCH_ID/2 * 0.92])
                        cube([22, FMS_PITCH_T, 5], center = true);
            }
            // Bores in trunnion stubs (one for servo shaft, one for bearing)
            translate([-FMS_PITCH_OD/2, 0, 0])
                rotate([0, 90, 0])
                    cylinder(d = SERVO_SHAFT_D + 0.3, h = 30, center = true);
            translate([FMS_PITCH_OD/2, 0, 0])
                rotate([0, 90, 0])
                    cylinder(d = BRG_OD + 0.2, h = 30, center = true);
            // Yaw axis pivot holes in arms (top and bottom)
            for (zs = [-1, 1])
                translate([0, 0, zs * FMS_PITCH_ID/2 * 0.92])
                    cylinder(d = BRG_OD + 0.2, h = 8, center = true);
        }
    }
}

// =============================================================================
// PART 6: FMS YAW FRAME (middle blue octagonal ring, slightly lighter)
// =============================================================================
// In the reference video the yaw frame has more 3D presence than a flat ring:
// the front face is dished/recessed around the roll-table cavity, with a
// chamfered outer rim. We model this as an octagonal ring with a wider front
// rim that steps down toward a cup-shaped recess holding the yellow roll
// table. Yaw axis is Z (top/bottom stubs); roll axis is Y (front-back).
module part_fms_yaw_frame() {
    rim_proud = 3;            // chamfered outer rim proud of base thickness
    cup_d     = FMS_YAW_ID + 6;
    cup_depth = 4;

    color(COLOR_BLUE_LT) {
        difference() {
            union() {
                // Base octagonal ring, axis along Y
                rotate([90, 0, 0])
                    octagon_ring(FMS_YAW_OD, FMS_YAW_ID, FMS_YAW_T);

                // Chamfered raised outer rim on the FRONT face (+Y).
                // Implemented as a thin octagonal collar with a tapered step.
                translate([0, FMS_YAW_T/2 - 0.3, 0])
                    rotate([-90, 0, 0])
                        linear_extrude(height = rim_proud, scale = 0.92)
                            difference() {
                                circle(d = FMS_YAW_OD, $fn = 8);
                                circle(d = FMS_YAW_ID + 8, $fn = 8);
                            }

                // Top/bottom yaw axis stubs (pivot inside pitch yoke arms)
                for (zs = [-1, 1])
                    translate([0, 0, zs * FMS_YAW_OD/2])
                        cylinder(d = 14, h = 8, center = true);

                // Roll axis trunnion stubs (left/right, carry roll table on +Y)
                for (xs = [-1, 1])
                    translate([xs * FMS_YAW_OD/2 * 0.85, 0, 0])
                        rotate([0, 90, 0])
                            cylinder(d = 14, h = 6, center = true);
            }
            // Yaw axis bores
            translate([0, 0, FMS_YAW_OD/2])
                cylinder(d = SERVO_SHAFT_D + 0.3, h = 12, center = true);
            translate([0, 0, -FMS_YAW_OD/2])
                cylinder(d = BRG_OD + 0.2, h = 12, center = true);
            // Roll axis bore (one side has servo, other has bearing)
            translate([-FMS_YAW_OD/2 * 0.85, 0, 0])
                rotate([0, 90, 0])
                    cylinder(d = SERVO_SHAFT_D + 0.3, h = 16, center = true);
            translate([FMS_YAW_OD/2 * 0.85, 0, 0])
                rotate([0, 90, 0])
                    cylinder(d = BRG_OD + 0.2, h = 16, center = true);

            // Cup-shaped recess on the FRONT face for the roll table to sit in
            translate([0, FMS_YAW_T/2 + rim_proud - cup_depth + 0.01, 0])
                rotate([-90, 0, 0])
                    cylinder(d = cup_d, h = cup_depth + 1);
        }
    }
}

// =============================================================================
// PART 7: FMS ROLL TABLE (yellow disc — the bullseye)
// =============================================================================
module part_fms_roll_table() {
    color(COLOR_YELLOW) {
        difference() {
            union() {
                cylinder(d = FMS_ROLL_OD, h = FMS_ROLL_T);
                // Concentric rings (visual interest, like the real machine)
                translate([0, 0, FMS_ROLL_T])
                    cylinder(d1 = FMS_ROLL_OD, d2 = FMS_ROLL_OD * 0.7, h = 2);
                // Mounting boss for missile
                translate([0, 0, FMS_ROLL_T + 2])
                    cylinder(d = MISSILE_D + 4, h = 3);
            }
            // Center pocket for missile peg
            translate([0, 0, FMS_ROLL_T - 2])
                cylinder(d = 5, h = 8);
            // Roll axis through-hole (drives from one side via yaw frame trunnion)
            translate([0, 0, -1])
                cylinder(d = SERVO_SHAFT_D + 0.3, h = FMS_ROLL_T + 2);
            // Fastener pattern (decorative + functional)
            for (a = [0:60:359])
                rotate([0, 0, a])
                    translate([FMS_ROLL_OD * 0.35, 0, FMS_ROLL_T - 1])
                        cylinder(d = 1.5, h = 3);
        }
    }
}

// =============================================================================
// PART 8: MISSILE UUT (red, mounted on roll table)
// =============================================================================
module part_missile() {
    color(COLOR_RED) {
        union() {
            // Body cylinder + nose cone as one continuous solid
            hull() {
                cylinder(d = MISSILE_D, h = 0.1);
                translate([0, 0, MISSILE_L - MISSILE_NOSE])
                    cylinder(d = MISSILE_D, h = 0.1);
            }
            // Nose cone
            translate([0, 0, MISSILE_L - MISSILE_NOSE])
                cylinder(d1 = MISSILE_D, d2 = 0.6, h = MISSILE_NOSE);
            // Mounting peg (goes into roll table)
            translate([0, 0, -4 + 0.01])
                cylinder(d = 4.8, h = 4);
            // Four decorative fins at base — start slightly inside the body
            // to avoid coincident face issues
            for (a = [0, 90, 180, 270])
                rotate([0, 0, a])
                    translate([MISSILE_D/2 - 0.5, 0, 2])
                        linear_extrude(height = 8)
                            polygon([[0, -0.6], [4.5, -0.6], [4.5, 0.6],
                                    [0, 0.6], [0, -0.6]]);
        }
    }
}

// =============================================================================
// MASTER ASSEMBLY (for visualization — shows how parts fit together)
// =============================================================================
module assembly() {
    // Base
    part_base();

    // TMS azimuth turntable (centered on base)
    translate([0, 0, BASE_H])
        part_tms_turntable();

    // TMS red arch (sits on turntable, straddles entire FMS)
    translate([0, 0, BASE_H + 6])
        part_tms_arch();

    // FMS pedestals (two, straddling the FMS pitch axis at ±PED_SEPARATION/2).
    // Left pedestal has the servo, right one has the bearing — mirrored geometry.
    translate([-PED_SEPARATION/2, 0, BASE_H + 6])
        part_fms_pedestal(mirrored = false);
    translate([ PED_SEPARATION/2, 0, BASE_H + 6])
        mirror([1, 0, 0])
            part_fms_pedestal(mirrored = true);

    // FMS pitch yoke (between pedestals at axis intersection)
    translate([0, 0, AXIS_INTERSECT_Z])
        part_fms_pitch_yoke();

    // FMS yaw frame (inside pitch yoke)
    translate([0, 0, AXIS_INTERSECT_Z])
        part_fms_yaw_frame();

    // FMS roll table (on yaw frame's roll trunnion, facing forward)
    translate([0, FMS_YAW_T/2 + 2, AXIS_INTERSECT_Z])
        rotate([-90, 0, 0])
            part_fms_roll_table();

    // Missile (mounted on roll table)
    translate([0, FMS_YAW_T/2 + FMS_ROLL_T + 5, AXIS_INTERSECT_Z])
        rotate([-90, 0, 0])
            part_missile();
}

// =============================================================================
// EXPLODED VIEW (for assembly documentation)
// =============================================================================
module exploded() {
    EX = 60;  // explosion distance
    translate([0, 0, 0]) part_base();
    translate([0, 0, BASE_H + EX*0.3]) part_tms_turntable();
    translate([0, 0, BASE_H + EX*0.8 + TMS_ARCH_BOT_Z]) part_tms_arch();
    for (xs = [-1, 1])
        translate([xs * (PED_SEPARATION/2 + EX*0.4), 0, BASE_H + EX*0.6])
            part_fms_pedestal();
    translate([0, 0, AXIS_INTERSECT_Z + EX*1.2]) part_fms_pitch_yoke();
    translate([0, 0, AXIS_INTERSECT_Z + EX*1.7]) part_fms_yaw_frame();
    translate([0, EX*0.5, AXIS_INTERSECT_Z + EX*2.2])
        rotate([-90, 0, 0]) part_fms_roll_table();
    translate([0, EX*0.5, AXIS_INTERSECT_Z + EX*2.6])
        rotate([-90, 0, 0]) part_missile();
}

// =============================================================================
// MODE DISPATCH
// =============================================================================
if (MODE == "all")              assembly();
else if (MODE == "exploded")    exploded();
else if (MODE == "base")        part_base();
else if (MODE == "tms_turntable") part_tms_turntable();
else if (MODE == "tms_arch")    part_tms_arch();
else if (MODE == "fms_pedestal") part_fms_pedestal();
else if (MODE == "fms_pitch_yoke") part_fms_pitch_yoke();
else if (MODE == "fms_yaw_frame") part_fms_yaw_frame();
else if (MODE == "fms_roll_table") part_fms_roll_table();
else if (MODE == "missile")     part_missile();
else assembly();
