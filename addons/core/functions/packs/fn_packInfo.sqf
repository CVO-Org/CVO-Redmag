#include "..\..\script_component.hpp"
// Active round ID -> [preferred pack class, capacity, display name].
params ["_round"];
private _entry = switch (GVAR(roundTypeLevel) getOrDefault [_round, ""]) do {
    case "category": {GVAR(categories) get _round};
    case "caliber": {(GVAR(calibers) get _round) select [1, 2]};
    case "cartridge": {(GVAR(cartridges) get _round) select [2, 2]};
    default {["", []]};
};
_entry params ["_name", "_packs"];
if (_packs isEqualTo []) exitWith {["", 0, _name]};
private _class = _packs select 0;
[_class, (GVAR(packToRound) get _class) select 1, _name]
