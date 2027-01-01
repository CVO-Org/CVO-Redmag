#include "..\..\script_component.hpp"
/*
 * Use verified CBA placement without playing a drop animation during reload.
 *
 * Arguments: Unit <OBJECT>, Empty class <STRING>
 * Return Value: Item retained <BOOL>
 * Public: No
 */

params ["_unit", "_item"];

if (_unit canAdd [_item, 1, true]) exitWith {
    [_unit, _item] call CBA_fnc_addItem
};
if (GVAR(empties_noSpace) == "delete") exitWith {false};

// CBA returns false after placing the item outside the unit, even on a successful drop.
[_unit, _item, true, true] call CBA_fnc_addItem;
true
