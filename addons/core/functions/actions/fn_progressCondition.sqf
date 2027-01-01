#include "..\..\script_component.hpp"
// ACE supplies elapsed time. Latch the initial transition, then reject deliberate weapon use.
params ["_args","_elapsed"];
_args params ["_unit","","","","_state"];
_state params ["_weapon","_vehicle","","_holster","_ready","_movingSince"];
if (GVAR(cancelWork) || {objectParent _unit isNotEqualTo _vehicle} || {!([_unit,false] call FUNC(canWork))}) exitWith {false};
if (((_args select 1) param [4,[]]) isNotEqualTo []) then {
    private _lines = GVAR(pending) param [3,[]];
    if (_lines isEqualTo [] || {_lines findIf {!([_unit,_x select 0,_x isNotEqualTo (_lines select 0),_x select 4] call FUNC(canReach))} >= 0}) then {GVAR(cancelWork) = true};
};
if (GVAR(cancelWork)) exitWith {false};
private _current = currentWeapon _unit;
private _anim = toLowerANSI animationState _unit;
if (_anim find "reload" >= 0 || {_anim find "throw" >= 0} || {cameraView == "GUNNER"} ||
    {_current != "" && {_current != _weapon}} || {inputAction "ReloadMagazine" > 0} || {inputAction "Throw" > 0}) exitWith {false};
if (!isNull _vehicle) exitWith {true};
private _safe = _current == "" || {!_holster && {weaponLowered _unit}};
if (_safe) then {_state set [4,true]};
if (_current == "" && {_weapon != ""} && {!_holster} && {_ready}) exitWith {false};
if (!_safe && {_ready || {_elapsed > 2.5}}) exitWith {false};
private _walking = _anim find "mwlk" >= 0;
private _speed = vectorMagnitude velocity _unit;
private _bad = if (stance _unit == "PRONE" || {!GVAR(refill_allowMoving)}) then {
    _walking || {_speed > 0.15}
} else {
    !_walking && {_speed > 2.2} && {_ready || {_elapsed > 2.5}}
};
if (!_bad) exitWith {_state set [5,-1]; true};
if (_movingSince < 0) exitWith {_state set [5,_elapsed]; true};
_elapsed - _movingSince < 0.35
