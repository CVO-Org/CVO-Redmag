#include "..\..\script_component.hpp"
// Public: [unit, round type, count] -> rounds that could not be packed.
params ["_unit", "_type", "_count"];
if (_count <= 0 || {floor _count != _count} || {!([_unit] call FUNC(isEligibleUnit))}) exitWith {_count};
private _round = [_type] call FUNC(resolveRoundType);
private _before = [_unit] call FUNC(snapshot);
private _rows = +_before;
private _left = [_rows, _round, _count] call FUNC(putRounds);
if (_left > 0 || {!([_unit, _before, _rows] call FUNC(applyPlan))}) exitWith {_count};
0
