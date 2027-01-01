[cvo_redmag_core_placement in ["BVU","BUV","VBU","VUB","UBV","UVB"],"M4 placement setting"] call _assert;
removeAllItems player;
{player removeMagazines _x} forEach magazines player;
private _can = ["cvo_redmag_can_m2a1",player modelToWorld [1,0,0],"556_ball",640] call cvo_redmag_core_fnc_createCan;
private _state = {[_can] call cvo_redmag_core_fnc_canState};
uiSleep 0.5;
private _initial = call _state;
m4_changes = [];
private _changeEvent = ["cvo_redmag_canChanged",{m4_changes pushBack _this}] call CBA_fnc_addEventHandler;
{
    [player,900,"transfer",[_x]] call cvo_redmag_core_fnc_canServer;
} forEach [
    [_can,"556x45",1],
    [_can,_initial select 0,0,_initial select 7,getPosWorld _can],
    [_can,"556x45",1,_initial select 7,[]],
    [_can,"556x45",1,_initial select 7,[0,0,"bad"]],
    [_can,"556x45","1",_initial select 7,getPosWorld _can]
];
[(call _state) isEqualTo _initial && {count cvo_redmag_core_jobs == 0},"M4 invalid requests leave stock untouched"] call _assert;
private _line = [_can,_initial select 0,10,_initial select 7,getPosWorld _can];
// A late grant must not replay the inventory edit while waiting for commit.
private _pending = [899,player,"transfer",[_line],[],diag_tickTime+10,"finishing"];
cvo_redmag_core_pending = +_pending;
[899,"ready"] call cvo_redmag_core_fnc_canReply;
[cvo_redmag_core_pending isEqualTo _pending,"M4 duplicate grant ignored after finish"] call _assert;
cvo_redmag_core_pending = [];
[player,901,"transfer",[_line]] call cvo_redmag_core_fnc_canServer;
[player,901,"transfer",[_line]] call cvo_redmag_core_fnc_canServer;
[((call _state) select 5) == 10 && {count cvo_redmag_core_jobs == 1},"M4 duplicate request holds stock once"] call _assert;
[((call _state) select 5) == 10,"M4 reserve before transfer"] call _assert;
[player,901,"finish",[0]] call cvo_redmag_core_fnc_canServer;
[(call _state) isEqualTo _initial && {count cvo_redmag_core_jobs == 0},"M4 zero usage releases reservation"] call _assert;
[m4_changes isEqualTo [],"M4 holds do not emit stock changes"] call _assert;
[_can,-1] call cvo_redmag_core_fnc_changeRounds;
[_can,1] call cvo_redmag_core_fnc_changeRounds;
["cvo_redmag_canChanged",_changeEvent] call CBA_fnc_removeEventHandler;
[m4_changes isEqualTo [[_can,_initial select 0,639],[_can,_initial select 0,640]],"M4 stock event reports exact changes"] call _assert;
// A failed second line must leave the first can available.
private _invalid = [objNull,_initial select 0,1,0,[0,0,0]];
[player,902,"refill",[_line,_invalid],1] call cvo_redmag_core_fnc_canServer;
[(call _state) isEqualTo _initial && {count cvo_redmag_core_jobs == 0},"M4 reject both lines atomically"] call _assert;
[player,903,"transfer",[_line]] call cvo_redmag_core_fnc_canServer;
[player,902,"finish",[10]] call cvo_redmag_core_fnc_canServer;
[((call _state) select 5) == 10 && {((call _state) select 1) == 640},"M4 stale completion preserves current hold"] call _assert;
[player,903,"finish",[]] call cvo_redmag_core_fnc_canServer;
[(call _state) isEqualTo _initial,"M4 cancelled transfer releases stock"] call _assert;
diag_log format ["M4 initial %1",call _state];
[((call _state) select 4)==840 && {abs (((call _state) select 6)-10.18)<0.01},"M4 capacity and weight"] call _assert;
// Compare the bounded capacity search with one-pack-at-a-time engine queries.
private _roundId = (call _state) select 0;
([_roundId] call cvo_redmag_core_fnc_packInfo) params ["_packClass","_packSize"];
private _space = 0;
{
    private _packs = 0;
    while {_packs < 100 && {_x canAdd [_packClass,_packs+1]}} do {_packs = _packs+1};
    _space = _space + _packs*_packSize;
} forEach ([player] call cvo_redmag_core_fnc_placement);
{
    private _actual = [player,_packClass,_packSize,_x] call cvo_redmag_core_fnc_withdrawalCapacity;
    [_actual == (_space min _x),format ["M4 withdrawal limit %1",_x]] call _assert;
} forEach [0,1,_packSize-1,_packSize,_packSize+1,100*_packSize];
private _small = createVehicle ["cvo_redmag_can_m19a1",player modelToWorld [-1,0,0],[],0,"CAN_COLLIDE"];
uiSleep 0.6;
[([_small] call cvo_redmag_core_fnc_canState) isNotEqualTo [],"M4 automatic can initialization"] call _assert;
{
    [_x] call ace_interact_menu_fnc_compileMenu;
    private _tree = ace_interact_menu_ActNamespace getOrDefault [typeOf _x,[]];
    private _nodes = _tree select {((_x select 0) select 0) == "cvo_redmag_can"};
    [count _nodes == 1, "M4 ACE registered "+typeOf _x] call _assert;
    if (count _nodes == 1) then {
        private _action = (_nodes select 0) select 0;
        private _params = [_x,player,_action select 6];
        [_params call (_action select 4), "M4 ACE visible "+typeOf _x] call _assert;
        (_params + [_action]) call (_action select 10);
        diag_log format ["M4 ACE label %1",_action select 1];
        [(_action select 1) find "/" >= 0,"M4 ACE contents "+typeOf _x] call _assert;
        private _children = _params call (_action select 5);
        [_children findIf {((_x select 0) select 1) == localize "STR_cvo_redmag_core_TakePack"} >= 0,"M4 ACE quick withdrawal "+typeOf _x] call _assert;
        if (_x == _can) then {_params call (_action select 3)};
    };
} forEach [_small,_can];
[_small,"556_ball",125,100] call cvo_redmag_core_fnc_setContents;
private _change = {[_small,_this] call cvo_redmag_core_fnc_changeRounds};
[(20 call _change) == 0,"M4 reject deposit into overfilled can"] call _assert;
[((-50) call _change) == -50,"M4 withdraw from overfilled can"] call _assert;
[(50 call _change) == 25,"M4 cap deposit at custom limit"] call _assert;
[((-150) call _change) == -100,"M4 prevent negative stock"] call _assert;
[_small,"556_ball",0,100,true] call cvo_redmag_core_fnc_setContents;
[((-50) call _change) == 0 && {(([_small] call cvo_redmag_core_fnc_canState) select 1) == 100},"M4 infinite can stays full"] call _assert;
deleteVehicle _small;
uiSleep 0.5;
private _ds = allDisplays select {(_x getVariable ["op",""])=="can"};
[count _ds == 1,"M4 dialog"] call _assert;
if (_ds isNotEqualTo []) then {
private _d=_ds select 0;
{
    private _label = localize ("STR_cvo_redmag_core_" + _x);
    [_label != "" && {ctrlText (_d displayCtrl (74 + _forEachIndex)) == _label},"M4 localized preset " + _x] call _assert;
} forEach ["OneBox","Half","Max"];
private _image = toLowerANSI ctrlText (_d displayCtrl 60);
[_image != "" && {_image != "picturething"},"M4 ammo can texture"] call _assert;
(_d displayCtrl 72) ctrlSetText "-5";
[_d,"input",-5] call cvo_redmag_core_fnc_dialogInput;
[ctrlText (_d displayCtrl 72) == "0" && {!ctrlEnabled (_d displayCtrl 79)},"M4 negative withdrawal clamps to zero"] call _assert;
[_d,"1 Box"] call cvo_redmag_core_fnc_dialogInput;
[parseNumber ctrlText (_d displayCtrl 72) > 0,"M4 one-box preset selects rounds"] call _assert;
[_d,"amount",100] call cvo_redmag_core_fnc_dialogInput;
[_d,"transfer"] call cvo_redmag_core_fnc_dialogInput;
uiSleep 1;
diag_log format ["M4 withdrawal %1 %2",call _state,call _rows];
[((call _state) select 1)==540 && {count call _rows ==5},"M4 withdraw 100"] call _assert;
[_d,"deposit"] call cvo_redmag_core_fnc_dialogInput;
[_d,"Max"] call cvo_redmag_core_fnc_dialogInput;
[_d,"transfer"] call cvo_redmag_core_fnc_dialogInput;
uiSleep 1;
[((call _state) select 1)==640 && {call _rows isEqualTo []},"M4 return all"] call _assert;
_d closeDisplay 2;
};
cvo_redmag_core_ammoMode="complex";
[_can,"556_ball",26] call cvo_redmag_core_fnc_setContents;
private _other=["cvo_redmag_can_m19a1",player modelToWorld [-1,0,0],"556_tracer",4] call cvo_redmag_core_fnc_createCan;
player addItem _empty;
uiSleep 0.5;
// Simulate a deposit in flight. The planner must skip a locked secondary.
private _secondary = [_other] call cvo_redmag_core_fnc_canState;
_secondary set [8,true];
[_other,_secondary] call cvo_redmag_core_fnc_publishCan;
private _available = [player,_can,call _snapshot,[0],_mix] call cvo_redmag_core_fnc_canSources;
[count _available == 1 && {(_available select 0 select 0) == _can},"M4 skip locked secondary"] call _assert;
_secondary set [8,false];
[_other,_secondary] call cvo_redmag_core_fnc_publishCan;
// A dead unit cannot finish its refill. Release its hold before normal expiry.
private _dummy = (group player) createUnit ["B_Soldier_F",player modelToWorld [6,0,0],[],0,"NONE"];
_dummy setDamage 1;
private _held = call _state;
_held set [5,10];
[_can,_held] call cvo_redmag_core_fnc_publishCan;
cvo_redmag_core_jobs set [-5,[77,[[_can,"556_ball",10,_held select 7]],diag_tickTime+120,_dummy,"refill"]];
uiSleep 1.2;
[((call _state) select 5) == 0 && {((call _state) select 1) == 26} && {!(-5 in cvo_redmag_core_jobs)},"M4 release dead player's hold without debit"] call _assert;
deleteVehicle _dummy;
private _sources=[player,_can,call _snapshot,[0],_mix] call cvo_redmag_core_fnc_canSources;
// The same selected empty should preview different sources without changing inventory.
private _beforePreview = call _snapshot;
[player,"refill",[],[],_can] call cvo_redmag_core_fnc_openDialog;
uiSleep 0.3;
private _preview = allDisplays select {(_x getVariable ["can",objNull]) isEqualTo _can};
[count _preview == 1,"M4 refill preview opens"] call _assert;
if (count _preview == 1) then {
    private _dialog = _preview select 0;
    [_dialog,"all"] call cvo_redmag_core_fnc_dialogInput;
    private _selected = +(_dialog getVariable "ids");
    [_dialog,"row",-1] call cvo_redmag_core_fnc_dialogInput;
    [_dialog,"row",count _beforePreview] call cvo_redmag_core_fnc_dialogInput;
    [_dialog,"load",999] call cvo_redmag_core_fnc_dialogInput;
    [_dialog,"amount",1] call cvo_redmag_core_fnc_dialogInput;
    [(_dialog getVariable "op") == "refill","M4 ignore late transfer field events"] call _assert;
    [(_dialog getVariable "ids") isEqualTo _selected,"M4 ignore stale row and load events"] call _assert;
    [_dialog,"source",1] call cvo_redmag_core_fnc_dialogInput;
    [(_dialog getVariable "startArgs") isEqualTo [],"M4 inventory-only preview excludes cans"] call _assert;
    [_dialog,"source",2] call cvo_redmag_core_fnc_dialogInput;
    (_dialog displayCtrl 46) ctrlSetText "0";
    [_dialog,"number",0] call cvo_redmag_core_fnc_dialogInput;
    [ctrlText (_dialog displayCtrl 46) == "1","M4 refill target clamps to one"] call _assert;
    [_dialog,"slider",30] call cvo_redmag_core_fnc_dialogInput;
    private _args = _dialog getVariable "startArgs";
    [count ((_args param [1,[]]) param [4,[]]) == 2,"M4 can-only preview includes both sources"] call _assert;
    private _origin = getPosWorld _other;
    _other setPosWorld (player modelToWorldWorld [20,0,0]);
    uiSleep 0.7;
    private _updated = _dialog getVariable ["startArgs",[]];
    [!isNull _dialog && {(_dialog getVariable "ids") isEqualTo _selected} &&
        {count ((_updated param [1,[]]) param [4,[]]) <= 1},"M4 preview drops distant secondary and keeps selection"] call _assert;
    _other setPosWorld _origin;
    uiSleep 0.7;
    private _restored = _dialog getVariable ["startArgs",[]];
    [count ((_restored param [1,[]]) param [4,[]]) == 2,"M4 preview restores nearby secondary"] call _assert;
    _other hideObject true;
    uiSleep 0.7;
    private _hidden = _dialog getVariable ["startArgs",[]];
    [count ((_hidden param [1,[]]) param [4,[]]) <= 1,"M4 preview excludes hidden secondary"] call _assert;
    _other hideObject false;
    uiSleep 0.7;
    private _visible = _dialog getVariable ["startArgs",[]];
    [count ((_visible param [1,[]]) param [4,[]]) == 2,"M4 preview restores visible secondary"] call _assert;
    _dialog closeDisplay 2;
};
[(call _snapshot) isEqualTo _beforePreview,"M4 preview preserves inventory"] call _assert;
private _carried = call _snapshot;
_carried pushBack ["cvo_redmag_pack_556_ball_box20",20,objNull];
private _missing = [_carried,["refill",[0],_mix,30,[],2]] call cvo_redmag_core_fnc_plan;
[_missing isEqualTo [0,_carried],"M4 can-only mode rejects missing source"] call _assert;
diag_log format ["M4 sources %1",_sources];
_sources = [player,_can,call _snapshot,[0],_mix] call cvo_redmag_core_fnc_canSources;
[player,["refill",[0],_mix,30,_sources,2],"Test cans",call _snapshot] call cvo_redmag_core_fnc_startAction;
uiSleep 4;
diag_log format ["M4 mixed %1 %2 %3",call _state,[_other] call cvo_redmag_core_fnc_canState,call _rows];
[((call _state) select 1)==0 && {(([_other] call cvo_redmag_core_fnc_canState) select 1)==0} && {[_preferred,30] in call _rows},"M4 mixed refill"] call _assert;
private _beltClass = "cvo_redmag_belt_mk200";
private _beltPattern = (cvo_redmag_core_beltToLoad get _beltClass) select 0;
private _cost = [_beltPattern,12] call cvo_redmag_core_fnc_loadCost;
[_can,"65_ball",12] call cvo_redmag_core_fnc_setContents;
[_other,"65_tracer",12] call cvo_redmag_core_fnc_setContents;
player addWeapon "LMG_Mk200_F";
uiSleep 0.6;
private _links = [_can,player] call cvo_redmag_core_fnc_canChildren;
private _branch = _links select {(_x select 0 select 0) == "cvo_link"};
[count _branch == 1,"M5 can link action"] call _assert;
if (count _branch == 1) then {
    private _options = (_branch select 0 select 1) select {(_x select 0 select 0) == "cvo_link_"+_beltClass};
    if (count _options == 1) then {
        private _action = _options select 0 select 0;
        m5_linkEvents = 0;
        m5_refillEvents = 0;
        private _linkEvent = ["cvo_redmag_linkCompleted",{m5_linkEvents = m5_linkEvents + 1}] call CBA_fnc_addEventHandler;
        private _refillEvent = ["cvo_redmag_refillCompleted",{m5_refillEvents = m5_refillEvents + 1}] call CBA_fnc_addEventHandler;
        (_action select 6 select 1) set [3,12];
        [_can,player,_action select 6] call (_action select 3);
        uiSleep 5;
        ["cvo_redmag_linkCompleted",_linkEvent] call CBA_fnc_removeEventHandler;
        ["cvo_redmag_refillCompleted",_refillEvent] call CBA_fnc_removeEventHandler;
        [m5_linkEvents == 1 && {m5_refillEvents == 0},"M5 link emits only its completion event"] call _assert;
        [[_beltClass,12] in call _rows && {((call _state) select 1) == 12-(_cost select 0 select 1)} &&
            {(([_other] call cvo_redmag_core_fnc_canState) select 1) == 12-(_cost select 1 select 1)},"M5 two-can link debits exact stock"] call _assert;
    } else {[false,"M5 mixed belt option"] call _assert};
};
