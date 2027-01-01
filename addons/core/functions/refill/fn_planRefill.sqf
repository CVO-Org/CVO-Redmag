#include "..\..\script_component.hpp"
// Target only selected rows. Empty bodies take the requested load, partials keep theirs.
params ["_rows", "_request", "_budget"];
_request params ["", "_body", "", "", "_load", "_targetCount", "_selected"];
private _strip = (GVAR(bodies) get _body) select 4;
private _targets = [];
private _sources = _request param [7,[]];
private _only = (_request param [8,0]) == 2;
private _base = count _rows;
{
    _x params ["","_id","_amount"];
    _rows pushBack ["",_amount,objNull];
} forEach _sources;
private _supply = createHashMap;
{
    _x params ["_class", "_n"];
    if (_n <= 0 && {_forEachIndex >= _base}) then {continue};
    if (_forEachIndex >= _base) then {
        private _id = (_sources select (_forEachIndex - _base)) select 1;
        (_supply getOrDefault [_id,[],true]) pushBack [-1,_n,_forEachIndex];
        continue;
    };
    if (_n == 0) then {continue};
    private _round = [_class] call FUNC(packRound);
    if (_round != "") then {
        if (_only) then {continue};
        private _clip = getText (configFile >> "CfgMagazines" >> _class >> "cvo_redmag_packType") == "clip";
        (_supply getOrDefault [_round, [], true]) pushBack [[1, [3, 0] select _strip] select _clip, _n, _forEachIndex];
        continue;
    };
    if !(_forEachIndex in _selected) then {continue};
    private _key = toLowerANSI _class;
    private _entry = GVAR(magToBodyLoad) getOrDefault [_key, []];
    if (_n == -1) then {
        if (_load isEqualTo [] || {_body != (GVAR(emptyToBody) getOrDefault [_key, ""])}) then {continue};
        _entry = [_body, _load];
    };
    if (_entry isEqualTo []) then {continue};
    _entry params ["_id", "_pattern"];
    if (_body != "" && {_id != _body}) then {continue};
    (GVAR(bodies) get _id) params ["", "_capacity", "", "_type", "_stripper"];
    if (_type != "mag" || {_n >= (_capacity min _targetCount)}) then {continue};
    private _result = if (_n == -1) then {[_id, _pattern] call FUNC(magazineFor)} else {_class};
    if (_result != "") then {_targets pushBack [-_n, _forEachIndex, _result, _capacity min _targetCount, _pattern, _stripper]};
} forEach _rows;
_targets sort true;
{_y sort true} forEach _supply;
private _spent = 0;
private _outOfTime = false;

{
    _x params ["", "_index", "_result", "_capacity", "_pattern", "_stripper"];
    private _target = _rows select _index;
    private _n = (_target select 1) max 0;
    private _resolved = +_pattern;
    _resolved set [0, [_pattern select 0] call FUNC(resolveRoundType)];
    _resolved set [1, [_pattern select 1] call FUNC(resolveRoundType)];
    for "_slot" from (_n + 1) to _capacity do {
        private _round = [_resolved, _slot] call FUNC(slotRound);
        private _packs = _supply getOrDefault [_round, []];
        if (_packs isEqualTo []) exitWith {};
        (_packs select 0) params ["_box", "", "_packIndex"];
        private _time = GVAR(refill_timePerRound);
        if (_stripper && {_box == 0}) then {_time = _time * GVAR(refill_stripperMultiplier)};
        if (_spent + _time > _budget) exitWith {_outOfTime = true};
        private _pack = _rows select _packIndex;
        _pack set [1, (_pack select 1) - 1];
        if ((_pack select 1) == 0) then {_packs deleteAt 0};

        _target set [0, _result];
        _target set [1, _slot];
        _spent = _spent + _time;
    };
    if (_outOfTime || {_spent >= _budget}) exitWith {};
} forEach _targets;
_spent
