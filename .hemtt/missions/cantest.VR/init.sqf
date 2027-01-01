/*
* Front row: ammo cans. Second row: wirebound crates. Third row: one pack of each kind.
* Use the scroll menu on a can or crate. "All" actions are on the player.
* The first can and crate play through every stage once by themselves; the result is written to the RPT ([cantest]).
*/
if (!hasInterface) exitWith {};

private _calibers = ["556x45", "556x45_link", "762x51_link", "762x51_lr", "127x99", "9x19", "12ga", "65x39"];
private _origin = [2000, 2000, 0];
cantest_cans = [];
cantest_crates = [];
cantest_missing = 0;

// all sources of an object whose name starts with a prefix: "pack_" or "can_"
cantest_fnc_parts = {
    params ["_object", "_prefix"];
    private _count = count ((configProperties [configOf _object >> "AnimationSources", "isClass _x"]) select { (configName _x) find _prefix == 0 });
    private _parts = [];
    for "_i" from 1 to _count do { _parts pushBack format ["%1%2", _prefix, _i] };
    _parts
};

// the next part that is still there, "" when all are gone
cantest_fnc_next = {
    params ["_object", "_prefix"];
    private _left = ([_object, _prefix] call cantest_fnc_parts) select { _object animationSourcePhase _x < 0.5 };
    _left param [0, ""]
};

cantest_fnc_take = {
    params ["_object", "_prefix"];
    private _next = [_object, _prefix] call cantest_fnc_next;
    if (_next != "") then { _object animateSource [_next, 1, true] };
};

cantest_fnc_refill = {
    params ["_object", "_prefix"];
    { _object animateSource [_x, 0, true] } forEach ([_object, _prefix] call cantest_fnc_parts);
};

// the handle has to be down; the latch goes first when opening and last when closing
cantest_fnc_lid = {
    params ["_can", "_open"];
    if (_open) then {
        _can animateSource ["handle", 0];
        _can animateSource ["seal", 1, true];
        _can animateSource ["latch", 1];
        sleep 0.4;
        _can animateSource ["lid", 1];
    } else {
        _can animateSource ["lid", 0];
        sleep 1;
        _can animateSource ["latch", 0];
    };
};

// the front of the crate folds down together with the lid
cantest_fnc_crate = {
    params ["_crate", "_to"];
    { _crate animateSource [_x, _to] } forEach ["lid", "front"];
};

cantest_fnc_place = {
    params ["_class", "_pos", "_dir"];
    private _object = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
    _object setDir _dir;
    _object setPosATL _pos;
    if (isNull _object) then {
        cantest_missing = cantest_missing + 1;
        diag_log text format ["[cantest] FAILED: could not create %1", _class];
    };
    _object
};

cantest_fnc_action = {
    params ["_object", "_title", "_code", "_condition"];
    _object addAction [_title, _code, nil, 1.5, true, false, "", _condition, 3];
};

{
    private _x0 = (_forEachIndex - 3.5) * 0.6;

    private _can = ["cvo_redmag_nato_can_" + _x, _origin vectorAdd [_x0, 0, 0], 90] call cantest_fnc_place;
    cantest_cans pushBack _can;
    [_can, "Open the can", { [_this select 0, true] spawn cantest_fnc_lid },
        "_target animationSourcePhase 'lid' < 0.1"] call cantest_fnc_action;
    [_can, "Take a pack", { [_this select 0, "pack_"] call cantest_fnc_take },
        "_target animationSourcePhase 'lid' > 0.9 && { [_target, 'pack_'] call cantest_fnc_next != '' }"] call cantest_fnc_action;
    [_can, "Put all packs back", { [_this select 0, "pack_"] call cantest_fnc_refill },
        "_target animationSourcePhase 'lid' > 0.9 && { _target animationSourcePhase 'pack_1' > 0.5 }"] call cantest_fnc_action;
    [_can, "Close the can", { [_this select 0, false] spawn cantest_fnc_lid },
        "_target animationSourcePhase 'lid' > 0.9"] call cantest_fnc_action;
    [_can, "Raise or lower the handle", {
        params ["_can"];
        _can animateSource ["handle", parseNumber (_can animationSourcePhase "handle" < 0.5)];
    }, "_target animationSourcePhase 'lid' < 0.1"] call cantest_fnc_action;

    private _crate = ["cvo_redmag_nato_crate_" + _x, _origin vectorAdd [_x0 * 1.6, 1.8, 0], 0] call cantest_fnc_place;
    cantest_crates pushBack _crate;
    [_crate, "Untwist the wires", { (_this select 0) animateSource ["wire", 1, true] },
        "_target animationSourcePhase 'wire' < 0.5"] call cantest_fnc_action;
    [_crate, "Open the crate", { [_this select 0, 1] call cantest_fnc_crate },
        "_target animationSourcePhase 'wire' > 0.5 && { _target animationSourcePhase 'lid' < 0.1 }"] call cantest_fnc_action;
    [_crate, "Take a can", { [_this select 0, "can_"] call cantest_fnc_take },
        "_target animationSourcePhase 'lid' > 0.9 && { [_target, 'can_'] call cantest_fnc_next != '' }"] call cantest_fnc_action;
    [_crate, "Put the cans back", { [_this select 0, "can_"] call cantest_fnc_refill },
        "_target animationSourcePhase 'lid' > 0.9 && { _target animationSourcePhase 'can_1' > 0.5 }"] call cantest_fnc_action;
    [_crate, "Close the crate", { [_this select 0, 0] call cantest_fnc_crate },
        "_target animationSourcePhase 'lid' > 0.9"] call cantest_fnc_action;

    ["cvo_redmag_nato_pack_" + _x, _origin vectorAdd [_x0, 3, 0], 0] call cantest_fnc_place;
} forEach _calibers;

player setPosATL (_origin vectorAdd [0, -1.6, 0]);
player setDir 0;
player allowDamage false;
player switchMove "AmovPknlMstpSnonWnonDnon";
removeAllWeapons player;

// all at once
player addAction ["<t color='#ffcc66'>All: open the cans</t>", { { [_x, true] spawn cantest_fnc_lid } forEach cantest_cans }, nil, 0.5, false, false];
player addAction ["<t color='#ffcc66'>All: close the cans</t>", { { [_x, false] spawn cantest_fnc_lid } forEach cantest_cans }, nil, 0.4, false, false];
player addAction ["<t color='#ffcc66'>All: take a pack</t>", { { [_x, "pack_"] call cantest_fnc_take } forEach cantest_cans }, nil, 0.3, false, false];
player addAction ["<t color='#ffcc66'>All: open or close the crates</t>", {
    private _to = parseNumber (cantest_crates select 0 animationSourcePhase "lid" < 0.5);
    { _x animateSource ["wire", 1, true]; [_x, _to] call cantest_fnc_crate } forEach cantest_crates;
}, nil, 0.2, false, false];

// one round through every stage with the first can and crate, checked on the way
[] spawn {
    private _can = cantest_cans select 0;
    private _crate = cantest_crates select 0;
    private _failed = cantest_missing;
    private _check = {
        params ["_what", "_object", "_source", "_expected"];
        private _phase = _object animationSourcePhase _source;
        private _ok = abs (_phase - _expected) < 0.01;
        if (!_ok) then { _failed = _failed + 1 };
        diag_log text format ["[cantest] %1: %2 (%3 = %4, expected %5)", ["FAILED", "ok"] select _ok, _what, _source, _phase, _expected];
    };

    sleep 4;
    hint "The first can and crate play through once. After that use the scroll menu.";
    { ["starts closed", _x, "lid", 0] call _check; ["starts latched", _x, "latch", 0] call _check } forEach cantest_cans;

    _can animateSource ["handle", 1];
    sleep 1.5;
    ["handle up", _can, "handle", 1] call _check;
    _can animateSource ["handle", 0];
    sleep 1;
    [_can, true] call cantest_fnc_lid;
    sleep 0.5;
    private _half = _can animationSourcePhase "lid";
    private _moving = _half > 0.1 && _half < 0.9;
    if (!_moving) then { _failed = _failed + 1 };
    diag_log text format ["[cantest] %1: lid is moving (lid = %2 after 0.5 s)", ["FAILED", "ok"] select _moving, _half];
    sleep 1.5;
    ["open", _can, "lid", 1] call _check;
    ["unlatched", _can, "latch", 1] call _check;
    for "_i" from 1 to 3 do { [_can, "pack_"] call cantest_fnc_take; sleep 0.5 };
    ["third pack taken", _can, "pack_3", 1] call _check;
    ["fourth pack still there", _can, "pack_4", 0] call _check;
    [_can, false] call cantest_fnc_lid;
    sleep 1.5;
    ["closed again", _can, "lid", 0] call _check;
    ["latched again", _can, "latch", 0] call _check;

    _crate animateSource ["wire", 1, true];
    sleep 1;
    [_crate, 1] call cantest_fnc_crate;
    sleep 2.5;
    ["crate open", _crate, "lid", 1] call _check;
    ["crate front down", _crate, "front", 1] call _check;
    [_crate, "can_"] call cantest_fnc_take;
    sleep 1;
    ["can taken", _crate, "can_1", 1] call _check;

    diag_log text format ["[cantest] done, %1 failed", _failed];
    hint format ["Done. %1", ["Checks failed, see the RPT.", "Your turn: scroll menu."] select (_failed == 0)];
};
