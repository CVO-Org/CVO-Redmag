#include "..\..\script_component.hpp"
// Coalesce loadout, Arsenal and Take notifications. Never edit inside the engine event.
GVAR(menuCache) = [];
if (missionNamespace getVariable [QGVAR(normalizePending),false]) exitWith {};
GVAR(normalizePending) = true;
[{
    GVAR(normalizePending) = false;
    if (GVAR(pending) isEqualTo [] && {!GVAR(working)} && {!isNull player}) then {[player] call FUNC(normalize)};
}] call CBA_fnc_execNextFrame;
