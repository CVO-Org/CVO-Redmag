#include "..\..\script_component.hpp"
// Eden can open before mission preInit. Read the registry directly.
params ["_ctrl","_selected"];
lbClear _ctrl;
private _mode = call FUNC(getAmmoMode);
{
    private _inactive = _forEachIndex > (["complex","basic","simple"] find _mode);
    {
        private _id = configName _x;
        private _label = getText (_x >> "displayName");
        private _i = _ctrl lbAdd (_label + (["",(" " + (localize "STR_cvo_redmag_core_InactiveLabel"))] select _inactive));
        _ctrl lbSetData [_i,_id];
        if (_id == _selected) then {_ctrl lbSetCurSel _i};
    } forEach ("true" configClasses (configFile >> "CfgCVORedmag" >> _x));
} forEach ["Cartridges","Calibers","Categories"];
