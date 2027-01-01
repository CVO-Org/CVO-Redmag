# NATO ammo cans and wirebound crates

The western counterpart to [`../soviet_tin`](../soviet_tin/README.md). Everything in `addons/ammo/data/nato_can` is
written by the scripts in this folder, which also use the exporter, wood and noise functions of `../soviet_tin`.
Change the scripts and run them again, don't edit the output.

| Model | What | `sections` for `hiddenSelections` | Animation sources (0 or 1) |
|-------|------|------|------|
| `nato_can_<caliber>` | M2A1 or M19A1 can with its contents, closed and latched when every source is 0 | `camo`, `label` | `lid`, `latch`, `handle`: 1 = open, released, upright. `pack_1` to `pack_N`: 1 = taken. `seal`: 1 = gone |
| `nato_pack_<caliber>` | What is taken out | `camo` | |
| `nato_crate_<caliber>` | Wirebound box with closed cans | `camo`, `camo_label`, `can`, `can_label` | `lid`, `front`: 1 = open, folded down. `can_1` to `can_N`, `wire`: 1 = hidden |

| Caliber | Can | Contents | Rounds per can | Cans per crate | Rounds per crate |
|---------|-----|----------|------|------|------|
| `556x45` 5.56 mm M855 | M2A1 | 7 bandoleers of 120 | 840 | 2 | 1680 |
| `556x45_link` 5.56 mm for the M249 | M2A1 | 4 plastic boxes of 200 | 800 | 2 | 1600 |
| `762x51_link` 7.62 mm M80/M62 | M19A1 | 2 boxes of 100 | 200 | 4 | 800 |
| `762x51_lr` 7.62 mm M118 LR | M2A1 | 23 cartons of 20 | 460 | 2 | 920 |
| `127x99` .50 BMG M33/M17 | M2A1 | one belt, 10 x 10 | 100 | 2 | 200 |
| `9x19` 9 mm M882 | M2A1 | 20 cartons of 50 | 1000 | 2 | 2000 |
| `12ga` 00 buck | M2A1 | 32 cartons of 5 | 160 | 2 | 320 |
| `65x39` 6.5x39 | M2A1 | 24 cartons of 30 | 720 | 2 | 1440 |

## Other lettering

Every section in the table is in `hiddenSelections` of its class, so another label is only a texture:

```sqf
// the effect is global: run it on one machine only
_can setObjectTextureGlobal ["label", "path\to\label_co.paa"];
```

## Using a can

`pack_1` is the first to go, from the top and then along the can. Unlike the Soviet tin the can closes again, so
there is only one model: full, half empty, open or shut.

```sqf
_can animateSource ["seal", 1, true];
_can animateSource ["latch", 1];            // release the latch
_can animateSource ["lid", 1];              // a moment later
_can animateSource ["pack_1", 1, true];     // take the first pack
```

The latch hangs on the lid and moves with it. Put the handle down (`handle` = 0) before opening. Hide `wire` on the crate
before opening its `lid` and `front`. The effect is
global: run it on one machine only. The classes with these sources are in `addons/ammo/CfgVehicles_nato.hpp`.

## Seeing it in the game

`hemtt launch default cantest` opens a mission with every model and starts its preview. Use the scroll menu.

## Build

Needs Blender 5.3, Arma 3 Tools, and the PNG textures of `../soviet_tin` for the previews: build that one first.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b --factory-startup --python-exit-code 1 --python tools/models/nato_can/build.py
python tools/models/check_p3d.py "addons/ammo/data/nato_can/*.p3d" --root cvo\cvo_redmag=.
python tools/models/nato_can/addon_config.py
```

The options are those of the Soviet tins: `--no-textures`, `--no-previews`, `--textures=0/4`, `--previews=0/3`, `--only=...`.
The build also writes `nato_can.blend` with a collection per caliber, which is not in the repo.

**Another caliber:** add it to `PACKING` in `can.py`, its lettering to `LABELS` and `PACK_TEXT` in `paint.py`, its name to
`addon_config.py`. The build stops when packs x rounds don't match the total, or when a pack doesn't fit into the can (belts are not
checked, and `belt` always makes the .50 belt of 100). The colour of a carton is in `BOARD`. In a label
`@` stands for the NATO sign. The letters J, Q and Z are missing in the font in `paint.py`. The test mission has its own list of calibers in `.hemtt/missions/cantest.VR/init.sqf`,
the `packs` picture its own list of places in `build.py`.

## Where the numbers come from

- **M2A1, 298.5 x 152.4 x 190.5 mm, inside 279.4 x 139.7 x 177.8 mm:** sizes and photos by SkippieDippie in
  [pull request 18](https://github.com/CVO-Org/CVO-Redmag/pull/18). Shape of can and crate, the way latch, handle and
  crate open, and the layout of the lettering follow these photos.
  **M19A1, 298 x 95 x 178 mm:** [AmmoMan](https://www.ammoman.com/blog/ammo-can-dimensions/); others differ by a few mm.
- **Crate for two M2A1:** the Army handbook [TM 43-0001-27](https://www.bulletpicker.com/pdf/TM-43-0001-27.pdf) gives
  14.5 x 12.75 x 8 3/8 inches for 12 gauge. The model is 368 x 324 x 212 mm and used for every M2A1.
  The crate for four M19A1 (443 x 324 x 200 mm) is worked out from the cans.
- **9 mm** (50 per carton, 20 cartons, two cans per crate) and **12 gauge** (160 per can, two cans per crate): that handbook.
  Its 9 mm entry is for another load than M882.
- **5.56 mm:** 840 per can in [bandoleers](https://olive-drab.com/od_firearms_ammo_556mm.php);
  [four belts of 200](https://sturmgewehr.com/forums/index.php?%2Ftopic%2F13245-m855m856-556-nato-ammo-m249-saw-linked-41-tracer%2F=)
  for the M249. Two cans per crate of the belts is assumed.
- **7.62 mm linked:** [200 per M19A1, 800 per crate](https://en.wikipedia.org/wiki/7.62%C3%9751mm_NATO).
- **M118 LR:** 460 per can and 920 per crate from a
  [maker's sheet](https://static1.squarespace.com/static/611fccac7739272e96acd082/t/62f41083572c3d629f23c731/1660162179452/UDC+M118LR+2022.pdf); Wikipedia has 400 and 800.
- **.50 BMG:** [100 linked per can, 200 per crate](https://www.udcusa.com/small-caliber-products/project-one-f5w4d-w7bpf);
  cartridge length 138.4 mm from the handbook.
- **6.5x39** is made up, as the round is in the game.
- **Guesses:** the size and layout of all cartons, bandoleers and boxes, the cartons of 5 for 12 gauge, empty weights, and
  the lettering for everything but 5.56 mm on clips. The M19A1 has the fittings of the M2A1, only narrower.

## Licence

Own work, no pixels from photos. The lettering is drawn by `paint.py`, and the lot numbers are made up.
