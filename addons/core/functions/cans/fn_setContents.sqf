#include "..\..\script_component.hpp"
// Server API. Configuration changes invalidate pending work before replacing stock.
params ["_can","_id","_n",["_limit",0],["_inf",false]];
if (!isServer || {isRemoteExecuted && {remoteExecutedOwner != 2}} || {!alive _can} || {!(_can isKindOf "cvo_redmag_can_base")} ||
    {!(_id isEqualType "" && {_n isEqualType 0} && {_limit isEqualType 0} && {_inf isEqualType true})}) exitWith {false};
_id = toLowerANSI _id;
if !(_id in GVAR(roundTypeLevel)) exitWith {false};
private _resolved = [_id] call FUNC(resolveRoundType);
if (_resolved != "") then {_id = _resolved};
_limit = floor (_limit max 0);
private _cap = ([_can,_id,_limit] call FUNC(canSpec)) select 0;
if (_cap <= 0) exitWith {false};
if (_n < 0 || {_inf}) then {_n = _cap};
private _rev = (([_can] call FUNC(canState)) param [7,0]) + 1;
{
    private _job = GVAR(jobs) get _x;
    if ((_job select 1) findIf {(_x select 0) isEqualTo _can} >= 0) then {
        if ((_job select 4) == "refill") then {
            // Let ACE report partial progress against the old revision. Other cans still settle.
            [_job select 0,"interrupt","STR_cvo_redmag_core_Reconfigured"] remoteExecCall [QFUNC(canReply),_x];
        } else {
            [_x,[],"STR_cvo_redmag_core_Reconfigured"] call FUNC(settleCan);
        };
    };
} forEach keys GVAR(jobs);
[_can,[_id,floor _n,_limit,_inf,_cap,0,0,_rev,false]] call FUNC(publishCan);
true
