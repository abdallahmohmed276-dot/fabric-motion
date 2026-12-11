# Roll-to-Roll Fabric Motion (MATLAB)

Kinematic animation of a fabric web pulled at a constant line speed of 10 m/min from a full unwind roll, over two guide rollers inside an inspection chamber, and rewound onto a core. Both rolls rest in V-cradles between two cradle rollers, so each roll centre rises and falls as its radius changes.

![Fabric motion animation](figures/figure1-fabric-motion.png)

*Figure 1: the animation at t = 226.8 s, with 37.80 m of fabric transferred.*

## What the model is

| Part | Geometry |
| --- | --- |
| Unwind roll | starts full at R0 = 150 mm, ends on the core at Rc = 38 mm |
| Rewind roll | starts on the core at Rc = 38 mm, ends full at R0 = 150 mm |
| Fabric | thickness t_f = 0.5 mm |
| Cradle rollers | radius rc = 45 mm, centres at ±sh = ±60 mm either side of the roll axis, one pair under each roll |
| Guide rollers | radius rG = 38 mm, at x = −480 mm (G1) and x = +480 mm (G2) |
| Inspection chamber | dashed outline from x = −400 mm to +400 mm, fabric height yFab = 900 mm |
| Line speed | 10 m/min = 166.7 mm/s, constant |

The web leaves the top of the unwind roll, runs to G1, straight across the inspection chamber to G2, then down to the top of the rewind roll. One roll empties at exactly the rate the other fills, so the fabric in the air is conserved.

## The maths

**Fabric length.** The fabric on a roll is the annulus between core and outer radius divided by its thickness:

```
L = pi*(R0^2 - Rc^2)/t_f = 132.3 m
T = L/v                  = 793.8 s = 13.2 min
```

**Radii.** The same relation, turned around for the length s already moved, keeps the fabric area constant:

```
Ru = sqrt(R0^2 - t_f*s/pi)      unwind, clamped at Rc by max(...,Rc^2)
Rr = sqrt(Rc^2 + t_f*s/pi)      rewind
```

**Angular speeds for no slip.** With no slip the surface speed of each roll equals the line speed:

```
wu = v/Ru     rewind and unwind speeds follow the radii
wr = v/Rr
wc = v/rc     cradle rollers turn at a constant rate
```

**Rotation angles.** The roll marks are driven by integrating those speeds, `thU = cumtrapz(t, wu)`, `thR = cumtrapz(t, wr)`, `thC = wc*t`. The rolls turn clockwise, the cradle rollers counter-clockwise.

**Roll centre height.** A roll of radius R resting on two rollers of radius rc whose centres are a half-spacing sh either side of the roll axis sits

```
h = sqrt((R + rc)^2 - sh^2)
```

above the cradle roller axes. The cradle roller axis height is fixed at

```
ycr = yFab - R0 - sqrt((R0+rc)^2 - sh^2)
```

which places the full unwind roll so that its top passes through the fabric height yFab. Each roll centre is then `ycU = ycr + sqrt((Ru+rc)^2 - sh^2)`, and the same for the rewind roll, so the rolls sink and rise inside the cradle as they change radius.

## What the design checks catch

Two warnings run before anything else, on the cradle geometry:

- `Rc + rc <= sh` — the roll would drop through the gap between the cradle rollers instead of resting on them. Here Rc + rc = 83 mm against sh = 60 mm, so it passes.
- `sh <= rc` — the two cradle rollers would overlap each other. Here sh = 60 mm against rc = 45 mm, so it passes.

If either condition trips, the geometry that follows would be meaningless, so the warning names the numbers that need changing.

## What the model idealises

- The web leaves the roll at a fixed point at the top of the roll, not at the true tangent point, which moves around the roll as the radius changes.
- No slip between web and roll, or between roll and cradle rollers.
- The web is inextensible: no tension, no stretch, no sag.
- The speed is set by the line and the rolls follow instantly: no inertia, no torque, no acceleration.
- The guide rollers are pure geometry: no wrap angle, no friction, no tension change.
- The cradle rollers are drawn in fixed positions with a rotating mark, and the roll is assumed to stay in contact with both.

## The figures

**Figure 1 — Fabric motion** (the animation frame above). Unwind roll on the left at Ru = 128.4 mm turning at 12.4 rpm, rewind roll on the right at Rr = 86.4 mm turning at 18.4 rpm, cradle rollers at a constant 35.4 rpm. The title bar reports t = 226.8 s and 37.80 m of fabric moved; the red marks are 100 mm apart and travel along the inspected span.

**Figure 2 — Speeds and radii.** Top: the two roll speeds crossing as the radii pass each other, against the flat dashed cradle-roller line at 35.4 rpm, with the title stating the constant 10.0 m/min line speed. Bottom: the unwind radius falling from 150 mm to the 38 mm core while the rewind radius rises from the core to 150 mm over the 13.2 min of the run.

![Speeds and radii](figures/figure2-speeds-and-radii.png)

*Figure 2: roll speeds and roll radii over the whole transfer.*

## Files

| Path | Contents |
| --- | --- |
| `code/ABDO00000.m` | the script: parameters, design checks, kinematics, animation, result plots, local `circ` helper |
| `figures/figure1-fabric-motion.png` | Figure 1, fabric motion animation |
| `figures/figure2-speeds-and-radii.png` | Figure 2, speeds and radii |
| `screenshots/code-01.jpg` … `code-04.jpg` | the script as four consecutive editor windows, lines 1–125 |

## How to run

MATLAB R2016b or later (the script ends with a local function, which older releases do not allow in a script).

1. Open `code/ABDO00000.m` and run it.
2. The command window prints the summary: line speed, fabric on a full roll and time per roll, the constant cradle roller speed, the roll speed range from full roll to core, and the roll-top height swing.
3. Figure 1 opens and animates 400 frames at 0.02 s per frame.
4. Figure 2 opens when the animation finishes, with the speed and radius histories.

All geometry and timing live in the parameter block at the top of the script: line speed, fabric thickness, roll and core radii, cradle roller radius and spacing, roller positions, fabric height, frame count and frame pause.

## What the animation shows

- The unwind roll shrinking and the rewind roll growing, both orange, each with a black radial mark that turns clockwise.
- The four cradle rollers in grey under the two rolls, with white marks turning counter-clockwise at a constant rate.
- The blue web running from the unwind roll top to G1, straight across the inspection chamber, to G2 and down to the rewind roll top, lifting and dropping as the rolls change radius.
- The green guide rollers, the dashed inspection chamber and the purple base line.
- Red marks 100 mm apart moving along the inspected span at the line speed, so the web motion is visible even though the web itself is a single line.
- The title bar updating with the time, the fabric moved, and the live radii and speeds of both rolls and the cradle rollers.
