#include "..\..\script_component.hpp"
params ["_msg",["_level",2]];
if (_level >= GVAR(cans_notify)) then {[_msg] call ace_common_fnc_displayTextStructured};
