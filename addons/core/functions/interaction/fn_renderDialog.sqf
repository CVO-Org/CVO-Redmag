#include "..\..\script_component.hpp"
// The displayed estimate and the committed operation use the same planner.
params ["_d",["_refresh",false],["_typing",false]];
disableSerialization;
_d setVariable ["busy",true];
private _unit = _d getVariable "unit";
private _rows = _d getVariable "rows";
private _op = _d getVariable "op";
private _can = _d getVariable "can";
if (isNull _can && {_op == "can"}) exitWith {_d closeDisplay 2};
if (!isNull _can) then {
    private _transfer = _op == "can";
    for "_i" from 60 to 81 do {(_d displayCtrl _i) ctrlShow _transfer};
    {(_d displayCtrl _x) ctrlShow (!_transfer)} forEach [30,31,32,33,34,35,36,40,41,42,43,44,45,46,47,49,50,51,52,53,54,55,56];
    (_d displayCtrl 24) ctrlSetBackgroundColor ([[0.12,0.13,0.14,1],_d getVariable "accent"] select _transfer);
    (_d displayCtrl 25) ctrlShow (_op == "refill");
    if (_transfer) then {{(_d displayCtrl _x) ctrlSetBackgroundColor [0.12,0.13,0.14,1]} forEach [20,21,22,23]};
};
if (_op == "can") exitWith {[_d] call FUNC(renderCan)};
private _ids = _d getVariable "ids";
private _target = _d getVariable "target";
private _load = _d getVariable "load";
private _quick = _d getVariable "quick";
private _accent = _d getVariable "accent";
private _ink = _d getVariable "ink";
private _htmlColor = _accent call BIS_fnc_colorRGBAtoHTML;
private _packs = _op in ["combine","split"];
private _complex = call FUNC(getAmmoMode) == "complex";
private _has = _ids isNotEqualTo [];
private _first = _rows param [_ids param [0,0],["",0,objNull]];
private _cap = 0;
private _body = "";
private _empty = false;
if (_has) then {
    if (_packs) then {
        _cap = _first select 1;
    } else {
        private _info = [_first select 0] call FUNC(getBodyInfo);
        _body = _info select 0;
        {
            private _row = _rows select _x;
            if ((_row select 1) == -1) then {_empty = true};
            _cap = _cap max (([_row select 0] call FUNC(getBodyInfo)) select 2);
        } forEach _ids;
    };
};
private _needsLoad = _op == "refill" && {_empty};
private _slider = _has && {_op in ["refill","unload","split"]} && {!_quick || {_op == "split"}};
private _low = parseNumber (_op != "unload");
private _high = [_cap,_cap-1] select (_op == "split");
if (_target < 0 && {_has}) then {
    _target = switch _op do {
        case "refill": {_cap};
        case "split": {floor (_cap / 2)};
        default {0};
    };
};
if (_slider) then {_target = (_target min _high) max _low};
_d setVariable ["target",_target];
private _combo = _d displayCtrl 41;
_combo ctrlShow _needsLoad;
if (_needsLoad && {_refresh}) then {
    private _loads = [_body] call FUNC(compatibleLoads);
    if (_quick) then {
        _loads = _loads select {(([_rows,[_op,_ids,_x,_cap]] call FUNC(plan)) select 0) > 0};
    };
    _d setVariable ["loads",_loads];
    lbClear _combo;
    {_combo lbAdd ([_x] call FUNC(loadLabel))} forEach _loads;
    if !(_load in _loads) then {_load = _loads param [0,[]]};
    _combo lbSetCurSel (_loads find _load);
    _d setVariable ["load",_load];
};
if (!_needsLoad) then {_load = []};
private _request = [_op,_ids,_load,_target];
private _source = _d getVariable "source";
private _fromCan = !isNull _can && {_op == "refill"} && {_source != 1};
if (_fromCan) then {
    _request append [[_unit,_can,_rows,_ids,_load] call FUNC(canSources),_source];
};
([_rows,_request] call FUNC(plan)) params ["_seconds","_after",["_draws",[]]];
private _title = (_d getVariable "tabs") getOrDefault [_op,_op];
if (!isNull _can) then {
    {(_d displayCtrl _x) ctrlShow _packs} forEach [35,36];
    (_d displayCtrl 32) ctrlShow (_op != "split");
};
if (_refresh && {!_quick}) then {
    private _list = _d displayCtrl 31;
    private _rebuild = (_list getVariable ["category",-1]) != parseNumber _packs;
    if (_rebuild) then {lbClear _list; _list setVariable ["category",parseNumber _packs]};
    private _i = -1;
    {
        _x params ["_class","_n","_origin"];
        if ((toLowerANSI _class in GVAR(packToRound)) != _packs) then {continue};
        private _info = [_class] call FUNC(getBodyInfo);
        if (!_packs && {(_info param [4,""]) != "mag"}) then {continue};
        private _cfg = configFile >> (["CfgMagazines","CfgWeapons"] select (_n < 0)) >> _class;
        private _capacity = if (_packs) then {getNumber (_cfg >> "count")} else {_info select 2};
        private _where = ["U","V","B"] param [[uniformContainer _unit,vestContainer _unit,backpackContainer _unit] find _origin,"?"];
        private _selected = _forEachIndex in _ids;
        private _name = getText (_cfg >> "displayName");
        _i = _i + 1;
        if (_rebuild) then {_list lbAdd ""};
        _list lbSetText [_i,format ["%1 [%2] %3",["  ","✓"] select _selected,_where,_name]];
        _list lbSetValue [_i,_forEachIndex];
        _list lbSetPicture [_i,getText (_cfg >> "picture")];
        _list lbSetTextRight [_i,format ["%1/%2 ",_n max 0,_capacity]];
        private _color = [_ink,_accent] select _selected;
        if (([_x,_op] call FUNC(selectionGroup)) == "") then {_color = [0.55,0.55,0.55,1]};
        _list lbSetColor [_i,_color];
        _list lbSetColorRight [_i,_color];
        private _tip = format ["%1   %2/%3",_name,_n max 0,_capacity];
        if (_complex && {!_packs} && {_n > 0}) then {
            private _pattern = (GVAR(magToBodyLoad) get toLowerANSI _class) select 1;
            _tip = _tip + "   " + (([_pattern,_n] call FUNC(splitLoad) apply {
                format ["%1 %2",_x select 1,(GVAR(cartridges) get (_x select 0)) select 2]
            }) joinString " + ");
        };
        _list lbSetTooltip [_i,_tip];
    } forEach _rows;
    _list lbSetCurSel -1;

    (_d displayCtrl 30) ctrlSetText format [(localize "STR_cvo_redmag_core_Selection"),([(localize "STR_cvo_redmag_core_Magazines"),(localize "STR_cvo_redmag_core_Packs")] select _packs),count _ids];
    (_d displayCtrl 32) ctrlShow (_op != "split");
    {
        private _button = _d displayCtrl _x;
        private _active = ["refill","unload","repack","packs","combine","split"] select _forEachIndex;
        _button ctrlSetBackgroundColor ([[0.12,0.13,0.14,1],_accent] select (_active == _op || {_active == "packs" && {_packs}}));
        if (_x >= 35) then {_button ctrlShow _packs};
    } forEach [20,21,22,23,35,36];
};
{(_d displayCtrl _x) ctrlShow _slider} forEach [42,43,44,45,46];
if (_slider) then {
    (_d displayCtrl 42) ctrlSetText ([(localize "STR_cvo_redmag_core_Target"),(localize "STR_cvo_redmag_core_Separate")] select (_op == "split"));
    private _s = _d displayCtrl 44;
    _s sliderSetRange [_low,_high max (_low+1)];
    _s sliderSetSpeed [1,5];
    _s sliderSetPosition _target;
    _s ctrlEnable (_low != _high);
    private _input = _d displayCtrl 46;
    if (!_typing || {parseNumber ctrlText _input != _target}) then {
        _input ctrlSetText str _target;
    };
};
private _heading = switch _op do {
    case "refill": {[(localize "STR_cvo_redmag_core_Loose"),(localize "STR_cvo_redmag_core_EmptyLoad")] select _needsLoad};
    case "unload": {(localize "STR_cvo_redmag_core_UnloadPacks")};
    case "repack": {(localize "STR_cvo_redmag_core_AfterRepack")};
    default {(localize "STR_cvo_redmag_core_Manage")};
};
(_d displayCtrl 40) ctrlSetText _heading;
private _lines = [];
private _stats = [format [(localize "STR_cvo_redmag_core_Selected"),0],"",""];
private _note = (localize "STR_cvo_redmag_core_Preview");
private _warn = false;
private _changed = 0;
private _required = 0;
private _returned = 0;
private _full = 0;
private _total = 0;
private _needs = createHashMap;
private _uses = createHashMap;
private _stock = createHashMap;
private _packCounts = createHashMap;
if (_has && {_op == "refill"} && {!_fromCan}) then {
    {
        _x params ["_class","_n"];
        private _round = [_class] call FUNC(packRound);
        if (_round == "") then {continue};
        _stock set [_round,(_stock getOrDefault [_round,0]) + _n];
        private _kind = getText (configFile >> "CfgMagazines" >> _class >> "cvo_redmag_packType");
        private _counts = _packCounts getOrDefault [_round,[0,0],true];
        private _k = parseNumber (_kind == "clip");
        _counts set [_k,(_counts select _k) + 1];
    } forEach _rows;
};
{
    private _old = _rows select _x;
    private _new = _after select _x;
    private _a = (_old select 1) max 0;
    private _b = (_new select 1) max 0;
    _total = _total + _a;
    _changed = _changed + (0 max (_b - _a));
    if (_packs) then {continue};
    private _info = [_old select 0] call FUNC(getBodyInfo);
    private _capacity = _info select 2;
    if (_b == _capacity) then {_full = _full + 1};
    if (_b == 0 && {_a > 0}) then {_returned = _returned + 1};
    private _name = getText (configFile >> "CfgWeapons" >> (_info select 3) >> "displayName") regexReplace ["^Empty ",""];
    private _pattern = _load;
    if (_a > 0) then {_pattern = (GVAR(magToBodyLoad) get toLowerANSI (_old select 0)) select 1};
    if (_op == "refill" && {_pattern isNotEqualTo []}) then {
        _required = _required + (0 max (_target - _a));
        {
            _x params ["_n","_sign"];
            {
                _x params ["_round","_count"];
                _needs set [_round,(_needs getOrDefault [_round,0]) + _sign*_count];
            } forEach ([_pattern,_n] call FUNC(loadCost));
        } forEach [[_target max _a,1],[_a,-1]];
    };
    if (_op == "unload") then {_required = _required + (_a - _b)};
    private _detail = "";
    if (_complex && {_b > 0}) then {
        _detail = "   " + (([_pattern,_b] call FUNC(splitLoad) apply {
            format ["%1 %2",_x select 1,(GVAR(cartridges) get (_x select 0)) select 2]
        }) joinString " + ");
    };
    private _bars = round (12*_b/_capacity);
    private _tracerBars = 0;
    if (_complex && {_b > 0}) then {
        private _tracers = 0;
        {
            if ((_x select 0) find "tracer" >= 0) then {_tracers = _tracers + (_x select 1)};
        } forEach ([_pattern,_b] call FUNC(splitLoad));
        _tracerBars = _bars min ceil (12 * _tracers / _capacity);
    };
    private _gauge = "<t color='#f6bb64'>" + ("||||||||||||" select [0,_tracerBars]) + "</t>" +
        ("||||||||||||" select [0,_bars - _tracerBars]) + ("------------" select [0,12-_bars]);
    _lines pushBack format ["%1   %2 → %3/%4<br/><t color='%7'>%5</t>%6",_name,_a,_b,_capacity,_gauge,_detail,_htmlColor];
} forEach _ids;
private _newPacks = 0;
private _results = [];
{
    _x params ["_class","_n"];
    private _round = [_class] call FUNC(packRound);
    if (_round == "") then {continue};
    private _prev = _rows param [_forEachIndex,["",0]];
    private _spent = (_prev select 1) - _n;
    if (_spent != 0) then {
        _uses set [_round,(_uses getOrDefault [_round,0]) + _spent];
    };
    if (_n > 0 && {_forEachIndex >= count _rows}) then {_newPacks = _newPacks + 1};
    if (_n > 0 && {_forEachIndex in _ids || {_forEachIndex >= count _rows}}) then {
        _results pushBack format ["%1   %2/%3",getText (configFile >> "CfgMagazines" >> _class >> "displayName"),_n,(GVAR(packToRound) get toLowerANSI _class) select 1];
    };
} forEach _after;
if (_has) then {
    switch _op do {
        case "refill": {
            private _left = 0;
            private _supply = ["<t size='0.9'>" + (localize "STR_cvo_redmag_core_Supply") + "</t>"];
            {
                private _available = _stock getOrDefault [_x,0];
                private _used = _uses getOrDefault [_x,0];
                _left = _left + _available - _used;
                _supply pushBack format ["%1    %2 / %3 / %4",([_x] call FUNC(packInfo)) select 2,_available,_y,_used];
                if (_available > 0) then {
                    (_packCounts get _x) params ["_boxes","_clips"];
                    _supply pushBack format ["<t size='0.85'>" + (localize "STR_cvo_redmag_core_BoxClip") + "</t>",_boxes,_clips];
                };
            } forEach _needs;
            if (_fromCan) then {
                _supply = ["<t size='0.9'>" + (localize "STR_cvo_redmag_core_Sources") + "</t>"];
                {
                    _x params ["_box","_id","_used"];
                    if (_used <= 0) then {continue};
                    _supply pushBack format ["%1 / %2: %3",getText (configOf _box >> "displayName"),([_id] call FUNC(packInfo)) select 2,_used];
                } forEach _draws;
                {if (_y > 0) then {_supply pushBack format [(localize "STR_cvo_redmag_core_InventoryUse"),([_x] call FUNC(packInfo)) select 2,_y]}} forEach _uses;
            };
            _lines = _supply + _lines;
            _warn = _required > _changed;
            _stats = [format [(localize "STR_cvo_redmag_core_Required"),_required],format [(localize "STR_cvo_redmag_core_WillLoad"),_changed],
                [([format [(localize "STR_cvo_redmag_core_LeftOver"),_left],""] select _fromCan),format [(localize "STR_cvo_redmag_core_Unfilled"),_required-_changed]] select _warn];
            _note = [(localize "STR_cvo_redmag_core_RefillNote"),(localize "STR_cvo_redmag_core_Shortage")] select _warn;
        };
        case "unload": {
            {
                if (_y < 0) then {_lines insert [0,[format ["%1   +%2",([_x] call FUNC(packInfo)) select 2,-_y]]]};
            } forEach _uses;
            _stats = [format [(localize "STR_cvo_redmag_core_Recovered"),_required],format [(localize "STR_cvo_redmag_core_NewPacks"),_newPacks],format [(localize "STR_cvo_redmag_core_Empties"),_returned]];
            _note = (localize "STR_cvo_redmag_core_UnloadNote");
        };
        case "repack": {
            _stats = [format [(localize "STR_cvo_redmag_core_Moved"),_changed],format [(localize "STR_cvo_redmag_core_Full"),_full],format [(localize "STR_cvo_redmag_core_Empties"),_returned]];
            _note = (localize "STR_cvo_redmag_core_RepackNote");
        };
        case "combine": {
            _lines = _results;
            _stats = [format [(localize "STR_cvo_redmag_core_Rounds"),_total],format [(localize "STR_cvo_redmag_core_PackCount"),count _ids],format [(localize "STR_cvo_redmag_core_Boxes"),count _results]];
            _note = (localize "STR_cvo_redmag_core_CombineNote");
        };
        case "split": {
            _lines = _results;
            _stats = [format [(localize "STR_cvo_redmag_core_Original"),_total],format [(localize "STR_cvo_redmag_core_Left"),_total-_target],format [(localize "STR_cvo_redmag_core_NewBox"),_target]];
            _note = (localize "STR_cvo_redmag_core_SplitNote");
        };
    };
};
if (!_has) then {_lines = [(localize "STR_cvo_redmag_core_Choose")]};
private _preview = _d displayCtrl 48;
_preview ctrlSetStructuredText parseText (_lines joinString "<br/><br/>");
_preview ctrlSetPositionH (ctrlTextHeight _preview + 0.03);
_preview ctrlCommit 0;
{(_d displayCtrl (50+_forEachIndex)) ctrlSetText _x} forEach _stats;
(_d displayCtrl 53) ctrlSetText _note;
(_d displayCtrl 53) ctrlSetTextColor ([_ink,[1,0.75,0.36,1]] select _warn);
private _estimate = format [(localize "STR_cvo_redmag_core_Estimate"),_seconds toFixed 2];
if (_fromCan && {_source == 2} && {_ids isNotEqualTo []} && {(_request select 4) isEqualTo []}) then {
    _estimate = (localize "STR_cvo_redmag_core_NoCan");
};
(_d displayCtrl 54) ctrlSetText _estimate;
(_d displayCtrl 56) ctrlSetText (localize "STR_cvo_redmag_core_Start" + " " + _title);
(_d displayCtrl 56) ctrlEnable (_seconds > 0);
_d setVariable ["startArgs", [[],[_unit,_request,_title,_rows,!_quick]] select (_seconds > 0)];
_d setVariable ["busy",false];
