#include "..\..\script_component.hpp"
GVAR(operations) = [
    ["refill",(localize "STR_cvo_redmag_core_Refill")], ["unload",(localize "STR_cvo_redmag_core_Unload")],
    ["combine",(localize "STR_cvo_redmag_core_Combine")], ["split",(localize "STR_cvo_redmag_core_Split")],
    ["link",(localize "STR_cvo_redmag_core_Link")], ["join",(localize "STR_cvo_redmag_core_Join")], ["unlink",(localize "STR_cvo_redmag_core_Unlink")],
    ["loadBox",(localize "STR_cvo_redmag_core_LoadBox")], ["unloadBox",(localize "STR_cvo_redmag_core_UnloadBox")]
];
["cvo_redmag_inventoryChanged",{GVAR(menuCache) = []}] call CBA_fnc_addEventHandler;
["loadout",FUNC(scheduleNormalize)] call CBA_fnc_addPlayerEventHandler;
["unit",FUNC(scheduleNormalize)] call CBA_fnc_addPlayerEventHandler;
["ace_arsenal_displayClosed",FUNC(scheduleNormalize)] call CBA_fnc_addEventHandler;
[missionNamespace,"arsenalClosed",FUNC(scheduleNormalize)] call BIS_fnc_addScriptedEventHandler;
call FUNC(scheduleNormalize);

private _root = ["cvo_redmag_ammo",(localize "STR_cvo_redmag_core_Ammo"),"",{
    [FUNC(openDialog),[_this select 1,"refill"]] call CBA_fnc_execNextFrame;
},{
    !GVAR(working) && {[_this select 1] call FUNC(canWork)}
},FUNC(menuChildren),[],[0,0,0],2,[false,true,false,false,false]] call ace_interact_menu_fnc_createAction;
["CAManBase",1,["ACE_SelfActions"],_root,true] call ace_interact_menu_fnc_addActionToClass;

private _options = (missionNamespace getVariable ["cba_ui_ItemContextMenuOptions", createHashMap]) getOrDefault ["#Magazine", createHashMap];
private _id = "ace_magazinerepack_contextMenuRepackAction";
if !(_id in _options) then {
    {
        if ((_y select 1) == "STR_ace_magazinerepack_RepackMagazines") exitWith {_id = _x};
    } forEach _options;
};
if !(["#Magazine", _id] call CBA_fnc_removeItemContextMenuOption) then {
    WARNING("Could not remove ACE inventory repack option");
};

{
    _x params ["_op", "_label"];
    if (_op == "link") then {continue};
    private _category = ["#Magazine", "#All"] select (_op in ["refill","loadBox"]);
    [_category,["CONTAINER"],_label,[],"",[{true},FUNC(contextChoices)],{
        private _display = findDisplay 602;
        private _args = _display getVariable [_this select 5,[]];
        if (_args isNotEqualTo []) then {
            _display closeDisplay 2;
            [FUNC(chooseAction),_args] call CBA_fnc_execNextFrame;
        };
        false
    },false,_x,"cvo_redmag_core_" + _op] call CBA_fnc_addItemContextMenuOption;
} forEach GVAR(operations);

["#Magazine", ["CONTAINER"], [(localize "STR_cvo_redmag_core_Unavailable"), (localize "STR_cvo_redmag_core_Generic")], [], "", [
    {false}, {
        params ["_unit", "", "_class"];
        toLowerANSI _class in GVAR(packToRound) && {[_unit] call FUNC(isEligibleUnit)} && {([_class] call FUNC(packRound)) == ""}
    }
], {}, false, [], "cvo_redmag_core_inertPack"] call CBA_fnc_addItemContextMenuOption;
