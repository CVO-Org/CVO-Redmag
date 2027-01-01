#include "..\..\script_component.hpp"
/*
 * Only the local player may use Redmag. Exclude Zeus remote control.
 *
 * Arguments: Unit <OBJECT>
 * Return Value: Eligible <BOOL>
 * Public: Yes
 */

params ["_unit"];

hasInterface && {local _unit} && {_unit isEqualTo player} && {[_unit, true] call ace_common_fnc_isPlayer}
