{
    [!(_x in cvo_redmag_core_beltToLoad) && {!(_x in cvo_redmag_core_magToBodyLoad)},"M5 unrelated magazine excluded "+_x] call _assert;
} forEach ["200rnd_338_mag"];
{
    _x params ["_belt","_capacity","_weapon"];
    private _entry = cvo_redmag_core_beltToLoad getOrDefault [_belt,[]];
    private _info = [_belt] call cvo_redmag_core_fnc_getBodyInfo;
    [count _entry == 2 && {(_entry select 1) == _capacity} && {(_info select 3) == ""} &&
        {_belt in (compatibleMagazines _weapon apply {toLowerANSI _x})},"M5 direct belt "+_belt] call _assert;
    private _rows = [[_belt,33,objNull]];
    private _loose = ([_rows,["unlink",[0]]] call cvo_redmag_core_fnc_plan) select 1;
    private _link = [_loose,["link",[],_belt,33]] call cvo_redmag_core_fnc_plan;
    [(_link select 0) > 0 && {(_link select 1 select (count _loose)) isEqualTo (_rows select 0)},"M5 direct belt round trip "+_belt] call _assert;
} forEach [
    ["150rnd_93x64_mag",150,"MMG_01_hex_F"],
    ["130rnd_338_mag",130,"MMG_02_black_F"]
];
{
    _x params ["_belt","_box"];
    private _entry = cvo_redmag_core_beltToLoad getOrDefault [_belt,[]];
    private _mapped = cvo_redmag_core_magToBodyLoad getOrDefault [_box,[]];
    [count _mapped == 2 && {_entry isEqualTo [_mapped select 1,150]},"M5 Zafir mapping "+_belt] call _assert;
    private _rows = [["cvo_redmag_empty_zafir150",-1,objNull],[_belt,57,objNull]];
    private _loaded = [_rows,["loadBox",[0,1]]] call cvo_redmag_core_fnc_plan;
    private _unloaded = [_loaded select 1,["unloadBox",[0]]] call cvo_redmag_core_fnc_plan;
    [(_unloaded select 0) == 4 && {(_unloaded select 1 select 2) isEqualTo (_rows select 1)},"M5 Zafir round trip "+_belt] call _assert;
} forEach [
    ["cvo_redmag_belt_zafir","150rnd_762x54_box"],
    ["cvo_redmag_belt_zafir_tracer","150rnd_762x54_box_tracer"]
];
private _segment = "cvo_redmag_belt_mk200";
private _belts = [[_segment,180,objNull],[_segment,40,objNull]];
private _join = ["join",[0,1]];
private _boxRows = [["cvo_redmag_empty_mk200box200",-1,objNull],[_segment,77,objNull]];
private _loadedBox = [_boxRows,["loadBox",[1,0]]] call cvo_redmag_core_fnc_plan;
[(_loadedBox select 0) == 4 && {(_loadedBox select 1 select 0 select 1) == 77},"M5 load partial belt into box"] call _assert;
private _released = [_loadedBox select 1,["unloadBox",[0]]] call cvo_redmag_core_fnc_plan;
[(_released select 0) == 4 && {(_released select 1 select 0) isEqualTo (_boxRows select 0)} &&
    {(_released select 1 select 2) isEqualTo (_boxRows select 1)},"M5 box round trip"] call _assert;
private _unlink = ["unlink",[0]];
private _pattern = (cvo_redmag_core_beltToLoad get _segment) select 0;
{
    cvo_redmag_core_ammoMode = _x;
    private _result = ([_belts,_unlink] call cvo_redmag_core_fnc_plan) select 1;
    private _expected = [_pattern,180] call cvo_redmag_core_fnc_loadCost;
    private _stock = [_result] call cvo_redmag_core_fnc_canStock;
    private _correct = (_result select 0 select 1) == 0 && {(_result select 1 select 1) == 40};
    {
        _x params ["_id","_amount"];
        if (_stock findIf {(_x select 0) == _id && {(_x select 2) == _amount}} < 0) then {_correct = false};
    } forEach _expected;
    [_correct,"M5 unlink restores exact rounds "+_x] call _assert;
    private _partial = ([_belts,_unlink,1.51] call cvo_redmag_core_fnc_plan) select 1;
    [(_partial select 0 select 1) == 170,"M5 partial unlink "+_x] call _assert;
} forEach ["complex","basic","simple"];
cvo_redmag_core_ammoMode = _originalMode;
private _joined = [_belts,_join] call cvo_redmag_core_fnc_plan;
private _conserved = true;
private _tracers = {([_pattern,_this] call cvo_redmag_core_fnc_splitLoad) select 1 select 1};
{
    _x params ["_a","_b"];
    private _pair = [[_segment,_a,objNull],[_segment,_b,objNull]];
    private _result = ([_pair,_join] call cvo_redmag_core_fnc_plan) select 1;
    private _left = _result select 0 select 1;
    private _right = _result select 1 select 1;
    if (_left + _right != _a + _b || {(_left call _tracers) + (_right call _tracers) != (_a call _tracers) + (_b call _tracers)}) then {_conserved = false};
} forEach [[4,4],[8,9],[30,31],[197,17],[199,1],[110,110]];
[_conserved,"M5 mixed joins conserve ball and tracer counts"] call _assert;
[_joined isEqualTo [3,[[_segment,200,objNull],[_segment,20,objNull]]],"M5 join preserves excess"] call _assert;
[([_belts,_join,2.99] call cvo_redmag_core_fnc_plan) isEqualTo [0,_belts],"M5 interrupted join leaves both segments"] call _assert;
[(_belts select 0 select 1) == 180 && {(_belts select 1 select 1) == 40},"M5 join preview preserves input"] call _assert;
private _different = +_belts;
(_different select 1) set [0,"cvo_redmag_belt_mk200_tracer"];
[([_different,_join] call cvo_redmag_core_fnc_plan) isEqualTo [0,_different],"M5 reject different loads"] call _assert;
{
    _x params ["_belt","_box"];
    private _entry = cvo_redmag_core_beltToLoad getOrDefault [_belt,[]];
    private _mapped = cvo_redmag_core_magToBodyLoad getOrDefault [_box,[]];
    [count _mapped == 2 && {_entry isEqualTo [_mapped select 1,200]} &&
        {!(_belt in cvo_redmag_core_magToBodyLoad)}, "M5 segment matches box "+_belt] call _assert;
} forEach [
    ["cvo_redmag_belt_mk200","200rnd_65x39_cased_box_red"],
    ["cvo_redmag_belt_mk200_tracer","200rnd_65x39_cased_box_tracer_red"],
    ["cvo_redmag_belt_m249","200rnd_556x45_box_red_f"],
    ["cvo_redmag_belt_m249_tracer","200rnd_556x45_box_tracer_red_f"]
];
private _lim = [["cvo_redmag_empty_m249box200",-1,objNull],["cvo_redmag_belt_m249",88,objNull]];
private _limBox = [_lim,["loadBox",[0,1]]] call cvo_redmag_core_fnc_plan;
[(_limBox select 0) == 4 && {(_limBox select 1 select 0 select 1) == 88},"M5 LIM-85 partial box"] call _assert;
private _limOut = [_limBox select 1,["unloadBox",[0]]] call cvo_redmag_core_fnc_plan;
[(_limOut select 0) == 4 && {(_limOut select 1 select 2) isEqualTo (_lim select 1)},"M5 LIM-85 box round trip"] call _assert;
(_lim select 1) set [0,_segment];
[([_lim,["loadBox",[0,1]]] call cvo_redmag_core_fnc_plan) isEqualTo [0,_lim],"M5 reject wrong caliber box"] call _assert;
