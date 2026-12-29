#include "..\..\script_component.hpp"
// Pair fullest receivers with emptiest donors. In Complex, commit only prefixes
// that remove exactly the tracer count required at the receiving end.
params ["_rows", "_request", "_budget"];
_request params ["", "_body", "_source"];
(GVAR(bodies) get _body) params ["", "_capacity", "_empty", "_type"];
if (_type != "mag") exitWith {0};
private _complex = call FUNC(getAmmoMode) == "complex";
private _order = [];
{
    if !(_forEachIndex in (_request select 6)) then {continue};
    _x params ["_class", "_count"];
    if (_count <= 0 || {_count >= _capacity}) then {continue};
    private _entry = GVAR(magToBodyLoad) getOrDefault [toLowerANSI _class, []];
    if (_entry isEqualTo [] || {(_entry select 0) != _body}) then {continue};
    if (_complex && {_source != ""} && {_class != _source}) then {continue};
    _order pushBack [-_count, _forEachIndex, _entry select 1];
} forEach _rows;
_order sort true;
private _time = GVAR(refill_timePerRound) * (1 + GVAR(refill_unloadMultiplier));
private _limit = floor (_budget / _time);
private _moved = 0;
private _stop = false;
{
    _x params ["", "_index", "_load"];
    private _receiver = _rows select _index;
    if ((_receiver select 1) <= 0) then {continue};
    for "_j" from (count _order - 1) to (_forEachIndex + 1) step -1 do {
        private _donor = _rows select ((_order select _j) select 1);
        private _from = _donor select 1;
        private _to = _receiver select 1;
        if (_to == _capacity || {_moved >= _limit}) exitWith {};
        if (_from <= 0 || {_complex && {(_receiver select 0) != (_donor select 0)}}) then {continue};
        private _possible = _from min (_capacity - _to);
        private _take = _possible min (_limit - _moved);
        if (_complex && {(_load select 1) != ""}) then {
            private _balance = 0;
            private _valid = 0;
            for "_n" from 1 to _possible do {
                if (([_load, _from - _n + 1] call FUNC(slotRound)) == (_load select 1)) then {_balance = _balance + 1};
                if (([_load, _to + _n] call FUNC(slotRound)) == (_load select 1)) then {_balance = _balance - 1};
                if (_balance == 0) then {
                    if (_n > _take) then {_stop = true} else {_valid = _n};
                };
            };
            _take = _valid;
        };
        _receiver set [1, _to + _take];
        _donor set [1, _from - _take];
        if (_take == _from) then {
            _donor set [0, _empty];
            _donor set [1, -1];
        };
        _moved = _moved + _take;
        if (_stop) exitWith {};
    };
    if (_stop || {_moved >= _limit}) exitWith {};
} forEach _order;
_moved * _time
