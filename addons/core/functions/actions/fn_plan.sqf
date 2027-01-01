#include "..\..\script_component.hpp"
// Public planner input [snapshot, [operation, selected row indices, load, target], seconds?].
// A zero duration always returns the untouched input. Indices refer to this snapshot only.
params ["_before", "_request", ["_budget", 1e9]];
_request params ["_op","_indices",["_load",[]],["_target",0]];
private _none = [0,_before];
// Can-only mode must never fall back to carried packs when a source disappears.
if (_op == "refill" && {(_request param [5,0]) == 2} && {(_request param [4,[]]) isEqualTo []}) exitWith {_none};
if (_op == "link") exitWith {[_before,_request,_budget] call FUNC(planLink)};
if (_indices isEqualTo [] || {count (_indices arrayIntersect _indices) != count _indices} ||
    {_indices findIf {!(_x isEqualType 0) || {_x != floor _x} || {_x < 0} || {_x >= count _before}} >= 0} ||
    {_target < 0} || {floor _target != _target}) exitWith {_none};
private _first = _before select (_indices select 0);
_first params ["_class","_n"];
private _key = [_first,_op] call FUNC(selectionGroup);
if (_key == "" || {_indices findIf {([_before select _x,_op] call FUNC(selectionGroup)) != _key} >= 0}) exitWith {_none};
if (_op == "split" && {count _indices != 1}) exitWith {_none};
if (_op in ["loadBox","unloadBox","join","unlink"]) exitWith {
    [_before,_op,_indices,_budget] call FUNC(planBelt)
};
if (_op == "repack") then {_key = ([_class] call FUNC(getBodyInfo)) select 0};
private _rows = +_before;
private _planner = switch _op do {
    case "refill": {FUNC(planRefill)};
    case "unload": {FUNC(planUnload)};
    case "repack": {FUNC(planRepack)};
    case "split": {FUNC(planSplitPack)};
    case "combine": {FUNC(planCombinePacks)};
    default {{0}};
};
private _args = [_op,_key,["",_class] select (_op == "split"),_n,_load,_target,_indices,_request param [4,[]],_request param [5,0]];
private _seconds = [_rows,_args,_budget] call _planner;
if (_seconds <= 0) exitWith {_none};
private _draws = [];
if (_op == "refill") then {
    {
        private _line = +_x;
        private _used = (_x select 2) - ((_rows select (count _before + _forEachIndex)) select 1);
        _line set [2,_used];
        if (_used > 0 || {_forEachIndex == 0}) then {_draws pushBack _line};
    } forEach (_request param [4,[]]);
    _rows resize count _before;
};
if (_draws isEqualTo []) exitWith {[_seconds,_rows]};
[_seconds,_rows,_draws]
