// Run in a disposable single-player mission with inventory closed. See m2_retention.md.
if (isMultiplayer || {!hasInterface} || {!canSuspend}) exitWith {};
private _unit = player;
private _mag = "30Rnd_556x45_Stanag";
private _empty = "cvo_redmag_empty_stanag30";
if (!cvo_redmag_core_empties_enabled || {!(_unit canAdd _empty)} || {!isNull findDisplay 602}) exitWith {
    systemChat "Enable retention, close inventory and leave space for one Empty.";
};

private _box = createVehicle ["Box_NATO_Ammo_F", getPosATL _unit, [], 3, "NONE"];
clearMagazineCargoGlobal _box;
clearItemCargoGlobal _box;
_box addMagazineAmmoCargo [_mag, 1, 0];
_box addMagazineAmmoCargo [_mag, 1, 12];
private _count = {{_x == _empty} count items _unit};
private _before = call _count;
private _failures = [];
private _check = {
    params ["_ok", "_name"];
    if (!_ok) then {_failures pushBack _name};
};
private _args = [_unit, "arifle_MX_F", "this"];
private _outgoing = [_mag, 0, 900001, -42];

(_args + [_outgoing]) call cvo_redmag_core_fnc_onMagazineUnloaded;
(_args + [[], []]) call cvo_redmag_core_fnc_onReloaded;
(_args + [[], [_mag, 12, 900002, -42]]) call cvo_redmag_core_fnc_onReloaded;
(_args + [[], ["1Rnd_HE_Grenade_shell", 0, 900003, -42]]) call cvo_redmag_core_fnc_onReloaded;
[(call _count) == _before, "script unload, absent, partial or unmapped magazine"] call _check;

[_unit, _box, objNull] call cvo_redmag_core_fnc_onInventoryOpened;
(_args + [_outgoing]) call cvo_redmag_core_fnc_onMagazineUnloaded;
(_args + [[], _outgoing]) call cvo_redmag_core_fnc_onReloaded;
_box addMagazineAmmoCargo [_mag, 1, 0];
_unit setVariable ["cvo_redmag_core_inventorySnapshot", nil];
uiSleep 0.2;
private _cargo = magazinesAmmoCargo _box;
[{_x isEqualTo [_mag, 0]} count _cargo == 1, "existing zero-round magazine"] call _check;
[{_x isEqualTo [_mag, 12]} count _cargo == 1, "existing partial magazine"] call _check;
[{_x == _empty} count itemCargo _box == 1, "one Empty in cargo"] call _check;
[(call _count) == _before, "no duplicate in player inventory"] call _check;

private _reload = _args + [[], [_mag, 0, 10000301, -42]];
_reload call cvo_redmag_core_fnc_onReloaded;
_reload call cvo_redmag_core_fnc_onReloaded;
[(call _count) == _before + 1, "one Empty on reload"] call _check;
if ((call _count) > _before) then {_unit removeItem _empty};
(_args + [[], [_mag, 0, 10000302, -42]]) call cvo_redmag_core_fnc_onReloaded;
[(call _count) == _before + 1, "distinct adjacent engine IDs"] call _check;
if ((call _count) > _before) then {_unit removeItem _empty};
deleteVehicle _box;
private _result = if (_failures isEqualTo []) then {"M2 PASS"} else {format ["M2 FAIL %1", _failures]};
diag_log _result;
systemChat _result;
