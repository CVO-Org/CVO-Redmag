#include "..\..\script_component.hpp"
params ["_u","_op","_lines","_args",["_duration",0]];
if (GVAR(working) || {GVAR(pending) isNotEqualTo []}) exitWith {};
GVAR(sequence) = GVAR(sequence)+1;
GVAR(pending) = [GVAR(sequence),_u,_op,_lines,_args,diag_tickTime+_duration+GVAR(cans_margin)+5,"requested"];
[_u,GVAR(sequence),_op,_lines,_duration] remoteExecCall [QFUNC(canServer),2];
