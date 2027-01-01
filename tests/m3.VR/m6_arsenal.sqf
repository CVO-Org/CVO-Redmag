private _slot = missionNamespace getVariable ["cvo_redmag_core_arsenalSlot",-1];
private _event = ["ace_arsenal_displayOpened",{m6_display = _this select 0}] call CBA_fnc_addEventHandler;
m6_display = displayNull;
[player,player,true] call ace_arsenal_fnc_openBox;
uiSleep 1;
["ace_arsenal_displayOpened",_event] call CBA_fnc_removeEventHandler;
[!isNull m6_display,"M6 full Arsenal opens"] call _assert;
if (!isNull m6_display && {_slot >= 0}) then {
    [m6_display,m6_display displayCtrl 2014,false] call ace_arsenal_fnc_fillLeftPanel;
    [m6_display,m6_display displayCtrl (61+2*_slot),false] call ace_arsenal_fnc_fillRightPanel;
    private _list = m6_display displayCtrl 15;
    private _visible = [];
    for "_row" from 0 to ((lnbSize _list select 0)-1) do {
        _visible pushBack toLowerANSI (_list lnbData [_row,0]);
    };
    ["cvo_redmag_pack_556x45_box20" in _visible && {"cvo_redmag_belt_mk200" in _visible} &&
        {"cvo_redmag_empty_stanag30" in _visible},"M6 full Arsenal displays all item kinds"] call _assert;
    [m6_display,m6_display displayCtrl 38,false] call ace_arsenal_fnc_fillRightPanel;
    private _misc = [];
    for "_row" from 0 to ((lnbSize _list select 0)-1) do {
        _misc pushBack toLowerANSI (_list lnbData [_row,0]);
    };
    [!("cvo_redmag_pack_556_ball_box20" in _misc) && {!("cvo_redmag_pack_intermediate_box30" in _misc)} &&
        {_misc findIf {_x find "cvo_redmag_" != 0} >= 0},"M6 misc list hides inactive packs and keeps other items"] call _assert;
    m6_display closeDisplay 2;
};
uiSleep 0.5;
private _limited = "Box_NATO_Ammo_F" createVehicleLocal (player modelToWorld [3,0,0]);
[_limited,["cvo_redmag_empty_stanag30","cvo_redmag_pack_556x45_box20"],false] call ace_arsenal_fnc_initBox;
_event = ["ace_arsenal_displayOpened",{m6_display = _this select 0}] call CBA_fnc_addEventHandler;
m6_display = displayNull;
[_limited,player] call ace_arsenal_fnc_openBox;
uiSleep 1;
["ace_arsenal_displayOpened",_event] call CBA_fnc_removeEventHandler;
[!isNull m6_display,"M6 limited Arsenal opens"] call _assert;
if (!isNull m6_display && {_slot >= 0}) then {
    [m6_display,m6_display displayCtrl 2014,false] call ace_arsenal_fnc_fillLeftPanel;
    [m6_display,m6_display displayCtrl (61+2*_slot),false] call ace_arsenal_fnc_fillRightPanel;
    private _list = m6_display displayCtrl 15;
    private _limitedItems = [];
    for "_row" from 0 to ((lnbSize _list select 0)-1) do {
        _limitedItems pushBack toLowerANSI (_list lnbData [_row,0]);
    };
    ["cvo_redmag_empty_stanag30" in _limitedItems && {"cvo_redmag_pack_556x45_box20" in _limitedItems} &&
        {!("cvo_redmag_empty_mx30" in _limitedItems)},"M6 limited Arsenal respects virtual cargo"] call _assert;
    m6_display closeDisplay 2;
};
deleteVehicle _limited;
