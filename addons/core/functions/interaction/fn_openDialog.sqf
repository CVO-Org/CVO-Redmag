#include "..\..\script_component.hpp"
// A supplied request opens the compact quick-action picker, without batch controls.
params ["_unit","_op",["_request",[]],["_rows",[]],["_can",objNull]];
if (GVAR(pending) isNotEqualTo [] || {GVAR(working)} || {!([_unit] call FUNC(canWork))}) exitWith {};
disableSerialization;
private _quick = _request isNotEqualTo [];
if (!_quick) then {_rows = [_unit] call FUNC(snapshot)};
private _d = (findDisplay 46) createDisplay "RscDisplayEmpty";
if (isNull _d) exitWith {};
private _width = [1000,540] select _quick;
private _height = [660,390] select _quick;
private _sy = (safeZoneH * 0.88 / 660) min (safeZoneW * 0.94 / 760);
private _sx = _sy * 0.76;
private _ox = 0.5 - _width * _sx / 2;
private _oy = 0.5 - _height * _sy / 2;
private _accent = [profileNamespace getVariable ["GUI_BCG_RGB_R",0.38],profileNamespace getVariable ["GUI_BCG_RGB_G",0.48],profileNamespace getVariable ["GUI_BCG_RGB_B",0.24],1];
private _text = [profileNamespace getVariable ["GUI_TEXT_RGB_R",1],profileNamespace getVariable ["GUI_TEXT_RGB_G",1],profileNamespace getVariable ["GUI_TEXT_RGB_B",1],1];
_d setVariable ["accent",_accent];
_d setVariable ["ink",_text];
_d setVariable ["scale",[_sx,_sy]];
_d setVariable ["unit",_unit];
_d setVariable ["can",_can];
_d setVariable ["source",GVAR(cans_source)];
_d setVariable ["quick",_quick];
_d setVariable ["rows",_rows];
_d setVariable ["op",_op];
_d setVariable ["ids",_request param [1,[]]];
_d setVariable ["target",_request param [3,-1]];
_d setVariable ["load",_request param [2,[]]];
private _make = {
    params ["_type","_id","_rect",["_label",""],["_event",""],["_size",18]];
    _rect params ["_x0","_y0","_w","_h"];
    private _c = _d ctrlCreate [_type,_id];
    _c ctrlSetPosition [_ox + _x0*_sx,_oy + _y0*_sy,_w*_sx,_h*_sy];
    _c ctrlCommit 0;
    if (_type != "RscControlsGroupNoHScrollbars") then {
        _c ctrlSetFontHeight (_size*_sy);
        _c ctrlSetTextColor _text;
    };
    if (_label != "") then {_c ctrlSetText _label};
    if (_event != "") then {
        _c setVariable ["event",_event];
        _c ctrlAddEventHandler ["ButtonClick",{
            private _ctrl = _this select 0;
            [ctrlParent _ctrl,_ctrl getVariable "event"] call FUNC(dialogInput);
        }];
    };
    _c
};
(["RscText",10,[0,0,_width,_height]] call _make) ctrlSetBackgroundColor [0.025,0.032,0.034,0.96];
private _title = "  " + toUpper localize "STR_cvo_redmag_core_Ammo";
private _tabs = createHashMapFromArray [
    ["refill",localize "STR_cvo_redmag_core_TabRefill"],
    ["unload",localize "STR_cvo_redmag_core_TabUnload"],
    ["repack",localize "STR_cvo_redmag_core_TabRepack"],
    ["packs",localize "STR_cvo_redmag_core_TabPacks"],
    ["split",localize "STR_cvo_redmag_core_TabSplit"],
    ["combine",localize "STR_cvo_redmag_core_TabCombine"]
];
_d setVariable ["tabs",_tabs];
if (_quick) then {_title = "  CVO REDMAG   /   " + toUpper (_tabs getOrDefault [_op,_op])};
(["RscText",11,[0,0,_width,42],_title,"",22] call _make) ctrlSetBackgroundColor _accent;
private _modeLabel = switch (call FUNC(getAmmoMode)) do {
    case "complex": {localize "STR_cvo_redmag_core_Complex"};
    case "simple": {localize "STR_cvo_redmag_core_Simple"};
    default {localize "STR_cvo_redmag_core_Basic"};
};
["RscText",12,[_width-219,4,200,34],toUpper format [localize "STR_cvo_redmag_core_ModeLabel",_modeLabel]] call _make;
["RscButton",13,[_width-39,4,34,34],"×","close"] call _make;
if (!_quick) then {
    {
        ["RscButton",20+_forEachIndex,[16 + 130*_forEachIndex,54,124,34],toUpper (_tabs get _x),_x] call _make;
    } forEach ["refill","unload","repack","packs"];
    ["RscText",30,[16,100,475,32]] call _make;
    private _list = ["RscListbox",31,[16,135,476,352],"","",22] call _make;
    _list ctrlSetBackgroundColor [0,0,0,0.34];
    _list ctrlAddEventHandler ["LBSelChanged",{
        params ["_ctrl","_idx"];
        if (_idx >= 0) then {[ctrlParent _ctrl,"row",_ctrl lbValue _idx] call FUNC(dialogInput)};
    }];
    ["RscButton",32,[16,495,113,32],(localize "STR_cvo_redmag_core_SelectAll"),"all"] call _make;
    ["RscButton",33,[138,495,90,32],(localize "STR_cvo_redmag_core_Clear"),"clear"] call _make;
    ["RscText",34,[239,495,251,32],(localize "STR_cvo_redmag_core_Legend"),"",16] call _make;
    ["RscButton",35,[677,54,145,34],(localize "STR_cvo_redmag_core_TabCombine"),"combine"] call _make;
    ["RscButton",36,[832,54,150,34],(localize "STR_cvo_redmag_core_TabSplit"),"split"] call _make;
};
private _x0 = [510,16] select _quick;
private _y0 = [100,52] select _quick;
private _w = _width - _x0 - 16;
["RscText",40,[_x0,_y0,_w,31]] call _make;
private _combo = ["RscCombo",41,[_x0,_y0+35,_w,31]] call _make;
_combo ctrlAddEventHandler ["LBSelChanged",{[ctrlParent (_this select 0),"load",_this select 1] call FUNC(dialogInput)}];
private _bottom = _height - 139;
["RscText",42,[_x0,_bottom-63,_w,26],"","",16] call _make;
["RscButton",43,[_x0,_bottom-35,34,35],"−","minus"] call _make;
private _slider = ["RscXSliderH",44,[_x0+39,_bottom-35,_w-168,35]] call _make;
_slider ctrlAddEventHandler ["SliderPosChanged",{[ctrlParent (_this select 0),"slider",round (_this select 1)] call FUNC(dialogInput)}];
["RscButton",45,[_x0+_w-124,_bottom-35,34,35],"+","plus"] call _make;
private _number = ["RscEdit",46,[_x0+_w-84,_bottom-35,84,35]] call _make;
_number ctrlAddEventHandler ["KeyUp",{
    private _ctrl = _this select 0;
    if (ctrlText _ctrl != "") then {[ctrlParent _ctrl,"number",floor parseNumber ctrlText _ctrl] call FUNC(dialogInput)};
}];
_number ctrlAddEventHandler ["KillFocus",{[ctrlParent (_this select 0),"slider",floor parseNumber ctrlText (_this select 0)] call FUNC(dialogInput)}];
private _group = ["RscControlsGroupNoHScrollbars",47,[_x0,_y0+71,_w,_bottom-_y0-138]] call _make;
private _preview = _d ctrlCreate ["RscStructuredText",48,_group];
_preview ctrlSetPosition [0,0,(_w-22)*_sx,1];
_preview ctrlSetFontHeight (18*_sy);
_preview ctrlCommit 0;
(["RscText",49,[14,_bottom+9,_width-28,2]] call _make) ctrlSetBackgroundColor _accent;
for "_i" from 0 to 2 do {
    ["RscText",50+_i,[14 + (_width-28)/3*_i,_bottom+14,(_width-28)/3,33],"","",[19,16] select _quick] call _make;
};
["RscText",53,[14,_bottom+48,_width-28,31],"","",16] call _make;
["RscText",54,[14,_height-50,_width-320,37]] call _make;
["RscButton",55,[_width-291,_height-50,104,37],"Cancel","close"] call _make;
(["RscButton",56,[_width-176,_height-50,160,37],(localize "STR_cvo_redmag_core_Start"),"start"] call _make) ctrlSetBackgroundColor _accent;
_d displayAddEventHandler ["KeyDown",{
    if ((_this select 1) != 1) exitWith {false};
    (_this select 0) closeDisplay 2;
    true
}];
if (!isNull _can) then {
    ["RscButton",24,[536,54,124,34],(localize "STR_cvo_redmag_core_TabCan"),"can"] call _make;
    private _src = ["RscCombo",25,[677,54,305,34]] call _make;
    {_src lbAdd _x} forEach [(localize "STR_cvo_redmag_core_Automatic"),(localize "STR_cvo_redmag_core_Inventory"),(localize "STR_cvo_redmag_core_CanOnly")];
    _src lbSetCurSel GVAR(cans_source);
    _src ctrlAddEventHandler ["LBSelChanged",{[ctrlParent (_this select 0),"source",_this select 1] call FUNC(dialogInput)}];
    ["RscPictureKeepAspect",60,[16,98,126,94]] call _make;
    ["RscText",61,[150,103,466,40],"","",24] call _make;
    ["RscText",62,[150,147,465,35]] call _make;
    ["RscText",63,[620,105,359,39]] call _make;
    (["RscText",64,[620,156,359,13]] call _make) ctrlSetBackgroundColor [0,0,0,0.6];
    (["RscText",65,[620,156,359,13]] call _make) ctrlSetBackgroundColor _accent;
    ["RscText",66,[16,203,465,36],(localize "STR_cvo_redmag_core_PlayerInventory")] call _make;
    private _items = ["RscListbox",67,[16,244,465,343],"","",21] call _make;
    _items ctrlAddEventHandler ["LBSelChanged",{[ctrlParent (_this select 0),"stock",_this select 1] call FUNC(dialogInput)}];
    ["RscText",68,[510,203,470,36],(localize "STR_cvo_redmag_core_Transfer")] call _make;
    ["RscButton",69,[510,244,230,36],(localize "STR_cvo_redmag_core_Withdraw"),"withdraw"] call _make;
    ["RscButton",70,[750,244,230,36],(localize "STR_cvo_redmag_core_Deposit"),"deposit"] call _make;
    ["RscText",71,[510,291,330,36],(localize "STR_cvo_redmag_core_Quantity")] call _make;
    private _val = ["RscEdit",72,[850,291,130,36]] call _make;
    _val ctrlAddEventHandler ["KeyUp",{[ctrlParent (_this select 0),"input",floor parseNumber ctrlText (_this select 0)] call FUNC(dialogInput)}];
    _val ctrlAddEventHandler ["KillFocus",{[ctrlParent (_this select 0),"amount",floor parseNumber ctrlText (_this select 0)] call FUNC(dialogInput)}];
    private _bar = ["RscXSliderH",73,[510,337,470,35]] call _make;
    _bar ctrlAddEventHandler ["SliderPosChanged",{[ctrlParent (_this select 0),"amount",round (_this select 1)] call FUNC(dialogInput)}];
    {["RscButton",74+_forEachIndex,[510+160*_forEachIndex,386,150,34],localize (_x select 0),_x select 1] call _make} forEach [
        ["STR_cvo_redmag_core_OneBox","1 Box"],
        ["STR_cvo_redmag_core_Half","Half"],
        ["STR_cvo_redmag_core_Max","Max"]
    ];
    ["RscText",77,[510,439,470,36]] call _make;
    ["RscText",78,[510,480,470,36]] call _make;
    (["RscButton",79,[510,539,470,46],(localize "STR_cvo_redmag_core_Withdraw"),"transfer"] call _make) ctrlSetBackgroundColor _accent;
    ["RscButton",80,[840,610,140,37],(localize "STR_cvo_redmag_core_Close"),"close"] call _make;
    ["RscText",81,[16,610,810,37]] call _make;
    [_d,_can,getPosWorld _can] call FUNC(watchCan);
};
[_d,true] call FUNC(renderDialog);
