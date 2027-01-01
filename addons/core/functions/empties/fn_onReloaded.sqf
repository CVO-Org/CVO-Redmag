#include "..\..\script_component.hpp"
/*
 * Handle an empty magazine displaced by a reload.
 *
 * Arguments: Reloaded event <ARRAY>
 * Return Value: None
 * Public: No
 */

params ["_unit", "", "", "", "_oldMagazine"];
[_unit, _oldMagazine, false] call FUNC(handleEmpty);
