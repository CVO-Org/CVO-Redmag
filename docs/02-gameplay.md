# 02 вЂ” Gameplay Design

All numbers below are **starting defaults**. Each is exposed as a CBA setting (see
[03 В§Settings](03-technical.md#6-cba-settings)) and will be tuned in playtests.

**Who it applies to:** only *eligible units*, meaning units a player controls as their own.
AI units and units a Zeus is remote-controlling behave exactly as in vanilla: they keep no
Empties and get no CVO Redmag actions.

---

## 0. Ammo modes

The mission maker (or server admin) picks an **ammo mode** with the CBA setting
`cvo_redmag_core_ammo_mode`. The mode decides how finely loose rounds are told apart, from
very detailed to very forgiving. It never changes the magazines themselves: a STANAG Empty is
still a STANAG Empty and only fits STANAG magazine classes.

| Mode | Loose rounds are told apart by | Example |
|------|-------------------------------|---------|
| **Complex** (opt-in) | **Cartridge**. Each magazine class uses its own cartridge. | A STANAG loaded with M855 uses *5.56Г—45 M855* rounds. A STANAG loaded with M855A1 uses *5.56Г—45 M855A1* rounds. Tracer magazines use tracer rounds. |
| **Basic** (default) | **Caliber**. Every magazine of one caliber uses one common cartridge. | STANAG magazines with M855, M855A1 or tracer all use *5.56Г—45* rounds. |
| **Simple** | **Category**. Calibers of the same kind share one common cartridge. | 5.56Г—45 STANAG and 5.45Г—39 AK magazines both use *intermediate* rounds. 7.62Г—51 and 7.62Г—54R magazines both use *rifle* rounds. |

The kind of loose round the active mode uses is called the **round type**: a cartridge in
Complex, a caliber in Basic, a category in Simple. In the rest of this document, "cartridge"
in the context of packs, cans and refilling means "round type" in Basic and Simple mode.

**What changes between modes**

- **Refilling an Empty:** the player still chooses which magazine class to make (M855, M855A1,
  tracer, mixed, вЂ¦). In Basic and Simple mode every choice costs the same common rounds, so
  switching ammo type is free. Only the magazine body has to match.
- **Mixed magazines** (В§3.1) only need two kinds of rounds in Complex mode. In Basic and
  Simple mode ball and tracer resolve to the same round type, so a mixed magazine is filled
  from that one type. The two-can draw (В§6) and the "running short" rule (D10) therefore only
  matter in Complex mode.
- **Unloading** gives back rounds of the active round type. In Basic mode, unloading an
  M855A1 magazine gives *5.56Г—45* rounds.

**Simple-mode categories**

| Category | Calibers |
|----------|----------|
| `pistol` | 9Г—21, .45 ACP, 5.7Г—28, other pistol and SMG calibers |
| `intermediate` | 5.56Г—45, 5.45Г—39, 5.8Г—42, 6.5Г—39 caseless, 7.62Г—39 |
| `rifle` | 7.62Г—51, 7.62Г—54R, .338 Norma/Lapua, 9.3Г—64, other full-power rifle calibers |
| `antimateriel` | 12.7 mm and larger sniper and anti-materiel calibers |
| `shotgun` | 12 gauge and other shotgun gauges (mostly third-party weapons) |

Every caliber must name one of these categories. Compat addons may add categories, but
the five above are the standard set.

**Packs and cans across modes**

- Each round type has its own pack items: *5.56Г—45 M855 (box of 20)* for Complex,
  *5.56Г—45 (box of 20)* for Basic, *Intermediate rounds (box of 30)* for Simple. Basic packs
  use the caliber's real-world packaging. Categories have no real-world packaging, so Simple
  packs use gameplay sizes.
- **Detailed items still work in simpler modes.** A pack or can holding a more detailed round
  type counts as the active one: in Simple mode, an *M855* pack counts as intermediate rounds.
  This keeps loadouts and crates made for Complex mode usable in every mode.
- **Whatever is rewritten becomes the active round type.** When a player combines, splits or
  unloads, or puts rounds back into a can, the rounds that come out are packs of the active
  round type. In Basic mode, combining an *M855* box with a *5.56Г—45* box gives *5.56Г—45*
  boxes.
- **Cans are converted when the mission starts.** The server converts every can's contents to
  the active round type: in Basic mode, an *M855* can becomes a *5.56Г—45* can with the same
  round count. Cans whose round type is more generic than the mode stay inert. The mode is
  fixed per mission, so no information that matters is lost.
- **Generic items don't work in more detailed modes.** In Complex mode, an *Intermediate*
  pack has no single cartridge, so it is inert and its tooltip says it is not used in this
  mode.
- **The mode is fixed for a mission.** The setting only takes effect after a mission restart,
  so packs and cans never change meaning mid-mission.

### 0.1 ACE Arsenal

- **Only the active mode's packs are shown.** ACE Arsenal hides every pack that is not of the
  active level: in Basic mode it shows *5.56Г—45* packs and hides *M855*, *M855A1*, *tracer*
  and *Intermediate* packs. This keeps the Arsenal short. Detailed packs that are already in
  a loadout still work (see above); they just aren't offered.
- **CVO Redmag tab:** ACE Arsenal gets a custom tab in the right-side panel that lists all of
  the mod's items for the active mode: Empties, packs and belt segments.
- The vanilla (Bohemia) Arsenal is not filtered and gets no tab.

---

## 1. Empty magazine retention

**Triggers:**
- a player **reloads** a weapon whose current magazine has 0 rounds, or
- a player **manually unloads** an empty magazine from a weapon through the inventory screen
  (dragging it out of the weapon).

| Situation | Result |
|-----------|--------|
| Magazine has a body defined in config, and there is inventory space | The matching **Empty** item is added to the inventory in the engine's usual order: uniform в†’ vest в†’ backpack. |
| No inventory space | The Empty goes into the vehicle's cargo if the player is in a vehicle, otherwise it is dropped at their feet (setting: `drop` / `delete`). |
| Magazine has no body defined | Vanilla behaviour: the magazine is deleted. |
| Partial magazine swapped out or unloaded | Vanilla behaviour: the engine keeps it with its round count. Nothing extra happens. |
| Empty magazine unloaded into the uniform, vest or backpack | The engine deletes it. The Empty is added to the player instead, as for a reload. |
| Empty magazine unloaded onto the ground, into a box or into a vehicle | The engine keeps a 0-round magazine in that container. CVO Redmag **replaces it with the Empty item** in the same container, so the player finds the Empty where they put it. |
| AI unit, or a unit a Zeus is remote-controlling | Vanilla behaviour. Out of scope. |

**Container order.** Modified items return to their original container when space permits.
New items and overflow use uniform, vest and backpack in engine order. With a full
inventory, magazines and packs go to vehicle cargo or the ground. The no-space
retention setting applies only to an Empty created on reload or manual weapon unload.

**Feedback:** no popup during combat. An optional subtle hint can be enabled with a client setting.

**Design notes**
- Empties are items, not magazines, so they can never be loaded into a weapon by accident.
- Empties weigh about the real weight of an empty body, which is far less than a loaded one.
  Players are encouraged to keep them but can drop them when weight matters.
- Empties are listed in the CVO Redmag tab of ACE Arsenal (В§0.1), so mission makers can hand them out.
- Magazines looted from AI are ordinary magazines. A player who empties one keeps its Empty.

---

## 2. Loose rounds (packs)

Loose rounds of one cartridge are carried as **packs**. A pack is a magazine class that no
weapon accepts. Because the engine tracks round count for magazines, a half-used box
"just works".

**Pack sizes follow real-world packaging** where a real equivalent exists. Fictional
cartridges (e.g. the 6.5 mm caseless used by the MX and Katiba) use the packaging of the
closest real cartridge. Starting list, to be confirmed against references in M1:

| Caliber | Real-world packaging | Pack items | Ammo can |
|---------|----------------------|------------|----------|
| 5.56Г—45 | 20-round boxes; 10-round stripper clips; M2A1 can | box 20, clip 10 | 840 |
| 7.62Г—51 | 20-round boxes | box 20 | TBC |
| 7.62Г—39 | 20-round boxes; sealed tins | box 20 | TBC |
| 5.45Г—39 | 30-round paper packets; sealed tins | box 30 | TBC |
| 9 mm / .45 ACP | 50-round boxes | box 50 | TBC |
| 6.5Г—39 cased | 6.5 Grendel: 20-round boxes | box 20 | TBC |
| 6.5Г—39 caseless (fictional) | Closest real analogue: 6.5 Grendel, 20-round boxes | box 20 | TBC |
| Marksman and sniper calibers | 10- or 20-round boxes | TBC | TBC |
| Other fictional calibers | Closest real analogue | TBC | TBC |

Tracer cartridges use the same packaging as ball (e.g. M856 in 20-round boxes). The
fictional 5.56 mm dual-purpose round of the SDAR is packed like ball.

Pack and can masses also use real-world weights. **Bandoliers are not included** for now.

**Pack handling.** The player's own inventory is normalized on loadout changes, pickups,
Arsenal close and unit changes. Each more detailed pack becomes its active type's preferred
box independently, including full packs. Identical partials are never combined automatically.
More generic packs remain inert. Simple mode has no clips. Shared cargo and AI are untouched.

- Combine selected compatible partial packs into boxes at 3 seconds per pack.
- Split one pack at the same single-pack cost. Enter a quantity or use the slider.
  Extracted rounds enter a box. A source clip keeps its remainder.
- Use the inventory to share packs. Double-clicking a carried pack opens its CBA options.

**Weight:** engine magazine mass is fixed per class, so a pack with 1 round left weighs the
same as a full one. Real-world packs are small (10вЂ“50 rounds), so this is a minor issue.

---

## 3. Refilling magazines

**A new magazine always needs a body.** Rounds go into an **Empty** or into a **partial
magazine**. Loose rounds alone never become a magazine.

**Entry points.** Select Ammunition at the root of ACE self-interaction to open
the management dialog. Expand it for Refill magazine, Unload magazine, Combine packs
and Split pack. Double-click a carried item for its CBA actions. Quick refill/unload
affects exactly one stored magazine. Loaded weapons are excluded.

**Management dialog.** Refill, Unload, Repack and Packs provide compatible multi-selection.
U, V and B identify uniform, vest and backpack. Select all covers the current group.
The preview shows the predicted results, ammunition budget and estimated time.
A successful management action reopens its tab with a cleared selection.
Cancellation and quick actions leave the dialog closed.

Refill selects one body type, fills the fullest selected partials first, then selected
Empties with the chosen load. A slider and numeric entry set the desired final count.
Existing partials retain their load. Items already at or above target stay unchanged.
Prefer compatible clips, partial boxes, full boxes and finally incompatible clips.
The default is 1 second per round or 0.4 seconds with a compatible clip.

**Handling.** Lower or holster the weapon before work. Raising, switching, drawing,
firing, reloading or throwing interrupts. Walking and stance changes are allowed by
default. Running, crawling, swimming, vaulting, climbing and unconsciousness interrupt.
Entering or leaving a vehicle interrupts. Passengers are allowed by default, including
commanders and FFV positions with lowered weapons. Drivers, pilots and gunners are excluded.
The client chooses whether to leave the weapon alone, restore its previous state or
restore lowered on success. The default is leave unchanged. Interruptions preserve work.

### 3.1 Mixed magazines

Some magazine classes mix ball and tracer, e.g. a belt with one tracer every 5 rounds, or a
magazine whose last rounds are tracers to warn that it is nearly empty. These are loaded from
**both** a ball cartridge and a tracer cartridge. There is no separate "mixed" round.

- **Tracer pattern:** two engine values of the magazine class (see
  [04 В§3](04-config.md#3-mapping-magazines-cfgmagazines-attributes)):
  - *L* = `lastRoundsTracer`: the last *L* rounds fired are tracers. They are the first *L*
    rounds loaded, at the bottom of the magazine.
  - *N* = `tracersEvery`: one tracer every *N* rounds among the rest (0 = none).
- **Split rule:** a mixed magazine holding *c* rounds contains
  `min(c, L) + floor(max(0, c в€’ L) / N)` tracers (the second term only when *N* в‰Ґ 2), and
  the rest ball. Examples:
  - a vanilla STANAG (*N* = 0, *L* = 4) with 30 rounds: 4 tracers and 26 ball;
  - a LIM-85 box (*N* = 4, *L* = 4) with 200 rounds: 4 + 49 = 53 tracers and 147 ball.
- **Most vanilla magazines are mixes.** Every vanilla bullet has a tracer, and almost every
  vanilla magazine has `lastRoundsTracer = 4`, so its last 4 rounds are tracers. Magazines with *N* = 1 or *L* at least capacity are all tracer, and only those with *N* = 0 and *L* = 0 (e.g. the
  CMR-76) are all ball (D34). In Basic and Simple mode this changes nothing, because ball and
  tracer are the same round type.
- **One tracer cartridge per caliber** (D36). The tracer colour (red, green, yellow) is
  drawn by the magazine class, not carried by the rounds, so any tracer rounds fill any
  tracer slot. When several magazine classes differ only by colour, refilling an Empty
  produces the preferred one.
- **Topping off** from *a* to *b* rounds uses `split(b) в€’ split(a)` of each cartridge.
- **Unloading** a mixed magazine with *c* rounds returns `split(c)`. Load-then-unload
  always returns exactly what went in, so there is nothing to exploit.
- **Running short:** if one of the two cartridges runs out, filling stops at the highest
  round count the remaining rounds can make in the correct pattern (decision D10). Because
  the last-round tracers are loaded first, an Empty with *L* > 0 cannot be filled at all
  without at least one tracer round in Complex mode.

In the engine a mixed magazine fires one ammo class and draws its tracers by the pattern
above. The ball/tracer split is CVO Redmag's bookkeeping of what went in and what comes out.

---

## 4. Unloading and changing loads

Unload selected magazines of the same ammunition group down to the target (default 0).
Magazines already below it stay unchanged. Return the rounds removed from the top to
compatible partial boxes first, then new boxes. A completely unloaded body becomes
an Empty. The default is 0.75 seconds per round. To change load, unload and then refill.

### 4.1 Repacking magazines

Repack is available exclusively in the management dialog. It replaces both ACE repack entries.
Select partials of one body and, in Complex mode, one magazine class. Move rounds from
the emptiest donors to the fullest receivers without changing the receiver class.
Mixed transfers must preserve the cartridge totals, so a tracer stack can remain in
the donor. An exhausted donor returns an Empty in its original container when possible.
Moving a round costs loading time plus unloading time (1.75 seconds by default).
Batch and individual operations use identical timing rules.

---

## 5. Belts

Belt-fed weapons (LMG box mags, MMG belts) use **bodies of type `box`** and loose **belt
segment** items. Belts are made from **rounds alone**: there are no link items to carry
or collect.

| Action | Input | Output | Default time |
|--------|-------|--------|-------------|
| **Link belt** | Loose rounds (packs or can), of one cartridge or a ball/tracer mix | Belt segment (up to the body's capacity) | 0.3 s / round |
| **Unlink belt** | Belt segment | Loose rounds | 0.15 s / round |
| **Join segments** | Two belt segments with the same load | One segment, up to max length | 3 s |
| **Load box** | Empty box body + belt segment | Loaded box magazine | 4 s |
| **Unload box** | Box magazine | Belt segment + empty box | 4 s |

Mixed belts follow the same split rule as mixed magazines (§3.1). Joining
segments preserves ball and tracer counts. When a full join would change the
mix, the second segment keeps the excess. If no transfer preserves the mix,
the action is unavailable.
segments preserves the total number of ball and tracer rounds. If a full
join would change that mix, the second segment keeps the excess rounds.
The action is unavailable when no transfer preserves the mix.

**Belt-only weapons** (an MMG with no box, where the magazine *is* the belt) skip the box step,
because the belt segment class is the loadable magazine. A disintegrating-link belt has no
reusable body, so linking one does not need an Empty. This is the one exception to the
"a magazine needs a body" rule (decision D15). For the same reason, emptying a belt-only
weapon keeps **no** Empty: the links fall away as it fires.

### 5.1 Which belts the menu offers

Linking creates a belt from nothing but rounds, so the number of possible belts is large.
To keep the interaction menu short, **Link belt** only offers belts for weapons that are
actually in use:

- the player's own weapons, and
- the weapons carried by the player's **squadmates** (the units in the player's group).

A belt is offered when its class, or a box magazine it can be loaded into, is in the
compatible magazines (`magazines[]` and `magazineWell[]`) of one of those weapons. For
example, a rifleman whose squad has an M249 gunner can link 5.56 belts for the M249, but is
not offered 7.62 belts unless someone in the squad carries a 7.62 MG.

The filter only decides what the menu lists: squadmates themselves get no actions. AI
squadmates' weapons count too, because the player may link a belt to hand to them.

**ACE assisted belt linking is disabled.** In ACE, an assistant can feed their own belt into
the gunner's weapon; ACE then uses up the assistant's magazine, which would destroy a box
body. CVO Redmag's belt actions replace it: the assistant links or joins a belt and hands it
over through the inventory.

---

## 6. Ammo cans

Open **Ammunition** on an M19A1 or M2A1 to see the contextual Ammo Can tab.
The ACE label shows the contents. Take Pack withdraws a single standard box,
including a partial last box. Return Packs deposits compatible boxes, smallest
partials first. It offers a type choice only for an empty can with multiple
eligible types. Use the dialog for clips or exact quantities. Transfers are instant.

Refill offers Automatic, Inventory only or Ammo can only. Automatic uses the
selected can first, then the nearest available can of the other required type,
then carried packs. The preview breaks down actual consumption. Magazine unloading
still goes to inventory. See [M4 settings and limits](06-ammo-cans.md).

## 7. AI and Zeus

Out of scope. AI units and Zeus-controlled units use vanilla magazines and behaviour.
CVO Redmag adds no event handlers to AI and shows no actions to a unit while a Zeus is
remote-controlling it.

---

## 8. Balance levers

| Lever | Effect |
|-------|--------|
| Ammo mode | The biggest lever: Complex makes supply of each cartridge matter, Simple makes almost any loose round useful. |
| `timePerRound` | The main cost of using loose ammo versus loaded mags. |
| Pack and can mass | How attractive loose ammo is for logistics (real-world weights by default). |
| `empties_enabled` off | Turns the mod into "loose ammo + top-off" only. |
| Tracer supply | Mixed magazines need tracer rounds, so mission makers control tracer use through crate contents. |
| Arsenal/crate contents | Mission makers choose loaded mags, Empties, or loose rounds. |
