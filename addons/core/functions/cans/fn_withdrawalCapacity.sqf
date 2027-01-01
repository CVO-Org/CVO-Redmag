#include "..\..\script_component.hpp"
// A partial pack occupies one slot. Bound each search by the remaining request.
params ["_unit","_class","_size","_limit"];
if (_size <= 0 || {_limit <= 0}) exitWith {0};
private _remaining = ceil (_limit / _size);
{
    if (_remaining <= 0) exitWith {};
    private _low = 0;
    private _high = 1;
    while {_high < _remaining && {_x canAdd [_class,_high]}} do {
        _low = _high;
        _high = (_high * 2) min _remaining;
    };
    // The upper bound may fit when it is the last pack requested.
    while {_low < _high} do {
        private _mid = ceil ((_low + _high) / 2);
        if (_x canAdd [_class,_mid]) then {
            _low = _mid;
        } else {
            _high = _mid - 1;
        };
    };
    _remaining = _remaining - _low;
} forEach ([_unit] call FUNC(placement));
if (_remaining == 0) exitWith {_limit};
(ceil (_limit / _size) - _remaining) * _size
