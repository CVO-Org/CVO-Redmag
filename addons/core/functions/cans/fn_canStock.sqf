#include "..\..\script_component.hpp"
// Group compatible boxes separately from clips. Retain exact row indices for deposits.
params ["_rows"];
private _groups = [];
{
    _x params ["_class","_count"];
    private _id = [_class] call FUNC(packRound);
    if (_id == "") then {continue};
    private _clip = getText (configFile >> "CfgMagazines" >> _class >> "cvo_redmag_packType") == "clip";
    private _i = _groups findIf {(_x select 0) == _id && {(_x select 1) == _clip}};
    if (_i < 0) then {_i = _groups pushBack [_id,_clip,0,[],_class]};
    private _group = _groups select _i;
    _group set [2,(_group select 2)+_count];
    (_group select 3) pushBack [_count,_forEachIndex];
} forEach _rows;
_groups
