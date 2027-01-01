#include "..\..\script_component.hpp"
// Bind the request at menu creation. A later inventory change invalidates it at start.
params ["_unit","_container","_class","_slot","_params","_id"];
if (GVAR(working) || {!([_unit] call FUNC(canWork))}) exitWith {false};
([_unit] call FUNC(choices)) params ["_rows","_leaves"];
private _row = [_unit,_container,_class,_rows,_slot] call FUNC(selectedRow);
if (_row < 0) exitWith {false};
_params params ["_op","_title"];
private _found = _leaves select {
    private _request = _x select 0;
    (_request select 0) == _op && {_row in (_request select 1)}
};
if (_found isEqualTo []) exitWith {false};
// Multiple partners need an explicit choice in the ACE self-menu.
if (count _found > 1 && {_op in ["join","loadBox"]}) exitWith {false};
(findDisplay 602) setVariable [_id,[_unit,_found select 0 select 0,_title,_rows,count _found > 1]];
true
