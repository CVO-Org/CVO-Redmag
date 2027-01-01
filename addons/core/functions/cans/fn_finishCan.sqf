#include "..\..\script_component.hpp"
params ["_used","_args"];
if (GVAR(pending) isEqualTo []) exitWith {};
if ((GVAR(pending) select 6) == "finishing") exitWith {};
GVAR(pending) set [6,"finishing"];
GVAR(pending) params ["_token","_u"];
// The grant already holds the stock. Confirm only after an exact local inventory edit.
if (_used isNotEqualTo []) then {
    _args params ["_before","_after"];
    if (!alive _u || {_u != player} || {!([_u,_before,_after] call FUNC(applyPlan))}) then {_used = []};
};
GVAR(pending) set [4,_args];
[_u,_token,"finish",_used] remoteExecCall [QFUNC(canServer),2];
