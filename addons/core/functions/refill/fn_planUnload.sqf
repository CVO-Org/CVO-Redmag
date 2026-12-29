#include "..\..\script_component.hpp"
// Return only the rounds above the target, from the top of each selected magazine.
params ["_rows", "_request", "_budget"];
_request params ["","","","","","_target","_selected"];
private _time = GVAR(refill_timePerRound) * GVAR(refill_unloadMultiplier);
private _limit = floor (_budget / _time);
private _moved = 0;
private _valid = true;
{
    if (_moved >= _limit) exitWith {};
    private _row = _rows select _x;
    _row params ["_class", "_count"];
    if (_count <= _target) then {continue};
    (GVAR(magToBodyLoad) get toLowerANSI _class) params ["_body", "_pattern"];
    private _take = (_count - _target) min (_limit - _moved);
    private _left = _count - _take;
    private _cost = [_pattern, _count] call FUNC(loadCost);
    {
        _x params ["_round","_n"];
        private _pair = _cost select (_cost findIf {(_x select 0) == _round});
        _pair set [1, (_pair select 1) - _n];
    } forEach ([_pattern, _left] call FUNC(loadCost));
    {
        if (([_rows, _x select 0, _x select 1] call FUNC(putRounds)) > 0) then {_valid = false};
    } forEach _cost;
    if (_left == 0) then {
        _row set [0, (GVAR(bodies) get _body) select 2];
        _row set [1, -1];
    } else {
        _row set [1, _left];
    };
    _moved = _moved + _take;
} forEach _selected;
if (!_valid) exitWith {0};
_moved * _time
