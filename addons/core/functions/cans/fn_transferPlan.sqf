#include "..\..\script_component.hpp"
// Returns [allowed quantity, maximum, updated snapshot, reservation, truncated].
params ["_u","_can","_rows","_deposit","_id","_clip","_amount"];
private _none = [0,0,[],[],false];
private _s = [_can] call FUNC(canState);
if (_s isEqualTo [] || {!([_u,_can] call FUNC(canReach))}) exitWith {_none};
_s params ["_type","_n","_limit","_inf","","_held","","_rev","_locked"];
if (_locked || {_id == ""} || {_id != _type && {!_deposit || {_inf} || {_n > 0}}} ||
    {([_id] call FUNC(resolveRoundType)) != _id}) exitWith {_none};
([_id] call FUNC(packInfo)) params ["_class","_size"];
if (_size <= 0) exitWith {_none};
private _cap = ([_can,_id,_limit] call FUNC(canSpec)) select 0;
private _max = 0;
private _packs = [];
if (_deposit) then {
    {
        if ((_x select 0) == _id && {(_x select 1) == _clip}) exitWith {
            _max = _x select 2;
            _packs = _x select 3;
        };
    } forEach ([_rows] call FUNC(canStock));
    if (!_inf) then {_max = _max min (0 max (_cap-_n))};
} else {
    _max = [_n-_held,_cap] select _inf;
    if (GVAR(cans_drop) == 0) then {
        _max = [_u,_class,_size,_max] call FUNC(withdrawalCapacity);
    };
};
private _qty = floor (_max min (_amount max 0));
private _after = +_rows;
if (_deposit) then {
    _packs sort true;
    private _left = _qty;
    {
        if (_left <= 0) exitWith {};
        _x params ["_count","_idx"];
        private _take = _count min _left;
        (_after select _idx) set [1,_count-_take];
        _left = _left-_take;
    } forEach _packs;
} else {
    [_after,_id,_qty,false] call FUNC(putRounds);
};
[_qty,_max,_after,[_can,_id,[_qty,-_qty] select _deposit,_rev,getPosWorld _can],_qty < _amount]
