# 05 — Roadmap, Decisions & Open Questions

## Milestones

| Milestone | Status | Done | Still to do |
|-----------|--------|------|------------|
| **M0 — Skeleton** | Complete | HEMTT project, three addons, CBA/ACE setup, framework CI and GPL-2.0 licence. | No milestone work outstanding. |
| **M1 — Data layer** | Complete | Round/load schema, all three ammo modes, lookups and validator, vanilla mappings and packaging references. | No milestone work outstanding. |
| **M2 — Empties** | Implemented; live checks open | Retention callbacks, eligibility rules, container replacement and drop fallback; callback regression checks run in the VR suite. | Run the live event matrix in SP and on a dedicated server, including external containers and simultaneous unloads. |
| **M3 — Packs & refill** | Implemented; playtest checks open | Pack handling, mixed-load planners, timed actions, ACE menus/dialog and replacement for ACE Repack. Automated VR regression covers planners, inventory actions, modes and interruptions. | Finish the manual in-game checklist, especially weapon/seat restrictions, progress restoration, interface scaling and dedicated-server behavior. |
| **M4 — Ammo cans** | Implemented; multiplayer checks open | Configurable cans, server-authoritative stock and reservations, two-can refills, Eden/Zeus setup and ACE cargo/drag. Local dedicated-server run verified withdrawal, return and hold release on disconnect. | Run two-player contention and reconnect/JIP checks; see [M4 checks](../tests/m4_cans.md). |
| **M5 — Belts** | Implemented | Belt segments and boxes, link/unlink/join and load/unload workflows; compatible squad-weapon filtering. VR regression covers belt operations and mixed supplies from two cans. | No implementation work outstanding; remaining multiplayer validation is tracked under M4. |
| **M6 — Vanilla complete** | Implemented; presentation checks open | Local survey found 112 mapped magazines and 48 exclusions with no missing mappings. ACE Arsenal checks, icons and English/Ukrainian stringtables are in place; validator checks both languages and placeholders. | Check translated interface in-game and review provisional pack capacities. |
| **v1.0** | Planned | Release and playtest scope: balance, docs, Workshop page and signing keys. | Complete remaining M2–M6 checks, balance/playtest pass, then prepare and sign the release. |
| **v1.1** | Planned | Refill from vehicle/crate cargo and RHS/CUP compatibility patches. | Begin after v1.0 scope is signed off. |

**Current focus:** finish in-game validation for M2, M3 and M6, then run the
two-player M4 contention and reconnect checks. Implementation through M6 is in
place; remaining work is validation and release preparation.

## Risks

| Risk | Impact | Mitigation |
|------|--------|-----------|
| `Reloaded` EH misses some reload paths (scripted reloads, ACE, weapon swaps) | Empties occasionally lost | Write a test matrix in M2. Fallback: compare `magazinesAmmoFull` before and after on `Reloaded`/`Take`. |
| `MagazineUnloaded` count check misses the magazine (wrong container list, timing, or two players unloading into the same container at once) | Player gets an Empty while the 0-round magazine also stays in the container (one extra body) | Search the open inventory's containers one frame later; test each container type in M2. |
| Zeus remote-control is not detected reliably | Zeus-controlled units keep Empties or show actions | One eligibility function used everywhere. Zeus checklist in the test mission (M2). |
| Remove-and-re-add disturbs magazine order | Annoying for players | Only changed magazines are touched: each is removed on its own with `CBA_fnc_removeMagazine` (class + round count), and new ones are added with `CBA_fnc_addMagazine`. Nothing else is reshuffled. |
| Reused CBA or ACE code loses its attribution | GPL non-compliance | Keep the original copyright and author lines in the header of every reused or adapted file. |
| Vanilla mixed classes don't use `tracersEvery` consistently | Wrong ratios | The M1 survey records the ratio for every mixed class ([addons/ammo/README.md](../addons/ammo/README.md)). `cvo_redmag_tracerEvery` and `cvo_redmag_lastRoundsTracer` override it. |
| Fixed per-class mass (a near-empty pack weighs as much as a full one) | Minor weight inaccuracy | Real-world packs are small (10–50 rounds), so the error is small. |
| Real-world packaging data is missing for some calibers | Arbitrary sizes | Use the closest real analogue and record the source in config comments. |
| Huge third-party magazine counts make compat work heavy | Slow coverage | The generator tool, plus "unmapped magazine = vanilla behaviour" so nothing breaks. |
| ACE updates change interaction or progress bar APIs | Breakage | Pin a minimum ACE version and wrap ACE calls in `core`. |
| A CBA or ACE update breaks the removal of ACE's repack context menu entry (it reads CBA's internal `cba_ui_ItemContextMenuOptions`) | ACE's repack reappears in the inventory menu and deletes bodies | A warning is logged when the entry is not found; switch to ACE's fixed ID once a release has it; repack checklist in the test mission. |
| Three levels of pack items (cartridge, caliber, category) clutter the Arsenal | Long item lists, wrong packs picked | ACE Arsenal hides packs of other modes and has a CVO Redmag tab (D18). The vanilla Arsenal is not filtered. |
| Interaction menu cost with large inventories | FPS drops when opening the menu | Cached child generation, invalidated on `cvo_redmag_inventoryChanged` / `Take` / `Put`. |

## Decision log

| # | Decision | Date | Effect on the design |
|---|----------|------|----------------------|
| D1 | Name **CVO Redmag**, prefix **`cvo_redmag`** | 2026-11-08 | All classes, functions, settings and events use the prefix. |
| D2 | Mixed magazines are filled from **both ball and tracer cartridges**. There is no "mixed" cartridge. | 2026-11-08 | Introduces *loads* (single or mix), the split rule ([02 §3.1](02-gameplay.md#31-mixed-magazines)) and the `cvo_redmag_tracerCartridge` attribute. |
| D3 | **Players only.** AI and Zeus-controlled units are out of scope. | 2026-11-08 | Event handler on the player's unit only, `isEligibleUnit` check, AI settings removed. |
| D4 | Empty magazines are **items**. | 2026-11-08 | `CBA_MiscItem` classes, unchanged. |
| D5 | Packs and cans use **real-world packaging** where possible. | 2026-11-08 | Packaging table in [02 §2](02-gameplay.md#2-loose-rounds-packs), to be confirmed against references in M1. |
| D6 | Refilling **requires an Empty** (or a partial magazine). | 2026-11-08 | Loose rounds never become a magazine without a body. |
| D7 | **No consumable links.** Belts are linked from rounds alone. | 2026-11-08 | `requireLinks` setting and link items removed. |
| D8 | **Animations are out of scope for v1.** | 2026-11-08 | Actions use the ACE progress bar with no custom animation. |
| D9 | ~~Licence: Arma Public License – Share Alike (APL-SA).~~ Superseded by D19. | 2026-11-08 | — |
| D10 | Short on one cartridge in a mixed refill: **stop at the highest count that keeps the ratio**. | 2026-11-08 | As described in [02 §3.1](02-gameplay.md#31-mixed-magazines). |
| D11 | A mixed refill or belt link **can draw from two ammo cans at once** (ball can + tracer can). | 2026-11-08 | Server reserves from both cans in one request ([03 §4](03-technical.md#4-multiplayer--locality)). |
| D12 | **No bandoliers** for now. | 2026-11-08 | Packs are boxes and stripper clips only (D37). |
| D13 | **Three addons:** `main`, `core` (all code), `ammo` (all items and magazine mappings). | 2026-11-08 | Layout in [03 §1](03-technical.md#1-build--project-layout). Functions are `cvo_redmag_core_fnc_*`. |
| D14 | Functions are declared with **`CfgFunctions`**, not CBA `PREP`/XEH. | 2026-11-08 | `core/CfgFunctions.hpp`, one category per feature, `preInit`/`postInit` attributes for init. CBA script macros (`GVAR`, `FUNC`, ...) are kept. |
| D15 | Belts can be **linked without an Empty**, but the menu only offers belts for weapons used by the player or their squadmates. | 2026-11-08 | Exception to D6. Filter described in [02 §5.1](02-gameplay.md#51-which-belts-the-menu-offers). |
| D16 | **Ammo modes:** Basic (rounds by caliber, **default**), Complex (by cartridge, opt-in), Simple (by category). Server setting, fixed per mission. | 2026-11-08 | Round types, `resolveRoundType`/`loadCost`, packs per level ([02 §0](02-gameplay.md#0-ammo-modes)). |
| D17 | Simple-mode categories: `pistol`, `intermediate`, `rifle`, `antimateriel`, `shotgun`. 7.62×39 is `intermediate`. | 2026-11-08 | Category table in [02 §0](02-gameplay.md#0-ammo-modes). |
| D18 | ACE Arsenal **hides packs** that don't belong to the active mode, and gets a **custom right-panel tab** with all CVO Redmag items. | 2026-11-08 | [02 §0.1](02-gameplay.md#01-ace-arsenal), [03 §5.1](03-technical.md#51-ace-arsenal). `ace_arsenal` added to `core`'s dependencies. |
| D19 | Licence: **GPL-2.0** (replaces APL-SA, D9). | 2026-11-08 | Matches CBA and ACE, so their code may be reused with attribution. `LICENSE` file in M0. |
| D20 | ~~Items are added vest → uniform → backpack.~~ **Reverted:** items use the engine's order (uniform → vest → backpack). | 2026-11-08 | No custom container logic. |
| D21 | Magazines are removed one at a time with **`CBA_fnc_removeMagazine`** (class + round count). | 2026-11-08 | The rest of the inventory keeps its order ([03 §3.2](03-technical.md#32-inventory-manipulation)). |
| D22 | Magazines are added with **`CBA_fnc_addMagazine`** (`_verify = true`): engine order when there is room, otherwise vehicle cargo or the ground. | 2026-11-08 | Used for every added magazine, pack and belt ([03 §3.2](03-technical.md#32-inventory-manipulation)). |
| D23 | Manual unloads are caught with **`MagazineUnloaded`**. Where the 0-round magazine went is found by **counting 0-round magazines** (`magazinesAmmoCargo`) in the candidate containers against a baseline taken when the inventory opened. Found: it is **replaced with the Empty in that container**. Not found: the Empty is added to the player. Only while the inventory screen is open: unloads by scripts are ignored. | 2026-11-08 | `magazinesDetail` returns nothing for boxes and ground holders (tested in-game) and only weapon magazines for vehicles, so no ID search ([03 §3.1.1](03-technical.md#311-manual-unload-magazineunloaded)). |
| D24 | **ACE Magazine Repack is replaced** by CVO Redmag's repack, which turns every emptied magazine into an Empty. ACE's self-action is hidden (`condition = "false"`) and its inventory context menu entry is removed with `CBA_fnc_removeItemContextMenuOption`. | 2026-11-08 | [02 §4.1](02-gameplay.md#41-repacking-magazines), [03 §5.2](03-technical.md#52-replacing-ace-magazine-repack). `ace_magazinerepack` added to `core`'s dependencies. |
| D25 | **ACE assisted belt linking is disabled** for all weapons (`ace_reload_linkBelt` condition set to `"false"`). CVO Redmag's belt actions replace it. | 2026-11-08 | [03 §5.3](03-technical.md#53-disabling-ace-assisted-belt-linking). `ace_reload` added to `core`'s dependencies. |
| D26 | Rewritten rounds (combine, split, unload, return to a can) come out as the **active round type**, and every can is **converted to the active round type at mission start**. | 2026-11-08 | [02 §0](02-gameplay.md#0-ammo-modes), [03 §4](03-technical.md#4-multiplayer--locality). |
| D27 | Superseded by D40. | 2026-11-08 | Batch selection is now explicit. |
| D28 | **No *Give rounds* action.** Packs are shared through the inventory screen. | 2026-11-08 | Removed from [02 §2](02-gameplay.md#2-loose-rounds-packs). |
| D29 | The second can for a mixed load is the **nearest can holding the other cartridge within 5 m** of the player, picked automatically. | 2026-11-08 | [02 §6](02-gameplay.md#6-ammo-cans). |
| D30 | Magazine **ammo is validated per caliber** (`ammo[]` on each caliber), not per cartridge. | 2026-11-08 | The M1 survey showed that vanilla ball and tracer magazines often share one ammo class and that ball magazines may use tracer-coloured ammo; the load comes from `tracersEvery`. [04 §2](04-config.md#2-cfgcvoredmag). |
| D31 | `cvo_redmag_preferred` **is not inherited**: it only counts on the class that sets it. | 2026-11-08 | A base class can be preferred without every child becoming preferred too. [04 §3](04-config.md#3-mapping-magazines-cfgmagazines-attributes). |
| D32 | The config generator is an **offline Python tool** that reads PBOs through HEMTT, not an in-game script. | 2026-11-08 | No game launch needed; any mod's PBOs can be surveyed. [04 §6](04-config.md#6-compat-patches). |
| D33 | Vanilla specifics: **`mx100` is a `mag`**, not a `box`; **blank magazines** are excluded. | 2026-11-08 | `addons/ammo/calibers/*.hpp`, survey in `addons/ammo/README.md`. |
| D34 | **Tracer counts use both `tracersEvery` (N) and `lastRoundsTracer` (L):** a mix with *c* rounds holds `min(c, L) + floor(max(0, c − L) / N)` tracers. Every vanilla bullet has a tracer, so a "ball" magazine with `lastRoundsTracer = 4` is a mix of ball and tracer; the "reload tracer" classes only differ by tracer colour. | 2026-11-08 | Loads become `[cart, tracerCart, tracerEvery, lastTracers]`, keys `ball+tracer/N/L`; new optional attribute `cvo_redmag_lastRoundsTracer`. In Complex mode, refilling most magazines needs a few tracer rounds: with no tracer rounds, an Empty whose `lastRoundsTracer` > 0 cannot be filled. This is intended; there is no ball-only fallback. [02 §3.1](02-gameplay.md#31-mixed-magazines), [03 §2](03-technical.md#loads). |
| D35 | **A body includes its finish:** magazines with another model (`modelSpecial`) or other textures (`hiddenSelectionsTextures`) are different bodies with their own Empty. Class names and icons are not used to decide this. | 2026-11-08 | Vanilla gains `stanag30_sand`, `stanag_drum150_sand` / `_green`, `mx30_khaki` / `_black`, `mx100_khaki` / `_black` (17 bodies). Variants inherit the base body. The generator groups by appearance. [04 §2](04-config.md#2-cfgcvoredmag). |
| D36 | **One tracer cartridge per caliber**, whatever the tracer colour. The colour belongs to the magazine class. | 2026-11-08 | `556_tracer` and `65_tracer` replace the red / green / yellow cartridges, with one tracer pack each. Classes that only differ by colour share a *(body, load)*; the preferred class is the base class the others inherit from, and red for the plain STANAG tracers. [04 §2](04-config.md#2-cfgcvoredmag). |
| D37 | **Pack types are `box` and `clip` only.** `packet` is dropped: it behaved exactly like `box`. | 2026-11-09 | Packs sold in paper packets (e.g. 5.45×39) are `box` packs. The validator rejects any other `cvo_redmag_packType`. [04 §4](04-config.md#4-cvo-redmag-item-classes). |

## M3 playtest decisions

These decisions supersede earlier conflicting entries. The implementation is in
place; the manual in-game checklist remains open. See [the M3 checklist](../tests/m3_actions.md).

- **D38** Resolve tracer patterns from effective config with explicit exceptional overrides.
  Interval 1 or a final stack covering capacity means tracer only. Zero for both means ball only.
- **D39** Normalize detailed packs separately in player inventory. Preferred boxes, no Simple
  clips. Never normalize shared cargo or infer missing detail.
- **D40** Ammunition is a clickable ACE root. Quick actions handle one item, except combine.
  Batch actions and repacking belong in the dialog. Change load by unloading then refilling.
- **D41** Use the two-panel prototype, profile colours, compatible selection, per-magazine
  targets, container labels and live estimates. Reopen on management success only.
- **D42** Split with shared numeric and slider controls. Keep clip remainders on clips.
  Combining produces boxes. Retaining empty clips is deferred.
- **D43** Native pack tooltip counts come from the capacity macro. Leave ACE classes untouched.
- **D44** Load 1 second, unload 0.75, clip multiplier 0.4, repack sum of both times.
  Combine 3 seconds per pack, split one such interval. No batch discount.
- **D45** Preserve progress through interruptions. Support walking, stance changes, seat
  restrictions and client-side weapon restoration. See the gameplay rules.
- **D46** Modified items prefer the original container, superseding D20. Only identical rows
  in the same container are interchangeable. Consume compatible clips, partial boxes, full
  boxes and finally other clips.

## M4 decisions

The [approved M4 design](06-ammo-cans.md) supersedes the earlier can examples.
The single-player VR mission covers stock reservations, cancellation, two-can
refills and belt linking. Dedicated-server contention and reconnect behavior
still require a multiplayer session. See [M4 checks](../tests/m4_cans.md).

## M5 and M6 implementation

The Mk200, LIM-85 and Zafir use separate belt segments and boxes. The Navid
and SPMG use direct belts. The ACE menu checks weapons held by living squad
members before offering a link. The VR suite checks tracer conservation,
partial work, box round trips and mixed supplies from two cans.

The local infantry survey found 112 mapped magazines and 48 exclusions with
no missing mappings. The survey covers the installed game and its active
compatibility patches. Full and limited ACE Arsenal checks passed. English
and Ukrainian stringtables cover actions, settings, inventory previews, ammo
cans, round types and item names. The config validator checks both languages
and their format placeholders. Remaining work includes checking the translated
interface in-game and reviewing provisional pack capacities. Full pack masses
are within one Arma mass unit of the provisional ammo-can weights.
The local dedicated-server run verified a 20-round withdrawal, return and
release of a refill hold on disconnect. Two-player contention and reconnect
checks remain open.

## Open questions

None at the moment. New questions are added here as they come up.
