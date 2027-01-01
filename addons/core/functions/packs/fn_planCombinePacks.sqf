#include "..\..\script_component.hpp"
// Only paid-for partial packs participate. Full packs stay in their slots.
params ["_rows", "_request", "_budget"];
private _round = _request select 1;
([_round] call FUNC(packInfo)) params ["_class", "_size"];
if (_size < 1) exitWith {0};
private _time = GVAR(packs_combineTime);
private _parts = [];
private _total = 0;
{
    if !(_forEachIndex in (_request select 6)) then {continue};
    _x params ["_name", "_count"];
    if (_count <= 0 || {([_name] call FUNC(packRound)) != _round}) then {continue};
    if (_count >= ((GVAR(packToRound) get toLowerANSI _name) select 1)) then {continue};
    if ((count _parts + 1) * _time > _budget) exitWith {};
    _parts pushBack _x;
    _total = _total + _count;
} forEach _rows;
if (count _parts < 2) exitWith {0};
{_x set [1, 0]} forEach _parts;
// Keep surviving boxes in the selected containers.
{
    if (_total <= 0) exitWith {};
    _x set [0, _class];
    _x set [1, _total min _size];
    _total = (_total - _size) max 0;
} forEach _parts;
[_rows, _round, _total, false] call FUNC(putRounds);
count _parts * _time
