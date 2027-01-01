#include "..\..\script_component.hpp"
params ["_class","_pos","_id","_n",["_limit",0],["_inf",false]];
if (!isServer || {isRemoteExecuted && {remoteExecutedOwner != 2}} || {!(_class in ["cvo_redmag_can_m19a1","cvo_redmag_can_m2a1"])}) exitWith {objNull};
private _can = createVehicle [_class,_pos,[],0,"CAN_COLLIDE"];
if !([_can,_id,_n,_limit,_inf] call FUNC(setContents)) exitWith {deleteVehicle _can; objNull};
_can
