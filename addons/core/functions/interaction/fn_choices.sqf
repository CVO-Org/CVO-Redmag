#include "..\..\script_component.hpp"
// Cached [snapshot, leaves]. Every leaf binds an explicit set of snapshot indices.
params ["_unit"];
private _rows = [_unit] call FUNC(snapshot);
if (GVAR(menuCache) isNotEqualTo [] && {(GVAR(menuCache) select 0) isEqualTo _unit} &&
    {(GVAR(menuCache) select 1 select 0) isEqualTo _rows}) exitWith {GVAR(menuCache) select 1};
private _leaves = [];
private _groups = createHashMap;
private _seen = [];
{
    private _row = _x;
    private _id = _forEachIndex;
    _row params ["_class","_n","_container"];
    private _where = ["U","V","B"] param [[uniformContainer _unit,vestContainer _unit,backpackContainer _unit] find _container,"?"];
    private _cfg = configFile >> (["CfgMagazines","CfgWeapons"] select (_n == -1)) >> _class;
    private _name = format ["[%1] %2",_where,getText (_cfg >> "displayName")];
    if (_n > 0) then {_name = _name + format [" (%1/%2)",_n,getNumber (_cfg >> "count")]};
    private _group = [_row,"combine"] call FUNC(selectionGroup);
    if (_group != "") then {(_groups getOrDefault [_group,[],true]) pushBack _id};
    if (_row in _seen) then {continue};
    _seen pushBack _row;
    private _quantity = {_x isEqualTo _row} count _rows;
    if (_quantity > 1) then {_name = _name + format [" ×%1",_quantity]};
    {
        private _op = _x;
        private _key = [_row,_op] call FUNC(selectionGroup);
        if (_key == "") then {continue};
        private _loads = [[]];
        private _target = 0;
        if (_op == "refill") then {
            _target = (GVAR(bodies) get _key) select 1;
            if (_n == -1) then {_loads = [_key] call FUNC(compatibleLoads)};
        };
        if (_op == "split") then {_target = floor (_n / 2)};
        {
            private _request = [_op,[_id],_x,_target];
            if ((([_rows,_request] call FUNC(plan)) select 0) <= 0) then {continue};
            private _label = _name;
            if (_x isNotEqualTo []) then {_label = _name + " / " + ([_x] call FUNC(loadLabel))};
            _leaves pushBack [_request,_label];
        } forEach _loads;
    } forEach ["refill","unload","split","unlink","unloadBox"];
    if (toLowerANSI _class in GVAR(beltToLoad)) then {
        private _partners = [];
        {
            if (_forEachIndex == _id || {_x in _partners}) then {continue};
            if ((_x select 1) > 0 && {_forEachIndex < _id}) then {continue};
            private _op = ["join","loadBox"] select ((_x select 1) == -1);
            if (([_x,_op] call FUNC(selectionGroup)) == "") then {continue};
            private _request = [_op,[_id,_forEachIndex]];
            if ((([_rows,_request] call FUNC(plan)) select 0) <= 0) then {continue};
            _partners pushBack _x;
            private _label = if (_op == "join") then {
                format [localize "STR_cvo_redmag_core_JoinCount",_name,_x select 1]
            } else {
                _name + " / " + getText (configFile >> "CfgWeapons" >> (_x select 0) >> "displayName")
            };
            _leaves pushBack [_request,_label];
        } forEach _rows;
    };
} forEach _rows;
{
    if (count _y >= 2) then {
        _leaves pushBack [["combine",_y,[],0], format [localize "STR_cvo_redmag_core_CombineCount",([_x] call FUNC(packInfo)) select 2,count _y]];
    };
} forEach _groups;
// Squad weapons can change independently of the player's inventory.
GVAR(menuCache) = [_unit,[_rows,_leaves]];
GVAR(menuCache) select 1
