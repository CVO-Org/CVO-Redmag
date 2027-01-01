#include "..\..\script_component.hpp"
GVAR(cans) = [];
private _register = {
    params ["_can"];
    if !(_can isKindOf "cvo_redmag_can_base") exitWith {};
    GVAR(cans) pushBackUnique _can;
    if (isServer && {isNil {_can getVariable QGVAR(ledger)}}) then {
        [_can,_can getVariable ["cvo_redmag_round","556_ball"],_can getVariable ["cvo_redmag_start",-1],
            _can getVariable ["cvo_redmag_limit",0],_can getVariable ["cvo_redmag_infinite",false]] call FUNC(setContents);
    };
};
GVAR(registerCan) = _register;
addMissionEventHandler ["EntityCreated",{
    if (_this isKindOf "cvo_redmag_can_base") then {
        [GVAR(registerCan),[_this]] call CBA_fnc_execNextFrame;
    };
}];
{[_x] call _register} forEach (allMissionObjects "cvo_redmag_can_base");
if (isServer) then {
    addMissionEventHandler ["HandleDisconnect",{
        private _u = _this select 0;
        {if (((GVAR(jobs) get _x) select 3) isEqualTo _u) then {[_x,[],"Disconnected"] call FUNC(settleCan)}} forEach keys GVAR(jobs);
        false
    }];
};
[{
    if (isServer) then {
        {
            private _job = GVAR(jobs) get _x;
            private _unit = _job select 3;
            if (diag_tickTime > (_job select 2) || {isNull _unit} ||
                {(_job select 4) == "refill" && {!alive _unit}}) then {
                [_x,[],"STR_cvo_redmag_core_Expired"] call FUNC(settleCan);
            };
        } forEach keys GVAR(jobs);
    };
    GVAR(cans) = GVAR(cans) select {alive _x};
    {
        if (!isServer && {!local _x}) then {continue};
        private _s = [_x] call FUNC(canState);
        if (_s isEqualTo []) then {continue};
        if (isServer && {(_x getVariable ["cvo_redmag_dynamic",true]) != GVAR(cans_weight)}) then {
            _x setVariable ["cvo_redmag_dynamic",GVAR(cans_weight)];
            [_x,_s] call FUNC(publishCan);
        };
        if (local _x && {abs (getMass _x - (_s select 6)) > 0.01}) then {_x setMass (_s select 6)};
    } forEach GVAR(cans);
    if (!hasInterface) exitWith {};
    if (GVAR(pending) isNotEqualTo [] && {diag_tickTime > (GVAR(pending) select 5)}) then {
        GVAR(pending) = [];
        [(localize "STR_cvo_redmag_core_Timeout")] call FUNC(notifyCan);
    };
    disableSerialization;
    private _z = findDisplay 312;
    if (!isNull _z && {!(_z getVariable ["cvo_canEditor",false])}) then {
        _z setVariable ["cvo_canEditor",true];
        _z displayAddEventHandler ["KeyDown",{
            params ["","_key","","_ctrl"];
            if (!_ctrl || {_key != 18}) exitWith {false};
            private _can = (curatorSelected select 0) param [0,objNull];
            if !(_can isKindOf "cvo_redmag_can_base") exitWith {false};
            [_can] call FUNC(editCan);
            true
        }];
    };
},0.5] call CBA_fnc_addPerFrameHandler;
if (!hasInterface) exitWith {};
private _root = ["cvo_redmag_can",localize "STR_cvo_redmag_core_Ammo","",{
    [FUNC(openDialog),[_this select 1,"can",[],[],_this select 0]] call CBA_fnc_execNextFrame;
},{
    params ["_can","_u"];
    GVAR(pending) isEqualTo [] && {!GVAR(working)} && {[_u,_can] call FUNC(canReach)} && {[_u] call FUNC(canWork)}
},FUNC(canChildren),[],[0,0,0],10,[false,false,false,false,false],{
    params ["_can","","","_action"];
    private _s = [_can] call FUNC(canState);
    if (_s isEqualTo []) exitWith {};
    _action set [1,format ["%1 - %2 [%3]",localize "STR_cvo_redmag_core_Ammo",([_s select 0] call FUNC(packInfo)) select 2,
        [format ["%1/%2",_s select 1,_s select 4],"∞"] select (_s select 3)]];
}] call ace_interact_menu_fnc_createAction;
["cvo_redmag_can_base",0,[],_root,true] call ace_interact_menu_fnc_addActionToClass;
