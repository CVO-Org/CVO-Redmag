#include "..\..\script_component.hpp"
params ["_can","_s"];
_s params ["_id","_n","_limit","_inf","_cap"];
private _previous = _can getVariable [QGVAR(ledger),[]];
([_can,_id,_limit] call FUNC(canSpec)) params ["","_tare","_kg"];
private _weight = _tare + _kg * ([_n,_cap] select (_inf || {!GVAR(cans_weight)}));
_s set [6,_weight];
_can setVariable ["cvo_redmag_dynamic",GVAR(cans_weight)];
_can setVariable [QGVAR(ledger),+_s];
_can setVariable [QGVAR(contents),+_s,true];
_can setVariable ["cvo_redmag_can_rounds",_n,true];
if (local _can) then {_can setMass _weight};
if (_previous isEqualTo [] || {(_previous select 0) != _id} || {(_previous select 1) != _n}) then {
    ["cvo_redmag_canChanged",[_can,_id,_n]] call CBA_fnc_globalEvent;
};
