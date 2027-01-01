// Disposable local mission. Only the regular client exercises the inventory path.
if (isServer) exitWith {
    [] spawn {
        waitUntil {uiSleep 0.2; allPlayers findIf {!(_x isKindOf "HeadlessClient_F")} >= 0};
        private _client = (allPlayers select {!(_x isKindOf "HeadlessClient_F")}) select 0;
        private _can = ["cvo_redmag_can_m2a1",getPosATL _client,"556_ball",20] call cvo_redmag_core_fnc_createCan;
        m4_can = _can;
        publicVariable "m4_can";
        private _state = {[_can] call cvo_redmag_core_fnc_canState};
        private _deadline = diag_tickTime + 30;
        waitUntil {uiSleep 0.1; (call _state select 1) == 0 || {diag_tickTime > _deadline}};
        if ((call _state select 1) != 0) exitWith {diag_log "M4NET FAIL withdrawal"};
        diag_log "M4NET PASS server withdrawal";
        waitUntil {uiSleep 0.1; count cvo_redmag_core_jobs == 1 && {(call _state select 5) == 20} || {diag_tickTime > _deadline}};
        if ((call _state select 1) != 20 || {(call _state select 5) != 20}) exitWith {diag_log "M4NET FAIL refill hold"};
        diag_log "M4NET disconnect now";
        _deadline = diag_tickTime + 25;
        waitUntil {uiSleep 0.1; count cvo_redmag_core_jobs == 0 || {diag_tickTime > _deadline}};
        if (count cvo_redmag_core_jobs != 0 || {(call _state select 5) != 0} || {(call _state select 1) != 20}) exitWith {
            diag_log "M4NET FAIL disconnect";
        };
        diag_log "M4NET PASS disconnect released stock";
        diag_log "M4NET DONE";
    };
};
if (!hasInterface) exitWith {};
[] spawn {
    waitUntil {uiSleep 0.2; !isNull player && {!isNil "m4_can"} && {!isNil "cvo_redmag_core_ammoMode"}};
    private _state = { [m4_can] call cvo_redmag_core_fnc_canState };
    private _rows = { [player] call cvo_redmag_core_fnc_snapshot };
    private _id = call _state select 0;
    private _pack = ([_id] call cvo_redmag_core_fnc_packInfo) select 0;
    player removeMagazines _pack;
    [player,m4_can,false,_id,false,20] call cvo_redmag_core_fnc_transfer;
    waitUntil {uiSleep 0.1; (call _state select 1) == 0 && {cvo_redmag_core_pending isEqualTo []}};
    if ((call _rows) findIf {(_x select [0,2]) isEqualTo [_pack,20]} < 0) exitWith {diag_log "M4NET FAIL inventory withdrawal"};
    diag_log "M4NET PASS replicated stock and inventory";
    [player,m4_can,true,_id,false,20] call cvo_redmag_core_fnc_transfer;
    waitUntil {uiSleep 0.1; (call _state select 1) == 20 && {cvo_redmag_core_pending isEqualTo []}};
    if ((call _rows) findIf {(_x select 0) == _pack} >= 0) exitWith {diag_log "M4NET FAIL inventory return"};
    diag_log "M4NET PASS return";
    private _line = [m4_can,_id,20,call _state select 7,getPosWorld m4_can];
    // Hold a refill open for the runner to disconnect this disposable client.
    [player,100,"refill",[_line],60] remoteExecCall ["cvo_redmag_core_fnc_canServer",2];
};
