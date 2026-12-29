#include "..\..\script_component.hpp"
params ["_u","_can",["_secondary",false],["_pos",[]]];
GVAR(cans_enabled) && {alive _u} && {alive _can} && {!isObjectHidden _can} &&
{isNull attachedTo _can} && {isNull isVehicleCargo _can} &&
{!(_can getVariable ["ace_dragging_isDragged",false])} && {!(_can getVariable ["ace_dragging_isCarried",false])} &&
{_u distance _can <= ([GVAR(cans_range),GVAR(cans_radius)] select _secondary)} &&
{_pos isEqualTo [] || {_pos distance getPosWorld _can < 0.2}}
