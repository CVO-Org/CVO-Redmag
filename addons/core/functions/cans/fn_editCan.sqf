#include "..\..\script_component.hpp"
params ["_can"];
disableSerialization;
private _s = [_can] call FUNC(canState);
if (_s isEqualTo []) exitWith {};
_s params ["_id","_n","_limit","_inf"];
private _keys = keys GVAR(roundTypeLevel);
_keys sort true;
private _labels = _keys apply {(([_x] call FUNC(packInfo)) select 2) + (["",(" " + (localize "STR_cvo_redmag_core_InactiveLabel"))] select (([_x] call FUNC(resolveRoundType)) == ""))};
if (!isNil "zen_dialog_fnc_create") exitWith {
    [(localize "STR_cvo_redmag_core_Configure"),[
        ["COMBO",(localize "STR_cvo_redmag_core_Ammo"),[_keys,_labels,_keys find _id]],
        ["EDIT",(localize "STR_cvo_redmag_core_Starting"),str _n],
        ["EDIT",(localize "STR_cvo_redmag_core_Capacity"),str _limit],
        ["CHECKBOX",(localize "STR_cvo_redmag_core_Infinite"),_inf]
    ],{
        params ["_values","_can"];
        _values params ["_id","_n","_cap","_inf"];
        [player,-1,"configure",[_can,_id,parseNumber _n,parseNumber _cap,_inf]] remoteExecCall [QFUNC(canServer),2];
    },{},_can] call zen_dialog_fnc_create;
};
private _d = (findDisplay 312) createDisplay "RscDisplayEmpty";
_d setVariable ["can",_can];
private _bg = _d ctrlCreate ["RscText",-1];
_bg ctrlSetPosition [0.15,0.24,0.7,0.5];
_bg ctrlSetBackgroundColor [0,0,0,0.96];
_bg ctrlCommit 0;
{
    _x params ["_label","_type"];
    private _y = 0.27+_forEachIndex*0.09;
    private _l = _d ctrlCreate ["RscText",-1];
    _l ctrlSetPosition [0.16,_y,0.32,0.06];
    _l ctrlSetText _label;
    _l ctrlCommit 0;
    private _c = _d ctrlCreate [_type,100+_forEachIndex];
    _c ctrlSetPosition [0.48,_y,[0.35,0.05] select (_forEachIndex == 3),0.06];
    _c ctrlCommit 0;
} forEach [[(localize "STR_cvo_redmag_core_Ammo"),"RscCombo"],[(localize "STR_cvo_redmag_core_RoundLabel"),"RscEdit"],[(localize "STR_cvo_redmag_core_Capacity"),"RscEdit"],[(localize "STR_cvo_redmag_core_InfiniteShort"),"RscCheckBox"],[(localize "STR_cvo_redmag_core_CanLabel"),"RscButton"]];
private _list = _d displayCtrl 100;
{_list lbSetData [_list lbAdd _x,_keys select _forEachIndex]} forEach _labels;
_list lbSetCurSel (_keys find _id);
(_d displayCtrl 101) ctrlSetText str _n;
(_d displayCtrl 102) ctrlSetText str _limit;
(_d displayCtrl 103) cbSetChecked _inf;
(_d displayCtrl 104) ctrlSetText (localize "STR_cvo_redmag_core_Apply");
(_d displayCtrl 104) ctrlAddEventHandler ["ButtonClick",{
    private _d = ctrlParent (_this select 0);
    private _list = _d displayCtrl 100;
    [player,-1,"configure",[_d getVariable "can",_list lbData (lbCurSel _list),
        parseNumber ctrlText (_d displayCtrl 101),parseNumber ctrlText (_d displayCtrl 102),cbChecked (_d displayCtrl 103)]] remoteExecCall [QFUNC(canServer),2];
    _d closeDisplay 1;
}];
