#include "..\..\script_component.hpp"
// Server API returns signed quantity actually changed. Never touch reserved stock.
params ["_can","_amount"];
private _s = [_can] call FUNC(canState);
if (!isServer || {isRemoteExecuted && {remoteExecutedOwner != 2}} || {_s isEqualTo []} || {!alive _can} || {_s select 3} || {_s select 8}) exitWith {0};
private _n = _s select 1;
private _delta = round _amount max ((_s select 5)-_n) min (0 max ((_s select 4)-_n));
_s set [1,_n+_delta];
[_can,_s] call FUNC(publishCan);
_delta
