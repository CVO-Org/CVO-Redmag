# M4 — Shared ammo cans

Eden places two configurable objects under CVO Redmag. Both use vanilla models
until custom art is available. Select an editable can in Zeus and press **Ctrl+E**
to configure it. This opens a native editor or the ZEN dialog when available.
Both paths set the round type, starting count (-1 fills), capacity (0 uses the
registry) and infinite supply. Storage has no unlimited option.

## Capacity and weight

| Round type | M19A1 | M2A1 | Provisional grams per round |
|---|---:|---:|---:|
| .338 Lapua Magnum | 150 | 300 | 30 |
| .338 Norma Magnum | 150 | 300 | 30 |
| .408 CheyTac | 120 | 200 | 45 |
| .45 ACP | 400 | 700 | 21 |
| .50 Beowulf | 150 | 300 | 32 |
| 12 gauge | 125 | 200 | 45 |
| 12.7×108 mm | 60 | 100 | 115 |
| 12.7×54 mm | 120 | 240 | 35 |
| 5.45×39 mm | 480 | 840 | 11 |
| 5.56×45 mm | 480 | 840 | 12 |
| 5.7×28 mm | 800 | 1400 | 6 |
| 5.8×42 mm | 420 | 750 | 13 |
| 6.5×39 mm Caseless | 360 | 640 | 16 |
| 6.5×39 mm | 360 | 640 | 17 |
| 7.62×39 mm | 320 | 560 | 17 |
| 7.62×51 mm | 240 | 400 | 24 |
| 7.62×54 mm R | 220 | 400 | 24 |
| 9.3×64 mm | 150 | 300 | 30 |
| 9×21 mm | 600 | 1000 | 12 |
| Pistol | 500 | 900 | 12 |
| Intermediate | 420 | 750 | 14 |
| Rifle | 240 | 400 | 24 |
| Anti-materiel | 60 | 100 | 115 |
| Shotgun | 125 | 200 | 45 |

Both have ACE cargo size 1 and allow dragging and carrying. Add the mass of all
rounds including reservations to the empty weight (1.7 kg small, 2.5 kg standard).
Infinite supply and disabled dynamic weight use full weight. Infinite cans display
∞ and accept matching returns without changing stock. They never change type.

At initialization the server resolves the most detailed type available for the
mission. More generic types stay inactive. Simple uses category capacities.
Overfilled cans retain their count and reject deposits until below capacity.
An empty finite can adopts the first returned type and its capacity, preserving
any explicit limit. A pending deposit locks the destination.

## Interaction and settings

Server defaults enable cans and dynamic weight. Interaction range is 2.5 m.
Secondary cans are searched within 5 m of the player. The timeout margin is
10 seconds. Excess withdrawals stay in the can unless ground overflow is selected.
Client defaults are Automatic sourcing, Important only notifications and
Backpack → Vest → Uniform for new boxes. The six orders include Arma default (Uniform → Vest → Backpack). Existing partial packs are filled in place during unloading.

The dialog defaults to Ammo Can and keeps the current tab after success.
Self-interaction keeps four tabs. Withdrawals use boxes. Select a box or clip
row for deposits. Select a refill source on the Refill tab. The preview
updates when a secondary can moves out of range or returns. The
selected magazines stay selected. In Ammo can only mode, an unavailable
source leaves the carried packs untouched. The standard M3
timings and target counts apply. Moving away from a participating can, moving
the can, cargo loading, destruction and curator edits interrupt active work.
Elapsed work is retained. Destroyed stock is lost without scripted cook-off.
An edit replaces the old stock and invalidates its revision. A late completion
cannot debit replacement stock.

## Server scripting API

Run mutations on the server. Save settled state only. Omit transient reservations
and locks from external saves. Persistence across restarts belongs to the mission.

```sqf
private _can = ["cvo_redmag_can_m2a1",_positionATL,"556_ball",640,0,false] call cvo_redmag_core_fnc_createCan;
private _state = [_can] call cvo_redmag_core_fnc_canState;
_state params ["_type","_count","_override","_infinite","_capacity","_held","_kg","_revision","_locked"];
private _actual = [_can,-20] call cvo_redmag_core_fnc_changeRounds;
[_can,_type,_count,_override,_infinite] call cvo_redmag_core_fnc_setContents;
```

The small class is `cvo_redmag_can_m19a1`. State is empty for unavailable objects.
Signed changes return the actual signed delta. The first four state fields can
be restored with setContents. JIP receives the published state. Missions that
restrict remote execution must allow `cvo_redmag_core_fnc_canServer` on the
server and `cvo_redmag_core_fnc_canReply` on clients including the host.

The global CBA event `cvo_redmag_canChanged` carries `[can, roundType, rounds]`
when the server initializes a can or changes its ammunition type or count.
Reservations and weight updates alone do not produce this event. A late
joining player can read the current stock through `canState`.

Inventory updates run on the owning client. The server reserves before granting
permission and releases unconfirmed holds on timeout or disconnect. This protocol
assumes a cooperating inventory client. It is not a durable cross-machine transaction.
