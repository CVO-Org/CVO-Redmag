#include "..\..\script_component.hpp"
// Only this unscheduled RPC accepts network requests. Quantities >0 withdraw, <0 deposit.
if !(_this isEqualType [] && {(_this select [0,4]) isEqualTypeArray [objNull,0,"",[]]}) exitWith {};
params ["_u","_token","_op","_lines",["_seconds",0]];
if !(_seconds isEqualType 0) exitWith {};
if (!isServer || {isMultiplayer && {!isRemoteExecuted || {owner _u != remoteExecutedOwner}}} || {isNull _u} || {!isPlayer _u}) exitWith {};
private _owner = [2,owner _u] select isMultiplayer;
private _reject = {[_token,"reject","STR_cvo_redmag_core_CanChanged"] remoteExecCall [QFUNC(canReply),_owner]};
if (_op == "configure") exitWith {
    if !(_lines isEqualTypeArray [objNull,"",0,0,true]) exitWith {call _reject};
    if (isNull getAssignedCuratorLogic _u || {count _lines != 5} || {!((_lines select 0) in curatorEditableObjects getAssignedCuratorLogic _u)}) exitWith {call _reject};
    [{
        if !(_this call FUNC(setContents)) then {
            [_this select 5,"reject","STR_cvo_redmag_core_InvalidSettings"] remoteExecCall [QFUNC(canReply),_this select 6];
        };
    },_lines + [_token,_owner]] call CBA_fnc_execNextFrame;
};
private _job = GVAR(jobs) getOrDefault [_owner,[]];
// A repeated request must not reject the grant already in flight for this token.
if (_op != "finish" && {_job isNotEqualTo []} && {(_job select 0) == _token}) exitWith {};
if (_op == "finish") exitWith {
    if (_job isEqualTo [] || {(_job select 0) != _token} || {_u isNotEqualTo (_job select 3)}) exitWith {call _reject};
    [_owner,_lines] call FUNC(settleCan);
};
if (!(_op in ["transfer","refill"]) || {_job isNotEqualTo []} || {count _lines < 1} ||
    {count _lines > ([1,2] select (_op == "refill"))} || {_seconds < 0 || {_seconds > 86400}}) exitWith {call _reject};
private _ok = true;
private _seen = [];
{
    if !(_x isEqualTypeArray [objNull,"",0,0,[]]) exitWith {_ok = false};
    _x params ["_can","_id","_qty","_rev","_pos"];
    if !(_pos isEqualTypeArray [0,0,0]) exitWith {_ok = false};
    private _s = [_can] call FUNC(canState);
    if (_s isEqualTo [] || {_can in _seen} || {!([_u,_can,_forEachIndex > 0,_pos] call FUNC(canReach))} ||
        {floor _qty != _qty} || {abs _qty > 1000000} || {_op == "refill" && {_qty < 0}} ||
        {_op == "transfer" && {_qty == 0}} ||
        {_id == "" || {([_id] call FUNC(resolveRoundType)) != _id}}) exitWith {_ok = false};
    _seen pushBack _can;
    _s params ["_type","_n","_limit","_inf","","_held","","_version","_locked"];
    if (_locked || {_rev != _version} || {_id != _type && {_n > 0 || {_inf} || {_qty >= 0}}}) exitWith {_ok = false};
    if (!_inf && {(_qty > 0 && {_qty > _n - _held}) ||
        {_qty < 0 && {_n - _qty > (([_can,_id,_limit] call FUNC(canSpec)) select 0)}}}) exitWith {_ok = false};
} forEach _lines;
if (!_ok) exitWith {call _reject};
// Validate both sources before reserving either. Deposits lock the destination briefly.
{
    _x params ["_can","","_qty"];
    private _s = [_can] call FUNC(canState);
    if (_qty < 0) then {_s set [8,true]} else {_s set [5,(_s select 5)+_qty]};
    [_can,_s] call FUNC(publishCan);
} forEach _lines;
GVAR(jobs) set [_owner,[_token,+_lines,diag_tickTime + _seconds + GVAR(cans_margin),_u,_op]];
[_token,"ready"] remoteExecCall [QFUNC(canReply),_owner];
