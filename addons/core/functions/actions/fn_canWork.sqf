#include "..\..\script_component.hpp"
// Turning and changing stance do not constitute walking.
params ["_unit", ["_starting",true]];
if (!([_unit] call FUNC(isEligibleUnit)) || {!alive _unit} || {_unit getVariable ["ACE_isUnconscious",false]}) exitWith {false};
private _vehicle = objectParent _unit;
if (!isNull _vehicle) exitWith {
    GVAR(refill_allowInVehicle) && {driver _vehicle != _unit} && {
        private _seat = (fullCrew _vehicle) select {(_x select 0) == _unit};
        if (_seat isEqualTo []) exitWith {false};
        (_seat select 0) params ["","_role","","","_ffv"];
        (_role == "cargo" && {!_ffv}) || {
            (_role == "commander" || {_ffv}) &&
            {currentWeapon _unit == "" || {weaponLowered _unit}}
        }
    }
};
private _anim = toLowerANSI animationState _unit;
if (underwater _unit || {[_unit] call ace_common_fnc_isSwimming} ||
    {["ladder","vault","meva","mfst","mspr","mrun","mtac","percmeva"] findIf {_anim find _x >= 0} >= 0}) exitWith {false};
if (!_starting) exitWith {true};
private _speed = vectorMagnitude velocity _unit;
if (!GVAR(refill_allowMoving) || {stance _unit == "PRONE"}) exitWith {_speed < 0.15};
_anim find "mwlk" >= 0 || {_speed <= 2.2}
