# CVO Redmag
[![Build](https://github.com/SkippieDippie/CVO-Redmag/actions/workflows/ci.yml/badge.svg)](https://github.com/SkippieDippie/CVO-Redmag/actions/workflows/ci.yml)
[![Steam Subscriptions](https://img.shields.io/steam/subscriptions/3821740168)](https://steamcommunity.com/sharedfiles/filedetails/?id=3821740168)
[![Licence: GPL-2.0](https://img.shields.io/badge/licence-GPL--2.0-blue)](LICENSE)
[![Requires CBA_A3](https://img.shields.io/badge/requires-CBA__A3-orange)](https://steamcommunity.com/workshop/filedetails/?id=450814997)
[![Requires ACE3](https://img.shields.io/badge/requires-ACE3-orange)](https://steamcommunity.com/workshop/filedetails/?id=463939057)

An Arma 3 mod that makes small-arms ammunition physical. Empty magazines are kept as items, loose rounds are carried in packs, magazines are refilled, unloaded and repacked by hand, and machine-gun belts are linked from loose rounds.

Reloading stays as fast as vanilla. Refilling, unloading, repacking and belt linking are timed ACE actions that keep their progress when interrupted. Everything you carry is a normal item or magazine, so ACE Arsenal, ACE weight, persistence mods and JIP keep working.

> **Status:** rewrite in progress. See the [roadmap](docs/05-roadmap.md) for what is done.

## Features
- **Empty magazines:** reloading over an empty magazine, or dragging one out of a weapon in the inventory, gives you an Empty. A new magazine always needs an Empty or a partial magazine.
- **Loose rounds in packs:** boxes and stripper clips sized after real packaging, with combine and split actions.
- **Ammunition** in the ACE self-menu opens the management dialog. Select a batch to refill, unload or repack, or manage loose packs. Expand the action for individual operations or double-click a carried item in inventory. Repacking lives in the dialog only.
- **Mixed ball and tracer magazines:** filled from both cartridges in the magazine's tracer ratio. Unloading returns exactly what went in.
- **Machine-gun belts** — use the ACE Ammunition menu to link, unlink or join segments and load or unload boxes. The Mk200, LIM-85 and Zafir use boxes. The Navid and SPMG load the belt directly. Link from carried packs or use a nearby ammo can. A mixed belt can draw from two cans. The link option appears when you or a squadmate carries a compatible weapon. ACE assisted belt linking is disabled.
- **Ammo cans:** placeable containers set up in Eden, shared by everyone nearby. They can be dragged, carried and loaded as ACE cargo.
- **ACE Arsenal tab** with empty bodies, loose belt segments and packs for the active ammo mode. Direct belts appear with weapon magazines.

## Ammo modes
A server setting, fixed for the mission. It decides how finely loose rounds are told apart; magazines themselves never change.

| Mode | Rounds told apart by | Example |
|------|---------------------|---------|
| **Complex** | Cartridge | Ball and tracer rounds are tracked separately. |
| **Basic** (default) | Caliber | All 5.56×45 magazines use *5.56×45* rounds. |
| **Simple** | Category | 5.56×45 and 5.45×39 both use *intermediate* rounds. |

## Requirements
- [CBA_A3](https://steamcommunity.com/workshop/filedetails/?id=450814997)
- [ACE3](https://steamcommunity.com/workshop/filedetails/?id=463939057)

Applies to players only. AI and units a Zeus is remote-controlling keep vanilla behaviour.

## Local verification

The [VR regression mission](tests/m3_actions.md) runs with Arma 3, CBA and ACE.
It covers inventory actions, ammunition cans, belts, vanilla magazine mappings
and the ACE Arsenal. The [multiplayer checklist](tests/m4_cans.md) covers
simultaneous access, disconnects and joining an active mission.

## Documentation
The design documents are in [`docs/`](docs/):
[vision](docs/01-vision.md), [gameplay](docs/02-gameplay.md), [technical design](docs/03-technical.md), [config](docs/04-config.md) and [roadmap](docs/05-roadmap.md).

## Building
Built with [HEMTT](https://github.com/BrettMayson/HEMTT):

```bash
hemtt build
```

## Licence
[GPL-2.0](LICENSE), the same licence as CBA_A3 and ACE3.

## Links
- [GitHub Repository: CVO Redmag](https://github.com/SkippieDippie/CVO-Redmag)
- [Steam Workshop: CVO Redmag](https://steamcommunity.com/sharedfiles/filedetails/?id=3821740168)


## Framework CI

The `rewrite` branch runs HEMTT checks and a build through the reusable workflows in
[Arma3-Mod-Workflows](https://github.com/SkippieDippie/Arma3-Mod-Workflows).
The workflow is pinned to framework commit
`252205fb5996f24523585236998f9e8b7a426817` so framework updates are deliberate.

The framework repository is public, so no personal access token or repository secret is
required. The workflow checks out the exact pinned framework commit using the default
GitHub Actions token.

Project-specific framework settings are in `arma3-workflows.json`. Validation and
SQF-VM runtime tests are intentionally not enabled yet; they will be added once CVO
Redmag's manifests and test scripts are ready.

## Releases

The `release.yml` workflow delegates release preparation and publishing to
[Arma3-Mod-Workflows](https://github.com/SkippieDippie/Arma3-Mod-Workflows), pinned to
`ea596973c385729f231163da7c68204e27bce63a`.

Add these repository Actions secrets before publishing:

- `STEAM_USERNAME`
- `STEAM_PASSWORD`

A GitHub prerelease builds and uploads the Dev Workshop variant. Publishing a full GitHub Release runs the Dev variant first and then the Stable variant; both ZIPs are attached to the same GitHub Release, and the release is finalized after the Stable Steam upload succeeds.

The Dev Workshop item is `3821765111`; the Stable item is `3821740168`. Both items must already exist and the Steam account must have permission to update them.
