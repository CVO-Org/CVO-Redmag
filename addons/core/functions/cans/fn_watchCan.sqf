#include "..\..\script_component.hpp"
params ["_d","_can","_origin"];
[{
    disableSerialization;
    params ["_args","_handle"];
    _args params ["_d","_can","_origin"];
    if (isNull _d) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
    private _u = _d getVariable "unit";
    if (!([_u,_can,false,_origin] call FUNC(canReach)) || {_u != player}) exitWith {_d closeDisplay 2};
    private _rows = [_u] call FUNC(snapshot);
    private _changed = _rows isNotEqualTo (_d getVariable "rows");
    if (_changed) then {
        _d setVariable ["rows",_rows];
        _d setVariable ["ids",[]];
        _d setVariable ["target",-1];
        (_d displayCtrl 31) setVariable ["category",-1];
    };
    // The primary uses interaction range. Secondary reach can change even when stock stays fixed.
    private _states = [[_can,[_can] call FUNC(canState)]];
    if ((_d getVariable "op") == "refill" && {(_d getVariable "source") != 1}) then {
        {
            if (_x != _can && {[_u,_x,true] call FUNC(canReach)}) then {
                _states pushBack [_x,[_x] call FUNC(canState),getPosWorld _x];
            };
        } forEach nearestObjects [_u,["cvo_redmag_can_base"],GVAR(cans_radius)];
    };
    _states pushBack (GVAR(pending) isNotEqualTo []);
    if (_changed || {_states isNotEqualTo (_d getVariable ["states",[]])}) then {
        _d setVariable ["states",_states];
        [_d,true] call FUNC(renderDialog);
    };
},0.3,[_d,_can,_origin]] call CBA_fnc_addPerFrameHandler;
