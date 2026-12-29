#include "..\..\script_component.hpp"
/*
 * Replace an external zero-round magazine in place or give the player its body.
 *
 * Arguments: Player <OBJECT>, magazine and Empty classes <STRING>, snapshot <ARRAY>
 * Return Value: None
 * Public: No
 */

params ["_unit", "_class", "_empty", "_snapshot"];
if (!GVAR(empties_enabled) || {!([_unit] call FUNC(isEligibleUnit))}) exitWith {};

private _target = objNull;
if (_snapshot isNotEqualTo []) then {
    _target = [_unit, _class, _snapshot] call FUNC(findUnloadedMagazine);
};
private _kept = if (isNull _target) then {
    [_unit, _empty] call FUNC(addItemOrDrop)
} else {
    // Don't create a second body if another machine already removed the magazine.
    if !([_target, _class, 0] call CBA_fnc_removeMagazine) exitWith {false};
    _target addItemCargoGlobal [_empty, 1];
    true
};
if (!_kept) exitWith {};

["cvo_redmag_emptyRetained", [_unit, _empty, _class]] call CBA_fnc_localEvent;
["cvo_redmag_inventoryChanged", [_unit]] call CBA_fnc_localEvent;
if (GVAR(empties_hint)) then {
    hintSilent format [(localize "STR_cvo_redmag_core_Kept"), getText (configFile >> "CfgWeapons" >> _empty >> "displayName")];
};
