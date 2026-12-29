// Disposable VR mission only. Exercise the installed CBA and ACE against real inventory.
if (isMultiplayer || {!hasInterface}) exitWith {};
[] spawn {uiSleep 90; diag_log "M3 TIMEOUT"; endMission "LOSER"};
[] spawn {
    waitUntil {!isNull player};
    uiSleep 2;
    private _failures = [];
    private _assert = {
        params ["_ok", "_label"];
        if (!_ok) then {_failures pushBack _label};
        diag_log format ["M3 %1 %2", ["FAIL","PASS"] select _ok, _label];
    };
    private _originalMode = call cvo_redmag_core_fnc_getAmmoMode;
    call compile preprocessFileLineNumbers "m6_coverage.sqf";
    call compile preprocessFileLineNumbers "m5_belts.sqf";
    private _segment = "cvo_redmag_belt_mk200";
    private _oldTime = cvo_redmag_core_refill_timePerRound;
    cvo_redmag_core_ammoMode = "basic";
    cvo_redmag_core_refill_timePerRound = 0.1;
    private _planFailures = call compile preprocessFileLineNumbers "m3_plans.sqf";
    [_planFailures isEqualTo [], "all planner assertions"] call _assert;

    private _empty = "cvo_redmag_empty_stanag30";
    private _box = "cvo_redmag_pack_556x45_box20";
    private _mag = "30Rnd_556x45_Stanag";
    private _mix = ["556_ball","556_tracer",0,4];
    private _preferred = ["stanag30",_mix] call cvo_redmag_core_fnc_magazineFor;

    private _snapshot = {[player] call cvo_redmag_core_fnc_snapshot};
    private _rows = {(call _snapshot) apply {_x select [0,2]}};
    private _apply = {
        private _before = call _snapshot;
        private _p = [_before,_this] call cvo_redmag_core_fnc_plan;
        [player,_before,_p select 1] call cvo_redmag_core_fnc_applyPlan
    };
    removeAllItems player;
    {player removeMagazines _x} forEach magazines player;
    player addBackpack "B_Carryall_oli";
    if (fileExists "m2_retention.sqf") then {
        call compile preprocessFileLineNumbers "m2_retention.sqf";
    };
    private _gunner = (group player) createUnit ["B_Soldier_F",player modelToWorld [3,0,0],[],0,"NONE"];
    removeAllWeapons _gunner;
    private _loose = (["65_ball"] call cvo_redmag_core_fnc_resolveRoundType) call cvo_redmag_core_fnc_packInfo;
    player addMagazine [_loose select 0,20];
    cvo_redmag_core_menuCache = [];
    private _linkMenu = {([player,player,[]] call cvo_redmag_core_fnc_menuChildren) findIf {(_x select 0 select 0) == "cvo_redmag_link"}};
    [(call _linkMenu) < 0,"M5 no link without compatible weapon"] call _assert;
    _gunner addWeapon "LMG_Mk200_F";
    [(call _linkMenu) >= 0,"M5 squad weapon enables linking"] call _assert;
    deleteVehicle _gunner;
    player removeMagazines (_loose select 0);
    player addMagazine [_segment,77];
    player addMagazine [_segment,23];
    player addItem "cvo_redmag_empty_mk200box200";
    player addMagazine ["200Rnd_65x39_cased_Box_Red",65];
    private _fresh = [player] call cvo_redmag_core_fnc_choices;
    [(_fresh select 0) isEqualTo (call _snapshot),"M5 refresh stale menu after external inventory changes"] call _assert;
    private _tree = [player,player,[]] call cvo_redmag_core_fnc_menuChildren;
    private _branches = _tree apply {_x select 0 select 0};
    private _joinBranch = _tree select {(_x select 0 select 0) == "cvo_redmag_join"};
    [count _joinBranch == 1 && {count (_joinBranch select 0 select 1) == 1},"M5 one action per belt pair"] call _assert;
    {
        [("cvo_redmag_"+_x) in _branches,"M5 ACE action "+_x] call _assert;
    } forEach ["join","unlink","loadBox","unloadBox"];
    player removeMagazines _segment;
    player removeMagazines "200Rnd_65x39_cased_Box_Red";
    player removeItem "cvo_redmag_empty_mk200box200";
    player addItem _empty;
    player addMagazine [_box,11];
    player addMagazine [_box,8];
    player addMagazine [_mag,15];
    player addMagazine [_mag,10];
    uiSleep 0.5;
    cvo_redmag_core_menuCache = [];
    private _options = cba_ui_ItemContextMenuOptions get "#Magazine";
    ["cvo_redmag_core_unlink" in _options && {"cvo_redmag_core_join" in _options} &&
        {"cvo_redmag_core_unloadBox" in _options} && {"cvo_redmag_core_loadBox" in (cba_ui_ItemContextMenuOptions get "#All")},
        "M5 inventory context actions"] call _assert;
    [getText (configOf player >> "ACE_Actions" >> "ACE_Weapon" >> "ace_reload_linkBelt" >> "condition") == "false",
        "M5 ACE assisted linking disabled"] call _assert;
    [getText (configOf player >> "ACE_SelfActions" >> "ACE_RepackMagazines" >> "condition") == "false" &&
        {!("ace_magazinerepack_contextMenuRepackAction" in _options)} && {"cvo_redmag_core_unload" in _options},
        "ACE repack replaced"] call _assert;
    [count ([player,player,[]] call cvo_redmag_core_fnc_menuChildren) == 4, "four quick groups"] call _assert;
    [!("cvo_redmag_core_repack" in _options), "repack limited to dialog"] call _assert;
    private _loaded = primaryWeaponMagazine player;
    private _indices = [];
    {if ((_x select 0) == _mag) then {_indices pushBack _forEachIndex}} forEach call _snapshot;
    [player,["refill",_indices,[],30],"Test batch",call _snapshot] call cvo_redmag_core_fnc_startAction;
    uiSleep 1;
    [weaponLowered player, "lowered weapon"] call _assert;
    uiSleep 2;
    [[_mag,30] in call _rows && {[_mag,14] in call _rows} && {_empty in items player} &&
        {primaryWeaponMagazine player isEqualTo _loaded}, "timed batch refill leaves Empty and loaded weapon alone"] call _assert;

    removeAllWeapons player;
    removeAllItems player;
    player addItem _empty;
    player addMagazine [_box,16];
    private _find = {
        private _key = _this;
        (call _snapshot) findIf {(_x select 0) == _key}
    };
    private _fill = ["refill",[_empty call _find],_mix,30];
    [_fill call _apply && {call _rows isEqualTo [[_preferred,16]]}, "fill from Empty"] call _assert;
    [["unload",[_preferred call _find],[],0] call _apply && {[_box,16] in call _rows} && {_empty in items player}, "unload"] call _assert;
    [["split",[_box call _find],[],6] call _apply && {[_box,6] in call _rows} && {[_box,10] in call _rows}, "split"] call _assert;
    _indices = [];
    {if ((_x select 0) == _box) then {_indices pushBack _forEachIndex}} forEach call _snapshot;
    [["combine",_indices,[],0] call _apply && {[_box,16] in call _rows}, "combine"] call _assert;
    ["refill",[_empty call _find],_mix,30] call _apply;
    (vestContainer player) addMagazineAmmoCargo [_mag,1,8];
    [["repack",[_mag call _find,_preferred call _find],[],0] call _apply && {[_preferred,24] in call _rows} &&
        {_empty in itemCargo vestContainer player}, "repack retains donor in vest"] call _assert;
    private _before = call _snapshot;
    private _p = [_before,["unload",[_preferred call _find],[],0]] call cvo_redmag_core_fnc_plan;
    removeAllWeapons player;
    [!([player,_before,_p select 1] call cvo_redmag_core_fnc_applyPlan), "stale input blocked"] call _assert;

    removeAllItems player;
    player addItem _empty;
    player addMagazine [_box,20];
    m3_interrupted = false;
    ["cvo_redmag_refillCompleted",{m3_interrupted = _this select 2}] call CBA_fnc_addEventHandler;
    [player,["refill",[_empty call _find],_mix,30],"Test interruption",call _snapshot] call cvo_redmag_core_fnc_startAction;
    uiSleep 0.7;
    // Same display teardown as ACE's Escape key handler.
    "ace_common_progressBarDisplay" cutText ["", "PLAIN"];
    uiSleep 0.5;
    private _sum = 0;
    {_sum = _sum + (_x select 1)} forEach call _rows;
    [m3_interrupted && {_sum == 20} && {count call _rows == 2} && {!(_empty in items player)},
        format ["interrupt preserves rounds %1",call _rows]] call _assert;

    disableSerialization;
    [player,"split",["split",[_box call _find],[],3],call _snapshot] call cvo_redmag_core_fnc_openDialog;
    uiSleep 0.25;
    private _picker = allDisplays select {_x getVariable ["quick",false]};
    [count _picker == 1 && {ctrlText ((_picker select 0) displayCtrl 46) == "3"}, "numeric picker"] call _assert;
    if (_picker isNotEqualTo []) then {(_picker select 0) closeDisplay 2};
    player addMagazine ["cvo_redmag_pack_556_ball_box20",7];
    [player] call cvo_redmag_core_fnc_normalize;
    [[_box,7] in call _rows,"normalization without combining"] call _assert;
    if (isClass (configFile >> "CfgVehicles" >> "cvo_redmag_can_base")) then {
        call compile preprocessFileLineNumbers "m4_cans.sqf";
    };
    cvo_redmag_core_ammoMode = _originalMode;
    cvo_redmag_core_refill_timePerRound = _oldTime;
    call compile preprocessFileLineNumbers "m6_arsenal.sqf";
    diag_log format ["M3 DONE failures %1",_failures];
    endMission (["LOSER","END1"] select (_failures isEqualTo []));
};
