// Run only in a disposable single-player preview. Mode overrides are local to this test.
if (isMultiplayer || {!hasInterface}) exitWith {};
private _oldMode = call cvo_redmag_core_fnc_getAmmoMode;
private _time = cvo_redmag_core_refill_timePerRound;
private _unload = _time * cvo_redmag_core_refill_unloadMultiplier;
private _failures = [];
private _checks = 0;
private _check = {
    params ["_ok", "_name"];
    _checks = _checks + 1;
    if (!_ok) then {_failures pushBack _name; diag_log format ["M3 FAIL %1", _name]};
};
private _mag = "30Rnd_556x45_Stanag";
private _tracer = "30Rnd_556x45_Stanag_Tracer_Red";
private _empty = "cvo_redmag_empty_stanag30";
private _box = "cvo_redmag_pack_556x45_box20";
private _clip = "cvo_redmag_pack_556x45_clip10";
private _ball = "cvo_redmag_pack_556_ball_box20";
private _red = "cvo_redmag_pack_556_tracer_box20";
private _mix = ["556_ball", "556_tracer", 0, 4];
private _fill = ["refill",[0],_mix,30];
private _repack = ["repack",[0,1],[],0];
private _plan = cvo_redmag_core_fnc_plan;
private _countRound = {
    params ["_rows", "_round"];
    private _sum = 0;
    {if ((_x select 1) > 0 && {([_x select 0] call cvo_redmag_core_fnc_packRound) == _round}) then {_sum = _sum + (_x select 1)}} forEach _rows;
    _sum
};
{
    cvo_redmag_core_ammoMode = _x;
    private _mode = _x;
    // Round-trip every mapped magazine load, including the cased 6.5 and MX SW.
    {
        private _id = _x;
        _y params ["", "_capacity", "_bodyItem", "_type"];
        if (_type != "mag") then {continue};
        {
            private _pattern = _x;
            private _class = [_id, _pattern] call cvo_redmag_core_fnc_magazineFor;
            private _out = ([[[_class,_capacity,objNull]],["unload",[0],[],0]] call _plan) select 1;
            private _back = ([_out,["refill",[0],_pattern,_capacity]] call _plan) select 1;
            [(_out select 0 select 0) == _bodyItem && {(_back select 0 select 0) == _class} &&
                {(_back select 0 select 1) == _capacity} && {count (_back select {(_x select 1) != 0}) == 1},
                format ["%1 round trip %2",_mode,_class]] call _check;
        } forEach ([_id] call cvo_redmag_core_fnc_compatibleLoads);
    } forEach cvo_redmag_core_bodies;
    private _round = ["556_ball"] call cvo_redmag_core_fnc_resolveRoundType;
    private _input = [[_empty,-1,objNull],[_ball,20,objNull],[_ball,6,objNull],[_red,4,objNull]];
    private _full = [_input,_fill] call _plan;
    [abs ((_full select 0) - 30 * _time) < 0.001, _mode + " full duration"] call _check;
    [(_input select 0 select 1) == -1, _mode + " immutable input"] call _check;
    for "_i" from 1 to 30 do {
        private _out = ([_input,_fill,(_i + 0.1) * _time] call _plan) select 1;
        private _class = _out select 0 select 0;
        [(_out select 0 select 1) == _i, format ["%1 fill %2",_mode,_i]] call _check;
        private _back = ([_out,["unload",[0],[],0]] call _plan) select 1;
        [(_back select 0 select 1) == -1, _mode + " empty"] call _check;
        private _expected = [30,26] select (_mode == "complex");
        [([_back,_round] call _countRound) == _expected, _mode + " ball conservation"] call _check;
        if (_mode == "complex") then {
            [([_back,"556_tracer"] call _countRound) == 4, "tracer conservation"] call _check;
        };
    };
    private _r = [[[_mag,17,objNull],[_tracer,8,objNull]],_repack] call _plan;
    [((_r select 0) == 0) == (_mode == "complex"), _mode + " cross-load repack"] call _check;
    private _split = ([[[_ball,13,objNull]],["split",[0],[],5]] call _plan) select 1;
    [(_split apply {_x select 1}) isEqualTo [8,5], _mode + " split"] call _check;
    private _combined = ([_split,["combine",[0,1],[],0]] call _plan) select 1;
    [(_combined select 0 select 1) == 13 && {(_combined select 0 select 0) == (([_round] call cvo_redmag_core_fnc_packInfo) select 0)}, _mode + " combine"] call _check;
} forEach ["basic","simple","complex"];
[([_box] call cvo_redmag_core_fnc_packRound) == "", "generic pack inert"] call _check;
[([[[_empty,-1,objNull],[_ball,20,objNull]],_fill] call _plan) select 0 == 0, "no tracer fallback"] call _check;
private _mixed = ([[[_mag,20,objNull],[_mag,7,objNull]],_repack] call _plan) select 1;
[(_mixed apply {_x select 1}) isEqualTo [23,4], "mixed repack preserves both tracer stacks"] call _check;
cvo_redmag_core_ammoMode = "basic";
private _parts = [[_mag,12,objNull],[_mag,24,objNull],[_empty,-1,objNull],[_box,20,objNull]];
private _all = ([_parts,["refill",[0,1],[],30]] call _plan) select 1;
[(_all apply {_x select 1}) isEqualTo [26,30,-1,0], "fullest first, unselected empty untouched"] call _check;
private _fast = [[[_empty,-1,objNull],[_clip,10,objNull],[_box,5,objNull]],_fill] call _plan;
[abs ((_fast select 0) - (10 * cvo_redmag_core_refill_stripperMultiplier + 5) * _time) < 0.001, "clip timing"] call _check;
private _r = ([[[_mag,8,objNull],[_mag,17,objNull]],_repack,3.1 * (_time + _unload)] call _plan) select 1;
[(_r apply {_x select 1}) isEqualTo [5,20], "interrupt repack"] call _check;
private _single = ([_parts,["refill",[2],_mix,9]] call _plan) select 1;
[(_single apply {_x select 1}) isEqualTo [12,24,9,11], "single empty target"] call _check;
private _less = ([_parts,["unload",[0,1],[],15]] call _plan) select 1;
[(_less apply {_x select 1}) isEqualTo [12,15,-1,20,9], "unload floor"] call _check;
private _splitClip = ([[[_clip,9,objNull]],["split",[0],[],4]] call _plan) select 1;
[(_splitClip select 0) isEqualTo [_clip,5,objNull] && {(_splitClip select 1) isEqualTo [_box,4,objNull]}, "clip remainder"] call _check;
private _clipOrder = ([[[_mag,7,objNull],[_box,3,objNull],[_clip,7,objNull]],["refill",[0],[],12]] call _plan) select 1;
[(_clipOrder apply {_x select 1}) isEqualTo [12,3,2], "compatible clip first"] call _check;
private _mx = "30Rnd_65x39_caseless_mag";
private _invalid = [[[_mag,7,objNull],[_mx,7,objNull]],["refill",[0,1],[],30]] call _plan;
[(_invalid select 0) == 0, "cannot refill different bodies"] call _check;
{
    private _result = [_parts,["unload",[_x],[],0]] call _plan;
    [_result isEqualTo [0,_parts], "reject invalid row index " + str _x] call _check;
} forEach [0.5,"0",-1,count _parts];
cvo_redmag_core_ammoMode = _oldMode;
cvo_redmag_core_menuCache = [];
diag_log format ["M3 PLANS %1 checks, %2 failures", _checks, count _failures];
_failures
