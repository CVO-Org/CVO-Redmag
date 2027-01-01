#include "..\..\script_component.hpp"
params ["_before","_request","_budget"];
_request params ["","","_load","_target"];
private _none = [0,_before];
private _entry = GVAR(beltToLoad) getOrDefault [toLowerANSI _load,[]];
if (_entry isEqualTo [] || {_target <= 0} || {floor _target != _target}) exitWith {_none};
private _pattern = +(_entry select 0);
_pattern set [0,[_pattern select 0] call FUNC(resolveRoundType)];
_pattern set [1,[_pattern select 1] call FUNC(resolveRoundType)];
private _rows = +_before;
private _supply = createHashMap;
private _sources = _request param [4,[]];
private _only = (_request param [5,0]) == 2;
{
    _x params ["","_id","_available"];
    if (_available <= 0) then {continue};
    private _index = _rows pushBack ["",_available,objNull];
    (_supply getOrDefault [_id,[],true]) pushBack [-1,_index];
} forEach _sources;
{
    if (_only || {_forEachIndex >= count _before}) then {continue};
    private _round = [_x select 0] call FUNC(packRound);
    if (_round != "" && {(_x select 1) > 0}) then {
        (_supply getOrDefault [_round,[],true]) pushBack [_x select 1,_forEachIndex];
    };
} forEach _rows;
{_y sort true} forEach _supply;
private _count = 0;
private _limit = _target min (_entry select 1) min floor (_budget / 0.3);
for "_slot" from 1 to _limit do {
    private _round = [_pattern,_slot] call FUNC(slotRound);
    private _packs = _supply getOrDefault [_round,[]];
    if (_packs isEqualTo []) exitWith {};
    private _pack = _rows select (_packs select 0 select 1);
    _pack set [1,(_pack select 1)-1];
    if ((_pack select 1) == 0) then {_packs deleteAt 0};
    _count = _slot;
};
if (_count == 0) exitWith {_none};
private _draws = [];
private _index = count _before;
{
    private _line = +_x;
    private _available = _line select 2;
    if (_available <= 0) then {continue};
    private _used = _available - (_rows select _index select 1);
    _index = _index + 1;
    if (_used > 0) then {
        _line set [2,_used];
        _draws pushBack _line;
    };
} forEach _sources;
_rows resize count _before;
_rows pushBack [_load,_count,objNull];
[_count * 0.3,_rows,_draws]
