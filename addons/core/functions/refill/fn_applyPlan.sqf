#include "..\..\script_component.hpp"
// Validate all sources before editing. Roll back removed rows on an unexpected failure.
params ["_unit", "_before", "_after"];
private _remove = [];
private _add = [];
{
    if (_forEachIndex < count _before) then {
        private _old = _before select _forEachIndex;
        if (_old isEqualTo _x) then {continue};
        _remove pushBack _old;
    };
    if ((_x select 1) != 0) then {_add pushBack _x};
} forEach _after;
if (_remove isEqualTo [] && {_add isEqualTo []}) exitWith {false};

private _available = [_unit] call FUNC(snapshot);
private _valid = true;
{
    private _i = _available find _x;
    if (_i < 0) exitWith {_valid = false};
    _available deleteAt _i;
} forEach _remove;
if (!_valid) exitWith {false};

private _removed = [];
{
    _x params ["_class", "_count", "_container"];
    if (_count == -1) then {
        private _n = {_x == _class} count itemCargo _container;
        _container addItemCargoGlobal [_class, -1];
        _valid = ({_x == _class} count itemCargo _container) == _n - 1;
    } else {
        if !([_container, _class, _count] call CBA_fnc_removeMagazine) then {_valid = false};
    };
    if (!_valid) exitWith {};
    _removed pushBack _x;
} forEach _remove;
if (!_valid) exitWith {
    {
        _x params ["_class", "_count", "_container"];
        if (_count == -1) then {
            _container addItemCargoGlobal [_class, 1];
        } else {
            _container addMagazineAmmoCargo [_class, 1, _count];
        };
    } forEach _removed;
    false
};

// Replace existing rows before allocating space to new packs.
private _overflow = [];
private _order = [_unit] call FUNC(placement);
{
    _x params ["_class", "_count", "_container"];
    if (isNull _container && {!(GVAR(placement) in ["","UVB"])} && {([_class] call FUNC(packRound)) != ""}) then {
        private _idx = _order findIf {_x canAdd _class};
        if (_idx >= 0) then {_container = _order select _idx};
    };
    if (isNull _container || {!(_container canAdd _class)}) then {
        _overflow pushBack _x;
    } else {
        if (_count == -1) then {
            _container addItemCargoGlobal [_class, 1];
        } else {
            _container addMagazineAmmoCargo [_class, 1, _count];
        };
    };
} forEach _add;
{
    _x params ["_class", "_count"];
    if (_count == -1) then {
        [_unit, _class, true, true] call CBA_fnc_addItem;
    } else {
        [_unit, _class, _count, true, true] call CBA_fnc_addMagazine;
    };
} forEach _overflow;
["cvo_redmag_inventoryChanged", [_unit]] call CBA_fnc_localEvent;
true
