# 3D-Printed 869 MHz Moxon Antenna

Parametric, support-free 3D-printed Moxon rectangle antenna.

Modification of [moxon-frame-generator](https://github.com/gaspode-t-wonderdog/moxon-frame-generator) (by DO2THX, based on L.B. Cebik's W4RNL empirical 50 Ω Moxon formulas).

![One of the real builds](images/moxon-antenna.jpg)

## 869Mhz build requires.

### Parts
- **3D-printed parts** exported from [`moxon-frame_v3.scad`](moxon-frame_v3.scad) with preset `869mhz` ([`moxon-frame_v3.json`](moxon-frame_v3.json)):
  - `frame` (main hollowed Moxon frame + curved handle)
  - `feedpoint_cap` (bevelled protective cap over the solder joint)
  - `sma_cover` (clip-on SMA retention cover)
- **Solid bare tinned copper wire:** `1.3 mm` diameter, ~310 mm total (`161.2 mm` reflector + `2 × 71.9 mm` driver halves)
- **50 Ω coaxial cable:** **RG316** (`~2.5 mm` OD), ~150 mm (trimmed to ~130 mm once routed)
- **SMA male crimp plug for RG316** matching the default connector dimensions (all adjustable in OpenSCAD):

### Tools
- 3D printer + **PETG** or **ASA** filament is recommended.
- [OpenSCAD](https://openscad.org/) (to export STLs or customize dimensions)
- Hex crimp tool for RG316 SMA ferrules
- Wire cutters, needle-nose pliers, coax stripper / craft knife, etc
- Soldering iron and solder
- VNA (e.g., LiteVNA / NanoVNA) to verify resonance

---

## 1. Exporting & 3D Printing

Open [`moxon-frame_v3.scad`](moxon-frame_v3.scad) in OpenSCAD with [`moxon-frame_v3.json`](moxon-frame_v3.json) in the same folder and select the **`869mhz`** preset in the Customizer.

Export three STL files by changing the **`part`** parameter under `[Rendering]`:

| `part` value | Description | Print orientation |
| :--- | :--- | :--- |
| `"frame"` | Main hollowed antenna frame, spine, coax tunnel, and SMA cradle | Flat on back face (no supports) |
| `"feedpoint_cap"` | Protective cap for the feedpoint solder pocket and coax groove | Pre-flipped flat on top face (no supports) |
| `"sma_cover"` | Clip-on cover that locks the SMA plug into the handle cradle | Pre-rotated upright on inner end (no supports; legs flex along layer lines) |
| `"assembly"` | Preview only — shows all three parts assembled | Do not print directly |

###  Tested Print Settings
- **Material:** PETG or ASA for outdoor use. Avoid carbon-fiber-filled or heavily carbon-black pigmented filaments.
- **Supports:** **None** — all three parts are designed to print cleanly without supports.
- **Infill:** ~15%

---

## 2. Build Instructions

### Step 1: Crimp the SMA Connector (Required `1.3 mm` Ferrule Gap)

> **Important:** Do **not** push the crimp ferrule flush against the SMA connector's fixed collar before crimping.

To lock the SMA plug firmly against both push and pull forces without stressing the feedpoint solder joint, the handle cradle and `sma_cover` contain an internal **`1.1 mm` printed retaining wall** (`sma_ferrule_gap - 0.2 mm`). That wall must drop into a **`1.3 mm` open gap** (`sma_ferrule_gap`) between the plug's fixed collar and its crimped hex ferrule.

![SMA Connector Crimp Ferrule Gap and Handle Lock](images/sma_crimp_ferrule_gap.png)

1. When crimping the SMA connector keep in mind required gap between ferrule and collar.  

*If your SMA plug has different collar, neck, or ferrule dimensions, measure it with calipers and adjust `sma_body_dia`, `sma_collar_length`, `sma_ferrule_gap`, `sma_neck_dia`, `sma_ferrule_dia`, and `sma_ferrule_length` in [`moxon-frame_v3.scad`](moxon-frame_v3.scad).*

---

### Step 2: Route the RG316 Coax & Lock the SMA Cover

1. Feed the free (unterminated) end of the RG316 cable from the open SMA cradle end through the handle's 90° bend and straight up the central spine until it emerges in the feedpoint recess.
   - *Tip:* Cutting the free coax end at a slight angle makes it glide smoothly around the `13.5 mm` handle bend.
2. Pull the cable until the crimped SMA plug drops cleanly into the handle cradle with the **retaining wall seated in the `1.3 mm` ferrule gap** and the crimped ferrule nestled in the rear pocket.
3. Align the printed **`sma_cover`** straight above the cradle (arched top matching the handle end) and press it firmly down until both springy side legs click into the handle's catch grooves.
   - To remove the cover later, gently lever the side legs outward via the pry notches on the underside of the handle.

---

### Step 3: Cut, Bend & Snap In the Copper Wire Elements

Because every filament a little bit different, the best approach will be to print the frame with 1.0 correction factor, measure and then reprint it with proper corrections factor.
Correction factor = measured reasonant frequency / desired resonant frequency.

When rendering is done, in OpenSCAD console you will find requried wire lengths.

---

### Step 4: Strip & Solder the Coax at the Feedpoint

1. Press the RG316 cable into the lower coax groove inside the feedpoint recess and up the S-curve ramp, which lifts the cable level with the driver wire groove.
2. Mark and trim the coax so the outer jacket ends right at the top of the ramp, just at the driver wires.
3. Strip the jacket, twist the braid neatly to one side, and strip the center conductor to the opposite side — **keep both unshielded leads as short as possible** right at the `1 mm` divider.
4. Solder the center conductor to one driver half and the braided shield to the other driver half. This is the most complicated part, and may required some trial and error. Keep solder joints compact so they clear the `1 mm` headroom under the feedpoint cap, and verify with a multimeter that there is no short circuit across the feedpoint.

---

### Step 5: Install the Feedpoint Cap & Weatherproof

---

### Step 6: Verification, Mounting & Retuning

- **VNA check:** Sweep around `800–950 MHz` with a VNA (e.g., LiteVNA). With the `869mhz` preset and 15% infill PETG, resonance should land somewhere around **869–870 MHz**.
- **Polarization & balcony placement:** Mount the antenna vertically, as most LoRA nodes use vertical polarization.
- **Building for other frequencies (e.g., 433 MHz, 915 MHz, etc.):**
  1. Set `freq_mhz` and `wire_dia_mm` in [`moxon-frame_v3.scad`](moxon-frame_v3.scad) and check the OpenSCAD console for warnings and wire cut lengths.
  2. Plastic near the wire shifts resonance downward; start with `correction_factor = 1.0` (or `~1.05` as a first estimate for hollowed PETG frames), measure the actual resonant frequency $f_{\text{measured}}$, and update:
     $$\text{correction\_factor}_{\text{new}} = \text{correction\_factor}_{\text{old}} \times \frac{f_{\text{target}}}{f_{\text{measured}}}$$
  3. You can also simulate your exported meshes with [`sim/antenna_sim.py`](sim/antenna_sim.py) using `openEMS` before printing.

