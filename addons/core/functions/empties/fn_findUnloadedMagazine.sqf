#include "..\..\script_component.hpp"
/*
 * Find the destination whose zero-round count increased since inventory opened.
 *
 * Arguments: Unit <OBJECT>, class <STRING>, snapshot <ARRAY>
 * Return Value: Destination or objNull <OBJECT>
 * Public: No
 */

params ["_unit", "_class", "_snapshot"];
_snapshot params ["_open", "_baseline"];

private _key = toLowerANSI _class;
private _found = objNull;
{
    private _target = _x;
    private _index = _baseline findIf {(_x select 0) isEqualTo _target};
    private _before = 0;
    if (_index >= 0) then {
        _before = ((_baseline select _index) select 1) getOrDefault [_key, 0];
    };
    private _now = {(_x select 1) == 0 && {toLowerANSI (_x select 0) == _key}} count magazinesAmmoCargo _target;
    if (_now > _before) exitWith {_found = _target};
} forEach ([_unit, _open] call FUNC(inventoryContainers));
_found
