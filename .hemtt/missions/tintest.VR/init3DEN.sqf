// start the preview by itself, once per game session
if (uiNamespace getVariable ["tintest_started", false]) exitWith {};
uiNamespace setVariable ["tintest_started", true];

[] spawn {
    waitUntil { !isNull findDisplay 313 };
    uiSleep 3;
    // a popup can swallow a try
    for "_i" from 1 to 12 do {
        if (_i > 1) then { uiSleep 5 };
        if (!is3DEN || { is3DENPreview }) exitWith {};
        do3DENAction "MissionPreview";
    };
};
