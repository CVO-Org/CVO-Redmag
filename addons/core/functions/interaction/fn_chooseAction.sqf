#include "..\..\script_component.hpp"
params ["_unit","_request","_title","_rows",["_pickLoad",false]];
private _op = _request select 0;
if (_op == "split" || {_pickLoad}) exitWith {
    [_unit,_op,_request,_rows] call FUNC(openDialog);
};
[_unit,_request,_title,_rows] call FUNC(startAction);
