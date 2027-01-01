#include "..\..\script_component.hpp"
params ["_unit","_rows",["_can",objNull]];
private _choices = [];
private _compatible = [];
{
    if (!alive _x) then {continue};
    private _weapon = primaryWeapon _x;
    if (_weapon == "") then {continue};
    {
        _compatible pushBackUnique (toLowerANSI _x);
    } forEach (compatibleMagazines _weapon);
} forEach units group _unit;
{
    private _segment = _x;
    private _entry = _y;
    private _supported = _segment in _compatible || {_compatible findIf {
        private _box = GVAR(magToBodyLoad) getOrDefault [_x,[]];
        _box isNotEqualTo [] && {((GVAR(bodies) get (_box select 0)) select 3) == "box"} &&
        {(_box select 1) isEqualTo (_entry select 0)}
    } >= 0};
    if (!_supported) then {continue};
    private _request = ["link",[],_segment,_entry select 1];
    if (!isNull _can) then {
        private _sources = [_unit,_can,[["",-1,objNull]],[0],_entry select 0] call FUNC(canSources);
        if (_sources isEqualTo []) then {continue};
        _request append [_sources,2];
    };
    private _result = [_rows,_request] call FUNC(plan);
    if ((_result select 0) <= 0) then {continue};
    private _count = (_result select 1 select (count _rows)) select 1;
    private _label = getText (configFile >> "CfgMagazines" >> _segment >> "displayName");
    _choices pushBack [_request,format ["%1 (%2)",_label,_count]];
} forEach GVAR(beltToLoad);
_choices
