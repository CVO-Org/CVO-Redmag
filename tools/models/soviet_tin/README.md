# Soviet ammo tins and crates

Models for [issue #16](https://github.com/CVO-Org/CVO-Redmag/issues/16). Everything in
`addons/ammo/data/soviet_tin` is written by the script in this folder. Change the script and
run it again, don't edit the output.

Each model exists for `762x54`, `545x39`, `762x39`, `9x18`, `9x19`, `9x39`, `9x39_sp6` and `127x108`:

| Model | What | `sections` for `hiddenSelections` | Animation sources (0 or 1) |
|-------|------|------|------|
| `soviet_tin_<caliber>` | Sealed tin | `camo`, `label` | |
| `soviet_tin_open_<caliber>` | Lid cut with a can opener and rolled up from a short side, packets inside, tape to close it | `camo`, `inner`, `label`, `camo_tape` | `flap`: 1 = open. `pack_1` to `pack_N`: 1 = taken. `tape`, `flap_off`: 1 = gone |
| `round_packet_<caliber>` | One packet; for `127x108` five loose cartridges | `camo` | |
| `soviet_crate_<caliber>` | Wooden crate with two sealed tins | `camo`, `camo_label`, `tin`, `tin_label` | `lid`: 1 = open. `tin_1`, `tin_2`, `strap`: 1 = hidden |

| Caliber | Tin | Packets | Crate |
|---------|-----|---------|-------|
| 7.62x54R | 440 | 22 x 20, paper | 880 |
| 5.45x39 | 1080 | 36 x 30, paper | 2160 |
| 7.62x39 | 700 | 35 x 20, cardboard | 1400 |
| 9x18 | 1280 | 80 x 16, cardboard | 2560 |
| 9x19 | 1088 | 32 x 34, cardboard | 2176 |
| 9x39 SP-5 | 520 | 52 x 10, cardboard | 1040 |
| 9x39 SP-6 | 400 | 40 x 10, cardboard | 800 |
| 12.7x108 | 80 | none, 16 x 5 loose cartridges | 160 |

12.7x108 lies loose in the tin, in five layers with sheets between them. There `pack_1` to `pack_16`
each take five cartridges.

## Other lettering

Every section in the table is in `hiddenSelections` of its class, so its texture can be changed. `label_762x54_sniper_co.paa`
and `crate_762x54_sniper_co.paa` are a second look for 7.62x54R:

```sqf
// the effect is global: run it on one machine only
private _path = "\cvo\cvo_redmag\addons\ammo\data\soviet_tin\";
_tin setObjectTextureGlobal ["label", _path + "label_762x54_sniper_co.paa"];          // sealed or opened
_crate setObjectTextureGlobal ["camo_label", _path + "crate_762x54_sniper_co.paa"];
_crate setObjectTextureGlobal ["tin_label", _path + "label_762x54_sniper_co.paa"];    // the tins inside
```

## Taking a packet

`pack_1` is the first to go: top layer first, then along the tin. The memory points `pack_1` to
`pack_N` are on top of the packets. Each source needs an entry in the object's config. `addon_config.py` writes
them to `addons/ammo/CfgVehicles_soviet.hpp`:

```cpp
class AnimationSources {
    class flap { source = "user"; animPeriod = 2; initPhase = 1; };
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

## Seeing it in the game

`hemtt launch default tintest` opens a mission with every model and starts its preview. Use the scroll menu.
Animations only work in binarized models, so that profile binarizes and turns file patching off.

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
opening the flap. `flap_off` = 1 removes the flap, for a lid that was cut out completely. Keep
`flap` at 1 with it, or the closed tin's shadow stays. The `shade`
selection only serves the shadow and follows `flap` by itself.

The lid is a chain of eight bones, `flap_1` at the hinge to `flap_8` at the tip, all driven by `flap`. Where they
start and how far they bend is in `SECTIONS` and `SLOPES` in `closure.py`, its dents are in `dents`.

## Build

Needs Blender 5.3 and Arma 3 Tools (`IMAGETOPAA` overrides the path of `ImageToPAA.exe`).

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b --factory-startup --python-exit-code 1 --python tools/models/soviet_tin/build.py
python tools/models/check_p3d.py "addons/ammo/data/soviet_tin/*.p3d" --root cvo\cvo_redmag=.
python tools/models/soviet_tin/addon_config.py
```

The build also writes `soviet_tin.blend` and the PNG textures in `png`. Neither is in the repo. The Blender file has a
collection per caliber with every model in its highest detail level, also in other stages (`preview_...`), and its textures
inside. It is for looking and measuring: the game's models come from the scripts, changes in Blender don't reach them.

After `--`: `--no-textures` (needs the PNG textures of an earlier build) and `--no-previews` skip a step; `--textures=0/4` and `--previews=0/3` do
only a share, to run several side by side. `--only=tin_taped,tin_stages` renders just these pictures.

**Another caliber:** add it to `PACKING` in `geometry.py`, its lettering to `LABELS` in `textures.py` and its
name to `addon_config.py`, which writes `addons/ammo/CfgVehicles_soviet.hpp`.
The build stops when packets x rounds don't match the count on the label.
The test mission has its own list of calibers in `.hemtt/missions/tintest.VR/init.sqf`.

## Where the sizes come from

- **Tin, 365 x 160 x 102 mm for every caliber:** a
  [guide to Russian packaging](https://lik-o-dil-es.blogspot.com/2018/09/patronnaya-tara.html) (in Russian) gives one standard
  tin, 57-Ya-04B1, for all calibers: 357 x 156 x 103 mm. The model keeps the slightly larger outline from a
  [forum user](https://nyfirearms.com/forums/curios-relics/60608-spam-can-dimensions.html), 14 x 6 x 4 inches plus the rim.
- **Crate, 488 x 353 x 151 mm:**
  [Arsenal Defense](https://arsenal-defense.com/wp-content/uploads/spec-sheets/762x54.pdf) for 7.62x54R,
  [Bulcomers](https://bulcomersks.com/military-products/ammunition/small-arms-ammunitions/9x19mm-luger-parabellum-brass-case/)
  for 9x19. The model is 149 mm high and the same for every caliber. For 12.7x108 a maker gives 480 x 340 x 155 mm.
- **5.45x39, 7.62x39:** the counts are known. The layout of 5.45x39 is a guess, no photo shows it.
- **9x18, 9x19:** counts from the packaging guide; 34 per box is the Russian 7N21 load. Other makers pack 9x19
  differently: Bulcomers has 60 boxes of 20.
- **9x39:** the counts of 520 (SP-5) and 400 (SP-6) are on the tins in the photos. Boxes of 10 are mentioned by a
  [collector](https://forum.cartridgecollectors.org/t/9x39-sp5-and-sp6-with-boxes/7510); their size and layout are a guess.
- **12.7x108:** 80 per tin as [Atlas](https://atlas-intbg.com/product/12-7-x-108-mm-cartridges/) has it;
  [Arcon](https://arconpartners.net/products/ammunition/small-caliber/12-7-x-108-mm-cartridge-with-bullet-type-tracer/) says 85.
  Loose in rows with paper or cardboard between them is from the packaging guide; 5 layers of 16 is worked out from the cartridge.
- **Packet sizes** are worked out from the cartridges.
- **Lettering** of 9x39 follows the photos. For 9x18, 9x19 and 12.7x108 no photo was available: it follows the pattern of
  the other tins.
- **Masses:** cartridges plus an estimated 1.5 kg per tin and 4 kg per crate.

## Licence

Own work. The photos in the issue were only looked at; no pixels of them are used. The stencil
lettering is drawn by `textures.py`, and the lot numbers are made up. `mlod.py` and `check_p3d.py` in the
folder above are from [zorns-arma3-skills](https://github.com/OverlordZorn/zorns-arma3-skills) (MIT).
