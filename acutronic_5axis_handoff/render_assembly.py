"""
Render the assembled Acutronic 5-axis model from STL files using matplotlib's
3D engine. Each part gets its assembly transform and Carco/Acutronic color.

This produces a single PNG showing the full assembled desktop model in its
heritage color scheme.
"""

import numpy as np
import trimesh
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from pathlib import Path

HERE = Path(__file__).resolve().parent
STL_DIR = HERE / "stl"
OUT = HERE / "renders" / "assembly.png"
OUT.parent.mkdir(parents=True, exist_ok=True)

# Same constants as the .scad file (must stay in sync with acutronic_5axis.scad)
BASE_H = 40
PED_SEPARATION = 110
PED_W = 38
AXIS_INTERSECT_Z = 130
TMS_ARCH_BOT_Z = AXIS_INTERSECT_Z - 75
FMS_YAW_T = 14
FMS_ROLL_T = 10

# Carco / Acutronic heritage palette (matches the .scad file)
COLORS = {
    "base":           "#516F8F",   # bedplate cabinet — deep blue
    "tms_turntable":  "#A8A8A8",
    "tms_arch":       "#C72E22",   # Carco red
    "fms_pedestal":   "#6890B3",   # FMS blue
    "fms_pitch_yoke": "#6890B3",
    "fms_yaw_frame":  "#85A5C8",   # slightly lighter
    "fms_roll_table": "#F2C71A",   # yellow
    "missile":        "#C72E22",
}


def transform_matrix(translate=(0, 0, 0), rotate_deg=(0, 0, 0)):
    """Build a 4x4 transform matrix from translate + Euler rotation (XYZ)."""
    rx, ry, rz = np.deg2rad(rotate_deg)
    cx, sx = np.cos(rx), np.sin(rx)
    cy, sy = np.cos(ry), np.sin(ry)
    cz, sz = np.cos(rz), np.sin(rz)
    Rx = np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])
    Ry = np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])
    Rz = np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
    R = Rz @ Ry @ Rx
    M = np.eye(4)
    M[:3, :3] = R
    M[:3, 3] = translate
    return M


# Each part: (stl_name, translate, rotate, mirror_x_flag)
parts = [
    ("base.stl",           (0, 0, 0),                              (0, 0, 0), False),
    ("tms_turntable.stl",  (0, 0, BASE_H),                         (0, 0, 0), False),
    ("tms_arch.stl",       (0, 0, BASE_H + 6),                     (0, 0, 0), False),
    ("fms_pedestal.stl",   (-110/2, 0, BASE_H + 6),                (0, 0, 0), False),
    ("fms_pedestal.stl",   ( 110/2, 0, BASE_H + 6),                (0, 0, 0), True),
    ("fms_pitch_yoke.stl", (0, 0, AXIS_INTERSECT_Z),               (0, 0, 0), False),
    ("fms_yaw_frame.stl",  (0, 0, AXIS_INTERSECT_Z),               (0, 0, 0), False),
    ("fms_roll_table.stl", (0, FMS_YAW_T/2 + 2, AXIS_INTERSECT_Z), (-90, 0, 0), False),
    ("missile.stl",        (0, FMS_YAW_T/2 + FMS_ROLL_T + 5, AXIS_INTERSECT_Z), (-90, 0, 0), False),
]

fig = plt.figure(figsize=(14, 11), facecolor="white")
ax = fig.add_subplot(111, projection="3d")
ax.set_facecolor("white")

all_verts = []

for stl_name, t, r, mirror in parts:
    path = STL_DIR / stl_name
    if not path.exists():
        print(f"missing {path}")
        continue
    m = trimesh.load(str(path))
    if mirror:
        m.apply_transform(np.diag([-1, 1, 1, 1]))
    M = transform_matrix(t, r)
    m.apply_transform(M)

    color_key = stl_name.replace(".stl", "")
    color = COLORS.get(color_key, "#888888")

    # Build the polygon collection
    tris = m.triangles  # (n, 3, 3)
    poly = Poly3DCollection(tris, facecolors=color, edgecolors=(0, 0, 0, 0.08),
                            linewidths=0.15, alpha=1.0)
    ax.add_collection3d(poly)
    all_verts.append(m.vertices)
    print(f"  added {stl_name:25s} {len(tris):5d} tris  color={color}")

# Set bounds based on actual geometry
allv = np.vstack(all_verts)
mn, mx = allv.min(axis=0), allv.max(axis=0)
ctr = (mn + mx) / 2
span = (mx - mn).max() * 0.55
ax.set_xlim(ctr[0] - span, ctr[0] + span)
ax.set_ylim(ctr[1] - span, ctr[1] + span)
ax.set_zlim(0, ctr[2] + span)

ax.set_xlabel("X (mm)")
ax.set_ylabel("Y (mm)")
ax.set_zlabel("Z (mm)")
ax.set_box_aspect([1, 1, 1])
ax.view_init(elev=18, azim=-58)
ax.set_title(
    "Acutronic S-595R-5E  —  1:18 desktop model\n"
    f"Footprint: {mx[0]-mn[0]:.0f} × {mx[1]-mn[1]:.0f} × {mx[2]-mn[2]:.0f} mm",
    fontsize=13, pad=14
)

# Subtle grid
ax.grid(True, alpha=0.2)
ax.xaxis.pane.set_alpha(0.05)
ax.yaxis.pane.set_alpha(0.05)
ax.zaxis.pane.set_alpha(0.05)

plt.tight_layout()
plt.savefig(OUT, dpi=130, bbox_inches="tight", facecolor="white")
print(f"\nSaved {OUT}  size={OUT.stat().st_size} bytes")
