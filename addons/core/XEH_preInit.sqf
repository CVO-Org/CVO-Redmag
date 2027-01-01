#include "script_component.hpp"
// Register during CBA extended preInit, including the Eden editor.
[
    QGVAR(ammo_mode),
    "LIST",
    [(localize "STR_cvo_redmag_core_Mode"), (localize "STR_cvo_redmag_core_ModeTip")],
    [QUOTE(PREFIX_BEAUTIFIED), (localize "STR_cvo_redmag_core_AmmoGroup")],
    [["complex", "basic", "simple"], [(localize "STR_cvo_redmag_core_Complex"), (localize "STR_cvo_redmag_core_Basic"), (localize "STR_cvo_redmag_core_Simple")], 1],
    CBA_SETTING_GLOBAL,
    {},
    true // needs mission restart
] call CBA_fnc_addSetting;

private _category = [QUOTE(PREFIX_BEAUTIFIED), (localize "STR_cvo_redmag_core_EmptyGroup")];
[
    QGVAR(empties_enabled), "CHECKBOX",
    [(localize "STR_cvo_redmag_core_KeepEmpty"), (localize "STR_cvo_redmag_core_KeepTip")],
    _category, true, CBA_SETTING_GLOBAL
] call CBA_fnc_addSetting;

[
    QGVAR(empties_noSpace), "LIST",
    [(localize "STR_cvo_redmag_core_FullInventory"), (localize "STR_cvo_redmag_core_FullTip")],
    _category, [["drop", "delete"], [(localize "STR_cvo_redmag_core_DropEmpty"), (localize "STR_cvo_redmag_core_DeleteEmpty")], 0], CBA_SETTING_GLOBAL
] call CBA_fnc_addSetting;

[
    QGVAR(empties_hint), "CHECKBOX",
    [(localize "STR_cvo_redmag_core_Hint"), (localize "STR_cvo_redmag_core_HintTip")],
    _category, false, CBA_SETTING_CLIENT
] call CBA_fnc_addSetting;

_category = [QUOTE(PREFIX_BEAUTIFIED), (localize "STR_cvo_redmag_core_Handling")];
{
    _x params ["_setting", "_label", "_range"];
    [_setting, "SLIDER", _label, _category, _range, CBA_SETTING_GLOBAL] call CBA_fnc_addSetting;
} forEach [
    [QGVAR(refill_timePerRound), (localize "STR_cvo_redmag_core_PerRound"), [0.1, 3, 1, 2]],
    [QGVAR(refill_stripperMultiplier), (localize "STR_cvo_redmag_core_ClipTime"), [0.1, 1, 0.4, 2]],
    [QGVAR(refill_unloadMultiplier), (localize "STR_cvo_redmag_core_UnloadTime"), [0.1, 1, 0.75, 2]],
    [QGVAR(packs_combineTime), (localize "STR_cvo_redmag_core_PackTime"), [0.1, 10, 3, 2]]
];
{
    _x params ["_setting", "_label", "_default"];
    [_setting, "CHECKBOX", _label, _category, _default, CBA_SETTING_GLOBAL] call CBA_fnc_addSetting;
} forEach [
    [QGVAR(refill_allowMoving), (localize "STR_cvo_redmag_core_Walking"), true],
    [QGVAR(refill_holsterWhileLoading), (localize "STR_cvo_redmag_core_Holster"), false],
    [QGVAR(refill_allowInVehicle), (localize "STR_cvo_redmag_core_Passengers"), true]
];

[
    QGVAR(refill_weaponRestoration), "LIST", (localize "STR_cvo_redmag_core_Weapon"),
    _category, [["restore", "leave", "lowered"], [(localize "STR_cvo_redmag_core_Restore"), (localize "STR_cvo_redmag_core_Leave"), (localize "STR_cvo_redmag_core_Lowered")], 1],
    CBA_SETTING_CLIENT
] call CBA_fnc_addSetting;

_category = [QUOTE(PREFIX_BEAUTIFIED),(localize "STR_cvo_redmag_core_CanGroup")];
{
    _x params ["_key","_type","_label","_values",["_scope",CBA_SETTING_GLOBAL]];
    [_key,_type,_label,_category,_values,_scope] call CBA_fnc_addSetting;
} forEach [
    [QGVAR(cans_enabled),"CHECKBOX",(localize "STR_cvo_redmag_core_EnableCans"),true],
    [QGVAR(cans_range),"SLIDER",(localize "STR_cvo_redmag_core_Range"),[1,10,2.5,1]],
    [QGVAR(cans_radius),"SLIDER",(localize "STR_cvo_redmag_core_Radius"),[1,20,5,1]],
    [QGVAR(cans_weight),"CHECKBOX",(localize "STR_cvo_redmag_core_Dynamic"),true],
    [QGVAR(cans_drop),"LIST",(localize "STR_cvo_redmag_core_Overflow"),[[0,1],[(localize "STR_cvo_redmag_core_KeepCan"),(localize "STR_cvo_redmag_core_DropGround")],0]],
    [QGVAR(cans_margin),"SLIDER",(localize "STR_cvo_redmag_core_Margin"),[3,60,10,0]],
    [QGVAR(cans_notify),"LIST",(localize "STR_cvo_redmag_core_Notify"),[[0,1,2],[(localize "STR_cvo_redmag_core_All"),(localize "STR_cvo_redmag_core_Important"),(localize "STR_cvo_redmag_core_Errors")],1],CBA_SETTING_CLIENT],
    [QGVAR(cans_source),"LIST",(localize "STR_cvo_redmag_core_Source"),[[0,1,2],[(localize "STR_cvo_redmag_core_Automatic"),(localize "STR_cvo_redmag_core_Inventory"),(localize "STR_cvo_redmag_core_CanOnly")],0],CBA_SETTING_CLIENT]
];
private _orders = ["BVU","BUV","VBU","VUB","UBV","UVB"];
private _containers = createHashMapFromArray [
    ["B",localize "STR_cvo_redmag_core_Backpack"],
    ["V",localize "STR_cvo_redmag_core_Vest"],
    ["U",localize "STR_cvo_redmag_core_Uniform"]
];
private _labels = _orders apply {
    ((_x splitString "") apply {_containers get _x}) joinString " / "
};
_labels set [5,format [localize "STR_cvo_redmag_core_DefaultOrder",_labels select 5]];
[QGVAR(placement),"LIST",localize "STR_cvo_redmag_core_Placement",
    [QUOTE(PREFIX_BEAUTIFIED),localize "STR_cvo_redmag_core_InventoryGroup"],
    [_orders,_labels,0],CBA_SETTING_CLIENT] call CBA_fnc_addSetting;
