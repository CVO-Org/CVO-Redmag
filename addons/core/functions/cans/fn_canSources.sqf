#include "..\..\script_component.hpp"
params ["_u","_can","_rows","_ids","_load"];
if (_ids isEqualTo []) exitWith {[]};
private _types = [];
{
    private _row = _rows select _x;
    private _pattern = _load;
    if ((_row select 1)>0) then {_pattern = (GVAR(magToBodyLoad) get toLowerANSI (_row select 0)) select 1};
    if (_pattern isEqualTo []) then {continue};
    {private _id = [_x] call FUNC(resolveRoundType); if (_id != "") then {_types pushBackUnique _id}} forEach (_pattern select [0,2]);
} forEach _ids;
private _out = [];
private _add = {
    params ["_box"];
    private _s = [_box] call FUNC(canState);
    if (_s isEqualTo [] || {_s select 8}) exitWith {false};
    _s params ["_id","_n","","_inf","","_held","","_rev"];
    if !(_id in _types) exitWith {false};
    if (!_inf && {_n <= _held} && {_box != _can}) exitWith {false};
    _out pushBack [_box,_id,[_n-_held,1000000] select _inf,_rev,getPosWorld _box];
    _types = _types - [_id];
    true
};
if !([_can] call _add) exitWith {[]};
if (_types isNotEqualTo []) then {
    {
        if (_x != _can && {[_u,_x,true] call FUNC(canReach)} && {[_x] call _add}) exitWith {};
    } forEach nearestObjects [_u,["cvo_redmag_can_base"],GVAR(cans_radius)];
};
_out
