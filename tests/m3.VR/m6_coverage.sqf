{
    private _size = _x;
    {
        private _mag = format ["%1Rnd_12Gauge_%2",_size,_x];
        private _entry = cvo_redmag_core_magToBodyLoad getOrDefault [toLowerANSI _mag,[]];
        [count _entry == 2 && {(_entry select 0) == format ["gauge12_%1",_size]} &&
            {(_entry select 1 select 0) == "gauge12_" + toLowerANSI _x},"M6 shotgun mapping " + _mag] call _assert;
    } forEach ["Pellets","Slug"];
} forEach [2,6,15];
private _slot = missionNamespace getVariable ["cvo_redmag_core_arsenalSlot",-1];
private _weightErrors = [];
{
    _y params ["_round","_count"];
    private _type = (cvo_redmag_core_cartridges getOrDefault [_round,[_round]]) select 0;
    private _section = ["Calibers","Categories"] select (_type in cvo_redmag_core_categories);
    private _grams = getNumber (configFile >> "CfgCVORedmag" >> _section >> _type >> "roundGrams");
    private _mass = getNumber (configFile >> "CfgMagazines" >> _x >> "mass");
    if (_grams <= 0 || {_mass <= 0} || {abs (_mass - _count * _grams / 45.36) > 1}) then {
        _weightErrors pushBack _x;
    };
} forEach cvo_redmag_core_packToRound;
[_weightErrors isEqualTo [],"M6 pack weights within one mass unit of can contents " + str _weightErrors] call _assert;
{
    _x params ["_section","_class","_key"];
    private _label = getText (configFile >> _section >> _class >> "displayName");
    [_label != "" && {_label == localize _key},"M6 localized config label " + _class] call _assert;
} forEach [
    ["CfgWeapons","cvo_redmag_empty_stanag30","STR_cvo_redmag_ammo_empty_stanag30"],
    ["CfgMagazines","cvo_redmag_pack_556x45_box20","STR_cvo_redmag_ammo_pack_556x45_box20"],
    ["CfgMagazines","cvo_redmag_belt_mk200","STR_cvo_redmag_ammo_belt_mk200"],
    ["CfgVehicles","cvo_redmag_can_m2a1","STR_cvo_redmag_core_M2"]
];
private _label = (["556x45"] call cvo_redmag_core_fnc_packInfo) select 2;
[_label != "" && {_label == localize "STR_cvo_redmag_ammo_Type_556x45"},"M6 localized caliber lookup"] call _assert;
[_slot >= 0,"M6 Arsenal tab registered"] call _assert;
if (_slot >= 0) then {
    private _items = ace_arsenal_customRightPanelButtons select _slot select 0;
    ["cvo_redmag_empty_stanag30" in _items && {"cvo_redmag_belt_mk200" in _items},"M6 Arsenal empty and belt"] call _assert;
    ["cvo_redmag_pack_556x45_box20" in _items && {!("cvo_redmag_pack_556_ball_box20" in _items)},"M6 Arsenal Basic packs"] call _assert;
};
{
    _x params ["_mag","_body","_cart"];
    private _mapping = cvo_redmag_core_magToBodyLoad getOrDefault [toLowerANSI _mag,[]];
    [count _mapping == 2 && {(_mapping select 0) == _body} && {(_mapping select 1 select 0) == _cart},
        "M6 specialist "+_mag] call _assert;
} forEach [
    ["10Rnd_127x54_Mag","viper10","127x54_ball"],["10Rnd_338_Mag","mar10","338_ball"],
    ["10Rnd_50BW_Mag_F","bw10","50bw_ball"],["50Rnd_570x28_SMG_03","p90_50","570x28_ball"],
    ["5Rnd_127x108_Mag","lynx5","127x108_ball"],["5Rnd_127x108_APDS_Mag","lynx5","127x108_apds"],
    ["7Rnd_408_Mag","m320_7","408_ball"]
];
{
    _x params ["_mag","_body"];
    private _entry = cvo_redmag_core_magToBodyLoad getOrDefault [toLowerANSI _mag,[]];
    private _cfg = configFile >> "CfgMagazines" >> _mag;
    [count _entry == 2 && {(_entry select 0) == _body} &&
        {((_entry select 1 select 0) find "_tracer" >= 0) == (getNumber (_cfg >> "tracersEvery") == 1)},
        "M6 intermediate "+_mag] call _assert;
} forEach [
    ["100Rnd_580x42_Mag_F","car100"],
    ["100Rnd_580x42_Mag_Tracer_F","car100"],
    ["100Rnd_580x42_ghex_Mag_F","car100_ghex"],
    ["100Rnd_580x42_ghex_Mag_Tracer_F","car100_ghex"],
    ["100Rnd_580x42_hex_Mag_F","car100_hex"],
    ["100Rnd_580x42_hex_Mag_Tracer_F","car100_hex"],
    ["30Rnd_545x39_Mag_F","ak7430"],
    ["30Rnd_545x39_Mag_Green_F","ak7430"],
    ["30Rnd_545x39_Mag_Tracer_F","ak7430"],
    ["30Rnd_545x39_Mag_Tracer_Green_F","ak7430"],
    ["30Rnd_580x42_Mag_F","car30"],
    ["30Rnd_580x42_Mag_Tracer_F","car30"],
    ["30Rnd_762x39_AK12_Mag_F","akm30_ak12"],
    ["30Rnd_762x39_AK12_Mag_Tracer_F","akm30_ak12"],
    ["30Rnd_762x39_Mag_F","akm30"],
    ["30Rnd_762x39_Mag_Green_F","akm30"],
    ["30Rnd_762x39_Mag_Tracer_F","akm30"],
    ["30Rnd_762x39_Mag_Tracer_Green_F","akm30"],
    ["30rnd_762x39_AK12_Arid_Mag_F","akm30_arid"],
    ["30rnd_762x39_AK12_Arid_Mag_Tracer_F","akm30_arid"],
    ["30rnd_762x39_AK12_Lush_Mag_F","akm30_lush"],
    ["30rnd_762x39_AK12_Lush_Mag_Tracer_F","akm30_lush"],
    ["75Rnd_762x39_Mag_F","akm75"],
    ["75Rnd_762x39_Mag_Tracer_F","akm75"],
    ["75rnd_762x39_AK12_Arid_Mag_F","akm75_arid"],
    ["75rnd_762x39_AK12_Arid_Mag_Tracer_F","akm75_arid"],
    ["75rnd_762x39_AK12_Lush_Mag_F","akm75_lush"],
    ["75rnd_762x39_AK12_Lush_Mag_Tracer_F","akm75_lush"],
    ["75rnd_762x39_AK12_Mag_F","akm75_ak12"],
    ["75rnd_762x39_AK12_Mag_Tracer_F","akm75_ak12"]
];
{
    _x params ["_mag","_body","_round"];
    private _mapping = cvo_redmag_core_magToBodyLoad getOrDefault [toLowerANSI _mag,[]];
    [count _mapping == 2 && {(_mapping select 0) == _body} && {(_mapping select 1 select 0) == _round},
        "M6 rifle mapping "+_mag] call _assert;
} forEach [["10Rnd_762x51_Mag","nato10","762_ball"],["10Rnd_Mk14_762x51_Mag","mk14_10","762_ball"],["20Rnd_762x51_Mag","nato20","762_ball"],["10Rnd_762x54_Mag","rahim10","762r_ball"]];
{
    _x params ["_magazine","_body","_capacity"];
    private _info = [_magazine] call cvo_redmag_core_fnc_getBodyInfo;
    [(_info param [0,""]) == _body && {(_info param [2,0]) == _capacity},"M6 pistol mapping "+_magazine] call _assert;
} forEach [
    ["10Rnd_9x21_Mag","pistol10",10],["16Rnd_9x21_red_Mag","pistol17",17],
    ["30Rnd_9x21_Mag","smg30",30],["30Rnd_9x21_Mag_SMG_02","pdw30",30],
    ["11Rnd_45ACP_Mag","acp15",15],["9Rnd_45ACP_Mag","acp8",8],
    ["30Rnd_45ACP_Mag_SMG_01_Tracer_Red","acp25",25]
];
[(["6Rnd_45ACP_Cylinder"] call cvo_redmag_core_fnc_getBodyInfo) isEqualTo [],"M6 fixed cylinder excluded"] call _assert;
private _survey = createHashMap;
{
    private _weapon = configName _x;
    {
        private _cfg = configFile >> "CfgMagazines" >> _x;
        if (isClass _cfg && {getNumber (_cfg >> "scope") == 2}) then {
            _survey set [toLowerANSI _x,_cfg];
        };
    } forEach compatibleMagazines _weapon;
} forEach ("getNumber (_x >> 'scope') == 2 && {getNumber (_x >> 'type') in [1,2,4]}" configClasses (configFile >> "CfgWeapons"));
private _mappedCount = 0;
private _ignored = 0;
private _missing = [];
{
    private _class = _x;
    private _cfg = _y;
    private _sources = configSourceAddonList _cfg;
    if (_sources findIf {toLowerANSI _x find "a3_" == 0} < 0) then {continue};
    private _ammo = toLowerANSI getText (_cfg >> "ammo");
    if (_class in cvo_redmag_core_magToBodyLoad) then {
        _mappedCount = _mappedCount + 1;
    } else {
        if (_class in ["6rnd_45acp_cylinder","6rnd_greensignal_f","6rnd_redsignal_f"] ||
            {_ammo find "b_" != 0} || {_class find "grenade" >= 0}) then {
            _ignored = _ignored + 1;
        } else {
            _missing pushBack _class;
        };
    };
} forEach _survey;
diag_log format ["M6 coverage mapped %1 ignored %2 missing %3",_mappedCount,_ignored,_missing];
[_mappedCount > 0 && {_missing isEqualTo []},"M6 vanilla infantry coverage"] call _assert;
// Verify every registered load can be represented by loose packs in every mode.
{
    private _mode = _x;
    cvo_redmag_core_ammoMode = _mode;
    private _bad = [];
    {
        private _mag = _x;
        private _capacity = (cvo_redmag_core_bodies get (_y select 0)) select 1;
        private _cost = [_y select 1,_capacity] call cvo_redmag_core_fnc_loadCost;
        private _total = 0;
        {
            _x params ["_id","_count"];
            private _pack = [_id] call cvo_redmag_core_fnc_packInfo;
            if ((_pack select 1) <= 0 || {([_pack select 0] call cvo_redmag_core_fnc_packRound) != _id}) then {
                _bad pushBackUnique _mag;
            };
            _total = _total + _count;
        } forEach _cost;
        if (_total != _capacity) then {_bad pushBackUnique _mag};
    } forEach cvo_redmag_core_magToBodyLoad;
    [_bad isEqualTo [],format ["M6 all loads have usable packs in %1 %2",_mode,_bad]] call _assert;
} forEach ["complex","basic","simple"];
cvo_redmag_core_ammoMode = _originalMode;
