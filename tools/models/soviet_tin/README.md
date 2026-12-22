# Soviet ammo tins and crates

Models for [issue #16](https://github.com/CVO-Org/CVO-Redmag/issues/16). Everything in
`addons/ammo/data/soviet_tin` is written by the script in this folder. Change the script and
run it again, don't edit the output.

Each model exists for `762x54`, `545x39` and `762x39`:

| Model | What | `sections` for `hiddenSelections` | Animation sources (0 or 1) |
|-------|------|------|------|
| `soviet_tin_<caliber>` | Sealed tin | `camo`, `label` | |
| `soviet_tin_open_<caliber>` | Lid cut with a can opener and rolled up from a short side, packets inside, tape to close it | `camo`, `inner`, `label`, `camo_tape` | `flap`: 1 = open. `pack_1` to `pack_N`: 1 = taken. `tape`, `flap_off`: 1 = gone |
| `round_packet_<caliber>` | One packet | `camo` | |
| `soviet_crate_<caliber>` | Wooden crate with two sealed tins | `camo`, `camo_label`, `tin`, `tin_label` | `lid`: 1 = open. `tin_1`, `tin_2`, `strap`: 1 = hidden |

| Caliber | Tin | Packets | Crate |
|---------|-----|---------|-------|
| 7.62x54R | 440 | 22 x 20, paper | 880 |
| 5.45x39 | 1080 | 36 x 30, paper | 2160 |
| 7.62x39 | 700 | 35 x 20, cardboard | 1400 |

`label_762x54_sniper_co.paa` and `crate_762x54_sniper_co.paa` are a second look for 7.62x54R.

## Taking a packet

`pack_1` is the first to go: top layer first, then along the tin. The memory points `pack_1` to
`pack_N` are on top of the packets. Each source needs an entry in the object's config:

```cpp
class AnimationSources {
    class flap { source = "user"; animPeriod = 1; initPhase = 1; };
    class tape { source = "user"; animPeriod = 0; initPhase = 1; };
    class flap_off: tape { initPhase = 0; };
    class pack_1 { source = "user"; animPeriod = 0; initPhase = 0; };
    class pack_2: pack_1 {};
    // ... up to pack_N
};
```

```sqf
// the effect is global: run it on one machine only
_tin animateSource [format ["pack_%1", _taken], 1, true];
```

Hide `strap` on the crate before opening `lid`.

## Closing a tin for transport

With every source at 0 the opened tin is folded shut and taped. That is why the config above
starts `flap` and `tape` at 1: open, no tape.

| Stage | `flap` | `tape` |
|-------|--------|--------|
| Open | 1 | 1 |
| Folded down | 0 | 1 |
| Taped shut | 0 | 0 |

```sqf
_tin animateSource ["flap", 0];          // fold it down
_tin animateSource ["tape", 0, true];    // once it is down
```

The packets keep their state, so a tin that is half empty stays half empty. Take the tape off before
opening the flap. `flap_off` = 1 removes the flap, for a lid that was cut out completely. The `shade`
selection only serves the shadow and follows `flap` by itself.

The lid is a chain of eight bones, `flap_1` at the hinge to `flap_8` at the tip, all driven by `flap`. Where they
start and how far they bend is in `SECTIONS` and `SLOPES` in `closure.py`, its dents are in `dents`.

## Build

Needs Blender 5.3 and Arma 3 Tools (`IMAGETOPAA` overrides the path of `ImageToPAA.exe`).

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b --factory-startup --python-exit-code 1 --python tools/models/soviet_tin/build.py
python tools/models/check_p3d.py "addons/ammo/data/soviet_tin/*.p3d" --root cvo\cvo_redmag=.
```

The build also writes `soviet_tin.blend` and the PNG textures in `png`. Neither is in the repo.

After `--`: `--no-textures` and `--no-previews` skip a step; `--textures=0/4` and `--previews=0/3` do
only a share, to run several side by side. `--only=tin_taped,tin_stages` renders just these pictures.

**Another caliber:** add it to `PACKING` in `geometry.py` and its lettering to `LABELS` in `textures.py`.
The build stops when packets x rounds don't match the count on the label.

## Where the sizes come from

- **Tin, 365 x 160 mm, 102 mm high for 7.62x54R:** measured by a
  [forum user](https://nyfirearms.com/forums/curios-relics/60608-spam-can-dimensions.html) as 14 x 6 x 4 inches
  plus the rim.
- **Tin, 120 mm high for 5.45x39 and 7.62x39:** an estimate. Two layers of cartridges have to fit.
- **Crate, 488 x 353 x 151 mm for 880 rounds:**
  [Arsenal Defense](https://arsenal-defense.com/wp-content/uploads/spec-sheets/762x54.pdf). The model is
  149 mm high. The two others are 18 mm higher, for their higher tins.
- **Packets:** the counts are known. Sizes and layout are worked out from the cartridges and the photos in
  the issue; the layout of 5.45x39 is a guess, no photo shows it.
- **Masses:** cartridges plus an estimated 1.2 kg per tin and 5.5 kg per crate.

## Licence

Own work. The photos in the issue were only looked at; no pixels of them are used. The stencil
lettering is drawn by `textures.py`, and the lot numbers are made up. `mlod.py` and `check_p3d.py` in the
folder above are from [zorns-arma3-skills](https://github.com/OverlordZorn/zorns-arma3-skills) (MIT).
