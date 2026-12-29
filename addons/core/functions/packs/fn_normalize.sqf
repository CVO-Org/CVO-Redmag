#include "..\..\script_component.hpp"
// Convert each detailed pack independently. No consolidation or conversion of active clips.
params ["_unit"];
if (!alive _unit || {!([_unit] call FUNC(isEligibleUnit))} || {call FUNC(getAmmoMode) == "complex"}) exitWith {};
private _before = [_unit] call FUNC(snapshot);
private _rows = +_before;
private _changed = false;
{
    _x params ["_class","_n","_container"];
    private _pack = GVAR(packToRound) getOrDefault [toLowerANSI _class, []];
    if (_pack isEqualTo []) then {continue};
    private _round = [_class] call FUNC(packRound);
    if (_round == "" || {_round == (_pack select 0)}) then {continue};
    ([_round] call FUNC(packInfo)) params ["_box","_cap"];
    if (_cap < 1) then {continue};
    _changed = true;
    _rows set [_forEachIndex, [_box,_n min _cap,_container]];
    if (_n > _cap) then {[_rows,_round,_n - _cap,false] call FUNC(putRounds)};
} forEach _before;
if (_changed) then {[_unit,_before,_rows] call FUNC(applyPlan)};
