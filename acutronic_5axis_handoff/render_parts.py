"""
Render each part individually as a clean labelled preview, plus a proper
exploded view showing the full assembly stack.
"""

import numpy as np
import trimesh
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from pathlib import Path

HERE = Path(__file__).resolve().parent
STL_DIR = HERE / "stl"
OUT_DIR = HERE / "renders"
OUT_DIR.mkdir(parents=True, exist_ok=True)

COLORS = {
    "base":           "#516F8F",
    "tms_turntable":  "#9C9C9C",
    "tms_arch":       "#C72E22",
    "fms_pedestal":   "#6890B3",
    "fms_pitch_yoke": "#6890B3",
    "fms_yaw_frame":  "#85A5C8",
    "fms_roll_table": "#F2C71A",
    "missile":        "#C72E22",
}

# Real-machine-equivalent labels for each part
LABELS = {
    "base":           "Base plate (grey)",
    "tms_turntable":  "TMS azimuth turntable",
    "tms_arch":       "TMS red arch (elevation axis)",
    "fms_pedestal":   "FMS pedestal (×2, blue)",
    "fms_pitch_yoke": "FMS pitch yoke (outer)",
    "fms_yaw_frame":  "FMS yaw frame (middle)",
    "fms_roll_table": "FMS roll table (yellow)",
    "missile":        "Missile UUT",
}

ROUGH_PRINT_TIME = {
    "base":           "2.5 hr",
    "tms_turntable":  "1.5 hr",
    "tms_arch":       "5 hr (split into 3 pieces)",
    "fms_pedestal":   "2 hr each",
    "fms_pitch_yoke": "1.5 hr",
    "fms_yaw_frame":  "1 hr",
    "fms_roll_table": "0.5 hr",
    "missile":        "0.5 hr",
}


def render_part_grid(parts, ncols=4, out_path="parts_grid.png"):
    nrows = (len(parts) + ncols - 1) // ncols
    fig = plt.figure(figsize=(ncols * 4, nrows * 4), facecolor="white")

    for i, name in enumerate(parts):
        ax = fig.add_subplot(nrows, ncols, i + 1, projection="3d")
        ax.set_facecolor("white")

        path = STL_DIR / f"{name}.stl"
        if not path.exists():
            ax.set_title(f"{name} — missing")
            continue

        m = trimesh.load(str(path))
        # Center on origin
        m.apply_translation(-m.centroid)

        tris = m.triangles
        color = COLORS.get(name, "#888")
        poly = Poly3DCollection(tris, facecolors=color,
                                edgecolors=(0, 0, 0, 0.12),
                                linewidths=0.18, alpha=1.0)
        ax.add_collection3d(poly)

        bb = m.bounds
        span = (bb[1] - bb[0]).max() * 0.62
        ax.set_xlim(-span, span)
        ax.set_ylim(-span, span)
        ax.set_zlim(-span, span)
        ax.set_box_aspect([1, 1, 1])
        ax.view_init(elev=22, azim=-60)
        ax.set_axis_off()

        dim = bb[1] - bb[0]
        title = (f"{LABELS.get(name, name)}\n"
                 f"{dim[0]:.0f}×{dim[1]:.0f}×{dim[2]:.0f} mm  ·  "
                 f"~{ROUGH_PRINT_TIME.get(name, '?')}")
        ax.set_title(title, fontsize=10, pad=4)

    plt.suptitle("Acutronic S-595R-5E desktop model — individual parts (1:18)",
                 fontsize=14, y=0.995)
    plt.tight_layout()
    plt.savefig(OUT_DIR / out_path, dpi=130, bbox_inches="tight",
                facecolor="white")
    print(f"saved {out_path}")
    plt.close()


def render_exploded(out_path="exploded.png"):
    """
    Vertical stack with horizontal offsets to show every part clearly.
    Order from bottom: base, turntable, [pedestals + arch at same level],
    pitch yoke, yaw frame, roll table, missile.
    """
    BASE_H = 40
    PED_SEP = 110
    AXIS_Z = 130
    YAW_T = 14
    ROLL_T = 10

    EXPLODE = 25  # extra vertical separation between layers

    layout = [
        ("base.stl",            (0, 0, 0),                         (0, 0, 0)),
        ("tms_turntable.stl",   (0, 0, BASE_H + EXPLODE),          (0, 0, 0)),
        ("fms_pedestal.stl",    (-PED_SEP/2, 0, BASE_H + 2*EXPLODE), (0, 0, 0)),
        ("fms_pedestal.stl",    ( PED_SEP/2, 0, BASE_H + 2*EXPLODE), (0, 0, 0)),
        ("tms_arch.stl",        (0, 0, BASE_H + 2*EXPLODE),        (0, 0, 0)),
        ("fms_pitch_yoke.stl",  (0, 0, AXIS_Z + 4*EXPLODE),        (0, 0, 0)),
        ("fms_yaw_frame.stl",   (0, 0, AXIS_Z + 5*EXPLODE),        (0, 0, 0)),
        ("fms_roll_table.stl",  (0, 30, AXIS_Z + 6*EXPLODE),       (-90, 0, 0)),
        ("missile.stl",         (0, 30, AXIS_Z + 6.5*EXPLODE),     (-90, 0, 0)),
    ]

    fig = plt.figure(figsize=(11, 14), facecolor="white")
    ax = fig.add_subplot(111, projection="3d")
    ax.set_facecolor("white")

    all_v = []
    for stl, t, r in layout:
        path = STL_DIR / stl
        if not path.exists():
            continue
        m = trimesh.load(str(path))
        # If pedestal and on right, mirror it
        if stl == "fms_pedestal.stl" and t[0] > 0:
            m.apply_transform(np.diag([-1, 1, 1, 1]))

        # Apply rotation
        rx, ry, rz = np.deg2rad(r)
        from numpy import cos, sin
        Rx = np.array([[1,0,0],[0,cos(rx),-sin(rx)],[0,sin(rx),cos(rx)]])
        Ry = np.array([[cos(ry),0,sin(ry)],[0,1,0],[-sin(ry),0,cos(ry)]])
        Rz = np.array([[cos(rz),-sin(rz),0],[sin(rz),cos(rz),0],[0,0,1]])
        R = Rz @ Ry @ Rx
        M = np.eye(4); M[:3,:3] = R; M[:3,3] = t
        m.apply_transform(M)

        key = stl.replace(".stl", "")
        color = COLORS.get(key, "#888")
        tris = m.triangles
        poly = Poly3DCollection(tris, facecolors=color,
                                edgecolors=(0, 0, 0, 0.10),
                                linewidths=0.15, alpha=0.95)
        ax.add_collection3d(poly)
        all_v.append(m.vertices)

    allv = np.vstack(all_v)
    mn, mx = allv.min(axis=0), allv.max(axis=0)
    ctr = (mn + mx) / 2
    span_xy = max((mx - mn)[0], (mx - mn)[1]) * 0.65
    span_z = (mx[2] - mn[2]) * 0.55
    ax.set_xlim(ctr[0] - span_xy, ctr[0] + span_xy)
    ax.set_ylim(ctr[1] - span_xy, ctr[1] + span_xy)
    ax.set_zlim(0, mx[2] + 20)
    ax.set_box_aspect([span_xy*2, span_xy*2, mx[2]])
    ax.view_init(elev=15, azim=-65)
    ax.set_xlabel("X (mm)")
    ax.set_ylabel("Y (mm)")
    ax.set_zlabel("Z (mm)")
    ax.set_title("Acutronic S-595R-5E — exploded view\n"
                 "Build stack-up, bottom to top",
                 fontsize=13, pad=14)
    ax.grid(True, alpha=0.2)

    plt.tight_layout()
    plt.savefig(OUT_DIR / out_path, dpi=130, bbox_inches="tight",
                facecolor="white")
    print(f"saved {out_path}")
    plt.close()


if __name__ == "__main__":
    parts = ["base", "tms_turntable", "tms_arch", "fms_pedestal",
             "fms_pitch_yoke", "fms_yaw_frame", "fms_roll_table", "missile"]
    render_part_grid(parts, ncols=4, out_path="parts_grid.png")
    render_exploded(out_path="exploded.png")
