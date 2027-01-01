#include "..\..\script_component.hpp"
/*
 * Collect external inventory targets, including newly created ground holders.
 *
 * Arguments: Player <OBJECT>, open containers <ARRAY>
 * Return Value: Unique cargo objects <ARRAY>
 * Public: No
 */

params ["_unit", "_open"];

private _targets = [];
{
    if (!isNull _x && {!(_x isKindOf "CAManBase")}) then {
        _targets pushBackUnique _x;
    };
} forEach (_open + [objectParent _unit] + nearestObjects [_unit, ["WeaponHolder", "WeaponHolderSimulated"], 5]);

// A vest or backpack in external cargo can itself receive the magazine.
{
    {
        _targets pushBackUnique (_x select 1);
    } forEach everyContainer _x;
} forEach +_targets;
_targets
