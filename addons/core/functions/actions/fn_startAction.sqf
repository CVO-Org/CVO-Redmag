#include "..\..\script_component.hpp"
// Both UI paths bind requests to an immutable inventory snapshot.
params ["_unit","_request","_title","_before",["_reopen",false],["_reserved",false]];
if ((!_reserved && {GVAR(pending) isNotEqualTo []}) || {GVAR(working)} || {!([_unit] call FUNC(canWork))} || {!([_unit,objNull,["isNotInside"]] call ace_common_fnc_canInteractWith)}) exitWith {};
if (_before isNotEqualTo ([_unit] call FUNC(snapshot))) exitWith {
    GVAR(menuCache) = [];
    [(localize "STR_cvo_redmag_core_InvChanged")] call ace_common_fnc_displayTextStructured;
};
([_before,_request] call FUNC(plan)) params ["_duration","_final",["_draws",[]]];
if (_duration <= 0) exitWith {};
if (!_reserved && {_draws isNotEqualTo []}) exitWith {
    [_unit,"refill",_draws,[_unit,_request,_title,_before,_reopen,true],_duration] call FUNC(requestCan);
};
GVAR(working) = true;
GVAR(cancelWork) = false;
private _weapon = currentWeapon _unit;
private _vehicle = objectParent _unit;
private _lowered = weaponLowered _unit;
private _holster = GVAR(refill_holsterWhileLoading) && {isNull _vehicle};
private _ready = _weapon == "" || {!isNull _vehicle} || {!_holster && {_lowered}};
if (!_ready) then {
    if (_holster) then {
        _unit action ["SwitchWeapon",_unit,_unit,-1];
    } else {
        _unit action ["WeaponOnBack",_unit];
    };
};
private _state = [_weapon,_vehicle,_lowered,_holster,_ready,-1];
[_duration,[_unit,_request,_before,_final,_state,_reopen],FUNC(finishAction),FUNC(finishAction),_title,
    FUNC(progressCondition),["isNotInside"],false] call ace_common_fnc_progressBar;
