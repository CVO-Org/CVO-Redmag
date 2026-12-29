#include "..\..\script_component.hpp"
params ["","_unit"];
([_unit] call FUNC(choices)) params ["_rows","_choices"];
private _children = [];
_choices = _choices + ([_unit,_rows] call FUNC(linkChoices));
{
    _x params ["_op","_title"];
    private _leaves = [];
    {
        _x params ["_request","_label"];
        if ((_request select 0) != _op) then {continue};

        private _action = [format ["cvo_redmag_%1_%2",_op,_forEachIndex],_label,"",{
            params ["","_player","_params"];
            _params params ["_request","_title","_rows"];
            [_player,_request,_title,_rows] call FUNC(chooseAction);
        },{true},{},[_request,_title,_rows],[0,0,0],2,[false,true,false,false,false]] call ace_interact_menu_fnc_createAction;
        _leaves pushBack [_action,[],_unit];
    } forEach _choices;
    if (_leaves isNotEqualTo []) then {
        private _branch = ["cvo_redmag_" + _op,_title,"",{},{true},{},[],[0,0,0],2,[false,true,false,false,false]] call ace_interact_menu_fnc_createAction;
        _children pushBack [_branch,_leaves,_unit];
    };
} forEach GVAR(operations);
_children
