#include "..\..\script_component.hpp"
// Release the entire hold, debit only completed rounds. Empty usage cancels the job.
params ["_owner","_used",["_why",""]];
if (!isServer || {isMultiplayer && {isRemoteExecuted && {remoteExecutedOwner != 2 && {remoteExecutedOwner != _owner}}}}) exitWith {};
private _job = GVAR(jobs) deleteAt _owner;
if (isNil "_job") exitWith {};
_job params ["_token","_lines","","","_op"];
private _commit = _why == "" && {count _used == count _lines};
{
    _x params ["_can","","_qty"];
    private _v = _used param [_forEachIndex,0];
    if ((!alive _can && {_op != "refill"}) || {!(_v isEqualType 0)} || {_v != floor _v} ||
        {_op == "transfer" && {_v == 0}} ||
        {if (_qty < 0) then {_v != _qty} else {_v < 0 || {_v > _qty}}}) then {_commit = false};
} forEach _lines;
{
    _x params ["_can","_id","_qty"];
    if (!alive _can) then {continue};
    private _s = [_can] call FUNC(canState);
    if ((_s select 7) != (_x select 3)) then {continue};
    if (_qty < 0) then {_s set [8,false]} else {_s set [5,(_s select 5)-_qty]};
    if (_commit && {!(_s select 3)}) then {
        _s set [1,(_s select 1)-(_used select _forEachIndex)];
        if (_qty < 0) then {
            _s set [0,_id];
            _s set [4,([_can,_id,_s select 2] call FUNC(canSpec)) select 0];
        };
    };
    [_can,_s] call FUNC(publishCan);
} forEach _lines;
// The client may already have respawned when the old unit disappears.
if (_owner > 0 && {_why != "Disconnected"}) then {
    [_token,["reject","commit"] select _commit,_why] remoteExecCall [QFUNC(canReply),_owner];
};
