#include "..\..\script_component.hpp"
params ["_token","_status",["_msg",""]];
if (!hasInterface || {isMultiplayer && {!isRemoteExecuted || {remoteExecutedOwner != 2}}}) exitWith {};
if (_msg != "") then {_msg = localize _msg};
if (_token == -1) exitWith {[_msg] call FUNC(notifyCan)};
if (GVAR(pending) isEqualTo [] || {_token != (GVAR(pending) select 0)}) exitWith {};
GVAR(pending) params ["","_u","_op","_lines","_args","","_phase"];
if (_status == "interrupt") exitWith {
    if (!GVAR(working)) exitWith {[_msg,1] call FUNC(notifyCan)};
    GVAR(cancelWork) = true;
    [_msg,1] call FUNC(notifyCan);
};
if (_status == "ready") exitWith {
    // A retransmitted grant must not start a second action or apply the inventory edit twice.
    if (_phase != "requested") exitWith {};
    GVAR(pending) set [6,"granted"];
    if (!alive _u || {_u != player} || {_lines findIf {!([_u,_x select 0,_x isNotEqualTo (_lines select 0),_x select 4] call FUNC(canReach))} >= 0}) exitWith {
        [[],[]] call FUNC(finishCan);
    };
    if (_op == "refill") exitWith {
        _args call FUNC(startAction);
        if (!GVAR(working)) then {[[],[]] call FUNC(finishCan)};
    };
    if ((_args select 0) isNotEqualTo ([_u] call FUNC(snapshot))) exitWith {[[],[]] call FUNC(finishCan)};
    private _line = _lines select 0;
    _line params ["_can","_id","_qty"];
    if (_qty > 0 && {GVAR(cans_drop) == 0}) then {
        // Capacity may have changed independently of the Redmag inventory snapshot.
        ([_id] call FUNC(packInfo)) params ["_class","_size"];
        _qty = [_u,_class,_size,_qty] call FUNC(withdrawalCapacity);
        private _after = +(_args select 0);
        [_after,_id,_qty,false] call FUNC(putRounds);
        _args set [1,_after];
        if (_qty != (_line select 2)) then {_args set [4,1]};
        _line set [2,_qty];
    };
    if (_qty == 0) exitWith {[[],[]] call FUNC(finishCan)};
    [[_qty],_args] call FUNC(finishCan);
};
GVAR(pending) = [];
if (_status != "commit") exitWith {
    if (_op == "refill" && {GVAR(working)}) then {GVAR(cancelWork) = true};
    if (_msg == "") then {_msg = (localize "STR_cvo_redmag_core_TransferCancelled")};
    [_msg] call FUNC(notifyCan);
};
_args params ["_before","_after",["_reopen",false],["_interrupted",false]];
call FUNC(scheduleNormalize);
private _qty = (_lines select 0) select 2;
if (_op == "transfer") exitWith {
    [format [localize (["STR_cvo_redmag_core_Withdrawn","STR_cvo_redmag_core_Returned"] select (_qty < 0)),abs _qty],_args param [4,0]] call FUNC(notifyCan);
};
if ((_args param [4,"refill"]) == "link") exitWith {
    ["cvo_redmag_linkCompleted",[_u,_after,_interrupted]] call CBA_fnc_localEvent;
    if (_interrupted) then {[(localize "STR_cvo_redmag_core_LinkInterrupted"),1] call FUNC(notifyCan)};
};
["cvo_redmag_refillCompleted",[_u,_after,_interrupted]] call CBA_fnc_localEvent;
if (_interrupted) then {[(localize "STR_cvo_redmag_core_RefillInterrupted"),1] call FUNC(notifyCan)};
if (_reopen && {!_interrupted} && {[_u,(_lines select 0) select 0] call FUNC(canReach)}) then {
    [FUNC(openDialog),[_u,"refill",[],[],(_lines select 0) select 0]] call CBA_fnc_execNextFrame;
};
