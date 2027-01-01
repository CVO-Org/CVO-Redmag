#include "..\..\script_component.hpp"
params ["_u","_can","_deposit","_id","_clip","_amount"];
private _rows = [_u] call FUNC(snapshot);
([_u,_can,_rows,_deposit,_id,_clip,_amount] call FUNC(transferPlan)) params ["_qty","","_after","_line","_partial"];
if (_qty <= 0) exitWith {[(localize "STR_cvo_redmag_core_NoSpace")] call FUNC(notifyCan)};
[_u,"transfer",[_line],[_rows,_after,false,false,parseNumber _partial]] call FUNC(requestCan);
