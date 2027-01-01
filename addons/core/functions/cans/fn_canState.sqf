#include "..\..\script_component.hpp"
params ["_can"];
if (!alive _can) exitWith {[]};
if (isServer) exitWith {+(_can getVariable [QGVAR(ledger),[]])};
_can getVariable [QGVAR(contents),[]]
