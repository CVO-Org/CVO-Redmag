#include "..\..\script_component.hpp"
// Split exactly N from one matching pack. The two portions cannot auto-merge.
params ["_rows", "_request", "_budget"];
_request params ["", "_round", "_class", "_count", "", "_amount"];
private _time = GVAR(packs_combineTime);
if (_budget < _time || {_amount < 1} || {_amount >= _count} || {floor _amount != _amount}) exitWith {0};
private _index = (_request select 6) select 0;
if (((_rows select _index) select [0,2]) isNotEqualTo [_class, _count]) exitWith {0};
if (_index < 0 || {_round == ""} || {([_class] call FUNC(packRound)) != _round} || {(([_round] call FUNC(packInfo)) select 1) < 1}) exitWith {0};
(_rows select _index) set [1, _count - _amount];
[_rows, _round, _amount, false] call FUNC(putRounds);

_time
