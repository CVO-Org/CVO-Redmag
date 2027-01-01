#include "..\..\script_component.hpp"
params ["_can","_u"];
private _s = [_can] call FUNC(canState);
if (_s isEqualTo []) exitWith {[]};
_s params ["_type","_n","","_inf"];
private _out = [];
private _size = ([_type] call FUNC(packInfo)) select 1;
private _rows = [_u] call FUNC(snapshot);
private _links = [];
{
    _x params ["_request","_label"];
    private _action = ["cvo_link_"+(_request select 2),_label,"",{
        (_this select 2) call FUNC(startAction);
    },{true},{},[_u,_request,(localize "STR_cvo_redmag_core_Link"),_rows],[0,0,0],10] call ace_interact_menu_fnc_createAction;
    _links pushBack [_action,[],_can];
} forEach ([_u,_rows,_can] call FUNC(linkChoices));
if (_links isNotEqualTo []) then {
    private _branch = ["cvo_link",(localize "STR_cvo_redmag_core_Link"),"",{},{true},{},[],[0,0,0],10] call ace_interact_menu_fnc_createAction;
    _out pushBack [_branch,_links,_can];
};
private _take = [_u,_can,_rows,false,_type,false,_size] call FUNC(transferPlan);
if ((_take select 0) > 0) then {
    private _action = ["cvo_take",(localize "STR_cvo_redmag_core_TakePack"),"",{(_this select 2) call FUNC(transfer)},{true},{},[_u,_can,false,_type,false,_size],[0,0,0],10] call ace_interact_menu_fnc_createAction;
    _out pushBack [_action,[],_can];
};
private _returns = [];
{
    _x params ["_id","_clip","_count"];
    if (_clip || {_id != _type && {_inf || {_n > 0}}}) then {continue};
    if ((([_u,_can,_rows,true,_id,false,_count] call FUNC(transferPlan)) select 0) <= 0) then {continue};
    private _action = ["cvo_return_"+_id,([_id] call FUNC(packInfo)) select 2,"",{(_this select 2) call FUNC(transfer)},{true},{},[_u,_can,true,_id,false,_count],[0,0,0],10] call ace_interact_menu_fnc_createAction;
    _returns pushBack [_action,[],_can];
} forEach ([_rows] call FUNC(canStock));
if (count _returns == 1) then {
    ((_returns select 0) select 0) set [1,(localize "STR_cvo_redmag_core_ReturnPacks")];
    _out append _returns;
};
if (count _returns > 1) then {
    _out pushBack [["cvo_return",(localize "STR_cvo_redmag_core_ReturnPacks"),"",{},{true},{},[],[0,0,0],10] call ace_interact_menu_fnc_createAction,_returns,_can];
};
_out
