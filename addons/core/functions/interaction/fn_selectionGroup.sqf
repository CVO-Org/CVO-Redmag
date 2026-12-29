#include "..\..\script_component.hpp"
// Empty string denotes an ineligible item. Only unloading can span magazine bodies.
params ["_row", "_op"];
_row params ["_class","_n"];
if (_op == "loadBox" && {_n > 0} && {toLowerANSI _class in GVAR(beltToLoad)}) exitWith {"box"};
if (_op == "unlink") exitWith {
    if (_n > 0 && {toLowerANSI _class in GVAR(beltToLoad)}) then {toLowerANSI _class} else {""}
};
if (_op == "join") exitWith {
    private _belt = GVAR(beltToLoad) getOrDefault [toLowerANSI _class,[]];
    if (_belt isEqualTo [] || {_n <= 0} || {_n >= (_belt select 1)}) exitWith {""};
    str _belt
};
if (_op in ["combine","split"]) exitWith {
    private _round = [_class] call FUNC(packRound);
    if (_round == "") exitWith {""};
    private _cap = (GVAR(packToRound) get toLowerANSI _class) select 1;
    if ((_op == "combine" && {_n >= _cap}) || {_op == "split" && {_n < 2}}) exitWith {""};
    _round
};
private _info = [_class] call FUNC(getBodyInfo);
if (_info isEqualTo []) exitWith {""};
_info params ["_body","_caliber","_cap","","_type"];
if (_type == "box" && {(_op == "loadBox" && {_n == -1}) || {_op == "unloadBox" && {_n > 0}}}) exitWith {"box"};
if (_type != "mag") exitWith {""};
if (_op == "refill" && {_n < _cap}) exitWith {_body};
if (_n <= 0) exitWith {""};
if (_op == "unload") exitWith {
    if (call FUNC(getAmmoMode) == "simple") then {(GVAR(calibers) get _caliber) select 0} else {_caliber}
};
if (_op != "repack" || {_n >= _cap}) exitWith {""};
if (call FUNC(getAmmoMode) == "complex") exitWith {toLowerANSI _class};
_body
