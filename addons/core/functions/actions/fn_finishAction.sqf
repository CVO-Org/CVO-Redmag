#include "..\..\script_component.hpp"
// Keep only elapsed work on cancellation. Never override a deliberate weapon action.
params ["_args","_elapsed","_duration","_error"];
_args params ["_unit","_request","_before","_final","_state","_reopen"];
GVAR(working) = false;
call FUNC(scheduleNormalize);
if (!([_unit] call FUNC(isEligibleUnit)) || {!alive _unit}) exitWith {
    if (GVAR(pending) isNotEqualTo [] && {(GVAR(pending) select 1) isEqualTo _unit} &&
        {(GVAR(pending) select 2) == "refill"}) then {
        [[],[]] call FUNC(finishCan);
    };
};
if (_error == 0 && {GVAR(refill_weaponRestoration) != "leave"} && {isNull objectParent _unit}) then {
    _state params ["_weapon","","_wasLowered"];
    if (_weapon != "" && {_weapon in weapons _unit}) then {
        if (currentWeapon _unit == "") then {_unit selectWeapon _weapon};
        private _lower = _wasLowered || {GVAR(refill_weaponRestoration) == "lowered"};
        [{
            _this params ["_unit","_weapon","_lower"];
            if (!GVAR(working) && {alive _unit} && {currentWeapon _unit == _weapon} && {weaponLowered _unit != _lower}) then {
                _unit action [["WeaponInHand","WeaponOnBack"] select _lower,_unit];
            };
        },[_unit,_weapon,_lower],0.6] call CBA_fnc_waitAndExecute;
    };
};
if ((_request param [4,[]]) isNotEqualTo []) exitWith {
    if (GVAR(pending) isEqualTo []) exitWith {};
    private _result = [_before,_request,[_elapsed min _duration,1e9] select (_error == 0)] call FUNC(plan);
    private _spent = _result param [2,[]];
    if (_spent isEqualTo [] || {_before isNotEqualTo ([_unit] call FUNC(snapshot))}) exitWith {[[],[]] call FUNC(finishCan)};
    private _used = (GVAR(pending) select 3) apply {
        private _can = _x select 0;
        private _i = _spent findIf {(_x select 0) isEqualTo _can};
        if (_i < 0) then {0} else {(_spent select _i) select 2}
    };
    [_used,[_before,_result select 1,_reopen,_error != 0,_request select 0]] call FUNC(finishCan);
};
if (_error != 0) then {_final = ([_before,_request,_elapsed min _duration] call FUNC(plan)) select 1};
if (_final isEqualTo _before) exitWith {};
if !([_unit,_before,_final] call FUNC(applyPlan)) exitWith {
    [(localize "STR_cvo_redmag_core_Cancelled")] call ace_common_fnc_displayTextStructured;
};
if ((_request select 0) == "refill") then {
    ["cvo_redmag_refillCompleted",[_unit,_final,_error != 0]] call CBA_fnc_localEvent;
};
if ((_request select 0) == "link") then {
    ["cvo_redmag_linkCompleted",[_unit,_final,_error != 0]] call CBA_fnc_localEvent;
};
if (_reopen && {_error == 0}) then {
    [FUNC(openDialog),[_unit,_request select 0]] call CBA_fnc_execNextFrame;
};
