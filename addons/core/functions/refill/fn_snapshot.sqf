#include "..\..\script_component.hpp"
// Rows are [class, rounds, origin]. -1 is an Empty, 0 means removed.
// Container cargo excludes magazines in weapons. Keep origins for exact removal.
params ["_unit"];
private _rows = [];
{
    private _container = _x;
    if (isNull _container) then {continue};
    {
        _x params ["_class", "_count"];
        private _key = toLowerANSI _class;
        if (_count > 0 && {_key in GVAR(magToBodyLoad) || {_key in GVAR(packToRound)} || {_key in GVAR(beltToLoad)}}) then {
            _rows pushBack [_class, _count, _container];
        };
    } forEach magazinesAmmoCargo _container;
    {
        if (toLowerANSI _x in GVAR(emptyToBody)) then {_rows pushBack [_x, -1, _container]};
    } forEach itemCargo _container;
} forEach [uniformContainer _unit, vestContainer _unit, backpackContainer _unit];
_rows
