#include "..\..\script_component.hpp"
/*
 * Handle manual magazine removal.
 *
 * Arguments: MagazineUnloaded event <ARRAY>
 * Return Value: None
 * Public: No
 */

params ["_unit", "", "", "_magazine"];
[_unit, _magazine, true] call FUNC(handleEmpty);
