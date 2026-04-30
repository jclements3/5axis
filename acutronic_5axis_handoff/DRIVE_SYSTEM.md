# Drive System — How the Assembled Model is Controlled

End-to-end signal path from laptop to physical motion, plus demo modes.

---

## Physical layout

```
[Laptop]──USB-C──[U2D2]──TTL daisy-chain──[Servo 1]─[Servo 2]─[Servo 3]─[Servo 4]─[Servo 5]
                    │                          │         │         │         │         │
                 [Power Hub]──12V──────────────┴─────────┴─────────┴─────────┴─────────┘
                    │
                 [12V 5A PSU]
```

One USB-C cable from laptop, one barrel-jack power cable from the wall.

---

## The 5 servos and what they drive

Each Dynamixel XL330 sits in a pocket molded into its gimbal frame. The
output shaft passes through a bearing on the opposite side, so each axis is
supported on both ends — servo on one side, MR105ZZ bearing on the other.

| Axis | Servo location | What rotates | Mode |
|---|---|---|---|
| 1. TMS azimuth  | Inside base, vertical    | The whole turntable + everything above   | Continuous rotation |
| 2. TMS elevation| One leg of the red arch  | Tilts the FMS pedestal sub-assembly      | Position ±90°       |
| 3. FMS pitch    | Left blue pedestal       | The outer blue octagonal yoke            | Continuous rotation |
| 4. FMS yaw      | Top arm of pitch yoke    | The middle blue frame                    | Continuous rotation |
| 5. FMS roll     | Side of yaw frame        | The yellow table + missile               | Continuous, slip ring |

Servo IDs are assigned 1–5 in this order. ID assignment is a one-time setup
step using Dynamixel Wizard.

---

## How signals get to the inner servos

Each axis rotates relative to its parent, but wires need to reach servos
that are themselves rotating. Two options:

### Option A — limited-rotation cable wraps (simplest)
A loose service loop of cable spirals around each axis. Allows ±180° per
axis without binding. TMS az and FMS roll can't truly do continuous
rotation, but they can do most engagement profiles.

### Option B — slip ring on FMS roll axis (faithful to real machine)
The 6-wire Adafruit slip ring in the BOM goes on the inner roll axis. Two
conductors carry the TTL data line, two carry power, two are spare. The
yellow table spins forever like the real machine.

**Recommendation:** Option B on roll axis only, Option A everywhere else.

---

## Laptop ↔ servos communication

U2D2 is a USB-to-TTL converter that speaks Dynamixel Protocol 2.0. The
laptop opens it as a serial port and sends packets:

```python
from dynamixel_sdk import PortHandler, PacketHandler

port = PortHandler('/dev/ttyACM0')      # or COM3 on Windows
packet = PacketHandler(2.0)
port.openPort()
port.setBaudRate(1_000_000)

TMS_AZ, TMS_EL, FMS_PITCH, FMS_YAW, FMS_ROLL = 1, 2, 3, 4, 5

# Goal Position address for XL330 is 116
ADDR_GOAL_POSITION    = 116
ADDR_PRESENT_POSITION = 132

# Move FMS yaw to 45° (4096 ticks per revolution, 2048 = center)
target_ticks = int(45 / 360 * 4096) + 2048
packet.write4ByteTxRx(port, FMS_YAW, ADDR_GOAL_POSITION, target_ticks)

# Read actual position back
pos, _, _ = packet.read4ByteTxRx(port, FMS_YAW, ADDR_PRESENT_POSITION)
```

The read works while the servo is moving. That is the HWIL story —
closed-loop position feedback at ~100 Hz. The on-screen visualization
shows actual measured angles, not just commanded angles.

---

## Control loop on the laptop

A single Python or JavaScript process runs every ~10 ms:

1. **Send goal positions** to all 5 servos (one bulk-write packet, ~2 ms)
2. **Read present positions** from all 5 servos (one bulk-read packet, ~3 ms)
3. **Update the on-screen 3D model** with measured angles — virtual missile
   rotates exactly when the physical missile rotates
4. **Compute next goal position** based on:
   - A pre-recorded engagement profile (CSV of angle vs. time), or
   - Live mouse/touch input from the visualization, or
   - A scripted demo loop (idle motion)

---

## Demo modes

### Idle mode
30-second choreographed loop — TMS azimuth slowly sweeps, FMS yaw + pitch
trace a figure-8, roll spins continuously, missile noses around. Runs on
repeat between attendee interactions. Hypnotic and on-brand.

### Engagement mode
Click "Run Engagement" on laptop. Screen shows virtual target dropping in
from the right; TMS arch tracks it while FMS slews to point missile at it.
Both physical and virtual move together. ~10 second sequence, then back
to idle.

### Interactive mode (the killer feature)
Attendee twists the yellow missile table by hand. XL330 detects unforced
rotation, reports new position, on-screen virtual missile snaps to match.
*This is the moment a defense engineer says "oh, that's how HWIL works."*

Inverse direction also works — let attendees drag the on-screen missile,
physical follows.

**To enable interactive mode:** set affected servo to either:
- **Current control mode** with zero current → servo goes limp, still reports position, OR
- **Position with compliance** → gently resists but yields to hand input

Both are one-line config changes in the Dynamixel SDK.

---

## Why this architecture is right for a conference

- **One USB-C cable.** Booth setup under 60 seconds.
- **No microcontroller firmware.** All logic runs on the laptop in a language
  editable on the spot if something needs tweaking.
- **Hot-swappable servos.** If one fails: unplug from chain, plug new one in,
  set its ID, done. The spare servo in the BOM exists for this.
- **Position feedback IS the demo.** The two-way sync between physical and
  virtual is literally what HWIL means.
- **Quiet.** XL330s ~45 dB at speed. Runs all day next to conversation.

---

## Visualization options (next step)

### Web app (Three.js in browser) — recommended
- Pretty 3D scene with engagement playback
- WebSerial API on Chrome/Edge talks to U2D2 directly — no installer
- Open a webpage at the booth, click "Connect," done
- Uses same heritage colors as physical model

### Native desktop (Unity/Godot)
- Slicker visuals if you want game-engine-quality rendering
- Requires installer at the booth
- More setup, less portable

### Python control script (build first, regardless)
- Simplest layer underneath — engagement profiles, idle choreography,
  Dynamixel SDK calls
- Web app can either call the Python script as a backend, or replace it
  entirely by talking to U2D2 directly through WebSerial
- Build Python version first to iterate fast, then port engagement logic
  into the web app once choreography is dialed in

---

## Code skeleton for next session

The Python control script needs these modules:

```
control/
├── dynamixel_bus.py     # bulk read/write helpers, ID assignments
├── profiles.py          # engagement profile playback (CSV → goal positions)
├── choreography.py      # idle-mode procedural motion
├── interactive.py       # detect-hand-input / mirror-screen-input modes
└── main.py              # ties it together, picks mode based on UI state
```

The web app needs:

```
viz/
├── index.html           # WebSerial connect button + canvas
├── scene.js             # Three.js scene mirroring physical model
├── geometry/            # GLB exports of the 8 STL parts (use blender or trimesh)
├── kinematics.js        # nest the 5 axes, apply measured angles
├── serial.js            # WebSerial wrapper for U2D2 / Dynamixel Protocol 2.0
└── engagement.js        # profile player synced to scene + serial
```

GLB exports of each part can be done from the existing STLs:

```python
import trimesh
for part in ['base', 'tms_arch', 'fms_pedestal', 'fms_pitch_yoke',
             'fms_yaw_frame', 'fms_roll_table', 'missile', 'tms_turntable']:
    m = trimesh.load(f'stl/{part}.stl')
    m.export(f'viz/geometry/{part}.glb')
```

---

*See HANDOFF.md for full project context, BOM, dimensions, and decisions.*
