#include "..\..\script_component.hpp"
// CBA's double-click handler calls the show condition synchronously. Read the
// actual row tooltip while it still has focus. Never guess between unequal counts.
params ["_unit","_container","_class","_rows","_slot"];
private _matches = [];
{
    if ((_x select 0) == _class && {(_x select 2) isEqualTo _container}) then {_matches pushBack _forEachIndex};
} forEach _rows;
if (_matches isEqualTo []) exitWith {-1};
private _first = _matches select 0;
if (_matches findIf {(_rows select _x) isNotEqualTo (_rows select _first)} < 0) exitWith {_first};
private _display = findDisplay 602;
private _lists = (allControls _display) select {(_x getVariable ["cba_ui_containerType",""]) == _slot};
private _list = _lists param [0,controlNull];
if (isNull _list) then {
    private _slotIndex = ["UNIFORM_CONTAINER","VEST_CONTAINER","BACKPACK_CONTAINER"] find _slot;
    _list = _display displayCtrl ([633,638,619] param [_slotIndex,-1]);
};
private _pos = lbCurSel _list;
if (_pos < 0 || {_list lbData _pos != _class}) exitWith {-1};
private _tooltip = _list lbTooltip _pos;
private _cap = getNumber (configFile >> "CfgMagazines" >> _class >> "count");
private _pairs = _tooltip regexFind [format ["([0-9]+)/%1(?![0-9])",_cap]];
private _amount = _cap;
if (_pairs isNotEqualTo []) then {
    _amount = parseNumber (((_pairs select 0) select 1) select 0);
} else {
    if (_tooltip find format ["%1<br",_cap] < 0) then {_amount = -1};
};
private _i = _matches findIf {(_rows select _x select 1) == _amount};
_matches param [_i,-1]
