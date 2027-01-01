#include "..\..\script_component.hpp"
// [capacity, empty kg, kg per round]. Cartridge capacities inherit their caliber.
params ["_can","_id",["_limit",0]];
private _cfg = configOf _can;
private _key = (GVAR(cartridges) getOrDefault [_id,[_id]]) select 0;
private _entry = configFile >> "CfgCVORedmag" >> (["Calibers","Categories"] select (_key in GVAR(categories))) >> _key;
private _cap = (getArray (_entry >> "canCapacity")) param [getNumber (_cfg >> "cvo_redmag_size"),0];
if (_limit > 0) then {_cap = _limit};
[_cap,getNumber (_cfg >> "cvo_redmag_tare"),getNumber (_entry >> "roundGrams") / 1000]
