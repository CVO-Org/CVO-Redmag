#include "..\..\script_component.hpp"
/*
 * Snapshot zero-round cargo before the first inventory drag.
 *
 * Arguments: InventoryOpened event <ARRAY>
 * Return Value: Allow vanilla inventory <BOOL>
 * Public: No
 */

params ["_unit", ["_primary", objNull], ["_secondary", objNull]];
if (!GVAR(empties_enabled) || {!([_unit] call FUNC(isEligibleUnit))}) exitWith {false};

private _open = [_primary, _secondary];
private _baseline = ([_unit, _open] call FUNC(inventoryContainers)) apply {
    private _counts = createHashMap;
    {
        _x params ["_class", "_ammo"];
        if (_ammo != 0) then {continue};
        private _key = toLowerANSI _class;
        if (_key in GVAR(magToBodyLoad)) then {
            _counts set [_key, (_counts getOrDefault [_key, 0]) + 1];
        };
    } forEach magazinesAmmoCargo _x;
    [_x, _counts]
};
_unit setVariable [QGVAR(inventorySnapshot), [_open, _baseline]];
false
