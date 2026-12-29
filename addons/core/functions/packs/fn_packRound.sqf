#include "..\..\script_component.hpp"
// A generic pack cannot be resolved upwards into a more detailed mode.
params ["_class"];
private _pack = GVAR(packToRound) getOrDefault [toLowerANSI _class, []];
if (_pack isEqualTo []) exitWith {""};
[_pack select 0] call FUNC(resolveRoundType)
