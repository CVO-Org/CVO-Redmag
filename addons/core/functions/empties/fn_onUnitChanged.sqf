#include "..\..\script_component.hpp"
/*
 * Move our handlers on respawn, team switch and changes of remote control.
 *
 * Arguments: New unit, previous unit <OBJECT>
 * Return Value: None
 * Public: No
 */

params ["_unit", "_previous"];

if (!isNull _previous) then {
    {
        _previous removeEventHandler _x;
    } forEach (_previous getVariable [QGVAR(retentionHandlers), []]);
    _previous setVariable [QGVAR(retentionHandlers), nil];
    _previous setVariable [QGVAR(inventorySnapshot), nil];
};

if !([_unit] call FUNC(isEligibleUnit)) exitWith {};
if (!isNil {_unit getVariable QGVAR(retentionHandlers)}) exitWith {};

private _handlers = [
    ["Reloaded", FUNC(onReloaded)],
    ["Take", {call FUNC(scheduleNormalize)}],
    ["FiredMan", {if (GVAR(working)) then {GVAR(cancelWork) = true}}],
    ["MagazineUnloaded", FUNC(onMagazineUnloaded)],
    ["InventoryOpened", FUNC(onInventoryOpened)],
    ["InventoryClosed", {
        (_this select 0) setVariable [QGVAR(inventorySnapshot), nil];
    }]
] apply {[_x select 0, _unit addEventHandler _x]};
_unit setVariable [QGVAR(retentionHandlers), _handlers];
