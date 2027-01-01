#include "..\..\script_component.hpp"
// Mutates only the planner's private rows. Split outputs must stay separate.
params ["_rows", "_round", "_amount", ["_merge", true]];
([_round] call FUNC(packInfo)) params ["_class", "_size"];
if (_size <= 0) exitWith {_amount};
if (_merge) then {
    {
        if (_amount <= 0) exitWith {};
        _x params ["_pack", "_count"];
        if (_count <= 0 || {_pack != _class} || {_count >= _size}) then {continue};
        private _take = _amount min (_size - _count);
        _x set [1, _count + _take];
        _amount = _amount - _take;
    } forEach _rows;
};
while {_amount > 0} do {
    private _take = _amount min _size;
    _rows pushBack [_class, _take, objNull];
    _amount = _amount - _take;
};
0
