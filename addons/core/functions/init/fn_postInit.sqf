#include "..\..\script_component.hpp"
/*
 * Author: Skippie [CVO]
 * Runs at postInit (CfgFunctions postInit = 1) on every machine.
 * Cache the mission mode and follow the local player's unit.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

GVAR(jobs) = createHashMap;
GVAR(pending) = [];
GVAR(sequence) = 0;
// CBA may already have fired settingsInitialized before CfgFunctions postInit.
[{missionNamespace getVariable ["cba_settings_ready",false]}, {
    // The setting needs a mission restart, so the mode is fixed from here on.
    GVAR(ammoMode) = GVAR(ammo_mode);
    if (hasInterface) then {
        call FUNC(scheduleNormalize);
        call FUNC(initArsenal);
    };
    INFO_1("settings initialized, ammo mode: %1",GVAR(ammoMode));
    call FUNC(initCans);
}] call CBA_fnc_waitUntilAndExecute;

if (hasInterface) then {
    GVAR(working) = false;
    GVAR(menuCache) = [];
    GVAR(recentEmpties) = createHashMap;
    [FUNC(initMenus)] call CBA_fnc_execNextFrame;
    ["unit", FUNC(onUnitChanged), true] call CBA_fnc_addPlayerEventHandler;
};
