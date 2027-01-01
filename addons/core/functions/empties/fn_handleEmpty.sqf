#include "..\..\script_component.hpp"
/*
 * Filter both engine paths and claim each outgoing magazine once.
 *
 * Arguments: Unit <OBJECT>, outgoing magazine <ARRAY>, manual unload <BOOL>
 * Return Value: None
 * Public: No
 */

params ["_unit", "_magazine", "_manual"];
if (!GVAR(empties_enabled) || {_magazine isEqualTo []}) exitWith {};
_magazine params ["_class", "_ammo", "_id", "_creator"];
if (_ammo != 0 || {!([_unit] call FUNC(isEligibleUnit))}) exitWith {};

private _snapshot = _unit getVariable [QGVAR(inventorySnapshot), []];
if (_manual && {_snapshot isEqualTo []}) exitWith {}; // Script unload outside inventory.
private _entry = GVAR(magToBodyLoad) getOrDefault [toLowerANSI _class, []];
if (_entry isEqualTo []) exitWith {};
private _empty = (GVAR(bodies) get (_entry select 0)) select 2;
if (_empty == "") exitWith {};

// Default number formatting rounds adjacent engine IDs (e.g. 1.00003e+07).
private _key = format ["%1:%2", _creator toFixed 0, _id toFixed 0];
if (_key in GVAR(recentEmpties)) exitWith {};
GVAR(recentEmpties) set [_key, true];
[{GVAR(recentEmpties) deleteAt (_this select 0)}, [_key], 3] call CBA_fnc_waitAndExecute;

// Inventory reloads may also fire MagazineUnloaded, in either order.
// Pass the snapshot as an argument so closing the UI cannot cancel the cargo check.
private _args = [_unit, _class, _empty, _snapshot];
if (_snapshot isEqualTo []) then {
    _args call FUNC(retainEmpty);
} else {
    [FUNC(retainEmpty), _args] call CBA_fnc_execNextFrame;
};
