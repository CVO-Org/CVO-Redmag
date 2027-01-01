/*
* Front row: opened tins. Second row: crates. Third row: sealed tins with a packet beside them.
* Use the scroll menu on a tin or crate. "All" actions are on the player.
* The first tin plays through every stage once by itself; the result is written to the RPT ([tintest]).
*/
if (!hasInterface) exitWith {};

private _calibers = ["762x54", "545x39", "762x39", "9x18", "9x19", "9x39", "9x39_sp6", "127x108"];
private _origin = [2000, 2000, 0];
tintest_tins = [];
tintest_crates = [];
tintest_missing = 0;

// number of packets, from the config
tintest_fnc_packs = {
    params ["_tin"];
    count (("(configName _x) select [0, 5] == 'pack_'") configClasses (configOf _tin >> "AnimationSources"))
};

// next packet that is still there, 0 when the tin is empty
tintest_fnc_nextPack = {
    params ["_tin"];
    private _next = 0;
    for "_i" from 1 to ([_tin] call tintest_fnc_packs) do {
        if (_tin animationSourcePhase format ["pack_%1", _i] < 0.5) exitWith { _next = _i };
    };
    _next
};

tintest_fnc_takePack = {
    params ["_tin"];
    private _next = [_tin] call tintest_fnc_nextPack;
    if (_next > 0) then { _tin animateSource [format ["pack_%1", _next], 1, true] };
};

tintest_fnc_refill = {
    params ["_tin"];
    for "_i" from 1 to ([_tin] call tintest_fnc_packs) do {
        _tin animateSource [format ["pack_%1", _i], 0, true];
    };
};

tintest_fnc_place = {
    params ["_class", "_pos", "_dir"];
    private _object = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
    _object setDir _dir;
    _object setPosATL _pos;
    if (isNull _object) then {
        tintest_missing = tintest_missing + 1;
        diag_log text format ["[tintest] FAILED: could not create %1", _class];
    };
    _object
};

tintest_fnc_action = {
    params ["_object", "_title", "_code", "_condition"];
    _object addAction [_title, _code, nil, 1.5, true, false, "", _condition, 3];
};

{
    private _x0 = (_forEachIndex - 3.5) * 0.6;

    private _tin = ["cvo_redmag_soviet_tin_open_" + _x, _origin vectorAdd [_x0, 0, 0], 270] call tintest_fnc_place;
    tintest_tins pushBack _tin;
    [_tin, "Take a pack", { [_this select 0] call tintest_fnc_takePack },
        "_target animationSourcePhase 'flap' > 0.9 && { [_target] call tintest_fnc_nextPack > 0 }"] call tintest_fnc_action;
    [_tin, "Fold the lid down", { (_this select 0) animateSource ["flap", 0] },
        "_target animationSourcePhase 'flap' > 0.9"] call tintest_fnc_action;
    [_tin, "Tape it shut", { (_this select 0) animateSource ["tape", 0, true] },
        "_target animationSourcePhase 'flap' < 0.1 && { _target animationSourcePhase 'tape' > 0.5 }"] call tintest_fnc_action;
    [_tin, "Take the tape off", { (_this select 0) animateSource ["tape", 1, true] },
        "_target animationSourcePhase 'tape' < 0.5"] call tintest_fnc_action;
    [_tin, "Open the lid", { (_this select 0) animateSource ["flap", 1] },
        "_target animationSourcePhase 'flap' < 0.1 && { _target animationSourcePhase 'tape' > 0.5 }"] call tintest_fnc_action;
    [_tin, "Put all packs back", { [_this select 0] call tintest_fnc_refill },
        "_target animationSourcePhase 'flap' > 0.9 && { _target animationSourcePhase 'pack_1' > 0.5 }"] call tintest_fnc_action;

    private _crate = ["cvo_redmag_soviet_crate_" + _x, _origin vectorAdd [_x0 * 1.6, 1.8, 0], 0] call tintest_fnc_place;
    tintest_crates pushBack _crate;
    [_crate, "Cut the strap", { (_this select 0) animateSource ["strap", 1, true] },
        "_target animationSourcePhase 'strap' < 0.5"] call tintest_fnc_action;
    [_crate, "Open the crate", { (_this select 0) animateSource ["lid", 1] },
        "_target animationSourcePhase 'strap' > 0.5 && { _target animationSourcePhase 'lid' < 0.1 }"] call tintest_fnc_action;
    [_crate, "Take a tin", {
        params ["_crate"];
        _crate animateSource [["tin_1", "tin_2"] select (_crate animationSourcePhase "tin_1" > 0.5), 1, true];
    }, "_target animationSourcePhase 'lid' > 0.9 && { _target animationSourcePhase 'tin_2' < 0.5 }"] call tintest_fnc_action;
    [_crate, "Put the tins back", {
        params ["_crate"];
        { _crate animateSource [_x, 0, true] } forEach ["tin_1", "tin_2"];
    }, "_target animationSourcePhase 'lid' > 0.9 && { _target animationSourcePhase 'tin_1' > 0.5 }"] call tintest_fnc_action;
    [_crate, "Close the crate", { (_this select 0) animateSource ["lid", 0] },
        "_target animationSourcePhase 'lid' > 0.9"] call tintest_fnc_action;

    ["cvo_redmag_soviet_tin_" + _x, _origin vectorAdd [_x0, 3.2, 0], 0] call tintest_fnc_place;
    ["cvo_redmag_round_packet_" + _x, _origin vectorAdd [_x0, 2.9, 0], 0] call tintest_fnc_place;
} forEach _calibers;

player setPosATL (_origin vectorAdd [0, -1.6, 0]);
player setDir 0;
player allowDamage false;
player switchMove "AmovPknlMstpSnonWnonDnon";
removeAllWeapons player;

// all at once
player addAction ["<t color='#ffcc66'>All: open the lids</t>", { { _x animateSource ["tape", 1, true]; _x animateSource ["flap", 1] } forEach tintest_tins }, nil, 0.5, false, false];
player addAction ["<t color='#ffcc66'>All: fold the lids down</t>", { { _x animateSource ["flap", 0] } forEach tintest_tins }, nil, 0.4, false, false];
player addAction ["<t color='#ffcc66'>All: take a pack</t>", { { [_x] call tintest_fnc_takePack } forEach tintest_tins }, nil, 0.3, false, false];
player addAction ["<t color='#ffcc66'>All: open or close the crates</t>", {
    private _to = parseNumber (tintest_crates select 0 animationSourcePhase "lid" < 0.5);
    { _x animateSource ["strap", 1, true]; _x animateSource ["lid", _to] } forEach tintest_crates;
}, nil, 0.2, false, false];

// one round through every stage with the first tin and crate, checked on the way
[] spawn {
    private _tin = tintest_tins select 0;
    private _crate = tintest_crates select 0;
    private _failed = tintest_missing;
    private _check = {
        params ["_what", "_object", "_source", "_expected"];
        private _phase = _object animationSourcePhase _source;
        private _ok = abs (_phase - _expected) < 0.01;
        if (!_ok) then { _failed = _failed + 1 };
        diag_log text format ["[tintest] %1: %2 (%3 = %4, expected %5)", ["FAILED", "ok"] select _ok, _what, _source, _phase, _expected];
    };

    sleep 4;
    hint "The first tin and crate play through once. After that use the scroll menu.";
    { ["starts open", _x, "flap", 1] call _check; ["starts without tape", _x, "tape", 1] call _check } forEach tintest_tins;

    _tin animateSource ["flap", 0];
    sleep 1;
    private _half = _tin animationSourcePhase "flap";
    diag_log text format ["[tintest] %1: lid is moving (flap = %2 after 1 s)", ["FAILED", "ok"] select (_half > 0.1 && _half < 0.9), _half];
    if !(_half > 0.1 && _half < 0.9) then { _failed = _failed + 1 };
    sleep 2;
    ["folded down", _tin, "flap", 0] call _check;
    _tin animateSource ["tape", 0, true];
    sleep 2;
    ["taped", _tin, "tape", 0] call _check;
    _tin animateSource ["tape", 1, true];
    sleep 1;
    _tin animateSource ["flap", 1];
    sleep 3;
    ["open again", _tin, "flap", 1] call _check;
    for "_i" from 1 to 5 do { [_tin] call tintest_fnc_takePack; sleep 0.5 };
    ["fifth pack taken", _tin, "pack_5", 1] call _check;
    ["sixth pack still there", _tin, "pack_6", 0] call _check;

    _crate animateSource ["strap", 1, true];
    sleep 1;
    _crate animateSource ["lid", 1];
    sleep 2.5;
    ["crate open", _crate, "lid", 1] call _check;
    _crate animateSource ["tin_1", 1, true];
    sleep 1;
    ["tin taken", _crate, "tin_1", 1] call _check;

    diag_log text format ["[tintest] done, %1 failed", _failed];
    hint format ["Done. %1", ["Checks failed, see the RPT.", "Your turn: scroll menu."] select (_failed == 0)];
};
