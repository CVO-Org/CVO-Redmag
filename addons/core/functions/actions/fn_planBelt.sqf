#include "..\..\script_component.hpp"
params ["_before","_op","_indices","_budget"];
private _none = [0,_before];
private _first = _before select (_indices select 0);
_first params ["_class","_n"];
if (_op == "unloadBox") exitWith {
    if (count _indices != 1 || {_budget < 4}) exitWith {_none};
    private _info = [_class] call FUNC(getBodyInfo);
    private _pattern = (GVAR(magToBodyLoad) get toLowerANSI _class) select 1;
    private _match = [_pattern,_info select 2];
    private _segments = keys GVAR(beltToLoad) select {(GVAR(beltToLoad) get _x) isEqualTo _match};
    if (_segments isEqualTo [] || {_n > (_info select 2)}) exitWith {_none};
    _segments sort true;
    private _rows = +_before;
    _rows set [_indices select 0,[_info select 3,-1,_first select 2]];
    _rows pushBack [_segments select 0,_n,objNull];
    [4,_rows]
};
if (_op == "loadBox") exitWith {
    if (count _indices != 2 || {_budget < 4}) exitWith {_none};
    private _boxIndex = _indices findIf {(_before select _x select 1) == -1};
    if (_boxIndex < 0) exitWith {_none};
    private _box = _indices select _boxIndex;
    private _belt = _indices select (1-_boxIndex);
    private _segment = _before select _belt;
    private _entry = GVAR(beltToLoad) getOrDefault [toLowerANSI (_segment select 0),[]];
    if (_entry isEqualTo []) exitWith {_none};
    private _info = [_before select _box select 0] call FUNC(getBodyInfo);
    if ((_entry select 1) != (_info select 2) || {(_segment select 1) > (_info select 2)}) exitWith {_none};
    private _mag = [_info select 0,_entry select 0] call FUNC(magazineFor);
    if (_mag == "") exitWith {_none};
    private _rows = +_before;
    (_rows select _box) set [0,_mag];
    (_rows select _box) set [1,_segment select 1];
    (_rows select _belt) set [1,0];
    [4,_rows]
};
if (_op == "unlink") exitWith {
    if (count _indices != 1) exitWith {_none};
    private _count = _n min floor (_budget / 0.15);
    if (_count <= 0) exitWith {_none};
    private _rows = +_before;
    private _pattern = (GVAR(beltToLoad) get toLowerANSI _class) select 0;
    private _left = _n - _count;
    private _cost = [_pattern,_n] call FUNC(loadCost);
    {
        _x params ["_round","_amount"];
        private _pair = _cost select (_cost findIf {(_x select 0) == _round});
        _pair set [1,(_pair select 1)-_amount];
    } forEach ([_pattern,_left] call FUNC(loadCost));
    private _valid = true;
    {
        if (([_rows,_x select 0,_x select 1] call FUNC(putRounds)) > 0) exitWith {_valid = false};
    } forEach _cost;
    if (!_valid) exitWith {_none};
    (_rows select (_indices select 0)) set [1,_left];
    [_count * 0.15,_rows]
};
if (_op == "join") exitWith {
    if (count _indices != 2 || {_budget < 3}) exitWith {_none};
    private _second = _before select (_indices select 1);
    private _entry = GVAR(beltToLoad) get toLowerANSI _class;
    private _capacity = _entry select 1;
    private _moved = (_capacity - _n) min (_second select 1);
    // Joining changes the tracer positions. Only accept a length that preserves both totals.
    private _pattern = _entry select 0;
    private _donor = _second select 1;
    private _tracers = {([_pattern,_this] call FUNC(splitLoad)) param [1,["",0]] select 1};
    private _total = (_n call _tracers) + (_donor call _tracers);
    while {_moved > 0 && {((_n+_moved) call _tracers) + ((_donor-_moved) call _tracers) != _total}} do {
        _moved = _moved - 1;
    };
    if (_moved == 0) exitWith {_none};
    private _rows = +_before;
    (_rows select (_indices select 0)) set [1,_n + _moved];
    (_rows select (_indices select 1)) set [1,(_second select 1) - _moved];
    [3,_rows]
};
_none
