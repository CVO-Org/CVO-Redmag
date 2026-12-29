#include "..\..\script_component.hpp"
params ["_d","_event",["_value",0]];
if (isNull _d || {_d getVariable ["busy",false]}) exitWith {};
private _op = _d getVariable "op";
private _ids = _d getVariable "ids";
private _rows = _d getVariable "rows";
private _group = {[_rows select _this,_op] call FUNC(selectionGroup)};
if (_event == "close") exitWith {_d closeDisplay 2};
if (_event == "source") exitWith {
    if (_op != "refill" || {!(_value in [0,1,2])}) exitWith {};
    _d setVariable ["source",_value];
    [_d] call FUNC(renderDialog);
};
if (_op == "can" && {!(_event in ["refill","unload","repack","packs"])}) exitWith {
    if (_event == "transfer") exitWith {(_d getVariable "transferArgs") call FUNC(transfer)};
    if (_event in ["stock","deposit","withdraw","input","amount","1 Box","Half","Max"]) then {
        [_d,_event,_value] call FUNC(renderCan);
    };
};
// A hidden edit field can still emit KillFocus after a tab change.
if (_event in ["slider","number","minus","plus"] && {!(_op in ["refill","unload","split"])}) exitWith {};
if (_event == "load" && {_op != "refill"}) exitWith {};
if (_event == "can" && {isNull (_d getVariable "can")}) exitWith {};
if (_event == "start") exitWith {
    private _args = _d getVariable ["startArgs",[]];
    if (_args isEqualTo []) exitWith {};
    _d setVariable ["busy",true];
    _d closeDisplay 1;
    [FUNC(startAction),_args] call CBA_fnc_execNextFrame;
};
private _refresh = false;
private _reset = false;
private _handled = true;
switch _event do {
    case "all": {
        private _key = "";
        if (_ids isNotEqualTo []) then {_key = (_ids select 0) call _group};
        _ids = [];
        {
            private _k = _forEachIndex call _group;
            if (_k == "") then {continue};
            if (_key == "") then {_key = _k};
            if (_k == _key) then {_ids pushBack _forEachIndex};
        } forEach _rows;
        _refresh = true;
    };
    case "clear": {_ids = []; _refresh = true; _reset = true};
    case "row": {
        if (_value < 0 || {_value >= count _rows}) exitWith {};
        private _key = _value call _group;
        if (_key != "") then {
            if (_value in _ids) then {
                _ids = _ids - [_value];
            } else {
                if (_op == "split" || {_ids isEqualTo []} || {((_ids select 0) call _group) != _key}) then {
                    _ids = [];
                    _reset = true;
                };
                _ids pushBack _value;
            };
        };
        _refresh = true;
    };
    case "load": {
        private _loads = _d getVariable ["loads",[]];
        if (_value >= 0 && {_value < count _loads}) then {
            _d setVariable ["load",_loads select _value];
        };
    };
    case "slider";
    case "number";
    case "minus";
    case "plus": {
        if (_event == "minus") then {_value = (_d getVariable "target") - 1};
        if (_event == "plus") then {_value = (_d getVariable "target") + 1};
        _d setVariable ["target",_value max 0];
    };
    case "refill";
    case "unload";
    case "repack";
    case "packs";
    case "combine";
    case "split";
    case "can": {
        _op = [_event,"combine"] select (_event == "packs");
        _ids = [];
        _reset = true;
        _refresh = true;
    };
    default {_handled = false};
};
if (!_handled) exitWith {};
if (_reset || {_ids isEqualTo []}) then {_d setVariable ["target",-1]; _d setVariable ["load",[]]};
_d setVariable ["ids",_ids];
_d setVariable ["op",_op];
[_d,_refresh,_event == "number"] call FUNC(renderDialog);
