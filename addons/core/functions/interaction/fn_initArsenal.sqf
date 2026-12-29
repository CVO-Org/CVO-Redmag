#include "..\..\script_component.hpp"
// ACE's custom tabs accept misc items and magazines flagged ACE_asItem.
private _items = [];
{
    _items pushBack (configName (configFile >> "CfgWeapons" >> _x));
} forEach GVAR(emptyToBody);
{
    private _round = _y select 0;
    if (([_round] call FUNC(resolveRoundType)) == _round) then {
        _items pushBack (configName (configFile >> "CfgMagazines" >> _x));
    };
} forEach GVAR(packToRound);
{
    private _cfg = configFile >> "CfgMagazines" >> _x;
    if (getNumber (_cfg >> "cvo_redmag_isBelt") == 1) then {
        _items pushBack (configName _cfg);
    };
} forEach GVAR(beltToLoad);
_items sort true;
GVAR(arsenalSlot) = [_items,"CVO Redmag","\cvo\cvo_redmag\addons\core\ui\arsenal_tab_ca.paa",-1,true] call ace_arsenal_fnc_addRightPanelButton;
// Filter only the visible list. Preserve the mission's virtual cargo and saved loadouts.
["ace_arsenal_rightPanelFilled",{
    params ["_display","","_panel"];
    if (_panel != 38) exitWith {};
    private _list = _display displayCtrl 15;
    private _size = lnbSize _list;
    for "_i" from ((_size select 0)-1) to 0 step -1 do {
        private _key = toLowerANSI (_list lnbData [_i,0]);
        private _pack = GVAR(packToRound) getOrDefault [_key,[]];
        if (_pack isEqualTo []) then {continue};
        if (([_pack select 0] call FUNC(resolveRoundType)) != (_pack select 0)) then {
            _list lnbDeleteRow _i;
        };
    };
}] call CBA_fnc_addEventHandler;
